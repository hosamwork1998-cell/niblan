# Create-NIBLAN-Database.ps1
# سكربت PowerShell لإنشاء قاعدة بيانات NIBLAN بالكامل

$hostname = "localhost"
$port = "5432"
$database = "niblan"
$username = "niblan"
$password = "niblan_pass"

$sqlFilePath = "$env:TEMP\niblan_full_schema.sql"

Write-Host "جاري إنشاء ملف SQL الشامل..." -ForegroundColor Cyan

$sql = @'
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "citext";
CREATE EXTENSION IF NOT EXISTS "pg_trgm";
CREATE EXTENSION IF NOT EXISTS "vector";
CREATE EXTENSION IF NOT EXISTS "pg_partman";

CREATE SCHEMA IF NOT EXISTS shared;
CREATE SCHEMA IF NOT EXISTS auth;
CREATE SCHEMA IF NOT EXISTS users;
CREATE SCHEMA IF NOT EXISTS books;
CREATE SCHEMA IF NOT EXISTS articles;
CREATE SCHEMA IF NOT EXISTS podcasts;
CREATE SCHEMA IF NOT EXISTS reading_rooms;
CREATE SCHEMA IF NOT EXISTS ai;
CREATE SCHEMA IF NOT EXISTS forest;
CREATE SCHEMA IF NOT EXISTS knowledge_score;
CREATE SCHEMA IF NOT EXISTS achievements;
CREATE SCHEMA IF NOT EXISTS leaderboards;
CREATE SCHEMA IF NOT EXISTS tournaments;
CREATE SCHEMA IF NOT EXISTS seasons;
CREATE SCHEMA IF NOT EXISTS notifications;
CREATE SCHEMA IF NOT EXISTS payments;
CREATE SCHEMA IF NOT EXISTS search;
CREATE SCHEMA IF NOT EXISTS admin;
CREATE SCHEMA IF NOT EXISTS ei;
CREATE SCHEMA IF NOT EXISTS content_creation;
CREATE SCHEMA IF NOT EXISTS voice_reading;
CREATE SCHEMA IF NOT EXISTS text_edit;
CREATE SCHEMA IF NOT EXISTS advertisement;
CREATE SCHEMA IF NOT EXISTS content_storage;
CREATE SCHEMA IF NOT EXISTS creator_analytics;
CREATE SCHEMA IF NOT EXISTS creator_achievements;
CREATE SCHEMA IF NOT EXISTS community_feed;
CREATE SCHEMA IF NOT EXISTS synchronization_engine;
CREATE SCHEMA IF NOT EXISTS publisher_applications;

CREATE OR REPLACE FUNCTION shared.uuid_generate_v7()
RETURNS uuid
LANGUAGE sql
VOLATILE
AS $$
  SELECT encode(
    set_bit(
      set_bit(
        overlay(uuid_send(gen_random_uuid())
          placing substring(int8send(floor(extract(epoch from clock_timestamp()) * 1000)::bigint) from 3)
          from 1 for 6
        ),
        52, 1
      ),
      53, 1
    ),
    'hex')::uuid;
$$;

CREATE OR REPLACE FUNCTION shared.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TYPE auth_account_status AS ENUM ('pending_verification','active','suspended','banned','deactivated');
CREATE TYPE auth_oauth_provider AS ENUM ('google','apple','facebook','x');
CREATE TYPE auth_login_result AS ENUM ('success','bad_password','account_locked','mfa_required','mfa_failed','account_suspended');
CREATE TYPE users_gender AS ENUM ('male','female','unspecified');
CREATE TYPE users_follow_status AS ENUM ('active','pending');
CREATE TYPE users_device_platform AS ENUM ('ios','android','web');
CREATE TYPE users_voice_verification_status AS ENUM ('unverified','pending','verified','failed');
CREATE TYPE books_status AS ENUM ('draft','in_review','published','unpublished','archived');
CREATE TYPE books_file_format AS ENUM ('epub','pdf','audio');
CREATE TYPE books_review_status AS ENUM ('visible','flagged','removed');
CREATE TYPE articles_status AS ENUM ('draft','in_review','published','unpublished','archived');
CREATE TYPE articles_comment_status AS ENUM ('visible','flagged','removed');
CREATE TYPE podcasts_show_status AS ENUM ('draft','published','unpublished','archived');
CREATE TYPE reading_rooms_visibility AS ENUM ('public','private','invite_only');
CREATE TYPE reading_rooms_status AS ENUM ('scheduled','active','ended','cancelled');
CREATE TYPE reading_rooms_member_role AS ENUM ('owner','moderator','member');
CREATE TYPE reading_rooms_member_status AS ENUM ('active','removed','left');
CREATE TYPE ai_conversation_status AS ENUM ('active','archived');
CREATE TYPE ai_message_role AS ENUM ('user','assistant','system','tool');
CREATE TYPE ai_embedding_source_type AS ENUM ('book_chapter','article','podcast_transcript','forest_node');
CREATE TYPE forest_growth_stage AS ENUM ('seed','sprout','sapling','tree','ancient_tree');
CREATE TYPE knowledge_score_source_type AS ENUM ('book_progress','article_read','podcast_listen','reading_room','ai_session','tournament','achievement','manual_admin_grant');
CREATE TYPE achievements_criteria_type AS ENUM ('xp_threshold','count_threshold','streak','manual');
CREATE TYPE leaderboards_period AS ENUM ('daily','weekly','monthly','all_time');
CREATE TYPE leaderboards_scope AS ENUM ('global','country','friends');
CREATE TYPE tournaments_status AS ENUM ('draft','registration_open','in_progress','completed','cancelled');
CREATE TYPE tournaments_type AS ENUM ('knockout','round_robin','leaderboard_based');
CREATE TYPE tournaments_participant_status AS ENUM ('registered','active','eliminated','withdrawn');
CREATE TYPE tournaments_match_status AS ENUM ('scheduled','in_progress','completed','cancelled','forfeited');
CREATE TYPE notifications_channel AS ENUM ('push','email','in_app','sms');
CREATE TYPE notifications_status AS ENUM ('pending','sent','delivered','failed','read');
CREATE TYPE payments_subscription_status AS ENUM ('trialing','active','past_due','cancelled','expired');
CREATE TYPE payments_invoice_status AS ENUM ('draft','open','paid','void','uncollectible');
CREATE TYPE payments_transaction_status AS ENUM ('pending','succeeded','failed','refunded');
CREATE TYPE payments_transaction_type AS ENUM ('charge','refund','adjustment');
CREATE TYPE admin_moderation_status AS ENUM ('pending','approved','rejected','escalated');
CREATE TYPE admin_report_reason AS ENUM ('spam','harassment','copyright','inappropriate_content','other');
CREATE TYPE ei_metric_type AS ENUM ('knowledge_growth','reading_diversity','learning_consistency','engagement_depth','completion_rate');
CREATE TYPE ei_kpi_type AS ENUM ('weekly_active_learners','monthly_knowledge_growth','average_completion_rate','retention_rate');
CREATE TYPE ei_insight_type AS ENUM ('strength_area','growth_opportunity','learning_pattern','recommendation');
CREATE TYPE ei_snapshot_type AS ENUM ('daily','weekly','monthly');
CREATE TYPE content_creation_status AS ENUM ('draft','processing','moderation','published','updated','archived');
CREATE TYPE voice_reading_recording_status AS ENUM ('pending','processing','ready','failed','archived');
CREATE TYPE voice_reading_job_type AS ENUM ('transcription','noise_reduction','format_conversion');
CREATE TYPE voice_reading_job_status AS ENUM ('queued','processing','completed','failed');
CREATE TYPE text_edit_status AS ENUM ('draft','in_review','approved','rejected');
CREATE TYPE text_edit_effect_type AS ENUM ('highlight','bold','italic','underline','color_change','font_change');
CREATE TYPE advertisement_campaign_status AS ENUM ('draft','active','paused','completed','cancelled');
CREATE TYPE advertisement_ad_type AS ENUM ('preroll','midroll','postroll','banner','sponsored_content');
CREATE TYPE advertisement_placement_type AS ENUM ('in_content','sidebar','feed','overlay');
CREATE TYPE content_storage_class AS ENUM ('hot','warm','cold','archive');
CREATE TYPE content_storage_lifecycle_stage AS ENUM ('uploading','active','pending_transition','transferred','deleted');
CREATE TYPE creator_analytics_event_type AS ENUM ('view','like','share','comment','follow','unfollow','revenue');
CREATE TYPE creator_achievements_criteria_type AS ENUM ('creation_count','follower_milestone','engagement_threshold','quality_streak','revenue_milestone','community_contribution');
CREATE TYPE community_feed_feed_type AS ENUM ('following','trending','recommended','newest');
CREATE TYPE synchronization_engine_sync_status AS ENUM ('pending','in_progress','completed','failed');
CREATE TYPE synchronization_engine_conflict_resolution AS ENUM ('client_wins','server_wins','merge');
CREATE TYPE seasons_status AS ENUM ('upcoming','active','completed');
CREATE TYPE publisher_applications_status AS ENUM ('not_applied','submitted','under_review','approved','suspended','revoked');

