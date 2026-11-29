# 코딩 컨벤션

## 네이밍

| 대상 | 규칙 | 예시 |
|------|------|------|
| 클래스 | PascalCase | `UserService`, `PostController` |
| 메서드 | camelCase, 동사로 시작 | `findById()`, `createUser()` |
| 상수 | UPPER_SNAKE_CASE | `MAX_PAGE_SIZE` |
| 패키지 | 소문자 단일 단어 | `user`, `post`, `group` |
| REST Controller | `{도메인}Controller` | `UserController` |
| Service | `{도메인}Service` | `UserService` |
| Repository | `{도메인}Repository` | `UserRepository` |
| Entity | 도메인 단수형 | `User`, `Post` |
| DTO | `{동작}{도메인}Request/Response` | `CreateUserRequest`, `UserResponse` |

## Entity 작성 규칙

```java
@Entity
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class User extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 50)
    private String name;

    @Builder
    private User(String name) {
        this.name = name;
    }
}
```

- `@Setter` 사용 금지 — 의미 있는 비즈니스 메서드로 상태 변경
- `@NoArgsConstructor(access = AccessLevel.PROTECTED)` 필수
- `@Builder`는 private 생성자에 선언
- BaseEntity를 상속하여 `createdAt`, `updatedAt` 자동 관리

## Controller 작성 규칙

```java
@RestController
@RequiredArgsConstructor
@RequestMapping("/users")
public class UserController {

    private final UserService userService;

    @PostMapping
    public ResponseEntity<CreateUserResponse> createUser(
            @Valid @RequestBody CreateUserRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(userService.createUser(request));
    }
}
```

- `@RequiredArgsConstructor`로 생성자 주입
- 반환 타입은 `ResponseEntity<T>` 사용
- 요청 DTO에 `@Valid` 적용
- URI는 복수형 명사 사용 (`/users`, `/posts`)

## Service 작성 규칙

- `@Transactional(readOnly = true)`를 클래스 레벨에 선언하고, 쓰기 메서드에만 `@Transactional` 선언
- 예외는 커스텀 예외 클래스 사용
- 도메인 간 부수 효과는 Spring Event로 발행한다 (직접 호출 금지)

## 에러 응답 규칙

> 결정 근거: `docs/decisions/0002-공통-응답-형식.md`

```java
// ErrorCode enum — 도메인별 접두사
public enum ErrorCode {
    // 공통
    COMMON_INVALID_INPUT(400, "입력값이 올바르지 않습니다."),
    COMMON_INTERNAL_ERROR(500, "서버 내부 오류가 발생했습니다."),

    // 인증
    AUTH_INVALID_TOKEN(401, "유효하지 않은 토큰입니다."),
    AUTH_EXPIRED_TOKEN(401, "만료된 토큰입니다."),

    // 여행
    TRIP_NOT_FOUND(404, "여행을 찾을 수 없습니다."),
    // ...
}
```

```java
// ErrorResponse — 통일된 에러 응답 형식
public record ErrorResponse(
    String code,
    String message,
    int status
) {}

// fieldErrors 포함 (Bean Validation 실패 시)
public record ValidationErrorResponse(
    String code,
    String message,
    int status,
    List<FieldError> fieldErrors
) {}
```

## 외부 API 클라이언트 작성 규칙

> 결정 근거: `docs/decisions/0006-외부API-Mock-프로필.md`

- 외부 API 호출은 인터페이스로 추상화한다
- `@Profile("prod")` / `@Profile("local")`로 실제/Mock 구현체를 분리한다
- Mock 구현체는 고정 값을 반환하고, 에러 시나리오 재현을 지원한다

## 테스트 작성 규칙

- 테스트 클래스명: `{대상클래스}Test`
- 테스트 메서드명: `메서드명_조건_기대결과` 패턴 (한글 사용 가능)
- Controller 테스트: `MockMvcBuilders.standaloneSetup()` (DB 의존 없이 단위 테스트)
- Service 테스트: `@ExtendWith(MockitoExtension.class)` 단위 테스트
- Repository 테스트: `@DataJpaTest`

> 참고: Spring Boot 4.2에서 `@WebMvcTest`는 `org.springframework.boot.webmvc.test.autoconfigure` 패키지로 이동했다.
