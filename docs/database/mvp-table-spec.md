# Dona Nobis Pacem MVP 테이블 명세서

- 상태: 초안 (정책 및 컬럼 검토 전)
- 수정일: 2026-12-26
- 기준: [MVP ERD](../erd/mvp-erd-draft.md)
- DB: PostgreSQL
- SQL 도식화: [ERDCloud 가져오기용 SQL](../erd/mvp-erdcloud.sql)

ERD의 13개 테이블을 컬럼 단위로 정리한다. 아래 길이, 기본값, 상태값과 제약은 구현 전 검토할 제안이다. 단일 매장을 가정하며 평가, 포인트, 주문, 결제, 정산은 MVP 범위에서 제외한다.

## 표기 및 공통 규칙

- `NULL`의 `허용`은 값이 없을 수 있다는 뜻이다. `—`는 DB 기본값이 없다는 뜻이다.
- `PK`는 기본 키, `FK`는 외래 키, `UQ`는 유일 제약이다. 복합 제약은 각 표 아래에 적는다.
- UUID는 각 엔터티에서 생성한다. `BaseEntity`는 식별자를 포함하지 않고 세 시각 컬럼을 제공한다.
- 모든 테이블은 `created_at`, `updated_at`, `deleted_at`을 가진다. JPA의 `LocalDateTime`에 대응하는 PostgreSQL `timestamp(6) without time zone`에 UTC 값을 저장한다.
- 생성·수정 시각은 JPA Auditing으로 기록한다. Auditing의 시간 공급자도 UTC를 사용하도록 구성한다. 이벤트 시각은 해당 업무 동작에서 설정한다.
- `deleted_at`은 활성 행에서 NULL이다. 논리 삭제 시 최초 삭제 시각을 유지한다. 일반 조회에서는 삭제된 행을 제외하고, 복원은 필요한 도메인에서만 수행한다.
- 외래 키는 우선 `NO ACTION`으로 제안한다. 논리 삭제는 FK를 삭제하지 않는다. 유일 제약은 삭제된 행에도 적용되므로 재등록 시 기존 행 복원 여부를 결정한다.
- 문자열 길이, 상태값, 기본값과 제약은 검토할 제안이다. 표의 기본값은 DB 기본값 후보다. JPA에서도 새 엔터티의 초기값을 일치시킨다.

## 1. users · 회원

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK, 회원 식별자 |
| username | varchar(50) | 불가 | — | UQ, 계정 사용자명 |
| phone_number | varchar(20) | 허용 | — | UQ, 전화번호 표기 방식은 정책 확정 필요 |
| nickname | varchar(30) | 불가 | — | UQ 제안, 중복 정책 검토 |
| email | varchar(254) | 허용 | — | UQ, 이메일 주소 |
| user_role | varchar(20) | 불가 | `USER` | `UserRole` enum 문자열: `USER`, `RULEMASTER`, `ADMIN` |
| rulemaster_grade | varchar(20) | 허용 | — | `RULEMASTER`만 값 보유. `RulemasterGrade` enum 문자열: `APPRENTICE`, `WIZARD`, `ARCHMAGE`, `SAGE` |
| rulemaster_available | boolean | 불가 | `false` | 룰마 호출 수신 상태. 룰마가 아니면 false |
| created_at | timestamp(6) | 불가 | — | BaseEntity, UTC 생성 시각 |
| updated_at | timestamp(6) | 불가 | — | BaseEntity, UTC 수정 시각 |
| deleted_at | timestamp(6) | 허용 | — | BaseEntity, UTC 논리 삭제 시각 |

일반 회원·룰마·관리자 구분은 `UserRole` enum을 `user_role`에 문자열로 저장한다. 전화번호와 이메일은 각각 선택 입력이며, 회원은 등록된 전화번호·이메일 또는 연결된 소셜 계정으로 로그인한다. 소셜 계정은 `user_social_accounts`에서 회원과 연결한다. 룰마 등급은 `RulemasterGrade` enum을 `rulemaster_grade`에 저장한다. 룰마 여부와 등급이 한 회원에게 적용되므로 별도 `rulemaster_profiles` 테이블은 두지 않는다.

