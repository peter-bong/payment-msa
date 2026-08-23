# Rating (별점)

## 정의
유저가 Store/Product에 남기는 평점. 선택적으로 한줄평(텍스트)을 함께 남길 수 있다.

## 특징
- `score`(1~5) + `content`(nullable)로 별점과 텍스트 리뷰를 하나의 엔티티에서 처리한다. 별도 Review 테이블은 두지 않는다.
- `target_type`(STORE / PRODUCT) + `target_id`로 다형 연관을 맺는다.
- `(user_id, target_type, target_id)` unique 제약으로 한 유저당 한 대상에는 하나의 평점만 존재하며, 재등록 요청은 수정으로 처리된다.
- 등록/수정/삭제될 때 대상(Store/Product)의 `average_rating`, `rating_count`를 갱신해야 하는 책임을 가진다.
- 부적절한 내용(욕설, 허위 리뷰 등)의 신고 대상이 될 수 있으며 [report.md](./report.md)와 연결된다.

## 관련 도메인
User, Store, Product, Report.

## MSA 분리 시 소속 (예상)
Commerce Service.
