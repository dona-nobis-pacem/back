# Dona Nobis Pacem MVP 테이블 명세서

- 상태: 초안 (정책 및 컬럼 검토 전)
- 작성일: 2026-12-19
- 기준: [MVP ERD](../erd/mvp-erd-draft.md)
- DB: PostgreSQL

ERD의 13개 테이블을 컬럼 단위로 정리한다. 아래 길이, 기본값, 상태값과 제약은 구현 전 검토할 제안이다. 단일 매장을 가정하며 평가, 포인트, 주문, 결제, 정산은 MVP 범위에서 제외한다.

## 표기 및 공통 규칙

- `NULL` 열의 `허용`은 값이 없을 수 있다는 뜻이다. `—`는 기본값이 없으며 입력해야 한다는 뜻이다.
- `PK`는 기본 키, `FK`는 외래 키, `UQ`는 유일 제약이다. 복합 제약은 각 표 아래에 적는다.
- UUID는 애플리케이션에서 생성하는 안을 기준으로 한다. 시각은 `timestamptz`로 저장하고 생성 시각 기본값은 `now()`로 제안한다.
- `updated_at`은 변경 시 애플리케이션에서 갱신한다. 기본값만으로 자동 갱신되지는 않는다.
- 외래 키 삭제 정책은 우선 `NO ACTION`으로 제안한다. 회원과 운영 이력의 삭제·비활성화 정책은 확정 후 반영한다.
- 문자열 길이와 수치 정밀도는 초기 제안이다. 상태값은 표 아래의 후보를 기준으로 명세 확정 시 제한한다.

## 1. users · 회원

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK, 회원 식별자 |
| phone_number | varchar(20) | 불가 | — | UQ, 전화번호 표기 방식은 정책 확정 필요 |
| nickname | varchar(30) | 불가 | — | UQ 제안, 중복 정책 검토 |
| account_role | varchar(20) | 불가 | `USER` | 회원 구분: `USER`, `ADMIN` |
| created_at | timestamptz | 불가 | `now()` | 가입 시각 |
| updated_at | timestamptz | 불가 | `now()` | 수정 시각 |

룰마 여부는 `rulemaster_profiles`의 존재로 표현한다. 전화번호 보관 방식과 닉네임 변경·중복 정책은 별도 결정한다.

## 2. games · 게임 카탈로그

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK |
| title | varchar(200) | 불가 | — | 게임명 |
| description | text | 허용 | — | 설명 |
| genre_code | varchar(20) | 불가 | — | 장르 코드, 목록 확정 필요 |
| difficulty | numeric(3,2) | 불가 | — | 사장이 부여한 난이도 |
| min_players | smallint | 불가 | — | 최소 인원, 1 이상 |
| max_players | smallint | 불가 | — | 최대 인원, 최소 인원 이상 |
| estimated_minutes | smallint | 불가 | — | 예상 시간(분), 1 이상 |
| status | varchar(20) | 불가 | `ACTIVE` | `ACTIVE`, `INACTIVE` 제안 |
| created_at | timestamptz | 불가 | `now()` | 등록 시각 |
| updated_at | timestamptz | 불가 | `now()` | 수정 시각 |

CHECK 후보: `min_players >= 1 AND max_players >= min_players`, `estimated_minutes > 0`. 난이도 범위는 구간 정책 확정 후 제한한다. 게임명 중복 판정은 별도 정책이다.

## 3. store_game_inventory · 매장 보유 정보

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| game_id | uuid | 불가 | — | PK, FK → `games.id` |
| management_number | varchar(40) | 불가 | — | UQ, 매장 관리번호 |
| quantity | smallint | 불가 | `1` | 보유 수량, 0 이상 |
| updated_at | timestamptz | 불가 | `now()` | 수정 시각 |

지참 게임은 보유 행이 없다. 초안은 게임당 한 행을 가정한다. 실물마다 관리번호가 필요하면 별도 실물 테이블로 변경한다. 관리번호 형식은 장르·난이도·일련번호 정책에 맞춰 확정한다.

