---
title: SOLID Principles in Swift
impact: MEDIUM
impactDescription: Improved maintainability, better testability, reduced coupling, enhanced code quality
tags: solid, design-principles, clean-code, architecture, best-practices
---

## SOLID Principles in Swift

Apply SOLID principles to write maintainable, flexible, and testable Swift code that scales well with project complexity.

**Bad Example (Violating SOLID principles):**

```swift
// ❌ Violates Single Responsibility - does too many things
class UserManager {
    func createUser(name: String, email: String) -> User {
        // Validation
        guard !name.isEmpty else { fatalError("Invalid name") }
        guard email.contains("@") else { fatalError("Invalid email") }

        // Database operation
        let user = User(id: UUID().uuidString, name: name, email: email)
        saveToDatabase(user)

        // Email notification
        sendWelcomeEmail(to: email)

        // Logging
        print("User created: \(name)")

        // Analytics
        trackUserCreation(user)

        return user
    }

    private func saveToDatabase(_ user: User) { }
    private func sendWelcomeEmail(to email: String) { }
    private func trackUserCreation(_ user: User) { }
}

// ❌ Violates Open/Closed - must modify class to add new payment methods
class PaymentProcessor {
    func processPayment(amount: Double, method: String) {
        if method == "credit_card" {
            processCreditCard(amount: amount)
        } else if method == "paypal" {
            processPayPal(amount: amount)
        } else if method == "apple_pay" {
            processApplePay(amount: amount)
        }
        // Adding new payment method requires modifying this class
    }

    private func processCreditCard(amount: Double) { }
    private func processPayPal(amount: Double) { }
    private func processApplePay(amount: Double) { }
}

// ❌ Violates Liskov Substitution - subclass changes expected behavior
class Rectangle {
    var width: Double
    var height: Double

    init(width: Double, height: Double) {
        self.width = width
        self.height = height
    }

    func area() -> Double {
        return width * height
    }
}

class Square: Rectangle {
    override var width: Double {
        didSet { height = width }
    }

    override var height: Double {
        didSet { width = height }
    }
}

// Breaks when using Square as Rectangle
func testRectangle(_ rect: Rectangle) {
    rect.width = 5
    rect.height = 10
    assert(rect.area() == 50)  // Fails with Square!
}

// ❌ Violates Interface Segregation - forces implementation of unused methods
protocol Worker {
    func work()
    func eat()
    func sleep()
}

struct Robot: Worker {
    func work() { print("Working") }
    func eat() { }  // Robots don't eat!
    func sleep() { }  // Robots don't sleep!
}

// ❌ Violates Dependency Inversion - depends on concrete implementation
class UserViewController {
    let database = SQLiteDatabase()  // Tight coupling to SQLiteDatabase

    func loadUsers() {
        let users = database.fetchUsers()
        displayUsers(users)
    }

    func displayUsers(_ users: [User]) { }
}

class SQLiteDatabase {
    func fetchUsers() -> [User] {
        return []
    }
}

struct User: Codable {
    let id: String
    let name: String
    let email: String
}
```

**Good Example (Following SOLID principles):**

