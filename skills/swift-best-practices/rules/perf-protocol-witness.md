---
title: Protocol Witness Table Optimization
impact: CRITICAL
impactDescription: 2-5× performance improvement, reduced dynamic dispatch overhead
tags: performance, protocol, witness-table, static-dispatch, generics
---

## Protocol Witness Table Optimization

Understand the behavior of protocol witness tables and optimize to improve performance when using protocols.

**Bad Example (inefficient protocol usage):**

```swift
// ❌ Declaring array with protocol type (dynamic dispatch)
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
        shape.draw()  // ❌ Witness table lookup every time
    }
}

// ❌ Unnecessary protocol usage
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

// Container protocol is not actually needed
```

**Good Example (optimized protocol usage):**

```swift
// ✅ Utilize static dispatch with generics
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

// ✅ Static dispatch with generic function
func processShapes<T: Drawable>(_ shapes: [T]) {
    for shape in shapes {
        shape.draw()  // ✅ Resolved at compile time, can be inlined
    }
}

// Or process by concrete type
func processCircles(_ circles: [Circle]) {
    for circle in circles {
        circle.draw()  // ✅ Direct call, fastest
    }
}

// ✅ Prevent dynamic dispatch with final class
protocol DataSource {
    func fetchData() -> [String]
}

final class APIDataSource: DataSource {
    func fetchData() -> [String] {
        // API call
        return []
    }
}

// ✅ ABI stability and optimization with @frozen
@frozen
public struct Point {
    public var x: Double
    public var y: Double
}

// ✅ Provide default implementation with protocol extension (reduce witness table entries)
protocol Identifiable {
    var id: String { get }
}

extension Identifiable {
    // ✅ Provide default implementation
    var uppercasedID: String {
        return id.uppercased()
    }
}

struct User: Identifiable {
    let id: String
    let name: String
    // uppercasedID is automatically available
}

// ✅ Use any vs some appropriately (Swift 5.7+)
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

// some: Type determined at compile time (fast)
func getAnimal() -> some Animal {
    return Dog()  // ✅ Return type fixed to Dog
}

// any: Type determined at runtime (flexible but slow)
func getRandomAnimal() -> any Animal {
    return Bool.random() ? Dog() : Cat()  // Runtime decision
}

// ✅ Utilize whole module optimization
// Enable "Whole Module Optimization" in Build Settings
// More protocol calls will be inlined

// ✅ Optimization with protocol constraints
protocol Numeric {
    static func +(lhs: Self, rhs: Self) -> Self
    static func *(lhs: Self, rhs: Self) -> Self
}

extension Int: Numeric {}
extension Double: Numeric {}

// Type safety + performance with generic constraints
func sum<T: Numeric>(_ values: [T]) -> T where T: Equatable {
    // Compiler can optimize more
    guard !values.isEmpty else { fatalError() }
    return values.reduce(values[0], +)
}

// ✅ Protocol conformance with actor (concurrency + performance)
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

// ✅ Fine-grained protocol composition
protocol Readable {
    func read() -> Data
}

protocol Writable {
    func write(_ data: Data)
}

// Combine only what's needed
typealias ReadWritable = Readable & Writable

struct File: ReadWritable {
    func read() -> Data {
        return Data()
    }

    func write(_ data: Data) {
        // Write
    }
}

// When only reading is needed
func processReadOnly(_ source: Readable) {
    let data = source.read()
    // Process
}
```

**Additional Explanation:**

**What is a Protocol Witness Table?**
- A mechanism Swift uses to handle protocol method calls
- A table for finding the actual implementation at runtime
- Dynamic dispatch overhead exists

**Optimization Strategies:**

1. **Use Generics** (most effective):
```swift
// Slow - protocol type
func process(_ items: [Drawable]) { }

// Fast - Generic
func process<T: Drawable>(_ items: [T]) { }
```

2. **final keyword**:
```swift
final class MyClass: MyProtocol {
    // No more subclassing → can be optimized
}
```

3. **@frozen attribute** (when creating libraries):
```swift
@frozen public struct MyStruct {
    // ABI stability + optimization
}
```

4. **some vs any** (Swift 5.7+):
```swift
// some: Static (fast)
func getShape() -> some Shape { Circle() }

// any: Dynamic (slow, but flexible)
func getShape() -> any Shape {
    Bool.random() ? Circle() : Square()
}
```

**Performance Comparison:**
```swift
// Direct call (fastest)
let circle = Circle()
circle.draw()

// Generic (fast - can be inlined)
func draw<T: Drawable>(_ shape: T) {
    shape.draw()
}

// Protocol type (slow - witness table lookup)
let shape: Drawable = Circle()
shape.draw()
```

**Cautions:**
- Review whether protocols are truly necessary
- Use concrete types or generics when possible
- PAT (Protocol-Associated Types) have similar performance to generics
- Recommend enabling Whole Module Optimization

**References:**

- [WWDC: Understanding Swift Performance](https://developer.apple.com/videos/play/wwdc2016/416/)
- [Swift Performance Tips](https://github.com/apple/swift/blob/main/docs/OptimizationTips.rst)
- [Protocol Witness Table Internals](https://github.com/apple/swift/blob/main/docs/ABI/TypeMetadata.rst)
