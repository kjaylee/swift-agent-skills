---
title: Copy-on-Write 최적화
impact: CRITICAL
impactDescription: 2-10× 성능 향상, 불필요한 복사 방지
tags: performance, copy-on-write, cow, value-types, collections
---

## Copy-on-Write 최적화

Swift의 Copy-on-Write(COW) 메커니즘을 이해하고 활용하여 불필요한 복사를 방지합니다.

**잘못된 예시 (불필요한 복사 발생):**

```swift
// ❌ 큰 배열을 함수에 전달할 때마다 복사 발생 우려
struct DataProcessor {
    func processLargeArray(_ array: [Int]) -> [Int] {
        var mutableArray = array  // 복사 발생!
        mutableArray.append(999)
        return mutableArray
    }
}

// ❌ 매번 복사본 생성
class ViewModel {
    var items: [String] = []
    
    func updateItems() {
        var temp = items  // 불필요한 복사
        temp.append("New Item")
        items = temp
    }
}

// ❌ COW를 무시하는 커스텀 타입
struct LargeDataSet {
    // NSArray를 직접 사용하면 COW 이점 없음
    private var storage: NSArray
    
    init(items: [Any]) {
        self.storage = items as NSArray
    }
}
```

**올바른 예시 (COW 활용):**

```swift
// ✅ Swift 표준 컬렉션은 COW를 자동으로 지원
struct DataProcessor {
    // 읽기만 하면 복사 없음, 수정할 때만 복사
    func processLargeArray(_ array: [Int]) -> [Int] {
        var result = array  // 아직 복사 안 됨
        result.append(999)  // 여기서 복사 발생 (필요할 때만)
        return result
    }
    
    // ✅ inout으로 불필요한 복사 방지
    func appendToArray(_ array: inout [Int], value: Int) {
        array.append(value)  // 원본 직접 수정, 복사 없음
    }
}

// ✅ 직접 수정으로 불필요한 복사 방지
class ViewModel {
    var items: [String] = []
    
    func updateItems() {
        items.append("New Item")  // 직접 수정, 중간 복사 없음
    }
    
    func batchUpdate(_ newItems: [String]) {
        items.append(contentsOf: newItems)  // 효율적인 배치 업데이트
    }
}

// ✅ 커스텀 COW 구현
struct LargeDataSet {
    private final class Storage {
        var items: [Any]
        
        init(items: [Any]) {
            self.items = items
        }
    }
    
    private var storage: Storage
    
    init(items: [Any] = []) {
        self.storage = Storage(items: items)
    }
    
    // ✅ 쓰기 시에만 복사
    private mutating func ensureUniqueStorage() {
        if !isKnownUniquelyReferenced(&storage) {
            storage = Storage(items: storage.items)
        }
    }
    
    var items: [Any] {
        get { storage.items }
        set {
            ensureUniqueStorage()
            storage.items = newValue
        }
    }
    
    mutating func append(_ item: Any) {
        ensureUniqueStorage()
        storage.items.append(item)
    }
}

// ✅ COW를 활용한 효율적인 값 전달
struct DataCache {
    private var data: [String: Data] = [:]
    
    // 읽기 전용 접근 - 복사 없음
    func getData(for key: String) -> Data? {
        return data[key]
    }
    
    // 수정 시에만 복사
    mutating func setData(_ data: Data, for key: String) {
        self.data[key] = data
    }
    
    // ✅ 큰 딕셔너리를 매개변수로 받아도 읽기만 하면 복사 안 됨
    func merge(with other: [String: Data]) -> DataCache {
        var result = self
        result.data.merge(other) { _, new in new }
        return result
    }
}
```

**추가 설명:**

**COW가 작동하는 방식:**
1. 값 타입을 복사할 때 즉시 메모리 복사가 일어나지 않음
2. 원본이나 복사본이 수정될 때만 실제 복사 발생
3. Array, Dictionary, Set, String 등은 자동으로 COW 지원

**COW 최적화 팁:**
- `inout` 매개변수 사용하여 불필요한 복사 방지
- 읽기 전용 작업은 let으로 선언
- 큰 컬렉션을 전달할 때 참조만 전달됨 (수정 전까지)
- 커스텀 타입에 COW 구현 시 `isKnownUniquelyReferenced` 사용

**주의사항:**
- NSArray, NSDictionary 등 Objective-C 컬렉션은 COW 없음
- struct 내 class 프로퍼티는 항상 참조 공유
- 성능 중요한 경우 Instruments로 복사 발생 확인

**성능 비교:**
```swift
// 1백만 개 요소 배열
let largeArray = Array(1...1_000_000)

// ✅ COW 덕분에 빠름 (복사 안 됨)
let copy1 = largeArray
let copy2 = largeArray
let copy3 = largeArray

// 수정 시에만 복사 발생
var mutableCopy = largeArray
mutableCopy[0] = 999  // 여기서만 복사
```

**참고 자료:**

- [WWDC: Understanding Swift Performance](https://developer.apple.com/videos/play/wwdc2016/416/)
- [Swift Performance Tips](https://github.com/apple/swift/blob/main/docs/OptimizationTips.rst)
