---
paths:
  - "src/**/domain/route/**"
---

# route(경로) 도메인 규칙

- 외부 지도 API 호출 필요 (인터페이스 추상화 + Mock 프로필)
- AI 경유지 추천은 global/ai/ 모듈 활용 (결정 0005: 규칙 우선, LLM 폴백)

참조: `docs/spec/domain/route.md`, `docs/decisions/0005-AI-2단계-처리.md`, `docs/decisions/0006-외부API-Mock-프로필.md`
