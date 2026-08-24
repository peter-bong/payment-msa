# API 명세서 공통 규칙

도메인별 상세 API 스펙은 이 폴더에 파일로 분리해서 관리한다 (예: [user.md](./user.md)). 전체 로드맵/데이터 모델은 [../monolith-implementation-plan.md](../monolith-implementation-plan.md), 도메인 자체 설명은 [../domain](../domain/README.md) 참고.

## Base URL

모든 API는 `/api/v1`로 시작한다.

## 인증

- 인증이 필요한 API는 `Authorization: Bearer {accessToken}` 헤더를 요구한다.
- 각 API 스펙 문서에서 인증 필요 여부를 `인증: 필요` / `인증: 불필요`로 명시한다.

## 공통 에러 응답 포맷

```json
{
  "code": "VALIDATION_ERROR",
  "message": "이메일 형식이 올바르지 않습니다.",
  "errors": [
    { "field": "email", "reason": "이메일 형식이 올바르지 않습니다." }
  ]
}
```

- `errors` 필드는 검증 실패(400) 응답에만 포함되고, 그 외 에러는 `code` + `message`만 내려준다.
- `code`는 `SCREAMING_SNAKE_CASE`로 통일한다 (예: `EMAIL_ALREADY_EXISTS`, `INVALID_CREDENTIALS`).

## HTTP 상태 코드 규칙

| 상태 코드 | 의미 |
|---|---|
| 200 | 조회/처리 성공 |
| 201 | 생성 성공 (Location 헤더 또는 생성된 리소스 반환) |
| 204 | 처리 성공, 응답 본문 없음 |
| 400 | 요청 검증 실패 (`VALIDATION_ERROR`) |
| 401 | 인증 실패/토큰 없음·만료 |
| 403 | 인증은 됐지만 권한 없음 (역할 불일치 등) |
| 404 | 리소스 없음 |
| 409 | 중복/충돌 (예: 이미 가입된 이메일) |

## 페이지네이션 규칙

목록 조회 API는 `page`(0-base), `size` 쿼리 파라미터를 받고, 아래 형태로 응답한다.

```json
{
  "content": [ ... ],
  "page": 0,
  "size": 20,
  "totalElements": 42,
  "totalPages": 3
}
```
