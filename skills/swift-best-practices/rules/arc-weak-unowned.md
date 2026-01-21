---
title: weak과 unowned 올바르게 사용하기
impact: CRITICAL
impactDescription: 메모리 안전성 향상, 크래시 방지
tags: memory-management, arc, weak, unowned, optional
---

## weak과 unowned 올바르게 사용하기

`weak`과 `unowned`의 차이를 이해하고 상황에 맞게 올바르게 사용합니다.

**잘못된 예시 (잘못된 unowned 사용):**

```swift
class Customer {
    let name: String
    var card: CreditCard?
    
    init(name: String) {
        self.name = name
    }
}

class CreditCard {
    let number: String
    // ❌ Customer가 nil이 될 수 있는데 unowned 사용
    unowned let customer: Customer
    
    init(number: String, customer: Customer) {
        self.number = number
        self.customer = customer
    }
}

// 사용
var john: Customer? = Customer(name: "John")
john?.card = CreditCard(number: "1234-5678", customer: john!)
john = nil  // john은 해제되지만 CreditCard는 여전히 존재할 수 있음
// john?.card?.customer 접근 시 크래시! ❌
```

**올바른 예시 (weak과 unowned 적절히 사용):**

```swift
// 예시 1: weak 사용 (참조 대상이 nil이 될 수 있음)
class ViewController: UIViewController {
    var networkManager: NetworkManager?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        networkManager = NetworkManager()
        
        // ✅ weak self: ViewController가 해제될 수 있음
        networkManager?.fetchData { [weak self] result in
            guard let self = self else { return }
            self.handleResult(result)
        }
    }
    
    func handleResult(_ result: Result<Data, Error>) {
        // 결과 처리
    }
}

// 예시 2: unowned 사용 (참조 대상이 절대 nil이 되지 않음)
class Country {
    let name: String
    var capitalCity: City!
    
    init(name: String, capitalName: String) {
        self.name = name
        self.capitalCity = City(name: capitalName, country: self)
    }
}

class City {
    let name: String
    // ✅ unowned: City가 존재하면 Country도 반드시 존재
    unowned let country: Country
    
    init(name: String, country: Country) {
        self.name = name
        self.country = country
    }
}

let korea = Country(name: "Korea", capitalName: "Seoul")
print(korea.capitalCity.country.name)  // 안전하게 접근 가능

// 예시 3: weak을 사용한 안전한 패턴
class ImageLoader {
    weak var delegate: ImageLoaderDelegate?
    
    func loadImage(from url: URL) {
        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            guard let self = self,
                  let data = data,
                  let image = UIImage(data: data) else {
                return
            }
            
            // ✅ delegate가 nil일 수 있으므로 optional chaining
            self.delegate?.imageDidLoad(image)
        }.resume()
    }
}

protocol ImageLoaderDelegate: AnyObject {
    func imageDidLoad(_ image: UIImage)
}
```

**추가 설명:**

**weak 사용 시기:**
- 참조 대상이 `nil`이 될 수 있는 경우
- Delegate 패턴
- 클로저에서 `self` 캡처 시 (대부분의 경우)
- 옵셔널 타입 (`weak var`)

**unowned 사용 시기:**
- 참조 대상이 절대 `nil`이 되지 않을 것이 보장되는 경우
- 생명주기가 명확하게 연결된 경우 (예: Country-City)
- 비옵셔널 타입 (`unowned let`)

**주의사항:**
- 불확실하면 `weak` 사용하세요 (더 안전함)
- `unowned` 잘못 사용 시 크래시 발생 가능
- `weak`은 옵셔널이므로 `guard let` 또는 `if let`으로 언래핑 필요

**참고 자료:**

- [Swift Language Guide: ARC](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/automaticreferencecounting/)
