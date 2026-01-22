---
title: Property Wrapper Utilization
impact: LOW
impactDescription: Reduced boilerplate, improved code reusability, cleaner property declarations
tags: property-wrappers, attributes, swift-features, code-reuse
---

## Property Wrapper Utilization

Use property wrappers to encapsulate common property patterns and reduce boilerplate code while maintaining type safety and clarity.

**Bad Example (Repetitive property logic):**

```swift
// ❌ Repeating validation logic across properties
struct Product {
    private var _price: Double = 0
    var price: Double {
        get { _price }
        set {
            // Validation repeated for each property
            _price = max(0, newValue)
        }
    }

    private var _quantity: Int = 0
    var quantity: Int {
        get { _quantity }
        set {
            _quantity = max(0, newValue)
        }
    }

    private var _discount: Double = 0
    var discount: Double {
        get { _discount }
        set {
            _discount = min(max(0, newValue), 100)
        }
    }
}

// ❌ UserDefaults boilerplate repeated everywhere
class Settings {
    var username: String {
        get { UserDefaults.standard.string(forKey: "username") ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: "username") }
    }

    var isNotificationsEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: "isNotificationsEnabled") }
        set { UserDefaults.standard.set(newValue, forKey: "isNotificationsEnabled") }
    }

    var theme: String {
        get { UserDefaults.standard.string(forKey: "theme") ?? "light" }
        set { UserDefaults.standard.set(newValue, forKey: "theme") }
    }
}

// ❌ Thread safety code repeated for each property
class DataStore {
    private var _items: [String] = []
    private let queue = DispatchQueue(label: "datastore.items")

    var items: [String] {
        get { queue.sync { _items } }
        set { queue.async { self._items = newValue } }
    }

    private var _count: Int = 0
    private let countQueue = DispatchQueue(label: "datastore.count")

    var count: Int {
        get { countQueue.sync { _count } }
        set { countQueue.async { self._count = newValue } }
    }
}

// ❌ Lazy initialization boilerplate
class ViewController {
    private var _imageLoader: ImageLoader?
    var imageLoader: ImageLoader {
        if let loader = _imageLoader {
            return loader
        }
        let loader = ImageLoader()
        _imageLoader = loader
        return loader
    }
}

class ImageLoader { }
```

**Good Example (Using property wrappers):**

