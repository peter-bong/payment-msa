# Webhook

## 정의
PG사가 결제 상태 변경을 알려주기 위해 보내는 콜백(webhook)을 수신하고 처리하는 도메인.

## 특징
- `webhook_event`에 원본 payload와 처리 여부(`processed`)를 기록해, 실패 시 재처리(retry)할 수 있게 한다.
- 수신한 이벤트를 바탕으로 Payment의 상태를 동기화하는 진입점 역할을 한다 (PG → 우리 시스템 방향의 상태 전파).
- 위조 요청을 막기 위해 PG사별 시크릿 기반의 서명 검증이 필요하다.

## 테이블 정의

### webhook_events

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| pg_code | VARCHAR(20) | NOT NULL | |
| payload | TEXT | NOT NULL | 원본 콜백 payload |
| processed | BOOLEAN | NOT NULL, DEFAULT FALSE | 처리 여부 (재처리용) |
| received_at | TIMESTAMP | NOT NULL | |

- 인덱스: `idx_webhook_events_processed`

```sql
CREATE TABLE webhook_events (
    id UUID PRIMARY KEY,
    pg_code VARCHAR(20) NOT NULL,
    payload TEXT NOT NULL,
    processed BOOLEAN NOT NULL DEFAULT FALSE,
    received_at TIMESTAMP NOT NULL
);
CREATE INDEX idx_webhook_events_processed ON webhook_events(processed);
```

## 관련 도메인
Payment.

## MSA 분리 시 소속 (예상)
Payment Service.
