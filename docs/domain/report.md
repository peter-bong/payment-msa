# Report (신고)

## 정의
부적절한 콘텐츠(별점/리뷰, 가게, 상품, 유저)를 신고하는 도메인.

## 특징
- `target_type`(RATING / STORE / PRODUCT / USER) + `target_id` 다형 연관으로 신고 대상을 포괄적으로 표현한다.
- `status`(PENDING / RESOLVED / REJECTED)로 처리 상태를 관리하고, `resolved_by`로 처리한 관리자(`role = ADMIN`인 User)를 추적한다.
- 신고가 누적되면 대상(Rating 숨김, Store/Product 상태 변경, User 정지 등) 조치로 이어지는 관리자 워크플로우의 입력 데이터 역할을 한다.

## 관련 도메인
User(신고자/관리자), Rating, Store, Product.

## MSA 분리 시 소속 (예상)
Commerce Service 내 Admin/Trust & Safety 영역.
