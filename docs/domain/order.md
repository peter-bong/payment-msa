# Order / OrderItem (주문)

## 정의
결제 대상이 되는 주문. Cart에서 넘어오거나(체크아웃) 즉시 생성된다(바로구매).

## 특징
- `order`(헤더) + `order_item`(다건 상품)의 1:N 구조다. 한 Order는 반드시 하나의 Store에만 속한다 (가맹점 단위 분리).
- `total_amount`, `discount_amount`, `used_point_amount`를 가지며, 실제 결제(Payment)에 전달되는 금액은 `total_amount - discount_amount - used_point_amount`다.
- `status`(CREATED / PAID / CANCELED)는 Payment 상태와 동기화되는 규칙을 가진다: `Payment.APPROVED` → `Order.PAID`(+ 재고 차감), Payment 실패/취소 → `Order.CANCELED`.
- `order.id`를 Payment 생성 시 `Idempotency-Key`로 사용해 중복 결제를 방지한다.
- 재고 차감은 Order 생성 시점이 아니라 결제 승인 시점에 일어나므로, Order 자체는 재고를 예약하지 않는다. 동시성 이슈는 Product의 낙관적 락으로 방어한다.

## 테이블 정의

### orders

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키. 결제 도메인에 `Idempotency-Key`로 전달됨 |
| user_id | UUID | NOT NULL, FK → users.id | |
| store_id | UUID | NOT NULL, FK → stores.id | |
| address_id | UUID | NOT NULL, FK → addresses.id | |
| total_amount | BIGINT | NOT NULL | |
| discount_amount | BIGINT | NOT NULL, DEFAULT 0 | |
| used_point_amount | BIGINT | NOT NULL, DEFAULT 0 | |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'CREATED' | CREATED / PAID / CANCELED |
| created_at | TIMESTAMP | NOT NULL | |
| updated_at | TIMESTAMP | NOT NULL | |

- 인덱스: `idx_orders_user_id`, `idx_orders_store_id`
- **결제 도메인과의 경계**: `payments` 테이블은 이 `orders.id`를 값으로만 저장하고 FK 제약은 걸지 않는다 (도메인 간 JOIN 최소화 원칙, 추후 MSA 분리 대비).

### order_items

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| order_id | UUID | NOT NULL, FK → orders.id | |
| product_id | UUID | NOT NULL, FK → products.id | |
| quantity | INTEGER | NOT NULL | |
| unit_price | BIGINT | NOT NULL | 주문 시점 단가 (스냅샷) |
| subtotal | BIGINT | NOT NULL | quantity * unit_price |
| created_at | TIMESTAMP | NOT NULL | |

- 인덱스: `idx_order_items_order_id`

```sql
CREATE TABLE orders (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    store_id UUID NOT NULL REFERENCES stores(id),
    address_id UUID NOT NULL REFERENCES addresses(id),
    total_amount BIGINT NOT NULL,
    discount_amount BIGINT NOT NULL DEFAULT 0,
    used_point_amount BIGINT NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'CREATED',
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);
CREATE INDEX idx_orders_user_id ON orders(user_id);
CREATE INDEX idx_orders_store_id ON orders(store_id);

CREATE TABLE order_items (
    id UUID PRIMARY KEY,
    order_id UUID NOT NULL REFERENCES orders(id),
    product_id UUID NOT NULL REFERENCES products(id),
    quantity INTEGER NOT NULL,
    unit_price BIGINT NOT NULL,
    subtotal BIGINT NOT NULL,
    created_at TIMESTAMP NOT NULL
);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
```

## 관련 도메인
User, Store, Address, Cart, Point, Coupon, (결제 도메인의) Payment.

## MSA 분리 시 소속 (예상)
Commerce Service 내 Order 영역 — Payment Service와 REST/이벤트로 통신하는 경계가 된다. 이 프로젝트의 최종 목표(모놀리식 → MSA)에서 가장 먼저 통신 경계가 그려지는 지점이다.
