# Git 컨벤션

## 커밋 메시지

```
{type}: {subject}

{body} (선택)
```

| type | 설명 |
|------|------|
| feat | 새로운 기능 추가 |
| fix | 버그 수정 |
| refactor | 리팩토링 |
| test | 테스트 추가/수정 |
| docs | 문서 변경 |
| chore | 빌드, 설정 변경 |
| style | 코드 포맷팅 |

## 브랜치 전략 (GitHub Flow)

- `main` - 운영 브랜치 (항상 배포 가능한 상태 유지)
- `{type}/#{이슈번호}-{요약}` - 작업 브랜치 (main에서 분기, PR로 병합)
  - 예: `feat/#12-회원가입`, `fix/#15-로그인-오류`, `chore/#10-harness-commands-workflow`
  - type은 커밋 타입과 동일 (feat, fix, refactor, chore, docs, test 등)

> 결정 근거: `docs/decisions/0001-브랜치-전략.md`
