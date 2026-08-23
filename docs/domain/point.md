# Point (적립금)

## 정의
유저가 적립하고 사용할 수 있는 사이트 포인트.

## 특징
- `user_point`(현재 잔액) + `point_history`(적립/사용 내역)로 구성된다. 잔액은 조회 성능을 위한 비정규화 값이고, 실제 근거(ground truth)는 history다.
- `type`(EARN / USE)으로 적립과 차감을 구분하며, 어떤 Order에서 발생했는지 `order_id`로 추적할 수 있다.
- 결제 승인 시 적립되고, Order 결제 시 사용(할인)에 반영되어 `Order.used_point_amount`와 연결된다.

## 관련 도메인
User, Order.

## MSA 분리 시 소속 (예상)
Commerce Service 내 Membership/Order 영역.
