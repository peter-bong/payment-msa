# Image (이미지)

## 정의
Store 또는 Product에 첨부되는 이미지를 관리하는 도메인.

## 특징
- `target_type`(STORE / PRODUCT) + `target_id`로 다형 연관을 맺는다 (Wishlist/Rating과 동일한 패턴).
- 실제 파일은 별도 스토리지(S3 등)에 저장하고, 이 도메인은 URL과 메타데이터(노출 순서, 대표 이미지 여부)만 관리한다.
- `sort_order`로 여러 이미지의 노출 순서를, `is_main`으로 대표 이미지를 지정한다.

## 테이블 정의

### images

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| target_type | VARCHAR(20) | NOT NULL | STORE / PRODUCT |
| target_id | UUID | NOT NULL | 다형 연관 대상 (FK 없음) |
| url | VARCHAR(500) | NOT NULL | 이미지 URL |
| sort_order | INTEGER | NOT NULL, DEFAULT 0 | 노출 순서 |
| is_main | BOOLEAN | NOT NULL, DEFAULT FALSE | 대표 이미지 여부 |
| created_at | TIMESTAMP | NOT NULL | |

- 인덱스: `idx_images_target` (target_type, target_id)
- `target_id`는 STORE/PRODUCT 중 무엇을 가리키는지에 따라 참조 테이블이 달라지는 다형 연관이라 FK 제약을 걸지 않는다 (애플리케이션 레벨에서 검증).

```sql
CREATE TABLE images (
    id UUID PRIMARY KEY,
    target_type VARCHAR(20) NOT NULL,
    target_id UUID NOT NULL,
    url VARCHAR(500) NOT NULL,
    sort_order INTEGER NOT NULL DEFAULT 0,
    is_main BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL
);
CREATE INDEX idx_images_target ON images(target_type, target_id);
```

## 관련 도메인
Store, Product.

## MSA 분리 시 소속 (예상)
Commerce Service 내 Catalog 영역. 파일 처리 로직이 커지면 별도 Media Service로 분리될 수도 있다.
