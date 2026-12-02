---
paths:
  - "src/**/domain/auth/**"
---

# auth 도메인 규칙

- OAuth2 소셜 로그인 전용 (kakao, google, naver). 자체 비밀번호 인증 없음
- JWT: accessToken + refreshToken 쌍 발급
- 수정 가능 필드: nickname만
- 개인정보 마스킹 필수 (결정 0007)

참조: `docs/spec/domain/auth.md`, `docs/decisions/0007-AI-개인정보-마스킹.md`
