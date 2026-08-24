# Point (적립금)

## 정의
유저가 적립하고 사용할 수 있는 사이트 포인트.

## 특징
- `user_point`(현재 잔액) + `point_history`(적립/사용 내역)로 구성된다. 잔액은 조회 성능을 위한 비정규화 값이고, 실제 근거(ground truth)는 history다.
- `type`(EARN / USE)으로 적립과 차감을 구분하며, 어떤 Order에서 발생했는지 `order_id`로 추적할 수 있다.
- 결제 승인 시 적립되고, Order 결제 시 사용(할인)에 반영되어 `Order.used_point_amount`와 연결된다.

## 테이블 정의

### user_points

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| user_id | UUID | PK, FK → users.id | |
| balance | BIGINT | NOT NULL, DEFAULT 0 | 현재 잔액 |
| updated_at | TIMESTAMP | NOT NULL | |

### point_histories

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| user_id | UUID | NOT NULL, FK → users.id | |
| amount | BIGINT | NOT NULL | |
| type | VARCHAR(10) | NOT NULL | EARN / USE |
| reason | VARCHAR(200) | | |
| order_id | UUID | | Order 참조 (FK 없음, soft reference) |
| created_at | TIMESTAMP | NOT NULL | |

- 인덱스: `idx_point_histories_user_id`

```sql
CREATE TABLE user_points (
    user_id UUID PRIMARY KEY REFERENCES users(id),
    balance BIGINT NOT NULL DEFAULT 0,
    updated_at TIMESTAMP NOT NULL
);

CREATE TABLE point_histories (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    amount BIGINT NOT NULL,
    type VARCHAR(10) NOT NULL,
    reason VARCHAR(200),
    order_id UUID,
    created_at TIMESTAMP NOT NULL
);
CREATE INDEX idx_point_histories_user_id ON point_histories(user_id);
```

## 관련 도메인
User, Order.

## MSA 분리 시 소속 (예상)
Commerce Service 내 Membership/Order 영역.
