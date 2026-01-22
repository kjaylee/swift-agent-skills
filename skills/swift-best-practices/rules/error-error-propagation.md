---
title: Error Propagation Patterns
impact: MEDIUM
impactDescription: Cleaner error handling, reduced code complexity, better error context preservation
tags: error-handling, throws, rethrows, try, error-propagation
---

## Error Propagation Patterns

Propagate errors effectively through call stacks using appropriate Swift error handling mechanisms to maintain code clarity and proper error context.

**Bad Example (Poor error propagation):**

```swift
// ❌ Swallowing errors silently
func loadData() {
    do {
        let data = try fetchFromNetwork()
        process(data)
    } catch {
        // Error silently ignored - very dangerous!
    }
}

// ❌ Converting all errors to generic optionals
func parseUser(data: Data) -> User? {
    do {
        return try JSONDecoder().decode(User.self, from: data)
    } catch {
        return nil  // Lost all error context!
    }
}

// ❌ Catching and re-throwing without adding value
func fetchUser(id: String) throws -> User {
    do {
        let data = try networkCall(id)
        return try decode(data)
    } catch {
        throw error  // Pointless catch
    }
}

// ❌ Using force-try in production code
func loadConfiguration() -> Config {
    let data = try! Data(contentsOf: configURL)  // App crashes if file missing!
    return try! JSONDecoder().decode(Config.self, from: data)
}

// ❌ Mixing error handling patterns inconsistently
func processData() -> Result<String, Error>? {
    do {
        let data = try? fetchData()  // Optional
        guard let data = data else { return nil }
        let result = try parse(data)  // Throws
        return .success(result)
    } catch {
        return .failure(error)
    }
}

func fetchData() throws -> Data {
    return Data()
}

func parse(_ data: Data) throws -> String {
    return ""
}
```

**Good Example (Proper error propagation):**

