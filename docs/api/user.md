# User API

도메인 설명은 [docs/domain/user.md](../domain/user.md) 참고. 공통 규칙(에러 포맷, 상태 코드 등)은 [README.md](./README.md) 참고.

## 1. 회원가입

`POST /api/v1/users/signup`

인증: 불필요

### Request

```json
{
  "email": "user@example.com",
  "password": "P@ssw0rd123",
  "nickname": "kibong"
}
```

| 필드 | 타입 | 검증 규칙 |
|---|---|---|
| email | string | 이메일 형식, 최대 255자 |
| password | string | 8~64자, 영문+숫자+특수문자 각 1개 이상 |
| nickname | string | 2~20자 |

### Response `201 Created`

```json
{
  "id": 1,
  "email": "user@example.com",
  "nickname": "kibong",
  "role": "USER",
  "status": "ACTIVE",
  "emailVerified": false,
  "createdAt": "2026-08-24T10:00:00"
}
```

### Errors

| code | status | 설명 |
|---|---|---|
| VALIDATION_ERROR | 400 | 요청 필드 검증 실패 |
| EMAIL_ALREADY_EXISTS | 409 | 이미 가입된 이메일 |

---

## 2. 이메일 인증

### 2-1. 인증 코드 발송

`POST /api/v1/users/email-verifications`

인증: 불필요

**Request**
```json
{ "email": "user@example.com" }
```

**Response** `200 OK` (본문 없음)

### 2-2. 인증 코드 확인

`POST /api/v1/users/email-verifications/confirm`

인증: 불필요

**Request**
```json
{ "email": "user@example.com", "code": "482913" }
```

**Response** `200 OK`
```json
{ "emailVerified": true }
```

### Errors

| code | status | 설명 |
|---|---|---|
| INVALID_VERIFICATION_CODE | 400 | 코드 불일치 |
| VERIFICATION_CODE_EXPIRED | 400 | 코드 만료 (Redis TTL 초과) |
| USER_NOT_FOUND | 404 | 해당 이메일의 유저 없음 |

---

## 3. 로그인

`POST /api/v1/users/login`

인증: 불필요

### Request

```json
{ "email": "user@example.com", "password": "P@ssw0rd123" }
```

### Response `200 OK`

```json
{
  "accessToken": "eyJhbGciOi...",
  "refreshToken": "eyJhbGciOi...",
  "tokenType": "Bearer",
  "expiresIn": 3600
}
```

### Errors

| code | status | 설명 |
|---|---|---|
| INVALID_CREDENTIALS | 401 | 이메일 또는 비밀번호 불일치 |
| ACCOUNT_WITHDRAWN | 403 | 탈퇴한 계정 (`status = WITHDRAWN`) |
| ACCOUNT_BANNED | 403 | 정지된 계정 (`status = BANNED`) |

---

## 4. 토큰 재발급 / 로그아웃

### 4-1. Access Token 재발급

`POST /api/v1/users/token/refresh`

인증: 불필요 (refreshToken으로 대체)

**Request**
```json
{ "refreshToken": "eyJhbGciOi..." }
```

**Response** `200 OK` — 로그인 응답과 동일한 형태

### 4-2. 로그아웃

`POST /api/v1/users/logout`

인증: 필요

- 요청한 유저의 refreshToken을 Redis에서 무효화한다.

**Response** `204 No Content`

### Errors

| code | status | 설명 |
|---|---|---|
| INVALID_REFRESH_TOKEN | 401 | refreshToken 만료/위조/이미 로그아웃됨 |

---

## 5. 비밀번호 재설정

### 5-1. 재설정 요청

`POST /api/v1/users/password-reset`

인증: 불필요

**Request**
```json
{ "email": "user@example.com" }
```

**Response** `200 OK` (본문 없음, 이메일로 코드 발송)

### 5-2. 재설정 확인

`POST /api/v1/users/password-reset/confirm`

인증: 불필요

**Request**
```json
{ "email": "user@example.com", "code": "482913", "newPassword": "NewP@ss123" }
```

**Response** `200 OK` (본문 없음)

### Errors

| code | status | 설명 |
|---|---|---|
| INVALID_VERIFICATION_CODE | 400 | 코드 불일치/만료 |
| VALIDATION_ERROR | 400 | 새 비밀번호 정책 위반 |

---

## 6. 내 정보 조회/수정

### 6-1. 조회

`GET /api/v1/users/me`

인증: 필요

**Response** `200 OK`
```json
{
  "id": 1,
  "email": "user@example.com",
  "nickname": "kibong",
  "role": "USER",
  "status": "ACTIVE",
  "emailVerified": true,
  "createdAt": "2026-08-24T10:00:00",
  "updatedAt": "2026-08-24T10:00:00"
}
```

### 6-2. 수정

`PATCH /api/v1/users/me`

인증: 필요

**Request**
```json
{ "nickname": "new-nickname" }
```

**Response** `200 OK` — 조회와 동일한 형태

---

## 7. 점주 전환 신청

`POST /api/v1/users/me/owner-registration`

인증: 필요 (`role = USER`인 계정만 호출 가능)

### Request

```json
{ "businessRegistrationNumber": "123-45-67890" }
```

### Response `200 OK`

```json
{ "role": "OWNER" }
```

- MVP 정책: 서류 심사 없이 즉시 승인(`role`이 즉시 `OWNER`로 전환). 이후 실제 심사 프로세스로 확장 가능.

### Errors

| code | status | 설명 |
|---|---|---|
| ALREADY_OWNER | 409 | 이미 `role = OWNER`인 계정 |
| VALIDATION_ERROR | 400 | 사업자등록번호 형식 오류 |

---

## 권한(Role) 정리

| API | 필요 권한 |
|---|---|
| 회원가입 / 로그인 / 이메일 인증 / 비밀번호 재설정 / 토큰 재발급 | 없음 (비로그인) |
| 내 정보 조회/수정, 로그아웃, 점주 전환 신청 | 로그인한 모든 사용자 (`USER`/`OWNER`/`ADMIN`) |

Store/Product 등록처럼 `role = OWNER`만 접근 가능한 API는 각 도메인의 API 문서(예: `store.md`)에서 별도로 명시하고, Controller에는 `@PreAuthorize("hasRole('OWNER')")`를 적용한다.
