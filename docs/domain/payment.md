# Payment / PaymentTransaction (결제)

## 정의
결제 요청부터 승인/취소/환불까지의 상태를 가지는, 결제 도메인의 핵심 엔티티. `PaymentTransaction`은 Payment의 상태 변경 이력(원장)이다.

## 특징
- `status`(READY / APPROVED / CANCELED / FAILED)를 가지며, 상태 전이는 Service 계층에서만 검증·변경한다 (Controller/Repository에서 직접 상태를 바꾸지 않는다).
- `APPROVED` 이후에만 취소/환불이 가능하다.
- `idempotency_key`(커머스 측 `Order.id`)로 중복 결제 요청을 방지한다.
- `pg_code`, `pg_transaction_id`로 실제 PG사와의 매핑 정보를 보관한다.
- `PaymentTransaction`은 Payment의 모든 상태 변경을 append-only로 기록하는 이력 테이블이다.

## 테이블 정의

### payments

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| merchant_id | UUID | NOT NULL, FK → merchants.id | |
| order_id | UUID | NOT NULL | 커머스 Order 참조. **FK 없음** (도메인 경계 분리 원칙) |
| amount | BIGINT | NOT NULL | |
| currency | VARCHAR(3) | NOT NULL, DEFAULT 'KRW' | |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'READY' | READY / APPROVED / CANCELED / FAILED |
| pg_code | VARCHAR(20) | | |
| pg_transaction_id | VARCHAR(100) | | |
| idempotency_key | VARCHAR(100) | NOT NULL, UNIQUE | 커머스 Order.id를 그대로 사용 |
| created_at | TIMESTAMP | NOT NULL | |
| updated_at | TIMESTAMP | NOT NULL | |

- 제약: `uk_payments_idempotency_key` — UNIQUE(idempotency_key)
- 인덱스: `idx_payments_order_id`, `idx_payments_merchant_id`

### payment_transactions

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| payment_id | UUID | NOT NULL, FK → payments.id | |
| status | VARCHAR(20) | NOT NULL | 변경된 상태 |
| message | VARCHAR(500) | | |
| created_at | TIMESTAMP | NOT NULL | |

- 인덱스: `idx_payment_transactions_payment_id`
- append-only (UPDATE/DELETE 하지 않음)

```sql
CREATE TABLE payments (
    id UUID PRIMARY KEY,
    merchant_id UUID NOT NULL REFERENCES merchants(id),
    order_id UUID NOT NULL,
    amount BIGINT NOT NULL,
    currency VARCHAR(3) NOT NULL DEFAULT 'KRW',
    status VARCHAR(20) NOT NULL DEFAULT 'READY',
    pg_code VARCHAR(20),
    pg_transaction_id VARCHAR(100),
    idempotency_key VARCHAR(100) NOT NULL,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL,
    CONSTRAINT uk_payments_idempotency_key UNIQUE (idempotency_key)
);
CREATE INDEX idx_payments_order_id ON payments(order_id);
CREATE INDEX idx_payments_merchant_id ON payments(merchant_id);

CREATE TABLE payment_transactions (
    id UUID PRIMARY KEY,
    payment_id UUID NOT NULL REFERENCES payments(id),
    status VARCHAR(20) NOT NULL,
    message VARCHAR(500),
    created_at TIMESTAMP NOT NULL
);
CREATE INDEX idx_payment_transactions_payment_id ON payment_transactions(payment_id);
```

## 관련 도메인
Merchant, PaymentMethod, Webhook, (커머스 측) Order.

## MSA 분리 시 소속 (예상)
Payment Service — 이 프로젝트의 최종 목표(모놀리식 → MSA 전환)에서 핵심이 되는 분리 대상이다.
