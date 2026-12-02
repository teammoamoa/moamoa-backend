---
description: 작업 브랜치를 생성한다. 사용자가 /branch로 직접 호출할 때만 사용
disable-model-invocation: true
---

$ARGUMENTS 에 대한 작업 브랜치를 생성해줘.

## 절차

1. 인자로 이슈 번호가 전달되면 `gh issue view {번호}`로 이슈 정보를 조회한다
2. 이슈 제목에서 타입과 요약을 추출한다
3. 브랜치명을 생성하여 사용자에게 확인받는다
4. `git checkout -b {브랜치명}`으로 브랜치를 생성하고 전환한다

## 브랜치 네이밍

```
{type}/#{이슈번호}-{요약}
```

- type: 이슈 제목의 접두사에서 추출 (feat, fix, refactor, test, docs, chore, style)
- 이슈번호: GitHub 이슈 번호
- 요약: 영문 kebab-case, 간결하게 (예: `claude-review-bot`, `user-signup-api`)

### 예시

| 이슈 제목 | 브랜치명 |
|-----------|---------|
| `feat: 회원가입 API 구현` | `feat/#12-user-signup-api` |
| `fix: 로그인 토큰 만료 처리` | `fix/#15-login-token-expiry` |
| `chore: 하네스 커맨드 확장` | `chore/#10-harness-commands-workflow` |

## 중요

- 브랜치 생성 전에 반드시 사용자에게 브랜치명을 확인받는다
- 현재 브랜치에 커밋되지 않은 변경사항이 있으면 먼저 알린다
- `main` 브랜치에서 분기하는 것을 기본으로 한다