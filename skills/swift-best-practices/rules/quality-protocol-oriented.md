---
title: Protocol-Oriented Programming
impact: MEDIUM
impactDescription: Improved code flexibility, better testability, enhanced composition over inheritance
tags: protocol-oriented, protocols, composition, default-implementation, pop
---

## Protocol-Oriented Programming

Favor protocol-oriented design over class inheritance to create flexible, composable, and testable Swift code that works with both value and reference types.

**Bad Example (Inheritance-heavy design):**

```swift
// ❌ Deep inheritance hierarchy - rigid and hard to compose
class Vehicle {
    var speed: Double = 0

    func accelerate() {
        speed += 10
    }

    func decelerate() {
        speed -= 10
    }
}

class LandVehicle: Vehicle {
    var wheelCount: Int = 4

    func drive() {
        print("Driving on land")
    }
}

class Car: LandVehicle {
    var passengerCapacity: Int = 5
}

class Truck: LandVehicle {
    var cargoCapacity: Double = 1000
}

// ❌ Can't make a struct or enum conform to class-based hierarchy
// ❌ Can't combine capabilities (e.g., amphibious vehicle)
// ❌ Difficult to test - requires subclassing

// ❌ Forced to use classes even for simple value types
class Point {
    var x: Double
    var y: Double

    init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

// ❌ Single protocol doing too much
protocol DataManager {
    func fetchData() -> Data
    func saveData(_ data: Data)
    func deleteData()
    func validateData(_ data: Data) -> Bool
    func transformData(_ data: Data) -> Data
    func uploadData(_ data: Data)
}
```

**Good Example (Protocol-oriented design):**

```swift
// ✅ Small, focused protocols (Interface Segregation)
protocol Acceleratable {
    var speed: Double { get set }
    mutating func accelerate()
}

protocol Drivable {
    func drive()
}

protocol CargoCarrying {
    var cargoCapacity: Double { get }
}

protocol PassengerCarrying {
    var passengerCapacity: Int { get }
}

// ✅ Default implementations via protocol extensions
extension Acceleratable {
    mutating func accelerate() {
        speed += 10
    }

    mutating func decelerate() {
        speed -= 10
    }
}

// ✅ Compose protocols to build complex types
struct Car: Acceleratable, Drivable, PassengerCarrying {
    var speed: Double = 0
    var passengerCapacity: Int = 5

    func drive() {
        print("Driving car at \(speed) km/h")
    }
}

struct Truck: Acceleratable, Drivable, CargoCarrying {
    var speed: Double = 0
    var cargoCapacity: Double = 1000

    func drive() {
        print("Driving truck with \(cargoCapacity)kg capacity")
    }
}

// ✅ Mix capabilities flexibly
struct AmphibiousVehicle: Acceleratable, Drivable, Swimmable {
    var speed: Double = 0

    func drive() {
        print("Driving on land")
    }

    func swim() {
        print("Swimming in water")
    }
}

protocol Swimmable {
    func swim()
}

// ✅ Works with value types (structs)
struct Bicycle: Acceleratable, Drivable {
    var speed: Double = 0

    func drive() {
        print("Riding bicycle")
    }

    // Can override default implementation
    mutating func accelerate() {
        speed += 5  // Bicycles accelerate slower
    }
}

// ✅ Protocol inheritance for hierarchical relationships
protocol Vehicle {
    var speed: Double { get set }
}

protocol LandVehicle: Vehicle {
    var wheelCount: Int { get }
}

protocol AerialVehicle: Vehicle {
    var altitude: Double { get set }
}

// ✅ Protocol composition for function parameters
func race<T: Acceleratable & Drivable>(_ vehicle: T) {
    var racer = vehicle
    racer.accelerate()
    racer.drive()
}

// ✅ Separate protocols for different concerns
protocol DataFetching {
    func fetchData() async throws -> Data
}

protocol DataSaving {
    func saveData(_ data: Data) async throws
}

protocol DataValidating {
    func validateData(_ data: Data) -> Bool
}

// ✅ Compose only what you need
struct UserRepository: DataFetching, DataSaving {
    func fetchData() async throws -> Data {
        // Fetch implementation
        return Data()
    }

    func saveData(_ data: Data) async throws {
        // Save implementation
    }
}

struct ReadOnlyCache: DataFetching {
    func fetchData() async throws -> Data {
        // Read-only cache implementation
        return Data()
    }
}

// ✅ Protocol-oriented dependency injection
protocol NetworkService {
    func request(_ endpoint: String) async throws -> Data
}

protocol StorageService {
    func save(_ data: Data, key: String) async throws
    func load(key: String) async throws -> Data
}

struct APIClient: NetworkService {
    func request(_ endpoint: String) async throws -> Data {
        // Real network request
        return Data()
    }
}

struct MockNetworkService: NetworkService {
    func request(_ endpoint: String) async throws -> Data {
        // Mock data for testing
        return Data()
    }
}

class UserManager {
    private let network: NetworkService
    private let storage: StorageService

    init(network: NetworkService, storage: StorageService) {
        self.network = network
        self.storage = storage
    }

    func loadUser() async throws -> User {
        let data = try await network.request("/user")
        try await storage.save(data, key: "user")
        return try JSONDecoder().decode(User.self, from: data)
    }
}

struct User: Codable {
    let id: String
    let name: String
}

// ✅ Conditional conformance for generic types
protocol Summable {
    static func +(lhs: Self, rhs: Self) -> Self
}

extension Int: Summable {}
extension Double: Summable {}
extension String: Summable {}

struct Pair<T> {
    var first: T
    var second: T
}

// Only when T is Summable, Pair becomes Summable
extension Pair: Summable where T: Summable {
    static func +(lhs: Pair<T>, rhs: Pair<T>) -> Pair<T> {
        return Pair(
            first: lhs.first + rhs.first,
            second: lhs.second + rhs.second
        )
    }
}

let intPairs = Pair(first: 1, second: 2) + Pair(first: 3, second: 4)
// intPairs.first == 4, intPairs.second == 6

// ✅ Protocol-oriented factory pattern
protocol ViewModelFactory {
    associatedtype ViewModel
    func makeViewModel() -> ViewModel
}

struct UserViewModelFactory: ViewModelFactory {
    let user: User

    func makeViewModel() -> UserViewModel {
        return UserViewModel(user: user)
    }
}

struct UserViewModel {
    let user: User
}

// ✅ Protocols with associated types for generic constraints
protocol Repository {
    associatedtype Entity
    associatedtype ID

    func find(by id: ID) async throws -> Entity
    func save(_ entity: Entity) async throws
    func delete(by id: ID) async throws
}

struct UserRepository2: Repository {
    typealias Entity = User
    typealias ID = String

    func find(by id: String) async throws -> User {
        // Implementation
        return User(id: id, name: "Test")
    }

    func save(_ entity: User) async throws {
        // Implementation
    }

    func delete(by id: String) async throws {
        // Implementation
    }
}

// ✅ Protocol extension with constraints
protocol Collection2 {
    associatedtype Element
    var elements: [Element] { get }
}

extension Collection2 where Element: Equatable {
    func contains(_ element: Element) -> Bool {
        return elements.contains(element)
    }
}

extension Collection2 where Element: Comparable {
    func sorted() -> [Element] {
        return elements.sorted()
    }
}

struct NumberCollection: Collection2 {
    let elements: [Int]
}

let numbers = NumberCollection(elements: [3, 1, 2])
let sorted = numbers.sorted()  // Available because Int is Comparable
let hasTwo = numbers.contains(2)  // Available because Int is Equatable
```

