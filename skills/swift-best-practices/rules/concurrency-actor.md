---
title: Concurrency Management with Actors
impact: HIGH
impactDescription: Data race prevention, thread safety guarantee
tags: concurrency, actor, data-race, thread-safety, swift-concurrency
---

## Concurrency Management with Actors

Use actors to safely manage shared mutable state and prevent data races.

**Bad Example (data races occur):**

```swift
// ❌ Multiple threads can access simultaneously
class Counter {
    var value: Int = 0

    func increment() {
        value += 1  // Data race!
    }
}

let counter = Counter()
DispatchQueue.concurrentPerform(iterations: 1000) { _ in
    counter.increment()  // Multiple threads accessing simultaneously
}
print(counter.value)  // Expected: 1000, Actual: ??? ❌

// ❌ Manual lock management (complex and error-prone)
class ThreadSafeCounter {
    private var value: Int = 0
    private let lock = NSLock()

    func increment() {
        lock.lock()
        defer { lock.unlock() }
        value += 1
    }

    func getValue() -> Int {
        lock.lock()
        defer { lock.unlock() }
        return value
    }
}
```

**Good Example (using Actor):**

```swift
// ✅ Automatic synchronization with Actor
actor Counter {
    var value: Int = 0

    func increment() {
        value += 1  // Actor automatically serializes
    }

    func getValue() -> Int {
        return value
    }
}

// Usage
let counter = Counter()
await withTaskGroup(of: Void.self) { group in
    for _ in 0..<1000 {
        group.addTask {
            await counter.increment()  // Safe access
        }
    }
}
let finalValue = await counter.getValue()
print(finalValue)  // Always 1000 ✅

// ✅ Using Actor for network cache
actor ImageCache {
    private var cache: [URL: UIImage] = [:]
    private var inProgressTasks: [URL: Task<UIImage?, Error>] = [:]

    func getImage(for url: URL) async throws -> UIImage? {
        // Check cache
        if let cached = cache[url] {
            return cached
        }

        // Check in-progress tasks
        if let existingTask = inProgressTasks[url] {
            return try await existingTask.value
        }

        // Start new download
        let task = Task {
            try await downloadImage(from: url)
        }
        inProgressTasks[url] = task

        do {
            let image = try await task.value
            cache[url] = image
            inProgressTasks[url] = nil
            return image
        } catch {
            inProgressTasks[url] = nil
            throw error
        }
    }

    func clearCache() {
        cache.removeAll()
    }

    nonisolated func downloadImage(from url: URL) async throws -> UIImage? {
        let (data, _) = try await URLSession.shared.data(from: url)
        return UIImage(data: data)
    }
}

// ✅ UI synchronization with MainActor
@MainActor
class ViewModel: ObservableObject {
    @Published var items: [Item] = []
    @Published var isLoading = false

    // Runs on MainActor
    func loadData() async {
        isLoading = true

        let items = await fetchItems()

        // Automatically on main thread
        self.items = items
        self.isLoading = false
    }

    // Run in background with nonisolated
    nonisolated func fetchItems() async -> [Item] {
        // Network request
        return []
    }
}

// ✅ Communication between Actors
actor Database {
    private var data: [String: Any] = [:]

    func save(_ value: Any, for key: String) {
        data[key] = value
    }

    func get(_ key: String) -> Any? {
        return data[key]
    }
}

actor NetworkManager {
    let database: Database

    init(database: Database) {
        self.database = database
    }

    func fetchAndSave(url: URL) async throws {
        let data = try await URLSession.shared.data(from: url).0

        // ✅ Calling another Actor (await required)
        await database.save(data, for: url.absoluteString)
    }
}

// ✅ Providing synchronous functions with nonisolated
actor DataProcessor {
    private var cache: [String: Data] = [:]

    func process(_ data: Data) async -> Data {
        // Asynchronous processing
        return data
    }

    // ✅ nonisolated is possible if state is not modified
    nonisolated func formatURL(_ url: URL) -> String {
        return url.absoluteString
    }
}

// ✅ Safe data transfer with Sendable protocol
struct User: Sendable {  // Sendable because it's a value type
    let id: UUID
    let name: String
}

actor UserManager {
    private var users: [UUID: User] = [:]

    func addUser(_ user: User) {
        users[user.id] = user  // Safe because User is Sendable
    }

    func getUser(id: UUID) -> User? {
        return users[id]
    }
}
```

**Additional Explanation:**

**When to use Actors:**
- When there's shared mutable state
- When concurrent access from multiple Tasks is needed
- When data races must be prevented
- For caches, singletons, state management objects

**MainActor:**
- UI updates must always be on MainActor
- Isolate classes/functions with `@MainActor` attribute
- SwiftUI's `@Observable` is automatically MainActor

**Actor vs Class:**
```swift
// Class: Data races possible
class UnsafeCache {
    var data: [String: Int] = [:]  // ⚠️ Concurrent access risk
}

// Actor: Automatically safe
actor SafeCache {
    var data: [String: Int] = [:]  // ✅ Actor protects
}
```

**Performance Considerations:**
- Actor calls have slight overhead
- Use actors only where needed
- Remove unnecessary waiting with nonisolated functions
- Consider nonisolated for read-only operations

**Important Notes:**
- Actor internal properties should be private (recommended)
- Actor method calls require await (from outside)
- Inside actor, access without await is possible
- Only Sendable types can cross actor boundaries

**References:**

- [Swift Actors Proposal](https://github.com/apple/swift-evolution/blob/main/proposals/0306-actors.md)
- [WWDC: Protect mutable state with Swift actors](https://developer.apple.com/videos/play/wwdc2021/10133/)
- [WWDC: Eliminate data races using Swift Concurrency](https://developer.apple.com/videos/play/wwdc2022/110351/)
