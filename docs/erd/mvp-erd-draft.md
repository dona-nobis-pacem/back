# Dona Nobis Pacem MVP ERD 초안

- 상태: 초안 (JPA 공통 컬럼 반영, 정책 검토 전)
- 수정일: 2026-12-26
- 기준: [보드게임카페 기획서 v2](../../../documents/planning/boardgame-cafe-planning-v2)
- 대상: 백엔드 MVP 데이터 모델

> 이 문서는 요구사항을 데이터 관계로 옮긴 1차 초안입니다. 컬럼 타입, 인덱스, 개인정보 보관 방식, 미정 정책을 합의한 뒤 테이블 명세서와 API 계약으로 확정합니다.

## MVP 포함 범위

회원 역할과 룰마 등급, 전화번호·이메일·소셜 계정 연결, 보드게임 카탈로그와 매장 보유 정보, 사용자 게임 등록 요청, 룰마의 마스터 게임 승인, 방과 참여자, 룰마 호출, 테이블 QR 체크인, 방 채팅을 포함합니다.

MVP에서 평가·포인트·주문·결제·정산·시즌 심사 자동화는 제외합니다. 한 매장 운영을 전제로 하므로 매장 테이블만 모델링하며 `store` 테이블은 두지 않았습니다.

## ERD

```mermaid
erDiagram
    USERS {
        uuid id PK
        varchar username UK
        varchar phone_number UK
        varchar nickname
        varchar email UK
        varchar user_role
        varchar rulemaster_grade
        boolean rulemaster_available
        timestamp created_at
        timestamp updated_at
        timestamp deleted_at
    }
    USER_SOCIAL_ACCOUNTS {
        uuid id PK
        uuid user_id FK
        varchar provider
        varchar provider_user_id
        timestamp linked_at
        timestamp created_at
        timestamp updated_at
        timestamp deleted_at
    }
    GAMES {
        uuid id PK
        varchar title
        text description
        varchar genre_code
        numeric difficulty
        smallint min_players
        smallint max_players
        smallint estimated_minutes
        varchar status
        timestamp created_at
        timestamp updated_at
        timestamp deleted_at
    }
    STORE_GAME_INVENTORY {
        uuid game_id PK, FK
        varchar management_number UK
        smallint quantity
        timestamp created_at
        timestamp updated_at
        timestamp deleted_at
    }
    GAME_REGISTRATION_REQUESTS {
        uuid id PK
        uuid requester_user_id FK
        uuid reviewed_by_user_id FK
        uuid approved_game_id FK
        varchar title
        text description
        varchar genre_code
        numeric difficulty
        smallint min_players
        smallint max_players
        smallint estimated_minutes
        varchar status
        timestamp requested_at
        timestamp reviewed_at
        timestamp created_at
        timestamp updated_at
        timestamp deleted_at
    }
    RULEMASTER_GRADE_POLICIES {
        varchar grade_code PK
        varchar grade_name
        smallint required_beginner_games
        smallint required_intermediate_games
        smallint required_advanced_games
        smallint required_sessions
        uuid updated_by_user_id FK
        timestamp created_at
        timestamp updated_at
        timestamp deleted_at
    }
    RULEMASTER_GAME_MASTERIES {
        uuid id PK
        uuid rulemaster_user_id FK
        uuid game_id FK
        uuid approved_by_user_id FK
        timestamp approved_at
        timestamp created_at
        timestamp updated_at
        timestamp deleted_at
    }
    CAFE_TABLES {
        uuid id PK
        varchar table_number UK
        varchar qr_payload UK
        boolean is_active
        timestamp created_at
        timestamp updated_at
        timestamp deleted_at
    }
    CHECK_INS {
        uuid id PK
        uuid user_id FK
        uuid cafe_table_id FK
        timestamp checked_in_at
        timestamp checked_out_at
        timestamp created_at
        timestamp updated_at
        timestamp deleted_at
    }
    ROOMS {
        uuid id PK
        uuid created_by_user_id FK
        uuid game_id FK
        varchar title
        varchar status
        varchar genre_code
        numeric difficulty
        varchar experience_level
        smallint expected_minutes
        smallint min_members
        smallint max_members
        boolean needs_rulemaster
        timestamp started_at
        timestamp ended_at
        timestamp created_at
        timestamp updated_at
        timestamp deleted_at
    }
    ROOM_MEMBERS {
        uuid id PK
        uuid room_id FK
        uuid user_id FK
        uuid check_in_id FK
        varchar participation_type
        boolean is_host
        timestamp joined_at
        timestamp left_at
        timestamp created_at
        timestamp updated_at
        timestamp deleted_at
    }
    RULEMASTER_CALLS {
        uuid id PK
        uuid room_id FK
        uuid requested_by_user_id FK
        uuid game_id FK
        uuid accepted_by_user_id FK
        varchar request_type
        varchar status
        timestamp requested_at
        timestamp responded_at
        timestamp created_at
        timestamp updated_at
        timestamp deleted_at
    }
    CHAT_MESSAGES {
        uuid id PK
        uuid room_id FK
        uuid sender_user_id FK
        text content
        timestamp created_at
        timestamp updated_at
        timestamp deleted_at
    }

    GAMES ||--o| STORE_GAME_INVENTORY : game_id
    USERS ||--o{ GAME_REGISTRATION_REQUESTS : requester_user_id
    USERS o|--o{ GAME_REGISTRATION_REQUESTS : reviewed_by_user_id
    GAMES o|--o{ GAME_REGISTRATION_REQUESTS : approved_game_id
    USERS ||--o{ USER_SOCIAL_ACCOUNTS : user_id
    USERS o|--o{ RULEMASTER_GRADE_POLICIES : updated_by_user_id
    RULEMASTER_GRADE_POLICIES o|--o{ USERS : rulemaster_grade
    USERS ||--o{ RULEMASTER_GAME_MASTERIES : rulemaster_user_id
    GAMES ||--o{ RULEMASTER_GAME_MASTERIES : game_id
    USERS ||--o{ RULEMASTER_GAME_MASTERIES : approved_by_user_id
    USERS ||--o{ CHECK_INS : user_id
    CAFE_TABLES ||--o{ CHECK_INS : cafe_table_id
    USERS ||--o{ ROOMS : created_by_user_id
    GAMES o|--o{ ROOMS : game_id
    ROOMS ||--o{ ROOM_MEMBERS : room_id
    USERS ||--o{ ROOM_MEMBERS : user_id
    CHECK_INS o|--o{ ROOM_MEMBERS : check_in_id
    ROOMS ||--o{ RULEMASTER_CALLS : room_id
    USERS ||--o{ RULEMASTER_CALLS : requested_by_user_id
    GAMES o|--o{ RULEMASTER_CALLS : game_id
    USERS o|--o{ RULEMASTER_CALLS : accepted_by_user_id
    ROOMS ||--o{ CHAT_MESSAGES : room_id
    USERS ||--o{ CHAT_MESSAGES : sender_user_id
```

