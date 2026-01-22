---
title: Safe Data Transfer with Sendable Protocol
impact: HIGH
impactDescription: Safe data transfer across concurrency boundaries, compile-time safety
tags: concurrency, sendable, data-safety, actor, thread-safety
---

## Safe Data Transfer with Sendable Protocol

Use the Sendable protocol to safely transfer data across concurrency domains.

**Bad Example (Sendable violations):**

```swift
// ❌ Mutable reference types are not Sendable
class UserData {  // ⚠️ Not Sendable
    var name: String
    var age: Int

    init(name: String, age: Int) {
        self.name = name
        self.age = age
    }
}

actor UserManager {
    func updateUser(_ user: UserData) {  // ⚠️ Warning: UserData is not Sendable
        // user can be accessed concurrently from multiple threads
    }
}

// ❌ NSObject-based class (not Sendable)
class LegacyData: NSObject {
    var value: Int = 0
}

func processData(_ data: LegacyData) async {
    await Task.detached {
        // ❌ Data race possible
        data.value += 1
    }.value
}
```

**Good Example (using Sendable):**

```swift
// ✅ Value types are automatically Sendable
struct User: Sendable {
    let id: UUID
    let name: String
    let age: Int
}

actor UserManager {
    func updateUser(_ user: User) {  // ✅ Safe: User is Sendable
        // user is a copy, so it's safe
    }
}

// ✅ Immutable classes are Sendable
final class Configuration: Sendable {
    let apiKey: String
    let baseURL: URL

    init(apiKey: String, baseURL: URL) {
        self.apiKey = apiKey
        self.baseURL = baseURL
    }
}

// ✅ @unchecked Sendable (use with caution)
final class ThreadSafeCache: @unchecked Sendable {
    private let lock = NSLock()
    private var storage: [String: Any] = [:]

    func get(_ key: String) -> Any? {
        lock.lock()
        defer { lock.unlock() }
        return storage[key]
    }

    func set(_ value: Any, for key: String) {
        lock.lock()
        defer { lock.unlock() }
        storage[key] = value
    }
}

// ✅ Actors are automatically Sendable
actor DataStore: Sendable {  // Sendable declaration is optional
    private var data: [String: Int] = [:]

    func save(_ value: Int, for key: String) {
        data[key] = value
    }
}

// ✅ Sendable constraint in generics
func processConcurrently<T: Sendable>(_ items: [T]) async -> [T] {
    await withTaskGroup(of: T.self) { group in
        for item in items {
            group.addTask {
                return item  // Safe because T is Sendable
            }
        }

        var results: [T] = []
        for await result in group {
            results.append(result)
        }
        return results
    }
}

// ✅ Requiring Sendable in closures
func performAsync(_ operation: @Sendable @escaping () -> Void) {
    Task.detached {
        operation()  // Only Sendable closures allowed
    }
}

// ✅ Enums can also be Sendable
enum Result<T: Sendable>: Sendable {
    case success(T)
    case failure(Error)
}

// ✅ Sendable collections
struct Message: Sendable {
    let id: UUID
    let content: String
}

actor MessageQueue {
    private var messages: [Message] = []  // [Message] is Sendable

    func enqueue(_ message: Message) {
        messages.append(message)
    }

    func dequeue() -> Message? {
        return messages.isEmpty ? nil : messages.removeFirst()
    }
}

// ✅ Conditional Sendable
struct Container<T> {
    let value: T
}

// Container is Sendable if T is Sendable
extension Container: Sendable where T: Sendable {}

// ✅ Protecting mutable state with Actor
final class DataManager {
    private let dataStore: DataStore  // Actor

    init(dataStore: DataStore) {
        self.dataStore = dataStore
    }

    func updateData(_ value: Int, for key: String) async {
        await dataStore.save(value, for: key)
    }
}

// ✅ Sendable closures in Task
@MainActor
class ViewModel {
    var count = 0

    func increment() {
        Task {
            // ❌ Capturing self violates Sendable
            // self.count += 1
        }

        // ✅ Safe transfer with value copy
        let currentCount = count
        Task {
            print(currentCount)  // Sendable
        }
    }
}

// ✅ Converting to Sendable type
struct UserDTO: Sendable {
    let id: UUID
    let name: String
    let email: String
}

class UserEntity {  // Non-Sendable
    var id: UUID
    var name: String
    var email: String

    init(id: UUID, name: String, email: String) {
        self.id = id
        self.name = name
        self.email = email
    }

    // ✅ Convert to Sendable type
    func toDTO() -> UserDTO {
        return UserDTO(id: id, name: name, email: email)
    }
}

actor UserRepository {
    func saveUser(_ user: UserDTO) {  // Sendable
        // Save logic
    }
}

// Usage
let entity = UserEntity(id: UUID(), name: "John", email: "john@example.com")
let dto = entity.toDTO()

Task {
    let repo = UserRepository()
    await repo.saveUser(dto)  // ✅ Safe
}
```

**Additional Explanation:**

**What is Sendable?**
- Types that can be safely transferred across concurrency domains
- Compiler verifies safety at compile time
- More strictly enforced in Swift 6

**Automatically Sendable types:**
1. Value types (struct, enum) - if all properties are Sendable
2. Actors
3. Basic types like Int, String, Bool
4. @Sendable closures

**Non-Sendable types:**
1. Mutable reference types (class)
2. NSObject-inheriting classes
3. Global mutable state

**When to use @unchecked Sendable:**
- When internal synchronization is guaranteed but compiler can't verify
- When thread safety is ensured with NSLock, DispatchQueue, etc.
- Caution: Developer is responsible for safety

**Changes in Swift 6:**
```swift
// Swift 5: Only warnings
// Swift 6: Treated as errors

class NonSendable {
    var value: Int = 0
}

actor Storage {
    // Compile error in Swift 6
    func store(_ data: NonSendable) {
        // ...
    }
}
```

**Important Notes:**
- Use @unchecked Sendable carefully
- Prefer value types when possible
- Protect mutable state with Actors
- Consider Sendable constraints in generics

**References:**

- [Swift Sendable Proposal](https://github.com/apple/swift-evolution/blob/main/proposals/0302-concurrent-value-and-concurrent-closures.md)
- [WWDC: Eliminate data races using Swift Concurrency](https://developer.apple.com/videos/play/wwdc2022/110351/)
- [Swift Concurrency Roadmap](https://forums.swift.org/t/swift-concurrency-roadmap/41611)
