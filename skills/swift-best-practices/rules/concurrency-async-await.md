---
title: async/await 베스트 프랙티스
impact: HIGH
impactDescription: 코드 가독성 향상, 데이터 레이스 방지, 성능 개선
tags: concurrency, async-await, swift-concurrency, task
---

## async/await 베스트 프랙티스

Swift Concurrency의 async/await를 올바르게 사용하여 안전하고 효율적인 비동기 코드를 작성합니다.

**잘못된 예시 (구식 패턴):**

```swift
// ❌ 콜백 지옥
func fetchUserData(completion: @escaping (Result<User, Error>) -> Void) {
    fetchUserID { result in
        switch result {
        case .success(let userID):
            fetchUserProfile(userID: userID) { result in
                switch result {
                case .success(let profile):
                    fetchUserSettings(userID: userID) { result in
                        switch result {
                        case .success(let settings):
                            let user = User(id: userID, profile: profile, settings: settings)
                            completion(.success(user))
                        case .failure(let error):
                            completion(.failure(error))
                        }
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        case .failure(let error):
            completion(.failure(error))
        }
    }
}

// ❌ MainActor에서 blocking 작업
@MainActor
class ViewModel: ObservableObject {
    func loadData() {
        // ❌ UI 스레드에서 무거운 작업
        let data = performHeavyComputation()  // UI 블록!
        updateUI(with: data)
    }
}
```

**올바른 예시 (async/await 활용):**

```swift
// ✅ 깔끔한 async/await 체인
func fetchUserData() async throws -> User {
    let userID = try await fetchUserID()
    
    // ✅ 병렬 실행
    async let profile = fetchUserProfile(userID: userID)
    async let settings = fetchUserSettings(userID: userID)
    
    return try await User(id: userID, profile: profile, settings: settings)
}

// ✅ MainActor와 백그라운드 작업 분리
@MainActor
class ViewModel: ObservableObject {
    @Published var data: [Item] = []
    @Published var isLoading = false
    
    func loadData() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // ✅ 백그라운드에서 무거운 작업
            let items = try await performHeavyComputation()
            
            // ✅ 자동으로 메인 스레드에서 실행 (@MainActor)
            self.data = items
        } catch {
            handleError(error)
        }
    }
    
    // nonisolated로 백그라운드 실행
    nonisolated func performHeavyComputation() async throws -> [Item] {
        // 무거운 작업
        try await Task.sleep(nanoseconds: 1_000_000_000)
        return []
    }
    
    private func handleError(_ error: Error) {
        // 에러 처리
    }
}

// ✅ Task 그룹으로 동적 병렬 처리
func fetchMultipleUsers(ids: [UUID]) async throws -> [User] {
    try await withThrowingTaskGroup(of: User.self) { group in
        // 모든 요청을 병렬로 시작
        for id in ids {
            group.addTask {
                try await self.fetchUser(id: id)
            }
        }
        
        // 결과 수집
        var users: [User] = []
        for try await user in group {
            users.append(user)
        }
        return users
    }
}

// ✅ Task 취소 처리
class DataLoader {
    private var loadTask: Task<Data, Error>?
    
    func loadData(from url: URL) async throws -> Data {
        // 이전 작업 취소
        loadTask?.cancel()
        
        let task = Task {
            try await URLSession.shared.data(from: url).0
        }
        loadTask = task
        
        return try await task.value
    }
    
    func cancelLoading() {
        loadTask?.cancel()
    }
}

// ✅ MainActor 전환
func updateUI() async {
    // 백그라운드 작업
    let result = await performBackgroundWork()
    
    // ✅ 명시적으로 메인 스레드 전환
    await MainActor.run {
        // UI 업데이트
        self.label.text = result
    }
}

nonisolated func performBackgroundWork() async -> String {
    // 백그라운드 작업
    return "Result"
}

// ✅ 취소 확인
func processLargeDataset(_ items: [Item]) async throws -> [ProcessedItem] {
    var results: [ProcessedItem] = []
    
    for item in items {
        // ✅ 주기적으로 취소 확인
        try Task.checkCancellation()
        
        let processed = await process(item)
        results.append(processed)
    }
    
    return results
}

func process(_ item: Item) async -> ProcessedItem {
    // 처리 로직
    return ProcessedItem()
}

// ✅ Continuation으로 콜백 API 래핑
func legacyAPICall() async throws -> Data {
    try await withCheckedThrowingContinuation { continuation in
        legacyAPI { data, error in
            if let error = error {
                continuation.resume(throwing: error)
            } else if let data = data {
                continuation.resume(returning: data)
            } else {
                continuation.resume(throwing: APIError.unknown)
            }
        }
    }
}

func legacyAPI(completion: @escaping (Data?, Error?) -> Void) {
    // 레거시 콜백 API
}

enum APIError: Error {
    case unknown
}
```

**추가 설명:**

**async/await 기본 원칙:**
1. **비동기 함수는 async로 표시**: `func fetchData() async -> Data`
2. **에러 처리는 throws 추가**: `async throws`
3. **호출 시 await 사용**: `let data = try await fetchData()`
4. **Main Actor 명시**: UI 업데이트는 `@MainActor`

**병렬 실행 패턴:**
```swift
// 순차 실행
let a = try await fetchA()
let b = try await fetchB()  // a 완료 후 시작

// 병렬 실행
async let a = fetchA()
async let b = fetchB()  // 동시 시작
let (resultA, resultB) = try await (a, b)
```

**주의사항:**
- `Task.sleep()` 사용 시 nanoseconds 단위
- Task 취소는 협력적 (cooperative) - 수동 확인 필요
- MainActor 격리 주의 - 성능 고려
- structured concurrency 선호 (Task보다 async let, TaskGroup)

**참고 자료:**

- [Swift Concurrency Documentation](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/concurrency/)
- [WWDC: Meet async/await in Swift](https://developer.apple.com/videos/play/wwdc2021/10132/)
- [WWDC: Protect mutable state with Swift actors](https://developer.apple.com/videos/play/wwdc2021/10133/)
