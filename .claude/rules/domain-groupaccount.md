---
paths:
  - "src/**/domain/groupaccount/**"
---

# groupaccount(모임통장) 도메인 규칙

- 잔액은 파생 값이다. DB 컬럼에 저장하지 않고, contribution - withdrawal로 계산 (결정 0003)
- contribution, withdrawal 테이블은 INSERT-only
- 여행 생성 시 TripCreatedEvent로 자동 생성

참조: `docs/spec/domain/group-account.md`, `docs/decisions/0003-모임통장-잔액-파생값.md`
