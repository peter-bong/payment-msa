# Webhook

## 정의
PG사가 결제 상태 변경을 알려주기 위해 보내는 콜백(webhook)을 수신하고 처리하는 도메인.

## 특징
- `webhook_event`에 원본 payload와 처리 여부(`processed`)를 기록해, 실패 시 재처리(retry)할 수 있게 한다.
- 수신한 이벤트를 바탕으로 Payment의 상태를 동기화하는 진입점 역할을 한다 (PG → 우리 시스템 방향의 상태 전파).
- 위조 요청을 막기 위해 PG사별 시크릿 기반의 서명 검증이 필요하다.

## 관련 도메인
Payment.

## MSA 분리 시 소속 (예상)
Payment Service.
