# Follow (가게 팔로우)

## 정의
유저가 특정 Store의 소식(신상품 등록 등)을 받아보기 위해 구독하는 관계.

## 특징
- `(user_id, store_id)` unique 제약을 가진다. Wishlist와 달리 대상이 Store로만 한정된다 (Product 팔로우는 없음).
- 팔로우 자체는 데이터 저장 그 이상의 행동을 하지 않는다. "신상품 등록" 같은 이벤트가 발생했을 때 [notification.md](./notification.md)가 이 관계를 조회해 알림을 발송하는 트리거로만 쓰인다.
- Wishlist(찜)는 "개인 보관" 목적, Follow는 "소식 구독" 목적으로 역할이 명확히 나뉜다.

## 테이블 정의

### store_follows

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| user_id | UUID | NOT NULL, FK → users.id | |
| store_id | UUID | NOT NULL, FK → stores.id | |
| created_at | TIMESTAMP | NOT NULL | |

- 제약: `uk_store_follows_user_store` — UNIQUE(user_id, store_id)

```sql
CREATE TABLE store_follows (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    store_id UUID NOT NULL REFERENCES stores(id),
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT uk_store_follows_user_store UNIQUE (user_id, store_id)
);
```

## 관련 도메인
User, Store, Notification.

## MSA 분리 시 소속 (예상)
Commerce Service.
