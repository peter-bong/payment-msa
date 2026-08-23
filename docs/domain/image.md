# Image (이미지)

## 정의
Store 또는 Product에 첨부되는 이미지를 관리하는 도메인.

## 특징
- `target_type`(STORE / PRODUCT) + `target_id`로 다형 연관을 맺는다 (Wishlist/Rating과 동일한 패턴).
- 실제 파일은 별도 스토리지(S3 등)에 저장하고, 이 도메인은 URL과 메타데이터(노출 순서, 대표 이미지 여부)만 관리한다.
- `sort_order`로 여러 이미지의 노출 순서를, `is_main`으로 대표 이미지를 지정한다.

## 관련 도메인
Store, Product.

## MSA 분리 시 소속 (예상)
Commerce Service 내 Catalog 영역. 파일 처리 로직이 커지면 별도 Media Service로 분리될 수도 있다.
