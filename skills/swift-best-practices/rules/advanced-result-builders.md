---
title: Result Builder Patterns
impact: LOW
impactDescription: Improved DSL design, cleaner declarative code, enhanced API expressiveness
tags: result-builders, dsl, swift-features, declarative, function-builders
---

## Result Builder Patterns

Use result builders to create expressive domain-specific languages (DSLs) that enable declarative, type-safe APIs similar to SwiftUI's ViewBuilder.

**Bad Example (Imperative array building):**

```swift
// ❌ Verbose imperative array construction
func buildMenu() -> [MenuItem] {
    var items: [MenuItem] = []
    items.append(MenuItem(title: "Home", icon: "house"))
    items.append(MenuItem(title: "Profile", icon: "person"))

    if userIsLoggedIn {
        items.append(MenuItem(title: "Settings", icon: "gear"))
    }

    if userIsPremium {
        items.append(MenuItem(title: "Premium", icon: "star"))
    }

    for feature in features {
        items.append(MenuItem(title: feature.name, icon: feature.icon))
    }

    return items
}

// ❌ Complex HTML string building without type safety
func buildHTML() -> String {
    var html = "<html><body>"
    html += "<h1>Welcome</h1>"
    html += "<p>Hello, world!</p>"

    if showImage {
        html += "<img src='image.jpg' />"
    }

    html += "</body></html>"
    return html
}

// ❌ Nested configuration without clarity
func configureView() -> UIView {
    let view = UIView()
    view.backgroundColor = .white

    let stack = UIStackView()
    stack.axis = .vertical

    let label = UILabel()
    label.text = "Hello"

    stack.addArrangedSubview(label)
    view.addSubview(stack)

    return view
}

let userIsLoggedIn = true
let userIsPremium = false
let features: [Feature] = []
let showImage = false

struct MenuItem {
    let title: String
    let icon: String
}

struct Feature {
    let name: String
    let icon: String
}

class UIView {
    var backgroundColor: UIColor?
    func addSubview(_ view: UIView) {}
}

class UIStackView: UIView {
    enum Axis { case vertical, horizontal }
    var axis: Axis = .vertical
    func addArrangedSubview(_ view: UIView) {}
}

class UILabel: UIView {
    var text: String?
}

struct UIColor {
    static let white = UIColor()
}
```

**Good Example (Using result builders):**

