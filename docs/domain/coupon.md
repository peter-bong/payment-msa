# Coupon (쿠폰)

## 정의
할인 혜택을 제공하는 쿠폰(coupon)과, 유저가 발급받은 쿠폰(user_coupon)을 관리하는 도메인.

## 특징
- `coupon`(쿠폰 원본 정의: 할인 방식, 유효기간)과 `user_coupon`(발급 및 사용 상태)을 분리해, 하나의 쿠폰을 여러 유저가 발급받을 수 있는 구조를 지원한다.
- `discount_type`(FIXED / PERCENT) + `min_order_amount`로 다양한 할인 정책을 표현한다.
- `user_coupon.status`(UNUSED / USED / EXPIRED)로 사용 여부를 관리하고, 사용 시 `used_order_id`로 어떤 주문에 썼는지 추적한다.
- `Order.discount_amount` 계산에 반영된다.

## 테이블 정의

### coupons

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| name | VARCHAR(100) | NOT NULL | |
| discount_type | VARCHAR(10) | NOT NULL | FIXED / PERCENT |
| discount_value | BIGINT | NOT NULL | |
| min_order_amount | BIGINT | NOT NULL, DEFAULT 0 | |
| valid_from | TIMESTAMP | NOT NULL | |
| valid_to | TIMESTAMP | NOT NULL | |
| created_at | TIMESTAMP | NOT NULL | |

### user_coupons

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| user_id | UUID | NOT NULL, FK → users.id | |
| coupon_id | UUID | NOT NULL, FK → coupons.id | |
| status | VARCHAR(10) | NOT NULL, DEFAULT 'UNUSED' | UNUSED / USED / EXPIRED |
| used_order_id | UUID | | Order 참조 (FK 없음, soft reference) |
| issued_at | TIMESTAMP | NOT NULL | |
| used_at | TIMESTAMP | | |

- 인덱스: `idx_user_coupons_user_id`

```sql
CREATE TABLE coupons (
    id UUID PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    discount_type VARCHAR(10) NOT NULL,
    discount_value BIGINT NOT NULL,
    min_order_amount BIGINT NOT NULL DEFAULT 0,
    valid_from TIMESTAMP NOT NULL,
    valid_to TIMESTAMP NOT NULL,
    created_at TIMESTAMP NOT NULL
);

CREATE TABLE user_coupons (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    coupon_id UUID NOT NULL REFERENCES coupons(id),
    status VARCHAR(10) NOT NULL DEFAULT 'UNUSED',
    used_order_id UUID,
    issued_at TIMESTAMP NOT NULL,
    used_at TIMESTAMP
);
CREATE INDEX idx_user_coupons_user_id ON user_coupons(user_id);
```

## 관련 도메인
User, Order.

## MSA 분리 시 소속 (예상)
Commerce Service 내 Order 영역. 프로모션 성격이 강해지면 별도 Promotion Service로 분리될 수 있다.
