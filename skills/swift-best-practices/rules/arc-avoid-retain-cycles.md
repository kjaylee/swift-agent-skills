---
title: 강한 순환 참조 방지
impact: CRITICAL
impactDescription: 메모리 누수 방지, 앱 크래시 및 메모리 경고 감소
tags: memory-management, arc, retain-cycle, weak, unowned
---

## 강한 순환 참조 방지

클로저, delegate, 양방향 참조에서 강한 순환 참조(retain cycle)를 방지하여 메모리 누수를 막습니다.

**잘못된 예시 (강한 순환 참조 발생):**

```swift
class ViewController: UIViewController {
    var onUpdate: (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // ❌ self를 강하게 캡처하여 순환 참조 발생
        onUpdate = {
            self.updateUI()
            print(self.title ?? "")
        }
    }
    
    func updateUI() {
        // UI 업데이트
    }
}

// Delegate 패턴에서의 순환 참조
class DataManager {
    // ❌ strong 참조로 순환 참조 발생
    var delegate: DataManagerDelegate?
}

protocol DataManagerDelegate: AnyObject {
    func dataDidUpdate()
}

class Controller: DataManagerDelegate {
    let dataManager = DataManager()
    
    init() {
        dataManager.delegate = self  // 순환 참조!
    }
    
    func dataDidUpdate() {
        // 처리
    }
}
```

**올바른 예시 (순환 참조 방지):**

```swift
class ViewController: UIViewController {
    var onUpdate: (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // ✅ [weak self] 사용으로 순환 참조 방지
        onUpdate = { [weak self] in
            guard let self = self else { return }
            self.updateUI()
            print(self.title ?? "")
        }
    }
    
    func updateUI() {
        // UI 업데이트
    }
}

// Delegate 패턴에서 weak 사용
class DataManager {
    // ✅ weak 참조로 순환 참조 방지
    weak var delegate: DataManagerDelegate?
}

protocol DataManagerDelegate: AnyObject {
    func dataDidUpdate()
}

class Controller: DataManagerDelegate {
    let dataManager = DataManager()
    
    init() {
        dataManager.delegate = self  // 안전!
    }
    
    func dataDidUpdate() {
        // 처리
    }
}
```

**추가 설명:**

- **클로저 캡처**: 클로저에서 `self`를 사용할 때는 항상 `[weak self]` 또는 `[unowned self]` 사용을 고려하세요
- **Delegate 패턴**: Delegate는 항상 `weak`으로 선언하세요 (`weak var delegate: SomeDelegate?`)
- **양방향 참조**: 부모-자식 관계에서 자식이 부모를 참조할 때는 `weak` 사용하세요
- **unowned vs weak**: 객체가 절대 `nil`이 되지 않을 것이 확실하면 `unowned`, 그렇지 않으면 `weak` 사용하세요

**참고 자료:**

- [Swift ARC 공식 문서](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/automaticreferencecounting/)
- [WWDC: Understanding Swift Performance](https://developer.apple.com/videos/play/wwdc2016/416/)
