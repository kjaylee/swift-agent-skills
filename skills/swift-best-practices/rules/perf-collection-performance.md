---
title: 컬렉션 성능 최적화
impact: CRITICAL
impactDescription: 2-5× 성능 향상, 메모리 할당 감소
tags: performance, collections, array, dictionary, set, optimization
---

## 컬렉션 성능 최적화

적절한 컬렉션 타입 선택과 효율적인 사용 패턴으로 성능을 최적화합니다.

**잘못된 예시 (비효율적인 컬렉션 사용):**

```swift
// ❌ 중복 체크에 Array 사용 (O(n) 연산)
var users: [String] = []

func addUser(_ name: String) {
    if !users.contains(name) {  // O(n) 검색
        users.append(name)
    }
}

// ❌ 반복적인 배열 중간 삽입/삭제
func removeAllOddNumbers(from numbers: inout [Int]) {
    for i in (0..<numbers.count).reversed() {
        if numbers[i] % 2 != 0 {
            numbers.remove(at: i)  // O(n) 연산이 반복됨
        }
    }
}

// ❌ 용량 예약 없이 대량 데이터 추가
func generate LargeArray() -> [Int] {
    var result: [Int] = []
    for i in 0..<100_000 {
        result.append(i)  // 반복적인 재할당
    }
    return result
}

// ❌ Dictionary 키로 커스텀 타입 사용 (Hashable 미구현)
struct User {
    let id: Int
    let name: String
}

var userCache: [User: Data] = [:]  // 컴파일 에러!
```

**올바른 예시 (효율적인 컬렉션 사용):**

```swift
// ✅ 중복 체크에는 Set 사용 (O(1) 연산)
var users: Set<String> = []

func addUser(_ name: String) {
    users.insert(name)  // O(1) 연산, 자동으로 중복 방지
}

// ✅ filter로 효율적인 제거
func removeAllOddNumbers(from numbers: inout [Int]) {
    numbers = numbers.filter { $0 % 2 == 0 }  // 한 번에 처리
}

// 또는 removeAll(where:) 사용
func removeAllOddNumbersInPlace(from numbers: inout [Int]) {
    numbers.removeAll(where: { $0 % 2 != 0 })  // 제자리 수정
}

// ✅ 용량 미리 예약
func generateLargeArray() -> [Int] {
    var result: [Int] = []
    result.reserveCapacity(100_000)  // 메모리 미리 할당
    for i in 0..<100_000 {
        result.append(i)  // 재할당 없음
    }
    return result
}

// 또는
func generateLargeArrayBetter() -> [Int] {
    return Array(0..<100_000)  // 더 효율적
}

// ✅ Hashable 구현으로 Dictionary 키 사용 가능
struct User: Hashable {
    let id: Int
    let name: String
}

var userCache: [User: Data] = [:]

// ✅ 적절한 컬렉션 타입 선택
class DataManager {
    // 순서 유지, 인덱스 접근 필요 → Array
    var items: [Item] = []
    
    // 고유값, 빠른 조회 필요 → Set
    var uniqueIDs: Set<UUID> = []
    
    // 키-값 매핑, 빠른 조회 필요 → Dictionary
    var itemsById: [UUID: Item] = [:]
    
    // ✅ 적절한 메서드 사용
    func updateItem(_ item: Item) {
        // firstIndex(where:)로 검색
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index] = item
        }
    }
    
    // ✅ Dictionary로 빠른 조회
    func getItem(by id: UUID) -> Item? {
        return itemsById[id]  // O(1)
    }
}

// ✅ 대용량 데이터 효율적 처리
class ImageProcessor {
    // lazy로 지연 평가
    func processImages(_ urls: [URL]) -> [UIImage] {
        return urls.compactMap { url in
            // 한번에 메모리에 올리지 않고 순차 처리
            loadImage(from: url)
        }
    }
    
    // 또는 Sequence protocol 활용
    func processImagesLazy(_ urls: [URL]) -> LazyMapSequence<[URL], UIImage?> {
        return urls.lazy.map { loadImage(from: $0) }
    }
    
    private func loadImage(from url: URL) -> UIImage? {
        // 이미지 로드
        return nil
    }
}

// ✅ ContiguousArray로 추가 최적화 (값 타입만 포함하는 경우)
struct FastArray {
    // class나 @objc 프로토콜이 없으면 더 빠름
    var values: ContiguousArray<Int> = []
}

// ✅ ArraySlice로 부분 배열 효율적 처리
func processChunk(_ numbers: [Int]) {
    let middleChunk = numbers[10..<20]  // ArraySlice, 복사 없음
    
    // ArraySlice로 처리
    processSlice(middleChunk)
    
    // 장기 저장 시에는 Array로 변환
    let permanentCopy = Array(middleChunk)
}

func processSlice(_ slice: ArraySlice<Int>) {
    // 슬라이스 처리 (원본 참조, 복사 없음)
    print(slice.count)
}
```

**추가 설명:**

**컬렉션 선택 가이드:**
- **Array**: 순서 유지, 인덱스 접근, 같은 값 중복 가능
- **Set**: 고유값, 순서 무관, 빠른 멤버십 테스트 (O(1))
- **Dictionary**: 키-값 매핑, 빠른 조회 (O(1))

**성능 팁:**
1. **용량 예약**: 크기를 알면 `reserveCapacity()` 사용
2. **적절한 연산**: `contains`는 Set에서, 인덱스 접근은 Array에서
3. **lazy 평가**: 대용량 데이터는 `lazy` 사용
4. **ArraySlice**: 임시 부분 배열은 ArraySlice로
5. **removeAll(where:)**: 조건부 삭제는 한 번에

**시간 복잡도 비교:**
```swift
// Array
array.contains(element)          // O(n)
array.append(element)            // O(1) 평균, O(n) 최악
array.remove(at: index)          // O(n)
array[index]                     // O(1)

// Set
set.contains(element)            // O(1) 평균
set.insert(element)              // O(1) 평균
set.remove(element)              // O(1) 평균

// Dictionary
dict[key]                        // O(1) 평균
dict[key] = value                // O(1) 평균
dict.removeValue(forKey: key)    // O(1) 평균
```

**참고 자료:**

- [Swift Standard Library - Collections](https://developer.apple.com/documentation/swift/collections)
- [WWDC: High Performance Auto Layout](https://developer.apple.com/videos/play/wwdc2018/220/)
