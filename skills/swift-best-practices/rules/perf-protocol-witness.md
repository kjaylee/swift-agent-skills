---
title: Protocol Witness Table 최적화
impact: CRITICAL
impactDescription: 2-5× 성능 향상, 동적 디스패치 오버헤드 감소
tags: performance, protocol, witness-table, static-dispatch, generics
---

## Protocol Witness Table 최적화

Protocol witness table의 동작을 이해하고 최적화하여 프로토콜 사용 시 성능을 향상시킵니다.

**잘못된 예시 (비효율적인 프로토콜 사용):**

```swift
// ❌ 프로토콜 타입으로 배열 선언 (동적 디스패치)
protocol Drawable {
    func draw()
}

struct Circle: Drawable {
    func draw() {
        print("Drawing circle")
    }
}

struct Square: Drawable {
    func draw() {
        print("Drawing square")
    }
}

func processShapes(_ shapes: [Drawable]) {
    for shape in shapes {
        shape.draw()  // ❌ 매번 witness table lookup
    }
}

// ❌ 불필요한 프로토콜 사용
protocol Container {
    var count: Int { get }
    func add(_ item: Any)
}

class SimpleContainer: Container {
    var items: [Any] = []
    var count: Int { items.count }
    
    func add(_ item: Any) {
        items.append(item)
    }
}

// Container 프로토콜이 실제로는 필요 없음
```

**올바른 예시 (최적화된 프로토콜 사용):**

```swift
// ✅ Generic으로 정적 디스패치 활용
protocol Drawable {
    func draw()
}

struct Circle: Drawable {
    func draw() {
        print("Drawing circle")
    }
}

struct Square: Drawable {
    func draw() {
        print("Drawing square")
    }
}

// ✅ Generic 함수로 정적 디스패치
func processShapes<T: Drawable>(_ shapes: [T]) {
    for shape in shapes {
        shape.draw()  // ✅ 컴파일 타임에 해결, 인라이닝 가능
    }
}

// 또는 구체 타입별로 처리
func processCircles(_ circles: [Circle]) {
    for circle in circles {
        circle.draw()  // ✅ 직접 호출, 가장 빠름
    }
}

// ✅ final class로 동적 디스패치 방지
protocol DataSource {
    func fetchData() -> [String]
}

final class APIDataSource: DataSource {
    func fetchData() -> [String] {
        // API 호출
        return []
    }
}

// ✅ @frozen으로 ABI 안정성 및 최적화
@frozen
public struct Point {
    public var x: Double
    public var y: Double
}

// ✅ 프로토콜 확장으로 기본 구현 제공 (witness table 엔트리 감소)
protocol Identifiable {
    var id: String { get }
}

extension Identifiable {
    // ✅ 기본 구현 제공
    var uppercasedID: String {
        return id.uppercased()
    }
}

struct User: Identifiable {
    let id: String
    let name: String
    // uppercasedID는 자동으로 사용 가능
}

// ✅ any vs some 적절히 사용 (Swift 5.7+)
protocol Animal {
    func makeSound()
}

struct Dog: Animal {
    func makeSound() {
        print("Woof!")
    }
}

struct Cat: Animal {
    func makeSound() {
        print("Meow!")
    }
}

// some: 컴파일 타임에 타입 결정 (빠름)
func getAnimal() -> some Animal {
    return Dog()  // ✅ 반환 타입이 Dog로 고정
}

// any: 런타임에 타입 결정 (유연하지만 느림)
func getRandomAnimal() -> any Animal {
    return Bool.random() ? Dog() : Cat()  // 런타임 결정
}

// ✅ whole module optimization 활용
// Build Settings에서 "Whole Module Optimization" 활성화
// 프로토콜 호출이 더 많이 인라이닝됨

// ✅ 프로토콜 제약으로 최적화
protocol Numeric {
    static func +(lhs: Self, rhs: Self) -> Self
    static func *(lhs: Self, rhs: Self) -> Self
}

extension Int: Numeric {}
extension Double: Numeric {}

// Generic 제약으로 타입 안전 + 성능
func sum<T: Numeric>(_ values: [T]) -> T where T: Equatable {
    // 컴파일러가 더 많이 최적화 가능
    guard !values.isEmpty else { fatalError() }
    return values.reduce(values[0], +)
}

// ✅ Actor로 프로토콜 준수 (동시성 + 성능)
protocol Cache {
    func get(_ key: String) -> String?
    func set(_ key: String, value: String)
}

actor MemoryCache: Cache {
    private var storage: [String: String] = [:]
    
    func get(_ key: String) -> String? {
        return storage[key]
    }
    
    func set(_ key: String, value: String) {
        storage[key] = value
    }
}

// ✅ 프로토콜 Composition으로 세분화
protocol Readable {
    func read() -> Data
}

protocol Writable {
    func write(_ data: Data)
}

// 필요한 것만 조합
typealias ReadWritable = Readable & Writable

struct File: ReadWritable {
    func read() -> Data {
        return Data()
    }
    
    func write(_ data: Data) {
        // 쓰기
    }
}

// 읽기만 필요한 경우
func processReadOnly(_ source: Readable) {
    let data = source.read()
    // 처리
}
```

**추가 설명:**

**Protocol Witness Table이란?**
- Swift가 프로토콜 메서드 호출을 처리하는 메커니즘
- 런타임에 실제 구현을 찾기 위한 테이블
- 동적 디스패치 오버헤드 존재

**최적화 전략:**

1. **Generic 사용** (가장 효과적):
```swift
// 느림 - 프로토콜 타입
func process(_ items: [Drawable]) { }

// 빠름 - Generic
func process<T: Drawable>(_ items: [T]) { }
```

2. **final 키워드**:
```swift
final class MyClass: MyProtocol {
    // 더 이상 서브클래싱 안 됨 → 최적화 가능
}
```

3. **@frozen 속성** (라이브러리 제작 시):
```swift
@frozen public struct MyStruct {
    // ABI 안정성 + 최적화
}
```

4. **some vs any** (Swift 5.7+):
```swift
// some: 정적 (빠름)
func getShape() -> some Shape { Circle() }

// any: 동적 (느림, 하지만 유연)
func getShape() -> any Shape { 
    Bool.random() ? Circle() : Square() 
}
```

**성능 비교:**
```swift
// 직접 호출 (가장 빠름)
let circle = Circle()
circle.draw()

// Generic (빠름 - 인라이닝 가능)
func draw<T: Drawable>(_ shape: T) {
    shape.draw()
}

// 프로토콜 타입 (느림 - witness table lookup)
let shape: Drawable = Circle()
shape.draw()
```

**주의사항:**
- 프로토콜이 꼭 필요한지 검토
- 가능하면 구체 타입이나 Generic 사용
- PAT (Protocol-Associated Types)는 Generic과 유사한 성능
- Whole Module Optimization 활성화 권장

**참고 자료:**

- [WWDC: Understanding Swift Performance](https://developer.apple.com/videos/play/wwdc2016/416/)
- [Swift Performance Tips](https://github.com/apple/swift/blob/main/docs/OptimizationTips.rst)
- [Protocol Witness Table Internals](https://github.com/apple/swift/blob/main/docs/ABI/TypeMetadata.rst)
