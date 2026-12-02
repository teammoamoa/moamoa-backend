---
description: 규칙을 정리하거나 갱신한다. 새 컨벤션이 정해졌을 때 호출
---

$ARGUMENTS 에 대한 규칙을 정리해줘. 새로운 컨벤션이 정해지거나 기존 규칙을 갱신할 때 호출한다.

## 절차

1. `docs/rules/` 디렉토리의 기존 파일 목록을 확인한다
2. 관련 규칙 파일이 이미 있는지 확인한다:
   - `architecture.md` - 패키지 구조, 레이어 의존성
   - `convention.md` - 네이밍, Entity/Controller/Service/테스트 작성법
   - `git.md` - 커밋 메시지, 브랜치 전략
   - `database.md` - 환경별 설정, 마이그레이션 규칙
3. 기존 파일에 추가할지, 새 파일을 만들지 판단한다
4. 규칙을 작성하여 사용자에게 확인받는다
5. 파일을 저장한다

## 규칙 작성 원칙

- 규칙은 명확하고 검증 가능해야 한다 ("~한다", "~하지 않는다")
- 근거가 있으면 함께 기록한다 (왜 이 규칙이 필요한가)
- 관련 결정 기록이 있으면 `docs/decisions/` 링크를 포함한다
- 기존 규칙과 충돌하지 않는지 확인한다

## 새 규칙 파일을 만드는 경우

파일명: `docs/rules/{주제}.md`

```markdown
# {주제} 규칙

## {섹션명}

- 규칙 1
- 규칙 2

> 결정 근거: `docs/decisions/{파일명}`
```

## 양쪽 동기화 (docs/rules/ + .claude/rules/)

규칙은 두 곳에 존재하며 역할이 다르다:

- `docs/rules/*.md` - 사람이 읽는 프로젝트 문서 (원본)
- `.claude/rules/*.md` - 경로 매칭으로 AI에 자동 로드되는 규칙 (파생)

**규칙 변경 시 반드시 양쪽을 함께 업데이트한다:**

1. `docs/rules/`의 원본 파일을 먼저 수정한다
2. 관련되는 `.claude/rules/` 파일이 있으면 해당 내용도 동기화한다
   - `convention.md` 변경 시: entity.md, controller.md, service.md, client.md, test.md 중 해당 섹션 확인
   - `database.md` 변경 시: migration.md 확인
   - `architecture.md` 변경 시: 해당하는 경로별 파일 확인
3. `.claude/rules/`에만 있는 파일(domain-*.md)은 `docs/spec/domain/`과 연동된다

## CLAUDE.md 연동

- 새 규칙 파일을 만들면 `CLAUDE.md`의 "규칙" 섹션에도 링크를 추가한다
- 글로벌 규칙(모든 파일에 적용)은 `CLAUDE.md`의 "주의사항" 섹션에 직접 기재한다

## 중요

- 규칙 변경은 반드시 사용자의 확인을 받는다
- 기존 규칙을 삭제하거나 수정할 때는 이유를 명시한다