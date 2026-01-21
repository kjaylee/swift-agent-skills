---
title: Actor를 사용한 동시성 관리
impact: HIGH
impactDescription: 데이터 레이스 방지, 스레드 안전성 보장
tags: concurrency, actor, data-race, thread-safety, swift-concurrency
---

## Actor를 사용한 동시성 관리

Actor를 사용하여 공유 가변 상태를 안전하게 관리하고 데이터 레이스를 방지합니다.

**잘못된 예시 (데이터 레이스 발생):**

```swift
// ❌ 여러 스레드에서 동시 접근 가능
class Counter {
    var value: Int = 0
    
    func increment() {
        value += 1  // 데이터 레이스!
    }
}

let counter = Counter()
DispatchQueue.concurrentPerform(iterations: 1000) { _ in
    counter.increment()  // 여러 스레드가 동시 접근
}
print(counter.value)  // 예상: 1000, 실제: ??? ❌

// ❌ 수동 락 관리 (복잡하고 에러 발생 가능)
class ThreadSafeCounter {
    private var value: Int = 0
    private let lock = NSLock()
    
    func increment() {
        lock.lock()
        defer { lock.unlock() }
        value += 1
    }
    
    func getValue() -> Int {
        lock.lock()
        defer { lock.unlock() }
        return value
    }
}
```

**올바른 예시 (Actor 사용):**

```swift
// ✅ Actor로 자동 동기화
actor Counter {
    var value: Int = 0
    
    func increment() {
        value += 1  // Actor가 자동으로 직렬화
    }
    
    func getValue() -> Int {
        return value
    }
}

// 사용
let counter = Counter()
await withTaskGroup(of: Void.self) { group in
    for _ in 0..<1000 {
        group.addTask {
            await counter.increment()  // 안전하게 접근
        }
    }
}
let finalValue = await counter.getValue()
print(finalValue)  // 항상 1000 ✅

// ✅ 네트워크 캐시에 Actor 사용
actor ImageCache {
    private var cache: [URL: UIImage] = [:]
    private var inProgressTasks: [URL: Task<UIImage?, Error>] = [:]
    
    func getImage(for url: URL) async throws -> UIImage? {
        // 캐시 확인
        if let cached = cache[url] {
            return cached
        }
        
        // 진행 중인 작업 확인
        if let existingTask = inProgressTasks[url] {
            return try await existingTask.value
        }
        
        // 새로운 다운로드 시작
        let task = Task {
            try await downloadImage(from: url)
        }
        inProgressTasks[url] = task
        
        do {
            let image = try await task.value
            cache[url] = image
            inProgressTasks[url] = nil
            return image
        } catch {
            inProgressTasks[url] = nil
            throw error
        }
    }
    
    func clearCache() {
        cache.removeAll()
    }
    
    nonisolated func downloadImage(from url: URL) async throws -> UIImage? {
        let (data, _) = try await URLSession.shared.data(from: url)
        return UIImage(data: data)
    }
}

// ✅ MainActor로 UI 동기화
@MainActor
class ViewModel: ObservableObject {
    @Published var items: [Item] = []
    @Published var isLoading = false
    
    // MainActor에서 실행됨
    func loadData() async {
        isLoading = true
        
        let items = await fetchItems()
        
        // 자동으로 메인 스레드
        self.items = items
        self.isLoading = false
    }
    
    // nonisolated로 백그라운드 실행
    nonisolated func fetchItems() async -> [Item] {
        // 네트워크 요청
        return []
    }
}

// ✅ Actor 간 통신
actor Database {
    private var data: [String: Any] = [:]
    
    func save(_ value: Any, for key: String) {
        data[key] = value
    }
    
    func get(_ key: String) -> Any? {
        return data[key]
    }
}

actor NetworkManager {
    let database: Database
    
    init(database: Database) {
        self.database = database
    }
    
    func fetchAndSave(url: URL) async throws {
        let data = try await URLSession.shared.data(from: url).0
        
        // ✅ 다른 Actor 호출 (await 필요)
        await database.save(data, for: url.absoluteString)
    }
}

// ✅ nonisolated로 동기 함수 제공
actor DataProcessor {
    private var cache: [String: Data] = [:]
    
    func process(_ data: Data) async -> Data {
        // 비동기 처리
        return data
    }
    
    // ✅ 상태를 변경하지 않으면 nonisolated 가능
    nonisolated func formatURL(_ url: URL) -> String {
        return url.absoluteString
    }
}

// ✅ Sendable 프로토콜로 안전한 데이터 전달
struct User: Sendable {  // 값 타입이므로 Sendable
    let id: UUID
    let name: String
}

actor UserManager {
    private var users: [UUID: User] = [:]
    
    func addUser(_ user: User) {
        users[user.id] = user  // User가 Sendable이므로 안전
    }
    
    func getUser(id: UUID) -> User? {
        return users[id]
    }
}
```

**추가 설명:**

**Actor 사용 시기:**
- 공유 가변 상태가 있을 때
- 여러 Task에서 동시 접근이 필요할 때
- 데이터 레이스를 방지해야 할 때
- 캐시, 싱글톤, 상태 관리 객체

**MainActor:**
- UI 업데이트는 항상 MainActor에서
- `@MainActor` 속성으로 클래스/함수 격리
- SwiftUI의 `@Observable`은 자동으로 MainActor

**Actor vs Class:**
```swift
// Class: 데이터 레이스 가능
class UnsafeCache {
    var data: [String: Int] = [:]  // ⚠️ 동시 접근 위험
}

// Actor: 자동으로 안전
actor SafeCache {
    var data: [String: Int] = [:]  // ✅ Actor가 보호
}
```

**성능 고려사항:**
- Actor 호출은 약간의 오버헤드 있음
- 필요한 곳에만 Actor 사용
- nonisolated 함수로 불필요한 대기 제거
- 읽기 전용 작업은 nonisolated 고려

**주의사항:**
- Actor 내부 프로퍼티는 private 권장
- Actor 메서드 호출은 await 필요 (외부에서)
- Actor 내부에서는 await 없이 접근 가능
- Sendable 타입만 Actor 경계를 넘을 수 있음

**참고 자료:**

- [Swift Actors Proposal](https://github.com/apple/swift-evolution/blob/main/proposals/0306-actors.md)
- [WWDC: Protect mutable state with Swift actors](https://developer.apple.com/videos/play/wwdc2021/10133/)
- [WWDC: Eliminate data races using Swift Concurrency](https://developer.apple.com/videos/play/wwdc2022/110351/)