```swift
// ✅ Single Responsibility Principle - each class has one reason to change
struct User: Codable {
    let id: String
    let name: String
    let email: String
}

// Validates users
struct UserValidator {
    func validate(name: String, email: String) throws {
        guard !name.isEmpty else {
            throw ValidationError.emptyName
        }
        guard email.contains("@") else {
            throw ValidationError.invalidEmail
        }
    }
}

enum ValidationError: Error {
    case emptyName
    case invalidEmail
}

// Stores users
protocol UserRepository {
    func save(_ user: User) async throws
    func find(by id: String) async throws -> User?
}

// Sends notifications
protocol NotificationService {
    func sendWelcomeEmail(to email: String) async throws
}

// Tracks analytics
protocol AnalyticsService {
    func trackUserCreation(_ user: User)
}

// Coordinates user creation using other services
class UserService {
    private let validator: UserValidator
    private let repository: UserRepository
    private let notifications: NotificationService
    private let analytics: AnalyticsService

    init(
        validator: UserValidator,
        repository: UserRepository,
        notifications: NotificationService,
        analytics: AnalyticsService
    ) {
        self.validator = validator
        self.repository = repository
        self.notifications = notifications
        self.analytics = analytics
    }

    func createUser(name: String, email: String) async throws -> User {
        try validator.validate(name: name, email: email)

        let user = User(id: UUID().uuidString, name: name, email: email)
        try await repository.save(user)
        try await notifications.sendWelcomeEmail(to: email)
        analytics.trackUserCreation(user)

        return user
    }
}

// ✅ Open/Closed Principle - open for extension, closed for modification
protocol PaymentMethod {
    func process(amount: Double) async throws
}

struct CreditCardPayment: PaymentMethod {
    let cardNumber: String

    func process(amount: Double) async throws {
        print("Processing $\(amount) via credit card")
    }
}

struct PayPalPayment: PaymentMethod {
    let email: String

    func process(amount: Double) async throws {
        print("Processing $\(amount) via PayPal")
    }
}

struct ApplePayPayment: PaymentMethod {
    let token: String

    func process(amount: Double) async throws {
        print("Processing $\(amount) via Apple Pay")
    }
}

// New payment methods can be added without modifying this class
class PaymentProcessor {
    func process(payment: PaymentMethod, amount: Double) async throws {
        try await payment.process(amount: amount)
    }
}

// ✅ Adding new payment method doesn't require changing existing code
struct CryptoPayment: PaymentMethod {
    let walletAddress: String

    func process(amount: Double) async throws {
        print("Processing $\(amount) via cryptocurrency")
    }
}

// ✅ Liskov Substitution Principle - subtypes must be substitutable
protocol Shape {
    func area() -> Double
}

struct Rectangle2: Shape {
    let width: Double
    let height: Double

    func area() -> Double {
        return width * height
    }
}

struct Square2: Shape {
    let side: Double

    func area() -> Double {
        return side * side
    }
}

// Both work correctly as Shape
func printArea(of shape: Shape) {
    print("Area: \(shape.area())")
}

let rectangle = Rectangle2(width: 5, height: 10)
let square = Square2(side: 5)
printArea(of: rectangle)  // Works correctly
printArea(of: square)     // Works correctly

// ✅ Interface Segregation Principle - clients shouldn't depend on unused interfaces
protocol Workable {
    func work()
}

protocol Eatable {
    func eat()
}

protocol Sleepable {
    func sleep()
}

// Human implements all three
struct Human: Workable, Eatable, Sleepable {
    func work() { print("Working") }
    func eat() { print("Eating") }
    func sleep() { print("Sleeping") }
}

// Robot only implements what it needs
struct Robot2: Workable {
    func work() { print("Robot working") }
}

// Functions depend only on what they need
func makeWork(_ worker: Workable) {
    worker.work()
}

func giveLunchBreak(_ worker: Workable & Eatable) {
    worker.eat()
}

// ✅ Dependency Inversion Principle - depend on abstractions, not concretions
protocol Database {
    func fetchUsers() async throws -> [User]
    func save(_ user: User) async throws
}

// Concrete implementations
class SQLiteDatabase2: Database {
    func fetchUsers() async throws -> [User] {
        print("Fetching from SQLite")
        return []
    }

    func save(_ user: User) async throws {
        print("Saving to SQLite")
    }
}

class FirebaseDatabase: Database {
    func fetchUsers() async throws -> [User] {
        print("Fetching from Firebase")
        return []
    }

    func save(_ user: User) async throws {
        print("Saving to Firebase")
    }
}

// ViewController depends on abstraction (Database protocol)
class UserViewController {
    private let database: Database

    // Dependency injected - easy to test and swap implementations
    init(database: Database) {
        self.database = database
    }

    func loadUsers() async {
        do {
            let users = try await database.fetchUsers()
            displayUsers(users)
        } catch {
            handleError(error)
        }
    }

    func displayUsers(_ users: [User]) {
        print("Displaying \(users.count) users")
    }

    func handleError(_ error: Error) {
        print("Error: \(error)")
    }
}

// Easy to test with mock
class MockDatabase: Database {
    var users: [User] = []
    var saveCallCount = 0

    func fetchUsers() async throws -> [User] {
        return users
    }

    func save(_ user: User) async throws {
        users.append(user)
        saveCallCount += 1
    }
}

// ✅ Combining SOLID principles in a real-world example
protocol DataSource {
    associatedtype Item
    func fetchItems() async throws -> [Item]
}

protocol DataCache {
    associatedtype Item
    func cache(_ items: [Item], key: String)
    func getCached(key: String) -> [Item]?
}

protocol DataLogger {
    func log(_ message: String)
}

// Generic repository following SOLID
class Repository<Source: DataSource, Cache: DataCache>
where Source.Item == Cache.Item {
    private let source: Source
    private let cache: Cache
    private let logger: DataLogger?
    private let cacheKey: String

    init(
        source: Source,
        cache: Cache,
        logger: DataLogger? = nil,
        cacheKey: String
    ) {
        self.source = source
        self.cache = cache
        self.logger = logger
        self.cacheKey = cacheKey
    }

    func getItems(forceRefresh: Bool = false) async throws -> [Source.Item] {
        // Check cache first
        if !forceRefresh, let cached = cache.getCached(key: cacheKey) {
            logger?.log("Returning cached items")
            return cached
        }

        // Fetch from source
        logger?.log("Fetching items from source")
        let items = try await source.fetchItems()

        // Update cache
        cache.cache(items, key: cacheKey)
        logger?.log("Cached \(items.count) items")

        return items
    }
}

// Concrete implementations can be easily swapped
struct APIDataSource: DataSource {
    func fetchItems() async throws -> [String] {
        return ["item1", "item2"]
    }
}

struct MemoryCache: DataCache {
    private var storage: [String: [String]] = [:]

    mutating func cache(_ items: [String], key: String) {
        storage[key] = items
    }

    func getCached(key: String) -> [String]? {
        return storage[key]
    }
}

struct ConsoleLogger: DataLogger {
    func log(_ message: String) {
        print("[LOG] \(message)")
    }
}
```

