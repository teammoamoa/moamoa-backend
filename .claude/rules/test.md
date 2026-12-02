---
paths:
  - "src/test/**"
---

# 테스트 작성 규칙

- 테스트 클래스명: `{대상클래스}Test`
- 테스트 메서드명: `메서드명_조건_기대결과` 패턴 (한글 사용 가능)
- Controller 테스트: `MockMvcBuilders.standaloneSetup()` (DB 의존 없이 단위 테스트)
- Service 테스트: `@ExtendWith(MockitoExtension.class)` 단위 테스트
- Repository 테스트: `@DataJpaTest`

> Spring Boot 4.2에서 `@WebMvcTest`는 `org.springframework.boot.webmvc.test.autoconfigure` 패키지로 이동했다.

원본: `docs/rules/convention.md`
