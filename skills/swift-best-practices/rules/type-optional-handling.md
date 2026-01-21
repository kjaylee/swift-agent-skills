---
title: 옵셔널 안전한 처리
impact: MEDIUM-HIGH
impactDescription: 런타임 크래시 방지, 코드 안정성 향상
tags: type-safety, optional, guard, if-let, nil-coalescing
---

## 옵셔널 안전한 처리

옵셔널을 안전하게 처리하여 런타임 크래시를 방지하고 코드 가독성을 향상시킵니다.

**잘못된 예시 (위험한 옵셔널 처리):**

```swift
// ❌ 강제 언래핑 (force unwrapping)
let user: User? = fetchUser()
print(user!.name)  // ❌ user가 nil이면 크래시!

// ❌ 암시적 언래핑 옵셔널 남용
class ViewController: UIViewController {
    var label: UILabel!  // ❌ 초기화 전 접근하면 크래시
    
    func updateLabel() {
        label.text = "Hello"  // 위험
    }
}

// ❌ 다중 강제 언래핑
let firstName = user!.profile!.firstName!  // ❌❌❌

// ❌ 불필요한 중첩 if-let
func processUser(_ user: User?) {
    if let user = user {
        if let profile = user.profile {
            if let name = profile.name {
                print(name)
            }
        }
    }
}
```

**올바른 예시 (안전한 옵셔널 처리):**

```swift
// ✅ if-let으로 안전하게 언래핑
let user: User? = fetchUser()
if let user = user {
    print(user.name)
}

// ✅ guard-let으로 early return
func processUser() {
    guard let user = fetchUser() else {
        print("No user found")
        return
    }
    
    // user는 이후 코드에서 사용 가능
    print(user.name)
    updateUI(with: user)
}

// ✅ optional chaining
let firstName = user?.profile?.firstName  // 안전, 결과는 String?

// ✅ nil coalescing operator
let displayName = user?.name ?? "Guest"  // 기본값 제공

// ✅ 여러 옵셔널을 한 번에 언래핑
func displayUserInfo() {
    guard let user = fetchUser(),
          let profile = user.profile,
          let email = profile.email else {
        showError("Incomplete user data")
        return
    }
    
    print("Email: \(email)")
}

// ✅ optional map과 flatMap
let uppercasedName = user?.name.map { $0.uppercased() }

let userID: String? = "123"
let intID = userID.flatMap { Int($0) }  // String? -> Int?

// ✅ if-let 단축 문법 (Swift 5.7+)
if let user {  // user가 non-nil이면 언래핑
    print(user.name)
}

guard let user else { return }  // 단축 guard

// ✅ optional try
let data = try? JSONDecoder().decode(User.self, from: jsonData)

// ✅ compactMap으로 nil 제거
let ids: [String?] = ["1", nil, "3", "4", nil]
let validIDs = ids.compactMap { $0 }  // ["1", "3", "4"]

// ✅ first(where:)의 안전한 사용
let users = [User(id: 1), User(id: 2)]
if let targetUser = users.first(where: { $0.id == 2 }) {
    print(targetUser.name)
}

// ✅ 옵셔널 체이닝과 메서드 호출
user?.updateProfile()
user?.profile?.save()

// ✅ 계산된 프로퍼티로 옵셔널 처리
struct User {
    let firstName: String?
    let lastName: String?
    
    var fullName: String {
        [firstName, lastName]
            .compactMap { $0 }
            .joined(separator: " ")
    }
}

// ✅ Result 타입으로 에러와 nil 구별
func fetchUser(id: Int) -> Result<User, Error> {
    // 성공 또는 실패를 명시적으로
    if let user = database.find(id) {
        return .success(user)
    } else {
        return .failure(UserError.notFound)
    }
}

// 사용
switch fetchUser(id: 123) {
case .success(let user):
    print(user.name)
case .failure(let error):
    handleError(error)
}

// ✅ fatalError를 적절히 사용 (프로그래밍 에러인 경우만)
guard let config = loadConfiguration() else {
    fatalError("Configuration file must exist")  // 개발 단계에서만
}

// ✅ assert로 디버그 검증
func process(_ items: [Item]) {
    assert(!items.isEmpty, "Items should not be empty")
    // 디버그 빌드에서만 크래시
}

// ✅ 옵셔널 바인딩과 조건 결합
if let user = fetchUser(), user.isActive {
    // user가 존재하고 활성 상태
    processActiveUser(user)
}

// ✅ 여러 옵셔널의 모든 조합 처리
func updateProfile(name: String?, email: String?) {
    switch (name, email) {
    case (.some(let n), .some(let e)):
        updateBoth(name: n, email: e)
    case (.some(let n), .none):
        updateName(n)
    case (.none, .some(let e)):
        updateEmail(e)
    case (.none, .none):
        print("Nothing to update")
    }
}

// ✅ lazy var로 옵셔널 회피
class ImageProcessor {
    lazy var cache: ImageCache = {
        return ImageCache()
    }()
    // 처음 접근할 때 초기화, 옵셔널 불필요
}

// ✅ 딕셔너리의 기본값
var userAges: [String: Int] = ["Alice": 30]
let bobAge = userAges["Bob", default: 0]  // Bob이 없으면 0

// ✅ 옵셔널 프로퍼티의 명확한 의미
struct SearchResult {
    let query: String
    let results: [Item]?  // nil = 아직 검색 안 함, [] = 결과 없음
    let error: Error?     // 검색 실패 시에만 값 있음
}
```

**추가 설명:**

**옵셔널 언래핑 방법 비교:**

| 방법 | 사용 시기 | 안전성 |
|------|----------|--------|
| `!` | 절대 사용하지 마세요 | ❌ 위험 |
| `if let` | 옵셔널 값 사용 시 | ✅ 안전 |
| `guard let` | early return 필요 시 | ✅ 안전 |
| `??` | 기본값 제공 시 | ✅ 안전 |
| `?.` | 체이닝 필요 시 | ✅ 안전 |
| `try?` | 에러를 nil로 변환 | ✅ 안전 |

**언제 강제 언래핑(`!`)이 허용되는가?**
- 절대 nil이 될 수 없음이 프로그램 로직으로 보장되는 경우
- 하지만 이 경우에도 `guard let`이 더 안전

**if-let vs guard-let:**
```swift
// if-let: 짧은 블록
if let user = getUser() {
    print(user.name)
}

// guard-let: 이후 코드가 긴 경우
guard let user = getUser() else { return }
print(user.name)
// ... 많은 코드 ...
processUser(user)
```

**암시적 언래핑 옵셔널 사용 가이드:**
```swift
// ❌ 일반적으로 피하세요
var label: UILabel!

// ✅ 대신 lazy var 사용
lazy var label: UILabel = {
    let label = UILabel()
    return label
}()

// ⚠️ IBOutlet에서만 허용 (Storyboard 연결)
@IBOutlet weak var tableView: UITableView!
```

**주의사항:**
- 강제 언래핑은 코드 스멜(code smell)
- nil인 경우를 항상 고려
- 옵셔널 중첩은 설계 재검토 신호
- 의미있는 기본값 제공 고려

**참고 자료:**

- [Swift Optionals](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/thebasics/#Optionals)
- [Optional Chaining](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/optionalchaining/)
