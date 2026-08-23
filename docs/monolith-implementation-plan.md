# 결제 + 커머스 통합 구현 계획 (계층형 모놀리식)

> 이 문서는 기존의 [payment-monolith-plan.md](./payment-monolith-plan.md)와 [commerce-domain-plan.md](./commerce-domain-plan.md)를 하나로 합친 문서다. 도메인 자체에 대한 설명(정의/특징/연관관계)은 다루지 않으며, [docs/domain](./domain/README.md)을 참고한다. 이 문서는 **하나의 계층형 모놀리식 프로젝트를 어떤 순서·구조·기술 스택으로 구현할지**에 대한 실행 계획만 다룬다.

## 0. 배경 및 전략

최종 목표는 결제 서비스를 **MSA로 전환**하는 것이지만, 처음부터 여러 서비스로 쪼개면 도메인 경계가 확정되지 않은 상태에서 잘못 나눌 위험이 크다. 따라서 1단계는 **계층형(Layered) 아키텍처 기반 모놀리식**으로 결제 도메인과 커머스 도메인(User/Store/Product 등)을 함께 구현하고, 트래픽/도메인 이해가 쌓인 뒤 2단계에서 서비스 단위로 분리한다.

- **DDD를 쓰지 않는 이유**: 도메인의 애그리거트/바운디드 컨텍스트 경계를 지금 확정하면, 실제 MSA 분리 시점의 경계와 어긋날 가능성이 높다. 계층형으로 빠르게 만들고, 분리 시점에 도메인 경계를 다시 설계하는 편이 낫다.
- 나중에 서비스 분리가 쉬워지도록, 계층형이더라도 **도메인별 패키지 분리**와 **경계 원칙**(8장)은 처음부터 지킨다.

## 1. 아키텍처 개요

```
Controller (Presentation)
    ↓
Service (Application/Business Logic)
    ↓
Repository (Data Access)
    ↓
Domain (Entity)
```

- 계층 간 호출은 위→아래 단방향만 허용 (Repository가 Service를 참조하지 않음)
- 외부 연동(PG사 API 등)은 `external` 패키지에서 인터페이스로 추상화
- 도메인 간 직접 Repository 참조는 금지, Service를 통해서만 접근 (8장 원칙)

### 패키지 구조 (package-by-layer, 레이어 내부는 도메인별로 하위 구분)

```
com.kibong.paymentmsa
├── controller
│   ├── user/  store/  product/  category/  image/
│   ├── wishlist/  rating/  address/  cart/  order/
│   ├── point/  coupon/  follow/  notification/  report/
│   └── payment/  merchant/  paymentmethod/  webhook/  settlement/
├── service
│   └── (도메인별 동일 구조)
├── repository
│   └── (도메인별 동일 구조)
├── domain            # JPA 엔티티, 도메인별 동일 구조
├── dto
│   ├── request/
│   └── response/
├── external          # PG 연동 등 외부 API 클라이언트
│   └── pg/
├── config
└── common            # 예외, 공통 응답, 유틸
```

- `order`는 `cart`, `product`, `address`, `point`, `coupon`, `payment` 패키지의 Service를 참조한다 (체크아웃 오케스트레이션).
- `notification`은 `order`(상태 변경), `follow`+`product`(신상품 등록) 이벤트를 Spring `ApplicationEvent`로 구독한다.

## 2. 도메인 범위

이 프로젝트가 다루는 전체 도메인(User, Store, Product, Category, Image, Wishlist, Rating, Address, Cart, Order, Point, Coupon, Follow, Notification, Report, Merchant, PaymentMethod, Payment, Webhook, Settlement)의 정의·특징·연관관계는 [docs/domain](./domain/README.md)에 정리되어 있다.

## 3. 기술 스택

- **기존 유지**: Spring Boot 4.1.1, Kotlin 2.3.21, Java 25 toolchain, Gradle Kotlin DSL
- **DB**: PostgreSQL + Spring Data JPA
- **마이그레이션**: Flyway
- **캐시/락**: Redis (멱등성 키, 결제 동시성 락)
- **검증**: spring-boot-starter-validation
- **문서화**: springdoc-openapi
- **테스트**: JUnit5, Testcontainers(PostgreSQL/Redis), MockK
- **관측성**: Spring Actuator, Micrometer

