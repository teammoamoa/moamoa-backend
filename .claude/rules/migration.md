---
paths:
  - "src/main/resources/db/migration/**"
---

# DB 마이그레이션 규칙

- 파일 네이밍: `V{버전}__{설명}.sql` (예: `V1__create_user_table.sql`)
- 테이블명: snake_case 복수형 (`users`, `user_groups`)
- 컬럼명: snake_case (`created_at`, `user_name`)
- `NOT NULL` 제약 적극 사용
- `created_at`, `updated_at` 컬럼 반드시 포함
- 외래키에 적절한 인덱스 추가
- 한 번 적용된 마이그레이션 파일은 절대 수정 금지

참조: `docs/rules/database.md`
