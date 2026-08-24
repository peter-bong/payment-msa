# 도메인 전체 개요

이 프로젝트가 다루는 모든 도메인을 한눈에 보기 위한 문서다. 각 도메인의 상세 설명(정의/특징/관련 도메인)은 아래 표의 링크를 클릭해서 확인한다. 구현 계획(Phase, API 스펙 등)은 [monolith-implementation-plan.md](../monolith-implementation-plan.md)를 참고한다.

## 도메인 관계도

```mermaid
graph LR
  subgraph Commerce["커머스 도메인"]
    User
    Store
    Product
    Category
    Image
    Wishlist
    Rating
    Address
    Cart
    Order
    Point
    Coupon
    Follow
    Notification
    Report
  end

  subgraph Payment["결제 도메인"]
    Merchant
    PaymentMethod
    Payment
    Webhook
    Settlement
  end

  User -->|소유| Store
  Store -->|판매| Product
  Store --> Category
  Product --> Category
  Store --> Image
  Product --> Image
  User --> Wishlist
  Wishlist -.대상.-> Store
  Wishlist -.대상.-> Product
  User --> Rating
  Rating -.대상.-> Store
  Rating -.대상.-> Product
  User --> Address
  User --> Cart
  Cart --> Product
  User --> Order
  Order --> Address
  Order --> Product
  Order --> Payment
  Payment --> Merchant
  Payment --> PaymentMethod
  Merchant --> Settlement
  Webhook -.상태 동기화.-> Payment
  User --> Point
  Order --> Point
  User --> Coupon
  Order --> Coupon
  User --> Follow
  Follow --> Store
  Follow -.트리거.-> Notification
  Order -.트리거.-> Notification
  User --> Notification
  User --> Report
  Rating -.신고대상.-> Report
  Store -.신고대상.-> Report
  Product -.신고대상.-> Report
```

## 커머스 도메인

| 도메인 | 한 줄 설명 | 문서 |
|---|---|---|
| User | 회원 (권한 USER/OWNER/ADMIN) | [user.md](./user.md) |
| Store | 점주가 운영하는 가게 | [store.md](./store.md) |
| Product | Store가 판매하는 상품 | [product.md](./product.md) |
| Category | Store/Product 분류 | [category.md](./category.md) |
| Image | Store/Product 이미지 | [image.md](./image.md) |
| Wishlist | 찜 (다시 보기용 저장) | [wishlist.md](./wishlist.md) |
| Rating | 별점(+한줄평) | [rating.md](./rating.md) |
| Address | 배송지 | [address.md](./address.md) |
| Cart | 장바구니 | [cart.md](./cart.md) |
| Order / OrderItem | 주문 (다건 상품) | [order.md](./order.md) |
| Point | 적립금 | [point.md](./point.md) |
| Coupon | 쿠폰 | [coupon.md](./coupon.md) |
| Follow | 가게 팔로우 (소식 구독) | [follow.md](./follow.md) |
| Notification | 알림(+설정) | [notification.md](./notification.md) |
| Report | 신고 | [report.md](./report.md) |

## 결제 도메인

| 도메인 | 한 줄 설명 | 문서 |
|---|---|---|
| Merchant | PG 계약 단위 가맹점 | [merchant.md](./merchant.md) |
| PaymentMethod | 결제수단(카드/계좌 등) | [payment-method.md](./payment-method.md) |
| Payment / PaymentTransaction | 결제 승인/취소/환불 + 상태 이력 | [payment.md](./payment.md) |
| Webhook | PG 콜백 수신/처리 | [webhook.md](./webhook.md) |
| Settlement | 정산 | [settlement.md](./settlement.md) |

## 도메인 간 핵심 연결점

- **Order → Payment**: 체크아웃 시 가맹점(Store)별로 생성된 Order가 Payment 1건을 트리거한다 (`Order.id`가 `Idempotency-Key`).
- **Wishlist / Rating / Image**: `target_type` + `target_id` 다형 연관으로 Store/Product를 공통 참조한다.
- **Follow → Notification**: 팔로우한 Store에 신상품이 등록되면 Notification이 발송된다.
- **Rating / Store / Product / User → Report**: 신고 대상은 다형 연관으로 표현된다.

## 공통 도메인 성격
- 모든 도메인의 ID는 `UUID`를 활용한다.
