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
- 세션이 끝나면 `docs/journal/`에 대화 기록을 남긴다 (`/journal`)

## 하네스 구성요소

### 슬래시 커맨드

| 커맨드 | 기능 |
|--------|------|
| `/commit` | 변경사항 분석 → 커밋 메시지 작성 → 확인 후 커밋 |
| `/issue` | GitHub 이슈 생성 |
| `/pr` | Pull Request 생성 |
| `/review` | 코드 리뷰 → `docs/review/`에 리포트 |
| `/decide` | 결정 기록 → `docs/decisions/` |
| `/journal` | AI 대화 기록 → `docs/journal/` |

### Hooks (자동 품질 게이트)

`.claude/hooks/` — env 차단, entity 검증, 패키지 구조, 비밀 파일, push 차단, 문서 알림

### 문서 구조

```
docs/
├── rules/        ← 프로젝트 규칙 (아키텍처, 컨벤션, Git, DB)
├── decisions/    ← 결정 기록
├── journal/      ← AI 대화 기록
├── plan/         ← 작업 계획서
├── review/       ← 리뷰 리포트
├── spec/         ← 기능 명세서
├── domain/       ← 도메인 비즈니스 규칙
└── api/          ← API 문서
```
