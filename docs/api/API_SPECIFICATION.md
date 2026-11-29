# 모아모아 API 명세서

## 목차

- [1. 프로젝트 개요](#1-프로젝트-개요)
- [2. 시스템 아키텍처](#2-시스템-아키텍처)
- [3. 모아모아 API](#3-모아모아-api)
  - [3.1 인증](#31-인증)
  - [3.2 여행](#32-여행)
  - [3.3 여행 경로](#33-여행-경로)
  - [3.4 여행 멤버](#34-여행-멤버)
  - [3.5 모임통장](#35-모임통장)
  - [3.6 지출 기록](#36-지출-기록)
  - [3.7 예산 대시보드](#37-예산-대시보드)
  - [3.8 추억 기록](#38-추억-기록)
  - [3.9 정산](#39-정산)
  - [3.10 알림](#310-알림)
  - [3.11 AI 서비스](#311-ai-서비스)
- [4. 데이터 저장 구조](#4-데이터-저장-구조)
- [5. 호출 흐름](#5-호출-흐름)

---

## 1. 프로젝트 개요

**모아모아**는 여행의 전체 라이프사이클(계획 → 경로 → 경비 → 정산 → 추억)을 관리하는 서비스입니다.

- 모놀리스 서버 1대로 운영
- 혼자 여행하는 사람부터 그룹 여행까지 모두 지원
- 여행 경로 플래너: 여러 목적지를 입력하면 교통수단별(자차/택시/대중교통/도보) 경로를 비교하고, AI가 경유지를 추천
- 경비 관리: 모임통장(경비 장부), 지출 기록, 정산 계산
- 금융 거래(이체, 환전 등)는 모아모아가 직접 처리하지 않으며, 멤버들이 외부 은행을 통해 직접 입금/이체합니다

> **레퍼런스**: 신한은행 SOL모임통장, 트리플 여행 경비 관리, 네이버 지도 길찾기

### 핵심 설계 원칙

- **여행방 = 모임통장**: 여행방 생성 시 모임통장(경비 장부)이 자동 생성
- **방장이 경비 관리**: 모임통장의 입금 확인, 출금/환불은 방장이 관리
- **멤버는 아무나 참여 가능**: 모아모아 회원가입만으로 충분
- 모아모아는 여행/모임 단위로 동작하며, 실제 금융 거래는 외부 은행에서 처리

### 사용자 유형 및 권한

| 기능 | 방장 | 멤버 |
|------|:--:|:--:|
| 여행방 생성 | O | X |
| 여행 참여/탈퇴 | O | O |
| 모임통장 조회 | O | O |
| 모임통장 입금 확인 처리 | O (방장 전용) | X |
| 모임통장 출금/환불 처리 | O (방장 전용) | X |
| 지출 기록 등록/조회 | O | O |
| 여행 계획/예산 설정 | O | O |
| 예산 대시보드 조회 | O | O |
| 정산 확인/조회 | O | O |
| 추억 기록 (사진/메모) | O | O |
| 방장 변경 | O → 양도 | X |

---

## 2. 시스템 아키텍처

```
                          ┌─────────────────────────────────────────┐
                          │            모아모아 서버 (Spring Boot)     │
                          │                                         │
  ┌──────────┐    REST    │  ┌─────────┐  ┌──────────────────────┐  │
  │ 프론트엔드 │ ────────→ │  │ Security│  │      도메인 계층       │  │
  │ (React)  │    JSON    │  │  (JWT)  │→ │                      │  │
  └──────────┘            │  └─────────┘  │  Auth · Trip · Member │  │
                          │               │  Expense · Settlement │  │
                          │               │  Memory · Notification│  │
                          │               │  GroupAccount · AI    │  │
                          │               └───────────┬──────────┘  │
                          │                           │             │
                          │               ┌───────────▼──────────┐  │
                          │               │    JPA / QueryDSL    │  │
                          │               └───────────┬──────────┘  │
                          └───────────────────────────┼─────────────┘
                                                      │
                     ┌────────────────┬───────────────┼──────────────┐
                     │                │               │              │
               ┌─────▼─────┐  ┌──────▼──────┐  ┌─────▼─────┐  ┌────▼────┐
               │   MySQL    │  │    Redis    │  │  S3 / 파일  │  │ 외부 API │
               │  (주 저장소) │  │   (캐시)    │  │  스토리지   │  │         │
               └───────────┘  └─────────────┘  └───────────┘  └─────────┘
                                                                    │
                                                        ┌───────────┼───────────┐
                                                        │           │           │
                                                  ┌─────▼──────┐ ┌─▼────────┐ ┌▼─────────────┐
                                                  │ 환율 API    │ │ AI API   │ │ 지도/경로 API  │
                                                  │ (실시간 환율) │ │ (Claude) │ │ (Kakao/Google)│
                                                  └────────────┘ └──────────┘ └───────────────┘
```

### 기술 스택

| 구분 | 기술 |
|------|------|
| Framework | Spring Boot 3.4.5 (Java 17) |
| Database | MySQL + JPA/Hibernate + QueryDSL |
| Cache | Redis (환율 캐싱 등) |
| Auth | Spring Security + JWT + OAuth2 |
| Storage | S3 (추억 사진 등) |
| API Docs | Swagger (springdoc-openapi) |
| Test | JUnit 5 + Mockito + WireMock |

### 데이터 흐름

| 데이터 | 저장소 | 비고 |
|-------|--------|------|
| 회원, 여행, 멤버, 지출, 정산, 알림 | MySQL | 핵심 비즈니스 데이터 |
| 모임통장 (경비 장부, 납입 기록) | MySQL | 실제 금융 거래 없이 장부 관리 |
| 환율 정보 | Redis | 외부 API 조회 후 캐싱 |
| 추억 사진 | S3 | 이미지 파일 저장 |

---

## 3. 모아모아 API

Base URL: `/api/v2`

### 공통 에러 응답 형식

> 결정 근거: `docs/decisions/0002-공통-응답-형식.md`

모든 에러 응답은 아래 형식을 따릅니다.

```json
{
  "code": "TRIP_NOT_FOUND",
  "message": "여행을 찾을 수 없습니다.",
  "status": 404
}
```

Bean Validation 실패 시:

```json
{
  "code": "COMMON_INVALID_INPUT",
  "message": "입력값이 올바르지 않습니다.",
  "status": 400,
  "fieldErrors": [
    { "field": "title", "message": "제목은 필수입니다." }
  ]
}
```

### 3.1 인증

> 소셜 로그인(OAuth2) 전용. 자체 이메일/비밀번호 회원가입은 지원하지 않습니다.
> 최초 소셜 로그인 시 자동으로 회원가입 처리됩니다.

#### 소셜 로그인

```
GET /auth/oauth2/{provider}
```

> `provider`: `kakao`, `google`, `naver` 등
> 프론트엔드에서 해당 URL로 리다이렉트하면 OAuth2 인증 플로우가 시작됩니다.

#### 소셜 로그인 콜백

```
GET /auth/oauth2/{provider}/callback
```

**Query Parameters**

| Param | Type   | Required | Description |
|-------|--------|----------|-------------|
| code  | String | Y        | OAuth2 인가 코드 |

**Response** `200 OK`

```json
{
  "accessToken": "eyJhbG...",
  "refreshToken": "eyJhbG...",
  "isNewMember": true,
  "member": {
    "memberId": 1,
    "name": "김철수",
    "email": "user@example.com",
    "profileImage": "https://..."
  }
}
```

> `isNewMember`: 최초 로그인(회원가입)인 경우 `true`. 프론트에서 닉네임 설정 화면으로 분기 가능.

#### 토큰 재발급

```
POST /auth/reissue
```

**Request Body**

```json
{
  "refreshToken": "eyJhbG..."
}
```

**Response** `200 OK`

```json
{
  "accessToken": "eyJhbG...",
  "expiresIn": 3600
}
```

#### 로그아웃

```
POST /auth/logout
```

**Response** `200 OK`

#### 회원 정보 조회

```
GET /members/me
```

**Response** `200 OK`

```json
{
  "memberId": 1,
  "email": "user@example.com",
  "name": "김철수",
  "nickname": "철수",
  "profileImage": "https://...",
  "provider": "kakao",
  "createdAt": "2026-08-01T09:00:00"
}
```

#### 회원 정보 수정 (닉네임 등)

```
PATCH /members/me
```

**Request Body**

```json
{
  "nickname": "철수2"
}
```

**Response** `200 OK`

---

### 3.2 여행

#### 여행 생성

```
POST /trips
```

**Request Body**

```json
{
  "title": "오사카 여행",
  "destination": "일본",
  "startDate": "2026-10-01",
  "endDate": "2026-10-05",
  "budget": 1500000,
  "currency": "JPY"
}
```

**Response** `201 Created`

```json
{
  "tripId": 1,
  "title": "오사카 여행",
  "destination": "일본",
  "currency": "JPY",
  "startDate": "2026-10-01",
  "endDate": "2026-10-05",
  "budget": 1500000,
  "memberCount": 1,
  "createdAt": "2026-08-24T10:00:00"
}
```

#### 여행 목록 조회

```
GET /trips
```

**Query Parameters**

| Param  | Type   | Required | Description                    |
|--------|--------|----------|--------------------------------|
| status | String | N        | UPCOMING, ONGOING, COMPLETED   |

**Response** `200 OK`

```json
{
  "trips": [
    {
      "tripId": 1,
      "title": "오사카 여행",
      "destination": "일본",
      "startDate": "2026-10-01",
      "endDate": "2026-10-05",
      "memberCount": 3,
      "status": "UPCOMING"
    }
  ]
}
```

#### 여행 상세 조회

```
GET /trips/{tripId}
```

**Response** `200 OK`

```json
{
  "tripId": 1,
  "title": "오사카 여행",
  "destination": "일본",
  "currency": "JPY",
  "startDate": "2026-10-01",
  "endDate": "2026-10-05",
  "budget": 1500000,
  "memberCount": 3,
  "status": "UPCOMING",
  "createdAt": "2026-08-24T10:00:00"
}
```

#### 여행 수정

```
PATCH /trips/{tripId}
```

**Request Body**

```json
{
  "title": "오사카 + 교토 여행",
  "endDate": "2026-10-07",
  "budget": 2000000
}
```

**Response** `200 OK`

#### 여행 삭제

```
DELETE /trips/{tripId}
```

**Response** `204 No Content`

#### 카테고리별 예산 설정

> 대시보드에서 카테고리별 지출 비교를 하려면 예산을 먼저 설정해야 합니다.
> AI 예산 추천을 반영하여 자동 설정할 수도 있습니다.

```
PUT /trips/{tripId}/budget
```

**Request Body**

```json
{
  "totalBudget": 1500000,
  "categories": [
    { "category": "ACCOMMODATION", "amount": 450000 },
    { "category": "FOOD", "amount": 300000 },
    { "category": "TRANSPORT", "amount": 150000 },
    { "category": "ACTIVITY", "amount": 120000 },
    { "category": "SHOPPING", "amount": 100000 },
    { "category": "ETC", "amount": 80000 }
  ]
}
```

**Response** `200 OK`

```json
{
  "tripId": 1,
  "totalBudget": 1500000,
  "categories": [
    { "category": "ACCOMMODATION", "label": "숙소", "amount": 450000 },
    { "category": "FOOD", "label": "식비", "amount": 300000 },
    { "category": "TRANSPORT", "label": "교통", "amount": 150000 },
    { "category": "ACTIVITY", "label": "관광", "amount": 120000 },
    { "category": "SHOPPING", "label": "쇼핑", "amount": 100000 },
    { "category": "ETC", "label": "기타", "amount": 80000 }
  ]
}
```

#### 여행 일정 등록

> 일정은 선택 사항이며, 일별 계획을 기록할 수 있습니다.

```
PUT /trips/{tripId}/itinerary
```

**Request Body**

```json
{
  "days": [
    {
      "day": 1,
      "date": "2026-10-01",
      "title": "오사카 도착",
      "plans": [
        { "time": "14:00", "place": "간사이 공항", "memo": "도착" },
        { "time": "18:00", "place": "도톤보리", "memo": "저녁 식사" }
      ]
    },
    {
      "day": 2,
      "date": "2026-10-02",
      "title": "유니버설 스튜디오",
      "plans": [
        { "time": "09:00", "place": "USJ", "memo": "오픈런" }
      ]
    }
  ]
}
```

**Response** `200 OK`

#### 여행 일정 조회

```
GET /trips/{tripId}/itinerary
```

**Response** `200 OK`

```json
{
  "tripId": 1,
  "days": [
    {
      "day": 1,
      "date": "2026-10-01",
      "title": "오사카 도착",
      "plans": [
        { "time": "14:00", "place": "간사이 공항", "memo": "도착" },
        { "time": "18:00", "place": "도톤보리", "memo": "저녁 식사" }
      ],
      "expenses": [
        { "expenseId": 1, "title": "라멘", "amount": 4500, "currency": "JPY" }
      ]
    }
  ]
}
```

> `expenses`: 해당 날짜의 지출 기록을 자동 매칭하여 함께 표시합니다.

---

### 3.3 여행 경로

> 여러 목적지를 입력하면 교통수단별(자차, 택시, 대중교통, 도보) 경로를 자동 계산합니다.
> 각 경로에 대해 소요 시간과 예상 비용을 비교하여 최적의 이동 계획을 세울 수 있습니다.
> 혼자 여행하는 사람부터 그룹 여행까지 모두 활용 가능합니다.

```
목적지 여러 개 입력 (A → B → C → D)
    ↓
교통수단별 경로 자동 계산
    ↓
┌──────────┬──────────┬──────────┬──────────┐
│   자차    │   택시   │  대중교통  │   도보    │
│ 35분     │ 35분     │ 52분      │ 2시간    │
│ 기름값    │ 택시비   │ 교통비     │ 무료     │
│ 4,200원  │ 12,500원 │ 1,650원   │ 0원     │
└──────────┴──────────┴──────────┴──────────┘
    ↓
AI가 경유지 중 더 적합한 장소 추천
```

#### 경로 계산 요청

> 여러 목적지를 순서대로 입력하면, 각 구간별로 교통수단별 경로를 계산합니다.
> `optimize: true` 시 방문 순서를 최적화(TSP)하여 총 이동 시간/비용을 줄입니다.

```
POST /trips/{tripId}/routes
```

**Request Body**

```json
{
  "waypoints": [
    { "name": "간사이 공항", "lat": 34.4320, "lng": 135.2304 },
    { "name": "도톤보리", "lat": 34.6687, "lng": 135.5013 },
    { "name": "오사카성", "lat": 34.6873, "lng": 135.5262 },
    { "name": "유니버설 스튜디오", "lat": 34.6654, "lng": 135.4323 }
  ],
  "transportModes": ["CAR", "TAXI", "TRANSIT", "WALK"],
  "optimize": false,
  "departureTime": "2026-10-01T14:00:00"
}
```

> `waypoints`: 방문할 장소 목록 (순서대로)
> `transportModes`: 비교할 교통수단 목록. `CAR`, `TAXI`, `TRANSIT`, `WALK`
> `optimize`: `true`이면 방문 순서를 최적화. `false`이면 입력 순서 유지
> `departureTime`: 출발 시간 (대중교통 시간표 반영)

**Response** `200 OK`

```json
{
  "tripId": 1,
  "optimized": false,
  "waypoints": [
    { "order": 0, "name": "간사이 공항", "lat": 34.4320, "lng": 135.2304 },
    { "order": 1, "name": "도톤보리", "lat": 34.6687, "lng": 135.5013 },
    { "order": 2, "name": "오사카성", "lat": 34.6873, "lng": 135.5262 },
    { "order": 3, "name": "유니버설 스튜디오", "lat": 34.6654, "lng": 135.4323 }
  ],
  "legs": [
    {
      "legOrder": 0,
      "from": "간사이 공항",
      "to": "도톤보리",
      "distance": 42500,
      "options": [
        {
          "mode": "CAR",
          "duration": 2520,
          "cost": 4200,
          "costBreakdown": { "fuel": 3200, "toll": 1000 },
          "summary": "한신고속도로 경유"
        },
        {
          "mode": "TAXI",
          "duration": 2520,
          "cost": 14500,
          "costBreakdown": { "fare": 14500 },
          "summary": "한신고속도로 경유"
        },
        {
          "mode": "TRANSIT",
          "duration": 3120,
          "cost": 1270,
          "costBreakdown": { "fare": 1270 },
          "summary": "난카이 라피트 → 난바역 도보 5분",
          "steps": [
            { "type": "TRAIN", "line": "난카이 라피트", "from": "간사이공항역", "to": "난바역", "duration": 2340, "cost": 1270 },
            { "type": "WALK", "distance": 450, "duration": 360, "cost": 0 }
          ]
        },
        {
          "mode": "WALK",
          "duration": 32400,
          "cost": 0,
          "costBreakdown": {},
          "summary": "도보 약 9시간 (비추천)"
        }
      ]
    },
    {
      "legOrder": 1,
      "from": "도톤보리",
      "to": "오사카성",
      "distance": 3200,
      "options": [
        {
          "mode": "CAR",
          "duration": 900,
          "cost": 350,
          "costBreakdown": { "fuel": 350 },
          "summary": "센니치마에도리 경유"
        },
        {
          "mode": "TAXI",
          "duration": 900,
          "cost": 1200,
          "costBreakdown": { "fare": 1200 },
          "summary": "센니치마에도리 경유"
        },
        {
          "mode": "TRANSIT",
          "duration": 1080,
          "cost": 280,
          "costBreakdown": { "fare": 280 },
          "summary": "지하철 주오선 → 모리노미야역 도보 15분",
          "steps": [
            { "type": "WALK", "distance": 200, "duration": 180, "cost": 0 },
            { "type": "SUBWAY", "line": "주오선", "from": "난바역", "to": "모리노미야역", "duration": 360, "cost": 280 },
            { "type": "WALK", "distance": 800, "duration": 540, "cost": 0 }
          ]
        },
        {
          "mode": "WALK",
          "duration": 2400,
          "cost": 0,
          "costBreakdown": {},
          "summary": "도보 약 40분"
        }
      ]
    }
  ],
  "totals": {
    "CAR":     { "totalDuration": 5820, "totalCost": 7550 },
    "TAXI":    { "totalDuration": 5820, "totalCost": 28200 },
    "TRANSIT": { "totalDuration": 7800, "totalCost": 3100 },
    "WALK":    { "totalDuration": 54000, "totalCost": 0 }
  },
  "createdAt": "2026-08-24T10:00:00"
}
```

> `legs[].distance`: 거리 (미터)
> `legs[].options[].duration`: 소요 시간 (초)
> `legs[].options[].cost`: 예상 비용 (현지 통화, 원화 환산은 환율 조회로)
> `totals`: 전체 구간 합산. 교통수단별 총 소요 시간/비용 한눈에 비교

#### 경로 순서 최적화

> 동일한 목적지들로 방문 순서를 최적화한 경로를 재계산합니다.

```
POST /trips/{tripId}/routes/optimize
```

**Request Body**

```json
{
  "waypoints": [
    { "name": "간사이 공항", "lat": 34.4320, "lng": 135.2304 },
    { "name": "도톤보리", "lat": 34.6687, "lng": 135.5013 },
    { "name": "오사카성", "lat": 34.6873, "lng": 135.5262 },
    { "name": "유니버설 스튜디오", "lat": 34.6654, "lng": 135.4323 }
  ],
  "priority": "TIME",
  "fixedStart": true,
  "fixedEnd": false,
  "transportModes": ["CAR", "TAXI", "TRANSIT", "WALK"],
  "departureTime": "2026-10-01T14:00:00"
}
```

> `priority`: `TIME` (최단 시간) / `COST` (최저 비용)
> `fixedStart`: 출발지(첫 번째) 고정 여부
> `fixedEnd`: 도착지(마지막) 고정 여부

**Response** `200 OK`

```json
{
  "optimized": true,
  "originalOrder": ["간사이 공항", "도톤보리", "오사카성", "유니버설 스튜디오"],
  "optimizedOrder": ["간사이 공항", "유니버설 스튜디오", "오사카성", "도톤보리"],
  "savings": {
    "TRANSIT": { "timeSaved": 1200, "costSaved": 450 }
  },
  "legs": ["...경로 계산 결과와 동일한 구조..."],
  "totals": {
    "CAR":     { "totalDuration": 4620, "totalCost": 6100 },
    "TAXI":    { "totalDuration": 4620, "totalCost": 23800 },
    "TRANSIT": { "totalDuration": 6600, "totalCost": 2650 },
    "WALK":    { "totalDuration": 48000, "totalCost": 0 }
  }
}
```

#### AI 경유지 추천

> 입력한 경로 사이에 들를 만한 장소를 AI가 추천합니다.
> 여행 목적, 경로, 시간 여유를 고려하여 추천합니다.

```
POST /trips/{tripId}/routes/ai/recommend
```

**Request Body**

```json
{
  "waypoints": [
    { "name": "도톤보리", "lat": 34.6687, "lng": 135.5013 },
    { "name": "오사카성", "lat": 34.6873, "lng": 135.5262 }
  ],
  "preferences": ["맛집", "관광지", "포토스팟"],
  "maxDetour": 30
}
```

> `preferences`: 관심사 태그
> `maxDetour`: 허용 우회 시간 (분). 이 시간 내로 추가되는 장소만 추천

**Response** `200 OK`

```json
{
  "recommendations": [
    {
      "from": "도톤보리",
      "to": "오사카성",
      "place": {
        "name": "쿠로몬 시장",
        "lat": 34.6626,
        "lng": 135.5065,
        "category": "맛집",
        "description": "오사카의 부엌이라 불리는 재래시장. 신선한 해산물과 길거리 음식이 유명합니다.",
        "rating": 4.3,
        "estimatedStay": 45
      },
      "impact": {
        "addedDuration": 15,
        "addedDistance": 800,
        "withinDetourLimit": true
      }
    },
    {
      "from": "도톤보리",
      "to": "오사카성",
      "place": {
        "name": "신사이바시스지 상점가",
        "lat": 34.6723,
        "lng": 135.5012,
        "category": "포토스팟",
        "description": "글리코 간판과 가까운 대표적인 쇼핑/포토 거리.",
        "rating": 4.1,
        "estimatedStay": 30
      },
      "impact": {
        "addedDuration": 8,
        "addedDistance": 400,
        "withinDetourLimit": true
      }
    }
  ],
  "generatedAt": "2026-08-24T10:05:00"
}
```

> `estimatedStay`: 예상 체류 시간 (분)
> `impact.addedDuration`: 경유 시 추가되는 이동 시간 (분)
> `impact.withinDetourLimit`: 허용 우회 시간 내 여부

---

### 3.4 여행 멤버

#### 멤버 초대

```
POST /trips/{tripId}/members
```

**Request Body**

```json
{
  "memberIds": [2, 3, 4]
}
```

**Response** `201 Created`

```json
{
  "tripId": 1,
  "invitedMembers": [
    { "memberId": 2, "name": "이영희" },
    { "memberId": 3, "name": "박민수" },
    { "memberId": 4, "name": "최지은" }
  ]
}
```

#### 멤버 목록 조회

```
GET /trips/{tripId}/members
```

**Response** `200 OK`

```json
{
  "tripId": 1,
  "members": [
    { "memberId": 1, "name": "김철수", "role": "LEADER" },
    { "memberId": 2, "name": "이영희", "role": "MEMBER" },
    { "memberId": 3, "name": "박민수", "role": "MEMBER" }
  ]
}
```

#### 멤버 제거

```
DELETE /trips/{tripId}/members/{memberId}
```

**Response** `204 No Content`

---

### 3.5 모임통장

> **설계 방식**: 여행방 생성 시 모임통장(경비 장부)이 자동 생성됩니다.
> 멤버들은 방장이 안내하는 계좌로 직접 입금하고, 방장이 입금을 확인하여 기록합니다.
> 모아모아는 실제 금융 거래를 처리하지 않으며, 경비 추적 장부 역할을 합니다.

```
여행방 생성 (방장)
    ↓
모임통장(경비 장부) 자동 생성
    ↓
방장이 입금 안내 (본인 계좌번호 공유)
    ↓
멤버들: 외부 은행 앱으로 직접 입금
    ↓
방장이 모아모아에서 입금 확인 처리 → 자동 기록
```

#### 모임통장 조회

```
GET /trips/{tripId}/group-account
```

**Response** `200 OK`

```json
{
  "tripId": 1,
  "goalAmount": 1500000,
  "currentAmount": 850000,
  "progress": 56.7,
  "hostName": "김철수",
  "depositAccountInfo": "국민은행 110-XXX-XXXXXX (김철수)",
  "contributions": [
    { "memberId": 1, "name": "김철수", "amount": 300000 },
    { "memberId": 2, "name": "이영희", "amount": 300000 },
    { "memberId": 3, "name": "박민수", "amount": 250000 }
  ]
}
```

> `depositAccountInfo`: 방장이 설정한 입금 안내 계좌 정보.
> `contributions`: 방장이 확인 처리한 멤버별 납입 기록 (모아모아 DB).

#### 모임통장 설정/수정

```
PATCH /trips/{tripId}/group-account
```

**Request Body**

```json
{
  "goalAmount": 2000000,
  "depositAccountInfo": "국민은행 110-XXX-XXXXXX (김철수)"
}
```

**Response** `200 OK`

```json
{
  "tripId": 1,
  "goalAmount": 2000000,
  "currentAmount": 850000,
  "progress": 42.5,
  "depositAccountInfo": "국민은행 110-XXX-XXXXXX (김철수)"
}
```

#### 입금 확인 처리 (방장)

> 멤버가 외부 은행으로 입금한 후, 방장이 확인하여 기록합니다.

```
POST /trips/{tripId}/group-account/deposits
```

**Request Body**

```json
{
  "memberId": 2,
  "amount": 300000,
  "memo": "8월 경비"
}
```

**Response** `201 Created`

```json
{
  "depositId": 1,
  "tripId": 1,
  "memberId": 2,
  "name": "이영희",
  "amount": 300000,
  "memo": "8월 경비",
  "confirmedAt": "2026-08-24T11:00:00"
}
```

#### 입금 내역 조회

```
GET /trips/{tripId}/group-account/deposits
```

**Response** `200 OK`

```json
{
  "tripId": 1,
  "deposits": [
    {
      "depositId": 1,
      "memberId": 1,
      "name": "김철수",
      "amount": 300000,
      "memo": "8월 경비",
      "confirmedAt": "2026-08-24T11:00:00"
    },
    {
      "depositId": 2,
      "memberId": 2,
      "name": "이영희",
      "amount": 300000,
      "memo": "8월 경비",
      "confirmedAt": "2026-08-24T12:00:00"
    }
  ]
}
```

#### 출금 기록 (방장)

> 모임통장에서 경비를 사용하거나 환불할 때 방장이 기록합니다.

```
POST /trips/{tripId}/group-account/withdrawals
```

**Request Body**

```json
{
  "toMemberId": 2,
  "amount": 30000,
  "memo": "여행 정산 환불"
}
```

**Response** `201 Created`

```json
{
  "withdrawalId": 1,
  "memberId": 2,
  "memberName": "이영희",
  "amount": 30000,
  "remainBalance": 820000,
  "memo": "여행 정산 환불",
  "confirmedAt": "2026-08-24T15:00:00"
}
```

#### 방장 변경

```
PATCH /trips/{tripId}/group-account/host
```

**Request Body**

```json
{
  "newHostMemberId": 2
}
```

**Response** `200 OK`

```json
{
  "tripId": 1,
  "previousHostId": 1,
  "newHostId": 2,
  "message": "방장이 변경되었습니다."
}
```

---

### 3.6 지출 기록

> 여행 중 발생하는 지출을 기록합니다.
> 수동 입력이 기본이며, 지출 기록은 정산의 근거 데이터가 됩니다.

#### 지출 등록

```
POST /trips/{tripId}/expenses
```

**Request Body**

```json
{
  "title": "오사카 라멘",
  "amount": 4500,
  "currency": "JPY",
  "category": "FOOD",
  "paidBy": 1,
  "splitType": "EQUAL",
  "participants": [1, 2, 3],
  "memo": "도톤보리 이치란 라멘"
}
```

> `category`: FOOD, TRANSPORT, ACCOMMODATION, ACTIVITY, SHOPPING, ETC
> `splitType`: EQUAL (균등), CUSTOM (직접 입력), NONE (정산 안 함)
> `paidBy`: 실제 결제한 멤버 ID

**Response** `201 Created`

```json
{
  "expenseId": 1,
  "tripId": 1,
  "title": "오사카 라멘",
  "amount": 4500,
  "currency": "JPY",
  "category": "FOOD",
  "paidBy": { "memberId": 1, "name": "김철수" },
  "splitType": "EQUAL",
  "splits": [
    { "memberId": 1, "amount": 1500 },
    { "memberId": 2, "amount": 1500 },
    { "memberId": 3, "amount": 1500 }
  ],
  "createdAt": "2026-10-02T12:30:00"
}
```

#### 지출 목록 조회

```
GET /trips/{tripId}/expenses
```

**Query Parameters**

| Param    | Type   | Required | Description |
|----------|--------|----------|-------------|
| category | String | N        | 카테고리 필터 |
| page     | int    | N        | 페이지 번호 |
| size     | int    | N        | 페이지 크기 |

**Response** `200 OK`

```json
{
  "tripId": 1,
  "expenses": [
    {
      "expenseId": 1,
      "title": "오사카 라멘",
      "amount": 4500,
      "currency": "JPY",
      "category": "FOOD",
      "paidByName": "김철수",
      "participantCount": 3,
      "createdAt": "2026-10-02T12:30:00"
    },
    {
      "expenseId": 2,
      "title": "지하철 패스",
      "amount": 2800,
      "currency": "JPY",
      "category": "TRANSPORT",
      "paidByName": "이영희",
      "participantCount": 3,
      "createdAt": "2026-10-02T09:00:00"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 2
}
```

#### 지출 수정

```
PATCH /trips/{tripId}/expenses/{expenseId}
```

**Request Body**

```json
{
  "title": "오사카 라멘 (이치란)",
  "amount": 5400
}
```

**Response** `200 OK`

#### 지출 삭제

```
DELETE /trips/{tripId}/expenses/{expenseId}
```

**Response** `204 No Content`

> 지출 등록자 또는 방장만 삭제 가능.

---

### 3.7 예산 대시보드

> 모임통장 잔액, 지출 현황, 카테고리별 지출 비율을 한눈에 보여줍니다.
> AI 예산 추천과 연동하여 추천 예산 대비 실제 지출을 비교할 수 있습니다.

#### 대시보드 조회

```
GET /trips/{tripId}/dashboard
```

**Response** `200 OK`

```json
{
  "tripId": 1,
  "title": "오사카 여행",
  "budget": {
    "goalAmount": 1500000,
    "currentAmount": 850000,
    "progress": 56.7
  },
  "spending": {
    "totalSpent": 320000,
    "remainBudget": 530000,
    "byCategory": [
      { "category": "FOOD", "amount": 150000, "percentage": 46.9 },
      { "category": "TRANSPORT", "amount": 80000, "percentage": 25.0 },
      { "category": "ACTIVITY", "amount": 50000, "percentage": 15.6 },
      { "category": "SHOPPING", "amount": 40000, "percentage": 12.5 }
    ],
    "byMember": [
      { "memberId": 1, "name": "김철수", "totalPaid": 180000 },
      { "memberId": 2, "name": "이영희", "totalPaid": 90000 },
      { "memberId": 3, "name": "박민수", "totalPaid": 50000 }
    ]
  },
  "settlement": {
    "totalExpenses": 5,
    "unsettledCount": 2,
    "unsettledAmount": 45000
  }
}
```

> `budget`: 모임통장 경비 장부 기준.
> `spending`: 모아모아 DB에서 지출 기록 집계.
> `settlement`: 모아모아 DB에서 미정산 건수 집계.

#### 여행별 환율 조회

```
GET /trips/{tripId}/exchange-rate
```

**Response** `200 OK`

```json
{
  "tripId": 1,
  "destination": "일본",
  "currency": "JPY",
  "currentRate": 9.12,
  "rateChange": -0.03,
  "updatedAt": "2026-08-24T10:00:00"
}
```

> 외부 환율 API를 호출하여 조회.

---

### 3.8 추억 기록

> 여행 중 사진과 메모를 타임라인 형태로 기록합니다.
> 여행 멤버 전원이 조회할 수 있으며, 여행 후 추억을 돌아볼 수 있습니다.

#### 기록 작성

```
POST /trips/{tripId}/memories
```

**Request Body** (`multipart/form-data`)

| Field   | Type           | Required | Description |
|---------|----------------|----------|-------------|
| photos  | MultipartFile[] | N        | 사진 파일 (최대 5장) |
| content | String         | N        | 메모/일기 |
| location | String        | N        | 장소명 |

**Response** `201 Created`

```json
{
  "memoryId": 1,
  "tripId": 1,
  "author": { "memberId": 1, "name": "김철수" },
  "content": "도톤보리에서 타코야키 먹는 중!",
  "location": "도톤보리",
  "photos": [
    { "photoId": 1, "url": "https://storage.moamoa.com/memories/1/photo1.jpg" }
  ],
  "createdAt": "2026-10-02T18:30:00"
}
```

#### 기록 목록 조회 (타임라인)

```
GET /trips/{tripId}/memories
```

**Query Parameters**

| Param | Type | Required | Description |
|-------|------|----------|-------------|
| page  | int  | N        | 페이지 번호 |
| size  | int  | N        | 페이지 크기 (기본 20) |

**Response** `200 OK`

```json
{
  "tripId": 1,
  "memories": [
    {
      "memoryId": 2,
      "author": { "memberId": 2, "name": "이영희" },
      "content": "오사카성 도착! 날씨 최고",
      "location": "오사카성",
      "thumbnailUrl": "https://storage.moamoa.com/memories/2/thumb.jpg",
      "photoCount": 3,
      "createdAt": "2026-10-03T10:00:00"
    },
    {
      "memoryId": 1,
      "author": { "memberId": 1, "name": "김철수" },
      "content": "도톤보리에서 타코야키 먹는 중!",
      "location": "도톤보리",
      "thumbnailUrl": "https://storage.moamoa.com/memories/1/thumb.jpg",
      "photoCount": 1,
      "createdAt": "2026-10-02T18:30:00"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 2
}
```

#### 기록 상세 조회

```
GET /trips/{tripId}/memories/{memoryId}
```

**Response** `200 OK`

```json
{
  "memoryId": 1,
  "tripId": 1,
  "author": { "memberId": 1, "name": "김철수" },
  "content": "도톤보리에서 타코야키 먹는 중!",
  "location": "도톤보리",
  "photos": [
    { "photoId": 1, "url": "https://storage.moamoa.com/memories/1/photo1.jpg" }
  ],
  "createdAt": "2026-10-02T18:30:00"
}
```

#### 기록 삭제

```
DELETE /trips/{tripId}/memories/{memoryId}
```

**Response** `204 No Content`

> 작성자 또는 방장만 삭제 가능.

---

### 3.9 정산

#### 정산 생성

```
POST /trips/{tripId}/settlements
```

**Request Body**

```json
{
  "title": "저녁 식사",
  "totalAmount": 90000,
  "currency": "KRW",
  "paidBy": 1,
  "splitType": "EQUAL",
  "participants": [1, 2, 3]
}
```

**Response** `201 Created`

```json
{
  "settlementId": 1,
  "title": "저녁 식사",
  "totalAmount": 90000,
  "paidBy": { "memberId": 1, "name": "김철수" },
  "splits": [
    { "memberId": 1, "amount": 30000, "status": "PAID" },
    { "memberId": 2, "amount": 30000, "status": "PENDING" },
    { "memberId": 3, "amount": 30000, "status": "PENDING" }
  ]
}
```

#### 정산 목록 조회

```
GET /trips/{tripId}/settlements
```

**Response** `200 OK`

```json
{
  "tripId": 1,
  "settlements": [
    {
      "settlementId": 1,
      "title": "저녁 식사",
      "totalAmount": 90000,
      "paidByName": "김철수",
      "pendingCount": 2,
      "createdAt": "2026-08-24T19:00:00"
    }
  ]
}
```

#### 정산 완료 처리

```
PATCH /trips/{tripId}/settlements/{settlementId}/splits/{memberId}
```

**Request Body**

```json
{
  "status": "PAID"
}
```

**Response** `200 OK`

#### 정산 요약 (누가 누구에게 얼마)

```
GET /trips/{tripId}/settlements/summary
```

**Response** `200 OK`

```json
{
  "tripId": 1,
  "transfers": [
    { "from": "이영희", "to": "김철수", "amount": 45000 },
    { "from": "박민수", "to": "김철수", "amount": 30000 }
  ]
}
```

---

### 3.10 알림

#### 알림 목록 조회

```
GET /notifications
```

**Response** `200 OK`

```json
{
  "notifications": [
    {
      "notificationId": 1,
      "type": "EXCHANGE_RATE",
      "title": "엔화 환율 하락",
      "message": "JPY 환율이 9.05원으로 하락했습니다.",
      "isRead": false,
      "createdAt": "2026-08-24T09:00:00"
    },
    {
      "notificationId": 2,
      "type": "GROUP_ACCOUNT",
      "title": "모임통장 입금 확인",
      "message": "이영희님의 300,000원 입금이 확인되었습니다.",
      "isRead": true,
      "createdAt": "2026-08-24T08:30:00"
    }
  ]
}
```

#### 알림 읽음 처리

```
PATCH /notifications/{notificationId}/read
```

**Response** `200 OK`

#### 환율 알림 설정

```
POST /notifications/exchange-rate-alerts
```

**Request Body**

```json
{
  "targetCurrency": "JPY",
  "targetRate": 9.00,
  "condition": "BELOW"
}
```

**Response** `201 Created`

```json
{
  "alertId": 1,
  "targetCurrency": "JPY",
  "targetRate": 9.00,
  "condition": "BELOW",
  "createdAt": "2026-08-24T10:00:00"
}
```

#### 환율 알림 목록 조회

```
GET /notifications/exchange-rate-alerts
```

**Response** `200 OK`

```json
{
  "alerts": [
    {
      "alertId": 1,
      "targetCurrency": "JPY",
      "targetRate": 9.00,
      "condition": "BELOW",
      "isActive": true
    }
  ]
}
```

#### 환율 알림 삭제

```
DELETE /notifications/exchange-rate-alerts/{alertId}
```

**Response** `204 No Content`

---

### 3.11 AI 서비스

> AI 기능의 구현 우선순위:
> - **P1 (필수)**: 여행 예산 AI 추천
> - **P2 (권장)**: 환율 타이밍 AI 알림
> - **P3 (선택)**: AI 챗봇 (경비 도우미)

#### 3.11.1 여행 예산 AI 추천 [P1]

여행지, 일수, 인원 기반으로 카테고리별 예산을 추천합니다.

##### 예산 추천 요청

```
POST /trips/{tripId}/ai/budget-recommend
```

**Request Body**

```json
{
  "destination": "일본",
  "city": "오사카",
  "duration": 5,
  "memberCount": 3,
  "travelStyle": "STANDARD"
}
```

> `travelStyle`: BUDGET, STANDARD, PREMIUM

**Response** `200 OK`

```json
{
  "tripId": 1,
  "recommendation": {
    "totalBudget": 2700000,
    "perPerson": 900000,
    "currency": "KRW",
    "breakdown": [
      { "category": "ACCOMMODATION", "label": "숙소", "amount": 450000, "description": "3성급 호텔 기준, 1박 약 90,000원" },
      { "category": "FOOD", "label": "식비", "amount": 300000, "description": "1일 3식 기준, 1인 약 20,000원" },
      { "category": "TRANSPORT", "label": "교통", "amount": 150000, "description": "교통패스 + 택시비 포함" },
      { "category": "ACTIVITY", "label": "관광/액티비티", "amount": 120000, "description": "입장료, 체험 등" },
      { "category": "SHOPPING", "label": "쇼핑", "amount": 100000, "description": "기념품, 개인 쇼핑" },
      { "category": "ETC", "label": "기타", "amount": 80000, "description": "통신, 보험, 비상금 등" }
    ],
    "tips": [
      "오사카 주유패스(1일권 약 2,800엔)를 추천합니다",
      "도톤보리 주변 식당은 현금 결제 시 할인이 많습니다"
    ]
  },
  "generatedAt": "2026-08-24T10:00:00"
}
```

> 내부적으로 외부 AI API (Claude API 등)를 호출하여 추천 생성.

##### 예산 추천 반영

```
POST /trips/{tripId}/ai/budget-recommend/apply
```

**Request Body**

```json
{
  "totalBudget": 2700000
}
```

**Response** `200 OK`

```json
{
  "tripId": 1,
  "previousBudget": 1500000,
  "newBudget": 2700000,
  "appliedAt": "2026-08-24T10:05:00"
}
```

> 추천 예산을 여행의 목표 금액(budget)에 반영.

---

#### 3.11.2 환율 타이밍 AI 알림 [P2]

환율 추세를 분석하여 최적 환전 시점을 추천합니다.

##### 환율 분석 조회

```
GET /ai/exchange-rate-analysis
```

**Query Parameters**

| Param          | Type   | Required | Description          |
|----------------|--------|----------|----------------------|
| targetCurrency | String | Y        | 분석 대상 통화 (JPY 등) |
| period         | String | N        | 분석 기간 (7D, 1M, 3M, 기본 1M) |

**Response** `200 OK`

```json
{
  "targetCurrency": "JPY",
  "period": "1M",
  "currentRate": 9.12,
  "analysis": {
    "minRate": 8.95,
    "maxRate": 9.45,
    "avgRate": 9.20,
    "trend": "FALLING",
    "percentile": 15,
    "recommendation": "BUY",
    "confidence": "HIGH",
    "message": "현재 엔화 환율이 1개월 내 하위 15%입니다. 환전하기 좋은 시점입니다."
  },
  "analyzedAt": "2026-08-24T10:00:00"
}
```

> `trend`: RISING, FALLING, STABLE
> `recommendation`: BUY (지금 환전 추천), HOLD (대기 추천), NEUTRAL (중립)
> `confidence`: HIGH, MEDIUM, LOW
> `percentile`: 분석 기간 내 현재 환율의 위치 (낮을수록 저렴)

##### 환율 타이밍 알림 설정

```
POST /ai/exchange-rate-analysis/alerts
```

**Request Body**

```json
{
  "targetCurrency": "JPY",
  "enabled": true
}
```

**Response** `201 Created`

```json
{
  "alertId": 1,
  "targetCurrency": "JPY",
  "enabled": true,
  "message": "엔화 환율이 적정 수준 이하로 떨어지면 알림을 보내드립니다.",
  "createdAt": "2026-08-24T10:00:00"
}
```

> AI가 주기적으로 환율을 분석하고, 최적 시점에 푸시 알림 발송.

---

#### 3.11.3 AI 챗봇 — 경비 도우미 [P3]

자연어로 여행 경비 관련 질문을 하면 서비스 데이터를 기반으로 답변합니다.

##### 챗봇 메시지 전송

```
POST /ai/chat
```

**Request Body**

```json
{
  "tripId": 1,
  "message": "우리 여행 경비 얼마나 모았어?"
}
```

**Response** `200 OK`

```json
{
  "chatId": "uuid-1234",
  "tripId": 1,
  "userMessage": "우리 여행 경비 얼마나 모았어?",
  "aiResponse": "현재 85만원 모았고, 목표 150만원까지 65만원 남았어요. 멤버 3명 기준 1인당 약 21만원씩 추가하면 목표 달성입니다. 김철수님이 30만원, 이영희님이 30만원, 박민수님이 25만원 납입했어요.",
  "respondedAt": "2026-08-24T10:00:00"
}
```

> **지원 질의 유형:**
> - 경비 현황: "얼마나 모았어?", "누가 제일 많이 냈어?"
> - 환율 관련: "지금 엔화 환전하는 게 좋아?"
> - 예산 관련: "오사카 4박 5일 예산 얼마면 돼?", "식비를 줄이고 싶어"
> - 정산 관련: "정산 아직 안 한 사람 누구야?", "내가 얼마 내야 해?"

##### 챗봇 대화 내역 조회

```
GET /ai/chat/history
```

**Query Parameters**

| Param  | Type | Required | Description |
|--------|------|----------|-------------|
| tripId | Long | N        | 여행 ID (없으면 전체) |
| page   | int  | N        | 페이지 번호 |
| size   | int  | N        | 페이지 크기 |

**Response** `200 OK`

```json
{
  "history": [
    {
      "chatId": "uuid-1234",
      "tripId": 1,
      "userMessage": "우리 여행 경비 얼마나 모았어?",
      "aiResponse": "현재 85만원 모았고...",
      "respondedAt": "2026-08-24T10:00:00"
    },
    {
      "chatId": "uuid-1235",
      "tripId": 1,
      "userMessage": "지금 엔화 환전하는 게 좋아?",
      "aiResponse": "현재 엔화 환율은 9.12원으로...",
      "respondedAt": "2026-08-24T10:05:00"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 2
}
```

> **내부 처리 흐름:**
> 1. 사용자 메시지 수신
> 2. tripId 기반으로 관련 데이터 조회 (모임통장, 정산, 환율 등)
> 3. 조회된 데이터를 컨텍스트로 AI API에 전달
> 4. AI 응답을 chat_history에 저장 후 반환

---

## 4. 데이터 저장 구조

### 모아모아 DB

```
member                     -- 회원 (소셜 로그인)
├── id
├── email
├── name
├── nickname
├── profile_image
├── provider               -- kakao, google, naver 등
├── provider_id            -- 소셜 서비스의 고유 ID
└── created_at

trip                       -- 여행방
├── id
├── trip_name
├── destination
├── description
├── currency               -- 여행 통화 (JPY, USD 등)
├── start_date
├── end_date
├── host_id                -- 방장 (member FK)
├── join_code              -- 초대 코드
├── join_code_expired_at
├── max_members
└── created_at

trip_member                -- 여행 멤버
├── id
├── trip_id
├── member_id
└── role                   -- LEADER, MEMBER

group_account              -- 모임통장 (경비 장부)
├── id
├── trip_id
├── deposit_account_info   -- 입금 안내 계좌 정보 (방장이 설정, 텍스트)
└── goal_amount
-- current_amount는 저장하지 않음 (파생 값)
-- 잔액 = SUM(contribution.amount) - SUM(withdrawal.amount)
-- 결정 근거: docs/decisions/0003-모임통장-잔액-파생값.md

contribution               -- 멤버별 납입 기록 (방장이 확인 처리)
├── id
├── group_account_id
├── member_id
├── amount
├── memo
└── confirmed_at

withdrawal                 -- 출금 기록 (방장이 기록)
├── id
├── group_account_id
├── to_member_id           -- 환불 대상 (nullable)
├── amount
├── memo
└── confirmed_at

trip_budget_category        -- 카테고리별 예산
├── id
├── trip_id
├── category               -- ACCOMMODATION, FOOD, TRANSPORT, ACTIVITY, SHOPPING, ETC
└── amount

trip_itinerary             -- 여행 일정
├── id
├── trip_id
├── day                    -- Day 1, 2, 3...
├── date
├── title
└── created_at

trip_itinerary_plan        -- 일정별 계획
├── id
├── itinerary_id
├── time
├── place
└── memo

expense                    -- 지출 기록
├── id
├── trip_id
├── title
├── amount
├── currency
├── category               -- FOOD, TRANSPORT, ACCOMMODATION, ACTIVITY, SHOPPING, ETC
├── paid_by                -- 결제한 멤버 ID
├── split_type             -- EQUAL, CUSTOM, NONE
├── memo
└── created_at

expense_split              -- 지출 분할 내역
├── id
├── expense_id
├── member_id
└── amount

memory                     -- 추억 기록
├── id
├── trip_id
├── author_id              -- 작성자 (member FK)
├── content                -- 메모/일기
├── location               -- 장소명
└── created_at

memory_photo               -- 추억 사진
├── id
├── memory_id
├── url                    -- S3 저장 URL
├── display_order
└── created_at

settlement                 -- 정산 요약 (지출 기록 기반 자동 계산)
├── id
├── trip_id
├── status                 -- PENDING, COMPLETED
└── created_at

settlement_transfer        -- 정산 이체 내역
├── id
├── settlement_id
├── from_member_id
├── to_member_id
├── amount
└── status                 -- PENDING, PAID

notification
├── id
├── member_id
├── type                   -- GROUP_ACCOUNT, TRIP, SETTLEMENT, EXPENSE, EXCHANGE_RATE
├── title
├── message
├── is_read
└── created_at

exchange_rate_alert
├── id
├── member_id
├── target_currency
├── target_rate
├── condition              -- BELOW, ABOVE
└── is_active

budget_recommendation      -- AI 예산 추천 이력 [P1]
├── id
├── trip_id
├── total_budget
├── per_person
├── breakdown              -- JSON (카테고리별 금액)
├── travel_style           -- BUDGET, STANDARD, PREMIUM
└── created_at

exchange_rate_analysis_alert -- AI 환율 타이밍 알림 설정 [P2]
├── id
├── member_id
├── target_currency
├── enabled
└── created_at

chat_history               -- AI 챗봇 대화 이력 [P3]
├── id (uuid)
├── member_id
├── trip_id
├── user_message
├── ai_response
└── responded_at
```

---

## 5. 호출 흐름

### 여행방 생성 + 모임통장 자동 생성

```
[프론트] "오사카 여행방 만들기"
    │
    ▼
[모아모아] POST /trips
    │
    ├── 1. 여행방 생성 (모아모아 DB)
    │
    ├── 2. 모임통장(경비 장부) 자동 생성 (모아모아 DB)
    │
    └── 3. 응답 반환 (여행방 정보)
```

### 모임통장 입금 (방장이 확인 처리)

```
[멤버] 외부 은행 앱으로 방장 안내 계좌에 30만원 입금
    │
    ▼
[멤버 or 방장] 모아모아 앱에서 입금 사실 알림
    │
    ▼
[방장] POST /trips/1/group-account/deposits
    │
    ├── 1. 입금 확인 처리 (모아모아 DB)
    │      { memberId: 2, amount: 300000, memo: "8월 경비" }
    │
    ├── 2. contribution 기록 저장
    │
    ├── 3. 모임통장 잔액 갱신
    │
    └── 4. 해당 멤버에게 입금 확인 알림 발송
```

### 지출 기록 → 정산

```
[프론트] "라멘 4500엔, 내가 결제, 3명 정산"
    │
    ▼
[모아모아] POST /trips/1/expenses
    │
    ├── 1. 지출 기록 저장 (모아모아 DB)
    │      { title: "라멘", amount: 4500, currency: JPY, paidBy: 1, participants: [1,2,3] }
    │
    ├── 2. 자동 분할 계산 (4500 ÷ 3 = 1500엔/인)
    │
    ├── 3. expense_split 저장
    │
    └── 4. 대시보드 데이터 갱신
```

### 정산 환불 (여행 후)

```
[프론트] "정산 확인하기"
    │
    ▼
[모아모아] 지출 기록 기반 정산 계산
    │      → B가 A에게 3만원, C가 A에게 2만원
    │
    ├── 1. 정산 요약 표시 (누가 누구에게 얼마)
    │
    ├── 2. 멤버들이 외부 은행으로 직접 송금
    │
    ├── 3. 방장이 정산 완료 확인 처리
    │      PATCH /trips/1/settlements/{id}/splits/{memberId}
    │
    └── 4. settlement_transfer 상태 PAID로 변경
```

### AI 예산 추천 [P1]

```
[프론트] "예산 추천받기" (오사카, 5일, 3명, STANDARD)
    │
    ▼
[모아모아] POST /trips/1/ai/budget-recommend
    │
    ├── 1. 여행 정보 조회 (모아모아 DB)
    │
    ├── 2. 외부 AI API 호출 (Claude API 등)
    │      프롬프트: 여행지/일수/인원/스타일 + 기존 사용자 데이터
    │
    ├── 3. AI 응답 파싱 → 카테고리별 예산 구성
    │
    ├── 4. budget_recommendation에 저장 (모아모아 DB)
    │
    └── 5. 응답 반환
```

### AI 챗봇 [P3]

```
[프론트] "우리 여행 경비 얼마나 모았어?"
    │
    ▼
[모아모아] POST /ai/chat
    │
    ├── 1. tripId 기반 관련 데이터 수집
    │      ├── 모임통장 현황 (모아모아 DB)
    │      ├── 멤버별 납입 내역 (모아모아 DB)
    │      ├── 지출 기록 (모아모아 DB)
    │      ├── 정산 현황 (모아모아 DB)
    │      └── 현재 환율 (외부 환율 API)
    │
    ├── 2. 수집된 데이터를 컨텍스트로 AI API 호출
    │
    ├── 3. AI 응답 수신
    │
    ├── 4. chat_history에 저장 (모아모아 DB)
    │
    └── 5. 응답 반환
```