**Additional Explanation:**

**SOLID Principles Summary:**

**S - Single Responsibility Principle (SRP)**
- A class should have only one reason to change
- Each class should do one thing well
- Separate concerns into different classes

**O - Open/Closed Principle (OCP)**
- Open for extension, closed for modification
- Use protocols and polymorphism to add new behavior
- Don't modify existing code when adding features

**L - Liskov Substitution Principle (LSP)**
- Subtypes must be substitutable for their base types
- Don't change expected behavior in subclasses
- Prefer composition over inheritance when behavior differs

**I - Interface Segregation Principle (ISP)**
- Clients shouldn't depend on methods they don't use
- Split large protocols into smaller, focused ones
- Use protocol composition to combine capabilities

**D - Dependency Inversion Principle (DIP)**
- Depend on abstractions, not concretions
- High-level modules shouldn't depend on low-level modules
- Use dependency injection for flexibility and testability

**Swift-Specific SOLID Applications:**

**Using protocols for DIP:**
```swift
// ✅ Depend on protocol, not concrete type
class ViewModel {
    private let service: DataServiceProtocol

    init(service: DataServiceProtocol) {
        self.service = service
    }
}
```

**Using protocol extensions for OCP:**
```swift
// ✅ Extend without modifying
protocol Drawable {
    func draw()
}

extension Drawable where Self: CustomStringConvertible {
    func drawWithDescription() {
        draw()
        print(description)
    }
}
```

**Using composition for LSP:**
```swift
// ✅ Compose instead of inheriting when behavior differs
struct Bird {
    let canFly: Bool
    let flyingBehavior: FlyingBehavior?
}

protocol FlyingBehavior {
    func fly()
}
```

**Testing Benefits:**
- Protocols make mocking easy
- Dependency injection allows test doubles
- Single responsibility makes unit testing focused
- Loose coupling enables isolated testing

**References:**

- [SOLID Principles of Object-Oriented Design](https://en.wikipedia.org/wiki/SOLID)
- [Protocol-Oriented Programming (WWDC 2015)](https://developer.apple.com/videos/play/wwdc2015/408/)
- [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/)