제공된 `User.java` 예시와 맞출 때는 `userRole`을 `user_role`에 대응하고, `userId`는 이 문서의 `users.id`에 대응한다. `BaseEntity`의 생성·수정·논리 삭제 시각은 공통으로 상속한다. `username`, `nickname`, `email`, `phone_number`를 회원 행에 둔다. `password` 로그인 방식은 확정되지 않아 넣지 않았다. 상세 주소·생일을 위한 `UserInfo`, 계정 상태와 마지막 로그아웃 시각도 현재 기능에서 사용하지 않아 보류한다.

## 2. user_social_accounts · 소셜 로그인 연결

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK |
| user_id | uuid | 불가 | — | FK → `users.id` |
| provider | varchar(30) | 불가 | — | 소셜 제공자 코드, 예: `GOOGLE`, `KAKAO` |
| provider_user_id | varchar(255) | 불가 | — | 해당 제공자에서 발급한 회원 식별자 |
| linked_at | timestamp(6) | 불가 | — | 연결 시각, UTC |
| created_at | timestamp(6) | 불가 | — | BaseEntity, UTC 생성 시각 |
| updated_at | timestamp(6) | 불가 | — | BaseEntity, UTC 수정 시각 |
| deleted_at | timestamp(6) | 허용 | — | BaseEntity, UTC 논리 삭제 시각 |

UQ: `(provider, provider_user_id)`로 같은 소셜 계정을 한 번만 연결한다. `(user_id, provider)`도 유일하게 두어 회원당 제공자별 연결을 하나로 제한한다. OAuth 토큰은 이 테이블에 저장하지 않는다.

## 3. games · 게임 카탈로그

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK |
| title | varchar(200) | 불가 | — | 게임명 |
| description | text | 허용 | — | 설명 |
| genre_code | varchar(20) | 불가 | — | 장르 코드, 목록 확정 필요 |
| difficulty | numeric(3,2) | 불가 | — | 사장이 부여한 난이도 |
| min_players | smallint | 불가 | — | 최소 인원, 1 이상 |
| max_players | smallint | 불가 | — | 최대 인원, 최소 인원 이상 |
| estimated_minutes | smallint | 불가 | — | 게임 한 판의 예상 소요 시간(분), 1 이상 |
| status | varchar(20) | 불가 | `ACTIVE` | `ACTIVE`, `INACTIVE` 제안 |
| created_at | timestamp(6) | 불가 | — | BaseEntity, UTC 생성 시각 |
| updated_at | timestamp(6) | 불가 | — | BaseEntity, UTC 수정 시각 |
| deleted_at | timestamp(6) | 허용 | — | BaseEntity, UTC 논리 삭제 시각 |

CHECK 후보: `min_players >= 1 AND max_players >= min_players`, `estimated_minutes > 0`. 방의 `expected_minutes`는 사용자가 해당 모임에 예상한 시간이고 이 값은 게임 자체의 평균 시간을 나타낸다. 난이도 범위는 구간 정책 확정 후 제한한다. 게임명 중복 판정은 별도 정책이다.

## 4. store_game_inventory · 매장 보유 정보

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| game_id | uuid | 불가 | — | PK, FK → `games.id` |
| management_number | varchar(40) | 불가 | — | UQ, 보유 게임 종류별 관리 코드. ERDCloud 초안에서는 보유 수량과 별개인 게임 단위 코드 |
| quantity | smallint | 불가 | `1` | 보유 수량, 0 이상 |
| created_at | timestamp(6) | 불가 | — | BaseEntity, UTC 생성 시각 |
| updated_at | timestamp(6) | 불가 | — | BaseEntity, UTC 수정 시각 |
| deleted_at | timestamp(6) | 허용 | — | BaseEntity, UTC 논리 삭제 시각 |

지참 게임은 보유 행이 없다. 이 초안은 게임 종류당 보유 행 하나와 관리 코드 하나를 가정한다. 관리번호는 보유 수량 각각의 일련번호가 아니다. 실물 복사본별 추적이 필요해지면 별도 재고 단위 테이블로 변경한다. 관리번호 형식은 장르·난이도·일련번호 정책에 맞춰 확정한다.

