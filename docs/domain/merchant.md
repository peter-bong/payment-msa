# Merchant (가맹점)

## 정의
PG(결제대행사)와의 계약 단위가 되는 가맹점. 결제 서비스 관점에서 결제를 요청하는 주체다.

## 특징
- `api_key`로 인증하며, `status`로 활성/비활성을 관리한다.
- 커머스 도메인의 [store.md](./store.md)와 대응되는 개념이지만, 실제로는 1:1(Store마다 별도 PG 계약)일지 N:1(플랫폼 전체가 하나의 Merchant로 PG와 계약하고 Store는 그 하위 판매자로만 존재)일지는 실제 PG 계약 형태에 따라 결정해야 한다. 착수 시점에 확정이 필요한 항목이다.

## 관련 도메인
PaymentMethod, Payment, (커머스 측) Store.

## MSA 분리 시 소속 (예상)
Payment Service.
