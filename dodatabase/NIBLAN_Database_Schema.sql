-- =====================================================================
-- NIBLAN — Full Database Schema (PostgreSQL 16+)
-- Generated from: 02-Database-Architecture.md (NIBLAN-DBA-SPEC-001 v1.1.0)
-- Scope: Sections 18 (Shared Tables) through 43 (Publisher Application Module)
-- Structure: Pass 1 = schemas/types/tables (no FKs) | Pass 2 = FK constraints
--            Pass 3 = unique/check constraints + indexes | Pass 4 = triggers
-- Every table gets the 5 standard audit columns (Section 11.1) unless the
-- table is explicitly marked "Audit: non-standard" in the source spec.
-- =====================================================================

-- =====================================================================
-- 0. EXTENSIONS
-- =====================================================================
create extension if not exists pgcrypto;
create extension if not exists "uuid-ossp";
create extension if not exists citext;
create extension if not exists pg_trgm;
create extension if not exists btree_gin;
create extension if not exists btree_gist;
create extension if not exists vector;
create extension if not exists pg_stat_statements;

-- =====================================================================
-- 1. SCHEMAS (Principle P7 — one schema per bounded context)
-- =====================================================================
create schema if not exists shared;
create schema if not exists auth;
create schema if not exists users;
create schema if not exists books;
create schema if not exists articles;
create schema if not exists podcasts;
create schema if not exists reading_rooms;
create schema if not exists ai;
create schema if not exists forest;
create schema if not exists knowledge_forest;
create schema if not exists achievements;
create schema if not exists leaderboards;
create schema if not exists tournaments;
create schema if not exists notifications;
create schema if not exists payments;
create schema if not exists search;
create schema if not exists admin;
create schema if not exists ei;
create schema if not exists content_creation;
create schema if not exists voice_reading;
create schema if not exists text_edit;
create schema if not exists advertisement;
create schema if not exists content_storage;
create schema if not exists creator_analytics;
create schema if not exists creator_achievements;
create schema if not exists community_feed;
create schema if not exists synchronization_engine;
create schema if not exists seasons;
create schema if not exists publisher_applications;

-- =====================================================================
-- 2. SHARED HELPER FUNCTIONS (Sections 9.2, 10)
-- =====================================================================

