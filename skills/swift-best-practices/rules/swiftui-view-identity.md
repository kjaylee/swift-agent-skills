---
title: SwiftUI View Identity Management
impact: MEDIUM
impactDescription: Prevents unnecessary view recreation, improves UI performance
tags: swiftui, view-identity, performance, id, ForEach
---

## SwiftUI View Identity Management

Properly manage SwiftUI View Identity to prevent unnecessary view recreation and state loss.

**Bad Example (incorrect identity management):**

```swift
// ❌ Using index in ForEach
struct ListView: View {
    let items: [String]

    var body: some View {
        List {
            ForEach(items.indices, id: \.self) { index in
                Text(items[index])  // ⚠️ Issues when item order changes
            }
        }
    }
}

// ❌ Unstable ID
struct UserRow: View {
    let user: User

    var body: some View {
        HStack {
            Text(user.name)
        }
        .id(UUID())  // ❌ Generates new ID every time
    }
}

// ❌ Unspecified identity in conditional rendering
struct ContentView: View {
    @State private var showDetail = false

    var body: some View {
        VStack {
            if showDetail {
                DetailView()  // ⚠️ Recreated each time it toggles
            } else {
                SummaryView()
            }
        }
    }
}
```

**Good Example (correct identity management):**

```swift
// ✅ Conform to Identifiable protocol
struct Item: Identifiable {
    let id: UUID
    let name: String
}

struct ListView: View {
    let items: [Item]

    var body: some View {
        List {
            ForEach(items) { item in
                Text(item.name)
            }
        }
    }
}

// ✅ Use stable ID
struct UserRow: View {
    let user: User

    var body: some View {
        HStack {
            Text(user.name)
        }
        .id(user.id)  // ✅ Stable ID
    }
}

// ✅ Control view identity with explicit ID
struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tag(0)
                .id(0)  // ✅ Unique identity per tab

            ProfileView()
                .tag(1)
                .id(1)
        }
    }
}

// ✅ Explicit ID for conditional views
struct DetailContainer: View {
    @State private var showDetail = false
    let itemID: UUID

    var body: some View {
        VStack {
            if showDetail {
                DetailView(itemID: itemID)
                    .id("detail-\(itemID)")  // ✅ Maintain unique identity
            } else {
                SummaryView(itemID: itemID)
                    .id("summary-\(itemID)")
            }
        }
    }
}

// ✅ Reset view when data changes
struct FormView: View {
    @State private var userData: UserData
    let userID: UUID

    var body: some View {
        Form {
            TextField("Name", text: $userData.name)
            TextField("Email", text: $userData.email)
        }
        .id(userID)  // ✅ Form resets when userID changes
    }
}

// ✅ Leverage identity in animations
struct AnimatedList: View {
    @State private var items: [Item] = []

    var body: some View {
        List {
            ForEach(items) { item in
                ItemRow(item: item)
                    .transition(.slide)
            }
            .onDelete(perform: deleteItems)
        }
        .animation(.default, value: items)  // ✅ Animate on items change
    }

    func deleteItems(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
    }
}

// ✅ Match views with Namespace
struct MatchedGeometryView: View {
    @State private var isExpanded = false
    @Namespace private var animation

    var body: some View {
        VStack {
            if !isExpanded {
                Circle()
                    .fill(.blue)
                    .frame(width: 50, height: 50)
                    .matchedGeometryEffect(id: "circle", in: animation)
            } else {
                Circle()
                    .fill(.blue)
                    .frame(width: 200, height: 200)
                    .matchedGeometryEffect(id: "circle", in: animation)
            }
        }
        .onTapGesture {
            withAnimation {
                isExpanded.toggle()
            }
        }
    }
}

// ✅ ID management in complex lists
struct Message: Identifiable {
    let id: UUID
    let text: String
    let timestamp: Date
}

struct ChatView: View {
    @State private var messages: [Message] = []

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack {
                    ForEach(messages) { message in
                        MessageRow(message: message)
                            .id(message.id)  // ✅ Clear identity for each message
                    }
                }
            }
            .onChange(of: messages.count) { _ in
                // Scroll to last message
                if let lastMessage = messages.last {
                    proxy.scrollTo(lastMessage.id)
                }
            }
        }
    }
}

struct MessageRow: View {
    let message: Message

    var body: some View {
        Text(message.text)
    }
}
```

**Additional Explanation:**

**What is View Identity?**
- How SwiftUI distinguishes and tracks view updates
- Same identity maintains state, different identity creates anew

**Identity Determination Factors:**
1. **Structural position**: Position in view hierarchy
2. **Type**: Type of the View
3. **Explicit ID**: Specified with `.id()` modifier

**When to use `.id()`:**
- Distinguishing items in ForEach
- Resetting state of conditional views
- Differentiating multiple views of same type
- Scrolling to specific position in ScrollView

**Identifiable vs id(_:):**
```swift
// Identifiable protocol
struct Item: Identifiable {
    let id: UUID
    let name: String
}

ForEach(items) { item in  // id not needed
    Text(item.name)
}

// id(_:) modifier
struct NonIdentifiable {
    let name: String
}

ForEach(items, id: \.name) { item in  // Use name as ID
    Text(item.name)
}
```

**Caveats:**
- IDs must be stable and unique
- Don't use UUID() or Random values as IDs
- Using index as ID causes issues when reordering items
- `.id()` forces view recreation, so use judiciously

**References:**

- [SwiftUI View Identity](https://developer.apple.com/documentation/swiftui/view-identity)
- [WWDC: Demystify SwiftUI](https://developer.apple.com/videos/play/wwdc2021/10022/)
