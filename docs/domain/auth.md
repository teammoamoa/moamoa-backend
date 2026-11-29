# 인증 (Auth) 도메인 비즈니스 규칙

## 회원가입/로그인

- R-1: 소셜 로그인(OAuth2) 전용. 자체 이메일/비밀번호 회원가입은 지원하지 않는다.
- R-2: 최초 소셜 로그인 시 자동으로 회원가입 처리된다.
- R-3: 지원 소셜 프로바이더: `kakao`, `google`, `naver`
- R-4: 동일 이메일로 다른 프로바이더 로그인 시 처리 정책은 별도 결정 필요.

## 토큰

- R-5: JWT 기반 인증. accessToken + refreshToken 쌍으로 발급한다.
- R-6: accessToken 만료 시 refreshToken으로 재발급한다.
- R-7: 로그아웃 시 refreshToken을 무효화한다.

## 회원 정보

- R-8: 회원이 수정 가능한 필드: `nickname`
- R-9: `email`, `provider`는 소셜 로그인에서 받은 값으로 고정된다.
