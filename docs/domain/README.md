# 도메인 문서 목록

이 폴더는 프로젝트에서 다루는 모든 도메인을 "무엇인지 / 특징 / 다른 도메인과의 관계" 관점에서 정리한 문서다. 구현 계획(Phase, API 스펙 등)은 [payment-monolith-plan.md](../payment-monolith-plan.md), [commerce-domain-plan.md](../commerce-domain-plan.md)를 참고하고, 이 폴더는 각 도메인 자체를 이해하기 위한 참고 문서다.

## 커머스 도메인

| 도메인 | 문서 |
|---|---|
| User | [user.md](./user.md) |
| Store | [store.md](./store.md) |
| Product | [product.md](./product.md) |
| Category | [category.md](./category.md) |
| Image | [image.md](./image.md) |
| Wishlist | [wishlist.md](./wishlist.md) |
| Rating | [rating.md](./rating.md) |
| Address | [address.md](./address.md) |
| Cart | [cart.md](./cart.md) |
| Order / OrderItem | [order.md](./order.md) |
| Point | [point.md](./point.md) |
| Coupon | [coupon.md](./coupon.md) |
| Follow | [follow.md](./follow.md) |
| Notification | [notification.md](./notification.md) |
| Report | [report.md](./report.md) |

## 결제 도메인

| 도메인 | 문서 |
|---|---|
| Merchant | [merchant.md](./merchant.md) |
| PaymentMethod | [payment-method.md](./payment-method.md) |
| Payment / PaymentTransaction | [payment.md](./payment.md) |
| Webhook | [webhook.md](./webhook.md) |
| Settlement | [settlement.md](./settlement.md) |

## 전체 관계 한눈에 보기

```
User ──┬── Store (owner) ──┬── Product ── Category
       │                    │
       ├── Address          ├── Image
       ├── Wishlist ────────┤ (target: Store/Product)
       ├── Rating ──────────┤ (target: Store/Product)
       ├── Follow ──────────┘ (target: Store)
       ├── Cart ── Product
       ├── Order ── OrderItem ── Product
       │            │
       │            └── Payment ── PaymentTransaction
       │                  │
       │              Merchant / PaymentMethod / Webhook / Settlement
       ├── Point (PointHistory)
       ├── Coupon (UserCoupon)
       ├── Notification (+ Setting)
       └── Report ── target(Rating/Store/Product/User)
```
