# 지출 기록 (Expense) 도메인 비즈니스 규칙

## 지출 등록

- R-1: 여행 멤버 누구나 지출을 등록할 수 있다. 등록 시 `ExpenseCreatedEvent`를 발행한다.
- R-2: `paidBy`는 실제 결제한 멤버 ID이다. 본인이 아닌 다른 멤버를 지정할 수도 있다.
- R-3: 지출 금액은 현지 통화(`currency`)로 기록한다.

## 분할 (Split)

- R-4: `splitType` 종류:
  - `EQUAL` — 참여자 균등 분할
  - `CUSTOM` — 참여자별 금액 직접 입력
  - `NONE` — 정산하지 않음 (개인 지출)
- R-5: `EQUAL` 분할 시 소수점 차이는 결제자에게 귀속한다.
- R-6: `CUSTOM` 분할 시 분할 금액의 합이 총 금액과 일치해야 한다.

## 카테고리

- R-7: 카테고리: `FOOD`, `TRANSPORT`, `ACCOMMODATION`, `ACTIVITY`, `SHOPPING`, `ETC`
- R-8: 카테고리는 대시보드의 카테고리별 지출 비교와 연동된다.

## 삭제

- R-9: 지출 등록자 또는 방장만 삭제할 수 있다.
- R-10: 지출 삭제 시 관련 `expense_split` 레코드도 함께 삭제된다.
