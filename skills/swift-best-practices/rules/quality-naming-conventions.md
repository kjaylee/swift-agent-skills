---
title: Swift Naming Conventions
impact: MEDIUM
impactDescription: Improved code readability, better collaboration, consistent codebase
tags: naming-conventions, code-style, readability, api-design
---

## Swift Naming Conventions

Follow Swift's naming conventions and API design guidelines to write clear, self-documenting code that feels natural to Swift developers.

**Bad Example (Poor naming conventions):**

```swift
// ❌ Unclear abbreviations and inconsistent naming
class UsrMgr {
    var u: [Usr] = []

    func gt(i: Int) -> Usr? {
        return u[i]
    }

    func sv(usr: Usr) {
        u.append(usr)
    }

    func del(i: Int) {
        u.remove(at: i)
    }
}

struct Usr {
    var n: String
    var e: String
    var dob: String
}

// ❌ Not following Swift conventions
func GetUserByID(ID: Int) -> User? {
    return nil
}

var UserList: [User] = []
let MAX_COUNT = 100

// ❌ Redundant naming
func userGetUserName(user: User) -> String {
    return user.userName
}

class DatabaseDatabase {
    func databaseConnect() { }
}

// ❌ Unclear boolean names
var flag: Bool = false
var status: Bool = true
var check: Bool = false

// ❌ Non-descriptive function names
func process() { }
func handle() { }
func doIt() { }
func run() { }

// ❌ Including type in name unnecessarily
var userArray: [User] = []
var nameString: String = ""
var countInt: Int = 0

// ❌ Inconsistent naming style
func get_user() { }      // snake_case
func GetUser() { }       // PascalCase
func getUser() { }       // camelCase (correct but inconsistent)
func GETUSER() { }       // all caps
```

**Good Example (Proper Swift naming conventions):**

```swift
// ✅ Clear, descriptive names following Swift conventions
class UserManager {
    private(set) var users: [User] = []

    func user(at index: Int) -> User? {
        guard users.indices.contains(index) else { return nil }
        return users[index]
    }

    func add(_ user: User) {
        users.append(user)
    }

    func remove(at index: Int) {
        users.remove(at: index)
    }

    func removeAll() {
        users.removeAll()
    }
}

struct User {
    let name: String
    let email: String
    let dateOfBirth: Date
}

// ✅ Types use PascalCase, functions/variables use camelCase
func fetchUser(by id: Int) async throws -> User? {
    return nil
}

var currentUser: User?
let maximumRetryCount = 3

// ✅ Clear boolean names with proper prefixes
var isEnabled: Bool = false
var hasPermission: Bool = true
var canEdit: Bool = false
var shouldRefresh: Bool = true
var willAppear: Bool = false
var didComplete: Bool = false

// ✅ Descriptive function names that read like sentences
func calculateTotalPrice(for items: [Item]) -> Decimal {
    return 0
}

func validate(email: String) -> Bool {
    return email.contains("@")
}

func sendWelcomeEmail(to user: User) {
    print("Sending email to \(user.email)")
}

struct Item {
    let price: Decimal
}

// ✅ Omit needless words - type is obvious
var users: [User] = []           // Not: userArray
var name: String = ""             // Not: nameString
var count: Int = 0                // Not: countInt

// ✅ Factory methods start with "make"
struct Configuration {
    static func makeDefault() -> Configuration {
        return Configuration()
    }

    static func makeProduction() -> Configuration {
        return Configuration()
    }
}

// ✅ Conversion methods use "as" prefix
extension String {
    func asURL() -> URL? {
        return URL(string: self)
    }

    func asInt() -> Int? {
        return Int(self)
    }
}

// ✅ Method names start with verbs
class DataManager {
    func fetch() { }
    func save() { }
    func delete() { }
    func update() { }
    func validate() { }
    func transform() { }
}

// ✅ Clear parameter names with argument labels
func move(from source: URL, to destination: URL) { }
func insert(_ element: String, at index: Int) { }
func remove(at index: Int) { }

// Usage reads naturally
move(from: sourceURL, to: destinationURL)
insert("hello", at: 0)
remove(at: 5)

let sourceURL = URL(fileURLWithPath: "/source")
let destinationURL = URL(fileURLWithPath: "/destination")

// ✅ Protocols named by capability end with "-able", "-ible", or "-ing"
protocol Drawable {
    func draw()
}

protocol Encodable2 {
    func encode() throws -> Data
}

protocol Validating {
    func validate() -> Bool
}

// ✅ Protocols named by what they are don't need suffix
protocol DataSource {
    func fetchData() -> Data
}

protocol Delegate {
    func didUpdate()
}

// ✅ Delegate protocols include the delegating type name
protocol UserManagerDelegate: AnyObject {
    func userManager(_ manager: UserManager, didAdd user: User)
    func userManager(_ manager: UserManager, didRemove user: User)
}

// ✅ Enums use singular names, cases use camelCase
enum Result2 {
    case success
    case failure
    case pending
}

enum NetworkError {
    case connectionLost
    case invalidResponse
    case serverError(code: Int)
}

// ✅ Boolean properties and methods read naturally
struct Document {
    var isEmpty: Bool { content.isEmpty }
    var hasChanges: Bool = false
    var isLoading: Bool = false

    var content: String = ""

    func canBeSaved() -> Bool {
        return !isEmpty && hasChanges
    }

    func shouldShowWarning() -> Bool {
        return hasChanges
    }
}

// ✅ Collection operations follow Swift conventions
extension Array {
    // Mutating methods use verb form
    mutating func shuffle2() {
        // Implementation
    }

    // Non-mutating methods use past participle or "-ed"/"-ing" form
    func shuffled2() -> [Element] {
        return self  // Implementation
    }

    // Query methods
    func contains2(where predicate: (Element) -> Bool) -> Bool {
        return false
    }
}

// ✅ Constants use descriptive names, not all caps
let defaultTimeout: TimeInterval = 30
let maximumRetries = 3
let apiBaseURL = "https://api.example.com"

// ✅ Notification names are structured and clear
extension Notification.Name {
    static let userDidLogin = Notification.Name("userDidLogin")
    static let dataDidUpdate = Notification.Name("dataDidUpdate")
    static let networkConnectionLost = Notification.Name("networkConnectionLost")
}

// ✅ Avoid prefixes (no Obj-C style NS prefix needed)
class DataCache { }        // Not: NSDataCache or SwiftDataCache
struct ImageLoader { }     // Not: UIImageLoader

// ✅ Generics use descriptive names or single uppercase letter
func map<T, U>(_ transform: (T) -> U) -> [U] {
    return []
}

func synchronize<Resource: Identifiable>(
    _ resources: [Resource]
) where Resource.ID == String {
}

protocol Identifiable2 {
    associatedtype ID: Hashable
    var id: ID { get }
}

// ✅ Closure parameters have descriptive names
func filter(where predicate: (User) -> Bool) -> [User] {
    return users.filter(predicate)
}

func sorted(by comparator: (User, User) -> Bool) -> [User] {
    return users.sorted(by: comparator)
}

// ✅ Avoid unnecessary context in nested types
class NetworkManager {
    enum Error: Swift.Error {  // Not: NetworkManagerError
        case timeout
        case connectionLost
    }

    struct Configuration {  // Not: NetworkManagerConfiguration
        let timeout: TimeInterval
    }
}

// ✅ Async function naming
func fetchUsers() async throws -> [User] {
    return []
}

func loadImage(from url: URL) async -> UIImage? {
    return nil
}

class UIImage { }

// ✅ SwiftUI view naming
struct UserProfileView: View {  // Not: UserProfile
    var body: some View {
        Text("Profile")
    }
}

struct LoginButton: View {  // Not: ButtonLogin
    var body: some View {
        Text("Login")
    }
}

protocol View {
    associatedtype Body
    var body: Body { get }
}

struct Text: View {
    let content: String
    init(_ content: String) { self.content = content }
    var body: some View { self }
}

// ✅ Property wrapper naming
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

struct Configuration2 {
    @Clamped(0...100) var volume: Int = 50
}

// ✅ Test method naming
class UserManagerTests {
    func testAddUser_WithValidUser_AddsToCollection() {
        // Arrange
        let manager = UserManager()
        let user = User(name: "John", email: "john@example.com", dateOfBirth: Date())

        // Act
        manager.add(user)

        // Assert
        assert(manager.users.count == 1)
    }

    func testFetchUser_WithInvalidIndex_ReturnsNil() {
        let manager = UserManager()
        let result = manager.user(at: 999)
        assert(result == nil)
    }
}
```

