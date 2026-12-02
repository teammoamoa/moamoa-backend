---
paths:
  - "src/**/controller/**"
---

# Controller 작성 규칙

- `@RequiredArgsConstructor`로 생성자 주입
- 반환 타입은 `ResponseEntity<T>` 사용
- 요청 DTO에 `@Valid` 적용
- URI는 복수형 명사 사용 (`/users`, `/posts`)
- Entity를 직접 반환하지 않는다 (DTO 사용)
- API 베이스 경로: `/api/v2`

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

원본: `docs/rules/convention.md`, `docs/spec/API_SPECIFICATION.md`