```swift
// ✅ Result builder for menu items
@resultBuilder
struct MenuBuilder {
    // Build single item
    static func buildBlock(_ items: MenuItem...) -> [MenuItem] {
        items
    }

    // Handle if statements
    static func buildOptional(_ item: [MenuItem]?) -> [MenuItem] {
        item ?? []
    }

    // Handle if-else statements
    static func buildEither(first: [MenuItem]) -> [MenuItem] {
        first
    }

    static func buildEither(second: [MenuItem]) -> [MenuItem] {
        second
    }

    // Handle for loops
    static func buildArray(_ items: [[MenuItem]]) -> [MenuItem] {
        items.flatMap { $0 }
    }
}

struct MenuItem {
    let title: String
    let icon: String
}

// Usage with result builder
@MenuBuilder
func buildMenu() -> [MenuItem] {
    MenuItem(title: "Home", icon: "house")
    MenuItem(title: "Profile", icon: "person")

    if userIsLoggedIn {
        MenuItem(title: "Settings", icon: "gear")
    }

    if userIsPremium {
        MenuItem(title: "Premium", icon: "star")
    } else {
        MenuItem(title: "Upgrade", icon: "arrow.up")
    }

    for feature in features {
        MenuItem(title: feature.name, icon: feature.icon)
    }
}

let userIsLoggedIn = true
let userIsPremium = false
let features: [Feature] = []

struct Feature {
    let name: String
    let icon: String
}

// ✅ HTML DSL with result builder
@resultBuilder
struct HTMLBuilder {
    static func buildBlock(_ elements: HTMLElement...) -> HTMLElement {
        HTMLElement.container(elements)
    }

    static func buildOptional(_ element: HTMLElement?) -> HTMLElement {
        element ?? .empty
    }

    static func buildEither(first: HTMLElement) -> HTMLElement {
        first
    }

    static func buildEither(second: HTMLElement) -> HTMLElement {
        second
    }

    static func buildArray(_ elements: [HTMLElement]) -> HTMLElement {
        .container(elements)
    }
}

enum HTMLElement {
    case text(String)
    case element(tag: String, attributes: [String: String], children: [HTMLElement])
    case container([HTMLElement])
    case empty

    func render() -> String {
        switch self {
        case .text(let string):
            return string
        case .element(let tag, let attributes, let children):
            let attrs = attributes.map { "\($0.key)=\"\($0.value)\"" }.joined(separator: " ")
            let attrsString = attrs.isEmpty ? "" : " \(attrs)"
            let content = children.map { $0.render() }.joined()
            return "<\(tag)\(attrsString)>\(content)</\(tag)>"
        case .container(let elements):
            return elements.map { $0.render() }.joined()
        case .empty:
            return ""
        }
    }
}

// HTML element constructors
func html(@HTMLBuilder content: () -> HTMLElement) -> HTMLElement {
    .element(tag: "html", attributes: [:], children: [content()])
}

func body(@HTMLBuilder content: () -> HTMLElement) -> HTMLElement {
    .element(tag: "body", attributes: [:], children: [content()])
}

func h1(_ text: String) -> HTMLElement {
    .element(tag: "h1", attributes: [:], children: [.text(text)])
}

func p(_ text: String) -> HTMLElement {
    .element(tag: "p", attributes: [:], children: [.text(text)])
}

func img(src: String) -> HTMLElement {
    .element(tag: "img", attributes: ["src": src], children: [])
}

func div(@HTMLBuilder content: () -> HTMLElement) -> HTMLElement {
    .element(tag: "div", attributes: [:], children: [content()])
}

// Usage
let showImage = true

func buildHTML() -> HTMLElement {
    html {
        body {
            h1("Welcome")
            p("Hello, world!")

            if showImage {
                img(src: "image.jpg")
            }

            div {
                p("Footer content")
            }
        }
    }
}

let htmlOutput = buildHTML().render()

// ✅ URL builder with result builder
@resultBuilder
struct URLComponentBuilder {
    static func buildBlock(_ components: URLComponent...) -> [URLComponent] {
        components
    }

    static func buildOptional(_ component: [URLComponent]?) -> [URLComponent] {
        component ?? []
    }

    static func buildArray(_ components: [[URLComponent]]) -> [URLComponent] {
        components.flatMap { $0 }
    }
}

struct URLComponent {
    let key: String
    let value: String
}

struct URLBuilder {
    let baseURL: String

    init(_ baseURL: String) {
        self.baseURL = baseURL
    }

    func build(@URLComponentBuilder components: () -> [URLComponent]) -> URL? {
        var urlComponents = URLComponents(string: baseURL)
        urlComponents?.queryItems = components().map {
            URLQueryItem(name: $0.key, value: $0.value)
        }
        return urlComponents?.url
    }
}

// Usage
let includeToken = true
let filters = ["category", "price"]

let url = URLBuilder("https://api.example.com/search")
    .build {
        URLComponent(key: "q", value: "swift")
        URLComponent(key: "limit", value: "10")

        if includeToken {
            URLComponent(key: "token", value: "abc123")
        }

        for filter in filters {
            URLComponent(key: "filter", value: filter)
        }
    }

// ✅ Validation rules builder
@resultBuilder
struct ValidationBuilder {
    static func buildBlock(_ rules: ValidationRule...) -> [ValidationRule] {
        rules
    }
}

protocol ValidationRule {
    func validate(_ value: String) -> Bool
    var errorMessage: String { get }
}

struct MinLengthRule: ValidationRule {
    let minLength: Int

    func validate(_ value: String) -> Bool {
        value.count >= minLength
    }

    var errorMessage: String {
        "Must be at least \(minLength) characters"
    }
}

struct ContainsCharacterRule: ValidationRule {
    let character: Character

    func validate(_ value: String) -> Bool {
        value.contains(character)
    }

    var errorMessage: String {
        "Must contain \(character)"
    }
}

struct Validator {
    let rules: [ValidationRule]

    init(@ValidationBuilder rules: () -> [ValidationRule]) {
        self.rules = rules()
    }

    func validate(_ value: String) -> Result<Void, [String]> {
        let errors = rules
            .filter { !$0.validate(value) }
            .map { $0.errorMessage }

        return errors.isEmpty ? .success(()) : .failure(errors)
    }
}

// Usage
let passwordValidator = Validator {
    MinLengthRule(minLength: 8)
    ContainsCharacterRule(character: "@")
    ContainsCharacterRule(character: "!")
}

let result = passwordValidator.validate("pass@!")

// ✅ Attributed string builder
@resultBuilder
struct AttributedStringBuilder {
    static func buildBlock(_ components: AttributedStringComponent...) -> [AttributedStringComponent] {
        components
    }
}

struct AttributedStringComponent {
    let text: String
    let attributes: [NSAttributedString.Key: Any]
}

class NSAttributedString {
    enum Key: Hashable {
        case font
        case foregroundColor
    }

    init(string: String) {}
}

func makeAttributedString(@AttributedStringBuilder components: () -> [AttributedStringComponent]) -> NSAttributedString {
    // Combine components into attributed string
    return NSAttributedString(string: "")
}

// Component constructors
func text(_ string: String, font: String? = nil, color: String? = nil) -> AttributedStringComponent {
    var attrs: [NSAttributedString.Key: Any] = [:]
    if let font = font { attrs[.font] = font }
    if let color = color { attrs[.foregroundColor] = color }
    return AttributedStringComponent(text: string, attributes: attrs)
}

// Usage
let attributedString = makeAttributedString {
    text("Hello ", font: "Bold", color: "red")
    text("World", font: "Regular", color: "blue")
}

// ✅ Test assertion builder
@resultBuilder
struct AssertionBuilder {
    static func buildBlock(_ assertions: Assertion...) -> [Assertion] {
        assertions
    }
}

protocol Assertion {
    func assert() throws
}

struct EqualAssertion<T: Equatable>: Assertion {
    let actual: T
    let expected: T

    func assert() throws {
        if actual != expected {
            throw AssertionError.notEqual
        }
    }
}

struct TrueAssertion: Assertion {
    let value: Bool

    func assert() throws {
        if !value {
            throw AssertionError.notTrue
        }
    }
}

enum AssertionError: Error {
    case notEqual
    case notTrue
}

func test(@AssertionBuilder assertions: () -> [Assertion]) throws {
    for assertion in assertions() {
        try assertion.assert()
    }
}

// Usage
func runTests() throws {
    try test {
        EqualAssertion(actual: 2 + 2, expected: 4)
        TrueAssertion(value: true)
        EqualAssertion(actual: "hello", expected: "hello")
    }
}

// ✅ SwiftUI-like view builder (simplified example)
@resultBuilder
struct ViewBuilder {
    static func buildBlock<Content: View>(_ content: Content) -> Content {
        content
    }

    static func buildBlock<C1: View, C2: View>(_ c1: C1, _ c2: C2) -> TupleView<(C1, C2)> {
        TupleView((c1, c2))
    }

    static func buildOptional<Content: View>(_ content: Content?) -> Content? {
        content
    }

    static func buildEither<First: View, Second: View>(first: First) -> _ConditionalContent<First, Second> {
        .first(first)
    }

    static func buildEither<First: View, Second: View>(second: Second) -> _ConditionalContent<First, Second> {
        .second(second)
    }
}

protocol View {}

struct Text: View {
    let content: String
    init(_ content: String) { self.content = content }
}

struct TupleView<Content>: View {
    let content: Content
    init(_ content: Content) { self.content = content }
}

enum _ConditionalContent<First: View, Second: View>: View {
    case first(First)
    case second(Second)
}

struct VStack<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
}

// Usage
func makeView(isLoggedIn: Bool) -> some View {
    VStack {
        Text("Header")

        if isLoggedIn {
            Text("Welcome back!")
        } else {
            Text("Please log in")
        }
    }
}

// ✅ Configuration builder
@resultBuilder
struct ConfigurationBuilder {
    static func buildBlock(_ settings: Setting...) -> Configuration {
        Configuration(settings: settings)
    }
}

struct Setting {
    let key: String
    let value: Any
}

struct Configuration {
    let settings: [Setting]
}

func configure(@ConfigurationBuilder builder: () -> Configuration) -> Configuration {
    builder()
}

// Usage
let config = configure {
    Setting(key: "timeout", value: 30)
    Setting(key: "retries", value: 3)
    Setting(key: "baseURL", value: "https://api.example.com")
}
```