**Additional Explanation:**

**Swift Naming Convention Rules:**

**Types and Protocols:**
- Use PascalCase (UpperCamelCase)
- Examples: `UserManager`, `NetworkService`, `Drawable`

**Functions, Methods, Variables, and Parameters:**
- Use camelCase (lowerCamelCase)
- Start with lowercase letter
- Examples: `fetchUser`, `currentUser`, `maximumCount`

**Boolean Naming:**
- Use `is`, `has`, `can`, `should`, `will`, `did` prefixes
- Should read as a question
- Examples: `isEnabled`, `hasPermission`, `canEdit`

**Method Naming:**
- Start with a verb
- Reads like a sentence with arguments
- Examples: `remove(at:)`, `insert(_:at:)`, `move(from:to:)`

**Argument Labels:**
```swift
// ✅ Include prepositions in argument label for clarity
func move(from source: URL, to destination: URL)

// ✅ Omit first argument label when it reads well without it
func remove(_ element: String)

// ✅ Use "_" to omit label when context is clear
func add(_ user: User)
```

**Factory Methods:**
- Use `make` prefix: `makeDefault()`, `makeConfiguration()`
- Not `create` or `build` (unless building incrementally)

**Conversions:**
- Use `as` prefix: `asInt()`, `asURL()`
- Or implement type conversion: `Int(string)`, `String(number)`

**Protocol Naming:**
- Capability: `-able`, `-ible`, `-ing` suffix (Drawable, Encodable, Validating)
- Type description: no suffix (DataSource, Delegate)

**Delegate Protocol Pattern:**
```swift
protocol TypeNameDelegate: AnyObject {
    func typeName(_ instance: TypeName, didPerformAction action: Action)
}
```

**Mutating vs Non-mutating:**
```swift
// Mutating: verb form
mutating func sort()
mutating func reverse()

// Non-mutating: past participle
func sorted() -> [Element]
func reversed() -> [Element]
```

**Avoid:**
- Abbreviations (except well-known ones like URL, ID, HTML)
- Type suffixes in variable names
- Prefixes (NS-, Swift-, etc.)
- Needless words
- Ambiguous names

**References:**

- [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/)
- [Swift.org Style Guide](https://google.github.io/swift/)
- [Ray Wenderlich Swift Style Guide](https://github.com/raywenderlich/swift-style-guide)
