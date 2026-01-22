---
title: Collection Performance Optimization
impact: CRITICAL
impactDescription: 2-5× performance improvement, reduced memory allocation
tags: performance, collections, array, dictionary, set, optimization
---

## Collection Performance Optimization

Optimize performance by selecting appropriate collection types and using efficient patterns.

**Bad Example (inefficient collection usage):**

```swift
// ❌ Using Array for duplicate checking (O(n) operation)
var users: [String] = []

func addUser(_ name: String) {
    if !users.contains(name) {  // O(n) search
        users.append(name)
    }
}

// ❌ Repeated insertion/deletion in the middle of array
func removeAllOddNumbers(from numbers: inout [Int]) {
    for i in (0..<numbers.count).reversed() {
        if numbers[i] % 2 != 0 {
            numbers.remove(at: i)  // O(n) operation repeated
        }
    }
}

// ❌ Adding bulk data without capacity reservation
func generate LargeArray() -> [Int] {
    var result: [Int] = []
    for i in 0..<100_000 {
        result.append(i)  // Repeated reallocation
    }
    return result
}

// ❌ Using custom type as Dictionary key (Hashable not implemented)
struct User {
    let id: Int
    let name: String
}

var userCache: [User: Data] = [:]  // Compile error!
```

**Good Example (efficient collection usage):**

```swift
// ✅ Use Set for duplicate checking (O(1) operation)
var users: Set<String> = []

func addUser(_ name: String) {
    users.insert(name)  // O(1) operation, automatically prevents duplicates
}

// ✅ Efficient removal with filter
func removeAllOddNumbers(from numbers: inout [Int]) {
    numbers = numbers.filter { $0 % 2 == 0 }  // Process all at once
}

// Or use removeAll(where:)
func removeAllOddNumbersInPlace(from numbers: inout [Int]) {
    numbers.removeAll(where: { $0 % 2 != 0 })  // In-place modification
}

// ✅ Reserve capacity in advance
func generateLargeArray() -> [Int] {
    var result: [Int] = []
    result.reserveCapacity(100_000)  // Pre-allocate memory
    for i in 0..<100_000 {
        result.append(i)  // No reallocation
    }
    return result
}

// Or
func generateLargeArrayBetter() -> [Int] {
    return Array(0..<100_000)  // More efficient
}

// ✅ Implement Hashable to enable Dictionary key usage
struct User: Hashable {
    let id: Int
    let name: String
}

var userCache: [User: Data] = [:]

// ✅ Choosing appropriate collection types
class DataManager {
    // Maintain order, need index access → Array
    var items: [Item] = []

    // Unique values, need fast lookup → Set
    var uniqueIDs: Set<UUID> = []

    // Key-value mapping, need fast lookup → Dictionary
    var itemsById: [UUID: Item] = [:]

    // ✅ Using appropriate methods
    func updateItem(_ item: Item) {
        // Search with firstIndex(where:)
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index] = item
        }
    }

    // ✅ Fast lookup with Dictionary
    func getItem(by id: UUID) -> Item? {
        return itemsById[id]  // O(1)
    }
}

// ✅ Efficient processing of large data
class ImageProcessor {
    // Lazy evaluation with lazy
    func processImages(_ urls: [URL]) -> [UIImage] {
        return urls.compactMap { url in
            // Process sequentially without loading all into memory
            loadImage(from: url)
        }
    }

    // Or utilize Sequence protocol
    func processImagesLazy(_ urls: [URL]) -> LazyMapSequence<[URL], UIImage?> {
        return urls.lazy.map { loadImage(from: $0) }
    }

    private func loadImage(from url: URL) -> UIImage? {
        // Load image
        return nil
    }
}

// ✅ Additional optimization with ContiguousArray (when containing only value types)
struct FastArray {
    // Faster when no classes or @objc protocols
    var values: ContiguousArray<Int> = []
}

// ✅ Efficient sub-array processing with ArraySlice
func processChunk(_ numbers: [Int]) {
    let middleChunk = numbers[10..<20]  // ArraySlice, no copy

    // Process with ArraySlice
    processSlice(middleChunk)

    // Convert to Array for long-term storage
    let permanentCopy = Array(middleChunk)
}

func processSlice(_ slice: ArraySlice<Int>) {
    // Process slice (references original, no copy)
    print(slice.count)
}
```

**Additional Explanation:**

**Collection Selection Guide:**
- **Array**: Maintain order, index access, allow duplicate values
- **Set**: Unique values, order irrelevant, fast membership test (O(1))
- **Dictionary**: Key-value mapping, fast lookup (O(1))

**Performance Tips:**
1. **Capacity reservation**: Use `reserveCapacity()` when size is known
2. **Appropriate operations**: `contains` for Set, index access for Array
3. **lazy evaluation**: Use `lazy` for large data
4. **ArraySlice**: Use ArraySlice for temporary sub-arrays
5. **removeAll(where:)**: Conditional deletion all at once

**Time Complexity Comparison:**
```swift
// Array
array.contains(element)          // O(n)
array.append(element)            // O(1) average, O(n) worst
array.remove(at: index)          // O(n)
array[index]                     // O(1)

// Set
set.contains(element)            // O(1) average
set.insert(element)              // O(1) average
set.remove(element)              // O(1) average

// Dictionary
dict[key]                        // O(1) average
dict[key] = value                // O(1) average
dict.removeValue(forKey: key)    // O(1) average
```

**References:**

- [Swift Standard Library - Collections](https://developer.apple.com/documentation/swift/collections)
- [WWDC: High Performance Auto Layout](https://developer.apple.com/videos/play/wwdc2018/220/)
