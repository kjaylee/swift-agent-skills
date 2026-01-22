---
title: async/await Best Practices
impact: HIGH
impactDescription: Improved code readability, data race prevention, performance improvements
tags: concurrency, async-await, swift-concurrency, task
---

## async/await Best Practices

Use Swift Concurrency's async/await correctly to write safe and efficient asynchronous code.

**Bad Example (legacy patterns):**

```swift
// ❌ Callback hell
func fetchUserData(completion: @escaping (Result<User, Error>) -> Void) {
    fetchUserID { result in
        switch result {
        case .success(let userID):
            fetchUserProfile(userID: userID) { result in
                switch result {
                case .success(let profile):
                    fetchUserSettings(userID: userID) { result in
                        switch result {
                        case .success(let settings):
                            let user = User(id: userID, profile: profile, settings: settings)
                            completion(.success(user))
                        case .failure(let error):
                            completion(.failure(error))
                        }
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        case .failure(let error):
            completion(.failure(error))
        }
    }
}

// ❌ Blocking work on MainActor
@MainActor
class ViewModel: ObservableObject {
    func loadData() {
        // ❌ Heavy work on UI thread
        let data = performHeavyComputation()  // UI blocked!
        updateUI(with: data)
    }
}
```

**Good Example (using async/await):**

```swift
// ✅ Clean async/await chain
func fetchUserData() async throws -> User {
    let userID = try await fetchUserID()

    // ✅ Parallel execution
    async let profile = fetchUserProfile(userID: userID)
    async let settings = fetchUserSettings(userID: userID)

    return try await User(id: userID, profile: profile, settings: settings)
}

// ✅ Separating MainActor and background work
@MainActor
class ViewModel: ObservableObject {
    @Published var data: [Item] = []
    @Published var isLoading = false

    func loadData() async {
        isLoading = true
        defer { isLoading = false }

        do {
            // ✅ Heavy work in background
            let items = try await performHeavyComputation()

            // ✅ Automatically runs on main thread (@MainActor)
            self.data = items
        } catch {
            handleError(error)
        }
    }

    // Run in background with nonisolated
    nonisolated func performHeavyComputation() async throws -> [Item] {
        // Heavy work
        try await Task.sleep(nanoseconds: 1_000_000_000)
        return []
    }

    private func handleError(_ error: Error) {
        // Error handling
    }
}

// ✅ Dynamic parallel processing with Task group
func fetchMultipleUsers(ids: [UUID]) async throws -> [User] {
    try await withThrowingTaskGroup(of: User.self) { group in
        // Start all requests in parallel
        for id in ids {
            group.addTask {
                try await self.fetchUser(id: id)
            }
        }

        // Collect results
        var users: [User] = []
        for try await user in group {
            users.append(user)
        }
        return users
    }
}

// ✅ Task cancellation handling
class DataLoader {
    private var loadTask: Task<Data, Error>?

    func loadData(from url: URL) async throws -> Data {
        // Cancel previous task
        loadTask?.cancel()

        let task = Task {
            try await URLSession.shared.data(from: url).0
        }
        loadTask = task

        return try await task.value
    }

    func cancelLoading() {
        loadTask?.cancel()
    }
}

// ✅ MainActor transition
func updateUI() async {
    // Background work
    let result = await performBackgroundWork()

    // ✅ Explicitly switch to main thread
    await MainActor.run {
        // UI update
        self.label.text = result
    }
}

nonisolated func performBackgroundWork() async -> String {
    // Background work
    return "Result"
}

// ✅ Cancellation checking
func processLargeDataset(_ items: [Item]) async throws -> [ProcessedItem] {
    var results: [ProcessedItem] = []

    for item in items {
        // ✅ Periodically check for cancellation
        try Task.checkCancellation()

        let processed = await process(item)
        results.append(processed)
    }

    return results
}

func process(_ item: Item) async -> ProcessedItem {
    // Processing logic
    return ProcessedItem()
}

// ✅ Wrapping callback API with Continuation
func legacyAPICall() async throws -> Data {
    try await withCheckedThrowingContinuation { continuation in
        legacyAPI { data, error in
            if let error = error {
                continuation.resume(throwing: error)
            } else if let data = data {
                continuation.resume(returning: data)
            } else {
                continuation.resume(throwing: APIError.unknown)
            }
        }
    }
}

func legacyAPI(completion: @escaping (Data?, Error?) -> Void) {
    // Legacy callback API
}

enum APIError: Error {
    case unknown
}
```

**Additional Explanation:**

**async/await Fundamentals:**
1. **Mark asynchronous functions with async**: `func fetchData() async -> Data`
2. **Add throws for error handling**: `async throws`
3. **Use await when calling**: `let data = try await fetchData()`
4. **Specify Main Actor**: Use `@MainActor` for UI updates

**Parallel Execution Patterns:**
```swift
// Sequential execution
let a = try await fetchA()
let b = try await fetchB()  // Starts after a completes

// Parallel execution
async let a = fetchA()
async let b = fetchB()  // Starts simultaneously
let (resultA, resultB) = try await (a, b)
```

**Important Notes:**
- `Task.sleep()` uses nanoseconds
- Task cancellation is cooperative - requires manual checking
- Be mindful of MainActor isolation - consider performance
- Prefer structured concurrency (async let, TaskGroup over Task)

**References:**

- [Swift Concurrency Documentation](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/concurrency/)
- [WWDC: Meet async/await in Swift](https://developer.apple.com/videos/play/wwdc2021/10132/)
- [WWDC: Protect mutable state with Swift actors](https://developer.apple.com/videos/play/wwdc2021/10133/)