## 5. game_registration_requests · 게임 등록 요청

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK |
| requester_user_id | uuid | 불가 | — | FK → `users.id`, 요청 회원 |
| reviewed_by_user_id | uuid | 허용 | — | FK → `users.id`, 검토자 |
| approved_game_id | uuid | 허용 | — | FK → `games.id`, 승인 결과 |
| title | varchar(200) | 불가 | — | 요청 게임명 |
| description | text | 허용 | — | 요청 설명 |
| genre_code | varchar(20) | 허용 | — | 요청 장르 후보 |
| difficulty | numeric(3,2) | 허용 | — | 요청 시 미입력 가능, 사장이 확정 |
| min_players | smallint | 허용 | — | 최소 인원 |
| max_players | smallint | 허용 | — | 최대 인원 |
| estimated_minutes | smallint | 허용 | — | 예상 시간(분) |
| status | varchar(20) | 불가 | `PENDING` | `PENDING`, `APPROVED`, `REJECTED` 제안 |
| requested_at | timestamp(6) | 불가 | — | 요청 시각 |
| reviewed_at | timestamp(6) | 허용 | — | 검토 시각 |
| created_at | timestamp(6) | 불가 | — | BaseEntity, UTC 생성 시각 |
| updated_at | timestamp(6) | 불가 | — | BaseEntity, UTC 수정 시각 |
| deleted_at | timestamp(6) | 허용 | — | BaseEntity, UTC 논리 삭제 시각 |

승인 시 결과 게임과 검토자를 연결한다. 입력 필수 항목, 중복 요청 처리, 반려 사유 저장 여부는 확정이 필요하다.

## 6. rulemaster_grade_policies · 룰마 등급 기준

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| grade_code | varchar(20) | 불가 | — | PK, 등급 코드 |
| grade_name | varchar(40) | 불가 | — | 표시 이름 |
| required_beginner_games | smallint | 불가 | — | 초급 마스터 수, 0 이상 |
| required_intermediate_games | smallint | 불가 | — | 중급 마스터 수, 0 이상 |
| required_advanced_games | smallint | 불가 | — | 고급 마스터 수, 0 이상 |
| required_sessions | smallint | 불가 | — | 누적 진행 횟수, 0 이상 |
| updated_by_user_id | uuid | 허용 | — | FK → `users.id`, 마지막 변경자 |
| created_at | timestamp(6) | 불가 | — | BaseEntity, UTC 생성 시각 |
| updated_at | timestamp(6) | 불가 | — | BaseEntity, UTC 수정 시각 |
| deleted_at | timestamp(6) | 허용 | — | BaseEntity, UTC 논리 삭제 시각 |

견습 마법사의 초급 5개·중급 3개·고급 1개는 기획서 기준이다. 상위 등급 수치와 진행 횟수 산정 방식은 확정 전 입력하지 않는다. 등급별 정책 이력과 구간 경계값 저장 구조는 추가 논의한다.

## 7. rulemaster_game_masteries · 마스터 승인

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK |
| rulemaster_user_id | uuid | 불가 | — | FK → `users.id` (UserRole=RULEMASTER) |
| game_id | uuid | 불가 | — | FK → `games.id` |
| approved_by_user_id | uuid | 불가 | — | FK → `users.id`, 승인 관리자 |
| approved_at | timestamp(6) | 불가 | — | 승인 시각 |
| created_at | timestamp(6) | 불가 | — | BaseEntity, UTC 생성 시각 |
| updated_at | timestamp(6) | 불가 | — | BaseEntity, UTC 수정 시각 |
| deleted_at | timestamp(6) | 허용 | — | BaseEntity, UTC 논리 삭제 시각 |

UQ: `(rulemaster_user_id, game_id)`. 동일 게임에 대한 중복 승인을 막는다. 승인 취소 이력이 필요하면 별도 이력 구조를 검토한다.

## 8. cafe_tables · 매장 테이블

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK |
| table_number | varchar(20) | 불가 | — | UQ, 매장 내 테이블 번호 |
| qr_payload | varchar(255) | 불가 | — | UQ, QR에 연결되는 값 |
| is_active | boolean | 불가 | `true` | 사용 가능 여부 |
| created_at | timestamp(6) | 불가 | — | BaseEntity, UTC 생성 시각 |
| updated_at | timestamp(6) | 불가 | — | BaseEntity, UTC 수정 시각 |
| deleted_at | timestamp(6) | 허용 | — | BaseEntity, UTC 논리 삭제 시각 |

