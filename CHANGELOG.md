# Changelog

Swift Agent Skills의 모든 주요 변경사항이 이 파일에 문서화됩니다.

형식은 [Keep a Changelog](https://keepachangelog.com/ko/1.0.0/)를 따르며,
이 프로젝트는 [Semantic Versioning](https://semver.org/lang/ko/)을 준수합니다.

## [Unreleased]

## [1.1.0] - TBD

### Added
- GitHub 이슈 및 PR 템플릿으로 기여자 경험 개선
  - Bug Report 템플릿 (.github/ISSUE_TEMPLATE/bug_report.md)
  - Feature Request 템플릿 (.github/ISSUE_TEMPLATE/feature_request.md)
  - Pull Request 템플릿 (.github/PULL_REQUEST_TEMPLATE.md)
- VERSION 파일을 통한 중앙화된 버전 관리
- bump-version.sh 스크립트로 자동 버전 업데이트
- Release 자동화 워크플로우 (.github/workflows/release.yml)
  - 태그 푸시 시 자동으로 GitHub Release 생성
  - CHANGELOG에서 릴리스 노트 자동 추출
  - 스킬 ZIP 파일 자동 업로드

### Added (v1.0.0에서 추가된 항목)
- 9개 새로운 규칙 추가로 프로젝트 완성 (17개 → 26개 규칙)
- **Error Handling** 카테고리 (3개 규칙):
  - error-result-vs-throws: Result 타입 vs throws 선택
  - error-custom-errors: 커스텀 에러 타입 설계
  - error-error-propagation: 에러 전파 패턴
- **Code Quality** 카테고리 (3개 규칙):
  - quality-protocol-oriented: Protocol-Oriented Programming
  - quality-solid-principles: SOLID 원칙 적용
  - quality-naming-conventions: Swift 네이밍 컨벤션
- **Advanced Patterns** 카테고리 (3개 규칙):
  - advanced-property-wrappers: Property Wrapper 활용
  - advanced-result-builders: Result Builder 패턴
  - advanced-opaque-types: Opaque Type 사용

### Changed
- SKILL.md를 영문으로 변환하여 에이전트 토큰 효율성 향상 및 국제 사용 가능
- 17개 규칙 파일 모두 영문으로 변환 (한글 → 영문)
  - arc-* (3개): Memory Management & ARC rules
  - perf-* (4개): Performance Optimization rules
  - concurrency-* (4개): Concurrency rules
  - swiftui-* (3개): SwiftUI Optimization rules
  - type-* (3개): Type Safety rules

### Improved
- install.sh: 디렉토리 생성 및 파일 복사 시 권한 체크 추가
- install.sh: 실패 시 명확한 에러 메시지 출력
- validate-skills.sh: skills 디렉토리 미존재 시 상세한 가이드 제공
- validate-skills.sh: 디렉토리 읽기 권한 체크 추가
- README.md: 카테고리 목록을 실제 구현된 5개로 정정
- CONTRIBUTING.md: 규칙 작성 언어 가이드를 영문으로 업데이트
- _template.md: 영문 템플릿으로 변환

### Fixed
- README.md에 명시된 규칙 개수 정정 (25개 이상 → 17개)
- 카테고리 개수 정정 (8개 → 5개 실제 구현)
- SKILL.md 카테고리 목록을 실제 구현된 5개로 수정
- .gitignore에 .claude/ 디렉토리 추가하여 로컬 설정 파일 보호

### Planned
- `swift-testing` 스킬 - XCTest 및 Swift Testing 베스트 프랙티스
- `swift-package-manager` 스킬 - SPM 패키지 관리 가이드
- `ios-app-architecture` 스킬 - MVVM, TCA 등 아키텍처 패턴
- Xcode 통합 가이드
- 더 많은 실전 예제

## [1.0.0] - 2026-01-21

### Added
- 첫 번째 공식 릴리스! 🎉
- **swift-best-practices** 스킬 완성
  - 메모리 관리 및 ARC (3개 규칙)
  - 성능 최적화 (4개 규칙)
  - 동시성 (4개 규칙)
  - 타입 안전성 (3개 규칙)
  - SwiftUI 최적화 (3개 규칙)
- 완전한 문서화
  - README.md
  - CONTRIBUTING.md
  - LICENSE (MIT)
- 자동화 스크립트
  - install.sh
  - validate-skills.sh
  - package-skills.sh
- CI/CD 파이프라인
  - GitHub Actions workflow
  - 자동 검증

### 스킬 내용 통계
- **총 규칙**: 17개
- **코드 예제**: 100+ 개
- **총 줄 수**: 약 4,000줄
- **다루는 주제**: 
  - 강한 순환 참조 방지
  - Copy-on-Write 최적화
  - async/await 베스트 프랙티스
  - Actor를 사용한 동시성
  - SwiftUI State 관리
  - 그 외 12개 주제

### 지원 환경
- Swift 5.9+
- iOS 15+ / macOS 12+ / watchOS 8+ / tvOS 15+
- Xcode 14.0+

## [0.9.0] - 2026-01-21 (Beta)

### Added
- 베타 버전 공개
- 핵심 규칙 13개
- 기본 문서화

### Changed
- 규칙 형식 개선
- 예제 코드 추가

## [0.5.0] - 2026-01-21 (Alpha)

### Added
- 프로젝트 초기 구조
- SKILL.md 형식 정의
- 첫 번째 규칙 작성

---

## 버전 관리 규칙

- **Major (X.0.0)**: 호환성이 깨지는 변경
- **Minor (0.X.0)**: 새로운 기능 추가 (하위 호환)
- **Patch (0.0.X)**: 버그 수정 및 개선

## 기여 방법

변경사항을 제안하려면:
1. Fork this repository
2. Create your feature branch
3. Update CHANGELOG.md (Unreleased 섹션에)
4. Commit your changes
5. Push to the branch
6. Create a Pull Request

[CONTRIBUTING.md](CONTRIBUTING.md)에서 자세한 가이드를 확인하세요.
