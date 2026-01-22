---
name: swift-best-practices
description: Swift 및 SwiftUI 성능 최적화 가이드라인. "Swift 코드 리뷰", "성능 최적화", "메모리 누수 확인", "SwiftUI 최적화" 요청 시 사용
metadata:
  author: swift-agent-skills
  version: "1.0.0"
  argument-hint: <file-or-pattern>
---

# Swift Best Practices

A comprehensive performance optimization guide for Swift and SwiftUI applications. Includes 17 rules across 5 categories, prioritized by impact to guide automatic refactoring and code generation.

## When to Apply

Refer to these guidelines when:
- Writing new Swift code or SwiftUI views
- Implementing data fetching or asynchronous operations
- Reviewing code for performance issues
- Refactoring existing Swift/SwiftUI code
- Optimizing memory usage or load times
- Debugging memory leaks or retain cycles

## Rule Categories by Priority

| Priority | Category | Impact | Prefix |
|---------|---------|-------|-------|
| 1 | Memory Management & ARC | CRITICAL | `arc-` |
| 2 | Performance Optimization | CRITICAL | `perf-` |
| 3 | Concurrency | HIGH | `concurrency-` |
| 4 | Type Safety | MEDIUM-HIGH | `type-` |
| 5 | SwiftUI Optimization | MEDIUM | `swiftui-` |

## Quick Reference

### 1. Memory Management & ARC (CRITICAL)

Memory leaks and retain cycles are the primary causes of app crashes and memory warnings. Preventing them provides the greatest stability improvements.

**Key Rules:**
- Use `[weak self]` or `[unowned self]` in closures
- Use `weak` references in delegate patterns
- Declare one side as `weak` in bidirectional references

### 2. Performance Optimization (CRITICAL)

Choosing the right types and leveraging Copy-on-Write significantly impacts app performance.

**Key Rules:**
- Use value types (struct) for small data, reference types (class) for complex shared data
- Leverage Copy-on-Write characteristics of arrays, dictionaries, etc.
- Optimize protocol witness tables
- Prevent unnecessary copying

### 3. Concurrency (HIGH)

Correctly using Swift Concurrency (async/await) prevents data races and improves performance.

**Key Rules:**
- Use async/await for asynchronous programming
- Prevent data races with actors
- Use TaskGroup for parallel processing
- Conform to Sendable protocol

### 4. Type Safety (MEDIUM-HIGH)

Leveraging Swift's powerful type system reduces runtime errors.

**Key Rules:**
- Safe optional handling (guard let, if let, optional chaining)
- Leverage generic constraints
- Use appropriate type inference and explicit type declarations

### 5. SwiftUI Optimization (MEDIUM)

Reducing unnecessary view re-renders improves UI responsiveness.

**Key Rules:**
- Manage view identity correctly
- Use @State, @Binding, @ObservedObject appropriately
- Optimize ViewBuilder

## Usage

This skill is automatically used by agents. Request like this:

```
Review this Swift code
```
```
Check for memory leaks
```
```
Optimize this SwiftUI view
```

## Full Documentation

For detailed content of all rules, refer to individual files in the `rules/` directory.
