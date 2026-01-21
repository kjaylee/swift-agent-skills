---
title: Sendable 프로토콜로 안전한 데이터 전달
impact: HIGH
impactDescription: 동시성 경계를 넘는 안전한 데이터 전달, 컴파일 타임 안전성
tags: concurrency, sendable, data-safety, actor, thread-safety
---

## Sendable 프로토콜로 안전한 데이터 전달

Sendable 프로토콜을 사용하여 동시성 도메인 간 안전하게 데이터를 전달합니다.

**잘못된 예시 (Sendable 위반):**

```swift
// ❌ 가변 참조 타입은 Sendable이 아님
class UserData {  // ⚠️ Sendable이 아님
    var name: String
    var age: Int
    
    init(name: String, age: Int) {
        self.name = name
        self.age = age
    }
}

actor UserManager {
    func updateUser(_ user: UserData) {  // ⚠️ 경고: UserData는 Sendable이 아님
        // user가 여러 스레드에서 동시 접근 가능
    }
}

// ❌ NSObject 기반 클래스 (Sendable 아님)
class LegacyData: NSObject {
    var value: Int = 0
}

func processData(_ data: LegacyData) async {
    await Task.detached {
        // ❌ 데이터 레이스 가능
        data.value += 1
    }.value
}
```

**올바른 예시 (Sendable 사용):**

```swift
// ✅ 값 타입은 자동으로 Sendable
struct User: Sendable {
    let id: UUID
    let name: String
    let age: Int
}

actor UserManager {
    func updateUser(_ user: User) {  // ✅ 안전: User는 Sendable
        // user는 복사본이므로 안전
    }
}

// ✅ 불변 클래스는 Sendable
final class Configuration: Sendable {
    let apiKey: String
    let baseURL: URL
    
    init(apiKey: String, baseURL: URL) {
        self.apiKey = apiKey
        self.baseURL = baseURL
    }
}

// ✅ @unchecked Sendable (주의해서 사용)
final class ThreadSafeCache: @unchecked Sendable {
    private let lock = NSLock()
    private var storage: [String: Any] = [:]
    
    func get(_ key: String) -> Any? {
        lock.lock()
        defer { lock.unlock() }
        return storage[key]
    }
    
    func set(_ value: Any, for key: String) {
        lock.lock()
        defer { lock.unlock() }
        storage[key] = value
    }
}

// ✅ Actor는 자동으로 Sendable
actor DataStore: Sendable {  // Sendable 명시는 선택사항
    private var data: [String: Int] = [:]
    
    func save(_ value: Int, for key: String) {
        data[key] = value
    }
}

// ✅ Generic에서 Sendable 제약
func processConcurrently<T: Sendable>(_ items: [T]) async -> [T] {
    await withTaskGroup(of: T.self) { group in
        for item in items {
            group.addTask {
                return item  // T가 Sendable이므로 안전
            }
        }
        
        var results: [T] = []
        for await result in group {
            results.append(result)
        }
        return results
    }
}

// ✅ 클로저에 Sendable 요구
func performAsync(_ operation: @Sendable @escaping () -> Void) {
    Task.detached {
        operation()  // Sendable 클로저만 허용
    }
}

// ✅ enum도 Sendable 가능
enum Result<T: Sendable>: Sendable {
    case success(T)
    case failure(Error)
}

// ✅ Sendable 컬렉션
struct Message: Sendable {
    let id: UUID
    let content: String
}

actor MessageQueue {
    private var messages: [Message] = []  // [Message]는 Sendable
    
    func enqueue(_ message: Message) {
        messages.append(message)
    }
    
    func dequeue() -> Message? {
        return messages.isEmpty ? nil : messages.removeFirst()
    }
}

// ✅ 조건부 Sendable
struct Container<T> {
    let value: T
}

// T가 Sendable이면 Container도 Sendable
extension Container: Sendable where T: Sendable {}

// ✅ 가변 상태를 Actor로 보호
final class DataManager {
    private let dataStore: DataStore  // Actor
    
    init(dataStore: DataStore) {
        self.dataStore = dataStore
    }
    
    func updateData(_ value: Int, for key: String) async {
        await dataStore.save(value, for: key)
    }
}

// ✅ Task에서 Sendable 클로저
@MainActor
class ViewModel {
    var count = 0
    
    func increment() {
        Task {
            // ❌ self를 캡처하면 Sendable 위반
            // self.count += 1
        }
        
        // ✅ 값 복사로 안전하게 전달
        let currentCount = count
        Task {
            print(currentCount)  // Sendable
        }
    }
}

// ✅ Sendable 타입으로 변환
struct UserDTO: Sendable {
    let id: UUID
    let name: String
    let email: String
}

class UserEntity {  // Non-Sendable
    var id: UUID
    var name: String
    var email: String
    
    init(id: UUID, name: String, email: String) {
        self.id = id
        self.name = name
        self.email = email
    }
    
    // ✅ Sendable 타입으로 변환
    func toDTO() -> UserDTO {
        return UserDTO(id: id, name: name, email: email)
    }
}

actor UserRepository {
    func saveUser(_ user: UserDTO) {  // Sendable
        // 저장 로직
    }
}

// 사용
let entity = UserEntity(id: UUID(), name: "John", email: "john@example.com")
let dto = entity.toDTO()

Task {
    let repo = UserRepository()
    await repo.saveUser(dto)  // ✅ 안전
}
```

**추가 설명:**

**Sendable이란?**
- 동시성 도메인 간 안전하게 전달할 수 있는 타입
- 컴파일러가 컴파일 타임에 안전성 검증
- Swift 6에서 더 엄격하게 적용

**자동으로 Sendable인 타입:**
1. 값 타입 (struct, enum) - 모든 프로퍼티가 Sendable이면
2. Actor
3. Int, String, Bool 등 기본 타입
4. @Sendable 클로저

**Sendable이 아닌 타입:**
1. 가변 참조 타입 (class)
2. NSObject 상속 클래스
3. 전역 가변 상태

**@unchecked Sendable 사용 시기:**
- 내부적으로 동기화를 보장하지만 컴파일러가 확인할 수 없는 경우
- NSLock, DispatchQueue 등으로 스레드 안전성 보장
- 주의: 개발자가 안전성을 책임져야 함

**Swift 6의 변화:**
```swift
// Swift 5: 경고만
// Swift 6: 에러로 처리

class NonSendable {
    var value: Int = 0
}

actor Storage {
    // Swift 6에서는 컴파일 에러
    func store(_ data: NonSendable) {
        // ...
    }
}
```

**주의사항:**
- @unchecked Sendable은 신중하게 사용
- 가능하면 값 타입 사용
- Actor로 가변 상태 보호
- Generic에서는 Sendable 제약 고려

**참고 자료:**

- [Swift Sendable Proposal](https://github.com/apple/swift-evolution/blob/main/proposals/0302-concurrent-value-and-concurrent-closures.md)
- [WWDC: Eliminate data races using Swift Concurrency](https://developer.apple.com/videos/play/wwdc2022/110351/)
- [Swift Concurrency Roadmap](https://forums.swift.org/t/swift-concurrency-roadmap/41611)
