# Address (배송지)

## 정의
유저의 배송지(또는 픽업 정보)를 관리하는 도메인.

## 특징
- 유저당 여러 개 등록할 수 있고, `is_default`로 기본 배송지를 지정한다.
- `label`(집/회사 등)로 사용자가 여러 배송지를 구분하기 쉽게 한다.
- Order를 생성할 때는 반드시 하나의 Address를 선택해야 한다.

## 테이블 정의

### addresses

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| user_id | UUID | NOT NULL, FK → users.id | |
| label | VARCHAR(20) | | 집/회사 등 |
| recipient_name | VARCHAR(50) | NOT NULL | 수령인 |
| phone | VARCHAR(20) | NOT NULL | 연락처 |
| address_line | VARCHAR(200) | NOT NULL | 주소 |
| detail_address | VARCHAR(200) | | 상세주소 |
| is_default | BOOLEAN | NOT NULL, DEFAULT FALSE | 기본 배송지 여부 |
| created_at | TIMESTAMP | NOT NULL | |
| updated_at | TIMESTAMP | NOT NULL | |

- 인덱스: `idx_addresses_user_id`

```sql
CREATE TABLE addresses (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    label VARCHAR(20),
    recipient_name VARCHAR(50) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    address_line VARCHAR(200) NOT NULL,
    detail_address VARCHAR(200),
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);
CREATE INDEX idx_addresses_user_id ON addresses(user_id);
```

## 관련 도메인
User, Order.

## MSA 분리 시 소속 (예상)
Commerce Service.