```swift
// ✅ Propagate errors up the call stack with throws
func loadData() throws {
    let data = try fetchFromNetwork()
    try process(data)
}

func fetchFromNetwork() throws -> Data {
    // Network operation
    return Data()
}

func process(_ data: Data) throws {
    // Processing logic
}

// ✅ Use Result when you need to defer error handling
func parseUser(data: Data) -> Result<User, Error> {
    Result { try JSONDecoder().decode(User.self, from: data) }
}

// Usage: caller decides how to handle
let result = parseUser(data: data)
switch result {
case .success(let user):
    print("Parsed user: \(user.name)")
case .failure(let error):
    logger.error("Parse failed: \(error)")
}

// ✅ Add context when catching and re-throwing
func fetchUser(id: String) throws -> User {
    do {
        let data = try networkCall(id)
        return try decode(data)
    } catch let error as DecodingError {
        // Add context to decoding errors
        throw UserServiceError.decodingFailed(userId: id, underlyingError: error)
    } catch {
        // Wrap network errors with user context
        throw UserServiceError.fetchFailed(userId: id, underlyingError: error)
    }
}

enum UserServiceError: Error {
    case decodingFailed(userId: String, underlyingError: Error)
    case fetchFailed(userId: String, underlyingError: Error)
}

func networkCall(_ id: String) throws -> Data {
    return Data()
}

func decode(_ data: Data) throws -> User {
    return User(id: "1", name: "Test")
}

struct User {
    let id: String
    let name: String
}

// ✅ Use try? only when you genuinely don't care about the error
func loadOptionalAvatar() -> UIImage? {
    // It's OK if avatar doesn't load - use default instead
    return try? UIImage(data: Data(contentsOf: avatarURL))
}

let avatarURL = URL(fileURLWithPath: "/path/to/avatar")

// ✅ Use rethrows for higher-order functions
func performOperation<T, U>(
    on items: [T],
    using transform: (T) throws -> U
) rethrows -> [U] {
    var results: [U] = []
    for item in items {
        // Propagates the error from transform if it throws
        let result = try transform(item)
        results.append(result)
    }
    return results
}

// Usage with throwing function
func process(data: Data) throws -> String {
    return try JSONDecoder().decode(String.self, from: data)
}

let dataArray: [Data] = [Data()]
let strings = try performOperation(on: dataArray, using: process)

// Usage with non-throwing function - no try needed
let numbers = performOperation(on: [1, 2, 3]) { $0 * 2 }

// ✅ Handle multiple error types appropriately
func processRequest() async throws -> Response {
    do {
        let data = try await networkService.fetch()
        let parsed = try parseResponse(data)
        try validateResponse(parsed)
        return parsed
    } catch let error as NetworkError {
        // Handle network-specific errors
        logger.error("Network error: \(error)")
        throw AppError.networkFailure(error)
    } catch let error as ValidationError {
        // Handle validation errors differently
        logger.warning("Validation failed: \(error)")
        throw AppError.invalidData(error)
    } catch {
        // Catch-all for unexpected errors
        logger.error("Unexpected error: \(error)")
        throw AppError.unknown(error)
    }
}

enum NetworkError: Error {
    case timeout
}

enum ValidationError: Error {
    case invalid
}

enum AppError: Error {
    case networkFailure(Error)
    case invalidData(Error)
    case unknown(Error)
}

struct Response {}

struct NetworkService {
    func fetch() async throws -> Data {
        return Data()
    }
}

let networkService = NetworkService()

func parseResponse(_ data: Data) throws -> Response {
    return Response()
}

func validateResponse(_ response: Response) throws {
}

struct Logger {
    func error(_ message: String) {}
    func warning(_ message: String) {}
}

let logger = Logger()

// ✅ Defer for cleanup regardless of error
func processFile(at url: URL) throws -> ProcessedData {
    let file = try FileHandle(forReadingFrom: url)
    defer {
        // Always executes, even if error thrown
        try? file.close()
    }

    let data = try file.readToEnd() ?? Data()
    return try processData(data)
}

struct ProcessedData {}

func processData(_ data: Data) throws -> ProcessedData {
    return ProcessedData()
}

// ✅ Async error propagation with proper cleanup
func downloadAndProcess(url: URL) async throws -> Result {
    let task = URLSession.shared.dataTask(with: url)
    defer { task.cancel() }  // Cleanup on any exit path

    let (data, response) = try await URLSession.shared.data(from: url)

    guard let httpResponse = response as? HTTPURLResponse,
          (200...299).contains(httpResponse.statusCode) else {
        throw NetworkError.invalidResponse
    }

    return try processDownload(data)
}

struct Result {}

func processDownload(_ data: Data) throws -> Result {
    return Result()
}

extension NetworkError {
    static var invalidResponse: NetworkError { .timeout }
}

// ✅ Error boundary pattern for isolating failures
actor DataProcessor {
    func processAll(_ items: [Data]) async -> [Result<ProcessedData, Error>] {
        await withTaskGroup(of: Result<ProcessedData, Error>.self) { group in
            for item in items {
                group.addTask {
                    // Each task has its own error boundary
                    do {
                        return .success(try await self.process(item))
                    } catch {
                        return .failure(error)
                    }
                }
            }

            var results: [Result<ProcessedData, Error>] = []
            for await result in group {
                results.append(result)
            }
            return results
        }
    }

    func process(_ data: Data) async throws -> ProcessedData {
        return ProcessedData()
    }
}

// ✅ Converting errors at architectural boundaries
class UserRepository {
    func getUser(id: String) throws -> User {
        do {
            // Database layer throws DatabaseError
            return try database.fetchUser(id: id)
        } catch {
            // Convert to domain error at boundary
            throw DomainError.userNotFound(id: id)
        }
    }
}

struct Database {
    func fetchUser(id: String) throws -> User {
        throw DatabaseError.notFound
    }
}

enum DatabaseError: Error {
    case notFound
}

enum DomainError: Error {
    case userNotFound(id: String)
}

let database = Database()

// ✅ Assert for programmer errors, throw for runtime errors
func calculateDiscount(price: Decimal, percent: Int) throws -> Decimal {
    // Programmer error - should never happen
    assert(percent >= 0, "Discount percent cannot be negative")

    // Runtime error - can happen with user input
    guard percent <= 100 else {
        throw CalculationError.invalidDiscount(percent: percent)
    }

    return price * Decimal(percent) / 100
}

enum CalculationError: Error {
    case invalidDiscount(percent: Int)
}
```

**Additional Explanation:**

**Error Propagation Strategy:**

1. **Propagate by default**: Use `throws` and `try` to let errors bubble up
2. **Catch to add context**: Only catch when you can add meaningful information
3. **Catch to recover**: Handle errors only when you can take corrective action
4. **Catch at boundaries**: Convert errors between architectural layers

**When to use each pattern:**

**`try`** - Normal error propagation:
```swift
let result = try riskyOperation()
```

**`try?`** - When failure is acceptable and you don't need error details:
```swift
let optionalResult = try? riskyOperation()  // nil on failure
```

**`try!`** - Only for programmer errors that should never happen in production:
```swift
// Only in tests or when loading bundled resources that must exist
let config = try! loadBundledConfig()
```

**`rethrows`** - For higher-order functions that propagate closure errors:
```swift
func map<T>(_ transform: (Element) throws -> T) rethrows -> [T]
```

**Error Handling Anti-Patterns to Avoid:**
- Catching errors without handling them (empty catch blocks)
- Converting errors to optionals without logging
- Using try! in production code
- Catching generic `Error` when you mean specific error types
- Re-throwing without adding value

**Best Practices:**
- Let errors propagate unless you have a reason to catch
- Add context when re-throwing across boundaries
- Use `defer` for cleanup that must happen
- Document throwing behavior in function comments
- Use `rethrows` for generic functions that may throw
- Create error boundaries in concurrent code
- Log errors before swallowing them

**References:**

- [Swift Error Handling Documentation](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/errorhandling/)
- [WWDC: What's New in Swift](https://developer.apple.com/videos/play/wwdc2021/10192/)
- [Swift Evolution: Error Handling Rationale](https://github.com/apple/swift-evolution/blob/main/proposals/0296-async-await.md)
