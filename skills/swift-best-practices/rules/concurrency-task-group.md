---
title: Dynamic Parallel Processing with TaskGroup
impact: HIGH
impactDescription: Efficient parallel execution of multiple tasks, performance improvement
tags: concurrency, task-group, parallel, async-await
---

## Dynamic Parallel Processing with TaskGroup

Use TaskGroup to safely execute a dynamic number of tasks in parallel.

**Bad Example (inefficient sequential processing):**

```swift
// ❌ Sequential processing (slow)
func fetchAllUsers(ids: [UUID]) async throws -> [User] {
    var users: [User] = []

    for id in ids {
        let user = try await fetchUser(id: id)
        users.append(user)
    }

    return users  // 10 requests * 1 second = 10 seconds
}

// ❌ Unstructured concurrency with Task.detached
func fetchAllUsersDetached(ids: [UUID]) async -> [User] {
    var tasks: [Task<User?, Never>] = []

    for id in ids {
        let task = Task.detached {
            try? await fetchUser(id: id)
        }
        tasks.append(task)
    }

    var users: [User] = []
    for task in tasks {
        if let user = await task.value {
            users.append(user)
        }
    }

    return users  // Cancellation is not propagated
}
```

**Good Example (using TaskGroup):**

```swift
// ✅ Parallel processing with TaskGroup
func fetchAllUsers(ids: [UUID]) async throws -> [User] {
    try await withThrowingTaskGroup(of: User.self) { group in
        // Start all tasks simultaneously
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

        return users  // 10 requests processed in parallel = ~1 second
    }
}

// ✅ When order preservation is needed
func fetchAllUsersOrdered(ids: [UUID]) async throws -> [User] {
    try await withThrowingTaskGroup(of: (Int, User).self) { group in
        // Start tasks with index
        for (index, id) in ids.enumerated() {
            group.addTask {
                let user = try await self.fetchUser(id: id)
                return (index, user)
            }
        }

        // Collect results in dictionary
        var userDict: [Int: User] = [:]
        for try await (index, user) in group {
            userDict[index] = user
        }

        // Sort by index and return
        return ids.indices.compactMap { userDict[$0] }
    }
}

// ✅ Progress monitoring
func downloadImages(urls: [URL]) async throws -> [UIImage] {
    try await withThrowingTaskGroup(of: (URL, UIImage).self) { group in
        var downloaded: [URL: UIImage] = [:]
        var progress = 0

        // Start all download tasks
        for url in urls {
            group.addTask {
                let image = try await self.downloadImage(from: url)
                return (url, image)
            }
        }

        // Process as they complete and update progress
        for try await (url, image) in group {
            downloaded[url] = image
            progress += 1
            await updateProgress(progress, total: urls.count)
        }

        return urls.compactMap { downloaded[$0] }
    }
}

@MainActor
func updateProgress(_ current: Int, total: Int) {
    print("Progress: \(current)/\(total)")
}

func downloadImage(from url: URL) async throws -> UIImage {
    let (data, _) = try await URLSession.shared.data(from: url)
    guard let image = UIImage(data: data) else {
        throw ImageError.invalidData
    }
    return image
}

enum ImageError: Error {
    case invalidData
}

// ✅ Limiting maximum concurrent tasks
func processLargeDataset(items: [Item]) async throws -> [ProcessedItem] {
    let maxConcurrent = 5
    var results: [ProcessedItem] = []

    for chunk in items.chunked(into: maxConcurrent) {
        let chunkResults = try await withThrowingTaskGroup(of: ProcessedItem.self) { group in
            for item in chunk {
                group.addTask {
                    try await self.process(item)
                }
            }

            var processed: [ProcessedItem] = []
            for try await result in group {
                processed.append(result)
            }
            return processed
        }

        results.append(contentsOf: chunkResults)
    }

    return results
}

func process(_ item: Item) async throws -> ProcessedItem {
    // Processing logic
    return ProcessedItem()
}

// ✅ Return first successful result
func fetchFromMirrors(urls: [URL]) async throws -> Data {
    try await withThrowingTaskGroup(of: Data.self) { group in
        // Try all mirrors simultaneously
        for url in urls {
            group.addTask {
                try await self.fetchData(from: url)
            }
        }

        // Return first successful result
        if let data = try await group.next() {
            group.cancelAll()  // Cancel remaining tasks
            return data
        }

        throw NetworkError.allMirrorsFailed
    }
}

func fetchData(from url: URL) async throws -> Data {
    let (data, _) = try await URLSession.shared.data(from: url)
    return data
}

enum NetworkError: Error {
    case allMirrorsFailed
}

// ✅ Error handling and partial success
func fetchUsersWithFallback(ids: [UUID]) async -> [User] {
    await withTaskGroup(of: User?.self) { group in
        for id in ids {
            group.addTask {
                do {
                    return try await self.fetchUser(id: id)
                } catch {
                    print("Failed to fetch user \(id): \(error)")
                    return nil
                }
            }
        }

        var users: [User] = []
        for await user in group {
            if let user = user {
                users.append(user)
            }
        }

        return users
    }
}

func fetchUser(id: UUID) async throws -> User {
    // Network request
    return User(id: id, name: "User")
}
```

**Additional Explanation:**

**Benefits of TaskGroup:**
1. **Structured Concurrency**: Child tasks are automatically cancelled when parent is cancelled
2. **Type Safety**: All tasks return the same type
3. **Automatic Waiting**: Waits for all tasks to complete when exiting the group
4. **Error Propagation**: Throwing groups automatically propagate errors

**TaskGroup Types:**
- `withTaskGroup`: For tasks that don't throw errors
- `withThrowingTaskGroup`: For tasks that can throw errors

**Dynamic Task Addition:**
```swift
await withTaskGroup(of: Int.self) { group in
    for i in 0..<10 {
        group.addTask {
            return i * 2
        }
    }

    // Dynamically create additional tasks
    for await result in group {
        if result % 4 == 0 {
            group.addTask {
                return result * 3
            }
        }
    }
}
```

**Important Notes:**
- `group.addTask` can only be called within TaskGroup context
- All tasks must return the same type (wrap different types in enum)
- Can cancel all tasks with `cancelAll()`
- If order matters, return with index

**References:**

- [Swift Concurrency: Task Groups](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/concurrency/#Task-Groups)
- [WWDC: Swift concurrency: Behind the scenes](https://developer.apple.com/videos/play/wwdc2021/10254/)
