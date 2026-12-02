# 모아모아 (Moamoa) — Claude Code 하네스

> 이 문서는 **목차이자 진입점**이다. 세부 규칙은 각 링크를 따라간다.
> AI가 반복적으로 틀리는 부분이 발견되면, 해당 규칙 파일에 항목을 추가한다.

## 프로젝트 개요

- **서비스**: 모아모아 — Spring Boot REST API 백엔드
- **기술 스택**: Java 17, Spring Boot 4.2, Spring Data JPA, Spring Security, Flyway, MySQL
- **빌드 도구**: Gradle 9.x
- **기본 패키지**: `com.moahub.moamoa`
- **API 베이스 경로**: `/api/v2`

## 빌드 & 실행

```bash
./gradlew build          # 빌드
./gradlew test           # 테스트
./gradlew bootRun        # 실행
./gradlew clean build    # 클린 빌드
```

## 규칙 (세부 내용은 각 파일 참조)

- [아키텍처 규칙](docs/rules/architecture.md) — 패키지 구조, 레이어 의존성
- [코딩 컨벤션](docs/rules/convention.md) — 네이밍, Entity/Controller/Service/테스트 작성법
- [Git 컨벤션](docs/rules/git.md) — 커밋 메시지, 브랜치 전략 (GitHub Flow)
- [DB & Flyway](docs/rules/database.md) — 환경별 설정, 마이그레이션 규칙

## 주의사항 (Global Layer — 최우선 규칙)

- `.env` 파일은 절대 커밋하지 않는다
- Entity에 `@Setter`를 사용하지 않는다
- Controller에서 Entity를 직접 반환하지 않는다
- 순환 참조가 발생하지 않도록 의존성 방향에 주의한다
- API 응답은 일관된 형식(공통 응답 래퍼)을 사용한다

## AI 행동 원칙

### 절대 하지 않는 것

- 제품/비즈니스 결정을 독단하지 않는다 — 선택지를 제시하고 사용자가 결정
- 승인되지 않은 정책을 구현하지 않는다 — `docs/decisions/`에 없으면 먼저 질문
- `.env`, 키 파일, 토큰이 포함된 파일을 커밋하지 않는다
- `main` 브랜치에 직접 push하지 않는다
- force push, reset --hard 등 파괴적 git 명령을 실행하지 않는다

### 반드시 하는 것

- 작업 전 이 문서와 `docs/decisions/`의 기존 결정 사항을 확인한다
- 결정이 필요하면 선택지를 제시하고 결정을 요청한다
- 결정이 내려지면 `docs/decisions/`에 기록한다 (`/decide`)
- PR을 생성한 직후 `docs/journal/`에 대화 기록을 남긴다 (`/journal`)

## 하네스 구성요소

### 슬래시 커맨드

#### 메인 흐름

```
[세션 시작: 훅이 단계, 이슈, 할 일 자동 주입]
        |
        v
     /spec ─────────────┐   새 기능의 AC, 규칙 정의 (버그, 리팩토링이면 생략)
        |               |
        v               ├──> /decide   선택지가 확정될 때마다 (전 구간 수시)
     /issue             |
        |               |   spec 승인 후 작업 범위 확정 (체크리스트 = 계획)
        v               |
     /branch {번호}     |   이슈 생성 직후
        |               |
        v               |
     /scaffold          |   새 도메인, 새 API일 때만 (기존 코드 수정이면 생략)
        |               |
        v               |
     구현               |   [훅] 경로 rules 로드, Entity/패키지 검사, Stop 시 문서 점검
        |               |
        v               |
     /test              |   Service, Entity 구현 후
        |               |
        v               |
     /review ───────────┼──> /rules    같은 지적이 반복되면 규칙으로 승격
        |               |
        v               |
     /commit            |   [훅] spec 문서 없으면 차단 ([skip-docs]로 예외)
        |               |
        └──> 구현으로 ──┘   체크리스트가 남았으면 반복
        |
        v
     /pr                    체크리스트 완료 시 (내부에서 문서 동기화 점검 포함)
        |
        v
     /journal               PR 직후 한 번 (같은 이슈면 기존 파일에 추가)
        |
        v
     다음 이슈 -> /spec 또는 /issue

/sync   main 머지 후, 오랜만에 열었을 때, 문서가 오래된 것 같을 때 (PR 직전엔 불필요)
```

