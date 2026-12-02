---
paths:
  - "src/**/domain/expense/**"
---

# expense 도메인 규칙

- splitType: EQUAL / CUSTOM / NONE
- EQUAL 분할 시 소수점은 결제자에게 귀속
- expense, expense_split 테이블은 INSERT-only 권장 (수정 시 삭제 후 재생성)

참조: `docs/spec/domain/expense.md`
