---
title: Use weak and unowned Correctly
impact: CRITICAL
impactDescription: Improve memory safety, prevent crashes
tags: memory-management, arc, weak, unowned, optional
---

## Use weak and unowned Correctly

Understand the difference between `weak` and `unowned` and use them appropriately for each situation.

**Bad Example (Incorrect unowned Usage):**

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
    // ❌ Using unowned when Customer can become nil
    unowned let customer: Customer

    init(number: String, customer: Customer) {
        self.number = number
        self.customer = customer
    }
}

// Usage
var john: Customer? = Customer(name: "John")
john?.card = CreditCard(number: "1234-5678", customer: john!)
john = nil  // john is deallocated but CreditCard may still exist
// Accessing john?.card?.customer will crash! ❌
```

**Good Example (Appropriate Use of weak and unowned):**

```swift
// Example 1: Using weak (reference target can become nil)
class ViewController: UIViewController {
    var networkManager: NetworkManager?

    override func viewDidLoad() {
        super.viewDidLoad()

        networkManager = NetworkManager()

        // ✅ weak self: ViewController can be deallocated
        networkManager?.fetchData { [weak self] result in
            guard let self = self else { return }
            self.handleResult(result)
        }
    }

    func handleResult(_ result: Result<Data, Error>) {
        // Handle result
    }
}

// Example 2: Using unowned (reference target will never be nil)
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
    // ✅ unowned: If City exists, Country must also exist
    unowned let country: Country

    init(name: String, country: Country) {
        self.name = name
        self.country = country
    }
}

let korea = Country(name: "Korea", capitalName: "Seoul")
print(korea.capitalCity.country.name)  // Safe access

// Example 3: Safe pattern using weak
class ImageLoader {
    weak var delegate: ImageLoaderDelegate?

    func loadImage(from url: URL) {
        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            guard let self = self,
                  let data = data,
                  let image = UIImage(data: data) else {
                return
            }

            // ✅ Optional chaining since delegate can be nil
            self.delegate?.imageDidLoad(image)
        }.resume()
    }
}

protocol ImageLoaderDelegate: AnyObject {
    func imageDidLoad(_ image: UIImage)
}
```

**Additional Explanation:**

**When to Use weak:**
- When the reference target can become `nil`
- Delegate patterns
- When capturing `self` in closures (most cases)
- Optional types (`weak var`)

**When to Use unowned:**
- When the reference target is guaranteed to never be `nil`
- When lifecycles are clearly connected (e.g., Country-City)
- Non-optional types (`unowned let`)

**Cautions:**
- When uncertain, use `weak` (safer option)
- Incorrect `unowned` usage can cause crashes
- `weak` is optional, so requires unwrapping with `guard let` or `if let`

**References:**

- [Swift Language Guide: ARC](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/automaticreferencecounting/)
