---
title: Avoid Retain Cycles
impact: CRITICAL
impactDescription: Prevent memory leaks, reduce app crashes and memory warnings
tags: memory-management, arc, retain-cycle, weak, unowned
---

## Avoid Retain Cycles

Prevent retain cycles in closures, delegates, and bidirectional references to avoid memory leaks.

**Bad Example (Retain Cycle Occurs):**

```swift
class ViewController: UIViewController {
    var onUpdate: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()

        // ❌ Creates retain cycle by strongly capturing self
        onUpdate = {
            self.updateUI()
            print(self.title ?? "")
        }
    }

    func updateUI() {
        // Update UI
    }
}

// Retain cycle in delegate pattern
class DataManager {
    // ❌ Creates retain cycle with strong reference
    var delegate: DataManagerDelegate?
}

protocol DataManagerDelegate: AnyObject {
    func dataDidUpdate()
}

class Controller: DataManagerDelegate {
    let dataManager = DataManager()

    init() {
        dataManager.delegate = self  // Retain cycle!
    }

    func dataDidUpdate() {
        // Handle update
    }
}
```

**Good Example (Retain Cycle Prevented):**

```swift
class ViewController: UIViewController {
    var onUpdate: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()

        // ✅ Prevents retain cycle using [weak self]
        onUpdate = { [weak self] in
            guard let self = self else { return }
            self.updateUI()
            print(self.title ?? "")
        }
    }

    func updateUI() {
        // Update UI
    }
}

// Using weak in delegate pattern
class DataManager {
    // ✅ Prevents retain cycle with weak reference
    weak var delegate: DataManagerDelegate?
}

protocol DataManagerDelegate: AnyObject {
    func dataDidUpdate()
}

class Controller: DataManagerDelegate {
    let dataManager = DataManager()

    init() {
        dataManager.delegate = self  // Safe!
    }

    func dataDidUpdate() {
        // Handle update
    }
}
```

**Additional Explanation:**

- **Closure Capture**: Always consider using `[weak self]` or `[unowned self]` when using `self` in closures
- **Delegate Pattern**: Always declare delegates as `weak` (`weak var delegate: SomeDelegate?`)
- **Bidirectional References**: Use `weak` when a child references its parent in parent-child relationships
- **unowned vs weak**: Use `unowned` only when certain the object will never be `nil`, otherwise use `weak`

**References:**

- [Swift ARC Official Documentation](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/automaticreferencecounting/)
- [WWDC: Understanding Swift Performance](https://developer.apple.com/videos/play/wwdc2016/416/)