QR 교체 이력 관리 여부와 payload 형식은 결정이 필요하다.

## 9. check_ins · 개인 체크인

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK |
| user_id | uuid | 불가 | — | FK → `users.id` |
| cafe_table_id | uuid | 불가 | — | FK → `cafe_tables.id` |
| checked_in_at | timestamp(6) | 불가 | — | 이용 시작 시각 |
| checked_out_at | timestamp(6) | 허용 | — | 이용 종료 시각 |
| created_at | timestamp(6) | 불가 | — | BaseEntity, UTC 생성 시각 |
| updated_at | timestamp(6) | 불가 | — | BaseEntity, UTC 수정 시각 |
| deleted_at | timestamp(6) | 허용 | — | BaseEntity, UTC 논리 삭제 시각 |

CHECK 후보: `checked_out_at IS NULL OR checked_out_at > checked_in_at`. 회원당 활성 체크인 하나를 채택하면 `checked_out_at IS NULL` 조건의 `user_id` 부분 유일 인덱스를 검토한다.

## 10. rooms · 방

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK |
| created_by_user_id | uuid | 불가 | — | FK → `users.id`, 방 생성자 |
| game_id | uuid | 허용 | — | FK → `games.id`, 추천 요청 시 미선택 가능 |
| title | varchar(100) | 불가 | — | 방 제목 |
| status | varchar(20) | 불가 | `RECRUITING` | `RECRUITING`, `CLOSED`, `IN_PROGRESS`, `ENDED` |
| genre_code | varchar(20) | 허용 | — | 모집 장르 |
| difficulty | numeric(3,2) | 허용 | — | 모집 난이도 |
| experience_level | varchar(20) | 불가 | — | `BEGINNER`, `INTERMEDIATE`, `ADVANCED` 제안 |
| expected_minutes | smallint | 불가 | — | 이 모임에 예상하는 시간(분), 1 이상 |
| min_members | smallint | 불가 | — | 최소 인원, 1 이상 |
| max_members | smallint | 불가 | — | 최대 인원, 최소 인원 이상 |
| needs_rulemaster | boolean | 불가 | `false` | 룰마 필요 여부 |
| started_at | timestamp(6) | 허용 | — | 플레이 시작 시각 |
| ended_at | timestamp(6) | 허용 | — | 종료 시각 |
| created_at | timestamp(6) | 불가 | — | BaseEntity, UTC 생성 시각 |
| updated_at | timestamp(6) | 불가 | — | BaseEntity, UTC 수정 시각 |
| deleted_at | timestamp(6) | 허용 | — | BaseEntity, UTC 논리 삭제 시각 |

CHECK 후보: `min_members >= 1 AND max_members >= min_members`, `expected_minutes > 0`. 상태 전환과 종료 시각 일관성은 애플리케이션에서 확인한다. 방 생성자와 현재 방장이 달라질 수 있는지는 결정이 필요하다.

## 11. room_members · 방 참여

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK |
| room_id | uuid | 불가 | — | FK → `rooms.id` |
| user_id | uuid | 불가 | — | FK → `users.id` |
| check_in_id | uuid | 허용 | — | FK → `check_ins.id`, 참여 시 확인한 체크인 |
| participation_type | varchar(20) | 불가 | `PLAYER` | `PLAYER`, `RULEMASTER` 제안 |
| is_host | boolean | 불가 | `false` | 방장 여부 |
| joined_at | timestamp(6) | 불가 | — | 참여 시각 |
| left_at | timestamp(6) | 허용 | — | 퇴장 시각 |
| created_at | timestamp(6) | 불가 | — | BaseEntity, UTC 생성 시각 |
| updated_at | timestamp(6) | 불가 | — | BaseEntity, UTC 수정 시각 |
| deleted_at | timestamp(6) | 허용 | — | BaseEntity, UTC 논리 삭제 시각 |

UQ 후보: `(room_id, user_id)`. CHECK 후보: `left_at IS NULL OR left_at >= joined_at`. 체크인 회원과 참여 회원의 일치 및 방장 한 명 유지는 애플리케이션에서 확인한다. 재참여 이력 보존 방식에 따라 유일 제약을 재검토한다.

