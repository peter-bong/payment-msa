# PaymentMethod (결제수단)

## 정의
결제에 사용되는 결제수단(카드, 계좌 등) 정보를 관리하는 도메인.

## 특징
- `merchant_id`에 소속되며 `type`(CARD / ACCOUNT) 등으로 구분한다.
- 민감한 원본 카드번호 등은 저장하지 않고, PG사가 발급한 토큰/식별자만 보관하는 것을 원칙으로 한다 (PCI-DSS 준수 관점).

## 테이블 정의

### payment_methods

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| merchant_id | UUID | NOT NULL, FK → merchants.id | |
| type | VARCHAR(20) | NOT NULL | CARD / ACCOUNT |
| detail | VARCHAR(200) | | PG사가 발급한 토큰/식별자 (원본 카드번호 저장 금지) |
| created_at | TIMESTAMP | NOT NULL | |

- 인덱스: `idx_payment_methods_merchant_id`

```sql
CREATE TABLE payment_methods (
    id UUID PRIMARY KEY,
    merchant_id UUID NOT NULL REFERENCES merchants(id),
    type VARCHAR(20) NOT NULL,
    detail VARCHAR(200),
    created_at TIMESTAMP NOT NULL
);
CREATE INDEX idx_payment_methods_merchant_id ON payment_methods(merchant_id);
```

## 관련 도메인
Merchant, Payment.

## MSA 분리 시 소속 (예상)
Payment Service.
