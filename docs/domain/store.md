# Store (가게)

## 정의
점주(`role = OWNER`인 User)가 운영하며 Product를 등록해 판매하는 주체.

## 특징
- `owner_user_id`로 특정 User에 소속된다.
- `businessRegistrationNumber` + `ownerVerified` 필드로 점주 인증 여부를 관리한다. MVP는 자동 승인(`ownerVerified = true`)이며, 이후 실제 서류 심사로 확장할 수 있게 필드를 미리 준비해둔다.
- `status`(OPEN / CLOSED / SUSPENDED)로 영업 상태를 관리한다.
- `latitude` / `longitude`를 가져 위치기반 "내 주변 가게" 검색을 지원한다.
- `average_rating` / `rating_count`는 Rating 도메인의 값을 비정규화해서 캐싱한 필드다 (매번 집계하지 않기 위한 성능 목적).
- 결제 도메인의 "가맹점(Merchant)" 단위와 대응되는 개념이다 — 체크아웃 시 Order가 Store 단위로 분리 생성되는 이유가 여기 있다.

## 관련 도메인
User(소유주), Product(1:N), Category, Wishlist / Rating / Follow(조회 대상), Order(`store_id`), (결제 도메인의) Merchant.

## MSA 분리 시 소속 (예상)
Commerce Service 내 Catalog 영역.
