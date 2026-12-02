---
description: 기능 명세서 기반으로 코드를 생성한다. 사용자가 /scaffold로 직접 호출할 때만 사용
disable-model-invocation: true
---

$ARGUMENTS 에 대한 코드를 기능 명세서 기반으로 생성해줘.

## 절차

1. `docs/spec/`에서 해당 기능 명세서를 찾아 읽는다
2. `docs/rules/architecture.md`와 `docs/rules/convention.md`를 확인한다
3. 명세서의 도메인, API 엔드포인트, 비즈니스 규칙을 분석한다
4. 아래 순서로 코드를 생성하여 사용자에게 확인받는다
5. 확인 후 파일을 생성한다

## 생성 순서

```
1. Entity         → domain/{도메인}/entity/
2. Repository     → domain/{도메인}/repository/
3. DTO (request)  → domain/{도메인}/dto/request/
4. DTO (response) → domain/{도메인}/dto/response/
5. Exception      → domain/{도메인}/exception/
6. Service        → domain/{도메인}/service/
7. Controller     → domain/{도메인}/controller/
```

## 적용할 규칙

### Entity (`docs/rules/convention.md` 기준)
- `@Entity`, `@Getter`, `@NoArgsConstructor(access = AccessLevel.PROTECTED)`
- `@Setter` 사용 금지
- `@Builder`는 private 생성자에 선언
- `BaseEntity` 상속 (`createdAt`, `updatedAt` 자동 관리)
- 명세의 비즈니스 규칙(R-N)을 의미 있는 메서드로 구현

### Repository
- `JpaRepository<Entity, Long>` 상속
- 명세의 조회 조건에 맞는 메서드 선언

### DTO (`docs/rules/convention.md` 기준)
- `{동작}{도메인}Request` / `{도메인}Response` 형식
- record 타입 사용
- 요청 DTO에 Bean Validation 어노테이션 적용

### Exception
- 도메인별 커스텀 예외
- `ErrorCode` enum에 에러 코드 추가 (`{도메인접두사}_{에러명}`)

### Service (`docs/rules/convention.md` 기준)
- `@Transactional(readOnly = true)` 클래스 레벨, 쓰기 메서드에 `@Transactional`
- `@RequiredArgsConstructor`로 생성자 주입
- 도메인 간 부수 효과는 Spring Event 발행

### Controller (`docs/rules/convention.md` 기준)
- `@RestController`, `@RequiredArgsConstructor`
- `@RequestMapping("/api/v2/{리소스}")` 복수형 명사
- `ResponseEntity<T>` 반환
- 요청 DTO에 `@Valid` 적용

## 중요

- 명세서가 없으면 먼저 `/spec`으로 작성하도록 안내한다
- 각 파일 생성 전에 사용자에게 코드를 보여주고 확인받는다
- 기존 코드가 있는 경우 덮어쓰지 않고 차이점을 보여준다
- `docs/rules/`의 아키텍처/컨벤션 규칙을 반드시 준수한다