CREATE TABLE shared.languages (
    code char(2) PRIMARY KEY,
    name_en varchar(64) NOT NULL,
    native_name varchar(64) NOT NULL,
    is_rtl boolean NOT NULL DEFAULT false,
    is_active boolean NOT NULL DEFAULT true
);

CREATE TABLE shared.countries (
    code char(2) PRIMARY KEY,
    name varchar(100) NOT NULL
);

CREATE TABLE shared.currencies (
    code char(3) PRIMARY KEY,
    name varchar(100) NOT NULL,
    symbol varchar(4) NOT NULL
);

CREATE TABLE shared.files (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    bucket varchar(63) NOT NULL,
    object_key text NOT NULL,
    mime_type varchar(127) NOT NULL,
    size_bytes bigint NOT NULL,
    checksum_sha256 char(64) NOT NULL,
    uploaded_by uuid,
    status varchar(32) NOT NULL DEFAULT 'pending',
    virus_scan_result varchar(32),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    UNIQUE (bucket, object_key),
    CHECK (size_bytes > 0)
);
CREATE INDEX idx_files_checksum ON shared.files (checksum_sha256);
CREATE INDEX idx_files_uploaded_by ON shared.files (uploaded_by);
CREATE INDEX idx_files_status ON shared.files (status);

CREATE TABLE shared.translations (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    entity_type text NOT NULL,
    entity_id uuid NOT NULL,
    field_name text NOT NULL,
    language_id char(2) NOT NULL REFERENCES shared.languages(code) ON DELETE CASCADE,
    value text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (entity_type, entity_id, field_name, language_id)
);
CREATE INDEX idx_translations_entity ON shared.translations (entity_type, entity_id);

CREATE TABLE shared.audit_log (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    actor_account_id uuid,
    entity_type text NOT NULL,
    entity_id uuid NOT NULL,
    action varchar(32) NOT NULL,
    before_state jsonb,
    after_state jsonb,
    request_id uuid,
    ip_address inet,
    created_at timestamptz NOT NULL DEFAULT now()
) PARTITION BY RANGE (created_at);
CREATE INDEX idx_audit_log_entity ON shared.audit_log (entity_type, entity_id, created_at DESC);

CREATE TABLE shared.outbox_events (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    aggregate_type text NOT NULL,
    aggregate_id uuid NOT NULL,
    event_type text NOT NULL,
    payload jsonb NOT NULL,
    status varchar(16) NOT NULL DEFAULT 'pending',
    attempts int NOT NULL DEFAULT 0,
    available_at timestamptz NOT NULL DEFAULT now(),
    published_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
) PARTITION BY RANGE (created_at);
CREATE INDEX idx_outbox_events_status_available ON shared.outbox_events (status, available_at);

CREATE TABLE shared.feature_flags (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    key varchar(100) NOT NULL UNIQUE,
    description text,
    is_enabled boolean NOT NULL DEFAULT false,
    rollout_percentage smallint NOT NULL DEFAULT 0,
    rules jsonb NOT NULL DEFAULT '{}',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);

CREATE TABLE auth.accounts (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    email citext,
    phone varchar(20),
    password_hash varchar(255),
    status auth_account_status NOT NULL DEFAULT 'pending_verification',
    email_verified_at timestamptz,
    phone_verified_at timestamptz,
    mfa_enabled boolean NOT NULL DEFAULT false,
    mfa_secret_encrypted bytea,
    failed_login_attempts smallint NOT NULL DEFAULT 0,
    locked_until timestamptz,
    last_login_at timestamptz,
    last_login_ip inet,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    CHECK (email IS NOT NULL OR phone IS NOT NULL)
);
CREATE UNIQUE INDEX uq_accounts_email_active ON auth.accounts (email) WHERE deleted_at IS NULL;
CREATE UNIQUE INDEX uq_accounts_phone_active ON auth.accounts (phone) WHERE deleted_at IS NULL;
CREATE INDEX idx_accounts_status ON auth.accounts (status);
CREATE INDEX idx_accounts_last_login_at ON auth.accounts (last_login_at);