공통 시각 컬럼은 JPA BaseEntity에 대응한다. SQL 가져오기 자료는 [ERDCloud SQL](mvp-erdcloud.sql), 컬럼별 설명은 [테이블 명세서](../database/mvp-table-spec.md)를 참고한다.

## 엔터티별 초안 설명

| 엔터티 | 역할 | 주요 규칙 / 메모 |
|---|---|---|
| `users` | 사용자명과 로그인 정보를 가진 회원 | `user_role`로 USER/RULEMASTER/ADMIN을 구분한다. 전화번호·이메일은 각각 선택 입력이며 소셜 계정으로만 로그인할 수도 있다. 룰마에게만 `rulemaster_grade`를 저장하고, 호출 수신 가능 여부는 `rulemaster_available`로 관리한다. |
| `user_social_accounts` | 외부 소셜 계정과 회원 연결 | 제공자 코드와 제공자가 발급한 사용자 식별자를 저장해 여러 소셜 로그인을 회원에 연결한다. |
| `games` | 매장 보유 및 지참 게임을 포함한 게임 카탈로그 | 난이도는 사장이 직접 부여한다. 매장 보유 여부와 수량은 재고 관계에서 관리한다. 장르 코드와 게임별 관리번호 체계는 미정 항목을 확인한다. |
| `store_game_inventory` | 한 매장의 게임 보유 정보 | 초안은 게임당 보유 현황 한 행으로 가정한다. 여러 실물 게임을 개별 관리번호로 추적해야 하면 복수 재고 단위 테이블로 바꾼다. 보유하지 않은 지참 게임은 이 행이 없다. |
| `game_registration_requests` | 회원이 요청한 게임 등록과 관리자 검토 | 승인하면 `games`에 반영하고 결과 게임을 연결한다. 중복 게임 판단 및 승인 후 보유 게임으로 등록할지 정책 확인이 필요하다. |
| `rulemaster_grade_policies` | 등급·승급 기준 설정 | 난이도 구간별 마스터 게임 수와 진행 횟수 기준을 관리한다. 실제 기준 수치는 게임 DB 규모 확인 뒤 정한다. 룰마의 현재 등급은 `users.rulemaster_grade`에 저장한다. |
| `rulemaster_game_masteries` | 룰마가 마스터한 게임과 사장 승인 기록 | 같은 룰마와 게임 조합은 중복 승인되지 않도록 유일 제약을 둔다. 승인 기록은 승인한 관리자와 시각을 보존한다. |
| `cafe_tables` | 테이블 번호와 QR 연결 정보 | QR payload 형식과 QR 교체·비활성화 정책을 확정한다. |
| `check_ins` | 회원별 매장 이용 시작·종료 기록 | 체크인 시 테이블과 회원을 연결한다. MVP는 결제 없이 이용 시작 시각을 기록한다. 활성 체크인 중복 허용 여부 및 체크아웃 입력 방식은 결정이 필요하다. |
| `rooms` | 방 모집·플레이 상태와 게임 조건 | 상태는 `RECRUITING → CLOSED → IN_PROGRESS → ENDED`. 방 생성 시 게임 추천 요청이면 `game_id`는 비어 있을 수 있다. 방장, 최대 인원, 룰마 필요 여부를 저장한다. |
| `room_members` | 방에 참여한 회원과 참여 유형 | 참여 유형은 일반 참여자/룰마. 방장은 별도 `is_host`로 표시해 룰마 방장도 표현할 수 있게 한다. `check_in_id`는 현장 체크인 확인을 연결한다. 방당 회원은 한 번만 참여하도록 초안에서 가정한다. |
| `rulemaster_calls` | 방의 룰마 호출 또는 게임 추천 요청과 응답 | 호출 종류, 대상 게임(없을 수 있음), 요청 상태, 응답한 룰마를 기록한다. 응답 후 해당 룰마가 `room_members`에도 추가되는 흐름을 API에서 보장한다. |
| `chat_messages` | 방 실시간 채팅 기록 | 방 종료 후 사용자 화면에서는 숨기지만 서버 기록은 기획서에 따라 12개월 보관 후 삭제한다. |

