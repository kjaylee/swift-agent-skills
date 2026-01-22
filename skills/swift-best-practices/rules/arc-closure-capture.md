---
title: Use Closure Capture Lists
impact: CRITICAL
impactDescription: Prevent memory leaks, avoid unintended object retention
tags: closures, capture-list, weak, unowned, memory-management
---

## Use Closure Capture Lists

Explicitly use capture lists when closures capture external values to clarify intent and prevent memory issues.

**Bad Example (Implicit Strong Capture):**

```swift
class NetworkService {
    var baseURL: URL
    var authToken: String?

    init(baseURL: URL) {
        self.baseURL = baseURL
    }

    func fetchUserData(completion: @escaping (User?) -> Void) {
        // ❌ Strongly captures self, creating potential retain cycle
        URLSession.shared.dataTask(with: baseURL) { data, _, _ in
            guard let data = data else {
                completion(nil)
                return
            }

            // Strongly references self
            let user = self.parseUser(data)
            completion(user)
        }.resume()
    }

    private func parseUser(_ data: Data) -> User? {
        // Parsing logic
        return nil
    }
}

// Unintended behavior when array changes
class ViewController: UIViewController {
    var items: [String] = ["A", "B", "C"]

    func setupButtons() {
        // ❌ Strongly captures items array
        let button = UIButton()
        button.addAction(UIAction { _ in
            print(self.items.count)  // Strong reference to both self and items
        }, for: .touchUpInside)
    }
}
```

**Good Example (Explicit Capture List):**

```swift
class NetworkService {
    var baseURL: URL
    var authToken: String?

    init(baseURL: URL) {
        self.baseURL = baseURL
    }

    func fetchUserData(completion: @escaping (User?) -> Void) {
        // ✅ Explicitly uses [weak self]
        URLSession.shared.dataTask(with: baseURL) { [weak self] data, _, _ in
            guard let self = self,
                  let data = data else {
                completion(nil)
                return
            }

            let user = self.parseUser(data)
            completion(user)
        }.resume()
    }

    private func parseUser(_ data: Data) -> User? {
        // Parsing logic
        return nil
    }
}

// Capturing only specific values
class ViewController: UIViewController {
    var items: [String] = ["A", "B", "C"]
    var isEnabled: Bool = true

    func setupButtons() {
        // ✅ Explicitly captures only needed values
        let count = items.count
        let button = UIButton()

        button.addAction(UIAction { [weak self, count] _ in
            guard let self = self else { return }
            print("Original count: \(count)")
            print("Current count: \(self.items.count)")
        }, for: .touchUpInside)
    }

    func processData() {
        // ✅ Captures value type to isolate changes
        let currentItems = items

        DispatchQueue.global().async { [weak self] in
            // currentItems is a copy
            let processed = currentItems.map { $0.uppercased() }

            DispatchQueue.main.async { [weak self] in
                self?.updateUI(with: processed)
            }
        }
    }

    func updateUI(with items: [String]) {
        self.items = items
    }
}

// Using unowned self (when lifecycle is guaranteed)
class DataProcessor {
    let configuration: Configuration

    init(configuration: Configuration) {
        self.configuration = configuration

        // ✅ Configuration exists as long as DataProcessor exists
        configuration.onChange = { [unowned self] in
            self.reconfigure()
        }
    }

    func reconfigure() {
        // Reconfiguration logic
    }
}

class Configuration {
    var onChange: (() -> Void)?
}
```

**Additional Explanation:**

**Capture List Patterns:**

1. **weak self pattern** (most common):
```swift
{ [weak self] in
    guard let self = self else { return }
    // Use self
}
```

2. **Capturing only specific properties**:
```swift
{ [weak self] in
    guard let viewModel = self?.viewModel else { return }
    // Use only viewModel
}
```

3. **Capturing multiple values simultaneously**:
```swift
{ [weak self, weak delegate, count] in
    // Use self, delegate, count
}
```

4. **Creating snapshots with value type capture**:
```swift
let snapshot = currentState
{ [snapshot] in
    // Use snapshot (isolated from changes)
}
```

**Cautions:**
- Always consider using capture lists in async closures
- Capturing only needed properties instead of `self` is clearer
- Value types are copied and unaffected by original changes
- Especially important in GCD blocks, completion handlers, animation blocks

**References:**

- [Swift Closures Documentation](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/closures/)
- [Automatic Reference Counting](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/automaticreferencecounting/)
