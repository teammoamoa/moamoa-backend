# 아키텍처 규칙

## 레이어드 아키텍처

도메인별로 패키지를 나누고, 각 도메인 내에서 아래 레이어 구조를 따른다.

```
src/main/java/com/moahub/moamoa/
├── global/                     # 공통 모듈
│   ├── config/                 # 설정 클래스 (@Configuration)
│   ├── error/                  # 전역 예외 처리
│   │   ├── ErrorCode.java      # 에러 코드 enum
│   │   ├── ErrorResponse.java  # 에러 응답 DTO
│   │   └── GlobalExceptionHandler.java
│   ├── common/                 # 공통 유틸, BaseEntity 등
│   ├── event/                  # 도메인 이벤트 클래스
│   ├── ai/                     # AI 공통 모듈 (컨텍스트 빌더, 마스킹, 검증)
│   └── security/               # Security 설정
├── domain/
│   └── {도메인명}/              # ex) auth, trip, groupaccount, expense ...
│       ├── controller/         # @RestController — 요청/응답 처리만
│       ├── service/            # @Service — 비즈니스 로직
│       ├── repository/         # @Repository — 데이터 접근
│       ├── entity/             # @Entity — JPA 엔티티
│       ├── dto/                # 요청/응답 DTO
│       │   ├── request/
│       │   └── response/
│       ├── client/             # 외부 API 클라이언트 (인터페이스 + 구현체)
│       └── exception/          # 도메인 전용 예외
```

## 레이어 간 의존성 규칙

- Controller → Service → Repository 단방향 의존만 허용
- Controller에 비즈니스 로직을 넣지 않는다
- Service 간 순환 참조를 금지한다
- Entity를 Controller 응답으로 직접 노출하지 않는다 — 반드시 DTO로 변환

## 도메인 간 통신 규칙

> 결정 근거: `docs/decisions/0004-스프링-이벤트-도메인-통신.md`

- 도메인 간 **부수 효과**(알림, 대시보드 갱신 등)는 Spring Event로 처리한다
- 이벤트 클래스는 `global/event/`에 위치한다 (도메인 중립)
- 이벤트 구독은 `@TransactionalEventListener(phase = AFTER_COMMIT)`을 사용한다
- 이벤트 핸들러 실패가 원본 트랜잭션에 영향을 주지 않도록 한다
- 직접 조회가 더 명확한 경우(여행 조회 → 멤버 조회)는 이벤트를 사용하지 않는다

## 외부 API 연동 규칙

> 결정 근거: `docs/decisions/0006-외부API-Mock-프로필.md`

- 외부 API 호출은 반드시 **인터페이스**로 추상화한다
- `@Profile`로 환경별 구현체를 분리한다 (`prod` = 실제, `local` = Mock)
- 클라이언트 인터페이스와 구현체는 해당 도메인의 `client/` 패키지에 위치한다

```
domain/dashboard/client/
├── ExchangeRateClient.java          ← 인터페이스
├── ExternalExchangeRateClient.java  ← @Profile("prod")
└── MockExchangeRateClient.java      ← @Profile("local")
```

## 외부 API 장애 대응

> 참고: 토스증권 해외주식 서버 안정화, 토스 라이브 쇼핑 트래픽 처리

- 외부 API 호출에는 **타임아웃**과 **재시도 정책**을 반드시 설정한다
- 외부 API 장애 시 서비스 전체가 중단되지 않도록 **fallback**을 구현한다
- 환율 API 장애 → 마지막 캐시 값 반환
- AI API 장애 → 규칙 기반 결과 반환 (graceful degradation)
- 지도 API 장애 → 에러 메시지와 함께 수동 입력 유도

## AI 서비스 아키텍처

> 결정 근거: `docs/decisions/0005-AI-2단계-처리.md`, `docs/decisions/0007-AI-개인정보-마스킹.md`

- AI 기능은 **2단계 처리** (규칙/캐시 → LLM 폴백) 패턴을 따른다
- AI에 전달하는 데이터는 해당 여행(tripId) 범위로 제한한다
- 개인정보는 AI 컨텍스트 전달 전 마스킹한다
- AI 공통 모듈은 `global/ai/`에 위치한다

## 에러 처리 아키텍처

> 결정 근거: `docs/decisions/0002-공통-응답-형식.md`

- 에러 코드는 `ErrorCode` enum으로 도메인별 접두사와 함께 중앙 관리한다
- 모든 에러 응답은 `GlobalExceptionHandler`에서 `ErrorResponse`로 통일한다
- 도메인 예외는 각 도메인의 `exception/` 패키지에 위치한다