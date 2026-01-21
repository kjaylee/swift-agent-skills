---
title: Generic 제약 조건 활용
impact: MEDIUM-HIGH
impactDescription: 타입 안전성 향상, 재사용 가능한 코드 작성
tags: generics, type-safety, constraints, associated-types
---

## Generic 제약 조건 활용

Generic 제약 조건을 활용하여 타입 안전하고 재사용 가능한 코드를 작성합니다.

**잘못된 예시 (제약 없는 Generic):**

```swift
// ❌ 너무 일반적인 Generic (타입 안전성 부족)
func process<T>(_ value: T) {
    // T가 무엇인지 알 수 없음
    print(value)  // 할 수 있는 것이 거의 없음
}

// ❌ Any 사용 (타입 정보 손실)
func add(_ a: Any, _ b: Any) -> Any {
    // 타입 안전성 없음, 컴파일 타임 검증 불가
    return 0
}

// ❌ 프로토콜 제약 없이 사용
struct Stack<Element> {
    private var items: [Element] = []
    
    func contains(_ item: Element) -> Bool {
        // ❌ 컴파일 에러: Element가 Equatable인지 알 수 없음
        // return items.contains(item)
        return false
    }
}
```

**올바른 예시 (적절한 Generic 제약):**

```swift
// ✅ 프로토콜 제약으로 타입 안전성 확보
func add<T: Numeric>(_ a: T, _ b: T) -> T {
    return a + b  // T가 Numeric이므로 + 연산 가능
}

let sum = add(10, 20)  // 30
let doubleSum = add(10.5, 20.5)  // 31.0

// ✅ Equatable 제약으로 비교 가능
struct Stack<Element: Equatable> {
    private var items: [Element] = []
    
    mutating func push(_ item: Element) {
        items.append(item)
    }
    
    func contains(_ item: Element) -> Bool {
        return items.contains(item)  // ✅ Equatable이므로 가능
    }
}

// ✅ 여러 제약 조건
func findMax<T: Comparable & CustomStringConvertible>(_ items: [T]) -> T? {
    guard let max = items.max() else { return nil }  // Comparable
    print("Max value: \(max.description)")  // CustomStringConvertible
    return max
}

// ✅ where 절로 복잡한 제약
func merge<T, U>(_ dict1: [T: U], _ dict2: [T: U]) -> [T: U] 
    where T: Hashable, U: Equatable {
    var result = dict1
    for (key, value) in dict2 {
        result[key] = value
    }
    return result
}

// ✅ Associated Type 제약
protocol Container {
    associatedtype Item
    var count: Int { get }
    mutating func append(_ item: Item)
    subscript(i: Int) -> Item { get }
}

struct IntStack: Container {
    typealias Item = Int  // 명시적 타입 지정
    
    private var items: [Int] = []
    
    var count: Int {
        return items.count
    }
    
    mutating func append(_ item: Int) {
        items.append(item)
    }
    
    subscript(i: Int) -> Int {
        return items[i]
    }
}

// ✅ Generic where 절로 Associated Type 제약
func allItemsMatch<C1: Container, C2: Container>(
    _ container1: C1,
    _ container2: C2
) -> Bool where C1.Item == C2.Item, C1.Item: Equatable {
    guard container1.count == container2.count else { return false }
    
    for i in 0..<container1.count {
        if container1[i] != container2[i] {
            return false
        }
    }
    
    return true
}

// ✅ extension에서 조건부 준수
struct Pair<T> {
    let first: T
    let second: T
}

// T가 Equatable이면 Pair도 Equatable
extension Pair: Equatable where T: Equatable {
    static func == (lhs: Pair<T>, rhs: Pair<T>) -> Bool {
        return lhs.first == rhs.first && lhs.second == rhs.second
    }
}

// ✅ Generic 제약으로 특정 타입만 허용
protocol Identifiable {
    var id: String { get }
}

struct Repository<Model: Identifiable> {
    private var storage: [String: Model] = [:]
    
    mutating func save(_ model: Model) {
        storage[model.id] = model  // id로 저장 가능
    }
    
    func find(id: String) -> Model? {
        return storage[id]
    }
}

// ✅ 클래스 제약
func processManagedObjects<T: NSManagedObject>(_ objects: [T]) {
    // NSManagedObject 메서드 사용 가능
    objects.forEach { $0.managedObjectContext?.refresh($0, mergeChanges: false) }
}

// ✅ AnyObject 제약 (클래스 타입만)
protocol Delegate: AnyObject {
    func didUpdate()
}

class Service<D: Delegate> {
    weak var delegate: D?  // AnyObject이므로 weak 사용 가능
}

// ✅ 자기 자신을 반환하는 메서드 (Self 제약)
protocol Copyable {
    func copy() -> Self
}

struct Document: Copyable {
    var title: String
    
    func copy() -> Document {
        return Document(title: title + " (Copy)")
    }
}

// ✅ Collection 제약 활용
func sum<C: Collection>(_ numbers: C) -> Int 
    where C.Element == Int {
    return numbers.reduce(0, +)
}

let arraySum = sum([1, 2, 3])  // Array
let setSum = sum(Set([1, 2, 3]))  // Set

// ✅ Generic Enum
enum Result<Success, Failure: Error> {
    case success(Success)
    case failure(Failure)
}

enum NetworkError: Error {
    case notFound
    case serverError
}

func fetchUser() -> Result<User, NetworkError> {
    return .failure(.notFound)
}

// ✅ Generic Subscript
extension Collection {
    subscript<Indices: Sequence>(indices: Indices) -> [Element] 
        where Indices.Element == Index {
        var result: [Element] = []
        for index in indices {
            result.append(self[index])
        }
        return result
    }
}

let array = ["a", "b", "c", "d", "e"]
let selected = array[[0, 2, 4]]  // ["a", "c", "e"]

// ✅ 재귀적 제약
protocol JSONConvertible {
    func toJSON() -> String
}

struct Tree<T: JSONConvertible>: JSONConvertible {
    let value: T
    let children: [Tree<T>]
    
    func toJSON() -> String {
        let childrenJSON = children.map { $0.toJSON() }.joined(separator: ",")
        return "{\"value\":\(value.toJSON()),\"children\":[\(childrenJSON)]}"
    }
}
```