```swift
// ✅ Property wrapper for clamping values to a range
@propertyWrapper
struct Clamped<Value: Comparable> {
    private var value: Value
    private let range: ClosedRange<Value>

    var wrappedValue: Value {
        get { value }
        set { value = min(max(range.lowerBound, newValue), range.upperBound) }
    }

    init(wrappedValue: Value, _ range: ClosedRange<Value>) {
        self.range = range
        self.value = min(max(range.lowerBound, wrappedValue), range.upperBound)
    }
}

struct Product {
    @Clamped(0...Double.infinity) var price: Double = 0
    @Clamped(0...Int.max) var quantity: Int = 0
    @Clamped(0...100) var discount: Double = 0
}

// Usage
var product = Product()
product.price = -10     // Actually sets to 0
product.discount = 150  // Actually sets to 100

// ✅ Property wrapper for UserDefaults
@propertyWrapper
struct UserDefault<Value> {
    let key: String
    let defaultValue: Value
    let storage: UserDefaults

    var wrappedValue: Value {
        get {
            storage.object(forKey: key) as? Value ?? defaultValue
        }
        set {
            storage.set(newValue, forKey: key)
        }
    }

    init(wrappedValue: Value, key: String, storage: UserDefaults = .standard) {
        self.key = key
        self.defaultValue = wrappedValue
        self.storage = storage
    }
}

class Settings {
    @UserDefault(key: "username") var username: String = ""
    @UserDefault(key: "isNotificationsEnabled") var isNotificationsEnabled: Bool = false
    @UserDefault(key: "theme") var theme: String = "light"
}

// ✅ Property wrapper for thread-safe access
@propertyWrapper
struct Atomic<Value> {
    private var value: Value
    private let lock = NSLock()

    var wrappedValue: Value {
        get {
            lock.lock()
            defer { lock.unlock() }
            return value
        }
        set {
            lock.lock()
            defer { lock.unlock() }
            value = newValue
        }
    }

    init(wrappedValue: Value) {
        self.value = wrappedValue
    }
}

class DataStore {
    @Atomic var items: [String] = []
    @Atomic var count: Int = 0
}

// Thread-safe usage
let store = DataStore()
DispatchQueue.concurrentPerform(iterations: 100) { i in
    store.items.append("Item \(i)")
}

// ✅ Property wrapper for trimming strings
@propertyWrapper
struct Trimmed {
    private var value: String = ""

    var wrappedValue: String {
        get { value }
        set { value = newValue.trimmingCharacters(in: .whitespacesAndNewlines) }
    }

    init(wrappedValue: String) {
        self.wrappedValue = wrappedValue
    }
}

struct User {
    @Trimmed var name: String = ""
    @Trimmed var email: String = ""
}

var user = User()
user.name = "  John Doe  "
print(user.name)  // "John Doe" (no spaces)

// ✅ Property wrapper with projected value
@propertyWrapper
struct Capitalized {
    private var value: String = ""

    var wrappedValue: String {
        get { value }
        set { value = newValue.capitalized }
    }

    // Projected value provides the original input
    var projectedValue: String {
        value
    }

    init(wrappedValue: String) {
        self.wrappedValue = wrappedValue
    }
}

struct Article {
    @Capitalized var title: String = ""
}

var article = Article()
article.title = "hello world"
print(article.title)   // "Hello World"
print(article.$title)  // Access projected value: "Hello World"

// ✅ Property wrapper for validation
@propertyWrapper
struct Validated<Value> {
    private var value: Value
    private let validator: (Value) -> Bool

    var wrappedValue: Value {
        get { value }
        set {
            if validator(newValue) {
                value = newValue
            }
        }
    }

    init(wrappedValue: Value, validator: @escaping (Value) -> Bool) {
        self.validator = validator
        self.value = wrappedValue
        // Ensure initial value is valid
        if !validator(wrappedValue) {
            fatalError("Initial value is invalid")
        }
    }
}

struct Account {
    @Validated(validator: { $0.contains("@") })
    var email: String = "user@example.com"

    @Validated(validator: { $0.count >= 8 })
    var password: String = "password123"
}

// ✅ Property wrapper for lazy initialization
@propertyWrapper
struct Lazy<Value> {
    private var value: Value?
    private let initializer: () -> Value

    var wrappedValue: Value {
        mutating get {
            if let value = value {
                return value
            }
            let newValue = initializer()
            value = newValue
            return newValue
        }
        set {
            value = newValue
        }
    }

    init(wrappedValue initializer: @autoclosure @escaping () -> Value) {
        self.initializer = initializer
    }
}

struct ViewModel {
    @Lazy var networkService = NetworkService()
    @Lazy var database = Database()
}

class NetworkService { }
class Database { }

// ✅ Property wrapper for expiring cached values
@propertyWrapper
struct Cached<Value> {
    private var value: Value?
    private var timestamp: Date?
    private let duration: TimeInterval
    private let loader: () -> Value

    var wrappedValue: Value {
        mutating get {
            if let value = value,
               let timestamp = timestamp,
               Date().timeIntervalSince(timestamp) < duration {
                return value
            }

            let newValue = loader()
            self.value = newValue
            self.timestamp = Date()
            return newValue
        }
        set {
            value = newValue
            timestamp = Date()
        }
    }

    init(wrappedValue loader: @escaping () -> Value, duration: TimeInterval) {
        self.loader = loader
        self.duration = duration
    }
}

class APIClient {
    @Cached(duration: 300) var userProfile = fetchUserProfile()

    func fetchUserProfile() -> Profile {
        print("Fetching profile from API")
        return Profile(name: "John")
    }
}

struct Profile {
    let name: String
}

// ✅ Combining multiple property wrappers
struct Form {
    @Trimmed @Capitalized var firstName: String = ""
    @Trimmed var email: String = ""
    @Clamped(18...120) var age: Int = 18
}

var form = Form()
form.firstName = "  john  "  // Becomes "John" (trimmed and capitalized)
form.age = 200               // Becomes 120 (clamped)

// ✅ Property wrapper with generic constraints
@propertyWrapper
struct NonEmpty<Value: Collection> {
    private var value: Value

    var wrappedValue: Value {
        get { value }
        set {
            if !newValue.isEmpty {
                value = newValue
            }
        }
    }

    init(wrappedValue: Value) {
        self.value = wrappedValue
        assert(!wrappedValue.isEmpty, "Initial value cannot be empty")
    }
}

struct Post {
    @NonEmpty var title: String = "Untitled"
    @NonEmpty var tags: [String] = ["general"]
}

// ✅ Property wrapper for copying on write
@propertyWrapper
struct CopyOnWrite<Value: Copyable> {
    private var storage: Value

    var wrappedValue: Value {
        get { storage }
        set { storage = newValue.copy() }
    }

    init(wrappedValue: Value) {
        self.storage = wrappedValue
    }
}

protocol Copyable {
    func copy() -> Self
}

class Buffer: Copyable {
    var data: [Int]

    init(data: [Int]) {
        self.data = data
    }

    func copy() -> Buffer {
        return Buffer(data: data)
    }
}

struct Document {
    @CopyOnWrite var buffer: Buffer = Buffer(data: [])
}

// ✅ Property wrapper for publishing changes (similar to @Published)
@propertyWrapper
struct Observable<Value> {
    private var value: Value
    var onChange: ((Value) -> Void)?

    var wrappedValue: Value {
        get { value }
        set {
            value = newValue
            onChange?(newValue)
        }
    }

    var projectedValue: Observable<Value> {
        get { self }
        set { self = newValue }
    }

    init(wrappedValue: Value) {
        self.value = wrappedValue
    }
}

class ObservableViewModel {
    @Observable var username: String = ""

    init() {
        // Subscribe to changes
        $username.onChange = { newValue in
            print("Username changed to: \(newValue)")
        }
    }
}
```

