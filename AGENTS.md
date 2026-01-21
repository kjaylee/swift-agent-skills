# Agent Integration Guide

Swift Agent Skills를 다양한 AI 코딩 에이전트와 통합하는 방법을 안내합니다.

## 🤖 지원 에이전트

현재 다음 에이전트를 지원합니다:
- Claude Code (Anthropic)
- GitHub Copilot
- Cursor
- OpenCode
- 기타 Agent Skills 프로토콜을 지원하는 에이전트

## 📦 설치 방법

### 자동 설치 (권장)

```bash
# 저장소 클론
git clone https://github.com/kjaylee/swift-agent-skills.git
cd swift-agent-skills

# 에이전트별 자동 설치
./scripts/install.sh [에이전트명]
```

지원되는 에이전트명:
- `claude-code`
- `copilot`
- `cursor`
- `opencode`

### 수동 설치

각 에이전트의 스킬 디렉토리에 `skills/` 폴더를 복사하세요.

## 🔧 에이전트별 설정

### Claude Code

**설치 경로**: `~/.claude/skills`

```bash
./scripts/install.sh claude-code
```

**사용 방법**:
```
# Claude에게 요청
"이 Swift 코드를 리뷰해줘"
"메모리 누수가 있는지 확인해줘"
"SwiftUI 성능을 최적화해줘"
```

Claude가 자동으로 `swift-best-practices` 스킬을 참조합니다.

---

### GitHub Copilot

**설치 경로**: `.github/skills` (프로젝트별)

```bash
./scripts/install.sh copilot
```

**설정 파일** (`.github/copilot-settings.json`):
```json
{
  "skills": {
    "enabled": true,
    "path": ".github/skills"
  }
}
```

**사용 방법**:
- 코드 작성 시 자동 제안
- `// TODO: 메모리 최적화` 같은 주석 작성

---

### Cursor

**설치 경로**: `.cursor/skills`

```bash
# 수동 설치
mkdir -p .cursor/skills
cp -r skills/* .cursor/skills/
```

**설정 파일** (`.cursor/settings.json`):
```json
{
  "cursor.skills.enabled": true,
  "cursor.skills.path": ".cursor/skills"
}
```

---

### OpenCode

**설치 경로**: `.opencode/skills`

```bash
./scripts/install.sh opencode
```

## 🎯 사용 예시

### 일반적인 요청 패턴

**메모리 관리**:
```
"이 ViewController에서 메모리 누수가 있는지 확인해줘"
"weak와 unowned의 차이를 설명하고 이 코드에 적용해줘"
```

**성능 최적화**:
```
"이 함수의 성능을 개선해줘"
"Copy-on-Write를 활용하도록 리팩토링해줘"
```

**동시성**:
```
"이 코드를 async/await로 변환해줘"
"Actor를 사용하도록 리팩토링해줘"
```

**SwiftUI**:
```
"이 SwiftUI 뷰가 불필요하게 재렌더링되지 않도록 최적화해줘"
"State 관리를 개선해줘"
```

### 트리거 키워드

에이전트가 스킬을 자동으로 활성화하는 키워드:
- "리뷰", "review"
- "최적화", "optimize"
- "메모리 누수", "memory leak"
- "성능", "performance"
- "리팩토링", "refactor"
- "베스트 프랙티스", "best practices"

## 🔍 스킬 선택

### 자동 선택

에이전트가 컨텍스트에 따라 자동으로 적절한 스킬을 선택합니다:

```swift
// SwiftUI 코드 → swiftui-patterns 스킬 활성화
struct ContentView: View {
    @State private var text = ""
    // ...
}
```

```swift
// 동시성 코드 → swift-concurrency 스킬 활성화
Task {
    await fetchData()
}
```

### 수동 지정

특정 스킬을 명시적으로 요청:

```
"swift-best-practices 스킬을 사용해서 이 코드를 리뷰해줘"
```

## 📊 스킬 우선순위

여러 스킬이 적용 가능한 경우 우선순위:

1. **swift-best-practices** - 일반적인 Swift 코드
2. **swift-concurrency** - async/await, Actor 사용 시
3. **swiftui-patterns** - SwiftUI 관련 코드
4. **swift-testing** - 테스트 코드
5. **swift-package-manager** - Package.swift 파일

## ⚙️ 고급 설정

### 특정 스킬만 활성화

```json
{
  "skills": {
    "enabled": ["swift-best-practices", "swiftui-patterns"],
    "disabled": ["swift-testing"]
  }
}
```

### 커스텀 트리거

```json
{
  "skills": {
    "swift-best-practices": {
      "triggers": ["코드 리뷰", "최적화", "개선"]
    }
  }
}
```

### 출력 형식 설정

```json
{
  "skills": {
    "output": {
      "format": "markdown",
      "verbosity": "detailed",
      "includeExamples": true
    }
  }
}
```

## 🐛 문제 해결

### 스킬이 활성화되지 않는 경우

1. **설치 경로 확인**:
```bash
# Claude Code
ls ~/.claude/skills/swift-best-practices/

# Copilot
ls .github/skills/swift-best-practices/
```

2. **SKILL.md 파일 검증**:
```bash
./scripts/validate-skills.sh
```

3. **에이전트 재시작**

### 예상과 다른 스킬이 활성화되는 경우

명시적으로 스킬을 지정:
```
"[swift-best-practices] 이 코드를 리뷰해줘"
```

### 성능 이슈

- 불필요한 스킬 비활성화
- 캐시 삭제 및 재시작
- 최신 버전으로 업데이트

## 📈 사용 통계

에이전트 로그에서 스킬 사용 통계 확인:

```bash
# Claude Code
tail -f ~/.claude/logs/skills.log | grep swift-best-practices
```

## 🔄 업데이트

### 자동 업데이트

```bash
cd swift-agent-skills
git pull origin main
./scripts/install.sh [에이전트명]
```

### 수동 업데이트

1. 최신 버전 다운로드
2. 기존 스킬 백업
3. 새 버전으로 교체
4. 에이전트 재시작

## 📞 지원

문제가 있으신가요?

- **문서**: [README.md](README.md)
- **이슈**: [GitHub Issues](https://github.com/kjaylee/swift-agent-skills/issues)
- **토론**: [GitHub Discussions](https://github.com/kjaylee/swift-agent-skills/discussions)

---

**Happy Coding!** 🚀 AI 에이전트와 함께 더 나은 Swift 코드를 작성하세요.
