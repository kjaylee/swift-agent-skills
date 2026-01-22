# Contributing to Swift Agent Skills

Swift Agent Skills에 기여해 주셔서 감사합니다! 🎉

## 📋 기여 가이드라인

### 새로운 스킬 생성하기

1. **형식 준수**:
   - YAML frontmatter 사용
   - name과 description 필수 포함
   - SKILL.md는 5000 단어 이내
   - 영어로 작성 (에이전트 토큰 효율성 및 국제 호환성)
   - description은 한국어 유지 가능 (트리거용)

2. **디렉토리 구조**:
   ```
   skill-name/
   ├── SKILL.md              # 스킬 정의
   ├── README.md             # 스킬 설명
   ├── rules/                # 개별 규칙 (선택)
   │   ├── _sections.md
   │   ├── _template.md
   │   └── rule-*.md
   ├── scripts/              # 자동화 스크립트 (선택)
   └── references/           # 참고 문서 (선택)
   ```

3. **네이밍 규칙**:
   - kebab-case 사용: `swift-testing`
   - 명확하고 구체적으로: `swiftui-patterns` (단순히 `ui`가 아님)
   - 영어 사용 (호환성)

4. **Description 작성**:
   - 스킬이 무엇을 하는지 명확히 설명
   - 트리거 문구 포함 ("Review Swift code", "Optimize performance" 등)
   - 1024자 이내

### 규칙 작성 가이드

#### YAML Frontmatter
```yaml
---
title: Rule Title (in English)
impact: CRITICAL | HIGH | MEDIUM-HIGH | MEDIUM | LOW-MEDIUM | LOW
impactDescription: Expected improvement (e.g., Prevent memory leaks, 2-5× performance boost)
tags: tag1, tag2, tag3
---
```

#### 본문 구조
```markdown
## Rule Title

Brief description of the rule (1-2 sentences in English)

**Bad Example:**

```swift
// ❌ Bad code
class Example {
    // Problematic implementation
}
```

**Good Example:**

```swift
// ✅ Good code
class Example {
    // Correct implementation
}
```

**Additional Explanation:**
- Why this rule is important
- When to apply it
- Cautions and considerations

**References:**
- Official documentation links
```

### 코드 스타일

- Swift API Design Guidelines 준수
- 실용적인 예제 사용
- ✅와 ❌로 비교 표시
- Impact 레벨 명확히 표시
- 최신 Swift 문법 사용 (5.9+)

### 테스트

PR 제출 전 검증 실행:
```bash
./scripts/validate-skills.sh
```

### Pull Request 프로세스

1. 저장소 Fork
2. Feature 브랜치 생성 (`git checkout -b feature/amazing-skill`)
3. 스킬 추가 및 작성
4. 필요시 README.md 업데이트
5. 검증 테스트 실행
6. 명확한 설명과 함께 PR 제출

#### PR 체크리스트

- [ ] SKILL.md에 올바른 frontmatter 포함
- [ ] 실제 작동하는 코드 예제
- [ ] 잘못된/올바른 예시 모두 포함
- [ ] 공식 문서 참고 자료 링크
- [ ] 검증 스크립트 통과
- [ ] 타이포 및 문법 확인

## 🎯 스킬 품질 기준

### 정확성
- Apple 공식 문서 기반
- WWDC 세션 참고
- 실제 프로덕션 코드에서 검증된 패턴

### 실용성
- 실제 프로젝트에서 발생하는 문제 다룸
- 바로 적용 가능한 예제
- 구체적인 시나리오 제공

### 명확성
- 이해하기 쉬운 설명
- 명확한 예제 코드
- 적절한 주석

### 완성도
- 모든 엣지 케이스 고려
- 주의사항 명시
- 관련 참고 자료 제공

## 📝 커밋 메시지 규칙

```
<type>(<scope>): <subject>

<body>

<footer>
```

**Type:**
- `feat`: 새로운 기능/스킬
- `fix`: 버그 수정
- `docs`: 문서 변경
- `style`: 코드 포맷팅
- `refactor`: 코드 리팩토링
- `test`: 테스트 추가
- `chore`: 빌드/설정 변경

**예시:**
```
feat(swift-testing): Add unit testing best practices

- Add XCTest patterns
- Include async testing examples
- Add UI testing guidelines

Closes #42
```

## 🐛 버그 리포트

버그를 발견하셨나요? Issue를 열어주세요:

1. **명확한 제목**: "Wrong example in arc-weak-unowned.md"
2. **재현 방법**: 단계별 설명
3. **예상 동작**: 어떻게 작동해야 하는지
4. **실제 동작**: 현재 어떻게 작동하는지
5. **환경**: Swift 버전, Xcode 버전 등

## 💡 기능 제안

새로운 스킬이나 개선사항을 제안하고 싶으신가요?

1. 먼저 기존 Issue 검색
2. Discussion에서 아이디어 공유
3. 커뮤니티 피드백 수렴
4. Issue 생성 및 구현 계획 작성

## 📞 질문하기

궁금한 점이 있으신가요?

- **일반 질문**: GitHub Discussions 사용
- **버그 리포트**: GitHub Issues 사용
- **보안 이슈**: 비공개로 메일 전송

## 🙏 행동 강령

모든 기여자는 존중받아야 합니다:
- 서로 존중하고 배려하기
- 건설적인 피드백 제공
- 다양한 관점 환영
- 포용적인 언어 사용

## 📜 라이선스

기여하신 코드는 MIT 라이선스 하에 배포됩니다.

---

**감사합니다!** 여러분의 기여가 Swift 커뮤니티를 더 나은 곳으로 만듭니다. 🚀
