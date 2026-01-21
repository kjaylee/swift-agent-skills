---
title: TaskGroup으로 동적 병렬 처리
impact: HIGH
impactDescription: 여러 작업을 효율적으로 병렬 실행, 성능 향상
tags: concurrency, task-group, parallel, async-await
---

## TaskGroup으로 동적 병렬 처리

TaskGroup을 사용하여 동적인 수의 작업을 안전하게 병렬로 실행합니다.

**잘못된 예시 (비효율적인 순차 처리):**

```swift
// ❌ 순차적으로 처리 (느림)
func fetchAllUsers(ids: [UUID]) async throws -> [User] {
    var users: [User] = []
    
    for id in ids {
        let user = try await fetchUser(id: id)
        users.append(user)
    }
    
    return users  // 10개 요청 * 1초 = 10초
}

// ❌ Task.detached로 구조화되지 않은 동시성
func fetchAllUsersDetached(ids: [UUID]) async -> [User] {
    var tasks: [Task<User?, Never>] = []
    
    for id in ids {
        let task = Task.detached {
            try? await fetchUser(id: id)
        }
        tasks.append(task)
    }
    
    var users: [User] = []
    for task in tasks {
        if let user = await task.value {
            users.append(user)
        }
    }
    
    return users  // 취소가 전파되지 않음
}
```

**올바른 예시 (TaskGroup 활용):**

```swift
// ✅ TaskGroup으로 병렬 처리
func fetchAllUsers(ids: [UUID]) async throws -> [User] {
    try await withThrowingTaskGroup(of: User.self) { group in
        // 모든 작업을 동시에 시작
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
        
        return users  // 10개 요청이 병렬로 처리 = ~1초
    }
}

// ✅ 순서 유지가 필요한 경우
func fetchAllUsersOrdered(ids: [UUID]) async throws -> [User] {
    try await withThrowingTaskGroup(of: (Int, User).self) { group in
        // 인덱스와 함께 작업 시작
        for (index, id) in ids.enumerated() {
            group.addTask {
                let user = try await self.fetchUser(id: id)
                return (index, user)
            }
        }
        
        // 결과를 딕셔너리에 수집
        var userDict: [Int: User] = [:]
        for try await (index, user) in group {
            userDict[index] = user
        }
        
        // 인덱스 순서로 정렬하여 반환
        return ids.indices.compactMap { userDict[$0] }
    }
}

// ✅ 진행 상황 모니터링
func downloadImages(urls: [URL]) async throws -> [UIImage] {
    try await withThrowingTaskGroup(of: (URL, UIImage).self) { group in
        var downloaded: [URL: UIImage] = [:]
        var progress = 0
        
        // 모든 다운로드 작업 시작
        for url in urls {
            group.addTask {
                let image = try await self.downloadImage(from: url)
                return (url, image)
            }
        }
        
        // 완료되는 대로 처리 및 진행 상황 업데이트
        for try await (url, image) in group {
            downloaded[url] = image
            progress += 1
            await updateProgress(progress, total: urls.count)
        }
        
        return urls.compactMap { downloaded[$0] }
    }
}

@MainActor
func updateProgress(_ current: Int, total: Int) {
    print("Progress: \(current)/\(total)")
}

func downloadImage(from url: URL) async throws -> UIImage {
    let (data, _) = try await URLSession.shared.data(from: url)
    guard let image = UIImage(data: data) else {
        throw ImageError.invalidData
    }
    return image
}

enum ImageError: Error {
    case invalidData
}

// ✅ 최대 동시 작업 수 제한
func processLargeDataset(items: [Item]) async throws -> [ProcessedItem] {
    let maxConcurrent = 5
    var results: [ProcessedItem] = []
    
    for chunk in items.chunked(into: maxConcurrent) {
        let chunkResults = try await withThrowingTaskGroup(of: ProcessedItem.self) { group in
            for item in chunk {
                group.addTask {
                    try await self.process(item)
                }
            }
            
            var processed: [ProcessedItem] = []
            for try await result in group {
                processed.append(result)
            }
            return processed
        }
        
        results.append(contentsOf: chunkResults)
    }
    
    return results
}

func process(_ item: Item) async throws -> ProcessedItem {
    // 처리 로직
    return ProcessedItem()
}

// ✅ 첫 번째 성공 결과 반환
func fetchFromMirrors(urls: [URL]) async throws -> Data {
    try await withThrowingTaskGroup(of: Data.self) { group in
        // 모든 미러에서 동시에 시도
        for url in urls {
            group.addTask {
                try await self.fetchData(from: url)
            }
        }
        
        // 첫 번째 성공 결과 반환
        if let data = try await group.next() {
            group.cancelAll()  // 나머지 작업 취소
            return data
        }
        
        throw NetworkError.allMirrorsFailed
    }
}

func fetchData(from url: URL) async throws -> Data {
    let (data, _) = try await URLSession.shared.data(from: url)
    return data
}

enum NetworkError: Error {
    case allMirrorsFailed
}

// ✅ 에러 처리 및 부분 성공
func fetchUsersWithFallback(ids: [UUID]) async -> [User] {
    await withTaskGroup(of: User?.self) { group in
        for id in ids {
            group.addTask {
                do {
                    return try await self.fetchUser(id: id)
                } catch {
                    print("Failed to fetch user \(id): \(error)")
                    return nil
                }
            }
        }
        
        var users: [User] = []
        for await user in group {
            if let user = user {
                users.append(user)
            }
        }
        
        return users
    }
}

func fetchUser(id: UUID) async throws -> User {
    // 네트워크 요청
    return User(id: id, name: "User")
}
```

**추가 설명:**

**TaskGroup의 이점:**
1. **Structured Concurrency**: 부모 작업이 취소되면 자식 작업도 자동 취소
2. **타입 안전성**: 모든 작업이 같은 타입 반환
3. **자동 대기**: group을 벗어날 때 모든 작업 완료 대기
4. **에러 전파**: throwing group은 에러를 자동으로 전파

**TaskGroup 종류:**
- `withTaskGroup`: 에러를 던지지 않는 작업
- `withThrowingTaskGroup`: 에러를 던질 수 있는 작업

**동적 작업 추가:**
```swift
await withTaskGroup(of: Int.self) { group in
    for i in 0..<10 {
        group.addTask {
            return i * 2
        }
    }
    
    // 동적으로 추가 작업 생성
    for await result in group {
        if result % 4 == 0 {
            group.addTask {
                return result * 3
            }
        }
    }
}
```

**주의사항:**
- `group.addTask`는 TaskGroup 컨텍스트 내에서만 호출 가능
- 모든 작업은 같은 타입을 반환해야 함 (다른 타입은 enum으로 래핑)
- `cancelAll()`로 모든 작업 취소 가능
- 순서가 중요하면 인덱스와 함께 반환

**참고 자료:**

- [Swift Concurrency: Task Groups](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/concurrency/#Task-Groups)
- [WWDC: Swift concurrency: Behind the scenes](https://developer.apple.com/videos/play/wwdc2021/10254/)
