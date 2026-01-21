---
title: SwiftUI State 관리
impact: MEDIUM
impactDescription: 상태 변경 최소화, 불필요한 뷰 업데이트 방지
tags: swiftui, state, binding, observedobject, stateobject, environment
---

## SwiftUI State 관리

@State, @Binding, @ObservedObject, @StateObject 등을 올바르게 사용하여 효율적인 상태 관리를 구현합니다.

**잘못된 예시 (잘못된 상태 관리):**

```swift
// ❌ @ObservedObject를 뷰가 소유
struct ContentView: View {
    @ObservedObject var viewModel = ViewModel()  // ⚠️ 뷰 재생성 시 새 인스턴스
    
    var body: some View {
        Text(viewModel.title)
    }
}

// ❌ @State로 참조 타입 관리
struct ListView: View {
    @State var items: NSMutableArray = []  // ❌ 변경 감지 안 됨
    
    var body: some View {
        List {
            ForEach(items as! [Item], id: \.id) { item in
                Text(item.name)
            }
        }
    }
}

// ❌ 불필요하게 큰 범위의 상태
class MassiveViewModel: ObservableObject {
    @Published var userProfile: UserProfile
    @Published var settings: Settings
    @Published var notifications: [Notification]
    // 모든 변경사항이 전체 뷰 재렌더링
}
```

**올바른 예시 (올바른 상태 관리):**

```swift
// ✅ @StateObject로 뷰가 소유하는 객체
struct ContentView: View {
    @StateObject private var viewModel = ViewModel()  // ✅ 생명주기 관리
    
    var body: some View {
        Text(viewModel.title)
    }
}

// ✅ @State는 값 타입에만 사용
struct CounterView: View {
    @State private var count = 0  // ✅ Int는 값 타입
    @State private var items: [Item] = []  // ✅ Array는 값 타입
    
    var body: some View {
        VStack {
            Text("\(count)")
            Button("Increment") {
                count += 1
            }
        }
    }
}

// ✅ 세분화된 상태 관리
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

// ✅ @Binding으로 양방향 바인딩
struct ToggleRow: View {
    let title: String
    @Binding var isOn: Bool  // ✅ 부모에서 전달받은 상태
    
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

// ✅ @ObservedObject는 외부에서 생성된 객체
struct DetailView: View {
    @ObservedObject var viewModel: DetailViewModel  // ✅ 외부에서 주입
    
    var body: some View {
        Text(viewModel.content)
    }
}

// ✅ 지역 상태 vs 공유 상태
struct FormView: View {
    // ✅ 지역 상태: 이 뷰에서만 사용
    @State private var inputText = ""
    @State private var isEditing = false
    
    // ✅ 공유 상태: 다른 뷰와 공유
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

// ✅ Equatable로 불필요한 업데이트 방지
struct Item: Equatable, Identifiable {
    let id: UUID
    let name: String
    let price: Double
    
    static func == (lhs: Item, rhs: Item) -> Bool {
        lhs.id == rhs.id  // ID만 비교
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

// ✅ @Published 세분화
class ProductViewModel: ObservableObject {
    // ✅ 각 프로퍼티를 개별적으로 발행
    @Published var title: String = ""
    @Published var price: Double = 0.0
    @Published var isInStock: Bool = true
    
    // ✅ 자주 변하지 않는 것은 private
    private var inventory: [Product] = []
    
    // ✅ 계산된 프로퍼티는 @Published 불필요
    var formattedPrice: String {
        "$\(price, specifier: "%.2f")"
    }
}

// ✅ withAnimation으로 상태 변경 제어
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
                    isExpanded.toggle()  // ✅ 애니메이션과 함께 상태 변경
                }
            }
        }
    }
}

// ✅ onChange로 부작용 처리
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
        // 검색 로직
    }
}

// ✅ @AppStorage로 UserDefaults 연동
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

**추가 설명:**

**상태 프로퍼티 래퍼 선택 가이드:**

| 래퍼 | 사용 시기 | 소유권 |
|------|----------|--------|
| @State | 뷰 내부의 단순한 값 타입 | 뷰가 소유 |
| @StateObject | 뷰가 생성하는 ObservableObject | 뷰가 소유 |
| @ObservedObject | 외부에서 주입되는 ObservableObject | 외부 소유 |
| @Binding | 부모에서 전달받은 값 (양방향) | 부모 소유 |
| @Environment | 환경 값 읽기 | 시스템/부모 제공 |
| @EnvironmentObject | 환경에서 주입되는 ObservableObject | 조상 뷰 제공 |
| @AppStorage | UserDefaults와 동기화 | UserDefaults |

**성능 최적화 팁:**
1. **상태를 가능한 한 작게**: 필요한 부분만 @Published
2. **계산된 프로퍼티 활용**: 파생 상태는 계산으로
3. **Equatable 구현**: 불필요한 업데이트 방지
4. **private 사용**: 외부 노출 최소화

**주의사항:**
- @State는 private으로 선언
- @StateObject는 뷰가 소유할 때만
- @ObservedObject는 재생성되면 새 인스턴스
- @EnvironmentObject는 주입 확인 필요

**참고 자료:**

- [SwiftUI State Management](https://developer.apple.com/documentation/swiftui/state-and-data-flow)
- [WWDC: Data Essentials in SwiftUI](https://developer.apple.com/videos/play/wwdc2020/10040/)
