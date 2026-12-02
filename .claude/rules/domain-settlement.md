---
paths:
  - "src/**/domain/settlement/**"
---

# settlement(정산) 도메인 규칙

- 최소 이체 횟수 알고리즘으로 정산 계산
- settlement_transfer는 상태(status) UPDATE만 허용. 금액 등 다른 필드 수정 금지

참조: `docs/spec/domain/settlement.md`
