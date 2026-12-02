---
paths:
  - "src/**/entity/**"
---

# Entity 작성 규칙

- `@Setter` 사용 금지 -- 의미 있는 비즈니스 메서드로 상태 변경
- `@NoArgsConstructor(access = AccessLevel.PROTECTED)` 필수
- `@Builder`는 private 생성자에 선언
- BaseEntity를 상속하여 `createdAt`, `updatedAt` 자동 관리
- Entity를 Controller 응답으로 직접 반환 금지 (DTO 사용)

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

원본: `docs/rules/convention.md`
