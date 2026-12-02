# 기능 명세서 (Specifications)

구현할 기능의 요구사항, 도메인 비즈니스 규칙, API 명세를 통합 관리하는 디렉토리.

> 기존 `docs/api/`(API 문서)와 `docs/domain/`(도메인 규칙)을 `docs/spec/`으로 통합하였다.

## 문서 목록

### 전체 API 명세

| 문서 | 설명 |
|------|------|
| [API_SPECIFICATION.md](API_SPECIFICATION.md) | 전체 API 명세서 (엔드포인트, 요청/응답, 데이터 구조, 호출 흐름) |

### 도메인 비즈니스 규칙 (`domain/`)

| 문서 | 설명 |
|------|------|
| [domain/auth.md](domain/auth.md) | 인증 (OAuth2, JWT, 회원 정보) |
| [domain/trip.md](domain/trip.md) | 여행 (여행방, 멤버, 예산, 일정) |
| [domain/group-account.md](domain/group-account.md) | 모임통장 (경비 장부, 입출금, 잔액) |
| [domain/expense.md](domain/expense.md) | 지출 기록 (등록, 분할, 카테고리) |
| [domain/settlement.md](domain/settlement.md) | 정산 (계산, 이체, 완료 처리) |
| [domain/memory.md](domain/memory.md) | 추억 기록 (사진, 메모, 타임라인) |
| [domain/route.md](domain/route.md) | 여행 경로 (경로 계산, 최적화, AI 추천) |
| [domain/notification.md](domain/notification.md) | 알림 (유형별 알림, 환율 알림) |

### 기능별 명세서

새 기능 구현 시 `/spec` 커맨드로 생성한다.

## 파일 네이밍

```
{기능코드}-{기능명}.md        # 기능별 명세서
domain/{도메인명}.md         # 도메인 비즈니스 규칙
API_SPECIFICATION.md        # 전체 API 명세
```

예: `AUTH-01-회원가입.md`, `TRIP-01-여행방-생성.md`

## 기능별 명세서 템플릿

```markdown
# {기능명}

- **코드**: {기능코드}
- **상태**: 작성중 | 승인 | 구현완료
- **작성일**: YYYY-MM-DD

## 개요

기능에 대한 간단한 설명

## 수용 기준 (Acceptance Criteria)

- AC-1: {사용자가 ~하면 ~해야 한다}
- AC-2: {사용자가 ~하면 ~해야 한다}

## 비즈니스 규칙

- R-1: {항상 참이어야 하는 규칙}
- R-2: {항상 참이어야 하는 규칙}

## 예외 케이스

- {예외 상황 1}: {대응 방법}
- {예외 상황 2}: {대응 방법}

## API 엔드포인트

| Method | URI | 설명 |
|--------|-----|------|
| POST | /api/v2/{리소스} | {설명} |
```

## 원칙

- 구현 전에 명세를 먼저 작성한다
- AC와 R에는 고유 ID를 부여한다 (테스트에서 추적 가능하도록)
- 명세가 승인된 후에 구현을 시작한다
