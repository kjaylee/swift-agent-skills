# Swift 베스트 프랙티스

Swift 및 SwiftUI 성능 최적화를 위한 포괄적인 가이드입니다.

## 개요

이 스킬은 Swift 개발 시 일반적으로 발생하는 성능 문제와 메모리 이슈를 방지하기 위한 베스트 프랙티스를 제공합니다. 각 규칙은 영향도에 따라 우선순위가 지정되어 있어, 가장 중요한 최적화부터 적용할 수 있습니다.

## 타겟 환경

- Swift 5.9 이상
- iOS 15+ / macOS 12+ / watchOS 8+ / tvOS 15+
- Swift Concurrency (async/await) 지원
- SwiftUI 3.0 이상

## 규칙 카테고리

### 1. 메모리 관리 및 ARC (CRITICAL)

메모리 누수와 강한 순환 참조는 앱 안정성에 가장 큰 영향을 미칩니다. 이 카테고리의 규칙을 따르면:
- 메모리 누수 방지
- 앱 크래시 감소
- 메모리 워닝 최소화
- 더 나은 사용자 경험 제공

**다루는 주제:**
- 강한 순환 참조 방지
- weak/unowned 올바른 사용
- 클로저 캡처 리스트

### 2. 성능 최적화 (CRITICAL)

올바른 데이터 구조와 타입 선택은 앱 성능에 직접적인 영향을 미칩니다.

**다루는 주제:**
- Copy-on-Write 최적화
- 값 타입 vs 참조 타입 선택
- Protocol witness table 최적화
- 컬렉션 성능 최적화

### 3. 동시성 (HIGH)

Swift Concurrency를 올바르게 사용하면 데이터 레이스를 방지하고 병렬 처리 성능을 향상시킬 수 있습니다.

**다루는 주제:**
- async/await 베스트 프랙티스
- Actor를 사용한 동시성 관리
- TaskGroup 활용
- Sendable 프로토콜

### 4. 타입 안전성 (MEDIUM-HIGH)

Swift의 강력한 타입 시스템을 활용하여 런타임 에러를 컴파일 타임에 잡아냅니다.

**다루는 주제:**
- 옵셔널 안전한 처리
- Generic 제약 조건
- 타입 추론 vs 명시적 타입

### 5. 코드 품질 (MEDIUM)

유지보수 가능하고 확장 가능한 코드 작성 방법입니다.

**다루는 주제:**
- Protocol-Oriented Programming
- SOLID 원칙
- Swift 네이밍 컨벤션

### 6. SwiftUI 최적화 (MEDIUM)

SwiftUI 앱의 성능과 반응성을 향상시킵니다.

**다루는 주제:**
- View identity 관리
- State 관리 (@State, @Binding, @ObservedObject)
- ViewBuilder 최적화

### 7. 에러 처리 (LOW-MEDIUM)

명확하고 예측 가능한 에러 처리 패턴입니다.

**다루는 주제:**
- Result 타입 활용
- throws vs Result 선택
- 에러 전파

### 8. 고급 패턴 (LOW)

특정 상황에서 유용한 고급 Swift 기능입니다.

**다루는 주제:**
- Property Wrapper
- Result Builder
- Opaque Type

## 사용 예제

### 메모리 누수 확인
```
이 ViewController에서 메모리 누수가 있는지 확인해줘
```

### 성능 최적화
```
이 struct가 값 타입으로 적합한지 리뷰해줘
```

### SwiftUI 최적화
```
이 SwiftUI 뷰가 불필요하게 재렌더링되지 않도록 최적화해줘
```

## 기여하기

새로운 규칙을 추가하려면:
1. `rules/_template.md`를 복사
2. 적절한 접두사와 파일명 사용 (예: `arc-new-rule.md`)
3. YAML frontmatter와 예제 코드 작성
4. Pull Request 생성

## 라이선스

MIT
