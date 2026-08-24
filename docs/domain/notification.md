# Notification (알림)

## 정의
유저에게 전달되는 알림 개별 레코드와, 유저별 알림 수신 설정을 관리하는 도메인.

## 특징
- `notification`(발송된 알림 레코드) + `notification_setting`(유저별 on/off 설정)으로 구성된다.
- `type`(ORDER_STATUS / NEW_PRODUCT / PROMOTION)에 따라 발송 트리거가 다르다: 주문 상태 변경, 팔로우한 Store의 신상품 등록, 프로모션 등.
- `is_read`로 읽음 여부를 관리한다.
- 실제 발송 채널(푸시/이메일/문자)에 대한 연동은 이 도메인의 책임 범위 밖이며, 여기서는 "무엇을 왜 보냈는지"의 기록과 설정만 관리한다고 가정한다. 채널 연동은 별도 인프라 관심사로 분리한다.

## 테이블 정의

### notifications

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| user_id | UUID | NOT NULL, FK → users.id | 수신자 |
| type | VARCHAR(20) | NOT NULL | ORDER_STATUS / NEW_PRODUCT / PROMOTION |
| title | VARCHAR(100) | NOT NULL | |
| content | VARCHAR(500) | | |
| target_id | UUID | | 관련 리소스(Order/Product 등) 참조, FK 없음 |
| is_read | BOOLEAN | NOT NULL, DEFAULT FALSE | |
| created_at | TIMESTAMP | NOT NULL | |

- 인덱스: `idx_notifications_user_id`

### notification_settings

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| user_id | UUID | PK, FK → users.id | |
| order_alert | BOOLEAN | NOT NULL, DEFAULT TRUE | |
| new_product_alert | BOOLEAN | NOT NULL, DEFAULT TRUE | |
| marketing_alert | BOOLEAN | NOT NULL, DEFAULT FALSE | |
| updated_at | TIMESTAMP | NOT NULL | |

```sql
CREATE TABLE notifications (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    type VARCHAR(20) NOT NULL,
    title VARCHAR(100) NOT NULL,
    content VARCHAR(500),
    target_id UUID,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL
);
CREATE INDEX idx_notifications_user_id ON notifications(user_id);

CREATE TABLE notification_settings (
    user_id UUID PRIMARY KEY REFERENCES users(id),
    order_alert BOOLEAN NOT NULL DEFAULT TRUE,
    new_product_alert BOOLEAN NOT NULL DEFAULT TRUE,
    marketing_alert BOOLEAN NOT NULL DEFAULT FALSE,
    updated_at TIMESTAMP NOT NULL
);
```

## 관련 도메인
User, Order(상태 변경), Follow, Store/Product(신상품 등록).

## MSA 분리 시 소속 (예상)
다른 모든 도메인의 이벤트를 구독하는 성격이라 결합도가 낮아, 독립된 Notification Service로 가장 먼저 분리될 가능성이 높은 도메인이다.