-- UUIDv7 generator (Section 9.2) — every table's id default
create or replace function shared.uuid_generate_v7()
returns uuid
language sql
volatile
as $$
  select encode(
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

-- updated_at maintenance trigger (Section 10) — attached to every mutable table
create or replace function shared.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- Convenience macro-comment: standard audit columns added to every table below
-- unless the table's header says "Audit: non-standard":
--   created_at timestamptz not null default now(),
--   updated_at timestamptz not null default now(),
--   created_by uuid null,
--   updated_by uuid null,
--   deleted_at timestamptz null

-- =====================================================================
-- SCHEMA: shared  (Section 18)
-- =====================================================================

create type shared_file_status as enum ('pending','ready','quarantined','failed');

create table shared.files (
    id uuid primary key default shared.uuid_generate_v7(),
    bucket varchar(63) not null,
    object_key text not null,
    mime_type varchar(127) not null,
    size_bytes bigint not null,
    checksum_sha256 char(64) not null,
    uploaded_by uuid null,
    status shared_file_status not null default 'pending',
    virus_scan_result varchar(32) null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

create table shared.languages (
    code char(2) primary key,
    name_en varchar(64) not null,
    native_name varchar(64) not null,
    is_rtl boolean not null default false,
    is_active boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table shared.countries (
    code char(2) primary key,
    name_en varchar(100) not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table shared.currencies (
    code char(3) primary key,
    name_en varchar(100) not null,
    minor_unit_digits smallint not null default 2,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

-- Section 13.2 — polymorphic translations for structural/reference data
create table shared.translations (
    id uuid primary key default shared.uuid_generate_v7(),
    entity_type text not null,
    entity_id uuid not null,
    field_name text not null,
    language_id char(2) not null,
    value text not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

-- Section 18.6 — field-level before/after diff log. Append-only, immutable.
-- Audit: non-standard — no updated_at/updated_by/deleted_at.
create table shared.audit_log (
    id uuid primary key default shared.uuid_generate_v7(),
    actor_account_id uuid null,
    entity_type text not null,
    entity_id uuid not null,
    action varchar(32) not null,
    before_state jsonb null,
    after_state jsonb null,
    request_id uuid null,
    ip_address inet null,
    created_at timestamptz not null default now()
    -- NOTE: Section 54 — partitioned monthly by created_at in production;
    -- omitted here (partition boundaries depend on deployment date).
);

-- Section 16.3 — Outbox Pattern (at-least-once event delivery)
create type shared_outbox_status as enum ('pending','processing','published','failed');

create table shared.outbox_events (
    id uuid primary key default shared.uuid_generate_v7(),
    aggregate_type varchar(64) not null,
    aggregate_id uuid not null,
    event_type varchar(100) not null,
    payload jsonb not null default '{}',
    status shared_outbox_status not null default 'pending',
    attempts integer not null default 0,
    available_at timestamptz not null default now(),
    published_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
    -- NOTE: Section 54 — partitioned monthly by created_at in production.
);

-- Section 18.8 — mirrored read replica of admin.feature_flags for low-latency reads
create table shared.feature_flags (
    id uuid primary key default shared.uuid_generate_v7(),
    key varchar(100) not null,
    description text null,
    is_enabled boolean not null default false,
    rollout_percentage smallint not null default 0,
    rules jsonb not null default '{}',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);
-- =====================================================================
-- SCHEMA: auth  (Section 19)
-- =====================================================================

create type auth_account_status as enum ('pending_verification','active','suspended','banned','deactivated');
create type auth_oauth_provider as enum ('google','apple','facebook','x');
create type auth_login_result as enum ('success','bad_password','account_locked','mfa_required','mfa_failed','account_suspended');

create table auth.accounts (
    id uuid primary key default shared.uuid_generate_v7(),
    email citext null,
    phone varchar(20) null,
    password_hash varchar(255) null,
    status auth_account_status not null default 'pending_verification',
    email_verified_at timestamptz null,
    phone_verified_at timestamptz null,
    mfa_enabled boolean not null default false,
    mfa_secret_encrypted bytea null,
    failed_login_attempts smallint not null default 0,
    locked_until timestamptz null,
    last_login_at timestamptz null,
    last_login_ip inet null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null,
    constraint chk_accounts_email_or_phone check (email is not null or phone is not null)
);

-- Audit: non-standard — no deleted_at (Section 12.4, hard-delete-only, nightly sweep)
create table auth.sessions (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    refresh_token_hash varchar(255) not null,
    device_name varchar(128) null,
    ip_address inet null,
    user_agent text null,
    issued_at timestamptz not null default now(),
    expires_at timestamptz not null,
    revoked_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table auth.oauth_identities (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    provider auth_oauth_provider not null,
    provider_user_id varchar(255) not null,
    access_token_encrypted bytea null,
    refresh_token_encrypted bytea null,
    token_expires_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

-- Audit: non-standard, hard-delete-only (single-use secrets)
create table auth.password_reset_tokens (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    token_hash varchar(255) not null,
    expires_at timestamptz not null,
    used_at timestamptz null,
    created_at timestamptz not null default now()
);

-- Audit: non-standard, hard-delete-only (single-use secrets)
create table auth.email_verification_tokens (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    token_hash varchar(255) not null,
    expires_at timestamptz not null,
    used_at timestamptz null,
    created_at timestamptz not null default now()
);

-- Audit: non-standard, hard-delete-only (single-use secrets)
create table auth.mfa_recovery_codes (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    code_hash varchar(255) not null,
    used_at timestamptz null,
    created_at timestamptz not null default now()
);

-- Append-only, partitioned monthly per spec (Section 54). Audit: non-standard.
create table auth.login_audit_log (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid null,
    attempted_email citext null,
    result auth_login_result not null,
    ip_address inet not null,
    user_agent text null,
    created_at timestamptz not null default now()
    -- NOTE: Section 54 — partitioned monthly by created_at in production.
);
-- =====================================================================
-- SCHEMA: users  (Section 20)
-- =====================================================================

create type users_gender as enum ('male','female','unspecified');
create type users_follow_status as enum ('active','pending');
create type users_device_platform as enum ('ios','android','web');
create type users_voice_verification_status as enum ('unverified','pending','verified','failed');

create table users.profiles (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    username citext not null,
    display_name varchar(80) not null,
    bio varchar(500) null,
    avatar_file_id uuid null,
    cover_file_id uuid null,
    country_code char(2) null,
    locale char(5) not null default 'en-US',
    timezone varchar(64) not null default 'UTC',
    gender users_gender not null default 'unspecified',
    birth_date date null,
    is_profile_public boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

create table users.preferences (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    theme varchar(16) not null default 'system',
    reading_font_scale numeric(3,2) not null default 1.00,
    notification_preferences jsonb not null default '{}',
    ai_personalization_opt_in boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

-- Audit: non-standard — hard-delete on unfollow, no deleted_at
create table users.follows (
    id uuid primary key default shared.uuid_generate_v7(),
    follower_account_id uuid not null,
    followee_account_id uuid not null,
    status users_follow_status not null default 'active',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint chk_follows_not_self check (follower_account_id <> followee_account_id)
);

-- Same shape as follows; hard-delete-only (Section 20.4)
create table users.blocks (
    id uuid primary key default shared.uuid_generate_v7(),
    blocker_account_id uuid not null,
    blocked_account_id uuid not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint chk_blocks_not_self check (blocker_account_id <> blocked_account_id)
);

-- Product-facing RBAC (distinct from admin.* back-office RBAC)
create table users.roles (
    id uuid primary key default shared.uuid_generate_v7(),
    code varchar(64) not null,
    name varchar(150) not null,
    description text null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table users.account_roles (
    account_id uuid not null,
    role_id uuid not null,
    granted_at timestamptz not null default now(),
    granted_by uuid null,
    constraint pk_account_roles primary key (account_id, role_id)
);

create table users.devices (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    platform users_device_platform not null,
    push_token varchar(255) null,
    last_seen_at timestamptz not null default now(),
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

create table users.voice_verification (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    voiceprint bytea not null,
    status users_voice_verification_status not null default 'unverified',
    challenge_phrase text not null,
    verified_at timestamptz null,
    last_verification_attempt timestamptz null,
    attempts smallint not null default 0,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null,
    constraint chk_voice_verification_attempts check (attempts >= 0)
);
-- =====================================================================
-- SCHEMA: books  (Section 21)
-- =====================================================================

create type books_status as enum ('draft','in_review','published','unpublished','archived');
create type books_file_format as enum ('epub','pdf','audio');
create type books_review_status as enum ('visible','flagged','removed');

create table books.books (
    id uuid primary key default shared.uuid_generate_v7(),
    title varchar(300) not null,
    subtitle varchar(300) null,
    slug citext not null,
    description text null,
    isbn varchar(20) null,
    language_id char(2) not null,
    translation_group_id uuid null,
    cover_file_id uuid null,
    total_pages integer null,
    publication_date date null,
    publisher varchar(200) null,
    status books_status not null default 'draft',
    published_at timestamptz null,
    view_count bigint not null default 0,
    average_rating numeric(3,2) not null default 0.00,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null,
    constraint chk_books_total_pages_positive check (total_pages is null or total_pages > 0)
);

create table books.authors (
    id uuid primary key default shared.uuid_generate_v7(),
    name varchar(200) not null,
    bio text null,
    photo_file_id uuid null,
    linked_account_id uuid null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

create table books.book_authors (
    book_id uuid not null,
    author_id uuid not null,
    role varchar(32) not null default 'author',
    created_at timestamptz not null default now(),
    constraint pk_book_authors primary key (book_id, author_id)
);

create table books.categories (
    id uuid primary key default shared.uuid_generate_v7(),
    parent_category_id uuid null,
    name varchar(150) not null,
    slug citext not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table books.book_categories (
    book_id uuid not null,
    category_id uuid not null,
    created_at timestamptz not null default now(),
    constraint pk_book_categories primary key (book_id, category_id)
);

create table books.chapters (
    id uuid primary key default shared.uuid_generate_v7(),
    book_id uuid not null,
    chapter_number integer not null,
    title varchar(300) null,
    content text null,
    word_count integer null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

create table books.book_files (
    id uuid primary key default shared.uuid_generate_v7(),
    book_id uuid not null,
    format books_file_format not null,
    file_id uuid not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

-- Audit: non-standard — no created_by/updated_by (always self-authored)
create table books.reading_progress (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    book_id uuid not null,
    current_position jsonb not null default '{}',
    percent_complete numeric(5,2) not null default 0.00,
    last_read_at timestamptz not null default now(),
    completed_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);

create table books.bookmarks (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    book_id uuid not null,
    chapter_id uuid null,
    position jsonb not null default '{}',
    label varchar(200) null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

create table books.highlights (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    book_id uuid not null,
    chapter_id uuid null,
    position jsonb not null default '{}',
    selected_text text not null,
    color varchar(16) not null default 'yellow',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

create table books.notes (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    book_id uuid not null,
    chapter_id uuid null,
    position jsonb not null default '{}',
    body text not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

create table books.reviews (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    book_id uuid not null,
    rating smallint not null,
    body text null,
    status books_review_status not null default 'visible',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null,
    constraint chk_reviews_rating_range check (rating between 1 and 5)
);

-- Hard-delete-only (a "like" toggle has no soft-delete value)
create table books.book_likes (
    account_id uuid not null,
    book_id uuid not null,
    created_at timestamptz not null default now(),
    constraint pk_book_likes primary key (account_id, book_id)
);
-- =====================================================================
-- SCHEMA: articles  (Section 22)
-- =====================================================================

create type articles_status as enum ('draft','in_review','published','unpublished','archived');
create type articles_comment_status as enum ('visible','flagged','removed');

create table articles.articles (
    id uuid primary key default shared.uuid_generate_v7(),
    author_account_id uuid not null,
    title varchar(300) not null,
    slug citext not null,
    body text not null,
    excerpt varchar(500) null,
    cover_file_id uuid null,
    language_id char(2) not null,
    translation_group_id uuid null,
    status articles_status not null default 'draft',
    published_at timestamptz null,
    view_count bigint not null default 0,
    reading_time_minutes smallint null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

-- Same shape as books.categories (hierarchical, self-FK)
create table articles.categories (
    id uuid primary key default shared.uuid_generate_v7(),
    parent_category_id uuid null,
    name varchar(150) not null,
    slug citext not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table articles.tags (
    id uuid primary key default shared.uuid_generate_v7(),
    name citext not null,
    slug citext not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table articles.article_tags (
    article_id uuid not null,
    tag_id uuid not null,
    created_at timestamptz not null default now(),
    constraint pk_article_tags primary key (article_id, tag_id)
);

create table articles.comments (
    id uuid primary key default shared.uuid_generate_v7(),
    article_id uuid not null,
    account_id uuid not null,
    parent_comment_id uuid null,
    body varchar(2000) not null,
    status articles_comment_status not null default 'visible',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

-- Hard-delete-only (a "like" toggle has no soft-delete value)
create table articles.likes (
    account_id uuid not null,
    article_id uuid not null,
    created_at timestamptz not null default now(),
    constraint pk_article_likes primary key (account_id, article_id)
);

-- Soft-delete-eligible (bookmark history is recoverable, unlike a like toggle)
create table articles.bookmarks (
    account_id uuid not null,
    article_id uuid not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null,
    constraint pk_article_bookmarks primary key (account_id, article_id)
);
-- =====================================================================
-- SCHEMA: podcasts  (Section 23)
-- =====================================================================

create type podcasts_show_status as enum ('draft','published','unpublished','archived');

create table podcasts.shows (
    id uuid primary key default shared.uuid_generate_v7(),
    title varchar(300) not null,
    description text null,
    cover_file_id uuid null,
    host_account_id uuid not null,
    language_id char(2) not null,
    status podcasts_show_status not null default 'draft',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

create table podcasts.episodes (
    id uuid primary key default shared.uuid_generate_v7(),
    show_id uuid not null,
    episode_number integer not null,
    title varchar(300) not null,
    audio_file_id uuid not null,
    duration_seconds integer not null,
    transcript text null,
    publish_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

-- Soft-delete-eligible (unsubscribe history matters for re-engagement)
create table podcasts.subscriptions (
    account_id uuid not null,
    show_id uuid not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null,
    constraint pk_podcast_subscriptions primary key (account_id, show_id)
);

create table podcasts.play_progress (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    episode_id uuid not null,
    position_seconds integer not null default 0,
    completed boolean not null default false,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);

-- Same shape as articles.comments, scoped to episode_id
create table podcasts.comments (
    id uuid primary key default shared.uuid_generate_v7(),
    episode_id uuid not null,
    account_id uuid not null,
    parent_comment_id uuid null,
    body varchar(2000) not null,
    status articles_comment_status not null default 'visible',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

-- =====================================================================
-- SCHEMA: reading_rooms  (Section 24)
-- =====================================================================

create type reading_rooms_visibility as enum ('public','private','invite_only');
create type reading_rooms_status as enum ('scheduled','active','ended','cancelled');
create type reading_rooms_member_role as enum ('owner','moderator','member');
create type reading_rooms_member_status as enum ('active','removed','left');
create type reading_rooms_invitation_status as enum ('pending','accepted','declined','expired');

create table reading_rooms.rooms (
    id uuid primary key default shared.uuid_generate_v7(),
    title varchar(200) not null,
    description text null,
    owner_account_id uuid not null,
    book_id uuid null,
    article_id uuid null,
    visibility reading_rooms_visibility not null default 'public',
    status reading_rooms_status not null default 'scheduled',
    max_members smallint not null default 50,
    starts_at timestamptz null,
    ends_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null,
    constraint chk_rooms_max_members_positive check (max_members > 0)
);

create table reading_rooms.members (
    id uuid primary key default shared.uuid_generate_v7(),
    room_id uuid not null,
    account_id uuid not null,
    role reading_rooms_member_role not null default 'member',
    status reading_rooms_member_status not null default 'active',
    joined_at timestamptz not null default now(),
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);

create table reading_rooms.messages (
    id uuid primary key default shared.uuid_generate_v7(),
    room_id uuid not null,
    account_id uuid not null,
    content varchar(2000) not null,
    message_type varchar(16) not null default 'text',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
    -- NOTE: Section 54 — partitioned quarterly by created_at once a room's
    -- history exceeds the hot-data window.
);

create table reading_rooms.sessions (
    id uuid primary key default shared.uuid_generate_v7(),
    room_id uuid not null,
    scheduled_start_at timestamptz not null,
    scheduled_end_at timestamptz not null,
    timezone_at_creation varchar(64) not null,
    status reading_rooms_status not null default 'scheduled',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

create table reading_rooms.invitations (
    id uuid primary key default shared.uuid_generate_v7(),
    room_id uuid not null,
    inviter_account_id uuid not null,
    invitee_account_id uuid not null,
    status reading_rooms_invitation_status not null default 'pending',
    expires_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);
-- =====================================================================
-- SCHEMA: ai  (Section 25)
-- =====================================================================

create type ai_conversation_status as enum ('active','archived');
create type ai_message_role as enum ('user','assistant','system','tool');
create type ai_embedding_source_type as enum ('book_chapter','article','podcast_transcript','forest_node');

create table ai.assistants (
    id uuid primary key default shared.uuid_generate_v7(),
    name varchar(100) not null,
    description text null,
    model_name varchar(64) not null,
    system_prompt text not null,
    config jsonb not null default '{}',
    is_active boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

create table ai.conversations (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    assistant_id uuid not null,
    title varchar(200) null,
    context jsonb not null default '{}',
    status ai_conversation_status not null default 'active',
    last_message_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);

-- Audit: non-standard — immutable once written (no updated_by)
create table ai.messages (
    id uuid primary key default shared.uuid_generate_v7(),
    conversation_id uuid not null,
    role ai_message_role not null,
    content text not null,
    tokens_used integer null,
    model_used varchar(64) null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
    -- NOTE: Section 54 — partitioned monthly by created_at in production (fastest-growing table by row count).
);

create table ai.embeddings (
    id uuid primary key default shared.uuid_generate_v7(),
    source_type ai_embedding_source_type not null,
    source_id uuid not null,
    embedding vector(1536) not null,
    model varchar(64) not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);

create table ai.generated_content (
    id uuid primary key default shared.uuid_generate_v7(),
    source_type varchar(32) not null,
    source_id uuid not null,
    kind varchar(32) not null,
    target_language_id char(2) null,
    content text not null,
    source_version_hash char(64) not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);

-- Partitioned monthly per spec (billing-adjacent ledger)
create table ai.usage_logs (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    conversation_id uuid null,
    tokens_used integer not null,
    cost_amount bigint not null,
    cost_currency char(3) not null default 'USD',
    request_type varchar(32) not null,
    created_at timestamptz not null default now()
    -- NOTE: Section 54 — partitioned monthly by created_at in production.
);

create table ai.feedback (
    id uuid primary key default shared.uuid_generate_v7(),
    message_id uuid not null,
    account_id uuid not null,
    rating smallint not null,
    comment text null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null,
    constraint chk_ai_feedback_rating check (rating in (-1,1))
);
-- =====================================================================
-- SCHEMAS: forest, knowledge_forest, achievements, leaderboards  (Section 26)
-- Four separate PostgreSQL schemas, co-owned by the same Go service.
-- =====================================================================

create type forest_growth_stage as enum ('seed','sprout','sapling','tree','ancient_tree');
-- ADR-CANDIDATE-ACH-01: 'achievement' value is deprecated; retained for compatibility.
create type knowledge_score_source_type as enum ('book_progress','article_read','podcast_listen','reading_room','ai_session','tournament','achievement','manual_admin_grant');
create type achievements_criteria_type as enum ('xp_threshold','count_threshold','streak','manual');
create type leaderboards_period as enum ('daily','weekly','monthly','all_time');
create type leaderboards_scope as enum ('global','country','friends');

-- Append-only, immutable ledger — single source of truth for Knowledge Score.
-- Audit: non-standard — no updated_at/updated_by/deleted_at.
create table knowledge_forest.ledger (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    amount integer not null,
    source_type knowledge_score_source_type not null,
    source_id uuid null,
    reason varchar(200) null,
    created_at timestamptz not null default now()
    -- NOTE: Section 54/76 — partitioned monthly by created_at from day one in production.
);

-- 26.4.1 — materialized/denormalized cache, trigger-maintained from the ledger
create table knowledge_forest.account_totals (
    account_id uuid primary key,
    total_xp bigint not null default 0,
    current_level smallint not null default 0,
    updated_at timestamptz not null default now()
);

create table knowledge_forest.milestones (
    level_number smallint primary key,
    knowledge_score_required integer not null,
    title varchar(100) not null,
    constraint uq_milestones_knowledge_score_required unique (knowledge_score_required)
);

create table forest.nodes (
    id uuid primary key default shared.uuid_generate_v7(),
    parent_node_id uuid null,
    name varchar(150) not null,
    slug citext not null,
    description text null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

create table forest.trees (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    topic_node_id uuid not null,
    growth_stage forest_growth_stage not null default 'seed',
    knowledge_invested integer not null default 0,
    planted_at timestamptz not null default now(),
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);

create table forest.node_progress (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    node_id uuid not null,
    mastery_level smallint not null default 0,
    knowledge_score_earned integer not null default 0,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null,
    constraint chk_node_progress_mastery_range check (mastery_level between 0 and 100)
);

create table achievements.achievements (
    id uuid primary key default shared.uuid_generate_v7(),
    code varchar(64) not null,
    name varchar(150) not null,
    description text null,
    icon_file_id uuid null,
    criteria_type achievements_criteria_type not null,
    criteria_config jsonb not null default '{}',
    knowledge_score_reward integer not null default 0,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

create table achievements.account_achievements (
    account_id uuid not null,
    achievement_id uuid not null,
    earned_at timestamptz null,
    progress jsonb not null default '{}',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint pk_account_achievements primary key (account_id, achievement_id)
);

create table leaderboards.leaderboards (
    id uuid primary key default shared.uuid_generate_v7(),
    type varchar(32) not null,
    period leaderboards_period not null,
    scope leaderboards_scope not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

-- Fully recomputed per-period cache table — never directly written by user actions.
create table leaderboards.entries (
    id uuid primary key default shared.uuid_generate_v7(),
    leaderboard_id uuid not null,
    account_id uuid not null,
    rank integer not null,
    score bigint not null,
    period_start date not null,
    period_end date not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);
-- =====================================================================
-- SCHEMA: tournaments  (Section 27)
-- =====================================================================

create type tournaments_status as enum ('draft','registration_open','in_progress','completed','cancelled');
create type tournaments_type as enum ('knockout','round_robin','leaderboard_based');
create type tournaments_participant_status as enum ('registered','active','eliminated','withdrawn');
create type tournaments_match_status as enum ('scheduled','in_progress','completed','cancelled','forfeited');

create table tournaments.tournaments (
    id uuid primary key default shared.uuid_generate_v7(),
    title varchar(200) not null,
    description text null,
    type tournaments_type not null,
    status tournaments_status not null default 'draft',
    rules jsonb not null default '{}',
    prize_pool_amount bigint null,
    prize_pool_currency char(3) null,
    registration_starts_at timestamptz null,
    registration_ends_at timestamptz null,
    starts_at timestamptz null,
    ends_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null,
    constraint chk_tournaments_prize_pool_pair check (
        (prize_pool_amount is null and prize_pool_currency is null) or
        (prize_pool_amount is not null and prize_pool_currency is not null)
    )
);

create table tournaments.rounds (
    id uuid primary key default shared.uuid_generate_v7(),
    tournament_id uuid not null,
    round_number integer not null,
    name varchar(100) null,
    starts_at timestamptz null,
    ends_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table tournaments.participants (
    id uuid primary key default shared.uuid_generate_v7(),
    tournament_id uuid not null,
    account_id uuid not null,
    seed integer null,
    status tournaments_participant_status not null default 'registered',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);

create table tournaments.matches (
    id uuid primary key default shared.uuid_generate_v7(),
    round_id uuid not null,
    participant_a_id uuid null,
    participant_b_id uuid null,
    score_a integer null,
    score_b integer null,
    status tournaments_match_status not null default 'scheduled',
    started_at timestamptz null,
    ended_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null,
    constraint chk_matches_distinct_participants check (participant_a_id is distinct from participant_b_id)
);

-- Final, immutable standing — written once on tournament completion.
create table tournaments.results (
    id uuid primary key default shared.uuid_generate_v7(),
    tournament_id uuid not null,
    account_id uuid not null,
    final_rank integer not null,
    final_score bigint not null,
    xp_awarded integer not null default 0,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);
-- =====================================================================
-- SCHEMA: notifications  (Section 28)
-- =====================================================================

create type notifications_channel as enum ('push','email','in_app','sms');
create type notifications_status as enum ('pending','sent','delivered','failed','read');

create table notifications.templates (
    id uuid primary key default shared.uuid_generate_v7(),
    code varchar(64) not null,
    channel notifications_channel not null,
    subject_template text null,
    body_template text not null,
    language_id char(2) not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null,
    constraint uq_templates_code_channel_lang unique (code, channel, language_id)
);

create table notifications.notifications (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    type varchar(64) not null,
    payload jsonb not null default '{}',
    channel notifications_channel not null,
    status notifications_status not null default 'pending',
    sent_at timestamptz null,
    read_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
    -- NOTE: Section 54 — partitioned monthly by created_at in production.
);

create table notifications.preferences (
    account_id uuid not null,
    channel notifications_channel not null,
    type varchar(64) not null,
    enabled boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint pk_notification_preferences primary key (account_id, channel, type)
);

-- Append-only, one row per delivery attempt
create table notifications.delivery_logs (
    id uuid primary key default shared.uuid_generate_v7(),
    notification_id uuid not null,
    channel notifications_channel not null,
    provider varchar(32) not null,
    status varchar(32) not null,
    error text null,
    attempted_at timestamptz not null default now(),
    created_at timestamptz not null default now()
);

-- Mirrors users.devices for historical delivery-attempt joins (flagged for
-- dedup in Section 86 review checklist — v2 candidate).
create table notifications.device_tokens (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    platform users_device_platform not null,
    token varchar(255) not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
    -- Audit: non-standard — hard-deleted on provider "invalid token" callback (Section 12.4).
);
-- =====================================================================
-- SCHEMA: payments  (Section 29)
-- =====================================================================

create type payments_subscription_status as enum ('trialing','active','past_due','cancelled','expired');
create type payments_invoice_status as enum ('draft','open','paid','void','uncollectible');
create type payments_transaction_status as enum ('pending','succeeded','failed','refunded');
create type payments_transaction_type as enum ('charge','refund','adjustment');

create table payments.customers (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    provider varchar(32) not null,
    provider_customer_id varchar(128) not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null,
    constraint uq_customers_account_id unique (account_id),
    constraint uq_customers_provider_id unique (provider, provider_customer_id)
);

create table payments.payment_methods (
    id uuid primary key default shared.uuid_generate_v7(),
    customer_id uuid not null,
    provider_payment_method_id varchar(128) not null,
    type varchar(32) not null,
    last4 char(4) null,
    brand varchar(32) null,
    expiry_month smallint null,
    expiry_year smallint null,
    is_default boolean not null default false,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);

create table payments.plans (
    id uuid primary key default shared.uuid_generate_v7(),
    code varchar(64) not null,
    name varchar(100) not null,
    price_amount bigint not null,
    price_currency char(3) not null,
    billing_interval varchar(16) not null,
    features jsonb not null default '{}',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null,
    constraint uq_plans_code unique (code)
);

create table payments.subscriptions (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    plan_id uuid not null,
    status payments_subscription_status not null default 'trialing',
    current_period_start timestamptz not null,
    current_period_end timestamptz not null,
    cancel_at timestamptz null,
    cancelled_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);

create table payments.invoices (
    id uuid primary key default shared.uuid_generate_v7(),
    subscription_id uuid not null,
    amount bigint not null,
    currency char(3) not null,
    status payments_invoice_status not null default 'draft',
    due_date date not null,
    paid_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);

-- Audit: non-standard — never soft- or hard-deleted; true accounting ledger.
create table payments.transactions (
    id uuid primary key default shared.uuid_generate_v7(),
    invoice_id uuid null,
    provider_transaction_id varchar(128) not null,
    amount bigint not null,
    currency char(3) not null,
    type payments_transaction_type not null,
    status payments_transaction_status not null default 'pending',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint uq_transactions_provider_id unique (provider_transaction_id)
);

create table payments.refunds (
    id uuid primary key default shared.uuid_generate_v7(),
    transaction_id uuid not null,
    amount bigint not null,
    reason varchar(200) null,
    status payments_transaction_status not null default 'pending',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);

create table payments.promo_codes (
    id uuid primary key default shared.uuid_generate_v7(),
    code citext not null,
    discount_type varchar(16) not null,
    discount_value integer not null,
    max_redemptions integer null,
    expires_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null,
    constraint uq_promo_codes_code unique (code)
);

create table payments.promo_redemptions (
    id uuid primary key default shared.uuid_generate_v7(),
    promo_code_id uuid not null,
    account_id uuid not null,
    subscription_id uuid null,
    created_at timestamptz not null default now(),
    constraint uq_promo_redemptions_code_account unique (promo_code_id, account_id)
);

create table payments.creator_payouts (
    id uuid primary key default shared.uuid_generate_v7(),
    creator_account_id uuid not null,
    content_type varchar(32) not null,
    content_id uuid not null,
    amount bigint not null,
    platform_fee_amount bigint not null,
    net_amount bigint not null,
    currency char(3) not null,
    source varchar(32) not null,
    status varchar(32) not null default 'pending',
    paid_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null,
    constraint chk_creator_payouts_amount_positive check (amount > 0),
    constraint chk_creator_payouts_fee_nonnegative check (platform_fee_amount >= 0),
    constraint chk_creator_payouts_net_nonnegative check (net_amount >= 0),
    constraint chk_creator_payouts_status check (status in ('pending','processing','paid','failed'))
);
-- =====================================================================
-- SCHEMA: search  (Section 30) — PostgreSQL side is orchestration only
-- =====================================================================

create table search.index_jobs (
    id uuid primary key default shared.uuid_generate_v7(),
    entity_type varchar(32) not null,
    entity_id uuid not null,
    action varchar(16) not null,
    status varchar(16) not null default 'pending',
    attempted_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
    -- NOTE: Section 54 — partitioned weekly by created_at (7-day retention after 'done').
);

create table search.query_logs (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid null,
    query_text varchar(500) not null,
    filters jsonb not null default '{}',
    result_count integer not null default 0,
    created_at timestamptz not null default now()
    -- NOTE: Section 54 — partitioned monthly by created_at in production.
);

create table search.saved_searches (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    query varchar(500) not null,
    filters jsonb not null default '{}',
    notify_on_new_results boolean not null default false,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);

create table search.synonyms (
    id uuid primary key default shared.uuid_generate_v7(),
    term varchar(100) not null,
    synonym varchar(100) not null,
    language_id char(2) not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

-- =====================================================================
-- SCHEMA: admin  (Section 31)
-- =====================================================================

create type admin_moderation_status as enum ('pending','approved','rejected','escalated');
create type admin_report_reason as enum ('spam','harassment','copyright','inappropriate_content','other');

create table admin.roles (
    id uuid primary key default shared.uuid_generate_v7(),
    code varchar(64) not null,
    name varchar(150) not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint uq_admin_roles_code unique (code)
);

create table admin.permissions (
    id uuid primary key default shared.uuid_generate_v7(),
    code varchar(64) not null,
    description text null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint uq_admin_permissions_code unique (code)
);

create table admin.role_permissions (
    role_id uuid not null,
    permission_id uuid not null,
    created_at timestamptz not null default now(),
    constraint pk_admin_role_permissions primary key (role_id, permission_id)
);

create table admin.admin_account_roles (
    account_id uuid not null,
    role_id uuid not null,
    granted_by uuid null,
    granted_at timestamptz not null default now(),
    constraint pk_admin_account_roles primary key (account_id, role_id)
);

-- Append-only, partitioned monthly. Captures which admin tool/route was used.
create table admin.audit_log (
    id uuid primary key default shared.uuid_generate_v7(),
    admin_account_id uuid not null,
    action varchar(64) not null,
    target_entity_type varchar(64) not null,
    target_entity_id uuid not null,
    metadata jsonb not null default '{}',
    created_at timestamptz not null default now()
    -- NOTE: Section 54 — partitioned monthly by created_at in production.
);

-- Write-owner; mirrored (read-only) to shared.feature_flags (Section 18.8).
create table admin.feature_flags (
    id uuid primary key default shared.uuid_generate_v7(),
    key varchar(100) not null,
    description text null,
    is_enabled boolean not null default false,
    rollout_percentage smallint not null default 0,
    rules jsonb not null default '{}',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null,
    constraint uq_admin_feature_flags_key unique (key)
);

create table admin.system_settings (
    key varchar(100) primary key,
    value jsonb not null,
    description text null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table admin.moderation_queue (
    id uuid primary key default shared.uuid_generate_v7(),
    entity_type varchar(32) not null,
    entity_id uuid not null,
    reason varchar(200) not null,
    status admin_moderation_status not null default 'pending',
    reviewed_by uuid null,
    reviewed_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);

create table admin.reports (
    id uuid primary key default shared.uuid_generate_v7(),
    entity_type varchar(32) not null,
    entity_id uuid not null,
    reporter_account_id uuid not null,
    reason admin_report_reason not null,
    details text null,
    status admin_moderation_status not null default 'pending',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);
-- =====================================================================
-- SCHEMA: ei — Educational Intelligence  (Section 32)
-- Read-only relative to source modules; consumes events via Outbox.
-- ⚠ Zero code implements this module in the current actual repository
-- tree (see project source-tree audit) — schema included per spec so the
-- database is ready whenever the backend module is built.
-- =====================================================================

create type ei_metric_type as enum ('knowledge_growth','reading_diversity','learning_consistency','engagement_depth','completion_rate');
create type ei_kpi_type as enum ('weekly_active_learners','monthly_knowledge_growth','average_completion_rate','retention_rate');
create type ei_insight_type as enum ('strength_area','growth_opportunity','learning_pattern','recommendation');
create type ei_snapshot_type as enum ('daily','weekly','monthly');

create table ei.metrics (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    metric_type ei_metric_type not null,
    value numeric(10,4) not null,
    unit varchar(32) not null,
    period_start timestamptz not null,
    period_end timestamptz not null,
    data_source varchar(128) not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
    -- NOTE: Section 54 — partitioned monthly by created_at in production.
);

create table ei.kpis (
    id uuid primary key default shared.uuid_generate_v7(),
    kpi_type ei_kpi_type not null,
    value numeric(10,4) not null,
    dimension varchar(64) null,
    period_start timestamptz not null,
    period_end timestamptz not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table ei.insights (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    insight_type ei_insight_type not null,
    title varchar(256) not null,
    description text not null,
    confidence numeric(3,2) not null,
    supporting_metrics jsonb null,
    generated_at timestamptz not null default now(),
    dismissed_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table ei.reflections (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    period_start timestamptz not null,
    period_end timestamptz not null,
    reflection_text text null,
    ai_summary text null,
    prompts jsonb null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table ei.historical_snapshots (
    id uuid primary key default shared.uuid_generate_v7(),
    snapshot_type ei_snapshot_type not null,
    snapshot_date date not null,
    account_id uuid null,
    data jsonb not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
    -- NOTE: Section 54 — partitioned monthly by created_at in production.
);
-- =====================================================================
-- SCHEMA: content_creation  (Section 33)
-- =====================================================================

create type content_creation_status as enum ('draft','processing','moderation','published','updated','archived');

create table content_creation.registry (
    id uuid primary key default shared.uuid_generate_v7(),
    type_code varchar(64) not null,
    type_name varchar(100) not null,
    handler_module varchar(64) not null,
    is_enabled boolean not null default true,
    config_schema jsonb not null default '{}',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint uq_registry_type_code unique (type_code)
);

create table content_creation.types (
    id uuid primary key default shared.uuid_generate_v7(),
    type_code varchar(64) not null,
    display_name varchar(100) not null,
    description text null,
    allowed_effects jsonb not null default '[]',
    max_effects_per_segment integer null,
    is_searchable boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table content_creation.creations (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    content_type_id uuid not null,
    title varchar(300) not null,
    description text null,
    status content_creation_status not null default 'draft',
    source_book_id uuid null,
    source_article_id uuid null,
    published_at timestamptz null,
    version integer not null default 1,
    metadata jsonb not null default '{}',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

-- =====================================================================
-- SCHEMA: voice_reading  (Section 34)
-- =====================================================================

create type voice_reading_recording_status as enum ('pending','processing','ready','failed','archived');
create type voice_reading_job_type as enum ('transcription','noise_reduction','format_conversion');
create type voice_reading_job_status as enum ('queued','processing','completed','failed');

create table voice_reading.recordings (
    id uuid primary key default shared.uuid_generate_v7(),
    creation_id uuid not null,
    account_id uuid not null,
    audio_file_id uuid null,
    duration_seconds integer null,
    status voice_reading_recording_status not null default 'pending',
    transcript_text text null,
    processing_metadata jsonb not null default '{}',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);

create table voice_reading.processing_jobs (
    id uuid primary key default shared.uuid_generate_v7(),
    recording_id uuid not null,
    job_type voice_reading_job_type not null,
    status voice_reading_job_status not null default 'queued',
    attempt_count integer not null default 0,
    result jsonb null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table voice_reading.waveforms (
    id uuid primary key default shared.uuid_generate_v7(),
    recording_id uuid not null,
    waveform_data jsonb not null,
    sample_rate integer not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint uq_waveforms_recording_id unique (recording_id)
);

create table voice_reading.sync_data (
    id uuid primary key default shared.uuid_generate_v7(),
    recording_id uuid not null,
    segment_index integer not null,
    start_ms integer not null,
    end_ms integer not null,
    text_start_char integer not null,
    text_end_char integer not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint uq_sync_data_recording_segment unique (recording_id, segment_index)
);

-- =====================================================================
-- SCHEMA: text_edit  (Section 35)
-- =====================================================================

create type text_edit_status as enum ('draft','in_review','approved','rejected');
create type text_edit_effect_type as enum ('highlight','bold','italic','underline','color_change','font_change');

create table text_edit.edits (
    id uuid primary key default shared.uuid_generate_v7(),
    creation_id uuid not null,
    account_id uuid not null,
    status text_edit_status not null default 'draft',
    version integer not null default 1,
    validated_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);

create table text_edit.segments (
    id uuid primary key default shared.uuid_generate_v7(),
    edit_id uuid not null,
    segment_index integer not null,
    start_ms integer null,
    end_ms integer null,
    text_start_char integer not null,
    text_end_char integer not null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint uq_segments_edit_index unique (edit_id, segment_index)
);

create table text_edit.effects (
    id uuid primary key default shared.uuid_generate_v7(),
    segment_id uuid not null,
    effect_type text_edit_effect_type not null,
    start_ms integer null,
    duration_ms integer null,
    target varchar(64) null,
    config jsonb not null default '{}',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);
-- =====================================================================
-- SCHEMA: advertisement  (Section 36)
-- =====================================================================

create type advertisement_campaign_status as enum ('draft','active','paused','completed','cancelled');
create type advertisement_ad_type as enum ('preroll','midroll','postroll','banner','sponsored_content');
create type advertisement_placement_type as enum ('in_content','sidebar','feed','overlay');

create table advertisement.campaigns (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    name varchar(200) not null,
    status advertisement_campaign_status not null default 'draft',
    budget_amount bigint null,
    budget_currency char(3) null,
    start_date date null,
    end_date date null,
    targeting_config jsonb not null default '{}',
    is_religious boolean not null default false,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null,
    constraint chk_campaigns_budget_pair check (
        (budget_amount is null and budget_currency is null) or
        (budget_amount is not null and budget_currency is not null)
    )
);

create table advertisement.impressions (
    id uuid primary key default shared.uuid_generate_v7(),
    campaign_id uuid not null,
    creation_id uuid null,
    account_id uuid null,
    completed boolean not null default false,
    skipped_at_ms integer null,
    ad_type advertisement_ad_type not null,
    resumed_at timestamptz null,
    created_at timestamptz not null default now()
    -- NOTE: Section 54 — partitioned monthly by created_at in production.
);

create table advertisement.placements (
    id uuid primary key default shared.uuid_generate_v7(),
    campaign_id uuid not null,
    placement_type advertisement_placement_type not null,
    config jsonb not null default '{}',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

-- =====================================================================
-- SCHEMA: content_storage  (Section 37)
-- =====================================================================

create type content_storage_class as enum ('hot','warm','cold','archive');
create type content_storage_lifecycle_stage as enum ('uploading','active','pending_transition','transferred','deleted');

create table content_storage.blobs (
    id uuid primary key default shared.uuid_generate_v7(),
    creation_id uuid not null,
    storage_path text not null,
    storage_class content_storage_class not null default 'hot',
    size_bytes bigint not null,
    checksum char(64) not null,
    lifecycle_stage content_storage_lifecycle_stage not null default 'active',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint uq_blobs_creation_path unique (creation_id, storage_path)
);

create table content_storage.lifecycle_rules (
    id uuid primary key default shared.uuid_generate_v7(),
    stage_name varchar(64) not null,
    duration_days integer not null,
    transition_action varchar(32) not null,
    target_storage_class content_storage_class null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint uq_lifecycle_rules_stage_name unique (stage_name)
);

-- =====================================================================
-- SCHEMA: creator_analytics  (Section 38)
-- =====================================================================

create type creator_analytics_event_type as enum ('view','like','share','comment','follow','unfollow','revenue');

create table creator_analytics.daily_metrics (
    id uuid primary key default shared.uuid_generate_v7(),
    creation_id uuid not null,
    account_id uuid not null,
    metric_date date not null,
    views bigint not null default 0,
    likes bigint not null default 0,
    shares bigint not null default 0,
    comments bigint not null default 0,
    revenue_amount bigint null,
    revenue_currency char(3) null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint uq_daily_metrics_creation_date unique (creation_id, metric_date)
);

create table creator_analytics.creator_summaries (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    period_start date not null,
    period_end date not null,
    total_creations integer not null default 0,
    total_views bigint not null default 0,
    total_revenue bigint not null default 0,
    follower_count integer not null default 0,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint uq_creator_summaries_account_period unique (account_id, period_start, period_end)
);

create table creator_analytics.engagement_events (
    id uuid primary key default shared.uuid_generate_v7(),
    creation_id uuid not null,
    account_id uuid null,
    event_type creator_analytics_event_type not null,
    event_timestamp timestamptz not null default now(),
    metadata jsonb not null default '{}',
    created_at timestamptz not null default now()
    -- NOTE: Section 54 — partitioned monthly by created_at in production.
);
-- =====================================================================
-- SCHEMA: creator_achievements  (Section 39)
-- Distinct from platform-wide `achievements` schema (Section 26).
-- =====================================================================

create type creator_achievements_criteria_type as enum ('creation_count','follower_milestone','engagement_threshold','quality_streak','revenue_milestone','community_contribution');

create table creator_achievements.achievements (
    id uuid primary key default shared.uuid_generate_v7(),
    code varchar(64) not null,
    name varchar(150) not null,
    description text null,
    criteria_type creator_achievements_criteria_type not null,
    criteria_config jsonb not null default '{}',
    icon_url text null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null,
    constraint uq_creator_achievements_code unique (code)
);

create table creator_achievements.account_achievements (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    achievement_id uuid not null,
    earned_at timestamptz null,
    progress_snapshot jsonb not null default '{}',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint uq_creator_account_achievements unique (account_id, achievement_id)
);

create table creator_achievements.progress (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    achievement_id uuid not null,
    current_value integer not null default 0,
    target_value integer not null,
    updated_at timestamptz not null default now(),
    created_at timestamptz not null default now(),
    constraint uq_creator_progress_account_achievement unique (account_id, achievement_id)
);

-- =====================================================================
-- SCHEMA: community_feed  (Section 40)
-- =====================================================================

create type community_feed_feed_type as enum ('following','trending','recommended','newest');

create table community_feed.items (
    id uuid primary key default shared.uuid_generate_v7(),
    creation_id uuid not null,
    account_id uuid not null,
    feed_type community_feed_feed_type not null,
    score numeric(10,4) null,
    published_at timestamptz not null default now(),
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);

create table community_feed.subscriptions (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    feed_type community_feed_feed_type not null,
    last_seen_at timestamptz null,
    cursor varchar(255) null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint uq_feed_subscriptions_account_type unique (account_id, feed_type)
);

-- =====================================================================
-- SCHEMA: synchronization_engine  (Section 41)
-- =====================================================================

create type synchronization_engine_sync_status as enum ('pending','in_progress','completed','failed');
create type synchronization_engine_conflict_resolution as enum ('client_wins','server_wins','merge');

create table synchronization_engine.sync_sessions (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    device_id varchar(128) not null,
    started_at timestamptz not null default now(),
    completed_at timestamptz null,
    status synchronization_engine_sync_status not null default 'pending',
    changes_count integer null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table synchronization_engine.conflicts (
    id uuid primary key default shared.uuid_generate_v7(),
    session_id uuid not null,
    creation_id uuid not null,
    field_path varchar(255) not null,
    server_value jsonb null,
    client_value jsonb null,
    resolution synchronization_engine_conflict_resolution null,
    resolved_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table synchronization_engine.device_states (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    device_id varchar(128) not null,
    last_sync_at timestamptz null,
    client_version varchar(32) null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint uq_device_states_account_device unique (account_id, device_id)
);

-- =====================================================================
-- SCHEMA: seasons  (Section 42)
-- =====================================================================

create type seasons_status as enum ('upcoming','active','completed');

create table seasons.seasons (
    id uuid primary key default shared.uuid_generate_v7(),
    name varchar(200) not null,
    description text null,
    start_date date not null,
    end_date date not null,
    status seasons_status not null default 'upcoming',
    theme_config jsonb not null default '{}',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    created_by uuid null,
    updated_by uuid null,
    deleted_at timestamptz null
);

create table seasons.manifests (
    id uuid primary key default shared.uuid_generate_v7(),
    season_id uuid not null,
    content_id uuid not null,
    content_type varchar(32) not null,
    ordering_index integer not null default 0,
    is_featured boolean not null default false,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint uq_manifests_season_content unique (season_id, content_id, content_type)
);

create table seasons.learning_continuity (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    season_id uuid not null,
    current_streak integer not null default 0,
    longest_streak integer not null default 0,
    last_activity_at timestamptz null,
    total_activities integer not null default 0,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint uq_learning_continuity_account_season unique (account_id, season_id)
);

create table seasons.freeze_tokens (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    season_id uuid not null,
    used_at timestamptz not null default now(),
    reason varchar(200) null,
    days_covered integer not null,
    created_at timestamptz not null default now()
);

-- =====================================================================
-- SCHEMA: publisher_applications  (Section 43)
-- =====================================================================

create type publisher_applications_status as enum ('not_applied','submitted','under_review','approved','suspended','revoked');

create table publisher_applications.applications (
    id uuid primary key default shared.uuid_generate_v7(),
    account_id uuid not null,
    status publisher_applications_status not null default 'not_applied',
    credentials jsonb null,
    reviewed_by uuid null,
    reviewed_at timestamptz null,
    decision_reason text null,
    submitted_at timestamptz null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    deleted_at timestamptz null
);
-- =====================================================================
-- PASS 2 — FOREIGN KEY CONSTRAINTS
-- Applied after all tables exist to avoid cross-schema creation-order
-- dependencies (Section 45). Naming: fk_<table>_<column>.
-- =====================================================================

-- ---------- shared ----------
alter table shared.files add constraint fk_files_uploaded_by foreign key (uploaded_by) references auth.accounts(id);
alter table shared.audit_log add constraint fk_audit_log_actor_account_id foreign key (actor_account_id) references auth.accounts(id);

-- ---------- auth ----------
alter table auth.sessions add constraint fk_sessions_account_id foreign key (account_id) references auth.accounts(id);
alter table auth.oauth_identities add constraint fk_oauth_identities_account_id foreign key (account_id) references auth.accounts(id);
alter table auth.password_reset_tokens add constraint fk_password_reset_tokens_account_id foreign key (account_id) references auth.accounts(id);
alter table auth.email_verification_tokens add constraint fk_email_verification_tokens_account_id foreign key (account_id) references auth.accounts(id);
alter table auth.mfa_recovery_codes add constraint fk_mfa_recovery_codes_account_id foreign key (account_id) references auth.accounts(id);
alter table auth.login_audit_log add constraint fk_login_audit_log_account_id foreign key (account_id) references auth.accounts(id);

-- ---------- users ----------
alter table users.profiles add constraint fk_profiles_account_id foreign key (account_id) references auth.accounts(id);
alter table users.profiles add constraint fk_profiles_avatar_file_id foreign key (avatar_file_id) references shared.files(id);
alter table users.profiles add constraint fk_profiles_cover_file_id foreign key (cover_file_id) references shared.files(id);
alter table users.profiles add constraint fk_profiles_country_code foreign key (country_code) references shared.countries(code);
alter table users.preferences add constraint fk_preferences_account_id foreign key (account_id) references auth.accounts(id);
alter table users.follows add constraint fk_follows_follower_account_id foreign key (follower_account_id) references auth.accounts(id);
alter table users.follows add constraint fk_follows_followee_account_id foreign key (followee_account_id) references auth.accounts(id);
alter table users.blocks add constraint fk_blocks_blocker_account_id foreign key (blocker_account_id) references auth.accounts(id);
alter table users.blocks add constraint fk_blocks_blocked_account_id foreign key (blocked_account_id) references auth.accounts(id);
alter table users.account_roles add constraint fk_account_roles_account_id foreign key (account_id) references auth.accounts(id);
alter table users.account_roles add constraint fk_account_roles_role_id foreign key (role_id) references users.roles(id);
alter table users.devices add constraint fk_devices_account_id foreign key (account_id) references auth.accounts(id);
alter table users.voice_verification add constraint fk_voice_verification_account_id foreign key (account_id) references auth.accounts(id);

-- ---------- books ----------
alter table books.books add constraint fk_books_language_id foreign key (language_id) references shared.languages(code);
alter table books.books add constraint fk_books_cover_file_id foreign key (cover_file_id) references shared.files(id);
alter table books.authors add constraint fk_authors_photo_file_id foreign key (photo_file_id) references shared.files(id);
alter table books.authors add constraint fk_authors_linked_account_id foreign key (linked_account_id) references auth.accounts(id);
alter table books.book_authors add constraint fk_book_authors_book_id foreign key (book_id) references books.books(id);
alter table books.book_authors add constraint fk_book_authors_author_id foreign key (author_id) references books.authors(id);
alter table books.categories add constraint fk_book_categories_parent_id foreign key (parent_category_id) references books.categories(id);
alter table books.book_categories add constraint fk_book_categories_book_id foreign key (book_id) references books.books(id);
alter table books.book_categories add constraint fk_book_categories_category_id foreign key (category_id) references books.categories(id);
alter table books.chapters add constraint fk_chapters_book_id foreign key (book_id) references books.books(id) on delete restrict;
alter table books.book_files add constraint fk_book_files_book_id foreign key (book_id) references books.books(id);
alter table books.book_files add constraint fk_book_files_file_id foreign key (file_id) references shared.files(id);
alter table books.reading_progress add constraint fk_reading_progress_account_id foreign key (account_id) references auth.accounts(id);
alter table books.reading_progress add constraint fk_reading_progress_book_id foreign key (book_id) references books.books(id);
alter table books.bookmarks add constraint fk_bookmarks_account_id foreign key (account_id) references auth.accounts(id);
alter table books.bookmarks add constraint fk_bookmarks_book_id foreign key (book_id) references books.books(id);
alter table books.bookmarks add constraint fk_bookmarks_chapter_id foreign key (chapter_id) references books.chapters(id);
alter table books.highlights add constraint fk_highlights_account_id foreign key (account_id) references auth.accounts(id);
alter table books.highlights add constraint fk_highlights_book_id foreign key (book_id) references books.books(id);
alter table books.highlights add constraint fk_highlights_chapter_id foreign key (chapter_id) references books.chapters(id);
alter table books.notes add constraint fk_notes_account_id foreign key (account_id) references auth.accounts(id);
alter table books.notes add constraint fk_notes_book_id foreign key (book_id) references books.books(id);
alter table books.notes add constraint fk_notes_chapter_id foreign key (chapter_id) references books.chapters(id);
alter table books.reviews add constraint fk_reviews_account_id foreign key (account_id) references auth.accounts(id);
alter table books.reviews add constraint fk_reviews_book_id foreign key (book_id) references books.books(id);
alter table books.book_likes add constraint fk_book_likes_account_id foreign key (account_id) references auth.accounts(id);
alter table books.book_likes add constraint fk_book_likes_book_id foreign key (book_id) references books.books(id);

-- ---------- articles ----------
alter table articles.articles add constraint fk_articles_author_account_id foreign key (author_account_id) references auth.accounts(id) on delete restrict;
alter table articles.articles add constraint fk_articles_cover_file_id foreign key (cover_file_id) references shared.files(id);
alter table articles.articles add constraint fk_articles_language_id foreign key (language_id) references shared.languages(code);
alter table articles.categories add constraint fk_article_categories_parent_id foreign key (parent_category_id) references articles.categories(id);
alter table articles.article_tags add constraint fk_article_tags_article_id foreign key (article_id) references articles.articles(id);
alter table articles.article_tags add constraint fk_article_tags_tag_id foreign key (tag_id) references articles.tags(id);
alter table articles.comments add constraint fk_comments_article_id foreign key (article_id) references articles.articles(id);
alter table articles.comments add constraint fk_comments_account_id foreign key (account_id) references auth.accounts(id);
alter table articles.comments add constraint fk_comments_parent_comment_id foreign key (parent_comment_id) references articles.comments(id) on delete restrict;
alter table articles.likes add constraint fk_article_likes_account_id foreign key (account_id) references auth.accounts(id);
alter table articles.likes add constraint fk_article_likes_article_id foreign key (article_id) references articles.articles(id);
alter table articles.bookmarks add constraint fk_article_bookmarks_account_id foreign key (account_id) references auth.accounts(id);
alter table articles.bookmarks add constraint fk_article_bookmarks_article_id foreign key (article_id) references articles.articles(id);

-- ---------- podcasts ----------
alter table podcasts.shows add constraint fk_shows_cover_file_id foreign key (cover_file_id) references shared.files(id);
alter table podcasts.shows add constraint fk_shows_host_account_id foreign key (host_account_id) references auth.accounts(id) on delete restrict;
alter table podcasts.shows add constraint fk_shows_language_id foreign key (language_id) references shared.languages(code);
alter table podcasts.episodes add constraint fk_episodes_show_id foreign key (show_id) references podcasts.shows(id) on delete restrict;
alter table podcasts.episodes add constraint fk_episodes_audio_file_id foreign key (audio_file_id) references shared.files(id);
alter table podcasts.subscriptions add constraint fk_podcast_subscriptions_account_id foreign key (account_id) references auth.accounts(id);
alter table podcasts.subscriptions add constraint fk_podcast_subscriptions_show_id foreign key (show_id) references podcasts.shows(id);
alter table podcasts.play_progress add constraint fk_play_progress_account_id foreign key (account_id) references auth.accounts(id);
alter table podcasts.play_progress add constraint fk_play_progress_episode_id foreign key (episode_id) references podcasts.episodes(id);
alter table podcasts.comments add constraint fk_podcast_comments_episode_id foreign key (episode_id) references podcasts.episodes(id);
alter table podcasts.comments add constraint fk_podcast_comments_account_id foreign key (account_id) references auth.accounts(id);
alter table podcasts.comments add constraint fk_podcast_comments_parent_id foreign key (parent_comment_id) references podcasts.comments(id);

-- ---------- reading_rooms ----------
alter table reading_rooms.rooms add constraint fk_rooms_owner_account_id foreign key (owner_account_id) references auth.accounts(id);
alter table reading_rooms.rooms add constraint fk_rooms_book_id foreign key (book_id) references books.books(id);
alter table reading_rooms.rooms add constraint fk_rooms_article_id foreign key (article_id) references articles.articles(id);
alter table reading_rooms.members add constraint fk_members_room_id foreign key (room_id) references reading_rooms.rooms(id);
alter table reading_rooms.members add constraint fk_members_account_id foreign key (account_id) references auth.accounts(id);
alter table reading_rooms.messages add constraint fk_messages_room_id foreign key (room_id) references reading_rooms.rooms(id);
alter table reading_rooms.messages add constraint fk_messages_account_id foreign key (account_id) references auth.accounts(id);
alter table reading_rooms.sessions add constraint fk_room_sessions_room_id foreign key (room_id) references reading_rooms.rooms(id);
alter table reading_rooms.invitations add constraint fk_invitations_room_id foreign key (room_id) references reading_rooms.rooms(id);
alter table reading_rooms.invitations add constraint fk_invitations_inviter_account_id foreign key (inviter_account_id) references auth.accounts(id);
alter table reading_rooms.invitations add constraint fk_invitations_invitee_account_id foreign key (invitee_account_id) references auth.accounts(id);

-- ---------- ai ----------
alter table ai.conversations add constraint fk_conversations_account_id foreign key (account_id) references auth.accounts(id);
alter table ai.conversations add constraint fk_conversations_assistant_id foreign key (assistant_id) references ai.assistants(id);
alter table ai.messages add constraint fk_messages_conversation_id foreign key (conversation_id) references ai.conversations(id);
alter table ai.usage_logs add constraint fk_usage_logs_account_id foreign key (account_id) references auth.accounts(id);
alter table ai.usage_logs add constraint fk_usage_logs_conversation_id foreign key (conversation_id) references ai.conversations(id);
alter table ai.feedback add constraint fk_ai_feedback_message_id foreign key (message_id) references ai.messages(id);
alter table ai.feedback add constraint fk_ai_feedback_account_id foreign key (account_id) references auth.accounts(id);

-- ---------- forest / knowledge_forest / achievements / leaderboards ----------
alter table forest.trees add constraint fk_trees_account_id foreign key (account_id) references auth.accounts(id);
alter table forest.trees add constraint fk_trees_topic_node_id foreign key (topic_node_id) references forest.nodes(id);
alter table forest.nodes add constraint fk_nodes_parent_node_id foreign key (parent_node_id) references forest.nodes(id);
alter table forest.node_progress add constraint fk_node_progress_account_id foreign key (account_id) references auth.accounts(id);
alter table forest.node_progress add constraint fk_node_progress_node_id foreign key (node_id) references forest.nodes(id);
alter table knowledge_forest.ledger add constraint fk_ledger_account_id foreign key (account_id) references auth.accounts(id);
alter table knowledge_forest.account_totals add constraint fk_account_totals_account_id foreign key (account_id) references auth.accounts(id);
alter table achievements.account_achievements add constraint fk_account_achievements_account_id foreign key (account_id) references auth.accounts(id);
alter table achievements.account_achievements add constraint fk_account_achievements_achievement_id foreign key (achievement_id) references achievements.achievements(id);
alter table leaderboards.entries add constraint fk_entries_leaderboard_id foreign key (leaderboard_id) references leaderboards.leaderboards(id);
alter table leaderboards.entries add constraint fk_entries_account_id foreign key (account_id) references auth.accounts(id);

-- ---------- tournaments ----------
alter table tournaments.rounds add constraint fk_rounds_tournament_id foreign key (tournament_id) references tournaments.tournaments(id);
alter table tournaments.participants add constraint fk_participants_tournament_id foreign key (tournament_id) references tournaments.tournaments(id);
alter table tournaments.participants add constraint fk_participants_account_id foreign key (account_id) references auth.accounts(id);
alter table tournaments.matches add constraint fk_matches_round_id foreign key (round_id) references tournaments.rounds(id);
alter table tournaments.matches add constraint fk_matches_participant_a_id foreign key (participant_a_id) references tournaments.participants(id) on delete restrict;
alter table tournaments.matches add constraint fk_matches_participant_b_id foreign key (participant_b_id) references tournaments.participants(id) on delete restrict;
alter table tournaments.results add constraint fk_results_tournament_id foreign key (tournament_id) references tournaments.tournaments(id);
alter table tournaments.results add constraint fk_results_account_id foreign key (account_id) references auth.accounts(id);

-- ---------- notifications ----------
alter table notifications.notifications add constraint fk_notifications_account_id foreign key (account_id) references auth.accounts(id);
alter table notifications.delivery_logs add constraint fk_delivery_logs_notification_id foreign key (notification_id) references notifications.notifications(id);
alter table notifications.device_tokens add constraint fk_device_tokens_account_id foreign key (account_id) references auth.accounts(id);

-- ---------- payments ----------
alter table payments.customers add constraint fk_customers_account_id foreign key (account_id) references auth.accounts(id);
alter table payments.payment_methods add constraint fk_payment_methods_customer_id foreign key (customer_id) references payments.customers(id);
alter table payments.subscriptions add constraint fk_subscriptions_account_id foreign key (account_id) references auth.accounts(id);
alter table payments.subscriptions add constraint fk_subscriptions_plan_id foreign key (plan_id) references payments.plans(id) on delete restrict;
alter table payments.invoices add constraint fk_invoices_subscription_id foreign key (subscription_id) references payments.subscriptions(id);
alter table payments.transactions add constraint fk_transactions_invoice_id foreign key (invoice_id) references payments.invoices(id);
alter table payments.refunds add constraint fk_refunds_transaction_id foreign key (transaction_id) references payments.transactions(id);
alter table payments.promo_redemptions add constraint fk_promo_redemptions_promo_code_id foreign key (promo_code_id) references payments.promo_codes(id);
alter table payments.promo_redemptions add constraint fk_promo_redemptions_account_id foreign key (account_id) references auth.accounts(id);
alter table payments.promo_redemptions add constraint fk_promo_redemptions_subscription_id foreign key (subscription_id) references payments.subscriptions(id);
alter table payments.creator_payouts add constraint fk_creator_payouts_creator_account_id foreign key (creator_account_id) references auth.accounts(id);

-- ---------- search ----------
alter table search.saved_searches add constraint fk_saved_searches_account_id foreign key (account_id) references auth.accounts(id);
alter table search.synonyms add constraint fk_synonyms_language_id foreign key (language_id) references shared.languages(code);

-- ---------- admin ----------
alter table admin.role_permissions add constraint fk_role_permissions_role_id foreign key (role_id) references admin.roles(id);
alter table admin.role_permissions add constraint fk_role_permissions_permission_id foreign key (permission_id) references admin.permissions(id);
alter table admin.admin_account_roles add constraint fk_admin_account_roles_account_id foreign key (account_id) references auth.accounts(id);
alter table admin.admin_account_roles add constraint fk_admin_account_roles_role_id foreign key (role_id) references admin.roles(id);
alter table admin.moderation_queue add constraint fk_moderation_queue_reviewed_by foreign key (reviewed_by) references auth.accounts(id);
alter table admin.reports add constraint fk_reports_reporter_account_id foreign key (reporter_account_id) references auth.accounts(id);

-- ---------- ei ----------
alter table ei.metrics add constraint fk_ei_metrics_account_id foreign key (account_id) references auth.accounts(id) on delete restrict;
alter table ei.insights add constraint fk_ei_insights_account_id foreign key (account_id) references auth.accounts(id) on delete restrict;
alter table ei.reflections add constraint fk_ei_reflections_account_id foreign key (account_id) references auth.accounts(id) on delete restrict;
alter table ei.historical_snapshots add constraint fk_ei_snapshots_account_id foreign key (account_id) references auth.accounts(id);

-- ---------- content_creation ----------
alter table content_creation.creations add constraint fk_creations_account_id foreign key (account_id) references auth.accounts(id);
alter table content_creation.creations add constraint fk_creations_content_type_id foreign key (content_type_id) references content_creation.types(id) on delete restrict;
alter table content_creation.creations add constraint fk_creations_source_book_id foreign key (source_book_id) references books.books(id);
alter table content_creation.creations add constraint fk_creations_source_article_id foreign key (source_article_id) references articles.articles(id);
alter table content_creation.types add constraint fk_types_type_code foreign key (type_code) references content_creation.registry(type_code) on delete restrict;

-- ---------- voice_reading ----------
alter table voice_reading.recordings add constraint fk_recordings_creation_id foreign key (creation_id) references content_creation.creations(id) on delete restrict;
alter table voice_reading.recordings add constraint fk_recordings_account_id foreign key (account_id) references auth.accounts(id);
alter table voice_reading.recordings add constraint fk_recordings_audio_file_id foreign key (audio_file_id) references shared.files(id);
alter table voice_reading.processing_jobs add constraint fk_processing_jobs_recording_id foreign key (recording_id) references voice_reading.recordings(id) on delete cascade;
alter table voice_reading.waveforms add constraint fk_waveforms_recording_id foreign key (recording_id) references voice_reading.recordings(id) on delete cascade;
alter table voice_reading.sync_data add constraint fk_sync_data_recording_id foreign key (recording_id) references voice_reading.recordings(id) on delete cascade;

-- ---------- text_edit ----------
alter table text_edit.edits add constraint fk_edits_creation_id foreign key (creation_id) references content_creation.creations(id) on delete restrict;
alter table text_edit.edits add constraint fk_edits_account_id foreign key (account_id) references auth.accounts(id);
alter table text_edit.segments add constraint fk_segments_edit_id foreign key (edit_id) references text_edit.edits(id) on delete cascade;
alter table text_edit.effects add constraint fk_effects_segment_id foreign key (segment_id) references text_edit.segments(id) on delete cascade;

-- ---------- advertisement ----------
alter table advertisement.campaigns add constraint fk_campaigns_account_id foreign key (account_id) references auth.accounts(id);
alter table advertisement.impressions add constraint fk_impressions_campaign_id foreign key (campaign_id) references advertisement.campaigns(id) on delete restrict;
alter table advertisement.impressions add constraint fk_impressions_creation_id foreign key (creation_id) references content_creation.creations(id);
alter table advertisement.impressions add constraint fk_impressions_account_id foreign key (account_id) references auth.accounts(id);
alter table advertisement.placements add constraint fk_placements_campaign_id foreign key (campaign_id) references advertisement.campaigns(id) on delete cascade;

-- ---------- content_storage ----------
alter table content_storage.blobs add constraint fk_blobs_creation_id foreign key (creation_id) references content_creation.creations(id) on delete restrict;

-- ---------- creator_analytics ----------
alter table creator_analytics.daily_metrics add constraint fk_daily_metrics_creation_id foreign key (creation_id) references content_creation.creations(id) on delete restrict;
alter table creator_analytics.daily_metrics add constraint fk_daily_metrics_account_id foreign key (account_id) references auth.accounts(id);
alter table creator_analytics.creator_summaries add constraint fk_creator_summaries_account_id foreign key (account_id) references auth.accounts(id) on delete restrict;
alter table creator_analytics.engagement_events add constraint fk_engagement_events_creation_id foreign key (creation_id) references content_creation.creations(id);
alter table creator_analytics.engagement_events add constraint fk_engagement_events_account_id foreign key (account_id) references auth.accounts(id);

-- ---------- creator_achievements ----------
alter table creator_achievements.account_achievements add constraint fk_creator_acct_achv_account_id foreign key (account_id) references auth.accounts(id);
alter table creator_achievements.account_achievements add constraint fk_creator_acct_achv_achievement_id foreign key (achievement_id) references creator_achievements.achievements(id) on delete restrict;
alter table creator_achievements.progress add constraint fk_creator_progress_account_id foreign key (account_id) references auth.accounts(id);
alter table creator_achievements.progress add constraint fk_creator_progress_achievement_id foreign key (achievement_id) references creator_achievements.achievements(id) on delete restrict;

-- ---------- community_feed ----------
alter table community_feed.items add constraint fk_feed_items_creation_id foreign key (creation_id) references content_creation.creations(id) on delete restrict;
alter table community_feed.items add constraint fk_feed_items_account_id foreign key (account_id) references auth.accounts(id) on delete restrict;
alter table community_feed.subscriptions add constraint fk_feed_subscriptions_account_id foreign key (account_id) references auth.accounts(id);

-- ---------- synchronization_engine ----------
alter table synchronization_engine.sync_sessions add constraint fk_sync_sessions_account_id foreign key (account_id) references auth.accounts(id) on delete restrict;
alter table synchronization_engine.conflicts add constraint fk_conflicts_session_id foreign key (session_id) references synchronization_engine.sync_sessions(id) on delete cascade;
alter table synchronization_engine.conflicts add constraint fk_conflicts_creation_id foreign key (creation_id) references content_creation.creations(id);
alter table synchronization_engine.device_states add constraint fk_device_states_account_id foreign key (account_id) references auth.accounts(id) on delete restrict;

-- ---------- seasons ----------
alter table seasons.manifests add constraint fk_manifests_season_id foreign key (season_id) references seasons.seasons(id) on delete cascade;
alter table seasons.learning_continuity add constraint fk_learning_continuity_account_id foreign key (account_id) references auth.accounts(id);
alter table seasons.learning_continuity add constraint fk_learning_continuity_season_id foreign key (season_id) references seasons.seasons(id) on delete restrict;
alter table seasons.freeze_tokens add constraint fk_freeze_tokens_account_id foreign key (account_id) references auth.accounts(id);
alter table seasons.freeze_tokens add constraint fk_freeze_tokens_season_id foreign key (season_id) references seasons.seasons(id) on delete restrict;

-- ---------- publisher_applications ----------
alter table publisher_applications.applications add constraint fk_publisher_applications_account_id foreign key (account_id) references auth.accounts(id) on delete restrict;
alter table publisher_applications.applications add constraint fk_publisher_applications_reviewed_by foreign key (reviewed_by) references auth.accounts(id) on delete restrict;
-- =====================================================================
-- PASS 3 — UNIQUE / PARTIAL INDEXES, PLAIN INDEXES, GIN/FTS INDEXES
-- Naming: uq_<table>_<cols>, idx_<table>_<cols>, gin_<table>_<col>
-- =====================================================================

-- ---------- auth ----------
create unique index uq_accounts_email_active on auth.accounts (email) where deleted_at is null;
create unique index uq_accounts_phone_active on auth.accounts (phone) where deleted_at is null;
create index idx_accounts_status on auth.accounts (status);
create index idx_accounts_last_login_at on auth.accounts (last_login_at);

create index idx_sessions_account_id on auth.sessions (account_id);
create index idx_sessions_expires_at on auth.sessions (expires_at);
create unique index uq_sessions_refresh_token_hash on auth.sessions (refresh_token_hash);

create unique index uq_oauth_provider_user on auth.oauth_identities (provider, provider_user_id);
create index idx_oauth_account_id on auth.oauth_identities (account_id);

-- ---------- users ----------
create unique index uq_profiles_account_id on users.profiles (account_id);
create unique index uq_profiles_username_active on users.profiles (username) where deleted_at is null;
create index idx_profiles_username on users.profiles (username);
create index idx_profiles_country_code on users.profiles (country_code);
create index idx_profiles_username_trgm on users.profiles using gin (username gin_trgm_ops);

create unique index uq_preferences_account_id on users.preferences (account_id);

create unique index uq_follows_pair on users.follows (follower_account_id, followee_account_id);
create index idx_follows_followee on users.follows (followee_account_id);
create index idx_follows_follower on users.follows (follower_account_id);

create unique index uq_blocks_pair on users.blocks (blocker_account_id, blocked_account_id);

create unique index uq_devices_push_token on users.devices (push_token) where push_token is not null;

create unique index uq_voice_verification_account_id on users.voice_verification (account_id);

-- ---------- books ----------
alter table books.books add column search_vector tsvector
  generated always as (
    setweight(to_tsvector('simple', coalesce(title, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(subtitle, '')), 'B') ||
    setweight(to_tsvector('simple', coalesce(description, '')), 'C')
  ) stored;
create index gin_books_search_vector on books.books using gin (search_vector);

create unique index uq_books_slug_active on books.books (slug) where deleted_at is null;
create index idx_books_status on books.books (status);
create index idx_books_language_id on books.books (language_id);
create index idx_books_published_at on books.books (published_at);

create unique index uq_chapters_book_number on books.chapters (book_id, chapter_number);
create index idx_chapters_book_id on books.chapters (book_id);

create unique index uq_book_files_book_format on books.book_files (book_id, format);

create unique index uq_reading_progress_account_book on books.reading_progress (account_id, book_id);
create index idx_reading_progress_account_id on books.reading_progress (account_id);
create index idx_reading_progress_last_read_at on books.reading_progress (last_read_at);

create index idx_bookmarks_account_book on books.bookmarks (account_id, book_id);
create index idx_highlights_account_book on books.highlights (account_id, book_id);
create index idx_notes_account_book on books.notes (account_id, book_id);

create unique index uq_reviews_account_book on books.reviews (account_id, book_id);

-- ---------- articles ----------
alter table articles.articles add column search_vector tsvector
  generated always as (
    setweight(to_tsvector('simple', coalesce(title, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(excerpt, '')), 'B') ||
    setweight(to_tsvector('simple', coalesce(body, '')), 'C')
  ) stored;
create index gin_articles_search_vector on articles.articles using gin (search_vector);

create unique index uq_articles_slug_active on articles.articles (slug) where deleted_at is null;
create index idx_articles_author on articles.articles (author_account_id);
create index idx_articles_status on articles.articles (status);
create index idx_articles_published_at on articles.articles (published_at);

create unique index uq_tags_name on articles.tags (name);

create index idx_comments_article_id on articles.comments (article_id, created_at);
create index idx_comments_parent_comment_id on articles.comments (parent_comment_id);

-- ---------- podcasts ----------
create index idx_shows_host_account_id on podcasts.shows (host_account_id);
create index idx_shows_status on podcasts.shows (status);

create unique index uq_episodes_show_number on podcasts.episodes (show_id, episode_number);
create index idx_episodes_show_id on podcasts.episodes (show_id);
create index idx_episodes_publish_at on podcasts.episodes (publish_at);

create unique index uq_play_progress_account_episode on podcasts.play_progress (account_id, episode_id);

-- ---------- reading_rooms ----------
create index idx_rooms_owner on reading_rooms.rooms (owner_account_id);
create index idx_rooms_status on reading_rooms.rooms (status);
create index idx_rooms_book_id on reading_rooms.rooms (book_id);

create unique index uq_members_room_account on reading_rooms.members (room_id, account_id);

create index idx_messages_room_id_created_at on reading_rooms.messages (room_id, created_at);
-- =====================================================================
-- PASS 3 (continued) — remaining schemas
-- =====================================================================

-- ---------- ai ----------
create index idx_conversations_account_id on ai.conversations (account_id);
create index idx_conversations_last_message_at on ai.conversations (last_message_at);

create index idx_ai_messages_conversation_id_created_at on ai.messages (conversation_id, created_at);

create unique index uq_embeddings_source_model on ai.embeddings (source_type, source_id, model);
create index idx_embeddings_vector on ai.embeddings using hnsw (embedding vector_cosine_ops);

create unique index uq_generated_content_key on ai.generated_content (source_type, source_id, kind, target_language_id, source_version_hash);

-- ---------- forest / knowledge_forest / achievements / leaderboards ----------
create index idx_ledger_account_id_created_at on knowledge_forest.ledger (account_id, created_at);

create unique index uq_trees_account_topic on forest.trees (account_id, topic_node_id);

create unique index uq_node_progress_account_node on forest.node_progress (account_id, node_id);

create unique index uq_achievements_code on achievements.achievements (code);

create unique index uq_entries_leaderboard_account_period on leaderboards.entries (leaderboard_id, account_id, period_start);

-- ---------- tournaments ----------
create unique index uq_rounds_tournament_number on tournaments.rounds (tournament_id, round_number);
create unique index uq_participants_tournament_account on tournaments.participants (tournament_id, account_id);
create index idx_tournaments_status on tournaments.tournaments (status);
create index idx_tournaments_starts_at on tournaments.tournaments (starts_at);
create index idx_matches_round_id on tournaments.matches (round_id);
create unique index uq_results_tournament_account on tournaments.results (tournament_id, account_id);

-- ---------- notifications ----------
create unique index uq_notification_templates_code_channel_lang on notifications.templates (code, channel, language_id);
create index idx_notifications_account_unread_partial on notifications.notifications (account_id, created_at desc) where read_at is null;

-- ---------- payments ----------
create index idx_subscriptions_account_id on payments.subscriptions (account_id);
create index idx_subscriptions_status on payments.subscriptions (status);
create index idx_subscriptions_current_period_end on payments.subscriptions (current_period_end);
create unique index uq_subscriptions_one_active_per_account on payments.subscriptions (account_id) where status in ('trialing','active','past_due');

create index idx_creator_payouts_creator_id on payments.creator_payouts (creator_account_id);
create index idx_creator_payouts_status on payments.creator_payouts (status);
create index idx_creator_payouts_paid_at on payments.creator_payouts (paid_at);

-- ---------- admin ----------
create index idx_moderation_queue_status on admin.moderation_queue (status);

-- ---------- ei ----------
create index idx_ei_metrics_account_type_period on ei.metrics (account_id, metric_type, period_end desc);
create index idx_ei_insights_account_id_generated_at on ei.insights (account_id, generated_at desc);
create index idx_ei_snapshots_type_date_account on ei.historical_snapshots (snapshot_type, snapshot_date, account_id);

-- ---------- content_creation ----------
create index idx_creations_account_id on content_creation.creations (account_id);
create index idx_creations_status on content_creation.creations (status);
create index idx_creations_published_at on content_creation.creations (published_at);

-- ---------- voice_reading ----------
create index idx_recordings_creation_id on voice_reading.recordings (creation_id);
create index idx_recordings_account_id on voice_reading.recordings (account_id);
create index idx_processing_jobs_recording_id on voice_reading.processing_jobs (recording_id);

-- ---------- text_edit ----------
create index idx_edits_creation_id on text_edit.edits (creation_id);
create index idx_edits_account_id on text_edit.edits (account_id);
create index idx_effects_segment_id on text_edit.effects (segment_id);

-- ---------- advertisement ----------
create index idx_campaigns_account_id on advertisement.campaigns (account_id);
create index idx_campaigns_status on advertisement.campaigns (status);
create index idx_impressions_campaign_id on advertisement.impressions (campaign_id);
create index idx_impressions_creation_id on advertisement.impressions (creation_id);
create index idx_placements_campaign_id on advertisement.placements (campaign_id);

-- ---------- content_storage ----------
create index idx_blobs_creation_id on content_storage.blobs (creation_id);
create index idx_blobs_lifecycle_stage on content_storage.blobs (lifecycle_stage);

-- ---------- creator_analytics ----------
create index idx_daily_metrics_account_id_date on creator_analytics.daily_metrics (account_id, metric_date);
create index idx_engagement_events_creation_timestamp on creator_analytics.engagement_events (creation_id, event_timestamp desc);

-- ---------- community_feed ----------
create index idx_feed_items_feed_type_score on community_feed.items (feed_type, score desc) where score is not null;
create index idx_feed_items_published_at on community_feed.items (published_at desc);

-- ---------- synchronization_engine ----------
create index idx_sync_sessions_account_device on synchronization_engine.sync_sessions (account_id, device_id);
create index idx_conflicts_session_id on synchronization_engine.conflicts (session_id);

-- ---------- seasons ----------
create index idx_seasons_status on seasons.seasons (status);
create index idx_seasons_dates on seasons.seasons (start_date, end_date);
create index idx_manifests_season_id_ordering on seasons.manifests (season_id, ordering_index);
create index idx_freeze_tokens_account_season on seasons.freeze_tokens (account_id, season_id);

-- ---------- publisher_applications ----------
create unique index uq_publisher_applications_account_id on publisher_applications.applications (account_id) where deleted_at is null;
create index idx_publisher_applications_status on publisher_applications.applications (status);
create index idx_publisher_applications_submitted_at on publisher_applications.applications (submitted_at);

-- ---------- shared ----------
create unique index uq_files_bucket_object_key on shared.files (bucket, object_key);
create index idx_files_checksum on shared.files (checksum_sha256);
create index idx_files_uploaded_by on shared.files (uploaded_by);
create unique index uq_translations_entity_field_lang on shared.translations (entity_type, entity_id, field_name, language_id);
create index idx_translations_entity on shared.translations (entity_type, entity_id);
create index idx_audit_log_entity on shared.audit_log (entity_type, entity_id, created_at desc);
create index idx_outbox_events_status_available_at on shared.outbox_events (status, available_at);
create unique index uq_shared_feature_flags_key on shared.feature_flags (key);
-- =====================================================================
-- PASS 4 — updated_at MAINTENANCE TRIGGERS (Section 10)
-- Attached to every table that has an updated_at column.
-- =====================================================================

create trigger trg_set_updated_at_files before update on shared.files for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_languages before update on shared.languages for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_countries before update on shared.countries for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_currencies before update on shared.currencies for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_translations before update on shared.translations for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_outbox_events before update on shared.outbox_events for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_feature_flags before update on shared.feature_flags for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_accounts before update on auth.accounts for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_sessions before update on auth.sessions for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_oauth_identities before update on auth.oauth_identities for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_profiles before update on users.profiles for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_preferences before update on users.preferences for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_follows before update on users.follows for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_blocks before update on users.blocks for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_roles before update on users.roles for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_devices before update on users.devices for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_voice_verification before update on users.voice_verification for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_books before update on books.books for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_authors before update on books.authors for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_categories before update on books.categories for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_chapters before update on books.chapters for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_book_files before update on books.book_files for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_reading_progress before update on books.reading_progress for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_bookmarks before update on books.bookmarks for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_highlights before update on books.highlights for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_notes before update on books.notes for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_reviews before update on books.reviews for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_articles before update on articles.articles for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_categories before update on articles.categories for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_tags before update on articles.tags for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_comments before update on articles.comments for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_bookmarks before update on articles.bookmarks for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_shows before update on podcasts.shows for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_episodes before update on podcasts.episodes for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_subscriptions before update on podcasts.subscriptions for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_play_progress before update on podcasts.play_progress for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_comments before update on podcasts.comments for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_rooms before update on reading_rooms.rooms for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_members before update on reading_rooms.members for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_messages before update on reading_rooms.messages for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_sessions before update on reading_rooms.sessions for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_invitations before update on reading_rooms.invitations for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_assistants before update on ai.assistants for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_conversations before update on ai.conversations for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_messages before update on ai.messages for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_embeddings before update on ai.embeddings for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_generated_content before update on ai.generated_content for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_feedback before update on ai.feedback for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_account_totals before update on knowledge_forest.account_totals for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_nodes before update on forest.nodes for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_trees before update on forest.trees for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_node_progress before update on forest.node_progress for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_achievements before update on achievements.achievements for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_account_achievements before update on achievements.account_achievements for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_leaderboards before update on leaderboards.leaderboards for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_entries before update on leaderboards.entries for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_tournaments before update on tournaments.tournaments for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_rounds before update on tournaments.rounds for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_participants before update on tournaments.participants for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_matches before update on tournaments.matches for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_results before update on tournaments.results for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_templates before update on notifications.templates for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_notifications before update on notifications.notifications for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_preferences before update on notifications.preferences for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_device_tokens before update on notifications.device_tokens for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_customers before update on payments.customers for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_payment_methods before update on payments.payment_methods for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_plans before update on payments.plans for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_subscriptions before update on payments.subscriptions for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_invoices before update on payments.invoices for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_transactions before update on payments.transactions for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_refunds before update on payments.refunds for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_promo_codes before update on payments.promo_codes for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_creator_payouts before update on payments.creator_payouts for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_index_jobs before update on search.index_jobs for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_saved_searches before update on search.saved_searches for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_synonyms before update on search.synonyms for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_roles before update on admin.roles for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_permissions before update on admin.permissions for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_feature_flags before update on admin.feature_flags for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_system_settings before update on admin.system_settings for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_moderation_queue before update on admin.moderation_queue for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_reports before update on admin.reports for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_metrics before update on ei.metrics for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_kpis before update on ei.kpis for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_insights before update on ei.insights for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_reflections before update on ei.reflections for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_historical_snapshots before update on ei.historical_snapshots for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_registry before update on content_creation.registry for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_types before update on content_creation.types for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_creations before update on content_creation.creations for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_recordings before update on voice_reading.recordings for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_processing_jobs before update on voice_reading.processing_jobs for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_waveforms before update on voice_reading.waveforms for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_sync_data before update on voice_reading.sync_data for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_edits before update on text_edit.edits for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_segments before update on text_edit.segments for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_effects before update on text_edit.effects for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_campaigns before update on advertisement.campaigns for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_placements before update on advertisement.placements for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_blobs before update on content_storage.blobs for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_lifecycle_rules before update on content_storage.lifecycle_rules for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_daily_metrics before update on creator_analytics.daily_metrics for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_creator_summaries before update on creator_analytics.creator_summaries for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_achievements before update on creator_achievements.achievements for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_account_achievements before update on creator_achievements.account_achievements for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_progress before update on creator_achievements.progress for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_items before update on community_feed.items for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_subscriptions before update on community_feed.subscriptions for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_sync_sessions before update on synchronization_engine.sync_sessions for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_conflicts before update on synchronization_engine.conflicts for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_device_states before update on synchronization_engine.device_states for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_seasons before update on seasons.seasons for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_manifests before update on seasons.manifests for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_learning_continuity before update on seasons.learning_continuity for each row execute function shared.set_updated_at();
create trigger trg_set_updated_at_applications before update on publisher_applications.applications for each row execute function shared.set_updated_at();