**추가 설명:**

**주요 제약 타입:**

1. **프로토콜 제약**:
```swift
func process<T: Codable>(_ value: T)
```

2. **클래스 제약**:
```swift
func process<T: UIViewController>(_ vc: T)
```

3. **여러 제약 조합**:
```swift
func process<T>(_ value: T) where T: Hashable & Codable
```

4. **Associated Type 제약**:
```swift
where Collection.Element == Int
```

**제약 조건이 필요한 이유:**
- 타입 안전성: 컴파일 타임에 타입 검증
- 기능 보장: 특정 메서드/프로퍼티 사용 가능
- 최적화: 컴파일러가 더 나은 코드 생성

**일반적인 제약 조건:**
- `Equatable`: 동등 비교 필요
- `Comparable`: 크기 비교 필요
- `Hashable`: Dictionary 키로 사용
- `Codable`: JSON 인코딩/디코딩
- `Numeric`: 수치 연산
- `Collection`: 컬렉션 연산

**where 절 vs 제약 리스트:**
```swift
// 간단한 경우
func process<T: Equatable>(_ value: T)

// 복잡한 경우
func process<T>(_ value: T) where T: Equatable, T: Codable
```

**주의사항:**
- 과도한 제약은 재사용성 감소
- 필요한 최소한의 제약만 사용
- 제약은 명확하게 문서화

**참고 자료:**

- [Swift Generics](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/generics/)
- [Generic Constraints](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/generics/#Type-Constraints)
