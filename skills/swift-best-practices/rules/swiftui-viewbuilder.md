---
title: ViewBuilder Optimization
impact: MEDIUM
impactDescription: Reduces view creation cost, improves performance for complex view hierarchies
tags: swiftui, viewbuilder, performance, view-composition
---

## ViewBuilder Optimization

Use @ViewBuilder efficiently to optimize SwiftUI view performance.

**Bad Example (inefficient ViewBuilder usage):**

```swift
// ❌ Unnecessary AnyView usage
struct ContentView: View {
    let showDetail: Bool

    var body: some View {
        VStack {
            if showDetail {
                AnyView(DetailView())  // ❌ Type information loss, performance degradation
            } else {
                AnyView(SummaryView())
            }
        }
    }
}

// ❌ Complex nested conditionals
struct ComplexView: View {
    let state: ViewState

    var body: some View {
        VStack {
            if state == .loading {
                if state.hasError {
                    Text("Error while loading")
                } else {
                    ProgressView()
                }
            } else if state == .loaded {
                if state.data.isEmpty {
                    Text("No data")
                } else {
                    List(state.data) { item in
                        Text(item.name)
                    }
                }
            } else {
                Text("Unknown state")
            }
        }
    }
}

// ❌ Repeated modifiers
struct ItemsList: View {
    let items: [Item]

    var body: some View {
        VStack {
            ForEach(items) { item in
                Text(item.name)
                    .font(.headline)  // ❌ Repeated for each item
                    .foregroundColor(.blue)
                    .padding()
            }
        }
    }
}
```

**Good Example (optimized ViewBuilder):**

```swift
// ✅ Use Group to preserve types
struct ContentView: View {
    let showDetail: Bool

    @ViewBuilder
    var body: some View {
        VStack {
            if showDetail {
                DetailView()  // ✅ Type preserved
            } else {
                SummaryView()
            }
        }
    }
}

// ✅ Separate views by state for better clarity
enum ViewState {
    case loading
    case loaded([Item])
    case error(Error)
    case empty
}

struct ContentView: View {
    let state: ViewState

    var body: some View {
        VStack {
            stateView
        }
    }

    @ViewBuilder
    private var stateView: some View {
        switch state {
        case .loading:
            ProgressView()
        case .loaded(let items):
            loadedView(items: items)
        case .error(let error):
            ErrorView(error: error)
        case .empty:
            EmptyStateView()
        }
    }

    @ViewBuilder
    private func loadedView(items: [Item]) -> some View {
        if items.isEmpty {
            Text("No items")
        } else {
            List(items) { item in
                ItemRow(item: item)
            }
        }
    }
}

// ✅ Apply common styles with Style modifier
struct ItemsList: View {
    let items: [Item]

    var body: some View {
        VStack {
            ForEach(items) { item in
                Text(item.name)
            }
        }
        .modifier(ItemsListStyle())  // ✅ Apply once
    }
}

struct ItemsListStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.headline)
            .foregroundColor(.blue)
            .padding()
    }
}

// Or with extension
extension View {
    func itemsListStyle() -> some View {
        self
            .font(.headline)
            .foregroundColor(.blue)
            .padding()
    }
}

// ✅ Custom container with @ViewBuilder
struct Card<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)

            content()
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 4)
    }
}

// Usage
Card(title: "User Info") {
    Text("Name: John")
    Text("Age: 30")
    if user.isPremium {
        Text("Premium Member")
            .foregroundColor(.gold)
    }
}

// ✅ Optimize conditional views with buildEither
struct OptimizedConditionalView: View {
    let isExpanded: Bool

    var body: some View {
        VStack {
            headerView
        }
    }

    @ViewBuilder
    private var headerView: some View {
        // ✅ Can return different types based on condition
        if isExpanded {
            ExpandedHeader()
        } else {
            CompactHeader()
        }
    }
}

// ✅ Optional views with buildOptional
struct ProfileView: View {
    let user: User

    var body: some View {
        VStack {
            Text(user.name)

            premiumBadge  // ✅ Conditionally displayed
        }
    }

    @ViewBuilder
    private var premiumBadge: some View {
        if user.isPremium {
            Image(systemName: "star.fill")
                .foregroundColor(.yellow)
        }
    }
}

// ✅ Dynamic view creation with buildArray
struct DynamicList: View {
    let sections: [Section]

    var body: some View {
        VStack {
            buildSections()
        }
    }

    @ViewBuilder
    private func buildSections() -> some View {
        ForEach(sections) { section in
            SectionView(section: section)
        }
    }
}

// ✅ Complex conditions as computed properties
struct DashboardView: View {
    @StateObject private var viewModel: DashboardViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                headerSection
                statsSection
                recentActivitySection
            }
        }
    }

    @ViewBuilder
    private var headerSection: some View {
        if let user = viewModel.currentUser {
            UserHeaderView(user: user)
        }
    }

    @ViewBuilder
    private var statsSection: some View {
        if !viewModel.stats.isEmpty {
            StatsGrid(stats: viewModel.stats)
        }
    }

    @ViewBuilder
    private var recentActivitySection: some View {
        if !viewModel.recentActivities.isEmpty {
            RecentActivitiesList(activities: viewModel.recentActivities)
        } else {
            EmptyActivityView()
        }
    }
}

// ✅ DSL-style API with ViewBuilder
struct FormBuilder {
    @ViewBuilder
    static func buildForm(@ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            content()
        }
        .padding()
    }
}

// Usage
FormBuilder.buildForm {
    Text("Username")
        .font(.caption)
    TextField("Enter username", text: $username)

    Text("Password")
        .font(.caption)
    SecureField("Enter password", text: $password)
}

// ✅ Type-safe conditional rendering
struct TypeSafeView<T: View, F: View>: View {
    let condition: Bool
    let trueContent: T
    let falseContent: F

    init(
        _ condition: Bool,
        @ViewBuilder true trueContent: () -> T,
        @ViewBuilder false falseContent: () -> F
    ) {
        self.condition = condition
        self.trueContent = trueContent()
        self.falseContent = falseContent()
    }

    var body: some View {
        if condition {
            trueContent
        } else {
            falseContent
        }
    }
}

// Usage
TypeSafeView(isLoggedIn) {
    DashboardView()
} false: {
    LoginView()
}
```

