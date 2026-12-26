-- ERDCloud 가져오기용입니다. 실제 DB에 실행하지 않습니다.

-- 모든 시각은 UTC를 담는 TIMESTAMP(6) WITHOUT TIME ZONE입니다.

-- 도메인 테이블을 먼저 생성한 뒤 외래키를 선언합니다.

-- UserRole enum 값은 USER, RULEMASTER, ADMIN입니다. RulemasterGrade 값은 APPRENTICE, WIZARD, ARCHMAGE, SAGE입니다.
-- CHECK와 조회 인덱스는 명세서에서 검토합니다.

CREATE TABLE users (
    id UUID NOT NULL,
    username VARCHAR(50) NOT NULL,
    phone_number VARCHAR(20) NULL,
    nickname VARCHAR(30) NOT NULL,
    email VARCHAR(254) NULL,
    user_role VARCHAR(20) NOT NULL DEFAULT 'USER',
    rulemaster_grade VARCHAR(20) NULL,
    rulemaster_available BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP(6) NOT NULL,
    updated_at TIMESTAMP(6) NOT NULL,
    deleted_at TIMESTAMP(6) NULL,
    CONSTRAINT pk_users PRIMARY KEY (id),
    CONSTRAINT uk_users_username UNIQUE (username),
    CONSTRAINT uk_users_phone_number UNIQUE (phone_number),
    CONSTRAINT uk_users_email UNIQUE (email)
);

CREATE TABLE user_social_accounts (
    id UUID NOT NULL,
    user_id UUID NOT NULL,
    provider VARCHAR(30) NOT NULL,
    provider_user_id VARCHAR(255) NOT NULL,
    linked_at TIMESTAMP(6) NOT NULL,
    created_at TIMESTAMP(6) NOT NULL,
    updated_at TIMESTAMP(6) NOT NULL,
    deleted_at TIMESTAMP(6) NULL,
    CONSTRAINT pk_user_social_accounts PRIMARY KEY (id),
    CONSTRAINT uk_user_social_accounts_provider_user UNIQUE (provider, provider_user_id),
    CONSTRAINT uk_user_social_accounts_user_provider UNIQUE (user_id, provider)
);

CREATE TABLE games (
    id UUID NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NULL,
    genre_code VARCHAR(20) NOT NULL,
    difficulty NUMERIC(3,2) NOT NULL,
    min_players SMALLINT NOT NULL,
    max_players SMALLINT NOT NULL,
    estimated_minutes SMALLINT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP(6) NOT NULL,
    updated_at TIMESTAMP(6) NOT NULL,
    deleted_at TIMESTAMP(6) NULL,
    CONSTRAINT pk_games PRIMARY KEY (id)
);

CREATE TABLE store_game_inventory (
    game_id UUID NOT NULL,
    management_number VARCHAR(40) NOT NULL,
    quantity SMALLINT NOT NULL DEFAULT 1,
    created_at TIMESTAMP(6) NOT NULL,
    updated_at TIMESTAMP(6) NOT NULL,
    deleted_at TIMESTAMP(6) NULL,
    CONSTRAINT pk_store_game_inventory PRIMARY KEY (game_id),
    CONSTRAINT uk_store_game_inventory_management_number UNIQUE (management_number)
);

CREATE TABLE game_registration_requests (
    id UUID NOT NULL,
    requester_user_id UUID NOT NULL,
    reviewed_by_user_id UUID NULL,
    approved_game_id UUID NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NULL,
    genre_code VARCHAR(20) NULL,
    difficulty NUMERIC(3,2) NULL,
    min_players SMALLINT NULL,
    max_players SMALLINT NULL,
    estimated_minutes SMALLINT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    requested_at TIMESTAMP(6) NOT NULL,
    reviewed_at TIMESTAMP(6) NULL,
    created_at TIMESTAMP(6) NOT NULL,
    updated_at TIMESTAMP(6) NOT NULL,
    deleted_at TIMESTAMP(6) NULL,
    CONSTRAINT pk_game_registration_requests PRIMARY KEY (id)
);

CREATE TABLE rulemaster_grade_policies (
    grade_code VARCHAR(20) NOT NULL,
    grade_name VARCHAR(40) NOT NULL,
    required_beginner_games SMALLINT NOT NULL,
    required_intermediate_games SMALLINT NOT NULL,
    required_advanced_games SMALLINT NOT NULL,
    required_sessions SMALLINT NOT NULL,
    updated_by_user_id UUID NULL,
    created_at TIMESTAMP(6) NOT NULL,
    updated_at TIMESTAMP(6) NOT NULL,
    deleted_at TIMESTAMP(6) NULL,
    CONSTRAINT pk_rulemaster_grade_policies PRIMARY KEY (grade_code)
);

