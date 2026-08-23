# 커머스 도메인 구현 계획 (User / Store / Product / 찜 / 별점 / 그 외 전체 기능)

> 이 문서는 [payment-monolith-plan.md](./payment-monolith-plan.md)에서 정의한 계층형 모놀리식 구조를 그대로 따르되, 결제 도메인이 아닌 **User/Store/Product 및 부가 기능(찜, 별점, 장바구니, 적립금/쿠폰, 팔로우, 알림, 신고, 위치기반 검색)** 도메인을 다룬다. 두 도메인은 같은 모놀리식 안에서 계층형 구조를 공유하고, 이후 MSA 분리 시 서로 다른 서비스로 나뉠 수 있다.

## 1. 도메인 전체 목록 (전부 채택)

| 도메인 | 설명 |
|---|---|
| User | 회원 (권한 USER/OWNER/ADMIN 포함) |
| Store | 가게 |
| Product | 상품 |
| Wishlist | 찜 (다시 보기 목적의 저장) |
| Rating | 별점 (+선택적 한줄평) |
| Address | 배송지 |
| Cart | 장바구니 |
| Order / OrderItem | 주문 (다건 상품 지원) |
| Point | 적립금 |
| Coupon | 쿠폰 |
| Follow | 가게 팔로우 (신상품/소식 구독 목적) |
| Notification | 알림 (+알림 설정) |
| Report | 신고 (별점/가게/상품/유저) |
| Category, Image | 분류/이미지 |

> **Wishlist vs Follow**: 찜은 "나중에 다시 보려고 저장"하는 개인 보관 목적이고, 팔로우는 "그 가게의 신상품/소식을 알림으로 받아보기 위한 구독" 목적이다. Notification 도메인이 생기면서 둘의 역할이 명확히 분리된다.

## 2. 미결정 항목 → 결정 완료 (기존)

### 2-1. 별점에 텍스트(리뷰) 포함 여부
**결정: 포함한다.** `Rating.content`(nullable)로 별점+한줄평을 겸한다. 별도 `Review` 테이블은 만들지 않는다.

### 2-2. 다형 연관 방식
**결정: `target_type` + `target_id` 방식을 채택한다.** `Wishlist`, `Rating`, `Report` 모두 이 방식으로 Store/Product/User 등을 공통 참조한다.

### 2-3. 점주 인증 필요 여부
**결정: 필요하다.**
- `User.role`(USER / OWNER / ADMIN) 추가
- Store 등록 시 `businessRegistrationNumber` 저장, MVP는 **자동 승인**(`ownerVerified = true`)
- 이후 실제 서류 심사·관리자 승인으로 확장 가능하게 필드만 미리 준비

### 2-4. Order 도입 시점
**결정: Phase 5로 앞당긴다.** 다만 Cart를 함께 채택하면서 아래처럼 구조가 바뀐다 (3장 참고).

## 3. Gap 분석 및 구조 보강 (기존 + Cart 도입에 따른 추가 변경)

| Gap | 문제 | 결정한 보강 내용 |
|---|---|---|
| **재고(Stock) 없음** | 품절 상품도 계속 주문 가능 | `product.stock` 추가, `stock = 0` → `status = SOLD_OUT` 자동 전환 |
| **Order가 단일 상품만 지원** | Cart 채택 시 한 번에 여러 상품/여러 가게 상품을 담을 수 있음 | `order`(주문 헤더) + `order_item`(주문 상품, 다건) 구조로 분리. **체크아웃 시 가맹점(store)별로 Order를 나눠 생성** (Payment가 가맹점 단위이므로 자연스럽게 매칭) |
| **Order-Payment 상태 동기화 미정** | 결제 승인/취소 시 주문 상태·재고가 언제 바뀌는지 정의 안 됨 | **결제 승인(Payment.APPROVED) 시점에 각 `order_item`의 재고 차감 + `Order.status = PAID`.** 실패/취소는 `Order.status = CANCELED` (차감 전이므로 복구 불필요). 동시 주문 방어는 `product.stock`에 낙관적 락(버전 컬럼) |
| **Rating 중복 등록 가능** | 한 유저가 같은 대상에 여러 번 별점 등록 가능 | `rating`에 `(user_id, target_type, target_id)` unique 제약. 이미 있으면 등록 대신 수정 |
| **평균 별점 계산 방식 미정** | 매번 전체 집계 시 성능 저하 | `store`/`product`에 `average_rating`, `rating_count` 캐시 필드, Rating 변경 시 Service 계층에서 갱신 |
| **상태값이 모호함** | `status`에 실제 값 정의가 없음 | `user.status`: ACTIVE/WITHDRAWN/BANNED, `store.status`: OPEN/CLOSED/SUSPENDED, `product.status`: ON_SALE/SOLD_OUT/HIDDEN |
| **updated_at 누락** | 변경 이력 추적 불가 | 모든 엔티티에 `updated_at` 추가 |
| **이메일 인증/비밀번호 재설정 없음** | 회원 도메인 기본 기능 누락 | Phase 1에 이메일 인증, 비밀번호 재설정 API 추가 |
| **포인트/쿠폰 할인 반영 위치 없음** | Order 금액에 할인을 어떻게 적용할지 미정 | `order`에 `discount_amount`, `used_point_amount` 추가. `Payment` 생성 시 전달하는 금액은 `total_amount - discount_amount - used_point_amount` (실제 결제될 금액) |
| **위치기반 검색을 위한 좌표 없음** | Store에 좌표가 없어 "내 주변" 검색 불가 | `store`에 `latitude`, `longitude` 추가. 거리 계산은 MVP에서 Haversine 공식으로 애플리케이션/쿼리 레벨 계산, 트래픽이 커지면 PostGIS 등으로 대체 |

