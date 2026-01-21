---
title: ViewBuilder 최적화
impact: MEDIUM
impactDescription: 뷰 생성 비용 감소, 복잡한 뷰 계층 성능 향상
tags: swiftui, viewbuilder, performance, view-composition
---

## ViewBuilder 최적화

@ViewBuilder를 효율적으로 사용하여 SwiftUI 뷰 성능을 최적화합니다.

**잘못된 예시 (비효율적인 ViewBuilder 사용):**

```swift
// ❌ 불필要한 AnyView 사용
struct ContentView: View {
    let showDetail: Bool
    
    var body: some View {
        VStack {
            if showDetail {
                AnyView(DetailView())  // ❌ 타입 정보 손실, 성능 저하
            } else {
                AnyView(SummaryView())
            }
        }
    }
}

// ❌ 복잡한 중첩 조건문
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

// ❌ 반복되는 modifier
struct ItemsList: View {
    let items: [Item]
    
    var body: some View {
        VStack {
            ForEach(items) { item in
                Text(item.name)
                    .font(.headline)  // ❌ 매번 반복
                    .foregroundColor(.blue)
                    .padding()
            }
        }
    }
}
```

**올바른 예시 (최적화된 ViewBuilder):**

```swift
// ✅ Group을 사용하여 타입 보존
struct ContentView: View {
    let showDetail: Bool
    
    @ViewBuilder
    var body: some View {
        VStack {
            if showDetail {
                DetailView()  // ✅ 타입 보존
            } else {
                SummaryView()
            }
        }
    }
}

// ✅ 상태별 뷰를 분리하여 명확성 향상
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

// ✅ Style modifier로 공통 스타일 적용
struct ItemsList: View {
    let items: [Item]
    
    var body: some View {
        VStack {
            ForEach(items) { item in
                Text(item.name)
            }
        }
        .modifier(ItemsListStyle())  // ✅ 한 번만 적용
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

// 또는 extension으로
extension View {
    func itemsListStyle() -> some View {
        self
            .font(.headline)
            .foregroundColor(.blue)
            .padding()
    }
}

// ✅ @ViewBuilder로 커스텀 컨테이너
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

// 사용
Card(title: "User Info") {
    Text("Name: John")
    Text("Age: 30")
    if user.isPremium {
        Text("Premium Member")
            .foregroundColor(.gold)
    }
}

// ✅ buildEither로 조건부 뷰 최적화
struct OptimizedConditionalView: View {
    let isExpanded: Bool
    
    var body: some View {
        VStack {
            headerView
        }
    }
    
    @ViewBuilder
    private var headerView: some View {
        // ✅ 조건에 따라 다른 타입 반환 가능
        if isExpanded {
            ExpandedHeader()
        } else {
            CompactHeader()
        }
    }
}

// ✅ buildOptional로 선택적 뷰
struct ProfileView: View {
    let user: User
    
    var body: some View {
        VStack {
            Text(user.name)
            
            premiumBadge  // ✅ 조건부로 표시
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

// ✅ buildArray로 동적 뷰 생성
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

// ✅ 복잡한 조건을 computed property로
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

// ✅ ViewBuilder로 DSL 스타일 API
struct FormBuilder {
    @ViewBuilder
    static func buildForm(@ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            content()
        }
        .padding()
    }
}

// 사용
FormBuilder.buildForm {
    Text("Username")
        .font(.caption)
    TextField("Enter username", text: $username)
    
    Text("Password")
        .font(.caption)
    SecureField("Enter password", text: $password)
}

// ✅ 타입 안전한 조건부 렌더링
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

// 사용
TypeSafeView(isLoggedIn) {
    DashboardView()
} false: {
    LoginView()
}
```

**추가 설명:**

**@ViewBuilder의 역할:**
- 여러 뷰를 하나의 뷰로 결합
- 조건문과 반복문 사용 가능
- 타입 안전성 유지

**ViewBuilder 빌드 메서드:**
1. `buildBlock`: 여러 뷰 결합
2. `buildEither`: if-else 처리
3. `buildOptional`: if만 있는 경우
4. `buildArray`: ForEach 처리
5. `buildExpression`: 개별 뷰 처리

**최적화 팁:**

1. **AnyView 피하기**:
```swift
// ❌ 나쁨
var body: some View {
    AnyView(content)
}

// ✅ 좋음
@ViewBuilder
var body: some View {
    content
}
```

2. **공통 modifier 추출**:
```swift
// ❌ 반복
ForEach(items) { item in
    Text(item).font(.title).padding()
}

// ✅ 한 번만
VStack {
    ForEach(items) { Text($0) }
}
.font(.title)
.padding()
```

3. **복잡한 조건은 분리**:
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

**주의사항:**
- @ViewBuilder는 최대 10개 하위 뷰 제한 (Group으로 우회 가능)
- AnyView는 최후의 수단으로만 사용
- 성능 중요한 곳에서는 타입 보존이 중요

**참고 자료:**

- [SwiftUI ViewBuilder](https://developer.apple.com/documentation/swiftui/viewbuilder)
- [WWDC: Demystify SwiftUI](https://developer.apple.com/videos/play/wwdc2021/10022/)
- [Function Builders (SE-0289)](https://github.com/apple/swift-evolution/blob/main/proposals/0289-result-builders.md)
