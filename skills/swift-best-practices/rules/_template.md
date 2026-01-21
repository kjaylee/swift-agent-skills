---
title: 규칙 제목 (예: 강한 순환 참조 방지)
impact: CRITICAL | HIGH | MEDIUM-HIGH | MEDIUM | LOW-MEDIUM | LOW
impactDescription: 예상되는 성능/안정성 향상 (예: 메모리 누수 방지, 2-5× 성능 향상)
tags: 관련-태그, 쉼표로-구분, swift-concurrency, memory-management
---

## 규칙 제목

규칙에 대한 간단한 설명을 한두 문장으로 작성합니다.

**잘못된 예시 (문제가 있는 패턴):**

```swift
// 문제가 있는 코드 예시
class ViewController: UIViewController {
    var closure: (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // self를 강하게 캡처하여 순환 참조 발생
        closure = {
            self.updateUI()
        }
    }
    
    func updateUI() {
        // UI 업데이트 로직
    }
}
```

**올바른 예시 (권장 패턴):**

```swift
// 올바른 코드 예시
class ViewController: UIViewController {
    var closure: (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // [weak self]를 사용하여 순환 참조 방지
        closure = { [weak self] in
            self?.updateUI()
        }
    }
    
    func updateUI() {
        // UI 업데이트 로직
    }
}
```

**추가 설명 (선택사항):**

규칙의 이유, 예외 상황, 주의사항 등을 추가로 설명합니다.

- 왜 이 규칙이 중요한지
- 어떤 상황에서 적용해야 하는지
- 주의해야 할 엣지 케이스

**참고 자료 (선택사항):**

- [Swift 공식 문서 링크](https://docs.swift.org/)
- [관련 WWDC 세션](https://developer.apple.com/)