**Additional Explanation:**

**Protocol-Oriented Programming Principles:**

1. **Protocol First**: Start with protocols that define capabilities
2. **Composition Over Inheritance**: Combine protocols rather than deep hierarchies
3. **Value Semantics**: Prefer structs with protocols over classes
4. **Protocol Extensions**: Provide default implementations
5. **Small Protocols**: Keep protocols focused (Single Responsibility)

**When to use Protocols vs Classes:**

**Use Protocols when:**
- You need value semantics
- You want composition of capabilities
- You need to work with different types (structs, enums, classes)
- You want better testability with dependency injection
- You need flexibility to mix and match capabilities

**Use Classes when:**
- You need reference semantics
- You need inheritance for actual "is-a" relationships
- You need deinitializers
- Working with Objective-C interoperability

**Protocol Extension Guidelines:**

```swift
// ✅ Default implementation
extension Acceleratable {
    mutating func accelerate() {
        speed += 10
    }
}

// ✅ Constrained extension
extension Acceleratable where Self: Drivable {
    func accelerateAndDrive() {
        accelerate()
        drive()
    }
}

// ✅ Adding computed properties
extension Acceleratable {
    var isMoving: Bool {
        speed > 0
    }
}
```

**Protocol Composition Patterns:**

```swift
// Multiple protocols in one type
func transport<T>(_ vehicle: T) where T: Acceleratable & Drivable & PassengerCarrying {
    // Can use all three protocol capabilities
}

// Using typealias for complex compositions
typealias TransportVehicle = Acceleratable & Drivable & PassengerCarrying

func transport2(_ vehicle: TransportVehicle) {
    // Cleaner signature
}
```

**Testing Benefits:**

```swift
// ✅ Easy to mock with protocols
class MockStorageService: StorageService {
    var savedData: [String: Data] = [:]

    func save(_ data: Data, key: String) async throws {
        savedData[key] = data
    }

    func load(key: String) async throws -> Data {
        guard let data = savedData[key] else {
            throw StorageError.notFound
        }
        return data
    }
}

enum StorageError: Error {
    case notFound
}

// Easy to test with mock
let mock = MockStorageService()
let manager = UserManager(network: MockNetworkService(), storage: mock)
```

**Best Practices:**
- Keep protocols small and focused
- Use protocol extensions for default implementations
- Prefer protocol composition over inheritance
- Use associated types for generic protocols
- Make protocols testable by design
- Use `where` clauses for constrained extensions
- Avoid protocol bloat - split large protocols

**References:**

- [Protocol-Oriented Programming in Swift (WWDC 2015)](https://developer.apple.com/videos/play/wwdc2015/408/)
- [Swift Protocols Documentation](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/protocols/)
- [Building Better Apps with Value Types (WWDC 2015)](https://developer.apple.com/videos/play/wwdc2015/414/)
