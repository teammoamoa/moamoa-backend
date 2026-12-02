---
paths:
  - "src/**/service/**"
---

# Service 작성 규칙

- `@Transactional(readOnly = true)`를 클래스 레벨에 선언하고, 쓰기 메서드에만 `@Transactional` 선언
- 예외는 커스텀 예외 클래스 사용
- 도메인 간 부수 효과는 Spring Event로 발행한다 (직접 호출 금지)

참조: `docs/rules/convention.md`, `docs/decisions/0004-스프링-이벤트-도메인-통신.md`