CREATE TABLE rulemaster_game_masteries (
    id UUID NOT NULL,
    rulemaster_user_id UUID NOT NULL,
    game_id UUID NOT NULL,
    approved_by_user_id UUID NOT NULL,
    approved_at TIMESTAMP(6) NOT NULL,
    created_at TIMESTAMP(6) NOT NULL,
    updated_at TIMESTAMP(6) NOT NULL,
    deleted_at TIMESTAMP(6) NULL,
    CONSTRAINT pk_rulemaster_game_masteries PRIMARY KEY (id),
    CONSTRAINT uk_rulemaster_game_masteries_rulemaster_user_id_game_id UNIQUE (rulemaster_user_id, game_id)
);

CREATE TABLE cafe_tables (
    id UUID NOT NULL,
    table_number VARCHAR(20) NOT NULL,
    qr_payload VARCHAR(255) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP(6) NOT NULL,
    updated_at TIMESTAMP(6) NOT NULL,
    deleted_at TIMESTAMP(6) NULL,
    CONSTRAINT pk_cafe_tables PRIMARY KEY (id),
    CONSTRAINT uk_cafe_tables_table_number UNIQUE (table_number),
    CONSTRAINT uk_cafe_tables_qr_payload UNIQUE (qr_payload)
);

CREATE TABLE check_ins (
    id UUID NOT NULL,
    user_id UUID NOT NULL,
    cafe_table_id UUID NOT NULL,
    checked_in_at TIMESTAMP(6) NOT NULL,
    checked_out_at TIMESTAMP(6) NULL,
    created_at TIMESTAMP(6) NOT NULL,
    updated_at TIMESTAMP(6) NOT NULL,
    deleted_at TIMESTAMP(6) NULL,
    CONSTRAINT pk_check_ins PRIMARY KEY (id)
);

CREATE TABLE rooms (
    id UUID NOT NULL,
    created_by_user_id UUID NOT NULL,
    game_id UUID NULL,
    title VARCHAR(100) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'RECRUITING',
    genre_code VARCHAR(20) NULL,
    difficulty NUMERIC(3,2) NULL,
    experience_level VARCHAR(20) NOT NULL,
    expected_minutes SMALLINT NOT NULL,
    min_members SMALLINT NOT NULL,
    max_members SMALLINT NOT NULL,
    needs_rulemaster BOOLEAN NOT NULL DEFAULT FALSE,
    started_at TIMESTAMP(6) NULL,
    ended_at TIMESTAMP(6) NULL,
    created_at TIMESTAMP(6) NOT NULL,
    updated_at TIMESTAMP(6) NOT NULL,
    deleted_at TIMESTAMP(6) NULL,
    CONSTRAINT pk_rooms PRIMARY KEY (id)
);

CREATE TABLE room_members (
    id UUID NOT NULL,
    room_id UUID NOT NULL,
    user_id UUID NOT NULL,
    check_in_id UUID NULL,
    participation_type VARCHAR(20) NOT NULL DEFAULT 'PLAYER',
    is_host BOOLEAN NOT NULL DEFAULT FALSE,
    joined_at TIMESTAMP(6) NOT NULL,
    left_at TIMESTAMP(6) NULL,
    created_at TIMESTAMP(6) NOT NULL,
    updated_at TIMESTAMP(6) NOT NULL,
    deleted_at TIMESTAMP(6) NULL,
    CONSTRAINT pk_room_members PRIMARY KEY (id),
    CONSTRAINT uk_room_members_room_id_user_id UNIQUE (room_id, user_id)
);

CREATE TABLE rulemaster_calls (
    id UUID NOT NULL,
    room_id UUID NOT NULL,
    requested_by_user_id UUID NOT NULL,
    game_id UUID NULL,
    accepted_by_user_id UUID NULL,
    request_type VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    requested_at TIMESTAMP(6) NOT NULL,
    responded_at TIMESTAMP(6) NULL,
    created_at TIMESTAMP(6) NOT NULL,
    updated_at TIMESTAMP(6) NOT NULL,
    deleted_at TIMESTAMP(6) NULL,
    CONSTRAINT pk_rulemaster_calls PRIMARY KEY (id)
);

