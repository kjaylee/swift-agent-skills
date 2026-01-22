---
title: SwiftUI State Management
impact: MEDIUM
impactDescription: Minimizes state changes, prevents unnecessary view updates
tags: swiftui, state, binding, observedobject, stateobject, environment
---

## SwiftUI State Management

Use @State, @Binding, @ObservedObject, @StateObject, etc. correctly to implement efficient state management.

**Bad Example (incorrect state management):**

```swift
// ❌ @ObservedObject owned by view
struct ContentView: View {
    @ObservedObject var viewModel = ViewModel()  // ⚠️ New instance on view recreation

    var body: some View {
        Text(viewModel.title)
    }
}

// ❌ @State with reference types
struct ListView: View {
    @State var items: NSMutableArray = []  // ❌ Changes not detected

    var body: some View {
        List {
            ForEach(items as! [Item], id: \.id) { item in
                Text(item.name)
            }
        }
    }
}

// ❌ Unnecessarily broad state scope
class MassiveViewModel: ObservableObject {
    @Published var userProfile: UserProfile
    @Published var settings: Settings
    @Published var notifications: [Notification]
    // All changes cause full view re-render
}
```

**Good Example (correct state management):**

```swift
// ✅ @StateObject for view-owned objects
struct ContentView: View {
    @StateObject private var viewModel = ViewModel()  // ✅ Lifecycle managed

    var body: some View {
        Text(viewModel.title)
    }
}

// ✅ @State only for value types
struct CounterView: View {
    @State private var count = 0  // ✅ Int is a value type
    @State private var items: [Item] = []  // ✅ Array is a value type

    var body: some View {
        VStack {
            Text("\(count)")
            Button("Increment") {
                count += 1
            }
        }
    }
}

// ✅ Granular state management
class UserProfileViewModel: ObservableObject {
    @Published var name: String = ""
    @Published var email: String = ""
}

class SettingsViewModel: ObservableObject {
    @Published var isDarkMode: Bool = false
    @Published var notificationsEnabled: Bool = true
}

struct ProfileView: View {
    @StateObject private var profileVM = UserProfileViewModel()
    @StateObject private var settingsVM = SettingsViewModel()

    var body: some View {
        VStack {
            ProfileSection(viewModel: profileVM)
            SettingsSection(viewModel: settingsVM)
        }
    }
}

// ✅ @Binding for two-way binding
struct ToggleRow: View {
    let title: String
    @Binding var isOn: Bool  // ✅ State passed from parent

    var body: some View {
        Toggle(title, isOn: $isOn)
    }
}

struct ParentView: View {
    @State private var isEnabled = false

    var body: some View {
        ToggleRow(title: "Enable Feature", isOn: $isEnabled)
    }
}

// ✅ @ObservedObject for externally created objects
struct DetailView: View {
    @ObservedObject var viewModel: DetailViewModel  // ✅ Injected from outside

    var body: some View {
        Text(viewModel.content)
    }
}

// ✅ Local state vs shared state
struct FormView: View {
    // ✅ Local state: used only in this view
    @State private var inputText = ""
    @State private var isEditing = false

    // ✅ Shared state: shared with other views
    @EnvironmentObject var userSession: UserSession

    var body: some View {
        VStack {
            TextField("Input", text: $inputText)
                .onTapGesture {
                    isEditing = true
                }

            if userSession.isLoggedIn {
                Text("Logged in as \(userSession.username)")
            }
        }
    }
}

// ✅ Prevent unnecessary updates with Equatable
struct Item: Equatable, Identifiable {
    let id: UUID
    let name: String
    let price: Double

    static func == (lhs: Item, rhs: Item) -> Bool {
        lhs.id == rhs.id  // Compare ID only
    }
}

struct ItemRow: View, Equatable {
    let item: Item

    var body: some View {
        HStack {
            Text(item.name)
            Spacer()
            Text("$\(item.price, specifier: "%.2f")")
        }
    }

    static func == (lhs: ItemRow, rhs: ItemRow) -> Bool {
        lhs.item == rhs.item
    }
}

// ✅ Granular @Published
class ProductViewModel: ObservableObject {
    // ✅ Publish each property individually
    @Published var title: String = ""
    @Published var price: Double = 0.0
    @Published var isInStock: Bool = true

    // ✅ Infrequently changing properties can be private
    private var inventory: [Product] = []

    // ✅ Computed properties don't need @Published
    var formattedPrice: String {
        "$\(price, specifier: "%.2f")"
    }
}

// ✅ Control state changes with withAnimation
struct AnimatedView: View {
    @State private var isExpanded = false

    var body: some View {
        VStack {
            if isExpanded {
                Text("Details")
                    .transition(.slide)
            }

            Button("Toggle") {
                withAnimation {
                    isExpanded.toggle()  // ✅ State change with animation
                }
            }
        }
    }
}

// ✅ Handle side effects with onChange
struct SearchView: View {
    @State private var searchText = ""
    @State private var results: [SearchResult] = []

    var body: some View {
        VStack {
            TextField("Search", text: $searchText)
                .onChange(of: searchText) { newValue in
                    performSearch(newValue)
                }

            List(results) { result in
                Text(result.title)
            }
        }
    }

    func performSearch(_ query: String) {
        // Search logic
    }
}

// ✅ Sync with UserDefaults using @AppStorage
struct SettingsView: View {
    @AppStorage("theme") private var theme: String = "light"
    @AppStorage("fontSize") private var fontSize: Double = 14.0

    var body: some View {
        Form {
            Picker("Theme", selection: $theme) {
                Text("Light").tag("light")
                Text("Dark").tag("dark")
            }

            Stepper("Font Size: \(fontSize)", value: $fontSize, in: 10...24)
        }
    }
}
```

**Additional Explanation:**

**State Property Wrapper Selection Guide:**

| Wrapper | When to Use | Ownership |
|---------|-------------|-----------|
| @State | Simple value types inside view | View owns |
| @StateObject | ObservableObject created by view | View owns |
| @ObservedObject | ObservableObject injected from outside | External ownership |
| @Binding | Value passed from parent (two-way) | Parent owns |
| @Environment | Read environment values | System/parent provides |
| @EnvironmentObject | ObservableObject injected in environment | Ancestor view provides |
| @AppStorage | Synced with UserDefaults | UserDefaults |

**Performance Optimization Tips:**
1. **Keep state as small as possible**: Only @Published what's needed
2. **Use computed properties**: Derive state through computation
3. **Implement Equatable**: Prevent unnecessary updates
4. **Use private**: Minimize external exposure

**Caveats:**
- @State should be declared private
- @StateObject only when view owns it
- @ObservedObject creates new instance when recreated
- @EnvironmentObject requires injection verification

**References:**

- [SwiftUI State Management](https://developer.apple.com/documentation/swiftui/state-and-data-flow)
- [WWDC: Data Essentials in SwiftUI](https://developer.apple.com/videos/play/wwdc2020/10040/)
