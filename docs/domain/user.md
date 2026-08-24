# User (회원)

## 정의
서비스의 유저 정보를 담은 도메인   
일반적인 사용자뿐 아니라 점주(가게를 운영하는 유저), 관리자까지 모두 하나의 User 엔티티가 `role`로 구분해서 표현한다.

## 특징
- `role`(USER / OWNER / ADMIN)로 권한을 구분한다. 각 Role에 맞게 유저가 접근해야할 API, 점주가 접근해야할 API, Owner가 접근해야할 API를 나누어서 접근할 수 있도록 하고 Role에 맞게 @PreAuthorized 및 Service 계층에서 검증한다.
  - Store/Product 등록은 `role = OWNER,ADMIN`만 가능하도록
  - 점주 및 유저들의 관리는 `role = ADMIN`
  - 서비스를 이용하는 것은 `role = USER`
- `status`(ACTIVE / WITHDRAWN / BANNED)로 계정 상태를 관리한다.
- 이메일 인증, 비밀번호 재설정 흐름을 가진다 (회원 도메인의 기본 기능).
- 일반 USER가 OWNER로 전환하는 절차가 있으며, MVP에서는 사업자등록번호만 받고 즉시 승인한다 (실제 인증 여부는 Store 쪽 `ownerVerified` 필드가 담당).
- 거의 모든 다른 도메인이 `user_id`로 이 도메인을 참조하는, 프로젝트에서 가장 많이 참조되는 "루트" 성격의 도메인이다.
- `user_id`는 UUID로 한다.

## 테이블 정의

### users

`user`는 PostgreSQL 등에서 예약어와 충돌할 수 있어 테이블명은 복수형 `users`로 한다.

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 (프로젝트 전역 규칙에 따라 UUID 사용) |
| email | VARCHAR(255) | NOT NULL, UNIQUE | 로그인 아이디로 사용 |
| password | VARCHAR(255) | NOT NULL | 비밀번호 해시(BCrypt) |
| nickname | VARCHAR(20) | NOT NULL | 닉네임 |
| role | VARCHAR(20) | NOT NULL, DEFAULT 'USER' | USER / OWNER / ADMIN |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'ACTIVE' | ACTIVE / WITHDRAWN / BANNED |
| email_verified | BOOLEAN | NOT NULL, DEFAULT FALSE | 이메일 인증 여부 |
| created_at | TIMESTAMP | NOT NULL | 생성 시각 |
| updated_at | TIMESTAMP | NOT NULL | 수정 시각 |

- 인덱스/제약: `uk_users_email` — UNIQUE(email)

```sql
CREATE TABLE users (
    id UUID PRIMARY KEY,
    email VARCHAR(255) NOT NULL,
    password VARCHAR(255) NOT NULL,
    nickname VARCHAR(20) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'USER',
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    email_verified BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL,
    CONSTRAINT uk_users_email UNIQUE (email)
);
```

## 관련 도메인
Store(소유), Address, Wishlist, Rating, Cart, Order, Point, Coupon, Follow, Notification, Report — 대부분의 커머스 도메인이 User를 참조한다.

## MSA 분리 시 소속 (예상)
Commerce Service 내 Membership 영역. 인증/인가 로직이 커지면 별도 Auth Service로 더 쪼개질 수 있다.
