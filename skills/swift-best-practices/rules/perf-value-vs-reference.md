---
title: Choosing Value Types vs Reference Types
impact: CRITICAL
impactDescription: 2-5× performance improvement, reduced memory usage
tags: performance, value-types, reference-types, struct, class
---

## Choosing Value Types vs Reference Types

Optimize performance by choosing the right type between struct (value type) and class (reference type) based on the situation.

**Bad Example (wrong type choice):**

```swift
// ❌ Using class for simple data models
class Point {
    var x: Double
    var y: Double

    init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

// Heap allocation, ARC overhead, reference sharing on copy
let p1 = Point(x: 10, y: 20)
let p2 = p1  // Reference copy - points to the same object
p2.x = 30    // p1.x also changes to 30! ❌

// ❌ Declaring large data as value type
struct LargeImage {
    var pixels: [UInt8]  // Millions of bytes
    var width: Int
    var height: Int

    init(width: Int, height: Int) {
        self.width = width
        self.height = height
        self.pixels = Array(repeating: 0, count: width * height * 4)
    }
}

// Performance degradation on every copy
func processImage(_ image: LargeImage) {
    // Entire image is copied (slow)
}

// ❌ Using struct when shared state is needed
struct NetworkManager {
    var activeRequests: [URLSessionTask] = []

    mutating func addRequest(_ task: URLSessionTask) {
        activeRequests.append(task)
    }
}

// Each instance has a separate copy
var manager1 = NetworkManager()
var manager2 = manager1
manager2.addRequest(someTask)  // Not reflected in manager1
```

**Good Example (appropriate type choice):**

```swift
// ✅ Use struct for simple data models
struct Point {
    var x: Double
    var y: Double
}

// Stack allocation, no ARC, independent on copy
let p1 = Point(x: 10, y: 20)
var p2 = p1  // Value copy - independent copy
p2.x = 30    // p1.x remains 10

// ✅ Use class or COW struct for large data
final class LargeImage {
    let pixels: [UInt8]
    let width: Int
    let height: Int

    init(width: Int, height: Int) {
        self.width = width
        self.height = height
        self.pixels = Array(repeating: 0, count: width * height * 4)
    }
}

// Only reference is passed, fast
func processImage(_ image: LargeImage) {
    // Only reference passed, no copy
}

// ✅ Use class when shared state is needed
final class NetworkManager {
    var activeRequests: [URLSessionTask] = []

    func addRequest(_ task: URLSessionTask) {
        activeRequests.append(task)
    }
}

// Share the same instance
let manager1 = NetworkManager()
let manager2 = manager1
manager2.addRequest(someTask)  // Also reflected in manager1 ✅

// ✅ Struct for small immutable data
struct User {
    let id: UUID
    let name: String
    let email: String
}

// ✅ Class when identity is needed
final class ViewController: UIViewController {
    // ViewController represents a specific instance of a screen
}

// ✅ Class when hierarchy or inheritance is needed
class Animal {
    var name: String

    init(name: String) {
        self.name = name
    }

    func makeSound() {
        // Default implementation
    }
}

class Dog: Animal {
    override func makeSound() {
        print("Woof!")
    }
}

// ✅ Struct can also work when implementing polymorphism with protocols
protocol Shape {
    func area() -> Double
}

struct Circle: Shape {
    let radius: Double

    func area() -> Double {
        return .pi * radius * radius
    }
}

struct Rectangle: Shape {
    let width: Double
    let height: Double

    func area() -> Double {
        return width * height
    }
}
```

**Additional Explanation:**

**When to use struct:**
- Small data models (coordinates, sizes, ranges, etc.)
- Immutable data
- When comparison should be value-based
- When copies should be independent
- When thread safety is important

**When to use class:**
- When shared state is needed
- When identity is important (distinguishing specific instances)
- When inheritance is needed
- Large data (when copy cost is high)
- When Objective-C interoperability is needed

**Performance Considerations:**
```swift
// struct: Stack allocation (fast), no ARC
struct FastData {
    let value: Int
}

// class: Heap allocation (slow), ARC overhead
class SlowerData {
    let value: Int
    init(value: Int) {
        self.value = value
    }
}

// But for large data it's the opposite
struct LargeStruct {
    let data: [UInt8] = Array(repeating: 0, count: 1_000_000)
}  // High copy cost

class LargeClass {
    let data: [UInt8] = Array(repeating: 0, count: 1_000_000)
}  // Only reference copied (fast)
```

**Decision Flow:**
1. Is inheritance needed? → class
2. Is shared state needed? → class
3. Is data size large? (>16 bytes) → consider class
4. Otherwise → struct

**References:**

- [WWDC: Building Better Apps with Value Types](https://developer.apple.com/videos/play/wwdc2015/414/)
- [Swift Performance: Value Types vs Reference Types](https://developer.apple.com/videos/play/wwdc2016/416/)
