---
paths:
  - "src/**/domain/trip/**"
---

# trip 도메인 규칙

- 여행 생성자는 자동으로 LEADER 역할 지정
- 생성 시 `TripCreatedEvent` 발행 (모임통장 자동 생성 트리거)
- 여행 상태는 날짜 기반 자동 결정: UPCOMING / ONGOING / COMPLETED

참조: `docs/spec/domain/trip.md`, `docs/decisions/0004-스프링-이벤트-도메인-통신.md`
