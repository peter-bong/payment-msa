# Settlement (정산)

## 정의
가맹점에게 정산할 금액을 계산하고 지급하는 도메인. 우선순위가 낮은 후순위 기능이다.

## 특징
- 승인된 Payment들을 기준으로 일/주/월 단위 정산 배치를 돌려 가맹점별 정산 금액을 산출하는 것을 기본 모델로 가정한다.
- 환불/취소가 정산 마감 전/후 언제 발생했는지에 따라 처리 방식이 달라지는 등, 실제 구현 시 결정해야 할 정책이 많은 도메인이다. 계획 단계에서는 후순위로만 명시하고, 세부 규칙은 착수 시점에 별도로 설계한다.

## 테이블 정의

### settlements

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| merchant_id | UUID | NOT NULL, FK → merchants.id | |
| period_start | DATE | NOT NULL | 정산 기간 시작 |
| period_end | DATE | NOT NULL | 정산 기간 종료 |
| total_amount | BIGINT | NOT NULL | |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'PENDING' | PENDING / COMPLETED |
| created_at | TIMESTAMP | NOT NULL | |

- 인덱스: `idx_settlements_merchant_id`
- 후순위 기능이라 세부 정책(환불 처리 등)에 따라 컬럼이 추가될 수 있는 초안이다.

```sql
CREATE TABLE settlements (
    id UUID PRIMARY KEY,
    merchant_id UUID NOT NULL REFERENCES merchants(id),
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    total_amount BIGINT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    created_at TIMESTAMP NOT NULL
);
CREATE INDEX idx_settlements_merchant_id ON settlements(merchant_id);
```

## 관련 도메인
Merchant, Payment.

## MSA 분리 시 소속 (예상)
Payment Service 내부 또는 별도 Settlement Service로 분리될 가능성이 있다.