## 핵심 제약 후보

- `users.username`, `phone_number`, `email`은 각각 중복될 수 없다. 전화번호·이메일·소셜 계정 중 하나 이상은 로그인 수단으로 연결되어야 하며, 여러 테이블을 확인하는 조건은 애플리케이션에서 보장한다.
- 같은 제공자의 소셜 사용자 식별자는 한 회원에게만 연결한다.
- 한 룰마의 같은 게임 마스터 승인 기록은 중복되지 않는다.
- 한 방의 같은 회원 참여 기록은 중복되지 않는다.
- 체크인이 필요한 기능은 해당 회원의 유효한 체크인 기록을 `room_members.check_in_id`로 연결한다. 방 참여 전에 체크인을 강제할지 여부는 API 규칙에서 확정한다.
- 방의 `min_members`는 `max_members`보다 작거나 같아야 한다.
- 종료된 방에는 새 메시지나 신규 참여를 허용하지 않는다.
- 방장만 참여자 강퇴, 모집 마감, 방 종료를 요청할 수 있다. 서버에서 권한을 검증한다.
- 활성 체크인은 회원당 동시에 하나만 허용할지 결정한다.
- 체크아웃 시각은 체크인 시각보다 뒤여야 한다.
- 룰마 호출 응답자는 해당 게임의 마스터 승인을 받은 회원이어야 한다. 게임 추천 요청의 응답 기준은 별도 정의한다.

## 아직 결정할 항목

1. 기획서 v2에서는 소셜 로그인을 3차 확장으로 두었지만, 이번 데이터 모델에는 현재 요청에 따라 연결 구조를 포함했다. MVP 적용 시점은 기획서에서 맞춘다.
2. 사용자명·전화번호·이메일·닉네임 변경 및 중복 정책, 전화번호·이메일 인증 방식
3. 게임 장르의 고정 코드 목록, 난이도 정밀도, 플레이 인원·시간의 단위
4. 게임 보유 수량과 관리번호가 게임 제목 단위인지 실물 복사본 단위인지
5. 게임 등록 요청 승인 시 카탈로그·재고를 어떻게 생성할지
6. 룰마 현재 등급을 저장할지 정책값에서 계산할지
7. 등급별 마스터 게임 개수와 진행 횟수 기준
8. 룸에 선택 게임이 없는 추천 요청을 어떻게 저장하고, 호출을 몇 번 허용할지
9. 체크인 중복·체크아웃·비정상 종료 처리
10. 방 참여 이력 보존 방식 (퇴장 후 재참여 가능 여부)
11. 계정 비활성화/삭제 시 채팅과 운영 이력을 어떻게 처리할지

## 다음 산출물

이 초안을 검토한 뒤 다음 순서로 구체화한다.

1. 열린 항목 중 ERD에 영향을 주는 결정을 확정한다.
2. 테이블 명세서에 컬럼 타입, NULL 여부, 기본값, PK/FK/UNIQUE/CHECK 제약을 기록한다.
3. 같은 용어·상태를 API 요청·응답 계약과 일치시킨다.
4. PostgreSQL DDL과 OpenAPI 문서 초안을 만든다.
