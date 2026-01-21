# TodoApp - SwiftUI Example

Swift Agent Skills를 적용한 간단한 TodoApp 예제입니다.

## 개요

이 예제는 다음 베스트 프랙티스를 보여줍니다:
- ✅ SwiftUI State 관리 (@State, @StateObject)
- ✅ MVVM 아키텍처
- ✅ Identifiable 프로토콜 사용
- ✅ 메모리 안전한 클로저
- ✅ Swift Concurrency (async/await)

## 주요 파일

### TodoItem.swift

```swift
import Foundation

struct TodoItem: Identifiable, Codable {
    let id: UUID
    var title: String
    var isCompleted: Bool
    var createdAt: Date
    
    init(title: String) {
        self.id = UUID()
        self.title = title
        self.isCompleted = false
        self.createdAt = Date()
    }
}
```

### TodoViewModel.swift

```swift
import Foundation

@MainActor
class TodoViewModel: ObservableObject {
    @Published var items: [TodoItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // ✅ 의존성 주입으로 테스트 가능
    private let storage: TodoStorage
    
    init(storage: TodoStorage = UserDefaultsStorage()) {
        self.storage = storage
    }
    
    func loadItems() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            items = try await storage.load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func addItem(title: String) async {
        guard !title.isEmpty else { return }
        
        let newItem = TodoItem(title: title)
        items.append(newItem)
        
        await saveItems()
    }
    
    func toggleItem(_ item: TodoItem) async {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else {
            return
        }
        
        items[index].isCompleted.toggle()
        await saveItems()
    }
    
    func deleteItems(at offsets: IndexSet) async {
        items.remove(atOffsets: offsets)
        await saveItems()
    }
    
    private func saveItems() async {
        do {
            try await storage.save(items)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
```

### ContentView.swift

```swift
import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = TodoViewModel()
    @State private var newItemTitle = ""
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationStack {
            VStack {
                // 입력 필드
                inputSection
                
                // 리스트
                if viewModel.isLoading {
                    ProgressView()
                } else if viewModel.items.isEmpty {
                    emptyStateView
                } else {
                    todoListView
                }
            }
            .navigationTitle("Todo List")
            .task {
                await viewModel.loadItems()
            }
            .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK") {
                    viewModel.errorMessage = nil
                }
            } message: {
                if let error = viewModel.errorMessage {
                    Text(error)
                }
            }
        }
    }
    
    // ✅ Computed property로 뷰 분리 (가독성 향상)
    private var inputSection: some View {
        HStack {
            TextField("New todo", text: $newItemTitle)
                .textFieldStyle(.roundedBorder)
                .focused($isTextFieldFocused)
                .onSubmit {
                    addItem()
                }
            
            Button(action: addItem) {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
            }
            .disabled(newItemTitle.isEmpty)
        }
        .padding()
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 64))
                .foregroundColor(.gray)
            
            Text("No todos yet")
                .font(.headline)
                .foregroundColor(.gray)
            
            Text("Add your first todo above")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxHeight: .infinity)
    }
    
    private var todoListView: some View {
        List {
            ForEach(viewModel.items) { item in
                TodoRow(item: item) {
                    Task {
                        await viewModel.toggleItem(item)
                    }
                }
            }
            .onDelete { offsets in
                Task {
                    await viewModel.deleteItems(at: offsets)
                }
            }
        }
    }
    
    private func addItem() {
        Task {
            await viewModel.addItem(title: newItemTitle)
            newItemTitle = ""
            isTextFieldFocused = true
        }
    }
}

// ✅ 재사용 가능한 컴포넌트로 분리
struct TodoRow: View {
    let item: TodoItem
    let onToggle: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onToggle) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(item.isCompleted ? .green : .gray)
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading) {
                Text(item.title)
                    .strikethrough(item.isCompleted)
                    .foregroundColor(item.isCompleted ? .gray : .primary)
                
                Text(item.createdAt, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}
```

### TodoStorage.swift

```swift
import Foundation

// ✅ Protocol 사용으로 테스트 가능
protocol TodoStorage {
    func load() async throws -> [TodoItem]
    func save(_ items: [TodoItem]) async throws
}

class UserDefaultsStorage: TodoStorage {
    private let key = "todos"
    
    func load() async throws -> [TodoItem] {
        guard let data = UserDefaults.standard.data(forKey: key) else {
            return []
        }
        
        return try JSONDecoder().decode([TodoItem].self, from: data)
    }
    
    func save(_ items: [TodoItem]) async throws {
        let data = try JSONEncoder().encode(items)
        UserDefaults.standard.set(data, forKey: key)
    }
}

// ✅ 테스트용 Mock
class MockStorage: TodoStorage {
    var items: [TodoItem] = []
    
    func load() async throws -> [TodoItem] {
        return items
    }
    
    func save(_ items: [TodoItem]) async throws {
        self.items = items
    }
}
```

## 적용된 베스트 프랙티스

### 1. 메모리 관리
- ✅ `@StateObject`로 ViewModel 소유권 관리
- ✅ 클로저에서 `[weak self]` 불필요 (struct이므로)
- ✅ View는 struct (값 타입)

### 2. 동시성
- ✅ `@MainActor`로 UI 업데이트 보장
- ✅ `async/await`로 비동기 작업
- ✅ `Task`로 비동기 작업 시작

### 3. SwiftUI 최적화
- ✅ `Identifiable`로 View Identity 관리
- ✅ Computed property로 뷰 분리
- ✅ `@FocusState`로 포커스 관리

### 4. 아키텍처
- ✅ MVVM 패턴
- ✅ 의존성 주입 (테스트 가능)
- ✅ Protocol로 추상화

## 실행 방법

1. Xcode에서 프로젝트 열기
2. 시뮬레이터 선택
3. ⌘R로 실행

## 추가 개선 사항

이 예제를 기반으로 추가할 수 있는 기능:
- [ ] 영구 저장소 (Core Data 또는 SwiftData)
- [ ] 검색 기능
- [ ] 카테고리 분류
- [ ] 알림 기능
- [ ] iCloud 동기화

## 라이선스

MIT