**Additional Explanation:**

**Role of @ViewBuilder:**
- Combines multiple views into a single view
- Allows use of conditionals and loops
- Maintains type safety

**ViewBuilder Build Methods:**
1. `buildBlock`: Combines multiple views
2. `buildEither`: Handles if-else
3. `buildOptional`: Handles if-only cases
4. `buildArray`: Handles ForEach
5. `buildExpression`: Handles individual views

**Optimization Tips:**

1. **Avoid AnyView**:
```swift
// ❌ Bad
var body: some View {
    AnyView(content)
}

// ✅ Good
@ViewBuilder
var body: some View {
    content
}
```

2. **Extract common modifiers**:
```swift
// ❌ Repeated
ForEach(items) { item in
    Text(item).font(.title).padding()
}

// ✅ Once only
VStack {
    ForEach(items) { Text($0) }
}
.font(.title)
.padding()
```

3. **Separate complex conditions**:
```swift
@ViewBuilder
private var complexView: some View {
    switch state {
    case .a: ViewA()
    case .b: ViewB()
    case .c: ViewC()
    }
}
```

**Caveats:**
- @ViewBuilder has a limit of 10 child views (can be worked around with Group)
- AnyView should only be used as a last resort
- Type preservation is important in performance-critical areas

**References:**

- [SwiftUI ViewBuilder](https://developer.apple.com/documentation/swiftui/viewbuilder)
- [WWDC: Demystify SwiftUI](https://developer.apple.com/videos/play/wwdc2021/10022/)
- [Function Builders (SE-0289)](https://github.com/apple/swift-evolution/blob/main/proposals/0289-result-builders.md)
