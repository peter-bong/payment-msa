# Address (배송지)

## 정의
유저의 배송지(또는 픽업 정보)를 관리하는 도메인.

## 특징
- 유저당 여러 개 등록할 수 있고, `is_default`로 기본 배송지를 지정한다.
- `label`(집/회사 등)로 사용자가 여러 배송지를 구분하기 쉽게 한다.
- Order를 생성할 때는 반드시 하나의 Address를 선택해야 한다.

## 관련 도메인
User, Order.

## MSA 분리 시 소속 (예상)
Commerce Service.
