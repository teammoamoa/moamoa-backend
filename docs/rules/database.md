# 데이터베이스 & Flyway 규칙

## 환경별 설정

| 환경 | ddl-auto | Flyway | SQL 로깅 |
|------|----------|--------|----------|
| 로컬 | `update` | 비활성화 | 활성화 |
| 운영 | `validate` | 활성화 | 비활성화 |

## Flyway 마이그레이션

- 파일 위치: `src/main/resources/db/migration/`
- 파일 네이밍: `V{버전}__{설명}.sql` (예: `V1__create_user_table.sql`)
- 테이블명: snake_case, 복수형 (예: `users`, `user_groups`)
- 컬럼명: snake_case (예: `created_at`, `user_name`)
- `NOT NULL` 제약 적극 사용
- `created_at`, `updated_at` 컬럼 반드시 포함
- 외래키에 적절한 인덱스 추가

## 데이터 불변성 원칙

> 참고: 토스페이먼츠 결제 원장 현대화 — INSERT-only 원칙

금융 성격의 데이터는 **INSERT-only**를 원칙으로 한다. UPDATE 대신 새 레코드를 삽입하여 히스토리를 보존한다.

| 테이블 | 정책 | 이유 |
|--------|------|------|
| `contribution` (입금 기록) | INSERT-only | 입금 취소 시 별도 취소 레코드 삽입 |
| `withdrawal` (출금 기록) | INSERT-only | 출금 취소 시 별도 취소 레코드 삽입 |
| `expense` / `expense_split` | INSERT-only 권장 | 수정 시 기존 soft delete + 새 레코드 삽입 고려 |
| `settlement_transfer` | 상태만 UPDATE 허용 | `PENDING` → `PAID` 상태 전이만 허용 |
| `notification` | 읽음만 UPDATE 허용 | `is_read` 플래그만 변경 |

## 파생 값 원칙

> 결정 근거: `docs/decisions/0003-모임통장-잔액-파생값.md`

집계 값은 DB 컬럼으로 저장하지 않고, 원본 데이터에서 계산한다.

| 파생 값 | 계산 방식 |
|---------|-----------|
| 모임통장 잔액 | `SUM(contribution.amount)` - `SUM(withdrawal.amount)` |
| 대시보드 지출 합계 | `SUM(expense.amount)` where trip_id = ? |
| 멤버별 납입 합계 | `SUM(contribution.amount)` where member_id = ? |

## 캐싱 전략

> 참고: 토스 라이브 쇼핑 트래픽 처리 — 보편적 데이터는 로컬 캐시

| 데이터 | 캐시 | TTL | 이유 |
|--------|------|-----|------|
| 환율 정보 | Redis | 1시간 | 외부 API 호출 비용 절감 |
| AI 예산 추천 결과 | Redis | 7일 | LLM 호출 비용 절감 |
| 여행 메타데이터 | 로컬 캐시 (Caffeine) | 5분 | 빈번한 조회, 변경 적음 |