**Additional Explanation:**

**Result Builder Requirements:**

A result builder must implement at least one `buildBlock` method:

```swift
@resultBuilder
struct Builder {
    static func buildBlock(_ components: Component...) -> Result {
        // Combine components into result
    }
}
```

**Optional Methods:**

- `buildOptional`: Handle `if` without `else`
- `buildEither(first:)` and `buildEither(second:)`: Handle `if-else`
- `buildArray`: Handle `for` loops
- `buildExpression`: Transform individual expressions
- `buildFinalResult`: Transform final result
- `buildLimitedAvailability`: Handle availability checks

**Common Patterns:**

**Simple Collection Builder:**
```swift
@resultBuilder
struct ArrayBuilder<Element> {
    static func buildBlock(_ elements: Element...) -> [Element] {
        elements
    }
}
```

**Conditional Support:**
```swift
static func buildOptional(_ item: Element?) -> Element? {
    item
}

static func buildEither(first: Element) -> Element {
    first
}

static func buildEither(second: Element) -> Element {
    second
}
```

**Loop Support:**
```swift
static func buildArray(_ elements: [Element]) -> [Element] {
    elements.flatMap { $0 }
}
```

**When to Use Result Builders:**

- Creating DSLs for specific domains
- Building declarative APIs
- Reducing boilerplate in repetitive structures
- Improving API ergonomics
- Type-safe configuration

**When NOT to Use:**

- Simple list construction (use arrays directly)
- When imperative code is clearer
- When the abstraction adds confusion
- For one-off use cases

**Best Practices:**

- Keep result builders simple and focused
- Document expected usage patterns
- Provide clear error messages
- Support common Swift control flow (if, for, etc.)
- Consider performance implications
- Test edge cases thoroughly
- Use generic constraints when appropriate

**References:**

- [Swift Result Builders Documentation](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/advancedoperators/#Result-Builders)
- [Swift Evolution: Result Builders](https://github.com/apple/swift-evolution/blob/main/proposals/0289-result-builders.md)
- [WWDC: What's new in SwiftUI](https://developer.apple.com/videos/play/wwdc2020/10041/)