CREATE TABLE auth.sessions (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    refresh_token_hash varchar(255) NOT NULL,
    device_name varchar(128),
    ip_address inet,
    user_agent text,
    issued_at timestamptz NOT NULL DEFAULT now(),
    expires_at timestamptz NOT NULL,
    revoked_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_sessions_account_id ON auth.sessions (account_id);
CREATE INDEX idx_sessions_expires_at ON auth.sessions (expires_at);

CREATE TABLE auth.oauth_identities (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    provider auth_oauth_provider NOT NULL,
    provider_user_id varchar(255) NOT NULL,
    access_token_encrypted bytea,
    refresh_token_encrypted bytea,
    token_expires_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (provider, provider_user_id)
);
CREATE INDEX idx_oauth_account_id ON auth.oauth_identities (account_id);

CREATE TABLE auth.password_reset_tokens (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    token_hash varchar(255) NOT NULL,
    expires_at timestamptz NOT NULL,
    used_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE auth.email_verification_tokens (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    token_hash varchar(255) NOT NULL,
    expires_at timestamptz NOT NULL,
    used_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE auth.mfa_recovery_codes (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    code_hash varchar(255) NOT NULL,
    used_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE auth.login_audit_log (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid,
    attempted_email citext,
    result auth_login_result NOT NULL,
    ip_address inet NOT NULL,
    user_agent text,
    created_at timestamptz NOT NULL DEFAULT now()
) PARTITION BY RANGE (created_at);
CREATE INDEX idx_login_audit_account_id_created_at ON auth.login_audit_log (account_id, created_at DESC);

CREATE TABLE users.profiles (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL UNIQUE REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    username citext NOT NULL,
    display_name varchar(80) NOT NULL,
    bio varchar(500),
    avatar_file_id uuid REFERENCES shared.files(id) ON DELETE SET NULL,
    cover_file_id uuid REFERENCES shared.files(id) ON DELETE SET NULL,
    country_code char(2) REFERENCES shared.countries(code) ON DELETE SET NULL,
    locale char(5) NOT NULL DEFAULT 'en-US',
    timezone varchar(64) NOT NULL DEFAULT 'UTC',
    gender users_gender NOT NULL DEFAULT 'unspecified',
    birth_date date,
    is_profile_public boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);
CREATE UNIQUE INDEX uq_profiles_username_active ON users.profiles (username) WHERE deleted_at IS NULL;
CREATE INDEX idx_profiles_country_code ON users.profiles (country_code);

CREATE TABLE users.preferences (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL UNIQUE REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    theme varchar(16) NOT NULL DEFAULT 'system',
    reading_font_scale numeric(3,2) NOT NULL DEFAULT 1.00,
    notification_preferences jsonb NOT NULL DEFAULT '{}',
    ai_personalization_opt_in boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE users.follows (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    follower_account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    followee_account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    status users_follow_status NOT NULL DEFAULT 'active',
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (follower_account_id, followee_account_id),
    CHECK (follower_account_id <> followee_account_id)
);
CREATE INDEX idx_follows_followee ON users.follows (followee_account_id);
CREATE INDEX idx_follows_follower ON users.follows (follower_account_id);

CREATE TABLE users.blocks (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    blocker_account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    blocked_account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (blocker_account_id, blocked_account_id),
    CHECK (blocker_account_id <> blocked_account_id)
);

CREATE TABLE users.roles (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    code varchar(64) NOT NULL UNIQUE,
    name varchar(100) NOT NULL,
    description text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE users.account_roles (
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    role_id uuid NOT NULL REFERENCES users.roles(id) ON DELETE RESTRICT,
    granted_at timestamptz NOT NULL DEFAULT now(),
    granted_by uuid REFERENCES auth.accounts(id) ON DELETE SET NULL,
    PRIMARY KEY (account_id, role_id)
);

CREATE TABLE users.devices (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    platform users_device_platform NOT NULL,
    push_token varchar(255),
    last_seen_at timestamptz NOT NULL DEFAULT now(),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (push_token)
);

CREATE TABLE users.voice_verification (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL UNIQUE REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    voiceprint bytea NOT NULL,
    status users_voice_verification_status NOT NULL DEFAULT 'unverified',
    challenge_phrase text NOT NULL,
    verified_at timestamptz,
    last_verification_attempt timestamptz,
    attempts smallint NOT NULL DEFAULT 0,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CHECK (attempts >= 0)
);

CREATE TABLE books.books (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    title varchar(300) NOT NULL,
    subtitle varchar(300),
    slug citext NOT NULL,
    description text,
    isbn varchar(20),
    language_id char(2) NOT NULL REFERENCES shared.languages(code),
    translation_group_id uuid,
    cover_file_id uuid REFERENCES shared.files(id) ON DELETE SET NULL,
    total_pages integer,
    publication_date date,
    publisher varchar(200),
    status books_status NOT NULL DEFAULT 'draft',
    published_at timestamptz,
    view_count bigint NOT NULL DEFAULT 0,
    average_rating numeric(3,2) NOT NULL DEFAULT 0.00,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    CHECK (total_pages IS NULL OR total_pages > 0)
);
CREATE UNIQUE INDEX uq_books_slug_active ON books.books (slug) WHERE deleted_at IS NULL;
CREATE INDEX idx_books_status ON books.books (status);
CREATE INDEX idx_books_language_id ON books.books (language_id);
CREATE INDEX idx_books_published_at ON books.books (published_at);

CREATE TABLE books.authors (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    name varchar(200) NOT NULL,
    bio text,
    photo_file_id uuid REFERENCES shared.files(id) ON DELETE SET NULL,
    linked_account_id uuid REFERENCES auth.accounts(id) ON DELETE SET NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);

CREATE TABLE books.book_authors (
    book_id uuid NOT NULL REFERENCES books.books(id) ON DELETE CASCADE,
    author_id uuid NOT NULL REFERENCES books.authors(id) ON DELETE CASCADE,
    role varchar(32) NOT NULL DEFAULT 'author',
    PRIMARY KEY (book_id, author_id)
);

CREATE TABLE books.categories (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    parent_category_id uuid REFERENCES books.categories(id) ON DELETE RESTRICT,
    name varchar(200) NOT NULL,
    slug varchar(200) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);
CREATE INDEX idx_categories_parent ON books.categories (parent_category_id);

CREATE TABLE books.book_categories (
    book_id uuid NOT NULL REFERENCES books.books(id) ON DELETE CASCADE,
    category_id uuid NOT NULL REFERENCES books.categories(id) ON DELETE CASCADE,
    PRIMARY KEY (book_id, category_id)
);

CREATE TABLE books.chapters (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    book_id uuid NOT NULL REFERENCES books.books(id) ON DELETE RESTRICT,
    chapter_number integer NOT NULL,
    title varchar(300),
    content text,
    word_count integer,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    UNIQUE (book_id, chapter_number)
);
CREATE INDEX idx_chapters_book_id ON books.chapters (book_id);

CREATE TABLE books.book_files (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    book_id uuid NOT NULL REFERENCES books.books(id) ON DELETE RESTRICT,
    format books_file_format NOT NULL,
    file_id uuid NOT NULL REFERENCES shared.files(id) ON DELETE RESTRICT,
    created_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (book_id, format)
);

CREATE TABLE books.reading_progress (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    book_id uuid NOT NULL REFERENCES books.books(id) ON DELETE RESTRICT,
    current_position jsonb NOT NULL DEFAULT '{}',
    percent_complete numeric(5,2) NOT NULL DEFAULT 0.00,
    last_read_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    UNIQUE (account_id, book_id)
);
CREATE INDEX idx_reading_progress_account_id ON books.reading_progress (account_id);
CREATE INDEX idx_reading_progress_last_read_at ON books.reading_progress (last_read_at);

CREATE TABLE books.bookmarks (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    book_id uuid NOT NULL REFERENCES books.books(id) ON DELETE RESTRICT,
    chapter_id uuid REFERENCES books.chapters(id) ON DELETE SET NULL,
    position jsonb NOT NULL,
    label varchar(200),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);
CREATE INDEX idx_bookmarks_account_book ON books.bookmarks (account_id, book_id);

CREATE TABLE books.highlights (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    book_id uuid NOT NULL REFERENCES books.books(id) ON DELETE RESTRICT,
    chapter_id uuid REFERENCES books.chapters(id) ON DELETE SET NULL,
    position jsonb NOT NULL,
    selected_text text NOT NULL,
    color varchar(16) NOT NULL DEFAULT 'yellow',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);
CREATE INDEX idx_highlights_account_book ON books.highlights (account_id, book_id);

CREATE TABLE books.notes (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    book_id uuid NOT NULL REFERENCES books.books(id) ON DELETE RESTRICT,
    chapter_id uuid REFERENCES books.chapters(id) ON DELETE SET NULL,
    position jsonb NOT NULL,
    body text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);
CREATE INDEX idx_notes_account_book ON books.notes (account_id, book_id);

CREATE TABLE books.reviews (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    book_id uuid NOT NULL REFERENCES books.books(id) ON DELETE RESTRICT,
    rating smallint NOT NULL,
    body text,
    status books_review_status NOT NULL DEFAULT 'visible',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    UNIQUE (account_id, book_id),
    CHECK (rating BETWEEN 1 AND 5)
);

CREATE TABLE books.book_likes (
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    book_id uuid NOT NULL REFERENCES books.books(id) ON DELETE RESTRICT,
    created_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (account_id, book_id)
);

CREATE TABLE articles.articles (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    author_account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    title varchar(300) NOT NULL,
    slug citext NOT NULL,
    body text NOT NULL,
    excerpt varchar(500),
    cover_file_id uuid REFERENCES shared.files(id) ON DELETE SET NULL,
    language_id char(2) NOT NULL REFERENCES shared.languages(code),
    translation_group_id uuid,
    status articles_status NOT NULL DEFAULT 'draft',
    published_at timestamptz,
    view_count bigint NOT NULL DEFAULT 0,
    reading_time_minutes smallint,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);
CREATE UNIQUE INDEX uq_articles_slug_active ON articles.articles (slug) WHERE deleted_at IS NULL;
CREATE INDEX idx_articles_author ON articles.articles (author_account_id);
CREATE INDEX idx_articles_status ON articles.articles (status);
CREATE INDEX idx_articles_published_at ON articles.articles (published_at);

CREATE TABLE articles.categories (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    parent_category_id uuid REFERENCES articles.categories(id) ON DELETE RESTRICT,
    name varchar(200) NOT NULL,
    slug varchar(200) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);

CREATE TABLE articles.tags (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    name citext NOT NULL UNIQUE,
    slug varchar(200) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);

CREATE TABLE articles.article_tags (
    article_id uuid NOT NULL REFERENCES articles.articles(id) ON DELETE CASCADE,
    tag_id uuid NOT NULL REFERENCES articles.tags(id) ON DELETE CASCADE,
    PRIMARY KEY (article_id, tag_id)
);

CREATE TABLE articles.likes (
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    article_id uuid NOT NULL REFERENCES articles.articles(id) ON DELETE RESTRICT,
    created_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (account_id, article_id)
);

CREATE TABLE articles.bookmarks (
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    article_id uuid NOT NULL REFERENCES articles.articles(id) ON DELETE RESTRICT,
    created_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    PRIMARY KEY (account_id, article_id)
);

CREATE TABLE podcasts.shows (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    title varchar(300) NOT NULL,
    description text,
    cover_file_id uuid REFERENCES shared.files(id) ON DELETE SET NULL,
    host_account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    language_id char(2) NOT NULL REFERENCES shared.languages(code),
    status podcasts_show_status NOT NULL DEFAULT 'draft',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);
CREATE INDEX idx_shows_host_account_id ON podcasts.shows (host_account_id);
CREATE INDEX idx_shows_status ON podcasts.shows (status);

CREATE TABLE podcasts.episodes (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    show_id uuid NOT NULL REFERENCES podcasts.shows(id) ON DELETE RESTRICT,
    episode_number integer NOT NULL,
    title varchar(300) NOT NULL,
    audio_file_id uuid NOT NULL REFERENCES shared.files(id) ON DELETE RESTRICT,
    duration_seconds integer NOT NULL,
    transcript text,
    publish_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    UNIQUE (show_id, episode_number)
);
CREATE INDEX idx_episodes_show_id ON podcasts.episodes (show_id);
CREATE INDEX idx_episodes_publish_at ON podcasts.episodes (publish_at);

CREATE TABLE podcasts.subscriptions (
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    show_id uuid NOT NULL REFERENCES podcasts.shows(id) ON DELETE RESTRICT,
    created_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    PRIMARY KEY (account_id, show_id)
);

CREATE TABLE podcasts.play_progress (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    episode_id uuid NOT NULL REFERENCES podcasts.episodes(id) ON DELETE RESTRICT,
    position_seconds integer NOT NULL DEFAULT 0,
    completed boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (account_id, episode_id)
);

CREATE TABLE reading_rooms.rooms (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    title varchar(200) NOT NULL,
    description text,
    owner_account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    book_id uuid REFERENCES books.books(id) ON DELETE SET NULL,
    article_id uuid REFERENCES articles.articles(id) ON DELETE SET NULL,
    visibility reading_rooms_visibility NOT NULL DEFAULT 'public',
    status reading_rooms_status NOT NULL DEFAULT 'scheduled',
    max_members smallint NOT NULL DEFAULT 50,
    starts_at timestamptz,
    ends_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    CHECK (max_members > 0)
);
CREATE INDEX idx_rooms_owner ON reading_rooms.rooms (owner_account_id);
CREATE INDEX idx_rooms_status ON reading_rooms.rooms (status);
CREATE INDEX idx_rooms_book_id ON reading_rooms.rooms (book_id);

CREATE TABLE reading_rooms.members (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    room_id uuid NOT NULL REFERENCES reading_rooms.rooms(id) ON DELETE RESTRICT,
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    role reading_rooms_member_role NOT NULL DEFAULT 'member',
    status reading_rooms_member_status NOT NULL DEFAULT 'active',
    joined_at timestamptz NOT NULL DEFAULT now(),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (room_id, account_id)
);
CREATE INDEX idx_members_room_id ON reading_rooms.members (room_id);
CREATE INDEX idx_members_account_id ON reading_rooms.members (account_id);

CREATE TABLE reading_rooms.messages (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    room_id uuid NOT NULL REFERENCES reading_rooms.rooms(id) ON DELETE RESTRICT,
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    content varchar(2000) NOT NULL,
    message_type varchar(16) NOT NULL DEFAULT 'text',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
) PARTITION BY RANGE (created_at);
CREATE INDEX idx_messages_room_id_created_at ON reading_rooms.messages (room_id, created_at);

CREATE TABLE reading_rooms.sessions (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    room_id uuid NOT NULL REFERENCES reading_rooms.rooms(id) ON DELETE RESTRICT,
    scheduled_start_at timestamptz NOT NULL,
    scheduled_end_at timestamptz NOT NULL,
    timezone_at_creation varchar(64) NOT NULL,
    status reading_rooms_status NOT NULL DEFAULT 'scheduled',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);

CREATE TABLE reading_rooms.invitations (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    room_id uuid NOT NULL REFERENCES reading_rooms.rooms(id) ON DELETE RESTRICT,
    inviter_account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    invitee_account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    status varchar(16) NOT NULL DEFAULT 'pending',
    expires_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);
CREATE INDEX idx_invitations_room_id ON reading_rooms.invitations (room_id);
CREATE INDEX idx_invitations_invitee ON reading_rooms.invitations (invitee_account_id);

CREATE TABLE ai.assistants (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    name varchar(100) NOT NULL,
    description text,
    model_name varchar(64) NOT NULL,
    system_prompt text NOT NULL,
    config jsonb NOT NULL DEFAULT '{}',
    is_active boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);

CREATE TABLE ai.conversations (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    assistant_id uuid NOT NULL REFERENCES ai.assistants(id) ON DELETE RESTRICT,
    title varchar(200),
    context jsonb NOT NULL DEFAULT '{}',
    status ai_conversation_status NOT NULL DEFAULT 'active',
    last_message_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);
CREATE INDEX idx_conversations_account_id ON ai.conversations (account_id);
CREATE INDEX idx_conversations_last_message_at ON ai.conversations (last_message_at);

CREATE TABLE ai.messages (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    conversation_id uuid NOT NULL REFERENCES ai.conversations(id) ON DELETE RESTRICT,
    role ai_message_role NOT NULL,
    content text NOT NULL,
    tokens_used integer,
    model_used varchar(64),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
) PARTITION BY RANGE (created_at);
CREATE INDEX idx_messages_conversation_id_created_at ON ai.messages (conversation_id, created_at);

CREATE TABLE ai.embeddings (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    source_type ai_embedding_source_type NOT NULL,
    source_id uuid NOT NULL,
    embedding vector(1536) NOT NULL,
    model varchar(64) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (source_type, source_id, model)
);
CREATE INDEX idx_embeddings_vector ON ai.embeddings USING hnsw (embedding vector_cosine_ops);

CREATE TABLE ai.generated_content (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    source_type varchar(32) NOT NULL,
    source_id uuid NOT NULL,
    kind varchar(32) NOT NULL,
    target_language_id char(2) REFERENCES shared.languages(code) ON DELETE SET NULL,
    content text NOT NULL,
    source_version_hash char(64) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (source_type, source_id, kind, target_language_id, source_version_hash)
);

CREATE TABLE ai.usage_logs (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    conversation_id uuid REFERENCES ai.conversations(id) ON DELETE SET NULL,
    tokens_used integer NOT NULL,
    cost_amount bigint NOT NULL,
    cost_currency char(3) NOT NULL DEFAULT 'USD',
    request_type varchar(32) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now()
) PARTITION BY RANGE (created_at);

CREATE TABLE ai.feedback (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    message_id uuid NOT NULL REFERENCES ai.messages(id) ON DELETE RESTRICT,
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    rating smallint NOT NULL,
    comment text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CHECK (rating IN (-1, 1))
);

CREATE TABLE forest.nodes (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    parent_node_id uuid REFERENCES forest.nodes(id) ON DELETE RESTRICT,
    name varchar(200) NOT NULL,
    slug varchar(200) NOT NULL,
    description text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);
CREATE INDEX idx_nodes_parent ON forest.nodes (parent_node_id);

CREATE TABLE forest.trees (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    topic_node_id uuid NOT NULL REFERENCES forest.nodes(id) ON DELETE RESTRICT,
    growth_stage forest_growth_stage NOT NULL DEFAULT 'seed',
    knowledge_invested integer NOT NULL DEFAULT 0,
    planted_at timestamptz NOT NULL DEFAULT now(),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    UNIQUE (account_id, topic_node_id)
);

CREATE TABLE forest.node_progress (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    node_id uuid NOT NULL REFERENCES forest.nodes(id) ON DELETE RESTRICT,
    mastery_level smallint NOT NULL DEFAULT 0,
    knowledge_score_earned integer NOT NULL DEFAULT 0,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (account_id, node_id),
    CHECK (mastery_level BETWEEN 0 AND 100)
);

CREATE TABLE knowledge_score.ledger (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    amount integer NOT NULL,
    source_type knowledge_score_source_type NOT NULL,
    source_id uuid,
    reason varchar(200),
    created_at timestamptz NOT NULL DEFAULT now()
) PARTITION BY RANGE (created_at);
CREATE INDEX idx_ledger_account_id_created_at ON knowledge_score.ledger (account_id, created_at);

CREATE TABLE knowledge_score.milestones (
    level_number smallint PRIMARY KEY,
    knowledge_score_required integer NOT NULL UNIQUE,
    title varchar(100) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE achievements.achievements (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    code varchar(64) NOT NULL UNIQUE,
    name varchar(150) NOT NULL,
    description text,
    icon_file_id uuid REFERENCES shared.files(id) ON DELETE SET NULL,
    criteria_type achievements_criteria_type NOT NULL,
    criteria_config jsonb NOT NULL DEFAULT '{}',
    knowledge_score_reward integer NOT NULL DEFAULT 0,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);

CREATE TABLE achievements.account_achievements (
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    achievement_id uuid NOT NULL REFERENCES achievements.achievements(id) ON DELETE RESTRICT,
    earned_at timestamptz,
    progress jsonb NOT NULL DEFAULT '{}',
    deleted_at timestamptz,
    PRIMARY KEY (account_id, achievement_id)
);

CREATE TABLE leaderboards.leaderboards (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    type varchar(32) NOT NULL,
    period leaderboards_period NOT NULL,
    scope leaderboards_scope NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE leaderboards.entries (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    leaderboard_id uuid NOT NULL REFERENCES leaderboards.leaderboards(id) ON DELETE RESTRICT,
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    rank integer NOT NULL,
    score bigint NOT NULL,
    period_start date NOT NULL,
    period_end date NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (leaderboard_id, account_id, period_start)
);

CREATE TABLE tournaments.tournaments (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    title varchar(200) NOT NULL,
    description text,
    type tournaments_type NOT NULL,
    status tournaments_status NOT NULL DEFAULT 'draft',
    rules jsonb NOT NULL DEFAULT '{}',
    prize_pool_amount bigint,
    prize_pool_currency char(3),
    registration_starts_at timestamptz,
    registration_ends_at timestamptz,
    starts_at timestamptz,
    ends_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    CHECK ((prize_pool_amount IS NULL AND prize_pool_currency IS NULL) OR (prize_pool_amount IS NOT NULL AND prize_pool_currency IS NOT NULL))
);
CREATE INDEX idx_tournaments_status ON tournaments.tournaments (status);
CREATE INDEX idx_tournaments_starts_at ON tournaments.tournaments (starts_at);

CREATE TABLE tournaments.rounds (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    tournament_id uuid NOT NULL REFERENCES tournaments.tournaments(id) ON DELETE RESTRICT,
    round_number integer NOT NULL,
    name varchar(100),
    starts_at timestamptz,
    ends_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    UNIQUE (tournament_id, round_number)
);

CREATE TABLE tournaments.participants (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    tournament_id uuid NOT NULL REFERENCES tournaments.tournaments(id) ON DELETE RESTRICT,
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    seed integer,
    status tournaments_participant_status NOT NULL DEFAULT 'registered',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    UNIQUE (tournament_id, account_id)
);

CREATE TABLE tournaments.matches (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    round_id uuid NOT NULL REFERENCES tournaments.rounds(id) ON DELETE RESTRICT,
    participant_a_id uuid REFERENCES tournaments.participants(id) ON DELETE SET NULL,
    participant_b_id uuid REFERENCES tournaments.participants(id) ON DELETE SET NULL,
    score_a integer,
    score_b integer,
    status tournaments_match_status NOT NULL DEFAULT 'scheduled',
    started_at timestamptz,
    ended_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    CHECK (participant_a_id IS DISTINCT FROM participant_b_id)
);
CREATE INDEX idx_matches_round_id ON tournaments.matches (round_id);

CREATE TABLE tournaments.results (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    tournament_id uuid NOT NULL REFERENCES tournaments.tournaments(id) ON DELETE RESTRICT,
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    final_rank integer NOT NULL,
    final_score bigint NOT NULL,
    xp_awarded integer,
    deleted_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (tournament_id, account_id)
);

CREATE TABLE seasons.seasons (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    name varchar(200) NOT NULL,
    description text,
    start_date date NOT NULL,
    end_date date NOT NULL,
    status seasons_status NOT NULL DEFAULT 'upcoming',
    theme_config jsonb NOT NULL DEFAULT '{}',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);
CREATE INDEX idx_seasons_status ON seasons.seasons (status);
CREATE INDEX idx_seasons_dates ON seasons.seasons (start_date, end_date);

CREATE TABLE seasons.manifests (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    season_id uuid NOT NULL REFERENCES seasons.seasons(id) ON DELETE CASCADE,
    content_id uuid NOT NULL,
    content_type varchar(32) NOT NULL,
    ordering_index integer NOT NULL DEFAULT 0,
    is_featured boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    UNIQUE (season_id, content_id, content_type)
);
CREATE INDEX idx_manifests_season_id_ordering ON seasons.manifests (season_id, ordering_index);

CREATE TABLE seasons.learning_continuity (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    season_id uuid NOT NULL REFERENCES seasons.seasons(id) ON DELETE RESTRICT,
    current_streak integer NOT NULL DEFAULT 0,
    longest_streak integer NOT NULL DEFAULT 0,
    last_activity_at timestamptz,
    total_activities integer NOT NULL DEFAULT 0,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (account_id, season_id)
);

CREATE TABLE seasons.freeze_tokens (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    season_id uuid NOT NULL REFERENCES seasons.seasons(id) ON DELETE RESTRICT,
    used_at timestamptz NOT NULL DEFAULT now(),
    reason varchar(200),
    days_covered integer NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CHECK (days_covered > 0)
);
CREATE INDEX idx_freeze_tokens_account_season ON seasons.freeze_tokens (account_id, season_id);

CREATE TABLE notifications.templates (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    code varchar(64) NOT NULL UNIQUE,
    channel notifications_channel NOT NULL,
    subject_template text,
    body_template text NOT NULL,
    language_id char(2) NOT NULL REFERENCES shared.languages(code) ON DELETE RESTRICT,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);

CREATE TABLE notifications.notifications (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    type varchar(64) NOT NULL,
    payload jsonb NOT NULL DEFAULT '{}',
    channel notifications_channel NOT NULL,
    status notifications_status NOT NULL DEFAULT 'pending',
    sent_at timestamptz,
    read_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
) PARTITION BY RANGE (created_at);
CREATE INDEX idx_notifications_account_unread_partial ON notifications.notifications (account_id, created_at DESC) WHERE read_at IS NULL;

CREATE TABLE notifications.preferences (
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    channel notifications_channel NOT NULL,
    type varchar(64) NOT NULL,
    enabled boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (account_id, channel, type)
);

CREATE TABLE notifications.delivery_logs (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    notification_id uuid NOT NULL REFERENCES notifications.notifications(id) ON DELETE RESTRICT,
    channel notifications_channel NOT NULL,
    provider varchar(32) NOT NULL,
    status varchar(32) NOT NULL,
    error text,
    attempted_at timestamptz NOT NULL DEFAULT now(),
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE notifications.device_tokens (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    platform users_device_platform NOT NULL,
    token varchar(255) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE payments.customers (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL UNIQUE REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    provider varchar(32) NOT NULL,
    provider_customer_id varchar(128) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (provider, provider_customer_id)
);

CREATE TABLE payments.payment_methods (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    customer_id uuid NOT NULL REFERENCES payments.customers(id) ON DELETE RESTRICT,
    provider_payment_method_id varchar(128) NOT NULL,
    type varchar(32) NOT NULL,
    last4 char(4),
    brand varchar(32),
    expiry_month smallint,
    expiry_year smallint,
    is_default boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE payments.plans (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    code varchar(64) NOT NULL UNIQUE,
    name varchar(100) NOT NULL,
    price_amount bigint NOT NULL,
    price_currency char(3) NOT NULL,
    billing_interval varchar(16) NOT NULL,
    features jsonb NOT NULL DEFAULT '{}',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CHECK (price_amount > 0)
);

CREATE TABLE payments.subscriptions (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    plan_id uuid NOT NULL REFERENCES payments.plans(id) ON DELETE RESTRICT,
    status payments_subscription_status NOT NULL DEFAULT 'trialing',
    current_period_start timestamptz NOT NULL,
    current_period_end timestamptz NOT NULL,
    cancel_at timestamptz,
    cancelled_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);
CREATE INDEX idx_subscriptions_account_id ON payments.subscriptions (account_id);
CREATE INDEX idx_subscriptions_status ON payments.subscriptions (status);
CREATE INDEX idx_subscriptions_current_period_end ON payments.subscriptions (current_period_end);
CREATE UNIQUE INDEX uq_subscriptions_one_active_per_account ON payments.subscriptions (account_id) WHERE status IN ('trialing', 'active', 'past_due');

CREATE TABLE payments.invoices (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    subscription_id uuid NOT NULL REFERENCES payments.subscriptions(id) ON DELETE RESTRICT,
    amount bigint NOT NULL,
    currency char(3) NOT NULL,
    status payments_invoice_status NOT NULL DEFAULT 'draft',
    due_date date NOT NULL,
    paid_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CHECK (amount > 0)
);

CREATE TABLE payments.transactions (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    invoice_id uuid REFERENCES payments.invoices(id) ON DELETE SET NULL,
    provider_transaction_id varchar(128) NOT NULL UNIQUE,
    amount bigint NOT NULL,
    currency char(3) NOT NULL,
    type payments_transaction_type NOT NULL,
    status payments_transaction_status NOT NULL DEFAULT 'pending',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CHECK (amount > 0)
);

CREATE TABLE payments.refunds (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    transaction_id uuid NOT NULL REFERENCES payments.transactions(id) ON DELETE RESTRICT,
    amount bigint NOT NULL,
    reason varchar(200),
    status payments_transaction_status NOT NULL DEFAULT 'pending',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CHECK (amount > 0)
);

CREATE TABLE payments.promo_codes (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    code citext NOT NULL UNIQUE,
    discount_type varchar(16) NOT NULL,
    discount_value integer NOT NULL,
    max_redemptions integer,
    expires_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE payments.promo_redemptions (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    promo_code_id uuid NOT NULL REFERENCES payments.promo_codes(id) ON DELETE RESTRICT,
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    subscription_id uuid NOT NULL REFERENCES payments.subscriptions(id) ON DELETE RESTRICT,
    redeemed_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (promo_code_id, account_id)
);

CREATE TABLE payments.creator_payouts (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    creator_account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    content_type varchar(32) NOT NULL,
    content_id uuid NOT NULL,
    amount bigint NOT NULL,
    platform_fee_amount bigint NOT NULL,
    net_amount bigint NOT NULL,
    currency char(3) NOT NULL,
    source varchar(32) NOT NULL,
    status varchar(32) NOT NULL DEFAULT 'pending',
    paid_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CHECK (amount > 0),
    CHECK (platform_fee_amount >= 0),
    CHECK (net_amount >= 0)
);
CREATE INDEX idx_creator_payouts_creator_id ON payments.creator_payouts (creator_account_id);
CREATE INDEX idx_creator_payouts_status ON payments.creator_payouts (status);
CREATE INDEX idx_creator_payouts_paid_at ON payments.creator_payouts (paid_at);

CREATE TABLE search.index_jobs (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    entity_type varchar(32) NOT NULL,
    entity_id uuid NOT NULL,
    action varchar(16) NOT NULL,
    status varchar(16) NOT NULL DEFAULT 'pending',
    attempted_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
) PARTITION BY RANGE (created_at);
CREATE INDEX idx_index_jobs_status ON search.index_jobs (status);

CREATE TABLE search.query_logs (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid REFERENCES auth.accounts(id) ON DELETE SET NULL,
    query_text varchar(500) NOT NULL,
    filters jsonb,
    result_count integer,
    created_at timestamptz NOT NULL DEFAULT now()
) PARTITION BY RANGE (created_at);

CREATE TABLE search.saved_searches (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    query varchar(500) NOT NULL,
    filters jsonb,
    notify_on_new_results boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);

CREATE TABLE search.synonyms (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    term varchar(100) NOT NULL,
    synonym varchar(100) NOT NULL,
    language_id char(2) NOT NULL REFERENCES shared.languages(code) ON DELETE RESTRICT,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (term, synonym, language_id)
);

CREATE TABLE admin.roles (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    code varchar(64) NOT NULL UNIQUE,
    name varchar(100) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE admin.permissions (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    code varchar(64) NOT NULL UNIQUE,
    description text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE admin.role_permissions (
    role_id uuid NOT NULL REFERENCES admin.roles(id) ON DELETE RESTRICT,
    permission_id uuid NOT NULL REFERENCES admin.permissions(id) ON DELETE RESTRICT,
    PRIMARY KEY (role_id, permission_id)
);

CREATE TABLE admin.admin_account_roles (
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    role_id uuid NOT NULL REFERENCES admin.roles(id) ON DELETE RESTRICT,
    granted_by uuid REFERENCES auth.accounts(id) ON DELETE SET NULL,
    granted_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (account_id, role_id)
);

CREATE TABLE admin.audit_log (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    admin_account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    action varchar(64) NOT NULL,
    target_entity_type text NOT NULL,
    target_entity_id uuid NOT NULL,
    metadata jsonb,
    created_at timestamptz NOT NULL DEFAULT now()
) PARTITION BY RANGE (created_at);

CREATE TABLE admin.feature_flags (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    key varchar(100) NOT NULL UNIQUE,
    description text,
    is_enabled boolean NOT NULL DEFAULT false,
    rollout_percentage smallint NOT NULL DEFAULT 0,
    rules jsonb NOT NULL DEFAULT '{}',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE admin.system_settings (
    key varchar(100) PRIMARY KEY,
    value jsonb NOT NULL,
    description text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE admin.moderation_queue (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    entity_type varchar(32) NOT NULL,
    entity_id uuid NOT NULL,
    reason varchar(200) NOT NULL,
    status admin_moderation_status NOT NULL DEFAULT 'pending',
    reviewed_by uuid REFERENCES auth.accounts(id) ON DELETE SET NULL,
    reviewed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);
CREATE INDEX idx_moderation_queue_status ON admin.moderation_queue (status);

CREATE TABLE admin.reports (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    entity_type varchar(32) NOT NULL,
    entity_id uuid NOT NULL,
    reporter_account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    reason admin_report_reason NOT NULL,
    details text,
    status admin_moderation_status NOT NULL DEFAULT 'pending',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);

CREATE TABLE ei.metrics (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    metric_type ei_metric_type NOT NULL,
    value numeric(10,4) NOT NULL,
    unit varchar(32) NOT NULL,
    period_start timestamptz NOT NULL,
    period_end timestamptz NOT NULL,
    data_source varchar(128) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_metrics_account_type_period ON ei.metrics (account_id, metric_type, period_end DESC);

CREATE TABLE ei.kpis (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    kpi_type ei_kpi_type NOT NULL,
    value numeric(10,4) NOT NULL,
    dimension varchar(64),
    period_start timestamptz NOT NULL,
    period_end timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE ei.insights (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    insight_type ei_insight_type NOT NULL,
    title varchar(256) NOT NULL,
    description text NOT NULL,
    confidence numeric(3,2) NOT NULL,
    supporting_metrics jsonb,
    generated_at timestamptz NOT NULL DEFAULT now(),
    dismissed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CHECK (confidence BETWEEN 0 AND 1)
);
CREATE INDEX idx_insights_account_id_generated_at ON ei.insights (account_id, generated_at DESC);

CREATE TABLE ei.reflections (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    period_start timestamptz NOT NULL,
    period_end timestamptz NOT NULL,
    reflection_text text,
    ai_summary text,
    prompts jsonb,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE ei.historical_snapshots (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    snapshot_type ei_snapshot_type NOT NULL,
    snapshot_date date NOT NULL,
    account_id uuid REFERENCES auth.accounts(id) ON DELETE SET NULL,
    data jsonb NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_snapshots_type_date_account ON ei.historical_snapshots (snapshot_type, snapshot_date, account_id);

CREATE TABLE content_creation.registry (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    type_code varchar(64) NOT NULL UNIQUE,
    type_name varchar(100) NOT NULL,
    handler_module varchar(64) NOT NULL,
    is_enabled boolean NOT NULL DEFAULT true,
    config_schema jsonb NOT NULL DEFAULT '{}',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE content_creation.types (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    type_code varchar(64) NOT NULL REFERENCES content_creation.registry(type_code) ON DELETE RESTRICT,
    display_name varchar(100) NOT NULL,
    description text,
    allowed_effects jsonb NOT NULL DEFAULT '[]',
    max_effects_per_segment integer,
    is_searchable boolean NOT NULL DEFAULT true,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE content_creation.creations (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    content_type_id uuid NOT NULL REFERENCES content_creation.types(id) ON DELETE RESTRICT,
    title varchar(300) NOT NULL,
    description text,
    status content_creation_status NOT NULL DEFAULT 'draft',
    source_book_id uuid REFERENCES books.books(id) ON DELETE SET NULL,
    source_article_id uuid REFERENCES articles.articles(id) ON DELETE SET NULL,
    published_at timestamptz,
    version integer NOT NULL DEFAULT 1,
    metadata jsonb NOT NULL DEFAULT '{}',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);
CREATE INDEX idx_creations_account_id ON content_creation.creations (account_id);
CREATE INDEX idx_creations_status ON content_creation.creations (status);
CREATE INDEX idx_creations_published_at ON content_creation.creations (published_at);

CREATE TABLE voice_reading.recordings (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    creation_id uuid NOT NULL REFERENCES content_creation.creations(id) ON DELETE RESTRICT,
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    audio_file_id uuid REFERENCES shared.files(id) ON DELETE SET NULL,
    duration_seconds integer,
    status voice_reading_recording_status NOT NULL DEFAULT 'pending',
    transcript_text text,
    processing_metadata jsonb NOT NULL DEFAULT '{}',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);
CREATE INDEX idx_recordings_creation_id ON voice_reading.recordings (creation_id);
CREATE INDEX idx_recordings_account_id ON voice_reading.recordings (account_id);

CREATE TABLE voice_reading.processing_jobs (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    recording_id uuid NOT NULL REFERENCES voice_reading.recordings(id) ON DELETE CASCADE,
    job_type voice_reading_job_type NOT NULL,
    status voice_reading_job_status NOT NULL DEFAULT 'queued',
    attempt_count integer NOT NULL DEFAULT 0,
    result jsonb,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_processing_jobs_recording_id ON voice_reading.processing_jobs (recording_id);

CREATE TABLE voice_reading.waveforms (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    recording_id uuid NOT NULL UNIQUE REFERENCES voice_reading.recordings(id) ON DELETE CASCADE,
    waveform_data jsonb NOT NULL,
    sample_rate integer NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE voice_reading.sync_data (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    recording_id uuid NOT NULL REFERENCES voice_reading.recordings(id) ON DELETE CASCADE,
    segment_index integer NOT NULL,
    start_ms integer NOT NULL,
    end_ms integer NOT NULL,
    text_start_char integer NOT NULL,
    text_end_char integer NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (recording_id, segment_index)
);

CREATE TABLE text_edit.edits (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    creation_id uuid NOT NULL REFERENCES content_creation.creations(id) ON DELETE RESTRICT,
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    status text_edit_status NOT NULL DEFAULT 'draft',
    version integer NOT NULL DEFAULT 1,
    validated_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz
);
CREATE INDEX idx_edits_creation_id ON text_edit.edits (creation_id);
CREATE INDEX idx_edits_account_id ON text_edit.edits (account_id);

CREATE TABLE text_edit.segments (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    edit_id uuid NOT NULL REFERENCES text_edit.edits(id) ON DELETE CASCADE,
    segment_index integer NOT NULL,
    start_ms integer,
    end_ms integer,
    text_start_char integer NOT NULL,
    text_end_char integer NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (edit_id, segment_index)
);

CREATE TABLE text_edit.effects (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    segment_id uuid NOT NULL REFERENCES text_edit.segments(id) ON DELETE CASCADE,
    effect_type text_edit_effect_type NOT NULL,
    start_ms integer,
    duration_ms integer,
    target varchar(64),
    config jsonb NOT NULL DEFAULT '{}',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_effects_segment_id ON text_edit.effects (segment_id);

CREATE TABLE advertisement.campaigns (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    name varchar(200) NOT NULL,
    status advertisement_campaign_status NOT NULL DEFAULT 'draft',
    budget_amount bigint,
    budget_currency char(3),
    start_date date,
    end_date date,
    targeting_config jsonb NOT NULL DEFAULT '{}',
    is_religious boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    CHECK ((budget_amount IS NULL AND budget_currency IS NULL) OR (budget_amount IS NOT NULL AND budget_currency IS NOT NULL))
);
CREATE INDEX idx_campaigns_account_id ON advertisement.campaigns (account_id);
CREATE INDEX idx_campaigns_status ON advertisement.campaigns (status);

CREATE TABLE advertisement.impressions (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    campaign_id uuid NOT NULL REFERENCES advertisement.campaigns(id) ON DELETE RESTRICT,
    creation_id uuid REFERENCES content_creation.creations(id) ON DELETE SET NULL,
    account_id uuid REFERENCES auth.accounts(id) ON DELETE SET NULL,
    completed boolean NOT NULL DEFAULT false,
    skipped_at_ms integer,
    ad_type advertisement_ad_type NOT NULL,
    resumed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now()
) PARTITION BY RANGE (created_at);
CREATE INDEX idx_impressions_campaign_id ON advertisement.impressions (campaign_id);
CREATE INDEX idx_impressions_creation_id ON advertisement.impressions (creation_id);

CREATE TABLE advertisement.placements (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    campaign_id uuid NOT NULL REFERENCES advertisement.campaigns(id) ON DELETE CASCADE,
    placement_type advertisement_placement_type NOT NULL,
    config jsonb NOT NULL DEFAULT '{}',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_placements_campaign_id ON advertisement.placements (campaign_id);

CREATE TABLE content_storage.blobs (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    creation_id uuid NOT NULL REFERENCES content_creation.creations(id) ON DELETE RESTRICT,
    storage_path text NOT NULL,
    storage_class content_storage_class NOT NULL DEFAULT 'hot',
    size_bytes bigint NOT NULL,
    checksum char(64) NOT NULL,
    lifecycle_stage content_storage_lifecycle_stage NOT NULL DEFAULT 'active',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (creation_id, storage_path)
);
CREATE INDEX idx_blobs_creation_id ON content_storage.blobs (creation_id);
CREATE INDEX idx_blobs_lifecycle_stage ON content_storage.blobs (lifecycle_stage);

CREATE TABLE content_storage.lifecycle_rules (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    stage_name varchar(64) NOT NULL UNIQUE,
    duration_days integer NOT NULL,
    transition_action varchar(32) NOT NULL,
    target_storage_class content_storage_class,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    CHECK (duration_days > 0)
);

CREATE TABLE creator_analytics.daily_metrics (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    creation_id uuid NOT NULL REFERENCES content_creation.creations(id) ON DELETE RESTRICT,
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    metric_date date NOT NULL,
    views bigint NOT NULL DEFAULT 0,
    likes bigint NOT NULL DEFAULT 0,
    shares bigint NOT NULL DEFAULT 0,
    comments bigint NOT NULL DEFAULT 0,
    revenue_amount bigint,
    revenue_currency char(3),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (creation_id, metric_date)
);
CREATE INDEX idx_daily_metrics_account_id_date ON creator_analytics.daily_metrics (account_id, metric_date);

CREATE TABLE creator_analytics.creator_summaries (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    period_start date NOT NULL,
    period_end date NOT NULL,
    total_creations integer NOT NULL DEFAULT 0,
    total_views bigint NOT NULL DEFAULT 0,
    total_revenue bigint NOT NULL DEFAULT 0,
    follower_count integer NOT NULL DEFAULT 0,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (account_id, period_start, period_end)
);

CREATE TABLE creator_analytics.engagement_events (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    creation_id uuid NOT NULL REFERENCES content_creation.creations(id) ON DELETE RESTRICT,
    account_id uuid REFERENCES auth.accounts(id) ON DELETE SET NULL,
    event_type creator_analytics_event_type NOT NULL,
    event_timestamp timestamptz NOT NULL DEFAULT now(),
    metadata jsonb NOT NULL DEFAULT '{}'
) PARTITION BY RANGE (event_timestamp);
CREATE INDEX idx_engagement_events_creation_timestamp ON creator_analytics.engagement_events (creation_id, event_timestamp DESC);

CREATE TABLE creator_achievements.achievements (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    code varchar(64) NOT NULL UNIQUE,
    name varchar(150) NOT NULL,
    description text,
    criteria_type creator_achievements_criteria_type NOT NULL,
    criteria_config jsonb NOT NULL DEFAULT '{}',
    icon_url text,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE creator_achievements.account_achievements (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    achievement_id uuid NOT NULL REFERENCES creator_achievements.achievements(id) ON DELETE RESTRICT,
    earned_at timestamptz,
    progress_snapshot jsonb NOT NULL DEFAULT '{}',
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (account_id, achievement_id)
);

CREATE TABLE creator_achievements.progress (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    achievement_id uuid NOT NULL REFERENCES creator_achievements.achievements(id) ON DELETE RESTRICT,
    current_value integer NOT NULL DEFAULT 0,
    target_value integer NOT NULL,
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (account_id, achievement_id)
);

CREATE TABLE community_feed.items (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    creation_id uuid NOT NULL REFERENCES content_creation.creations(id) ON DELETE RESTRICT,
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    feed_type community_feed_feed_type NOT NULL,
    score numeric(10,4),
    published_at timestamptz NOT NULL DEFAULT now(),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_feed_items_feed_type_score ON community_feed.items (feed_type, score DESC) WHERE score IS NOT NULL;
CREATE INDEX idx_feed_items_published_at ON community_feed.items (published_at DESC);

CREATE TABLE community_feed.subscriptions (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    feed_type community_feed_feed_type NOT NULL,
    last_seen_at timestamptz,
    cursor varchar(255),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (account_id, feed_type)
);

CREATE TABLE synchronization_engine.sync_sessions (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    device_id varchar(128) NOT NULL,
    started_at timestamptz NOT NULL DEFAULT now(),
    completed_at timestamptz,
    status synchronization_engine_sync_status NOT NULL DEFAULT 'pending',
    changes_count integer,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_sync_sessions_account_device ON synchronization_engine.sync_sessions (account_id, device_id);

CREATE TABLE synchronization_engine.conflicts (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    session_id uuid NOT NULL REFERENCES synchronization_engine.sync_sessions(id) ON DELETE CASCADE,
    creation_id uuid NOT NULL REFERENCES content_creation.creations(id) ON DELETE RESTRICT,
    field_path varchar(255) NOT NULL,
    server_value jsonb,
    client_value jsonb,
    resolution synchronization_engine_conflict_resolution,
    resolved_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_conflicts_session_id ON synchronization_engine.conflicts (session_id);

CREATE TABLE synchronization_engine.device_states (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    device_id varchar(128) NOT NULL,
    last_sync_at timestamptz,
    client_version varchar(32),
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    UNIQUE (account_id, device_id)
);

CREATE TABLE publisher_applications.applications (
    id uuid PRIMARY KEY DEFAULT shared.uuid_generate_v7(),
    account_id uuid NOT NULL REFERENCES auth.accounts(id) ON DELETE RESTRICT,
    status publisher_applications_status NOT NULL DEFAULT 'not_applied',
    credentials jsonb,
    reviewed_by uuid REFERENCES auth.accounts(id) ON DELETE SET NULL,
    reviewed_at timestamptz,
    decision_reason text,
    submitted_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    deleted_at timestamptz,
    UNIQUE (account_id)
);
CREATE INDEX idx_publisher_applications_status ON publisher_applications.applications (status);
CREATE INDEX idx_publisher_applications_submitted_at ON publisher_applications.applications (submitted_at);

ALTER TABLE shared.files ADD CONSTRAINT fk_files_uploaded_by
    FOREIGN KEY (uploaded_by) REFERENCES auth.accounts(id) ON DELETE SET NULL;

CREATE OR REPLACE FUNCTION shared.set_updated_at_trigger() RETURNS trigger AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DO $$
DECLARE
    t record;
BEGIN
    FOR t IN
        SELECT table_schema, table_name
        FROM information_schema.tables
        WHERE table_schema NOT IN ('pg_catalog', 'information_schema')
          AND table_type = 'BASE TABLE'
    LOOP
        EXECUTE format('
            DROP TRIGGER IF EXISTS trg_set_updated_at ON %I.%I;
            CREATE TRIGGER trg_set_updated_at
            BEFORE UPDATE ON %I.%I
            FOR EACH ROW
            EXECUTE FUNCTION shared.set_updated_at_trigger();
        ', t.table_schema, t.table_name, t.table_schema, t.table_name);
    END LOOP;
END $$;
'@

$sql | Out-File -FilePath $sqlFilePath -Encoding utf8

Write-Host "تم إنشاء ملف SQL في: $sqlFilePath" -ForegroundColor Green

Write-Host "جاري تنفيذ أوامر SQL على قاعدة البيانات..." -ForegroundColor Cyan

try {
    # تنفيذ psql داخل حاوية niblan-postgres باستخدام stdin
    Get-Content $sqlFilePath | docker exec -i niblan-postgres psql -U $username -d $database -f -

    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ تم إنشاء قاعدة البيانات بنجاح!" -ForegroundColor Green
    } else {
        Write-Host "❌ حدث خطأ أثناء تنفيذ SQL (رمز الخروج: $LASTEXITCODE)" -ForegroundColor Red
    }
} catch {
    Write-Host "❌ لم يتم العثور على 'docker' أو الحاوية غير متوفرة. تأكد من تثبيت Docker وتشغيل الحاوية niblan-postgres." -ForegroundColor Red
    Write-Host "يمكنك تنفيذ الأمر يدوياً عبر:" -ForegroundColor Yellow
    Write-Host "Get-Content `"$sqlFilePath`" | docker exec -i niblan-postgres psql -U $username -d $database -f -" -ForegroundColor Yellow
} finally {
    Remove-Item $sqlFilePath -ErrorAction SilentlyContinue
}