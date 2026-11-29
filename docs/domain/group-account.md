# 모임통장 (GroupAccount) 도메인 비즈니스 규칙

## 핵심 개념

- R-1: 모임통장은 실제 금융 거래를 처리하지 않는 **경비 추적 장부**이다.
- R-2: 여행방 생성 시 1:1로 자동 생성된다. 별도 생성/삭제 API 없음.
- R-3: 멤버들은 외부 은행 앱으로 직접 입금하고, 방장이 모아모아에서 입금을 확인 처리한다.

## 잔액 관리

> 결정 근거: `docs/decisions/0003-모임통장-잔액-파생값.md`

- R-4: `currentAmount`는 DB 컬럼으로 저장하지 않는다. **조회 시점에 계산하는 파생 값**이다.
- R-5: 잔액 = `SUM(contribution.amount)` - `SUM(withdrawal.amount)`
- R-6: 조회 빈도가 높을 경우 Redis 캐싱으로 성능을 보완한다.
- R-7: 잔액 불일치 시 contribution/withdrawal 원본 데이터로 항상 재현할 수 있어야 한다.

## 입금 (Contribution)

- R-8: 입금 확인 처리는 방장만 가능하다.
- R-9: 입금 확인 시 `DepositConfirmedEvent`를 발행하여 알림을 전달한다.

## 출금 (Withdrawal)

- R-10: 출금/환불 기록은 방장만 가능하다.
- R-11: 출금 시 `toMemberId`는 nullable — 환불 대상이 없는 출금(경비 사용 등)도 가능하다.
- R-12: 출금 시 `WithdrawalRecordedEvent`를 발행한다.

## 방장 변경

- R-13: 방장 변경은 현재 방장만 요청할 수 있다.
- R-14: 방장 변경 시 `trip_member`의 role도 함께 변경된다 (이전 방장 → MEMBER, 새 방장 → LEADER).

## 계좌 정보

- R-15: `depositAccountInfo`는 방장이 설정하는 텍스트 필드 (입금 안내용).
- R-16: 모아모아는 계좌번호의 유효성을 검증하지 않는다.