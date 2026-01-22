---
title: Rule Title (e.g., Avoid Retain Cycles)
impact: CRITICAL | HIGH | MEDIUM-HIGH | MEDIUM | LOW-MEDIUM | LOW
impactDescription: Expected performance/stability improvement (e.g., Prevent memory leaks, 2-5× performance boost)
tags: related-tags, comma-separated, swift-concurrency, memory-management
---

## Rule Title

Provide a brief description of the rule in one or two sentences.

**Bad Example (Problematic Pattern):**

```swift
// Example of problematic code
class ViewController: UIViewController {
    var closure: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        // ❌ Strongly captures self, creating retain cycle
        closure = {
            self.updateUI()
        }
    }

    func updateUI() {
        // UI update logic
    }
}
```

**Good Example (Recommended Pattern):**

```swift
// Example of correct code
class ViewController: UIViewController {
    var closure: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        // ✅ Uses [weak self] to prevent retain cycle
        closure = { [weak self] in
            self?.updateUI()
        }
    }

    func updateUI() {
        // UI update logic
    }
}
```

**Additional Explanation (Optional):**

Provide additional context about the rule's rationale, exceptions, and considerations.

- Why this rule is important
- When to apply it
- Edge cases to watch out for

**References (Optional):**

- [Swift Official Documentation](https://docs.swift.org/)
- [Related WWDC Session](https://developer.apple.com/)
