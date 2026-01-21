---
name: swift-best-practices
description: Swift 및 SwiftUI 성능 최적화 가이드라인. "Swift 코드 리뷰", "성능 최적화", "메모리 누수 확인", "SwiftUI 최적화" 요청 시 사용
metadata:
  author: swift-agent-skills
  version: "1.0.0"
  argument-hint: <file-or-pattern>
---

# Swift 베스트 프랙티스

Swift 및 SwiftUI 애플리케이션을 위한 포괄적인 성능 최적화 가이드입니다. 영향도별로 우선순위가 지정된 8개 카테고리에 걸쳐 25개 이상의 규칙을 포함하며, 자동 리팩토링 및 코드 생성을 안내합니다.

## 언제 적용할지

다음과 같은 경우 이 가이드라인을 참고하세요:
- 새로운 Swift 코드나 SwiftUI 뷰 작성 시
- 데이터 페칭 또는 비동기 작업 구현 시
- 성능 이슈 코드 리뷰 시
- 기존 Swift/SwiftUI 코드 리팩토링 시
- 메모리 사용량 또는 로드 시간 최적화 시
- 메모리 누수나 강한 순환 참조 디버깅 시

## 우선순위별 규칙 카테고리

| 우선순위 | 카테고리 | 영향도 | 접두사 |
|---------|---------|-------|-------|
| 1 | 메모리 관리 및 ARC | CRITICAL | `arc-` |
| 2 | 성능 최적화 | CRITICAL | `perf-` |
| 3 | 동시성 | HIGH | `concurrency-` |
| 4 | 타입 안전성 | MEDIUM-HIGH | `type-` |
| 5 | 코드 품질 | MEDIUM | `quality-` |
| 6 | SwiftUI 최적화 | MEDIUM | `swiftui-` |
| 7 | 에러 처리 | LOW-MEDIUM | `error-` |
| 8 | 고급 패턴 | LOW | `advanced-` |

## 빠른 참조

### 1. 메모리 관리 및 ARC (CRITICAL)

메모리 누수와 강한 순환 참조는 앱 크래시와 메모리 경고의 주요 원인입니다. 이를 방지하면 가장 큰 안정성 향상을 얻을 수 있습니다.

**주요 규칙:**
- 클로저에서 `[weak self]` 또는 `[unowned self]` 사용
- Delegate 패턴에서 `weak` 참조 사용
- 양방향 참조 시 한쪽을 `weak`으로 선언

### 2. 성능 최적화 (CRITICAL)

올바른 타입 선택과 Copy-on-Write 활용은 앱 성능에 큰 영향을 미칩니다.

**주요 규칙:**
- 작은 데이터는 값 타입(struct), 복잡한 공유 데이터는 참조 타입(class) 사용
- 배열, 딕셔너리 등의 Copy-on-Write 특성 활용
- Protocol witness table 최적화
- 불필요한 복사 방지

### 3. 동시성 (HIGH)

Swift Concurrency(async/await)를 올바르게 사용하면 데이터 레이스를 방지하고 성능을 향상시킬 수 있습니다.

**주요 규칙:**
- async/await를 사용한 비동기 프로그래밍
- Actor를 사용한 데이터 레이스 방지
- TaskGroup을 사용한 병렬 처리
- Sendable 프로토콜 준수

### 4. 타입 안전성 (MEDIUM-HIGH)

Swift의 강력한 타입 시스템을 활용하면 런타임 에러를 줄일 수 있습니다.

**주요 규칙:**
- 옵셔널 안전한 처리 (guard let, if let, optional chaining)
- Generic 제약 조건 활용
- 적절한 타입 추론과 명시적 타입 선언

### 5. 코드 품질 (MEDIUM)

Protocol-Oriented Programming과 SOLID 원칙은 유지보수성을 향상시킵니다.

**주요 규칙:**
- Protocol-Oriented Programming 활용
- SOLID 원칙 준수
- Swift 네이밍 컨벤션 따르기

### 6. SwiftUI 최적화 (MEDIUM)

불필요한 뷰 재렌더링을 줄이면 UI 반응성이 향상됩니다.

**주요 규칙:**
- View identity 올바르게 관리
- @State, @Binding, @ObservedObject 적절히 사용
- ViewBuilder 최적화

### 7. 에러 처리 (LOW-MEDIUM)

명확한 에러 처리는 디버깅을 쉽게 만듭니다.

**주요 규칙:**
- Result 타입 활용
- throws vs Result 적절히 선택
- 에러 전파 패턴 사용

### 8. 고급 패턴 (LOW)

특정 케이스에서 유용한 고급 패턴입니다.

**주요 규칙:**
- Property Wrapper 활용
- Result Builder 사용
- Opaque Type 적절히 사용

## 사용 방법

이 스킬은 에이전트가 자동으로 사용합니다. 다음과 같이 요청하세요:

```
이 Swift 코드를 리뷰해줘
```
```
메모리 누수가 있는지 확인해줘
```
```
이 SwiftUI 뷰를 최적화해줘
```

## 전체 컴파일된 문서

모든 규칙의 상세 내용은 `rules/` 디렉토리의 개별 파일을 참고하세요.
