---
title: Custom Error Type Design
impact: MEDIUM
impactDescription: Improved error handling clarity, better debugging, enhanced user experience
tags: error-handling, custom-errors, localized-error, error-design
---

## Custom Error Type Design

Design meaningful custom error types that provide context, support localization, and make error handling more maintainable.

**Bad Example (Poor error design):**

```swift
// ❌ Generic error with no context
enum NetworkError: Error {
    case error
    case failed
    case badRequest
}

// ❌ Using strings as errors
func fetchData() throws -> Data {
    throw NSError(domain: "MyApp", code: -1, userInfo: [NSLocalizedDescriptionKey: "Something went wrong"])
}

// ❌ No associated values for context
enum ValidationError: Error {
    case invalid
    case tooShort
    case tooLong
}

func validate(password: String) throws {
    if password.count < 8 {
        throw ValidationError.tooShort  // No context on requirements
    }
}

// ❌ Mixing error types inconsistently
class UserService {
    func createUser() throws -> User {
        throw NSError(domain: "user", code: 1)  // Using NSError
    }

    func deleteUser() throws {
        throw "Delete failed"  // Can't actually throw String
    }
}
```

**Good Example (Well-designed custom errors):**

```swift
// ✅ Descriptive errors with associated values for context
enum NetworkError: Error {
    case invalidURL(String)
    case noConnection
    case timeout(seconds: TimeInterval)
    case serverError(statusCode: Int, message: String?)
    case decodingFailed(DecodingError)
    case unauthorized(reason: String?)
}

// ✅ Conforming to LocalizedError for user-facing messages
extension NetworkError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidURL(let url):
            return "Invalid URL: \(url)"
        case .noConnection:
            return "No internet connection available"
        case .timeout(let seconds):
            return "Request timed out after \(seconds) seconds"
        case .serverError(let code, let message):
            return "Server error (\(code)): \(message ?? "Unknown error")"
        case .decodingFailed:
            return "Failed to decode response data"
        case .unauthorized(let reason):
            return "Unauthorized: \(reason ?? "Please log in again")"
        }
    }

    var failureReason: String? {
        switch self {
        case .noConnection:
            return "The device is not connected to the internet"
        case .unauthorized:
            return "Your session may have expired"
        default:
            return nil
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .noConnection:
            return "Please check your internet connection and try again"
        case .timeout:
            return "Please try again in a moment"
        case .unauthorized:
            return "Please log in again to continue"
        default:
            return "Please try again later"
        }
    }
}

// ✅ Domain-specific errors with rich context
enum ValidationError: Error {
    case emptyField(fieldName: String)
    case invalidFormat(fieldName: String, expected: String)
    case tooShort(fieldName: String, minimum: Int, actual: Int)
    case tooLong(fieldName: String, maximum: Int, actual: Int)
    case invalidEmail(String)
    case passwordMismatch
}

extension ValidationError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .emptyField(let field):
            return "\(field) cannot be empty"
        case .invalidFormat(let field, let expected):
            return "\(field) format is invalid. Expected: \(expected)"
        case .tooShort(let field, let min, let actual):
            return "\(field) is too short (minimum: \(min), provided: \(actual))"
        case .tooLong(let field, let max, let actual):
            return "\(field) is too long (maximum: \(max), provided: \(actual))"
        case .invalidEmail(let email):
            return "Invalid email address: \(email)"
        case .passwordMismatch:
            return "Passwords do not match"
        }
    }
}

func validate(password: String) throws {
    let minimumLength = 8

    guard !password.isEmpty else {
        throw ValidationError.emptyField(fieldName: "Password")
    }

    guard password.count >= minimumLength else {
        throw ValidationError.tooShort(
            fieldName: "Password",
            minimum: minimumLength,
            actual: password.count
        )
    }

    let hasUppercase = password.contains(where: { $0.isUppercase })
    let hasLowercase = password.contains(where: { $0.isLowercase })
    let hasNumber = password.contains(where: { $0.isNumber })

    guard hasUppercase && hasLowercase && hasNumber else {
        throw ValidationError.invalidFormat(
            fieldName: "Password",
            expected: "at least one uppercase, one lowercase, and one number"
        )
    }
}

// ✅ Hierarchical error structure for complex domains
enum AppError: Error {
    case network(NetworkError)
    case validation(ValidationError)
    case database(DatabaseError)
    case authentication(AuthenticationError)
}

enum DatabaseError: Error {
    case connectionFailed(reason: String)
    case queryFailed(query: String, error: Error)
    case recordNotFound(id: String)
    case constraintViolation(constraint: String)
}

enum AuthenticationError: Error {
    case invalidCredentials
    case accountLocked(until: Date)
    case tokenExpired
    case insufficientPermissions(required: [Permission])
}

struct Permission {
    let name: String
}

// ✅ Custom error with debugging information
struct DetailedError: Error {
    let message: String
    let code: Int
    let underlyingError: Error?
    let context: [String: Any]
    let timestamp: Date

    init(
        message: String,
        code: Int,
        underlyingError: Error? = nil,
        context: [String: Any] = [:]
    ) {
        self.message = message
        self.code = code
        self.underlyingError = underlyingError
        self.context = context
        self.timestamp = Date()
    }
}

extension DetailedError: LocalizedError {
    var errorDescription: String? {
        return message
    }
}

extension DetailedError: CustomDebugStringConvertible {
    var debugDescription: String {
        var description = "DetailedError(code: \(code), message: \"\(message)\")"
        if let underlying = underlyingError {
            description += "\nUnderlying error: \(underlying)"
        }
        if !context.isEmpty {
            description += "\nContext: \(context)"
        }
        description += "\nTimestamp: \(timestamp)"
        return description
    }
}

// Usage example
func performOperation() throws {
    do {
        try someRiskyOperation()
    } catch {
        throw DetailedError(
            message: "Operation failed",
            code: 1001,
            underlyingError: error,
            context: [
                "operation": "someRiskyOperation",
                "userId": "12345",
                "attemptCount": 3
            ]
        )
    }
}

func someRiskyOperation() throws {
    throw NetworkError.noConnection
}
```

