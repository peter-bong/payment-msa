# 결제 서비스 구현 계획 (1단계: 계층형 모놀리식)

## 0. 배경 및 전략

최종 목표는 결제 서비스를 **MSA로 전환**하는 것이지만, 처음부터 여러 서비스로 쪼개면 도메인 경계가 확정되지 않은 상태에서 잘못 나눌 위험이 크다. 따라서 1단계는 **계층형(Layered) 아키텍처 기반 모놀리식**으로 먼저 구현하고, 트래픽/도메인 이해가 쌓인 뒤 2단계에서 서비스 단위로 분리한다.

- **DDD를 쓰지 않는 이유**: 결제 도메인의 애그리거트/바운디드 컨텍스트 경계를 지금 확정하면, 실제 MSA 분리 시점의 경계와 어긋날 가능성이 높다. 계층형으로 빠르게 만들고, 분리 시점에 도메인 경계를 다시 설계하는 편이 낫다.
- 다만 나중에 서비스 분리가 쉬워지도록, 계층형이더라도 **도메인별 패키지 분리**와 **경계 원칙**(8장)은 처음부터 지킨다.

## 1. 아키텍처 개요

```
Controller (Presentation)
    ↓
Service (Application/Business Logic)
    ↓
Repository (Data Access)
    ↓
Domain (Entity)
```

- 계층 간 호출은 위→아래 단방향만 허용 (Repository가 Service를 참조하지 않음)
- 외부 연동(PG사 API 등)은 `external` 패키지에서 인터페이스로 추상화

### 패키지 구조 (package-by-layer, 레이어 내부는 도메인별로 하위 구분)

```
com.kibong.paymentmsa
├── controller
│   ├── payment/
│   └── merchant/
├── service
│   ├── payment/
│   └── merchant/
├── repository
│   ├── payment/
│   └── merchant/
├── domain            # JPA 엔티티
│   ├── payment/
│   └── merchant/
├── dto
│   ├── request/
│   └── response/
├── external          # PG 연동 등 외부 API 클라이언트
│   └── pg/
├── config
└── common            # 예외, 공통 응답, 유틸
```

## 2. 핵심 도메인 범위

| 도메인 | 설명 | 우선순위 |
|---|---|---|
| Merchant | 가맹점 정보, API Key | High |
| PaymentMethod | 결제수단(카드/계좌 등) | High |
| Payment | 결제 요청/승인/취소/환불 | High |
| PaymentTransaction | 결제 상태 변경 이력(원장) | High |
| PG Adapter | PG사 연동 어댑터 (Mock부터 시작) | High |
| Idempotency | 중복 결제 방지용 키 관리 | Medium |
| Webhook | PG 콜백 수신/처리 | Medium |
| Settlement | 정산 | Low (후순위) |

## 3. 기술 스택

- **기존 유지**: Spring Boot 4.1.1, Kotlin 2.3.21, Java 25 toolchain, Gradle Kotlin DSL
- **DB**: PostgreSQL + Spring Data JPA
- **마이그레이션**: Flyway
- **캐시/락**: Redis (멱등성 키, 결제 동시성 락)
- **검증**: spring-boot-starter-validation
- **문서화**: springdoc-openapi
- **테스트**: JUnit5, Testcontainers(PostgreSQL/Redis), MockK
- **관측성**: Spring Actuator, Micrometer

> 실제 연동할 PG사가 정해지지 않았으므로, 초기에는 `PgClient` 인터페이스 + Mock 구현체로 시작하고, 나중에 실제 PG SDK(토스페이먼츠 등)로 교체 가능한 구조로 설계한다.

## 4. 데이터 모델 초안

- **merchant**: id, name, api_key, status, created_at
- **payment_method**: id, merchant_id, type(CARD/ACCOUNT), detail, created_at
- **payment**: id, merchant_id, order_id, amount, currency, status(READY/APPROVED/CANCELED/FAILED), pg_code, pg_transaction_id, idempotency_key, created_at, updated_at
- **payment_transaction**: id, payment_id, status, message, created_at (상태 변경 이력)
- **webhook_event**: id, pg_code, payload, processed, received_at

## 5. API 설계 초안

| Method | Path | 설명 |
|---|---|---|
| POST | `/api/v1/payments` | 결제 승인 요청 |
| GET | `/api/v1/payments/{paymentId}` | 결제 단건 조회 |
| GET | `/api/v1/payments` | 결제 목록 조회 |
| POST | `/api/v1/payments/{paymentId}/cancel` | 결제 취소 |
| POST | `/api/v1/payments/{paymentId}/refund` | 환불 |
| POST | `/api/v1/webhooks/pg/{pgCode}` | PG 콜백 수신 |

- 결제 승인 요청 시 `Idempotency-Key` 헤더 필수 → 중복 요청 방지

## 6. 단계별 구현 로드맵

- **Phase 0 — 기반 설정**: DB/Flyway 연결, 공통 응답/예외 처리(`common`), 로깅, Actuator
- **Phase 1 — 기본 CRUD**: Merchant, PaymentMethod 등록/조회
- **Phase 2 — 결제 플로우**: Payment 생성 → Mock PG 연동 → 승인/실패 처리
- **Phase 3 — 취소/환불**: 취소·환불 API 및 상태 전이 검증
- **Phase 4 — 동시성/멱등성**: Idempotency-Key 처리, 낙관적 락(버전 컬럼) 적용
- **Phase 5 — Webhook**: PG 콜백 수신 → 상태 동기화, 이벤트 로그 저장
- **Phase 6 — 안정화**: 통합 테스트(Testcontainers), API 문서화, 부하 테스트

## 7. 상태 전이 (Payment Status)

```
READY → APPROVED → CANCELED
   ↓
 FAILED
```

- APPROVED 이후에만 CANCELED/환불 가능
- 상태 전이는 Service 계층에서만 검증/변경 (Controller/Repository에서 직접 상태 변경 금지)

## 8. MSA 전환을 대비한 설계 원칙 (모놀리식 단계부터 지킬 것)

1. **도메인 간 직접 참조 금지**: 다른 도메인 데이터가 필요하면 해당 도메인의 Service를 통해서만 접근 (Repository 직접 참조 금지) → 추후 REST/이벤트 호출로 교체 용이
2. **트랜잭션 경계는 도메인 단위로 최소화**: 여러 도메인을 하나의 트랜잭션에 묶지 않음 → 분리 시 분산 트랜잭션 이슈 최소화
3. **외부 연동은 인터페이스로 추상화**: PG 연동, 알림 발송 등은 인터페이스 뒤에 숨김
4. **DB 테이블도 도메인별로 명확히 구분**, 도메인 간 JOIN 최소화 (분리 시 DB per service 전환 대비)
5. **도메인 이벤트는 Spring `ApplicationEvent`로 우선 처리** → 추후 Kafka 등 메시지 브로커로 교체 가능하게 설계

## 9. MSA 전환 시 예상 서비스 분리 경계 (참고용, 차후 단계)

- **Payment Service**: 결제 승인/취소/환불
- **Merchant Service**: 가맹점/결제수단 관리
- **Settlement Service**: 정산
- **Notification Service**: Webhook/알림

## 10. 미결정 항목 (추가 논의 필요)

- 실제 연동할 PG사 존재 여부 (토스페이먼츠/카카오페이 등) — 없으면 Mock PG로 계속 진행
- 가맹점 인증 방식 (API Key vs JWT)
- 배포 환경 (Docker Compose 로컬 → 이후 K8s 여부)
- MSA 전환 시점의 기준 (트래픽 임계치, 팀 규모 등)