CREATE TABLE chat_messages (
    id UUID NOT NULL,
    room_id UUID NOT NULL,
    sender_user_id UUID NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP(6) NOT NULL,
    updated_at TIMESTAMP(6) NOT NULL,
    deleted_at TIMESTAMP(6) NULL,
    CONSTRAINT pk_chat_messages PRIMARY KEY (id)
);

ALTER TABLE store_game_inventory
    ADD CONSTRAINT fk_store_game_inventory_game_id
    FOREIGN KEY (game_id) REFERENCES games (id);

ALTER TABLE user_social_accounts
    ADD CONSTRAINT fk_user_social_accounts_user_id
    FOREIGN KEY (user_id) REFERENCES users (id);

ALTER TABLE game_registration_requests
    ADD CONSTRAINT fk_game_registration_requests_requester_user_id
    FOREIGN KEY (requester_user_id) REFERENCES users (id);

ALTER TABLE game_registration_requests
    ADD CONSTRAINT fk_game_registration_requests_reviewed_by_user_id
    FOREIGN KEY (reviewed_by_user_id) REFERENCES users (id);

ALTER TABLE game_registration_requests
    ADD CONSTRAINT fk_game_registration_requests_approved_game_id
    FOREIGN KEY (approved_game_id) REFERENCES games (id);

ALTER TABLE rulemaster_grade_policies
    ADD CONSTRAINT fk_rulemaster_grade_policies_updated_by_user_id
    FOREIGN KEY (updated_by_user_id) REFERENCES users (id);

ALTER TABLE users
    ADD CONSTRAINT fk_users_rulemaster_grade
    FOREIGN KEY (rulemaster_grade) REFERENCES rulemaster_grade_policies (grade_code);

ALTER TABLE rulemaster_game_masteries
    ADD CONSTRAINT fk_rulemaster_game_masteries_rulemaster_user_id
    FOREIGN KEY (rulemaster_user_id) REFERENCES users (id);

ALTER TABLE rulemaster_game_masteries
    ADD CONSTRAINT fk_rulemaster_game_masteries_game_id
    FOREIGN KEY (game_id) REFERENCES games (id);

ALTER TABLE rulemaster_game_masteries
    ADD CONSTRAINT fk_rulemaster_game_masteries_approved_by_user_id
    FOREIGN KEY (approved_by_user_id) REFERENCES users (id);

ALTER TABLE check_ins
    ADD CONSTRAINT fk_check_ins_user_id
    FOREIGN KEY (user_id) REFERENCES users (id);

ALTER TABLE check_ins
    ADD CONSTRAINT fk_check_ins_cafe_table_id
    FOREIGN KEY (cafe_table_id) REFERENCES cafe_tables (id);

ALTER TABLE rooms
    ADD CONSTRAINT fk_rooms_created_by_user_id
    FOREIGN KEY (created_by_user_id) REFERENCES users (id);

ALTER TABLE rooms
    ADD CONSTRAINT fk_rooms_game_id
    FOREIGN KEY (game_id) REFERENCES games (id);

ALTER TABLE room_members
    ADD CONSTRAINT fk_room_members_room_id
    FOREIGN KEY (room_id) REFERENCES rooms (id);

ALTER TABLE room_members
    ADD CONSTRAINT fk_room_members_user_id
    FOREIGN KEY (user_id) REFERENCES users (id);

ALTER TABLE room_members
    ADD CONSTRAINT fk_room_members_check_in_id
    FOREIGN KEY (check_in_id) REFERENCES check_ins (id);

ALTER TABLE rulemaster_calls
    ADD CONSTRAINT fk_rulemaster_calls_room_id
    FOREIGN KEY (room_id) REFERENCES rooms (id);

ALTER TABLE rulemaster_calls
    ADD CONSTRAINT fk_rulemaster_calls_requested_by_user_id
    FOREIGN KEY (requested_by_user_id) REFERENCES users (id);

ALTER TABLE rulemaster_calls
    ADD CONSTRAINT fk_rulemaster_calls_game_id
    FOREIGN KEY (game_id) REFERENCES games (id);

ALTER TABLE rulemaster_calls
    ADD CONSTRAINT fk_rulemaster_calls_accepted_by_user_id
    FOREIGN KEY (accepted_by_user_id) REFERENCES users (id);

ALTER TABLE chat_messages
    ADD CONSTRAINT fk_chat_messages_room_id
    FOREIGN KEY (room_id) REFERENCES rooms (id);

ALTER TABLE chat_messages
    ADD CONSTRAINT fk_chat_messages_sender_user_id
    FOREIGN KEY (sender_user_id) REFERENCES users (id);
