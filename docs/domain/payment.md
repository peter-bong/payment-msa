# Payment / PaymentTransaction (결제)

## 정의
결제 요청부터 승인/취소/환불까지의 상태를 가지는, 결제 도메인의 핵심 엔티티. `PaymentTransaction`은 Payment의 상태 변경 이력(원장)이다.

## 특징
- `status`(READY / APPROVED / CANCELED / FAILED)를 가지며, 상태 전이는 Service 계층에서만 검증·변경한다 (Controller/Repository에서 직접 상태를 바꾸지 않는다).
- `APPROVED` 이후에만 취소/환불이 가능하다.
- `idempotency_key`(커머스 측 `Order.id`)로 중복 결제 요청을 방지한다.
- `pg_code`, `pg_transaction_id`로 실제 PG사와의 매핑 정보를 보관한다.
- `PaymentTransaction`은 Payment의 모든 상태 변경을 append-only로 기록하는 이력 테이블이다.

## 관련 도메인
Merchant, PaymentMethod, Webhook, (커머스 측) Order.

## MSA 분리 시 소속 (예상)
Payment Service — 이 프로젝트의 최종 목표(모놀리식 → MSA 전환)에서 핵심이 되는 분리 대상이다.