## 12. rulemaster_calls · 룰마 호출

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK |
| room_id | uuid | 불가 | — | FK → `rooms.id` |
| requested_by_user_id | uuid | 불가 | — | FK → `users.id`, 요청자 |
| game_id | uuid | 허용 | — | FK → `games.id`, 대상 게임 |
| accepted_by_user_id | uuid | 허용 | — | FK → `users.id` (UserRole=RULEMASTER), 응답 룰마 |
| request_type | varchar(20) | 불가 | — | `RULE_EXPLANATION`, `GAME_RECOMMENDATION` 제안 |
| status | varchar(20) | 불가 | `PENDING` | `PENDING`, `ACCEPTED`, `CANCELLED` 제안 |
| requested_at | timestamp(6) | 불가 | — | 요청 시각 |
| responded_at | timestamp(6) | 허용 | — | 응답 시각 |
| created_at | timestamp(6) | 불가 | — | BaseEntity, UTC 생성 시각 |
| updated_at | timestamp(6) | 불가 | — | BaseEntity, UTC 수정 시각 |
| deleted_at | timestamp(6) | 허용 | — | BaseEntity, UTC 논리 삭제 시각 |

게임 설명 요청의 대상 게임, 마스터 승인 여부, 응답자의 참여 등록을 함께 확인한다. 동시 수락과 호출 횟수 제한은 처리 정책으로 결정한다.

## 13. chat_messages · 방 채팅

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK |
| room_id | uuid | 불가 | — | FK → `rooms.id` |
| sender_user_id | uuid | 불가 | — | FK → `users.id` |
| content | text | 불가 | — | 메시지 본문, 공백 및 길이 기준 확정 필요 |
| created_at | timestamp(6) | 불가 | — | BaseEntity, UTC 생성 시각 |
| updated_at | timestamp(6) | 불가 | — | BaseEntity, UTC 수정 시각 |
| deleted_at | timestamp(6) | 허용 | — | BaseEntity, UTC 논리 삭제 시각 |

종료된 방의 새 메시지는 허용하지 않는다. 사용자 화면에서는 방 종료 후 숨기고 서버에서는 기획서에 따라 12개월 보관 후 삭제한다. 물리 삭제와 논리 삭제 중 보관 만료에 적용할 방식은 별도 결정한다. 보관 기산점은 확정이 필요하다.

## 인덱스 후보

PK와 UQ의 인덱스 외에 조회 패턴에 따라 다음을 검토한다. PostgreSQL은 FK 선언만으로 참조하는 쪽 인덱스를 자동 생성하지 않는다.

| 테이블 | 컬럼 | 목적 |
|---|---|---|
| games | `genre_code, status` | 장르별 게임 목록 |
| game_registration_requests | `status, requested_at` | 검토 대기 목록 |
| rulemaster_game_masteries | `game_id` | 게임별 룰마 조회 |
| check_ins | `user_id, checked_in_at` | 회원 이용 이력 |
| rooms | `status, created_at` | 모집 및 진행 방 목록 |
| room_members | `user_id, left_at` | 회원의 참여 상태 조회 |
| rulemaster_calls | `room_id, requested_at` | 방 호출 내역 |
| chat_messages | `room_id, created_at, id` | 방별 채팅 페이지 조회 |
| chat_messages | `created_at` | 보관 기간에 따른 정리 |

## ERD와 명세의 차이 및 결정 사항

1. `UserRole`은 `USER`, `RULEMASTER`, `ADMIN`으로 둔다. 별도 프로필 없이 `users.rulemaster_grade`와 `users.rulemaster_available`로 룰마 전용 값을 표현한다.
2. `RulemasterGrade` 값은 `APPRENTICE`, `WIZARD`, `ARCHMAGE`, `SAGE`를 제안한다. 등급 조건은 `rulemaster_grade_policies`에서 관리자 설정값으로 관리한다.
3. 마스터 게임과 룰마는 다대다이므로 `rulemaster_game_masteries`는 유지한다. 룰마 ID의 FK는 `users.id`를 참조한다.
4. 게임 등록 요청은 기획서상 MVP에 포함된 회원 제안 및 관리자 승인 흐름을 지원하므로 유지한다. 직접 등록만 MVP로 삼기로 바꾸면 이 테이블을 제거할 수 있다.
5. 실물 재고 단위, 관리번호 발급, 승인 시 입력 필수값을 확정한다.
6. 체크인 중복, 방 참여 시 체크인 필수 여부, 퇴장 후 재참여, 방장 승계를 확정한다.
7. 난이도 구간 경계, 상위 등급 조건, 호출 상태와 추천 요청 흐름을 확정한다.
8. 논리 삭제된 행의 유일 키 재사용 및 복원 정책을 확정한다.
9. 룰마 진행 횟수를 어떤 참여 기록으로 집계할지 결정한다. 평가 도입 전후 인정 기준은 별도 검토한다.