**Additional Explanation:**

**Property Wrapper Basics:**

A property wrapper is defined with the `@propertyWrapper` attribute and must have a `wrappedValue` property:

```swift
@propertyWrapper
struct MyWrapper<T> {
    private var value: T

    var wrappedValue: T {
        get { value }
        set { value = newValue }
    }

    init(wrappedValue: T) {
        self.value = wrappedValue
    }
}
```

**Projected Value:**

Use `projectedValue` to expose additional functionality:

```swift
@propertyWrapper
struct Wrapper {
    var wrappedValue: String
    var projectedValue: Int {
        wrappedValue.count
    }
}

struct Example {
    @Wrapper var text: String = "Hello"
}

let example = Example()
print(example.text)   // "Hello" (wrappedValue)
print(example.$text)  // 5 (projectedValue)
```

**When to Use Property Wrappers:**

- Repeated validation logic
- Common transformations (trimming, clamping, etc.)
- Storage patterns (UserDefaults, Keychain)
- Thread safety requirements
- Lazy initialization
- Caching strategies
- Observable properties

**When NOT to Use:**

- One-off custom logic
- When clarity suffers from abstraction
- When debugging becomes difficult
- Simple properties without special behavior

**Built-in Property Wrappers:**

Swift and SwiftUI provide several built-in property wrappers:
- `@State`, `@Binding`, `@ObservedObject` (SwiftUI)
- `@Published` (Combine)
- `@MainActor` (Swift Concurrency)
- `@Environment` (SwiftUI)

**Common Patterns:**

**Validation:**
```swift
@Validated(validator: { $0 > 0 }) var positiveNumber: Int = 1
```

**Transformation:**
```swift
@Trimmed @Capitalized var name: String = ""
```

**Storage:**
```swift
@UserDefault(key: "setting") var setting: Bool = false
```

**Thread Safety:**
```swift
@Atomic var sharedData: [String] = []
```

**Best Practices:**

- Keep property wrappers simple and focused
- Document behavior clearly
- Use generic constraints when appropriate
- Provide sensible default values
- Consider performance implications
- Test edge cases thoroughly
- Use projected values for additional context
- Compose multiple wrappers when needed

**References:**

- [Swift Property Wrappers Documentation](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/properties/#Property-Wrappers)
- [Swift Evolution: Property Wrappers](https://github.com/apple/swift-evolution/blob/main/proposals/0258-property-wrappers.md)
- [WWDC: Data Essentials in SwiftUI](https://developer.apple.com/videos/play/wwdc2020/10040/)
