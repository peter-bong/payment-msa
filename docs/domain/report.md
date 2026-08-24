# Report (신고)

## 정의
부적절한 콘텐츠(별점/리뷰, 가게, 상품, 유저)를 신고하는 도메인.

## 특징
- `target_type`(RATING / STORE / PRODUCT / USER) + `target_id` 다형 연관으로 신고 대상을 포괄적으로 표현한다.
- `status`(PENDING / RESOLVED / REJECTED)로 처리 상태를 관리하고, `resolved_by`로 처리한 관리자(`role = ADMIN`인 User)를 추적한다.
- 신고가 누적되면 대상(Rating 숨김, Store/Product 상태 변경, User 정지 등) 조치로 이어지는 관리자 워크플로우의 입력 데이터 역할을 한다.

## 테이블 정의

### reports

| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| id | UUID | PK | 기본키 |
| reporter_user_id | UUID | NOT NULL, FK → users.id | 신고자 |
| target_type | VARCHAR(20) | NOT NULL | RATING / STORE / PRODUCT / USER |
| target_id | UUID | NOT NULL | 다형 연관 대상 (FK 없음) |
| reason | VARCHAR(500) | NOT NULL | |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'PENDING' | PENDING / RESOLVED / REJECTED |
| resolved_by | UUID | FK → users.id | 처리한 관리자 |
| resolved_at | TIMESTAMP | | |
| created_at | TIMESTAMP | NOT NULL | |

- 인덱스: `idx_reports_target` (target_type, target_id)

```sql
CREATE TABLE reports (
    id UUID PRIMARY KEY,
    reporter_user_id UUID NOT NULL REFERENCES users(id),
    target_type VARCHAR(20) NOT NULL,
    target_id UUID NOT NULL,
    reason VARCHAR(500) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    resolved_by UUID REFERENCES users(id),
    resolved_at TIMESTAMP,
    created_at TIMESTAMP NOT NULL
);
CREATE INDEX idx_reports_target ON reports(target_type, target_id);
```

## 관련 도메인
User(신고자/관리자), Rating, Store, Product.

## MSA 분리 시 소속 (예상)
Commerce Service 내 Admin/Trust & Safety 영역.
