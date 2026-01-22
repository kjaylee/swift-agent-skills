# Swift Agent Skills

Swift 언어에 특화된 AI 코딩 에이전트용 스킬 모음입니다. 스킬은 에이전트 기능을 확장하는 패키지화된 지침과 스크립트입니다.

[Agent Skills](https://agentskills.io/) 형식을 따릅니다.

## 포함된 스킬

### swift-best-practices

Swift 및 SwiftUI 성능 최적화 가이드라인입니다. 8개 카테고리에 걸쳐 26개의 규칙을 포함하며, 영향도에 따라 우선순위가 지정되어 자동 리팩토링과 코드 생성을 안내합니다.

**사용 시기:**
- 새로운 Swift 코드나 SwiftUI 뷰 작성 시
- 데이터 페칭 구현 시 (클라이언트 또는 서버 측)
- 성능 이슈 코드 리뷰 시
- 기존 Swift/SwiftUI 코드 리팩토링 시
- 메모리 사용량 또는 앱 성능 최적화 시

**다루는 카테고리:**
- 메모리 관리 및 ARC (CRITICAL) - 3개 규칙
- 성능 최적화 (CRITICAL) - 4개 규칙
- 동시성 (HIGH) - 4개 규칙
- 타입 안전성 (MEDIUM-HIGH) - 3개 규칙
- SwiftUI 최적화 (MEDIUM) - 3개 규칙
- 코드 품질 (MEDIUM) - 3개 규칙
- 에러 처리 (LOW-MEDIUM) - 3개 규칙
- 고급 패턴 (LOW) - 3개 규칙

## 설치

이 저장소를 에이전트의 스킬 디렉토리에 복사합니다:

```bash
# 에이전트 스킬 디렉토리로 이동 (환경에 따라 다를 수 있음)
cd ~/.agent/skills

# 이 저장소 클론
git clone https://github.com/kjaylee/swift-agent-skills.git
```

또는 Agent Skills CLI를 사용하는 경우:

```bash
npx add-skill kjaylee/swift-agent-skills
```

## 사용법

스킬은 설치되면 자동으로 사용 가능합니다. 에이전트가 관련 작업을 감지하면 자동으로 사용합니다.

**예시:**
```
이 Swift 컴포넌트의 성능 이슈를 리뷰해줘
```
```
이 SwiftUI 뷰를 최적화해줘
```
```
메모리 누수가 있는지 확인해줘
```

## 스킬 구조

각 스킬은 다음을 포함합니다:
- `SKILL.md` - 에이전트용 지침
- `README.md` - 스킬 설명 및 가이드
- `rules/` - 개별 규칙 파일들 (선택사항)
- `scripts/` - 자동화를 위한 헬퍼 스크립트 (선택사항)

## 기여하기

새로운 규칙을 추가하려면 `skills/swift-best-practices/rules/_template.md`를 참고하세요.

## 라이선스

MIT
