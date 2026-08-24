# Rating (별점)

## 정의
유저가 Store/Product에 남기는 평점. 선택적으로 한줄평(텍스트)을 함께 남길 수 있다.

## 특징
- `score`(1~5) + `content`(nullable)로 별점과 텍스트 리뷰를 하나의 엔티티에서 처리한다. 별도 Review 테이블은 두지 않는다.
- `target_type`(STORE / PRODUCT) + `target_id`로 다형 연관을 맺는다.
- `(user_id, target_type, target_id)` unique 제약으로 한 유저당 한 대상에는 하나의 평점만 존재하며, 재등록 요청은 수정으로 처리된다.
- 등록/수정/삭제될 때 대상(Store/Product)의 `average_rating`, `rating_count`를 갱신해야 하는 책임을 가진다.
- 부적절한 내용(욕설, 허위 리뷰 등)의 신고 대상이 될 수 있으며 [report.md](./report.md)와 연결된다.

## 테이블 정의

### ratings

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| user_id | UUID | NOT NULL, FK → users.id | |
| target_type | VARCHAR(20) | NOT NULL | STORE / PRODUCT |
| target_id | UUID | NOT NULL | 다형 연관 대상 (FK 없음) |
| score | SMALLINT | NOT NULL, CHECK (1~5) | 별점 |
| content | VARCHAR(500) | | 한줄평 (선택) |
| created_at | TIMESTAMP | NOT NULL | |
| updated_at | TIMESTAMP | NOT NULL | |

- 제약: `uk_ratings_user_target` — UNIQUE(user_id, target_type, target_id), `chk_ratings_score` — CHECK(score BETWEEN 1 AND 5)

```sql
CREATE TABLE ratings (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    target_type VARCHAR(20) NOT NULL,
    target_id UUID NOT NULL,
    score SMALLINT NOT NULL,
    content VARCHAR(500),
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL,
    CONSTRAINT uk_ratings_user_target UNIQUE (user_id, target_type, target_id),
    CONSTRAINT chk_ratings_score CHECK (score BETWEEN 1 AND 5)
);
```

## 관련 도메인
User, Store, Product, Report.

## MSA 분리 시 소속 (예상)
Commerce Service.
