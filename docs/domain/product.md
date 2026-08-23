# Product (상품)

## 정의
Store에서 판매하는 개별 상품.

## 특징
- `stock`(재고)을 가지며, 재고가 0이 되면 `status`가 자동으로 `SOLD_OUT`으로 전환된다.
- `status`(ON_SALE / SOLD_OUT / HIDDEN)로 판매 가능 여부를 관리한다.
- `average_rating` / `rating_count` 캐시 필드를 가진다.
- **재고 차감은 주문 생성 시점이 아니라 결제 승인(Payment.APPROVED) 시점에 일어난다.** 결제가 실패해도 재고가 낭비되지 않게 하기 위한 설계다.
- 동시에 여러 주문이 들어와 재고를 초과 판매하는 것을 막기 위해 낙관적 락(버전 컬럼) 적용 대상이다.

## 관련 도메인
Store(소속), Category, Image, Cart / OrderItem(구매 대상), Wishlist / Rating(조회 대상).

## MSA 분리 시 소속 (예상)
Commerce Service 내 Catalog 영역.