> 실제 연동할 PG사가 정해지지 않았으므로, 초기에는 `PgClient` 인터페이스 + Mock 구현체로 시작하고, 나중에 실제 PG SDK(토스페이먼츠 등)로 교체 가능한 구조로 설계한다.

## 4. 데이터 모델

### 커머스

- **user**: id, email, password(hash), nickname, role(USER/OWNER/ADMIN), status(ACTIVE/WITHDRAWN/BANNED), email_verified, created_at, updated_at
- **store**: id, owner_user_id, name, description, business_registration_number, owner_verified, category_id, status(OPEN/CLOSED/SUSPENDED), latitude, longitude, average_rating, rating_count, created_at, updated_at
- **product**: id, store_id, name, price, description, stock, status(ON_SALE/SOLD_OUT/HIDDEN), average_rating, rating_count, created_at, updated_at
- **wishlist**: id, user_id, target_type(STORE/PRODUCT), target_id, created_at — unique(user_id, target_type, target_id)
- **rating**: id, user_id, target_type(STORE/PRODUCT), target_id, score(1~5), content(nullable), created_at, updated_at — unique(user_id, target_type, target_id)
- **address**: id, user_id, label, recipient_name, phone, address_line, detail_address, is_default, created_at, updated_at
- **cart_item**: id, user_id, product_id, quantity, created_at, updated_at — unique(user_id, product_id)
- **order**: id, user_id, store_id, address_id, total_amount, discount_amount, used_point_amount, status(CREATED/PAID/CANCELED), created_at, updated_at
- **order_item**: id, order_id, product_id, quantity, unit_price, subtotal, created_at
- **user_point**: user_id(PK/FK), balance, updated_at
- **point_history**: id, user_id, amount, type(EARN/USE), reason, order_id(nullable), created_at
- **coupon**: id, name, discount_type(FIXED/PERCENT), discount_value, min_order_amount, valid_from, valid_to, created_at
- **user_coupon**: id, user_id, coupon_id, status(UNUSED/USED/EXPIRED), used_order_id(nullable), issued_at, used_at
- **store_follow**: id, user_id, store_id, created_at — unique(user_id, store_id)
- **notification**: id, user_id, type(ORDER_STATUS/NEW_PRODUCT/PROMOTION), title, content, target_id(nullable), is_read, created_at
- **notification_setting**: user_id(PK/FK), order_alert, new_product_alert, marketing_alert, updated_at
- **report**: id, reporter_user_id, target_type(RATING/STORE/PRODUCT/USER), target_id, reason, status(PENDING/RESOLVED/REJECTED), resolved_by(nullable), resolved_at, created_at

### 결제

- **merchant**: id, name, api_key, status, created_at
- **payment_method**: id, merchant_id, type(CARD/ACCOUNT), detail, created_at
- **payment**: id, merchant_id, order_id, amount, currency, status(READY/APPROVED/CANCELED/FAILED), pg_code, pg_transaction_id, idempotency_key, created_at, updated_at
- **payment_transaction**: id, payment_id, status, message, created_at (상태 변경 이력)
- **webhook_event**: id, pg_code, payload, processed, received_at

## 5. API 설계

### 커머스

| Method | Path | 설명 |
|---|---|---|
| POST | `/api/v1/users/signup` | 회원가입 |
| POST | `/api/v1/users/email-verifications` | 이메일 인증 요청/확인 |
| POST | `/api/v1/users/login` | 로그인 |
| POST | `/api/v1/users/password-reset` | 비밀번호 재설정 |
| POST | `/api/v1/users/me/owner-registration` | 점주 전환 신청 |
| GET/POST | `/api/v1/stores`, `/api/v1/stores/{storeId}` | 가게 조회/등록 |
| GET | `/api/v1/stores/nearby` | 위치기반 가게 검색 (lat, lng, radius) |
| GET/POST | `/api/v1/products` | 상품 조회/등록 |
| POST | `/api/v1/wishlists` | 찜 토글 |
| POST | `/api/v1/ratings` | 별점(+한줄평) 등록/수정 |
| POST/GET | `/api/v1/addresses` | 배송지 등록/조회 |
| POST/GET/DELETE | `/api/v1/cart-items` | 장바구니 담기/조회/삭제 |
| POST | `/api/v1/orders/checkout` | 장바구니 기반 체크아웃 (가맹점별로 Order 분리 생성) |
| POST | `/api/v1/orders/direct` | 바로구매 (장바구니 거치지 않는 즉시 주문) |
| GET | `/api/v1/orders/{orderId}` | 주문 상세 조회 |
| GET | `/api/v1/points/me`, `/api/v1/points/me/history` | 포인트 조회/내역 |
| GET | `/api/v1/coupons/me` | 내 쿠폰함 |
| POST | `/api/v1/coupons/{couponId}/issue` | 쿠폰 발급 |
| POST | `/api/v1/stores/{storeId}/follow` | 가게 팔로우 토글 |
| GET | `/api/v1/follows/me` | 팔로우한 가게 목록 |
| GET | `/api/v1/notifications/me` | 알림 목록 |
| PATCH | `/api/v1/notifications/{id}/read` | 알림 읽음 처리 |
| PATCH | `/api/v1/notifications/settings` | 알림 설정 변경 |
| POST | `/api/v1/reports` | 신고 등록 |
| GET/PATCH | `/api/v1/admin/reports` | (관리자) 신고 목록/처리 |

