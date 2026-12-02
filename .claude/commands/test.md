---
description: 기능 명세서 기반으로 테스트 코드를 생성한다. Service나 Entity 구현 후 호출
---

$ARGUMENTS 에 대한 테스트 코드를 기능 명세서 기반으로 생성해줘. Service나 Entity 구현이 끝나고 테스트가 없을 때 호출한다.

## 절차

1. `docs/spec/`에서 해당 기능 명세서를 찾아 읽는다
2. `docs/rules/convention.md`의 테스트 작성 규칙을 확인한다
3. 명세서의 수용 기준(AC)과 비즈니스 규칙(R)에서 테스트 케이스를 도출한다
4. 테스트 코드를 생성하여 사용자에게 확인받는다
5. 확인 후 파일을 생성한다

## 테스트 케이스 도출 기준

### 수용 기준 (AC) -> 정상 케이스
- AC 하나당 최소 1개의 테스트
- "사용자가 ~하면 ~해야 한다" -> 해당 시나리오 검증

### 비즈니스 규칙 (R) -> 정상 + 예외 케이스
- 규칙이 지켜지는 경우 (정상)
- 규칙이 위반되는 경우 (예외 - 적절한 에러 발생 확인)

### 예외 케이스 (명세서의 "예외 케이스" 섹션)
- 각 예외 상황에 대한 테스트

## 생성할 테스트 종류

### Controller 테스트
```java
// {도메인}ControllerTest.java
// MockMvcBuilders.standaloneSetup() 사용 (DB 의존 없이)
class TripControllerTest {
    @Mock TripService tripService;
    @InjectMocks TripController tripController;
    MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        mockMvc = MockMvcBuilders.standaloneSetup(tripController).build();
    }
}
```
- API 요청/응답 형식 검증
- 상태 코드 검증
- Validation 검증 (잘못된 입력 -> 400)

### Service 테스트
```java
// {도메인}ServiceTest.java
// @ExtendWith(MockitoExtension.class) 단위 테스트
@ExtendWith(MockitoExtension.class)
class TripServiceTest {
    @Mock TripRepository tripRepository;
    @InjectMocks TripService tripService;
}
```
- 비즈니스 로직 검증
- 비즈니스 규칙(R-N) 위반 시 예외 발생 검증
- 도메인 이벤트 발행 검증

### Repository 테스트
```java
// {도메인}RepositoryTest.java
// @DataJpaTest
@DataJpaTest
class TripRepositoryTest {
    @Autowired TripRepository tripRepository;
}
```
- 커스텀 쿼리 메서드 검증
- 조건별 조회 검증

## 테스트 네이밍

```java
@Test
void 메서드명_조건_기대결과() { }
```

예시:
- `createTrip_정상요청_여행생성성공()`
- `createTrip_제목누락_예외발생()`
- `findById_존재하지않는ID_예외발생()`

## 중요

- 명세서가 없으면 먼저 `/spec`으로 작성하도록 안내한다
- AC/R의 고유 ID를 테스트 메서드 주석에 매핑한다 (추적 가능하도록)
- 정상 케이스와 예외 케이스를 모두 생성한다
- `./gradlew test`로 컴파일 가능한 코드를 생성한다