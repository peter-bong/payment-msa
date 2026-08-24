# Category (분류)

## 정의
Store와 Product를 분류해 탐색/필터링을 돕는 보조 도메인.

## 특징
- Store, Product 양쪽에서 각각 `category_id`로 참조한다 (다형 연관이 아니라 단순 FK).
- 비즈니스 규칙이 거의 없는 참조성 도메인으로, 주로 탐색 UX를 위한 목적이다.
- 지금은 단일 레벨로 시작하고, 대분류/소분류 같은 계층 구조가 필요해지면 `parent_id`를 추가하는 확장 여지를 열어둔다.

## 테이블 정의

### categories

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| name | VARCHAR(50) | NOT NULL | 분류명 |
| parent_id | UUID | FK → categories.id | 상위 분류 (계층 구조 확장용, 지금은 NULL만 사용) |
| created_at | TIMESTAMP | NOT NULL | |
| updated_at | TIMESTAMP | NOT NULL | |

```sql
CREATE TABLE categories (
    id UUID PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    parent_id UUID REFERENCES categories(id),
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);
```

## 관련 도메인
Store, Product.

## MSA 분리 시 소속 (예상)
Commerce Service 내 Catalog 영역.