### 결제

| Method | Path | 설명 |
|---|---|---|
| POST | `/api/v1/payments` | 결제 승인 요청 (`Idempotency-Key` 헤더 필수) |
| GET | `/api/v1/payments/{paymentId}` | 결제 단건 조회 |
| GET | `/api/v1/payments` | 결제 목록 조회 |
| POST | `/api/v1/payments/{paymentId}/cancel` | 결제 취소 |
| POST | `/api/v1/payments/{paymentId}/refund` | 환불 |
| POST | `/api/v1/webhooks/pg/{pgCode}` | PG 콜백 수신 |

## 6. 상태 전이 및 동기화 규칙

### Payment 상태 전이

```
READY → APPROVED → CANCELED
   ↓
 FAILED
```

- APPROVED 이후에만 CANCELED/환불 가능
- 상태 전이는 Service 계층에서만 검증/변경 (Controller/Repository에서 직접 상태 변경 금지)

### Order ↔ Payment 동기화

- 체크아웃 시 가맹점(Store)별로 생성된 각 `Order`가 `Payment` 1건 생성을 트리거한다. `Order.id`를 `Idempotency-Key`로 사용해 중복 결제를 방지한다.
- Payment에 전달되는 금액은 `total_amount - discount_amount - used_point_amount` (쿠폰/포인트 적용 후 실제 결제 금액).
- `Payment.APPROVED` 시점에 `order_item` 기준으로 각 상품 재고를 차감하고 `Order.status = PAID`로 전환, 적립금(Point) 지급.
- 결제 실패/취소 시 `Order.status = CANCELED`로만 반영 (승인 전이라 차감된 재고가 없으므로 복구 로직 불필요).
- 동시 주문에 의한 재고 초과 판매는 `product.stock`에 낙관적 락(버전 컬럼)을 적용해 방어한다.

## 7. Gap 분석 및 설계 결정 사항

| 항목 | 결정 |
|---|---|
| 재고 관리 | `product.stock` + `status(SOLD_OUT)` 자동 전환 |
| Rating 중복 등록 | `(user_id, target_type, target_id)` unique 제약, 중복 시 수정 처리 |
| 평균 별점 집계 | `store`/`product`에 `average_rating`/`rating_count` 캐시, Rating 변경 시 갱신 |
| 상태값 정의 | User/Store/Product의 `status`를 실제 enum 값으로 명시 |
| 감사 추적 | 모든 엔티티에 `updated_at` 추가 |
| 회원 기본 기능 | 이메일 인증, 비밀번호 재설정 API 포함 |
| 할인 반영 | `order.discount_amount`, `used_point_amount`로 Payment 전달 금액 계산 |
| 위치기반 검색 | `store.latitude/longitude` + Haversine 공식 (MVP), 트래픽 증가 시 PostGIS 검토 |
| 다형 연관 | Wishlist/Rating/Image/Report는 `target_type` + `target_id` 방식 채택 |
| 점주 인증 | `User.role` + `Store.businessRegistrationNumber`/`ownerVerified`, MVP는 자동 승인 |
| Cart/Order 구조 | Cart는 `(user_id, product_id)` unique, Order는 Store 단위로 분리 생성 (`order` + `order_item`) |
| Idempotency | 실제 PG사 미정 → `PgClient` 인터페이스 + Mock 구현체로 시작 |

## 8. MSA 전환을 대비한 설계 원칙 (모놀리식 단계부터 지킬 것)

