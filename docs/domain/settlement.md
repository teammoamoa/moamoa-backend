# 정산 (Settlement) 도메인 비즈니스 규칙

## 정산 계산

- R-1: 정산은 지출 기록(`expense` + `expense_split`)을 기반으로 계산한다.
- R-2: "누가 누구에게 얼마"를 최소 이체 횟수로 계산한다 (채무 상계 알고리즘).
- R-3: 정산 요약(`/settlements/summary`)은 모든 지출을 종합하여 최종 이체 내역을 보여준다.

## 정산 상태

- R-4: 정산 상태: `PENDING`(미정산), `COMPLETED`(완료)
- R-5: 개별 이체 상태: `PENDING`(미송금), `PAID`(송금 완료)
- R-6: 모든 이체가 `PAID`가 되면 정산 상태가 `COMPLETED`로 변경된다.

## 정산 이벤트

- R-7: 정산 생성 시 `SettlementCreatedEvent`를 발행한다 (참여 멤버 알림).
- R-8: 모든 이체가 완료되면 `SettlementCompletedEvent`를 발행한다.

## 정산 완료 처리

- R-9: 정산 완료 처리는 정산 대상자 본인 또는 방장이 가능하다.
- R-10: 실제 송금은 외부 은행에서 직접 처리 — 모아모아는 상태 추적만 한다.