## 다음 작업

정책을 결정한 뒤 ERD와 이 문서를 함께 갱신한다. 이어 PostgreSQL DDL과 OpenAPI 요청·응답 명세를 작성한다. 구현 시 제약과 인덱스는 실제 조회 및 상태 전환 방식에 맞춰 확정한다.

## 주요 컬럼의 의미

- `games.estimated_minutes`는 해당 보드게임 한 판의 일반적인 예상 플레이 시간이다. `rooms.expected_minutes`는 방을 만든 사용자가 이번 모임에 예상해 입력하는 시간이다.
- `store_game_inventory.management_number`는 매장에서 게임 종류를 찾기 위한 관리 코드다. 현재 초안은 게임 종류당 코드 하나와 수량을 저장한다. 실물 상자마다 코드를 붙이는 요구가 확인되면 재고 구조를 바꾼다.
- `game_registration_requests.requester_user_id`는 등록 제안 회원, `reviewed_by_user_id`는 처리한 관리자, `approved_game_id`는 승인 후 생성되거나 연결된 카탈로그 게임이다. 대기 중에는 뒤 두 값이 NULL이다.

## JPA 공통 매핑

`@MappedSuperclass`인 `BaseEntity`의 `createdAt`, `updatedAt`, `deletedAt`을 각 엔터티가 상속한다. `@CreatedDate`와 `@LastModifiedDate`는 Auditing으로 채운다. UTC 시간 공급자를 사용해야 JVM 기본 시간대의 영향을 피할 수 있다. `softDelete()`는 삭제 시각이 비어 있을 때만 기록한다. `restoreDeletedAt()`은 복원이 필요한 하위 도메인에서만 사용한다.

현재 `BaseEntity`에는 ID가 없으므로 각 엔터티가 키를 선언한다. `store_game_inventory.game_id`는 `games.id`를 기본키와 외래키로 함께 사용하므로 JPA에서 `@MapsId` 매핑을 검토한다. 룰마 프로필 테이블은 두지 않으며 룰마 전용 속성은 `User` 엔터티에 둔다. 논리 삭제한 행은 조회 조건에서 제외하도록 저장소 조회를 구성한다.

## 제약 검토

- `user_role`은 `USER`, `RULEMASTER`, `ADMIN` 중 하나다. `rulemaster_grade`는 `RULEMASTER`일 때만 값이 있으며, 나머지 역할은 NULL이다. `rulemaster_available` 기본값은 false다.
- 전화번호와 이메일은 각각 유일하다. 전화번호·이메일·소셜 계정 중 하나 이상은 로그인 수단으로 연결되어야 하며, 이 조건은 여러 테이블을 확인하므로 애플리케이션에서 보장한다.

- 게임과 방은 최소 인원이 1 이상이고 최대 인원이 최소 인원 이상이어야 한다. 예상 시간은 양수로 제한한다.
- 등급별 요구 수와 재고 수량은 0 이상으로 제한한다.
- 체크아웃과 퇴장 시각은 각각 체크인과 참여 시각 이후로 제한한다.
- 승인된 등록 요청에는 검토자, 검토 시각, 결과 게임이 필요하다. 호출 수락 시에는 응답자와 응답 시각이 필요하다.
- SQL 가져오기 자료에는 도식화에 필요한 키와 유일 제약을 담았다. 위 CHECK와 조회 인덱스는 운영 DDL에서 확정한다.

ERDCloud SQL은 관계를 시각화하기 위한 가져오기 자료다. 운영 DDL과 마이그레이션은 정책 확정 후 별도로 작성한다.
