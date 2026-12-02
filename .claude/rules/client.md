---
paths:
  - "src/**/client/**"
---

# 외부 API 클라이언트 작성 규칙

- 외부 API 호출은 인터페이스로 추상화한다
- `@Profile("prod")` / `@Profile("local")`로 실제/Mock 구현체를 분리한다
- Mock 구현체는 고정 값을 반환하고, 에러 시나리오 재현을 지원한다

참조: `docs/rules/convention.md`, `docs/decisions/0006-외부API-Mock-프로필.md`
