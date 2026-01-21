---
title: 값 타입 vs 참조 타입 선택
impact: CRITICAL
impactDescription: 2-5× 성능 향상, 메모리 사용량 감소
tags: performance, value-types, reference-types, struct, class
---

## 값 타입 vs 참조 타입 선택

상황에 맞게 struct(값 타입)과 class(참조 타입)를 올바르게 선택하여 성능을 최적화합니다.

**잘못된 예시 (잘못된 타입 선택):**

```swift
// ❌ 단순 데이터 모델에 class 사용
class Point {
    var x: Double
    var y: Double
    
    init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

// 힙 할당, ARC 오버헤드, 복사 시 참조 공유 문제
let p1 = Point(x: 10, y: 20)
let p2 = p1  // 참조 복사 - 같은 객체를 가리킴
p2.x = 30    // p1.x도 30으로 변경됨! ❌

// ❌ 큰 데이터를 값 타입으로 선언
struct LargeImage {
    var pixels: [UInt8]  // 수백만 바이트
    var width: Int
    var height: Int
    
    init(width: Int, height: Int) {
        self.width = width
        self.height = height
        self.pixels = Array(repeating: 0, count: width * height * 4)
    }
}

// 매번 복사 시 성능 저하
func processImage(_ image: LargeImage) {
    // image 전체가 복사됨 (느림)
}

// ❌ 공유 상태가 필요한데 struct 사용
struct NetworkManager {
    var activeRequests: [URLSessionTask] = []
    
    mutating func addRequest(_ task: URLSessionTask) {
        activeRequests.append(task)
    }
}

// 각 인스턴스가 별도의 복사본을 가짐
var manager1 = NetworkManager()
var manager2 = manager1
manager2.addRequest(someTask)  // manager1에는 반영 안 됨
```

**올바른 예시 (적절한 타입 선택):**

```swift
// ✅ 단순 데이터 모델은 struct 사용
struct Point {
    var x: Double
    var y: Double
}

// 스택 할당, ARC 없음, 복사 시 독립적
let p1 = Point(x: 10, y: 20)
var p2 = p1  // 값 복사 - 독립적인 복사본
p2.x = 30    // p1.x는 그대로 10

// ✅ 큰 데이터는 class 또는 COW struct 사용
final class LargeImage {
    let pixels: [UInt8]
    let width: Int
    let height: Int
    
    init(width: Int, height: Int) {
        self.width = width
        self.height = height
        self.pixels = Array(repeating: 0, count: width * height * 4)
    }
}

// 참조만 전달되어 빠름
func processImage(_ image: LargeImage) {
    // 참조만 전달, 복사 없음
}

// ✅ 공유 상태가 필요하면 class 사용
final class NetworkManager {
    var activeRequests: [URLSessionTask] = []
    
    func addRequest(_ task: URLSessionTask) {
        activeRequests.append(task)
    }
}

// 같은 인스턴스 공유
let manager1 = NetworkManager()
let manager2 = manager1
manager2.addRequest(someTask)  // manager1에도 반영됨 ✅

// ✅ 작은 불변 데이터는 struct
struct User {
    let id: UUID
    let name: String
    let email: String
}

// ✅ Identity가 필요하면 class
final class ViewController: UIViewController {
    // ViewController는 화면의 특정 인스턴스를 나타냄
}

// ✅ 계층 구조나 상속이 필요하면 class
class Animal {
    var name: String
    
    init(name: String) {
        self.name = name
    }
    
    func makeSound() {
        // 기본 구현
    }
}

class Dog: Animal {
    override func makeSound() {
        print("Woof!")
    }
}

// ✅ 프로토콜로 다형성 구현하는 경우 struct도 가능
protocol Shape {
    func area() -> Double
}

struct Circle: Shape {
    let radius: Double
    
    func area() -> Double {
        return .pi * radius * radius
    }
}

struct Rectangle: Shape {
    let width: Double
    let height: Double
    
    func area() -> Double {
        return width * height
    }
}
```

**추가 설명:**

**struct를 사용해야 하는 경우:**
- 작은 데이터 모델 (좌표, 크기, 범위 등)
- 불변 데이터
- 비교가 값 기반이어야 하는 경우
- 복사본이 독립적이어야 하는 경우
- 스레드 안전성이 중요한 경우

**class를 사용해야 하는 경우:**
- 공유 상태가 필요한 경우
- Identity가 중요한 경우 (특정 인스턴스 구분)
- 상속이 필요한 경우
- 큰 데이터 (복사 비용이 큰 경우)
- Objective-C와 상호운용이 필요한 경우

**성능 고려사항:**
```swift
// struct: 스택 할당 (빠름), ARC 없음
struct FastData {
    let value: Int
}

// class: 힙 할당 (느림), ARC 오버헤드
class SlowerData {
    let value: Int
    init(value: Int) {
        self.value = Int
    }
}

// 하지만 큰 데이터는 반대
struct LargeStruct {
    let data: [UInt8] = Array(repeating: 0, count: 1_000_000)
}  // 복사 비용이 큼

class LargeClass {
    let data: [UInt8] = Array(repeating: 0, count: 1_000_000)
}  // 참조만 복사 (빠름)
```

**의사결정 플로우:**
1. 상속이 필요한가? → class
2. 공유 상태가 필요한가? → class
3. 데이터 크기가 큰가? (>16바이트) → class 고려
4. 그 외 → struct

**참고 자료:**

- [WWDC: Building Better Apps with Value Types](https://developer.apple.com/videos/play/wwdc2015/414/)
- [Swift Performance: Value Types vs Reference Types](https://developer.apple.com/videos/play/wwdc2016/416/)
