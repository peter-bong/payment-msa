# PaymentMethod (결제수단)

## 정의
결제에 사용되는 결제수단(카드, 계좌 등) 정보를 관리하는 도메인.

## 특징
- `merchant_id`에 소속되며 `type`(CARD / ACCOUNT) 등으로 구분한다.
- 민감한 원본 카드번호 등은 저장하지 않고, PG사가 발급한 토큰/식별자만 보관하는 것을 원칙으로 한다 (PCI-DSS 준수 관점).

## 관련 도메인
Merchant, Payment.

## MSA 분리 시 소속 (예상)
Payment Service.
