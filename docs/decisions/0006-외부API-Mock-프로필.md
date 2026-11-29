# 외부 API Mock 프로필 설계

- **날짜**: 2026-11-30
- **상태**: 승인
- **결정자**: yezanee

## 맥락

토스 신용대출 Mock 서버 사례에서 "외부 제휴사 개발 서버의 불안정성"이 개발 효율과 출시 일정에
영향을 미치는 문제를 계층화된 Mock 서버로 해결했다.
모아모아도 환율 API, 지도 API, AI API, S3 등 다수의 외부 의존성이 있으므로 동일한 전략이 필요하다.

## 결정

Spring Profile 기반으로 외부 API 클라이언트를 Mock 구현체로 교체한다.

### 프로필 구성

| Profile | 외부 API | 용도 |
|---------|----------|------|
| `local` | 모두 Mock | 로컬 개발 (외부 의존 0) |
| `dev` | 선택적 Mock | 개발 서버 (AI만 실제 호출 등) |
| `prod` | 모두 실제 | 운영 |

### Mock 구현체 설계

```java
// 인터페이스 (도메인에서 사용)
public interface ExchangeRateClient {
    ExchangeRateInfo getRate(String currency);
}

// 실제 구현 (prod)
@Profile("prod")
@Component
public class ExternalExchangeRateClient implements ExchangeRateClient { ... }

// Mock 구현 (local)
@Profile("local")
@Component
public class MockExchangeRateClient implements ExchangeRateClient {
    public ExchangeRateInfo getRate(String currency) {
        return ExchangeRateInfo.of(currency, 9.12, -0.03); // 고정 값 반환
    }
}
```

### Mock 대상

| 외부 API | Mock 동작 |
|----------|-----------|
| 환율 API | 고정 환율 반환 (JPY=9.12, USD=1350.00 등) |
| 지도/경로 API (Kakao/Google) | 미리 정의된 경로 결과 반환 |
| AI API (Claude) | 미리 정의된 추천 결과 / 고정 응답 반환 |
| S3 | 로컬 파일시스템 저장 (`/tmp/moamoa/uploads/`) |

### 에러 시나리오 재현 (토스 패턴)

테스트에서 특정 에러를 재현할 수 있도록 Mock 구현체에 시나리오 헤더를 지원한다.

```java
// 테스트 코드에서
mockExchangeRateClient.setScenario("TIMEOUT");     // 타임아웃 시뮬레이션
mockExchangeRateClient.setScenario("RATE_LIMIT");   // Rate Limit 시뮬레이션
mockExchangeRateClient.setScenario("NORMAL");        // 정상 복귀
```

### 패키지 구조

```
domain/{도메인}/
├── client/
│   ├── ExchangeRateClient.java          ← 인터페이스
│   ├── ExternalExchangeRateClient.java  ← @Profile("prod")
│   └── MockExchangeRateClient.java      ← @Profile("local")
```

## 대안

- **WireMock 단독 사용**: 테스트 시에만 유용하고, 로컬 개발 환경에서의 편의성이 떨어진다.
- **별도 Mock 서버 프로세스**: 토스처럼 대규모 팀에서는 유효하지만, 모아모아 규모에서는 과도하다.

## 결과

- 로컬 개발 시 외부 API 없이도 전체 기능을 테스트할 수 있다
- 외부 API 장애가 개발 일정에 영향을 주지 않는다
- 에러 시나리오 재현으로 예외 처리 코드의 테스트가 용이해진다
- Profile만 변경하면 되므로 비즈니스 로직에 영향이 없다