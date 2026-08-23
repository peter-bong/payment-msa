# Cart (장바구니)

## 정의
유저가 결제 전에 담아두는 상품 목록.

## 특징
- `cart_item`은 `(user_id, product_id)` unique 제약을 가져, 같은 상품을 다시 담으면 수량만 증가한다.
- 결제와 직접 연결되지 않고, 체크아웃 시점에 Cart의 항목들을 기반으로 Order/OrderItem을 생성하는 "재료" 역할만 한다.
- 여러 Store의 상품이 한 Cart에 섞여 있을 수 있으므로, 체크아웃 시 **Store 단위로 나눠 여러 Order를 생성**한다.
- 장바구니를 거치지 않는 "바로구매"(즉시 주문) 흐름과는 별개 경로로 존재하지만, 체크아웃 처리 로직 자체는 공유한다.

## 관련 도메인
User, Product, Order.

## MSA 분리 시 소속 (예상)
Commerce Service 내 Order 영역.
