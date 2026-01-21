---
title: SwiftUI View Identity 관리
impact: MEDIUM
impactDescription: 불필요한 뷰 재생성 방지, UI 성능 향상
tags: swiftui, view-identity, performance, id, ForEach
---

## SwiftUI View Identity 관리

SwiftUI의 View Identity를 올바르게 관리하여 불필요한 뷰 재생성과 상태 손실을 방지합니다.

**잘못된 예시 (잘못된 identity 관리):**

```swift
// ❌ ForEach에서 index 사용
struct ListView: View {
    let items: [String]
    
    var body: some View {
        List {
            ForEach(items.indices, id: \.self) { index in
                Text(items[index])  // ⚠️ 항목 순서 변경 시 문제
            }
        }
    }
}

// ❌ 불안정한 ID
struct UserRow: View {
    let user: User
    
    var body: some View {
        HStack {
            Text(user.name)
        }
        .id(UUID())  // ❌ 매번 새로운 ID 생성
    }
}

// ❌ 조건부 렌더링에서 identity 미지정
struct ContentView: View {
    @State private var showDetail = false
    
    var body: some View {
        VStack {
            if showDetail {
                DetailView()  // ⚠️ 토글할 때마다 새로 생성
            } else {
                SummaryView()
            }
        }
    }
}
```

**올바른 예시 (올바른 identity 관리):**

```swift
// ✅ Identifiable 프로토콜 준수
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

// ✅ 안정적인 ID 사용
struct UserRow: View {
    let user: User
    
    var body: some View {
        HStack {
            Text(user.name)
        }
        .id(user.id)  // ✅ 안정적인 ID
    }
}

// ✅ 명시적 ID로 view identity 제어
struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tag(0)
                .id(0)  // ✅ 탭별로 고유 identity
            
            ProfileView()
                .tag(1)
                .id(1)
        }
    }
}

// ✅ 조건부 뷰에 명시적 ID
struct DetailContainer: View {
    @State private var showDetail = false
    let itemID: UUID
    
    var body: some View {
        VStack {
            if showDetail {
                DetailView(itemID: itemID)
                    .id("detail-\(itemID)")  // ✅ 고유 identity 유지
            } else {
                SummaryView(itemID: itemID)
                    .id("summary-\(itemID)")
            }
        }
    }
}

// ✅ 데이터 변경 시 뷰 리셋
struct FormView: View {
    @State private var userData: UserData
    let userID: UUID
    
    var body: some View {
        Form {
            TextField("Name", text: $userData.name)
            TextField("Email", text: $userData.email)
        }
        .id(userID)  // ✅ userID가 변경되면 폼 리셋
    }
}

// ✅ 애니메이션에서 identity 활용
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
        .animation(.default, value: items)  // ✅ items 변경 시 애니메이션
    }
    
    func deleteItems(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
    }
}

// ✅ Namespace로 뷰 간 매칭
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

// ✅ 복잡한 리스트에서 ID 관리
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
                            .id(message.id)  // ✅ 각 메시지의 identity 명확
                    }
                }
            }
            .onChange(of: messages.count) { _ in
                // 마지막 메시지로 스크롤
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

**추가 설명:**

**View Identity란?**
- SwiftUI가 뷰를 구분하고 업데이트를 추적하는 방법
- 같은 identity면 상태 유지, 다른 identity면 새로 생성

**Identity 결정 요소:**
1. **구조적 위치**: 뷰 계층에서의 위치
2. **타입**: View의 타입
3. **명시적 ID**: `.id()` modifier로 지정

**언제 `.id()` 사용:**
- ForEach에서 항목을 구분할 때
- 조건부 뷰의 상태를 리셋할 때
- 같은 타입의 여러 뷰를 구분할 때
- ScrollView에서 특정 위치로 스크롤할 때

**Identifiable vs id(_:):**
```swift
// Identifiable 프로토콜
struct Item: Identifiable {
    let id: UUID
    let name: String
}

ForEach(items) { item in  // id 불필요
    Text(item.name)
}

// id(_:) modifier
struct NonIdentifiable {
    let name: String
}

ForEach(items, id: \.name) { item in  // name을 ID로 사용
    Text(item.name)
}
```

**주의사항:**
- ID는 안정적이고 고유해야 함
- UUID()나 Random 값을 ID로 사용하지 마세요
- Index를 ID로 사용하면 항목 재정렬 시 문제 발생
- `.id()`는 뷰 재생성을 강제하므로 신중하게 사용

**참고 자료:**

- [SwiftUI View Identity](https://developer.apple.com/documentation/swiftui/view-identity)
- [WWDC: Demystify SwiftUI](https://developer.apple.com/videos/play/wwdc2021/10022/)