## 4. 패키지 구조

```
com.kibong.paymentmsa
├── controller
│   ├── user/  store/  product/  wishlist/  rating/  address/
│   ├── cart/  order/  point/  coupon/  follow/  notification/  report/
├── service
│   └── (도메인별 동일 구조)
├── repository
│   └── (도메인별 동일 구조)
├── domain
│   └── (도메인별 동일 구조)
```

- 도메인 간 직접 Repository 참조는 금지, Service를 통해서만 접근한다.
- `order`는 `cart`, `product`, `address`, `point`, `coupon`, `payment` 패키지의 Service를 참조한다 (체크아웃 시 오케스트레이션 역할).
- `notification`은 `order`(상태 변경), `follow`+`product`(신상품 등록) 이벤트를 구독한다 (Spring `ApplicationEvent` 사용, 8장 원칙 참고).

## 5. 데이터 모델

- **user**: id, email, password(hash), nickname, role(USER/OWNER/ADMIN), status(ACTIVE/WITHDRAWN/BANNED), email_verified, created_at, updated_at
- **store**: id, owner_user_id, name, description, business_registration_number, owner_verified, category_id(Phase 6), status(OPEN/CLOSED/SUSPENDED), latitude, longitude, average_rating, rating_count, created_at, updated_at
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

## 6. API 설계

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

## 7. 단계별 로드맵

- **Phase 1 — User**: 회원가입/로그인/JWT, `role`, 이메일 인증, 비밀번호 재설정
- **Phase 2 — Store/Product**: 점주 인증, `stock`/`status` 포함 CRUD
- **Phase 3 — Wishlist**: 찜 토글, unique 제약
- **Phase 4 — Rating**: 별점+한줄평, unique 제약, 평균 별점 캐시 갱신
- **Phase 5 — Address/Cart/Order**: 배송지, 장바구니, 가맹점별 Order+OrderItem 생성, 재고 확인, Payment 연동(승인 시 재고 차감 및 상태 동기화)
- **Phase 6 — Category/Image**: 분류/이미지
- **Phase 7 — Point/Coupon**: 적립/사용, 쿠폰함, 체크아웃 시 할인 반영(`discount_amount`, `used_point_amount`)
- **Phase 8 — Follow/Notification**: 가게 팔로우, 알림(+설정), 주문 상태 변경·신상품 등록 이벤트 연동
- **Phase 9 — Report**: 신고 등록 및 관리자(role=ADMIN) 처리 플로우
- **Phase 10 — 위치기반 검색**: Store 좌표 추가, `/stores/nearby` (Haversine 기반)

## 8. Payment 도메인과의 관계

- Phase 5 체크아웃 시 가맹점별로 생성된 각 `Order`가 payment-monolith-plan.md의 `Payment` 1건 생성을 트리거한다 (`Order.id`를 `Idempotency-Key`로 사용). Payment에 전달되는 금액은 `total_amount - discount_amount - used_point_amount`.
- 결제 승인(`Payment.APPROVED`) 시 `order_item` 기준으로 각 상품 재고 차감 + `Order.status = PAID`, 적립금(Point) 지급(Phase 7 이후). 실패/취소는 `Order.status = CANCELED`로만 반영.
- MSA 분리 시 예상 경계: `User/Store/Product/Wishlist/Rating/Address/Cart/Order/Point/Coupon/Follow/Notification/Report` → **Commerce Service**, `Payment` → **Payment Service**. 도메인이 많아진 만큼, 분리 시점에는 Commerce Service를 한 번 더 세분화(예: Catalog / Order / Membership)할 수도 있음을 참고 사항으로 남긴다.
