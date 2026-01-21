---
title: 클로저 캡처 리스트 사용하기
impact: CRITICAL
impactDescription: 메모리 누수 방지, 의도하지 않은 객체 비보존 방지
tags: closures, capture-list, weak, unowned, memory-management
---

## 클로저 캡처 리스트 사용하기

클로저가 외부 값을 캡처할 때 캡처 리스트를 명시적으로 사용하여 의도를 명확히 하고 메모리 이슈를 방지합니다.

**잘못된 예시 (암묵적 강한 캡처):**

```swift
class NetworkService {
    var baseURL: URL
    var authToken: String?
    
    init(baseURL: URL) {
        self.baseURL = baseURL
    }
    
    func fetchUserData(completion: @escaping (User?) -> Void) {
        // ❌ self를 강하게 캡처하여 순환 참조 가능성
        URLSession.shared.dataTask(with: baseURL) { data, _, _ in
            guard let data = data else {
                completion(nil)
                return
            }
            
            // self를 강하게 참조
            let user = self.parseUser(data)
            completion(user)
        }.resume()
    }
    
    private func parseUser(_ data: Data) -> User? {
        // 파싱 로직
        return nil
    }
}

// 배열 변경 시 의도하지 않은 동작
class ViewController: UIViewController {
    var items: [String] = ["A", "B", "C"]
    
    func setupButtons() {
        // ❌ items 배열을 강하게 캡처
        let button = UIButton()
        button.addAction(UIAction { _ in
            print(self.items.count)  // self와 items 모두 강한 참조
        }, for: .touchUpInside)
    }
}
```

**올바른 예시 (명시적 캡처 리스트):**

```swift
class NetworkService {
    var baseURL: URL
    var authToken: String?
    
    init(baseURL: URL) {
        self.baseURL = baseURL
    }
    
    func fetchUserData(completion: @escaping (User?) -> Void) {
        // ✅ [weak self] 명시적 사용
        URLSession.shared.dataTask(with: baseURL) { [weak self] data, _, _ in
            guard let self = self,
                  let data = data else {
                completion(nil)
                return
            }
            
            let user = self.parseUser(data)
            completion(user)
        }.resume()
    }
    
    private func parseUser(_ data: Data) -> User? {
        // 파싱 로직
        return nil
    }
}

// 특정 값만 캡처하기
class ViewController: UIViewController {
    var items: [String] = ["A", "B", "C"]
    var isEnabled: Bool = true
    
    func setupButtons() {
        // ✅ 필요한 값만 명시적으로 캡처
        let count = items.count
        let button = UIButton()
        
        button.addAction(UIAction { [weak self, count] _ in
            guard let self = self else { return }
            print("Original count: \(count)")
            print("Current count: \(self.items.count)")
        }, for: .touchUpInside)
    }
    
    func processData() {
        // ✅ 값 타입을 캡처하여 변경사항 격리
        let currentItems = items
        
        DispatchQueue.global().async { [weak self] in
            // currentItems는 값 복사본
            let processed = currentItems.map { $0.uppercased() }
            
            DispatchQueue.main.async { [weak self] in
                self?.updateUI(with: processed)
            }
        }
    }
    
    func updateUI(with items: [String]) {
        self.items = items
    }
}

// unowned self 사용 예시 (생명주기가 보장되는 경우)
class DataProcessor {
    let configuration: Configuration
    
    init(configuration: Configuration) {
        self.configuration = configuration
        
        // ✅ DataProcessor가 존재하는 동안 configuration도 존재 보장
        configuration.onChange = { [unowned self] in
            self.reconfigure()
        }
    }
    
    func reconfigure() {
        // 재구성 로직
    }
}

class Configuration {
    var onChange: (() -> Void)?
}
```

**추가 설명:**

**캡처 리스트 패턴:**

1. **weak self 패턴** (가장 일반적):
```swift
{ [weak self] in
    guard let self = self else { return }
    // self 사용
}
```

2. **특정 프로퍼티만 캡처**:
```swift
{ [weak self] in
    guard let viewModel = self?.viewModel else { return }
    // viewModel만 사용
}
```

3. **여러 값 동시 캡처**:
```swift
{ [weak self, weak delegate, count] in
    // self, delegate, count 사용
}
```

4. **값 타입 캡처로 스냅샷 생성**:
```swift
let snapshot = currentState
{ [snapshot] in
    // snapshot 사용 (변경사항 격리)
}
```

**주의사항:**
- 비동기 클로저에서는 항상 캡처 리스트 사용 고려
- `self` 대신 필요한 프로퍼티만 캡처하면 더 명확함
- 값 타입은 복사되므로 원본 변경에 영향받지 않음
- GCD 블록, 컴플리션 핸들러, 애니메이션 블록 등에서 특히 주의

**참고 자료:**

- [Swift Closures Documentation](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/closures/)
- [Automatic Reference Counting](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/automaticreferencecounting/)
