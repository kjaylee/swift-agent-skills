---
title: 타입 추론과 명시적 타입 선언
impact: MEDIUM-HIGH  
impactDescription: 코드 가독성 향상, 컴파일 시간 단축
tags: type-inference, type-annotation, readability, performance
---

## 타입 추론과 명시적 타입 선언

타입 추론과 명시적 타입 선언을 적절히 사용하여 코드 가독성과 컴파일 성능을 최적화합니다.

**잘못된 예시 (부적절한 타입 사용):**

```swift
// ❌ 불필요한 타입 명시  
let name: String = "John"  // String은 명백함
let count: Int = 10
let isActive: Bool = true

// ❌ 복잡한 Generic에서 타입 생략
let result = dictionary.map { $0 }.filter { $0 }.reduce([]) { $0 }
// 무슨 타입인지 알기 어려움

// ❌ 클로저에서 타입 추론 남용
items.map { item in
    let processed = process(item)
    let validated = validate(processed)
    let transformed = transform(validated)
    return finalize(transformed)
}  // 각 단계의 타입을 알기 어려움

// ❌ 너무 긴 타입 추론 (컴파일 느림)
let veryComplexExpression = items
    .filter { $0.isValid }
    .map { $0.value }
    .compactMap { transform($0) }
    .flatMap { expand($0) }
    .reduce(into: [:]) { dict, item in
        dict[item.key] = item.value
    }

// ❌ 애매한 리터럴 타입
let number = 10  // Int? UInt? Int32?
let array = []  // 무슨 배열?
```

**올바른 예시 (적절한 타입 사용):**

```swift
// ✅ 명백한 경우 타입 추론 활용
let name = "John"  // 명백히 String
let count = 10  // 일반적으로 Int
let items = [1, 2, 3]  // [Int]

// ✅ 애매한 경우 명시적 타입
let port: UInt16 = 8080  // Int가 아닌 UInt16
let emptyUsers: [User] = []  // 빈 배열의 타입 명시
let distance: Double = 10  // Int가 아닌 Double

// ✅ 복잡한 Generic은 타입 명시
let userDictionary: [String: User] = dictionary
    .compactMap { (key, value) -> (String, User)? in
        guard let user = value as? User else { return nil }
        return (key, user)
    }
    .reduce(into: [:]) { $0[$1.0] = $1.1 }

// ✅ 함수 반환 타입 명시 (public API)
func fetchUsers() -> [User] {  // 반환 타입 명확
    return database.query()
}

// ✅ 클로저 매개변수 타입 명시 (가독성)
let filtered = items.filter { (item: Item) -> Bool in
    return item.isValid && item.price > 100
}

// 또는 간단한 경우 추론
let simpleFiltered = items.filter { $0.isValid }

// ✅ 프로퍼티는 타입 명시 (특히 public)
class ViewModel {
    let title: String  // 타입 명확
    private(set) var items: [Item] = []
    var isLoading: Bool = false
}

// ✅ 복잡한 타입은 typealias로 단순화
typealias CompletionHandler = (Result<Data, Error>) -> Void

func fetchData(completion: CompletionHandler) {
    // 구현
}

// ✅ 제네릭 제약을 명시적으로
func process<T: Codable & Identifiable>(_ items: [T]) -> [String] {
    return items.map { $0.id }
}

// ✅ 연산 프로퍼티는 타입 명시
var fullName: String {
    return "\(firstName) \(lastName)"
}

// ✅ 컴파일 시간 단축을 위해 중간 변수 사용
// ❌ 느림
let result = items
    .filter { complex($0) }
    .map { moreComplex($0) }
    .reduce(0) { veryComplex($0, $1) }

// ✅ 빠름 (타입 명시로 컴파일러 도움)
let filtered: [Item] = items.filter { complex($0) }
let mapped: [ProcessedItem] = filtered.map { moreComplex($0) }
let result: Int = mapped.reduce(0) { veryComplex($0, $1) }

// ✅ 클로저에서 반환 타입 명시 (복잡한 경우)
let transformer: (Item) -> ProcessedItem = { item in
    let step1 = process(item)
    let step2 = validate(step1)
    return finalize(step2)
}

// ✅ Dictionary literal에서 타입 명시
let config: [String: Any] = [
    "timeout": 30,
    "retries": 5,
    "url": "https://api.example.com"
]

// ✅ 옵셔널은 명시적으로
var selectedUser: User?  // nil로 초기화
var cachedData: Data? = nil  // 명시적 nil

// ✅ lazy 프로퍼티는 타입 명시
lazy var expensiveComputation: ComputationResult = {
    return performComputation()
}()

// ✅ 프로토콜 타입 명시
let dataSource: any DataSourceProtocol = APIDataSource()
let delegate: (any Delegate)? = nil

// ✅ 상수 그룹은 enum으로 타입 안전하게
enum Configuration {
    static let apiKey: String = "abc123"
    static let timeout: TimeInterval = 30.0
    static let maxRetries: Int = 3
}

// ✅ 컬렉션의 Element 타입 명확히
func processItems(_ items: [some Identifiable]) {
    // items의 요소가 Identifiable임을 보장
}

// ✅ SwiftUI에서 some View vs 구체 타입
struct ContentView: View {
    // ✅ body는 some View (유연성)
    var body: some View {
        VStack {
            Text("Hello")
        }
    }
    
    // ✅ 재사용 컴포넌트는 구체 타입
    private var headerView: Text {
        Text("Header")
            .font(.headline)
    }
}

// ✅ Result 타입 명시
func loadData() -> Result<Data, NetworkError> {
    // 성공과 실패 타입 모두 명확
    return .success(Data())
}

// ✅ 숫자 리터럴에 타입 접미사 사용
let float: Float = 3.14
let cgFloat: CGFloat = 10.0
let double = 3.14  // Double (기본값)
```

**추가 설명:**

**타입 명시가 필요한 경우:**
1. 빈 컬렉션 초기화
2. 숫자 리터럴 (기본값이 아닌 타입)
3. 복잡한 Generic 표현식
4. Public API
5. 타입이 명확하지 않은 경우

**타입 추론을 사용해도 되는 경우:**
1. 리터럴이 명백한 경우
2. 함수 반환값이 명확한 경우
3. 간단한 변수 할당
4. 로컬 변수

**컴파일 시간 최적화:**
```swift
// 느림 (복잡한 타입 추론)
let result = items.map { $0 }.filter { $0 }.reduce(0) { $0 + $1 }

// 빠름 (중간 타입 명시)
let mapped: [Int] = items.map { $0 }
let filtered: [Int] = mapped.filter { $0 }
let result: Int = filtered.reduce(0) { $0 + $1 }
```

**가독성 고려:**
```swift
// 읽기 어려움
let x = items.compactMap { $0.value }.flatMap { $0.items }

// 읽기 쉬움
let values: [Value] = items.compactMap { $0.value }
let allItems: [Item] = values.flatMap { $0.items }
```

**Swift 5.7+ some vs any:**
- `some`: 불투명 타입, 구체 타입 하나 (빠름)
- `any`: 존재 타입, 여러 타입 가능 (느림)

**주의사항:**
- 중복된 타입 명시는 피하기
- 타입 추론이 느린 경우 명시적 타입 사용
- Public API는 항상 타입 명시
- 코드 리뷰 시 타입 명확성 확인

**참고 자료:**

- [Swift Type Inference](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/types/)
- [Improving Compilation Times](https://github.com/fastred/Optimizing-Swift-Build-Times)
