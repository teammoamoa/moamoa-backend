---
description: GitHub 이슈를 생성한다. 사용자가 /issue로 직접 호출할 때만 사용
disable-model-invocation: true
---

$ARGUMENTS 에 대한 GitHub 이슈를 생성해줘.

## 절차

1. 사용자의 요청을 분석하여 이슈 유형을 판단한다 (feature / bug / chore)
2. 해당 GitHub 이슈 템플릿(`.github/ISSUE_TEMPLATE/`)에 맞춰 본문을 작성한다
3. 사용자에게 내용을 확인받는다
4. `gh issue create`로 이슈를 생성한다

## 이슈 제목

```
{type}: {한글 요약}
```

type: feat, fix, refactor, test, docs, chore, style

## 이슈 본문 (GitHub 템플릿 기준)

### feature.yml (기능 요청)

```markdown
## 배경 및 목적

{왜 이 기능이 필요한가}

## 작업 내용

- [ ] {구체적인 작업 항목 1}
- [ ] {구체적인 작업 항목 2}

## 완료 조건

{어떤 상태가 되면 이 이슈를 닫을 수 있는가}

## 참고 자료

- 관련 명세: docs/spec/{파일}
- 관련 결정: docs/decisions/{파일}
```

### bug.yml (버그 리포트)

```markdown
## 버그 설명

{어떤 문제가 발생하는가}

## 재현 방법

1. {재현 단계}

## 기대 동작

{원래 어떻게 동작해야 하는가}

## 실제 동작

{실제로 어떻게 동작하는가}
```

### chore.yml (기타 작업)

```markdown
## 작업 유형

{docs / chore / refactor / test / style}

## 배경 및 목적

{왜 지금 이 작업이 필요한가}

## 작업 내용

- [ ] {구체적인 작업 항목 1}
- [ ] {구체적인 작업 항목 2}

## 완료 조건

{어떤 상태가 되면 이 이슈를 닫을 수 있는가}
```

## 라벨

- feature: `--label enhancement`
- bug: `--label bug`
- chore: 라벨 없음 (또는 해당하는 라벨)

## 이후 흐름

- 이슈가 생성되면 `/branch {이슈번호}`로 작업 브랜치를 만들 수 있다
- 이슈 작성 내용을 `docs/plan/`에 정리한다

## 중요

- 이슈 생성 전에 반드시 사용자에게 내용을 보여주고 확인받는다
- 하나의 이슈에 너무 많은 작업을 담지 않는다
- 작업 내용의 체크리스트가 곧 계획이다. 구체적으로 작성한다
