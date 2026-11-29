# API 문서 (API Documentation)

REST API 엔드포인트의 상세 명세를 관리하는 디렉토리.

## 문서 목록

| 문서 | 설명 |
|------|------|
| [API_SPECIFICATION.md](API_SPECIFICATION.md) | 전체 API 명세서 (엔드포인트, 요청/응답, 데이터 구조, 호출 흐름) |

## API 요약

Base URL: `/api/v2`

| 도메인 | 엔드포인트 수 | 주요 기능 |
|--------|:---:|------|
| 인증 (Auth) | 6 | OAuth2 소셜 로그인, JWT 토큰, 회원 정보 |
| 여행 (Trip) | 7 | 여행 CRUD, 예산 설정, 일정 관리 |
| 여행 경로 (Route) | 3 | 경로 계산, 순서 최적화, AI 경유지 추천 |
| 여행 멤버 (TripMember) | 3 | 멤버 초대/조회/제거 |
| 모임통장 (GroupAccount) | 6 | 경비 장부, 입금 확인, 출금 기록 |
| 지출 기록 (Expense) | 4 | 지출 CRUD, 분할 계산 |
| 예산 대시보드 (Dashboard) | 2 | 종합 대시보드, 환율 조회 |
| 추억 기록 (Memory) | 4 | 사진/메모 타임라인 |
| 정산 (Settlement) | 4 | 정산 생성/조회/완료/요약 |
| 알림 (Notification) | 5 | 알림 조회, 환율 알림 설정 |
| AI 서비스 | 6 | 예산 추천(P1), 환율 분석(P2), 챗봇(P3) |