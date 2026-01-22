---
title: Choosing Result Type vs throws
impact: LOW-MEDIUM
impactDescription: Improved API design clarity, better error handling patterns for async operations
tags: error-handling, result-type, throws, completion-handlers, async
---

## Choosing Result Type vs throws

Choose between Result<Success, Failure> and throws based on whether the operation is synchronous, asynchronous, or needs to be stored for later processing.

**Bad Example (Misusing Result and throws):**

```swift
// ❌ Using Result for synchronous operations
func parseJSON(_ data: Data) -> Result<User, Error> {
    do {
        let decoder = JSONDecoder()
        let user = try decoder.decode(User.self, from: data)
        return .success(user)
    } catch {
        return .failure(error)
    }
}

// ❌ Using throws with completion handlers
func fetchUser(id: String, completion: @escaping (User) throws -> Void) {
    // This creates confusion - how do you handle the thrown error in completion?
    URLSession.shared.dataTask(with: url) { data, response, error in
        if let error = error {
            // Can't throw here, we're in a completion handler!
            return
        }
        // ...
    }.resume()
}

// ❌ Mixing Result and throws inconsistently
func processData(_ data: Data) throws -> Result<String, Error> {
    // Confusing: Which errors are thrown vs returned in Result?
    let decoded = try JSONDecoder().decode(String.self, from: data)
    return .success(decoded)
}
```

**Good Example (Appropriate Result and throws usage):**

```swift
// ✅ Use throws for synchronous operations
func parseJSON(_ data: Data) throws -> User {
    let decoder = JSONDecoder()
    return try decoder.decode(User.self, from: data)
}

// Usage
do {
    let user = try parseJSON(data)
    print(user.name)
} catch {
    print("Parse error: \(error)")
}

// ✅ Use Result for completion-based async operations (pre-async/await)
func fetchUser(id: String, completion: @escaping (Result<User, NetworkError>) -> Void) {
    URLSession.shared.dataTask(with: url) { data, response, error in
        if let error = error {
            completion(.failure(.networkError(error)))
            return
        }

        guard let data = data else {
            completion(.failure(.noData))
            return
        }

        do {
            let user = try JSONDecoder().decode(User.self, from: data)
            completion(.success(user))
        } catch {
            completion(.failure(.decodingError(error)))
        }
    }.resume()
}

// Usage
fetchUser(id: "123") { result in
    switch result {
    case .success(let user):
        print("User: \(user.name)")
    case .failure(let error):
        print("Error: \(error)")
    }
}

// ✅ Use throws with modern async/await
func fetchUser(id: String) async throws -> User {
    let (data, _) = try await URLSession.shared.data(from: url)
    return try JSONDecoder().decode(User.self, from: data)
}

// Usage
Task {
    do {
        let user = try await fetchUser(id: "123")
        print("User: \(user.name)")
    } catch {
        print("Error: \(error)")
    }
}

// ✅ Use Result when storing operations for later execution
class OperationQueue {
    typealias Operation = () -> Result<Data, Error>
    private var operations: [Operation] = []

    func addOperation(_ operation: @escaping Operation) {
        operations.append(operation)
    }

    func executeAll() -> [Result<Data, Error>] {
        return operations.map { $0() }
    }
}

// ✅ Use Result when you need to transform or chain results functionally
func loadAndProcessUser(id: String) -> Result<ProcessedUser, AppError> {
    fetchUserResult(id: id)
        .flatMap { user in
            validateUser(user)
        }
        .map { validUser in
            processUser(validUser)
        }
}

func fetchUserResult(id: String) -> Result<User, AppError> {
    // Implementation
    return .success(User(id: id, name: "John"))
}

func validateUser(_ user: User) -> Result<User, AppError> {
    guard !user.name.isEmpty else {
        return .failure(.invalidUser)
    }
    return .success(user)
}

func processUser(_ user: User) -> ProcessedUser {
    return ProcessedUser(user: user)
}

struct User {
    let id: String
    let name: String
}

struct ProcessedUser {
    let user: User
}

enum AppError: Error {
    case invalidUser
}
```

**Additional Explanation:**

**When to use `throws`:**
- Synchronous operations that can fail
- Modern async/await functions
- When errors should propagate up the call stack immediately
- When you want compile-time enforcement of error handling

**When to use `Result<Success, Failure>`:**
- Completion-based async operations (legacy code before async/await)
- When you need to store success/failure for later processing
- When implementing functional programming patterns (map, flatMap, etc.)
- When you want to return multiple potential results at once
- When bridging with APIs that don't use throws

**Combining Result with throws:**
```swift
// ✅ Extract value from Result with throws
let result: Result<User, Error> = fetchUserResult()
let user = try result.get()  // Converts Result to throws

// ✅ Convert throws to Result
let result = Result { try parseJSON(data) }
```

**Migration path:**
- New code: Use `async throws` for asynchronous operations
- Legacy code: Use `Result` in completion handlers until you can migrate to async/await
- Synchronous code: Always use `throws`, not `Result`

**References:**

- [Swift Error Handling Documentation](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/errorhandling/)
- [Swift Result Type](https://developer.apple.com/documentation/swift/result)
- [WWDC: Swift Concurrency: Behind the scenes](https://developer.apple.com/videos/play/wwdc2021/10254/)
