# Store (가게)

## 정의
점주(`role = OWNER`인 User)가 운영하며 Product를 등록해 판매하는 주체.

## 특징
- `owner_user_id`로 특정 User에 소속된다.
- `businessRegistrationNumber` + `ownerVerified` 필드로 점주 인증 여부를 관리한다. MVP는 자동 승인(`ownerVerified = true`)이며, 이후 실제 서류 심사로 확장할 수 있게 필드를 미리 준비해둔다.
- `status`(OPEN / CLOSED / SUSPENDED)로 영업 상태를 관리한다.
- `latitude` / `longitude`를 가져 위치기반 "내 주변 가게" 검색을 지원한다.
- `average_rating` / `rating_count`는 Rating 도메인의 값을 비정규화해서 캐싱한 필드다 (매번 집계하지 않기 위한 성능 목적).
- 결제 도메인의 "가맹점(Merchant)" 단위와 대응되는 개념이다 — 체크아웃 시 Order가 Store 단위로 분리 생성되는 이유가 여기 있다.

## 테이블 정의

### stores

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| owner_user_id | UUID | NOT NULL, FK → users.id | 점주 |
| name | VARCHAR(100) | NOT NULL | 가게명 |
| description | VARCHAR(1000) | | 소개 |
| business_registration_number | VARCHAR(20) | | 사업자등록번호 |
| owner_verified | BOOLEAN | NOT NULL, DEFAULT FALSE | 점주 인증 여부 (MVP는 등록 시 즉시 TRUE) |
| category_id | UUID | FK → categories.id | 분류 (Phase 6 이전엔 NULL 허용) |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'OPEN' | OPEN / CLOSED / SUSPENDED |
| latitude | DECIMAL(10,7) | | 위도 |
| longitude | DECIMAL(10,7) | | 경도 |
| average_rating | DECIMAL(3,2) | NOT NULL, DEFAULT 0 | 평균 별점 캐시 |
| rating_count | INTEGER | NOT NULL, DEFAULT 0 | 별점 개수 캐시 |
| created_at | TIMESTAMP | NOT NULL | |
| updated_at | TIMESTAMP | NOT NULL | |

- 인덱스: `idx_stores_owner_user_id`, `idx_stores_category_id`

```sql
CREATE TABLE stores (
    id UUID PRIMARY KEY,
    owner_user_id UUID NOT NULL REFERENCES users(id),
    name VARCHAR(100) NOT NULL,
    description VARCHAR(1000),
    business_registration_number VARCHAR(20),
    owner_verified BOOLEAN NOT NULL DEFAULT FALSE,
    category_id UUID,
    status VARCHAR(20) NOT NULL DEFAULT 'OPEN',
    latitude DECIMAL(10,7),
    longitude DECIMAL(10,7),
    average_rating DECIMAL(3,2) NOT NULL DEFAULT 0,
    rating_count INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);
CREATE INDEX idx_stores_owner_user_id ON stores(owner_user_id);
CREATE INDEX idx_stores_category_id ON stores(category_id);
```

## 관련 도메인
User(소유주), Product(1:N), Category, Wishlist / Rating / Follow(조회 대상), Order(`store_id`), (결제 도메인의) Merchant.

## MSA 분리 시 소속 (예상)
Commerce Service 내 Catalog 영역.
