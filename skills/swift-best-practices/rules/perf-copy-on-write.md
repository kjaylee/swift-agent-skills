---
title: Copy-on-Write Optimization
impact: CRITICAL
impactDescription: 2-10× performance improvement, prevents unnecessary copying
tags: performance, copy-on-write, cow, value-types, collections
---

## Copy-on-Write Optimization

Understand and utilize Swift's Copy-on-Write (COW) mechanism to prevent unnecessary copying.

**Bad Example (unnecessary copying occurs):**

```swift
// ❌ Concerns about copying when passing large arrays to functions
struct DataProcessor {
    func processLargeArray(_ array: [Int]) -> [Int] {
        var mutableArray = array  // Copying occurs!
        mutableArray.append(999)
        return mutableArray
    }
}

// ❌ Creating a copy every time
class ViewModel {
    var items: [String] = []

    func updateItems() {
        var temp = items  // Unnecessary copy
        temp.append("New Item")
        items = temp
    }
}

// ❌ Custom type that ignores COW
struct LargeDataSet {
    // Using NSArray directly means no COW benefit
    private var storage: NSArray

    init(items: [Any]) {
        self.storage = items as NSArray
    }
}
```

**Good Example (utilizing COW):**

```swift
// ✅ Swift standard collections automatically support COW
struct DataProcessor {
    // No copy on read, copy only on modification
    func processLargeArray(_ array: [Int]) -> [Int] {
        var result = array  // Not copied yet
        result.append(999)  // Copy occurs here (only when needed)
        return result
    }

    // ✅ Prevent unnecessary copying with inout
    func appendToArray(_ array: inout [Int], value: Int) {
        array.append(value)  // Direct modification, no copy
    }
}

// ✅ Prevent unnecessary copying with direct modification
class ViewModel {
    var items: [String] = []

    func updateItems() {
        items.append("New Item")  // Direct modification, no intermediate copy
    }

    func batchUpdate(_ newItems: [String]) {
        items.append(contentsOf: newItems)  // Efficient batch update
    }
}

// ✅ Custom COW implementation
struct LargeDataSet {
    private final class Storage {
        var items: [Any]

        init(items: [Any]) {
            self.items = items
        }
    }

    private var storage: Storage

    init(items: [Any] = []) {
        self.storage = Storage(items: items)
    }

    // ✅ Copy only on write
    private mutating func ensureUniqueStorage() {
        if !isKnownUniquelyReferenced(&storage) {
            storage = Storage(items: storage.items)
        }
    }

    var items: [Any] {
        get { storage.items }
        set {
            ensureUniqueStorage()
            storage.items = newValue
        }
    }

    mutating func append(_ item: Any) {
        ensureUniqueStorage()
        storage.items.append(item)
    }
}

// ✅ Efficient value passing using COW
struct DataCache {
    private var data: [String: Data] = [:]

    // Read-only access - no copy
    func getData(for key: String) -> Data? {
        return data[key]
    }

    // Copy only on modification
    mutating func setData(_ data: Data, for key: String) {
        self.data[key] = data
    }

    // ✅ Even receiving a large dictionary as a parameter doesn't copy if only reading
    func merge(with other: [String: Data]) -> DataCache {
        var result = self
        result.data.merge(other) { _, new in new }
        return result
    }
}
```

**Additional Explanation:**

**How COW Works:**
1. When copying a value type, memory copying doesn't happen immediately
2. Actual copying only occurs when the original or copy is modified
3. Array, Dictionary, Set, String, etc. automatically support COW

**COW Optimization Tips:**
- Use `inout` parameters to prevent unnecessary copying
- Declare read-only operations with let
- When passing large collections, only references are passed (until modification)
- Use `isKnownUniquelyReferenced` when implementing COW in custom types

**Cautions:**
- Objective-C collections like NSArray, NSDictionary don't have COW
- Class properties inside structs always share references
- For performance-critical cases, verify copying with Instruments

**Performance Comparison:**
```swift
// Array with 1 million elements
let largeArray = Array(1...1_000_000)

// ✅ Fast thanks to COW (no copying)
let copy1 = largeArray
let copy2 = largeArray
let copy3 = largeArray

// Copying only occurs on modification
var mutableCopy = largeArray
mutableCopy[0] = 999  // Copy only happens here
```

**References:**

- [WWDC: Understanding Swift Performance](https://developer.apple.com/videos/play/wwdc2016/416/)
- [Swift Performance Tips](https://github.com/apple/swift/blob/main/docs/OptimizationTips.rst)
