---
title: Generic Constraint Utilization
impact: MEDIUM-HIGH
impactDescription: Improve type safety, write reusable code
tags: generics, type-safety, constraints, associated-types
---

## Generic Constraint Utilization

Use generic constraints to write type-safe and reusable code.

**Bad Example (Unconstrained Generics):**

```swift
// ❌ Overly generic (lacks type safety)
func process<T>(_ value: T) {
    // Don't know what T is
    print(value)  // Almost nothing we can do
}

// ❌ Using Any (loses type information)
func add(_ a: Any, _ b: Any) -> Any {
    // No type safety, no compile-time validation
    return 0
}

// ❌ Used without protocol constraint
struct Stack<Element> {
    private var items: [Element] = []

    func contains(_ item: Element) -> Bool {
        // ❌ Compile error: don't know if Element is Equatable
        // return items.contains(item)
        return false
    }
}
```

**Good Example (Appropriate Generic Constraints):**

```swift
// ✅ Ensure type safety with protocol constraint
func add<T: Numeric>(_ a: T, _ b: T) -> T {
    return a + b  // + operator available because T is Numeric
}

let sum = add(10, 20)  // 30
let doubleSum = add(10.5, 20.5)  // 31.0

// ✅ Enable comparison with Equatable constraint
struct Stack<Element: Equatable> {
    private var items: [Element] = []

    mutating func push(_ item: Element) {
        items.append(item)
    }

    func contains(_ item: Element) -> Bool {
        return items.contains(item)  // ✅ Possible because of Equatable
    }
}

// ✅ Multiple constraints
func findMax<T: Comparable & CustomStringConvertible>(_ items: [T]) -> T? {
    guard let max = items.max() else { return nil }  // Comparable
    print("Max value: \(max.description)")  // CustomStringConvertible
    return max
}

// ✅ Complex constraints with where clause
func merge<T, U>(_ dict1: [T: U], _ dict2: [T: U]) -> [T: U]
    where T: Hashable, U: Equatable {
    var result = dict1
    for (key, value) in dict2 {
        result[key] = value
    }
    return result
}

// ✅ Associated Type constraints
protocol Container {
    associatedtype Item
    var count: Int { get }
    mutating func append(_ item: Item)
    subscript(i: Int) -> Item { get }
}

struct IntStack: Container {
    typealias Item = Int  // Explicit type specification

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

// ✅ Constrain Associated Type with generic where clause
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

// ✅ Conditional conformance in extension
struct Pair<T> {
    let first: T
    let second: T
}

// Pair is Equatable if T is Equatable
extension Pair: Equatable where T: Equatable {
    static func == (lhs: Pair<T>, rhs: Pair<T>) -> Bool {
        return lhs.first == rhs.first && lhs.second == rhs.second
    }
}

// ✅ Allow only specific types with generic constraints
protocol Identifiable {
    var id: String { get }
}

struct Repository<Model: Identifiable> {
    private var storage: [String: Model] = [:]

    mutating func save(_ model: Model) {
        storage[model.id] = model  // Can save using id
    }

    func find(id: String) -> Model? {
        return storage[id]
    }
}

// ✅ Class constraint
func processManagedObjects<T: NSManagedObject>(_ objects: [T]) {
    // Can use NSManagedObject methods
    objects.forEach { $0.managedObjectContext?.refresh($0, mergeChanges: false) }
}

// ✅ AnyObject constraint (class types only)
protocol Delegate: AnyObject {
    func didUpdate()
}

class Service<D: Delegate> {
    weak var delegate: D?  // weak is possible because of AnyObject
}

// ✅ Methods returning self (Self constraint)
protocol Copyable {
    func copy() -> Self
}

struct Document: Copyable {
    var title: String

    func copy() -> Document {
        return Document(title: title + " (Copy)")
    }
}

// ✅ Collection constraint utilization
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

// ✅ Recursive constraint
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

**Additional Explanation:**

**Main Constraint Types:**

1. **Protocol constraint**:
```swift
func process<T: Codable>(_ value: T)
```

2. **Class constraint**:
```swift
func process<T: UIViewController>(_ vc: T)
```

3. **Multiple constraint combination**:
```swift
func process<T>(_ value: T) where T: Hashable & Codable
```

4. **Associated Type constraint**:
```swift
where Collection.Element == Int
```

**Why Constraints Are Needed:**
- Type safety: Type validation at compile time
- Feature guarantee: Specific methods/properties are available
- Optimization: Compiler can generate better code

**Common Constraints:**
- `Equatable`: Equality comparison needed
- `Comparable`: Size comparison needed
- `Hashable`: Use as Dictionary key
- `Codable`: JSON encoding/decoding
- `Numeric`: Numeric operations
- `Collection`: Collection operations

**where Clause vs Constraint List:**
```swift
// Simple case
func process<T: Equatable>(_ value: T)

// Complex case
func process<T>(_ value: T) where T: Equatable, T: Codable
```

**Cautions:**
- Excessive constraints reduce reusability
- Use only the minimum necessary constraints
- Document constraints clearly

**References:**

- [Swift Generics](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/generics/)
- [Generic Constraints](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/generics/#Type-Constraints)