#### 단축 흐름

- **버그 수정**: `/issue` -> `/branch` -> 수정 -> `/test` -> `/commit` -> `/pr` -> `/journal`
- **작은 수정**: `/branch` -> 수정 -> `/commit` -> `/pr`
- **문서/하네스 작업**: `/issue` -> `/branch` -> 작업 -> `/commit` -> `/pr` -> `/journal`

#### 커맨드 목록

| 커맨드 | 기능 |
|--------|------|
| `/spec` | 기능 명세서 작성 -> `docs/spec/` |
| `/issue` | GitHub 이슈 생성 (이슈 템플릿 기준) |
| `/branch` | 이슈 번호 기반 작업 브랜치 생성 |
| `/scaffold` | spec 기반 코드 스캐폴딩 (Entity/DTO/Service/Controller) |
| `/test` | spec의 AC/규칙 기반 테스트 코드 생성 |
| `/commit` | 변경사항 분석 -> 커밋 메시지 작성 -> 확인 후 커밋 |
| `/review` | 코드 리뷰 수행 -> `docs/review/`에 리포트 저장 |
| `/pr` | PR 생성 (PR 템플릿 기준) + 이슈 체크리스트 자동 체크 |

#### 보조 (언제든 호출 가능)

| 커맨드 | 기능 |
|--------|------|
| `/decide` | 결정 기록 -> `docs/decisions/` |
| `/journal` | AI 대화 기록 -> `docs/journal/` |
| `/rules` | 규칙 정리/갱신 -> `docs/rules/` |
| `/sync` | 코드-문서 동기화 점검 리포트 |

### Hooks (자동 품질 게이트 + 문서 동기화 + 커맨드 제안)

| 타이밍 | 훅 | 역할 |
|--------|-----|------|
| 세션 시작 | session-start.sh | 이슈 체크리스트, journal, 워크플로우 단계 주입 |
| 사용자 입력 시 | inject-domain-context.sh | 도메인 키워드 감지 -> 관련 spec/decision 주입 |
| Edit/Write 전 | guard-env.sh | .env 파일 수정 차단 |
| Bash 전 | guard-secret.sh | 민감 파일 스테이징/커밋 차단 |
| git commit 시 | .githooks/pre-commit | 민감 파일 차단 + 문서 동행 검사 |
| Edit/Write 후 | check-entity.sh | Entity @Setter 검증 |
| Edit/Write 후 | check-package-structure.sh | 패키지 구조 검증 |
| Bash 후 | suggest-commands.sh | 작업 맥락에 따라 커맨드 제안 (next-step.sh 연동) |
| 턴 종료 시 | check-docs-on-stop.sh | Java 소스 변경 시 문서 미수정 검사 |

> **헬퍼 스크립트** (훅이 아닌 내부 유틸리티):
> - `next-step.sh` - 워크플로우 단계 판단 (session-start.sh, suggest-commands.sh에서 호출)
> - `test-hooks.sh` - 훅 회귀 테스트 (`bash .claude/hooks/test-hooks.sh`로 실행)

> **주의**: `inject-domain-context.sh` 내부에 decision 번호(0002~0007)가 하드코딩되어 있다.
> 새 decision 추가/삭제 시 해당 훅도 함께 갱신해야 한다.

### 에이전트

| 에이전트 | 호출 커맨드 | 역할 |
|----------|-------------|------|
| `code-reviewer` | `/review` | 프로젝트 규칙 기준 코드 리뷰 (읽기 전용) |
| `doc-sync` | `/pr`, `/sync` | 코드-문서 불일치 탐지 (읽기 전용) |

### 문서 구조

```
docs/
├── rules/        <- 프로젝트 규칙 (아키텍처, 컨벤션, Git, DB)
├── decisions/    <- 결정 기록
├── journal/      <- AI 대화 기록
├── plan/         <- 작업 계획서 (레거시, 신규는 이슈 체크리스트)
├── review/       <- 리뷰 리포트
└── spec/         <- 기능 명세서 (도메인 규칙, API 명세 포함)
```