## 4. game_registration_requests · 게임 등록 요청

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
| requested_at | timestamptz | 불가 | `now()` | 요청 시각 |
| reviewed_at | timestamptz | 허용 | — | 검토 시각 |

승인 시 결과 게임과 검토자를 연결한다. 입력 필수 항목, 중복 요청 처리, 반려 사유 저장 여부는 확정이 필요하다.

## 5. rulemaster_grade_policies · 룰마 등급 기준

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| grade_code | varchar(20) | 불가 | — | PK, 등급 코드 |
| grade_name | varchar(40) | 불가 | — | 표시 이름 |
| required_beginner_games | smallint | 불가 | — | 초급 마스터 수, 0 이상 |
| required_intermediate_games | smallint | 불가 | — | 중급 마스터 수, 0 이상 |
| required_advanced_games | smallint | 불가 | — | 고급 마스터 수, 0 이상 |
| required_sessions | smallint | 불가 | — | 누적 진행 횟수, 0 이상 |
| updated_by_user_id | uuid | 허용 | — | FK → `users.id`, 마지막 변경자 |
| updated_at | timestamptz | 불가 | `now()` | 수정 시각 |

견습 마법사의 초급 5개·중급 3개·고급 1개는 기획서 기준이다. 상위 등급 수치와 진행 횟수 산정 방식은 확정 전 입력하지 않는다. 등급별 정책 이력과 구간 경계값 저장 구조는 추가 논의한다.

## 6. rulemaster_profiles · 룰마 프로필

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| user_id | uuid | 불가 | — | PK, FK → `users.id` |
| grade_code | varchar(20) | 불가 | — | FK → `rulemaster_grade_policies.grade_code` 제안 |
| is_available | boolean | 불가 | `false` | 호출 수신 모드 |
| assigned_at | timestamptz | 불가 | `now()` | 룰마 지정 시각 |
| updated_at | timestamptz | 불가 | `now()` | 수정 시각 |

회원당 프로필은 최대 하나다. 등급을 저장하는 안이며 계산 방식으로 바꾸면 `grade_code` 처리도 재검토한다. 휴면과 진행 횟수 집계는 후속 단계 범위다.

## 7. rulemaster_game_masteries · 마스터 승인

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK |
| rulemaster_user_id | uuid | 불가 | — | FK → `rulemaster_profiles.user_id` |
| game_id | uuid | 불가 | — | FK → `games.id` |
| approved_by_user_id | uuid | 불가 | — | FK → `users.id`, 승인 관리자 |
| approved_at | timestamptz | 불가 | `now()` | 승인 시각 |

UQ: `(rulemaster_user_id, game_id)`. 동일 게임에 대한 중복 승인을 막는다. 승인 취소 이력이 필요하면 별도 이력 구조를 검토한다.

## 8. cafe_tables · 매장 테이블

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK |
| table_number | varchar(20) | 불가 | — | UQ, 매장 내 테이블 번호 |
| qr_payload | varchar(255) | 불가 | — | UQ, QR에 연결되는 값 |
| is_active | boolean | 불가 | `true` | 사용 가능 여부 |

QR 교체 이력 관리 여부와 payload 형식은 결정이 필요하다.

## 9. check_ins · 개인 체크인

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK |
| user_id | uuid | 불가 | — | FK → `users.id` |
| cafe_table_id | uuid | 불가 | — | FK → `cafe_tables.id` |
| checked_in_at | timestamptz | 불가 | `now()` | 이용 시작 시각 |
| checked_out_at | timestamptz | 허용 | — | 이용 종료 시각 |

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
| expected_minutes | smallint | 불가 | — | 예상 시간(분), 1 이상 |
| min_members | smallint | 불가 | — | 최소 인원, 1 이상 |
| max_members | smallint | 불가 | — | 최대 인원, 최소 인원 이상 |
| needs_rulemaster | boolean | 불가 | `false` | 룰마 필요 여부 |
| created_at | timestamptz | 불가 | `now()` | 생성 시각 |
| started_at | timestamptz | 허용 | — | 플레이 시작 시각 |
| ended_at | timestamptz | 허용 | — | 종료 시각 |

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
| joined_at | timestamptz | 불가 | `now()` | 참여 시각 |
| left_at | timestamptz | 허용 | — | 퇴장 시각 |

