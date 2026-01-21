# Getting Started with Swift Agent Skills

Swift Agent Skills를 시작하는 방법을 안내합니다.

## 🚀 빠른 시작

### 1. 설치

```bash
# 저장소 클론
git clone https://github.com/kjaylee/swift-agent-skills.git
cd swift-agent-skills

# 에이전트에 설치 (Claude Code 예시)
./scripts/install.sh claude-code
```

### 2. 사용

에이전트에게 Swift 관련 작업을 요청하면 자동으로 스킬이 활성화됩니다:

```
"이 Swift 코드를 리뷰해줘"
"메모리 누수가 있는지 확인해줘"
"SwiftUI 성능을 최적화해줘"
```

### 3. 예제 확인

`examples/` 디렉토리에서 실전 예제를 확인할 수 있습니다:

```bash
cd examples/TodoApp
open TodoApp.xcodeproj
```

## 📚 스킬 소개

### swift-best-practices

Swift 코드 작성 시 일반적인 베스트 프랙티스:
- 메모리 관리 (강한 순환 참조 방지, weak/unowned)
- 성능 최적화 (Copy-on-Write, 값 타입 vs 참조 타입)
- 동시성 (async/await, Actor, TaskGroup)
- 타입 안전성 (옵셔널, Generic)
- SwiftUI 최적화 (View Identity, State 관리)

**트리거 키워드**: "리뷰", "최적화", "베스트 프랙티스"

## 🎯 실전 예제

### 메모리 누수 확인

```swift
// 문제가 있는 코드
class ViewController: UIViewController {
    var closure: (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        closure = {
            self.updateUI()  // 순환 참조!
        }
    }
}
```

에이전트에게 요청:
```
"이 코드에서 메모리 누수가 있는지 확인해줘"
```

에이전트 응답 (swift-best-practices 스킬 사용):
```swift
// ✅ 수정된 코드
class ViewController: UIViewController {
    var closure: (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        closure = { [weak self] in
            self?.updateUI()
        }
    }
}
```

### SwiftUI 성능 최적화

```swift
// 최적화가 필요한 코드
struct ContentView: View {
    @State private var items: [Item] = []
    
    var body: some View {
        List {
            ForEach(items.indices, id: \.self) { index in
                Text(items[index].name)
            }
        }
    }
}
```

에이전트에게 요청:
```
"이 SwiftUI 코드를 최적화해줘"
```

에이전트 응답:
```swift
// ✅ 최적화된 코드
struct Item: Identifiable {
    let id: UUID
    let name: String
}

struct ContentView: View {
    @State private var items: [Item] = []
    
    var body: some View {
        List {
            ForEach(items) { item in
                Text(item.name)
            }
        }
    }
}
```

## 🔧 고급 설정

### 특정 스킬만 활성화

에이전트 설정에서 원하는 스킬만 활성화할 수 있습니다 (에이전트별 설정 방법은 [AGENTS.md](../AGENTS.md) 참고).

### 커스텀 트리거 추가

프로젝트별로 커스텀 트리거를 추가할 수 있습니다.

## 📖 더 알아보기

- [AGENTS.md](../AGENTS.md) - 에이전트별 통합 가이드
- [CONTRIBUTING.md](../CONTRIBUTING.md) - 기여 방법
- [examples/](../examples/) - 실전 예제

## 💡 팁

1. **구체적으로 요청**: "최적화해줘"보다 "메모리 사용량을 줄여줘"가 더 정확한 결과
2. **컨텍스트 제공**: 전체 클래스나 함수를 보여주면 더 나은 제안
3. **피드백 제공**: 에이전트 제안이 맞지 않으면 수정 요청

## 🐛 문제 해결

### 스킬이 작동하지 않는 경우

1. 설치 경로 확인:
```bash
# Claude Code
ls -la ~/.claude/skills/swift-best-practices/
```

2. 검증 실행:
```bash
./scripts/validate-skills.sh
```

3. 에이전트 재시작

### 잘못된 제안을 받은 경우

에이전트에게 피드백 제공:
```
"이 제안은 Swift 5.9와 호환되지 않아. async/await 방식으로 다시 제안해줘"
```

## 📞 도움이 필요하신가요?

- **GitHub Issues**: https://github.com/kjaylee/swift-agent-skills/issues
- **Discussions**: https://github.com/kjaylee/swift-agent-skills/discussions

---

**Happy Coding!** 🚀
