# User (회원)

## 정의
서비스에 가입한 계정의 주체. 일반 사용자뿐 아니라 점주(가게를 운영하는 유저), 관리자까지 모두 하나의 User 엔티티가 `role`로 구분해서 표현한다.

## 특징
- `role`(USER / OWNER / ADMIN)로 권한을 구분한다. Store/Product 등록은 `role = OWNER`만 가능하도록 Service 계층에서 검증한다.
- `status`(ACTIVE / WITHDRAWN / BANNED)로 계정 상태를 관리한다.
- 이메일 인증, 비밀번호 재설정 흐름을 가진다 (회원 도메인의 기본 기능).
- 일반 USER가 OWNER로 전환하는 절차가 있으며, MVP에서는 사업자등록번호만 받고 즉시 승인한다 (실제 인증 여부는 Store 쪽 `ownerVerified` 필드가 담당).
- 거의 모든 다른 도메인이 `user_id`로 이 도메인을 참조하는, 프로젝트에서 가장 많이 참조되는 "루트" 성격의 도메인이다.

## 관련 도메인
Store(소유), Address, Wishlist, Rating, Cart, Order, Point, Coupon, Follow, Notification, Report — 대부분의 커머스 도메인이 User를 참조한다.

## MSA 분리 시 소속 (예상)
Commerce Service 내 Membership 영역. 인증/인가 로직이 커지면 별도 Auth Service로 더 쪼개질 수 있다.