**Additional Explanation:**

**Error Design Principles:**

1. **Be Specific**: Use descriptive case names that clearly indicate what went wrong
2. **Provide Context**: Use associated values to include relevant information (IDs, values, reasons)
3. **Support Localization**: Conform to `LocalizedError` for user-facing error messages
4. **Enable Recovery**: Provide `recoverySuggestion` to help users resolve the issue
5. **Aid Debugging**: Include enough information for developers to diagnose issues

**LocalizedError Protocol:**
```swift
public protocol LocalizedError : Error {
    var errorDescription: String? { get }      // User-facing error message
    var failureReason: String? { get }         // Why it failed
    var recoverySuggestion: String? { get }    // How to recover
    var helpAnchor: String? { get }            // Help documentation link
}
```

**Error Wrapping Pattern:**
```swift
// ✅ Wrap lower-level errors with domain-specific context
func fetchUser(id: String) throws -> User {
    do {
        let data = try networkService.fetch(endpoint: "/users/\(id)")
        return try JSONDecoder().decode(User.self, from: data)
    } catch let error as NetworkError {
        throw AppError.network(error)
    } catch {
        throw AppError.network(.decodingFailed(error as! DecodingError))
    }
}
```

**Testing Custom Errors:**
```swift
func testValidation() throws {
    XCTAssertThrowsError(try validate(password: "short")) { error in
        guard case ValidationError.tooShort(let field, let min, let actual) = error else {
            XCTFail("Wrong error type")
            return
        }
        XCTAssertEqual(field, "Password")
        XCTAssertEqual(min, 8)
        XCTAssertLessThan(actual, min)
    }
}
```

**Best Practices:**
- Use `enum` for finite, known error cases
- Use `struct` when errors need stored properties or complex initialization
- Always provide meaningful associated values
- Conform to `LocalizedError` for production apps
- Consider `CustomDebugStringConvertible` for better debugging
- Group related errors in hierarchical structures
- Document when and why specific errors are thrown

**References:**

- [Swift Error Handling Documentation](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/errorhandling/)
- [LocalizedError Protocol](https://developer.apple.com/documentation/foundation/localizederror)
- [Error Handling Best Practices - Swift.org](https://www.swift.org/blog/error-handling-best-practices/)
