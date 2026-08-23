# Wishlist (찜)

## 정의
유저가 나중에 다시 보기 위해 Store/Product를 저장해두는 개인 보관 목록.

## 특징
- `target_type`(STORE / PRODUCT) + `target_id`로 다형 연관을 맺어 Store/Product를 공통으로 참조한다.
- `(user_id, target_type, target_id)` unique 제약으로 중복 찜을 방지하며, 이미 찜한 대상을 다시 요청하면 토글(해제)로 동작한다.
- 순수 개인 보관 목적이며, 이 도메인 자체는 알림이나 구독을 트리거하지 않는다. 그 역할은 [follow.md](./follow.md)가 담당한다.

## 관련 도메인
User, Store, Product.

## MSA 분리 시 소속 (예상)
Commerce Service.