UQ 후보: `(room_id, user_id)`. CHECK 후보: `left_at IS NULL OR left_at >= joined_at`. 체크인 회원과 참여 회원의 일치 및 방장 한 명 유지는 애플리케이션에서 확인한다. 재참여 이력 보존 방식에 따라 유일 제약을 재검토한다.

## 12. rulemaster_calls · 룰마 호출

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK |
| room_id | uuid | 불가 | — | FK → `rooms.id` |
| requested_by_user_id | uuid | 불가 | — | FK → `users.id`, 요청자 |
| game_id | uuid | 허용 | — | FK → `games.id`, 대상 게임 |
| accepted_by_user_id | uuid | 허용 | — | FK → `rulemaster_profiles.user_id`, 응답 룰마 |
| request_type | varchar(20) | 불가 | — | `RULE_EXPLANATION`, `GAME_RECOMMENDATION` 제안 |
| status | varchar(20) | 불가 | `PENDING` | `PENDING`, `ACCEPTED`, `CANCELLED` 제안 |
| requested_at | timestamptz | 불가 | `now()` | 요청 시각 |
| responded_at | timestamptz | 허용 | — | 응답 시각 |

게임 설명 요청의 대상 게임, 마스터 승인 여부, 응답자의 참여 등록을 함께 확인한다. 동시 수락과 호출 횟수 제한은 처리 정책으로 결정한다.

## 13. chat_messages · 방 채팅

| 컬럼 | 타입 | NULL | 기본값 | 제약 / 설명 |
|---|---|---|---|---|
| id | uuid | 불가 | — | PK |
| room_id | uuid | 불가 | — | FK → `rooms.id` |
| sender_user_id | uuid | 불가 | — | FK → `users.id` |
| content | text | 불가 | — | 메시지 본문, 공백 및 길이 기준 확정 필요 |
| created_at | timestamptz | 불가 | `now()` | 작성 시각 |

종료된 방의 새 메시지는 허용하지 않는다. 사용자 화면에서는 방 종료 후 숨기고 서버에서는 기획서에 따라 12개월 보관 후 삭제한다. 보관 기산점은 확정이 필요하다.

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

1. ERD의 `rulemaster_profiles.grade_code`를 등급 정책의 FK로 연결하는 안을 추가했다.
2. 룰마 마스터 및 호출 응답의 회원 참조는 룰마 프로필을 직접 참조하는 안이다. 승인 관리자와 요청자는 회원을 참조한다.
3. ERD의 닉네임 UQ는 중복 정책 결정에 따라 유지하거나 제거한다.
4. 실물 재고 단위, 관리번호 발급, 게임 등록 승인 시 필수 입력값을 확정한다.
5. 체크인 중복, 방 참여 시 체크인 필수 여부, 퇴장 후 재참여, 방장 승계를 확정한다.
6. 난이도 구간 경계, 상위 등급 조건, 호출 상태 및 추천 요청 흐름을 확정한다.
7. 상태 전환, 참여 인원 제한, 승인자 역할과 같은 여러 행에 걸친 규칙은 API 처리 시 함께 확인한다.

## 다음 작업

정책을 결정한 뒤 ERD와 이 문서를 함께 갱신한다. 이어 PostgreSQL DDL과 OpenAPI 요청·응답 명세를 작성한다. 구현 시 제약과 인덱스는 실제 조회 및 상태 전환 방식에 맞춰 확정한다.
