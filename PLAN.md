# Swift Agent Skills 프로젝트 계획

## 목표
vercel-labs/agent-skills를 참고하여 Swift 언어에 특화된 agent-skills 저장소를 구축한다.

## 현재 상태
- [x] vercel-labs/agent-skills 저장소 분석 완료
- [x] 저장소 구조 파악 완료
- [x] Swift용 저장소 구조 설계
- [x] 기본 파일 생성
- [x] Swift 베스트 프랙티스 스킬 작성 (26개 규칙 완성)
- [x] 모든 규칙 영문 변환 완료
- [x] 문서 정확성 개선 완료
- [ ] 추가 스킬 작성 (swiftui-design-patterns, swift-testing 등)
- [x] 테스트 및 검증 스크립트 완성

## vercel-labs/agent-skills 분석 결과

### 저장소 구조
```
vercel-labs/agent-skills/
├── README.md                          # 메인 문서
├── skills/                            # 스킬 디렉토리
│   ├── react-best-practices/         # React 베스트 프랙티스
│   │   ├── SKILL.md                  # 스킬 메타데이터 및 개요
│   │   ├── AGENTS.md                 # 에이전트용 컴파일된 문서
│   │   ├── metadata.json             # 문서 메타데이터
│   │   ├── README.md                 # 스킬 설명
│   │   └── rules/                    # 개별 규칙 파일들
│   │       ├── _sections.md          # 섹션 정의
│   │       ├── _template.md          # 규칙 템플릿
│   │       ├── async-api-routes.md   # 개별 규칙
│   │       └── ...
│   ├── web-design-guidelines/        # 웹 디자인 가이드라인
│   └── vercel-deploy-claimable/      # Vercel 배포 스킬
└── packages/                          # 빌드 도구
    └── react-best-practices-build/   # 빌드 시스템
        └── src/
            ├── build.ts
            ├── parser.ts
            ├── validate.ts
            └── ...
```

### 핵심 개념
1. **SKILL.md**: YAML frontmatter + 마크다운으로 스킬 정의
   - name, description, metadata (author, version, argument-hint)
   - 언제 적용할지 (When to Apply)
   - 규칙 카테고리와 우선순위

2. **rules/**: 모듈화된 개별 규칙 파일
   - YAML frontmatter: title, impact, impactDescription, tags
   - 마크다운 본문: 설명, 잘못된 예시, 올바른 예시

3. **_sections.md**: 섹션 정의 및 순서, 임팩트 레벨, 설명

4. **빌드 시스템**: 개별 규칙을 AGENTS.md로 컴파일

## Swift Agent Skills 설계

### 1단계: 기본 구조 생성 ✅ 완료
- [x] README.md 작성
- [x] 기본 디렉토리 구조 생성
- [x] .gitignore 작성

### 2단계: swift-best-practices 스킬 작성 ✅ 완료
- [x] skills/swift-best-practices/ 디렉토리 생성
- [x] SKILL.md 작성
- [x] rules/_sections.md 작성
- [x] rules/_template.md 작성 (영문)
- [x] 개별 규칙 작성 (우선순위별)
  - [x] 메모리 관리 및 ARC (3개 규칙)
  - [x] 성능 최적화 (4개 규칙)
  - [x] 동시성 (4개 규칙)
  - [x] 타입 안전성 (3개 규칙)
  - [x] 코드 품질 (3개 규칙)
  - [x] SwiftUI 최적화 (3개 규칙)
  - [x] 에러 처리 (3개 규칙)
  - [x] 고급 패턴 (3개 규칙)
  - **총 26개 규칙 완성**

#### 규칙 카테고리 (초안)
1. **메모리 관리 및 ARC (CRITICAL)**
   - 강한 순환 참조 방지
   - weak/unowned 올바른 사용
   - 클로저 캡처 리스트
   
2. **성능 최적화 (CRITICAL)**
   - Copy-on-Write 최적화
   - 값 타입 vs 참조 타입 선택
   - Protocol witness table 최적화
   
3. **동시성 (HIGH)**
   - Swift Concurrency (async/await) 베스트 프랙티스
   - Actor 사용
   - 데이터 레이스 방지
   
4. **타입 안전성 (MEDIUM-HIGH)**
   - 옵셔널 처리
   - 타입 추론과 명시적 타입
   - Generic 활용
   
5. **코드 품질 (MEDIUM)**
   - Protocol-Oriented Programming
   - SOLID 원칙
   - 네이밍 컨벤션

6. **SwiftUI 최적화 (MEDIUM)**
   - View 재렌더링 최소화
   - @State, @Binding, @ObservedObject 올바른 사용
   - ViewBuilder 최적화

7. **에러 처리 (LOW-MEDIUM)**
   - Result 타입 활용
   - throws vs Result
   - 에러 전파

8. **고급 패턴 (LOW)**
   - Property Wrapper
   - Result Builder
   - Opaque Type

### 3단계: 추가 스킬 작성 ⏳ 미완료
- [ ] swiftui-design-patterns (SwiftUI 디자인 패턴)
- [ ] ios-app-architecture (iOS 앱 아키텍처)
- [ ] swift-package-manager (SPM 베스트 프랙티스)
- [ ] swift-testing (XCTest 및 Swift Testing)

**상태**: 계획됨 - 향후 추가 예정

### 4단계: 문서화 및 예제 ✅ 완료
- [x] swift-best-practices README.md 작성
- [x] 메인 README.md 작성
- [x] CONTRIBUTING.md 작성
- [x] AGENTS.md 작성 (에이전트 통합 가이드)
- [x] getting-started.md 작성
- [x] 사용 예제 추가 (examples/TodoApp)
- [x] 설치 방법 문서화 (install.sh 스크립트)

### 5단계: 테스트 및 검증 ✅ 완료
- [x] 각 규칙에 대한 예제 코드 검증 (26개 규칙 모두)
- [x] validate-skills.sh 스크립트 작성
- [x] CI/CD 파이프라인 구축 (.github/workflows/validate.yml)
- [x] 문서 검토 및 수정
- [x] 코드 문법 오류 수정
- [x] YAML frontmatter 검증

## 작업 우선순위
1. 기본 구조 및 README.md 생성
2. swift-best-practices 스킬의 핵심 규칙 작성 (CRITICAL & HIGH 우선순위)
3. 추가 규칙 작성 (MEDIUM 이하)
4. 추가 스킬 작성
5. 문서화 및 테스트

## 참고사항
- ~~모든 문서는 한국어로 작성~~ → **에이전트용 파일은 영문 작성** (사용자 문서는 한국어)
- Swift 5.9+ 최신 문법 기준
- iOS 15+ / macOS 12+ 타겟
- Swift Concurrency (async/await) 중심
- SwiftUI 우선, UIKit은 필요시 포함

## 추가 완료 항목 (Quick Wins)
- [x] GitHub 이슈/PR 템플릿 작성
- [x] VERSION 파일 및 bump-version.sh 스크립트
- [x] Release 자동화 워크플로우 (.github/workflows/release.yml)
- [x] 모든 규칙 영문 변환 (토큰 효율성 향상)
- [x] 스크립트 에러 처리 개선

## 완료율
- **swift-best-practices 스킬**: 100% (26개 규칙)
- **문서화**: 100%
- **자동화**: 100%
- **검증**: 100%
- **추가 스킬**: 0% (향후 계획)

**전체 완료율**: 핵심 기능 100% / 확장 기능 0%