1. **도메인 간 직접 참조 금지**: 다른 도메인 데이터가 필요하면 해당 도메인의 Service를 통해서만 접근 (Repository 직접 참조 금지) → 추후 REST/이벤트 호출로 교체 용이
2. **트랜잭션 경계는 도메인 단위로 최소화**: 여러 도메인을 하나의 트랜잭션에 묶지 않음 → 분리 시 분산 트랜잭션 이슈 최소화
3. **외부 연동은 인터페이스로 추상화**: PG 연동, 알림 발송 등은 인터페이스 뒤에 숨김
4. **DB 테이블도 도메인별로 명확히 구분**, 도메인 간 JOIN 최소화 (분리 시 DB per service 전환 대비)
5. **도메인 이벤트는 Spring `ApplicationEvent`로 우선 처리** → 추후 Kafka 등 메시지 브로커로 교체 가능하게 설계

## 9. 단계별 통합 로드맵

Payment 트랙과 Commerce 트랙을 의존성에 따라 하나의 순서로 배치했다 (Order 구현은 Payment 핵심 플로우가 먼저 있어야 하므로 Payment 관련 Phase를 앞쪽에 배치).

| Phase | 내용 | 원래 트랙 |
|---|---|---|
| 1 | 기반 설정: DB/Flyway, 공통 응답/예외 처리, 로깅, Actuator | Payment P0 |
| 2 | User: 회원가입/로그인/JWT, role, 이메일 인증, 비밀번호 재설정 | Commerce C1 |
| 3 | Store/Product: 점주 인증, stock/status 포함 CRUD | Commerce C2 |
| 4 | Wishlist: 찜 토글, unique 제약 | Commerce C3 |
| 5 | Rating: 별점+한줄평, 평균 별점 캐시 갱신 | Commerce C4 |
| 6 | Merchant/PaymentMethod 기본 CRUD | Payment P1 |
| 7 | 결제 플로우: Payment 생성 → Mock PG 연동 → 승인/실패 처리 | Payment P2 |
| 8 | 결제 취소/환불: 상태 전이 검증 | Payment P3 |
| 9 | 동시성/멱등성: Idempotency-Key, 낙관적 락 | Payment P4 |
| 10 | Address/Cart/Order: 배송지, 장바구니, Store 단위 Order+OrderItem 생성, 재고 확인 → Payment 연동(6~9에서 만든 결제 플로우 호출) | Commerce C5 |
| 11 | Category/Image | Commerce C6 |
| 12 | Webhook: PG 콜백 수신 → Payment/Order 상태 동기화 | Payment P5 |
| 13 | Point/Coupon: 적립/사용, 체크아웃 시 할인 반영 | Commerce C7 |
| 14 | Follow/Notification: 팔로우, 알림(+설정), 이벤트 연동 | Commerce C8 |
| 15 | Report: 신고 등록 및 관리자 처리 플로우 | Commerce C9 |
| 16 | 위치기반 검색: Store 좌표, `/stores/nearby` | Commerce C10 |
| 17 | 안정화: 통합 테스트(Testcontainers), API 문서화, 부하 테스트 | Payment P6 |

## 10. MSA 전환 시 예상 서비스 분리 경계 (참고용, 차후 단계)

- **Commerce Service**: User, Store, Product, Category, Image, Wishlist, Rating, Address, Cart, Order, Point, Coupon, Follow, Notification, Report
- **Payment Service**: Merchant, PaymentMethod, Payment, Webhook, Settlement

도메인이 많아진 만큼, 분리 시점에는 Commerce Service를 한 번 더 세분화(예: Catalog / Order / Membership)하거나, Notification을 독립 서비스로 먼저 떼어내는 것을 검토할 수 있다 (자세한 이유는 [docs/domain](./domain/README.md)의 각 도메인 문서 참고).

## 11. 미결정 항목 (추가 논의 필요)

- 실제 연동할 PG사 존재 여부 (토스페이먼츠/카카오페이 등) — 없으면 Mock PG로 계속 진행
- 가맹점 인증 방식 (API Key vs JWT)
- 배포 환경 (Docker Compose 로컬 → 이후 K8s 여부)
- MSA 전환 시점의 기준 (트래픽 임계치, 팀 규모 등)
- Merchant와 Store의 매핑 방식 (Store 1개당 Merchant 1개 vs 플랫폼 전체가 하나의 Merchant)
