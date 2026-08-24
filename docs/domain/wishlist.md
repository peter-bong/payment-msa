# Wishlist (찜)

## 정의
유저가 나중에 다시 보기 위해 Store/Product를 저장해두는 개인 보관 목록.

## 특징
- `target_type`(STORE / PRODUCT) + `target_id`로 다형 연관을 맺어 Store/Product를 공통으로 참조한다.
- `(user_id, target_type, target_id)` unique 제약으로 중복 찜을 방지하며, 이미 찜한 대상을 다시 요청하면 토글(해제)로 동작한다.
- 순수 개인 보관 목적이며, 이 도메인 자체는 알림이나 구독을 트리거하지 않는다. 그 역할은 [follow.md](./follow.md)가 담당한다.

## 테이블 정의

### wishlists

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| user_id | UUID | NOT NULL, FK → users.id | |
| target_type | VARCHAR(20) | NOT NULL | STORE / PRODUCT |
| target_id | UUID | NOT NULL | 다형 연관 대상 (FK 없음) |
| created_at | TIMESTAMP | NOT NULL | |

- 제약: `uk_wishlists_user_target` — UNIQUE(user_id, target_type, target_id)

```sql
CREATE TABLE wishlists (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    target_type VARCHAR(20) NOT NULL,
    target_id UUID NOT NULL,
    created_at TIMESTAMP NOT NULL,
    CONSTRAINT uk_wishlists_user_target UNIQUE (user_id, target_type, target_id)
);
```

## 관련 도메인
User, Store, Product.

## MSA 분리 시 소속 (예상)
Commerce Service.
