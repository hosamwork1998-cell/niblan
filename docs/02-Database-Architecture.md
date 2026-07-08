# NIBLAN Database Architecture Specification

**Document Type:** Enterprise Database Architecture Specification
**Status:** Approved for Implementation
**Classification:** Internal — Engineering Confidential

---

## 1. Document Control

| Field | Value |
|---|---|
| Document Title | NIBLAN Database Architecture Specification |
| Document Code | NIBLAN-DBA-SPEC-001 |
| Version | 1.1.0 |
| Owner | Chief Database Architect |
| Audience | Backend Engineering, Platform/SRE, Data Engineering, QA, Security |
| Primary Database Engine | PostgreSQL 16+ |
| Related Documents | NIBLAN-API-SPEC-001, NIBLAN-INFRA-SPEC-001, NIBLAN-SEC-SPEC-001 |
| Storage Location | `/docs/architecture/database/NIBLAN_DB_Spec.md` |
| Review Cycle | Quarterly, or on any breaking schema change |

This document is the **single source of truth** for the NIBLAN relational data model, its supporting cache and search systems, and all operational policies (migration, backup, scaling, security, retention) that govern the database tier. Any schema change in any module must be reflected here before it is merged.

---

## 2. Revision History

| Version | Date | Author | Summary of Changes |
|---|---|---|---|
| 0.1.0 | 2026-01-12 | DB Architecture WG | Initial draft — module boundaries proposed |
| 0.5.0 | 2026-03-04 | DB Architecture WG | Added Authentication, Users, Books schemas |
| 0.8.0 | 2026-05-02 | DB Architecture WG | Added AI, Knowledge Forest, Tournament, Payments schemas |
| 1.0.0 | 2026-06-28 | Chief Database Architect | Full specification ratified for engineering implementation |
| 1.0.2 | 2026-07-07 | Principal Architect | Remediation pass: Added Content Creation, Seasons, and Publisher Application schemas; relocated ei.* under its own section; added reading_room knowledge_score_source_type enum value and svc_articles/svc_podcasts DB roles; resolved email-encryption ADR-CANDIDATE-AUTH-03. |
| 1.1.0 | 2026-07-08 | Principal Architect | Phase 3 remediation: Added users.voice_verification, reading_rooms.rooms.article_id FK, payments.creator_payouts; updated monetization schema; rebranded streak titles; added Reading Rooms notification events; documented verified_author role and voice-verification gating. |

---

## 3. Approval Matrix

| Role | Name / Title | Approval Scope | Status |
|---|---|---|---|
| Chief Database Architect | (Document Owner) | Full document | Approved |
| VP Engineering | — | Architectural direction | Pending sign-off |
| Head of Security | — | Sections 71–81 (Security, Privacy) | Pending sign-off |
| Head of SRE / Platform | — | Sections 59–70 (Resilience, Scaling) | Pending sign-off |
| Data Protection Officer | — | Section 86 (GDPR / Privacy) | Pending sign-off |
| Engineering Leads (per module) | Auth, Users, Content, AI, Commerce, Platform | Respective module sections (19–31) | Pending sign-off |

> **Process note:** No module schema may be implemented in production until the corresponding row in this matrix is marked *Approved*. Changes after approval require a new minor version and a changelog entry in Section 2.

---

## 4. Table of Contents

1. Document Control
2. Revision History
3. Approval Matrix
4. Table of Contents
5. Database Vision
6. Database Principles
7. Database Standards
8. Naming Conventions
9. UUID Strategy
10. Timestamp Strategy
11. Audit Strategy
12. Soft Delete Strategy
13. Multi-language Support
14. Timezone Strategy
15. Data Types Standards
16. Database Modular Design
17. Module Boundaries
18. Shared Tables
19. Authentication Module
20. Users Module
21. Books Module
22. Articles Module
23. Podcast Module
24. Reading Rooms Module
25. AI Module
26. Knowledge Forest Module (incl. Knowledge Score, Achievements, Leaderboards)
27. Tournament Module
28. Notification Module
29. Payments Module
30. Search Module
31. Administration Module
32. Educational Intelligence Module
33. Content Creation Module
34. Voice Reading Module
35. Text Edit Module
36. Advertisement Module
37. Content Storage Module
38. Creator Analytics Module
39. Creator Achievements Module
40. Community Feed Module
41. Synchronization Engine Module
42. Seasons Module
43. Publisher Application Module
44. Relationships (Cross-Module Overview)
45. Foreign Keys
46. Constraints
47. Unique Constraints
48. Check Constraints
49. Default Values
50. Composite Keys
51. Composite Indexes
52. Index Strategy
53. Full Text Search Strategy
54. Partitioning Strategy
55. Archiving Strategy
56. Database Versioning
57. Migration Strategy
58. Seed Strategy
59. Backup Strategy
60. Disaster Recovery
61. Read Replica Strategy
62. Scaling Strategy
63. Caching Strategy
64. Transactions
65. Isolation Levels
66. Concurrency Control
67. Locking Strategy
68. Optimistic Locking
69. Pessimistic Locking
70. Row Level Security
71. Encryption
72. Data Classification
73. Retention Policy
74. GDPR / Privacy Considerations
75. Performance Targets
76. Capacity Planning
77. Monitoring
78. Database Metrics
79. Logging
80. Database Security
81. Threat Model
82. Testing Strategy
83. Development Workflow
84. Engineering Principles
85. Future Database Evolution
86. Review Checklist
87. Appendix (ERDs, Flow Diagrams, Query Library, JSONB Schemas, Go Package Mapping)

---

## 5. Database Vision

NIBLAN is an AI-powered global knowledge platform combining long-form reading (Books, Articles), audio (Podcasts), live collaborative spaces (Reading Rooms), conversational AI tutoring, and knowledge-based learning (Knowledge Forest, Knowledge Score, Achievements, Tournaments), wrapped in commerce (Payments) and discovery (Search) capabilities.

The database tier exists to serve three non-negotiable outcomes:

1. **Correctness** — knowledge content, progress, and financial records must never be ambiguous, lost, or duplicated.
2. **Global scale** — the schema must support tens of millions of accounts, multi-region read traffic, and multilingual content from day one, not as a retrofit.
3. **Engineering velocity** — module boundaries must let independent teams ship migrations without cross-team coordination overhead, while a shared core (identity, audit, files, i18n) prevents duplication.

The architecture favors **PostgreSQL as the system of record**, **Redis as an ephemeral acceleration layer**, **OpenSearch as a derived, rebuildable read model**, and **Object Storage as the canonical store for binary assets** (book files, audio, images). No business-critical fact lives *only* in Redis or OpenSearch.

---

## 6. Database Principles

| # | Principle | Implication |
|---|---|---|
| P1 | PostgreSQL is the system of record | Redis/OpenSearch are caches/indexes, always rebuildable from Postgres |
| P2 | Every table is owned by exactly one module | Cross-module access goes through a documented FK or an API, never a silent join across schema boundaries in application code |
| P3 | Soft delete by default, hard delete by exception | See Section 12 |
| P4 | UUIDv7 primary keys everywhere | See Section 9 |
| P5 | Every table is audit-columned | See Section 11 |
| P6 | No business logic in triggers except invariants that cannot be trusted to the application | e.g., `updated_at` maintenance, `knowledge_forest.ledger` immutability |
| P7 | Schema-per-module using PostgreSQL schemas | `auth.*`, `users.*`, `books.*`, etc. — never a single flat `public` schema |
| P8 | Additive migrations preferred over destructive ones | Old columns are deprecated, not dropped, for at least one release cycle |
| P9 | JSONB is for variable/extensible attributes only | Never for data that needs relational integrity, FKs, or is frequently filtered/joined |
| P10 | Money is always integer minor units + ISO currency code | Never floating point |
| P11 | All timestamps are `timestamptz`, stored in UTC | See Section 10 |
| P12 | Every write path that emits a domain event uses the Outbox Pattern | See Section 16.3 |

---

## 7. Database Standards

NIBLAN uses a small set of mandatory standards instead of ad-hoc per-team decisions. These standards are enforced via CI schema linting (see Section 82) and PR review (Section 83).

### 7.1 PostgreSQL Version & Extensions

| Extension | Purpose | Used By |
|---|---|---|
| `pgcrypto` | UUID generation fallback, hashing | All modules |
| `uuid-ossp` | Legacy UUID functions (transition only) | Auth (legacy rows) |
| `pg_uuidv7` (or equivalent UDF, see 9.2) | UUIDv7 generation | All modules |
| `citext` | Case-insensitive text (emails, usernames) | Auth, Users |
| `pg_trgm` | Trigram fuzzy search, `ILIKE` acceleration | Books, Articles, Search |
| `btree_gin` / `btree_gist` | Composite GIN/GiST indexes mixing scalars + JSONB | Books, AI |
| `vector` (pgvector) | Embedding storage for AI semantic search | AI Module |
| `pg_partman` | Partition management automation | Notifications, AI usage logs, Audit logs |
| `pg_stat_statements` | Query performance monitoring | All (ops) |
| `hstore` | Legacy key-value (deprecated, no new usage) | — |

### 7.2 General Standards Summary

| Area | Standard |
|---|---|
| Table names | `snake_case`, plural, schema-qualified (`books.books`) |
| Column names | `snake_case`, singular |
| Foreign keys | `<referenced_singular>_id` (e.g., `account_id`) |
| Indexes | `idx_<table>_<columns>` |
| Constraints | `<type>_<table>_<columns>` (`fk_`, `uq_`, `chk_`) |
| Enums | PostgreSQL native `ENUM` type per domain, named `<domain>_status`, `<domain>_type` |
| JSONB | Documented schema in this spec + JSON Schema validation in application layer |
| UUID | UUIDv7, generated application-side or via DB function, never client-supplied for PKs |
| Migration files | `V<timestamp>__<module>__<description>.sql` |
| Schemas | One PostgreSQL schema per module (`auth`, `users`, `books`, `articles`, `podcasts`, `reading_rooms`, `ai`, `forest`, `knowledge_forest`, `achievements`, `leaderboards`, `tournaments`, `notifications`, `payments`, `search`, `admin`, `shared`, `ei`, `content_creation`, `voice_reading`, `text_edit`, `advertisement`, `content_storage`, `creator_analytics`, `creator_achievements`, `community_feed`, `synchronization_engine`, `seasons`, `publisher_applications`) |

Full detail for each row above is expanded in Sections 8–9 and 44–45.

---

## 8. Naming Conventions

### 8.1 Tables
- Plural, `snake_case`, no schema prefix repeated in the name (`books.books`, not `books.book_books`).
- Join tables: `<table_a>_<table_b>` in alphabetical/logical order, e.g. `books.book_authors`, `books.book_categories`.
- History/log tables: suffix `_log` (e.g., `auth.login_audit_log`).

### 8.2 Columns
- Primary key always `id`.
- Foreign keys: `<referenced_entity_singular>_id`, e.g. `book_id`, `account_id`, `assistant_id`.
- Booleans: prefixed `is_`, `has_`, or `can_` (e.g., `is_active`, `has_mfa_enabled`).
- Timestamps: suffixed `_at` (`created_at`, `published_at`, `expires_at`). Durations/counters use no suffix (`duration_seconds`, `retry_count`).
- Money columns: `<name>_amount` (integer, minor units) + `<name>_currency` (ISO 4217, char(3)).

### 8.3 Indexes & Constraints

| Type | Pattern | Example |
|---|---|---|
| Primary key | `pk_<table>` | `pk_books` |
| Foreign key | `fk_<table>_<column>` | `fk_chapters_book_id` |
| Unique | `uq_<table>_<column(s)>` | `uq_accounts_email` |
| Check | `chk_<table>_<rule>` | `chk_invoices_amount_positive` |
| Index | `idx_<table>_<column(s)>` | `idx_articles_published_at` |
| Partial index | `idx_<table>_<column>_partial` | `idx_notifications_unread_partial` |
| GIN index | `gin_<table>_<column>` | `gin_books_search_vector` |

### 8.4 Enum Naming
Format: `<module>_<entity>_<attribute>`, e.g. `payments_subscription_status`, `tournaments_match_status`. All enums are defined centrally in Section 87 (Appendix C) and referenced by name throughout this document.

### 8.5 Migration File Naming
See Section 57. Format: `V{epoch_ms}__{module}__{verb}_{object}.sql`, e.g. `V1751064000000__payments__create_subscriptions_table.sql`.

---

## 9. UUID Strategy

### 9.1 Decision: UUIDv7 for all primary keys

NIBLAN uses **UUIDv7** (RFC 9562) for every primary key in every table, with three exceptions: pure lookup/enum-like reference tables with a small, stable cardinality (e.g., `shared.languages`, `shared.currencies`) which use a short natural key (`char(2)`/`char(3)` code) as PK instead.

**Why UUIDv7 over UUIDv4:** UUIDv4 is fully random, which causes B-tree index write amplification and poor page locality at scale (a known issue once `accounts` or `knowledge_forest.ledger` cross tens of millions of rows). UUIDv7 embeds a 48-bit millisecond timestamp prefix, so values are monotonically increasing, giving B-tree insert locality close to a `bigserial` while retaining the distributed-generation and non-guessability properties of UUIDs.

**Why UUID over `bigserial`:** Multi-region write paths (planned for Phase 2 of Section 86), client-side optimistic ID generation (e.g., AI conversation IDs generated in the mobile app before the network round-trip), and the desire to never leak row-count information through sequential integer IDs.

### 9.2 Generation Mechanics

```sql
-- Helper function: generate a UUIDv7 value (PostgreSQL 16, no native uuidv7() yet)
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
```

Every table's `id` column default is `shared.uuid_generate_v7()`. Application code (Go services) MAY also generate UUIDv7 client-side using `github.com/google/uuid` (v1.6+, which supports `NewV7()`) for offline-first flows (mobile drafting), in which case the server validates the embedded timestamp is within a reasonable clock-skew window (±5 minutes) before accepting the insert.

### 9.3 Rules

- UUIDs are never reused, never recycled, never derived from PII (no email-hash UUIDs).
- UUIDs are opaque to clients — no client should parse the embedded timestamp for business logic; use `created_at` instead.
- Foreign key columns are always typed `uuid` and indexed (Section 45).

---

## 10. Timestamp Strategy

- All timestamp columns use `timestamptz`, never bare `timestamp`. The database session timezone is always `UTC`; conversion to user-local time is a presentation-layer concern (Section 14).
- Standard audit timestamps (`created_at`, `updated_at`) are `not null default now()`.
- `updated_at` is maintained by a single shared trigger function (`shared.set_updated_at()`) attached to every mutable table — application code never sets it manually.
- Soft-delete timestamp is `deleted_at timestamptz null` (Section 12).
- Domain-specific timestamps (`published_at`, `starts_at`, `expires_at`) are nullable where the event hasn't happened yet, and always paired with a status enum rather than relying on null-checks alone for state logic.

```sql
create or replace function shared.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- Attached per-table, e.g.:
create trigger trg_set_updated_at
before update on books.books
for each row execute function shared.set_updated_at();
```

---

## 11. Audit Strategy

### 11.1 Standard Audit Columns (mandatory on every table unless explicitly noted)

| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `created_at` | timestamptz | No | `now()` | Immutable after insert |
| `updated_at` | timestamptz | No | `now()` | Maintained by trigger |
| `created_by` | uuid | Yes | null | FK to `auth.accounts.id`; null for system/seed-generated rows |
| `updated_by` | uuid | Yes | null | FK to `auth.accounts.id`; null for system-triggered updates |
| `deleted_at` | timestamptz | Yes | null | Soft delete marker (Section 12); omitted only on tables explicitly marked "hard-delete only" |

> **Convention used throughout this document:** every table's data dictionary below lists only its **entity-specific** columns. Unless a table is explicitly marked "Audit: non-standard," assume the five columns above are present and do not need to be re-declared.

### 11.2 Field-Level Audit Log

Beyond `updated_by`/`updated_at`, sensitive entities (accounts, payments, admin actions, content moderation) write a **before/after diff** into `shared.audit_log` (Section 18) on every mutation, via application-layer interceptor — not a database trigger, because triggers cannot cleanly capture the *acting user's* request context (IP, user agent, request ID) which the application layer has and the database does not.

### 11.3 What Is NOT Audited at Field Level
High-frequency, low-sensitivity counters (view counts, Knowledge Score ledger entries already immutable, read-progress position updates) are excluded from `shared.audit_log` to avoid write amplification; they are append-only or rate-limited at the application layer instead.


---

## 12. Soft Delete Strategy

### 12.1 Default Behavior
Every table (except those explicitly marked "hard-delete only" — see 12.4) implements soft delete via `deleted_at timestamptz null`. A row with `deleted_at is null` is **active**; any other value marks it **deleted** at that instant.

- All application queries go through a repository layer that **automatically appends** `where deleted_at is null` unless explicitly querying "including deleted" (admin/recovery tooling only).
- A **partial unique index** is used wherever uniqueness must hold only among active rows:
  ```sql
  create unique index uq_accounts_email_active
    on auth.accounts (email)
    where deleted_at is null;
  ```
  This allows a deleted account to free up its email for re-registration while preserving historical uniqueness at time of deletion.
- Soft-deleted rows are excluded from all foreign-key cascading logic; deleting a parent soft-deletes children via application-orchestrated cascade (Section 45.3), not a database `ON DELETE CASCADE`, because the latter would hard-delete.

### 12.2 Restoration
Setting `deleted_at = null` restores a row. Restoration is permitted only within the table's retention window (Section 85) and only via an admin action that is itself audit-logged.

### 12.3 Cascading Soft Delete Rules
A small number of cascades are encoded as triggers because the application cannot be trusted to remember them in every code path (e.g., deleting an account must soft-delete its sessions immediately for security reasons):

| Parent Soft-Deleted | Cascades To (immediate trigger) |
|---|---|
| `auth.accounts` | `auth.sessions` (force-revoked), `auth.oauth_identities` |
| `books.books` | none (chapters remain queryable for users mid-read; hidden from discovery only) |
| `reading_rooms.rooms` | `reading_rooms.members` (status → `removed`), open `reading_rooms.sessions` (status → `cancelled`) |
| `tournaments.tournaments` | in-progress `tournaments.matches` (status → `cancelled`) |

All other cascades are handled by the application service layer, which is the system of record for *business* cascade ordering (e.g., refunding a subscription before soft-deleting it).

### 12.4 Hard-Delete-Only Tables
A small set of tables never carry `deleted_at` and are deleted physically, because retaining "soft-deleted" rows would itself be a compliance or security risk:

- `auth.password_reset_tokens`, `auth.email_verification_tokens`, `auth.mfa_recovery_codes` — single-use secrets; hard-deleted on use or expiry sweep.
- `auth.sessions` — revoked sessions are hard-deleted by a nightly job after 90 days (Section 85).
- `notifications.device_tokens` — stale tokens hard-deleted on push-provider "invalid token" callback.

---

## 13. Multi-language Support

### 13.1 Strategy
NIBLAN supports a **hybrid translation model**:

1. **Structural/reference data** (categories, achievement names, UI-adjacent labels, enum display labels) uses the polymorphic `shared.translations` table.
2. **User-generated long-form content** (book chapters, article bodies) is **not** auto-translated at the schema level — each language edition of a book/article is a **distinct row** linked via a `translation_group_id`, because long-form content translation is an editorial workflow, not a string-swap.
3. **AI-generated translations** (on-demand article/book summaries) are cached as derived rows in `ai.generated_content` (Section 25), keyed by `(source_id, target_language_id)`, with a TTL-based or version-based invalidation tied to the source's `updated_at`.

### 13.2 `shared.translations` (polymorphic)

| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `entity_type` | text | No | — | e.g. `'achievement'`, `'category'`, `'notification_template'` |
| `entity_id` | uuid | No | — | Polymorphic reference, no FK constraint (cross-schema) |
| `field_name` | text | No | — | e.g. `'name'`, `'description'` |
| `language_id` | char(2) | No | — | FK → `shared.languages.code` |
| `value` | text | No | — | Translated string |

- **Unique:** `uq_translations_entity_field_lang` on `(entity_type, entity_id, field_name, language_id)`.
- **Index:** `idx_translations_entity` on `(entity_type, entity_id)`.
- Because `entity_id` cannot carry a real FK across schemas, **referential integrity is enforced at the application layer** plus a nightly orphan-sweep job (reports >0 orphans to monitoring, Section 78).

### 13.3 Language-bearing content tables
Tables like `books.books`, `articles.articles`, `podcasts.shows` carry a direct `language_id` column (not polymorphic) since each row IS a single-language artifact, plus an optional `translation_group_id uuid null` that links all language variants of the same conceptual work together.

---

## 14. Timezone Strategy

- **Storage:** always UTC, always `timestamptz` (Section 10). PostgreSQL itself never stores a timezone *with* the value — `timestamptz` is a UTC instant; conversion happens on read.
- **User timezone:** stored as an IANA tz name (`users.profiles.timezone`, e.g. `"Africa/Cairo"`), not a fixed UTC offset, so DST transitions resolve correctly over time.
- **Scheduling features** (Reading Room sessions, Tournament rounds, Notification quiet-hours) store the scheduled instant in UTC **plus** the IANA timezone the schedule was authored in, so that "every Tuesday 8pm Cairo time" survives DST changes — the application recomputes the UTC instant per-occurrence rather than storing a single static UTC value for recurring events.
- **Display formatting** is entirely a frontend/API-response concern; the database never formats dates as strings.

---

## 15. Data Types Standards

| Domain | Standard Type | Notes |
|---|---|---|
| Identifiers | `uuid` | Section 9 |
| Short codes / enums | native PostgreSQL `enum` | Never plain `varchar` with app-side validation only |
| Money | `bigint` (minor units) + `char(3)` currency | Never `numeric`/`float` for currency math in application code; `numeric(19,4)` permitted only for internal ledger reconciliation views |
| Percentages / ratios | `numeric(5,2)` | e.g. reading progress percent |
| Free text, short | `varchar(n)` with explicit, documented `n` | No unbounded `varchar` without a CHECK length cap |
| Free text, long | `text` | Body content, descriptions |
| Case-insensitive unique text | `citext` | Emails, usernames, slugs |
| Flexible/extensible attributes | `jsonb` | Never for filterable relational data (Principle P9) |
| Vectors (AI embeddings) | `vector(n)` (pgvector) | `n` = 1536 for `text-embedding-3-large`-class models; documented per use in Section 25 |
| Booleans | `boolean` | Always `not null default <x>`, never nullable tri-state booleans — use an enum instead if a third state is needed |
| Counts | `integer` or `bigint` | `bigint` for any counter that can plausibly exceed 2.1B over the table's lifetime (e.g. global `articles.view_count` aggregates) |
| Durations | `integer` seconds, suffix `_seconds` | Never `interval` for durations that need simple arithmetic in the app layer |
| Geographic | `char(2)` ISO 3166-1 alpha-2 | Country codes; no PostGIS in v1 (deferred, Section 85) |

### 15.1 Native Enum Catalog
All enums are declared as PostgreSQL `CREATE TYPE ... AS ENUM`. The full catalog (40+ enums across modules) is listed in **Appendix C (Section 87.3)**; each module section below references the relevant enums inline.

---

## 16. Database Modular Design

### 16.1 Schema-per-Module
NIBLAN uses one PostgreSQL **schema** per bounded context. This is enforced at the connection-pool/role level: each backend service connects with a Postgres role that has `USAGE`+`CREATE` only on its own schema(s) and `SELECT`-only (or no access at all) on others, mirroring Section 82 (Row Level Security) and Section 80 (least privilege).

| Schema | Owning Service (Go module) | Notes |
|---|---|---|
| `shared` | `pkg/shared` | Cross-cutting: files, translations, audit log, outbox, reference data |
| `auth` | `services/auth` | Credentials, sessions, MFA |
| `users` | `services/users` | Profiles, social graph, preferences |
| `books` | `services/books` | Catalog, reading progress, annotations |
| `articles` | `services/articles` | Editorial content |
| `podcasts` | `services/podcasts` | Audio shows/episodes |
| `reading_rooms` | `services/reading_rooms` | Live collaborative spaces |
| `ai` | `services/ai` | Assistants, conversations, embeddings |
| `forest` | `services/forest` | Knowledge Forest map/nodes |
| `knowledge_forest` | `services/forest` | Knowledge Score ledger (co-owned with forest) |
| `achievements` | `services/forest` | Co-owned with forest |
| `leaderboards` | `services/forest` | Co-owned with forest |
| `tournaments` | `services/tournaments` | Competitive events |
| `notifications` | `services/notifications` | Multi-channel delivery |
| `payments` | `services/payments` | Billing, subscriptions |
| `search` | `services/search` | Index orchestration (not the search engine itself) |
| `admin` | `services/admin` | RBAC, moderation, settings |

### 16.2 Repository & Go Package Mapping

NIBLAN backend services are written in Go. Each schema maps 1:1 to a Go repository package implementing a narrow interface; handlers never embed raw SQL outside the repository layer.

```
services/books/
  internal/
    repository/
      book_repository.go          -> books.books, books.book_authors, books.book_categories
      chapter_repository.go       -> books.chapters
      reading_progress_repository.go -> books.reading_progress
      annotation_repository.go    -> books.bookmarks, books.highlights, books.notes
    domain/
      book.go, chapter.go, ...
    service/
      book_service.go
```

Convention: `<module>_repository.go` per table-cluster, never one repository per individual table when several tables form one aggregate (e.g., a "Book" aggregate owns `chapters`, `book_authors`, `book_categories` through the `BookRepository`, while `reading_progress` — a *different* aggregate keyed by `(account_id, book_id)` — gets its own repository).

### 16.3 The Outbox Pattern

Any write that must reliably trigger a downstream side-effect (push notification, search re-index, Knowledge Score award, email) writes its domain event into `shared.outbox_events` **in the same transaction** as the business write. A separate relay process (`services/outbox-relay`) polls (`SELECT ... FOR UPDATE SKIP LOCKED`) and publishes to the message broker, then marks the row processed. This guarantees at-least-once delivery without distributed transactions across Postgres and the broker.

`shared.outbox_events` columns: `id`, `aggregate_type`, `aggregate_id`, `event_type`, `payload jsonb`, `status` (`pending`/`processing`/`published`/`failed`), `attempts`, `available_at`, `published_at`, standard audit columns. Indexed on `(status, available_at)` for the relay's polling query; partitioned monthly (Section 54) since it is a high-write, short-retention table (Section 85: 14-day retention after `published_at`).

---

## 17. Module Boundaries

| Module | Owns Data About | Must NOT Own |
|---|---|---|
| Authentication | Credentials, sessions, MFA, OAuth identities | Anything about *who the person is* (display name, bio) — that's Users |
| Users | Profile, social graph, preferences | Login credentials |
| Books / Articles / Podcasts | Content + per-account interaction with that content (progress, bookmarks, likes) | Cross-content discovery ranking (that's Search), payment entitlement (that's Payments) |
| Reading Rooms | Live session state, membership, room chat | Long-term chat history analytics (exported to a data warehouse, out of scope here) |
| AI | Assistant config, conversation transcripts, embeddings, usage/cost | Business rules about *which* features are AI-gated (that's Payments/entitlements) |
| Knowledge Forest / Achievements / Leaderboards | Gamification state derived from activity across all content modules | The source activity itself (read via outbox events, not direct cross-schema joins) |
| Tournaments | Competitive structure, brackets, results | Knowledge Score awarding mechanics (delegates to `knowledge_forest` via outbox event) |
| Notifications | Delivery state, templates, preferences | The *business reason* a notification fires (producer modules publish outbox events; Notifications only consumes) |
| Payments | Billing, entitlements, transactions | Tax/accounting ledger of record (synced to external accounting system, out of scope) |
| Search | Index job orchestration & query analytics | The source-of-truth content (always Postgres; OpenSearch is rebuildable) |
| Administration | RBAC, moderation queue, feature flags, system settings | Per-module business data (admin tools *read* other schemas via scoped views, Section 82) |

Cross-module reads happen through three sanctioned mechanisms only: (a) the Outbox Pattern for eventual consistency, (b) a documented foreign key when the relationship is core and synchronous (e.g., almost every table has `account_id → auth.accounts.id`), or (c) a read-only database view exposed specifically for Admin/Reporting (Section 82.3). Ad-hoc cross-schema joins inside a module's own business queries are a code-review blocker.

---

## 18. Shared Tables

These tables live in the `shared` schema and may be referenced (read-only, via FK) by any module.

### 18.1 `shared.accounts_ref` 
> Not a real table — `auth.accounts` itself is the de facto shared identity table referenced by every module via `account_id`. Documented fully in Section 19.

### 18.2 `shared.files`
*Purpose:* Canonical metadata for every binary object in Object Storage (covers, avatars, book files, audio, attachments).

| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `bucket` | varchar(63) | No | — | Object storage bucket name |
| `object_key` | text | No | — | Full key/path within bucket |
| `mime_type` | varchar(127) | No | — | e.g. `image/webp`, `application/epub+zip` |
| `size_bytes` | bigint | No | — | |
| `checksum_sha256` | char(64) | No | — | Integrity + dedup |
| `uploaded_by` | uuid | Yes | null | FK → `auth.accounts.id` |
| `status` | `shared_file_status` enum | No | `'pending'` | `pending`, `ready`, `quarantined`, `failed` |
| `virus_scan_result` | varchar(32) | Yes | null | Populated post-upload async scan |

- **Unique:** `uq_files_bucket_object_key` on `(bucket, object_key)`.
- **Index:** `idx_files_checksum` on `checksum_sha256` (dedup lookups), `idx_files_uploaded_by`.
- Referenced by every module needing binary assets (`book.cover_file_id`, `profiles.avatar_file_id`, etc.) — always nullable FK, `ON DELETE SET NULL` semantics handled at app layer (a missing cover shows a placeholder, never blocks the parent row).

### 18.3 `shared.languages`
| Column | Type | Nullable | Default |
|---|---|---|---|
| `code` (PK) | char(2) | No | — |
| `name_en` | varchar(64) | No | — |
| `native_name` | varchar(64) | No | — |
| `is_rtl` | boolean | No | `false` |
| `is_active` | boolean | No | `true` |

### 18.4 `shared.countries` / `shared.currencies`
Standard ISO reference tables (`char(2)`/`char(3)` PKs respectively), seeded once (Section 82), effectively immutable.

### 18.5 `shared.translations`
Documented in Section 13.2.

### 18.6 `shared.audit_log`
*Purpose:* Field-level before/after diff log for sensitive mutations (Section 11.2).

| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `actor_account_id` | uuid | Yes | null |
| `entity_type` | text | No | — |
| `entity_id` | uuid | No | — |
| `action` | varchar(32) | No | — (`create`/`update`/`delete`/`restore`) |
| `before_state` | jsonb | Yes | null |
| `after_state` | jsonb | Yes | null |
| `request_id` | uuid | Yes | null |
| `ip_address` | inet | Yes | null |
| `created_at` | timestamptz | No | `now()` |

- Partitioned monthly by `created_at` (Section 54). No `updated_at`/`deleted_at` — this table is append-only and immutable.
- **Index:** `idx_audit_log_entity` on `(entity_type, entity_id, created_at desc)`.

### 18.7 `shared.outbox_events`
Documented in Section 16.3.

### 18.8 `shared.feature_flags` (also surfaced in Admin, Section 31)
Lives physically in `shared` because non-admin services read it directly and frequently (cached in Redis with a short TTL); ownership/write-access remains Admin's.

---

## 19. Authentication Module

### 19.1 Purpose
Owns the credential lifecycle for every account: password/OAuth login, sessions, MFA, and login security telemetry. Does **not** own anything describing *who the person is* — see Users Module (Section 20).

### 19.2 Owned Tables
`auth.accounts`, `auth.sessions`, `auth.oauth_identities`, `auth.password_reset_tokens`, `auth.email_verification_tokens`, `auth.mfa_recovery_codes`, `auth.login_audit_log`.

### 19.3 Responsibilities
- Issue and validate credentials (password hashes, OAuth tokens).
- Issue, refresh, and revoke sessions (JWT access token + opaque refresh token model).
- Enforce account lockout, rate limiting hooks, and MFA challenge state.
- Record every login attempt (success/failure) for security analytics and abuse detection.

### 19.4 Enums

```sql
create type auth_account_status as enum ('pending_verification','active','suspended','banned','deactivated');
create type auth_oauth_provider as enum ('google','apple','facebook','x');
create type auth_login_result as enum ('success','bad_password','account_locked','mfa_required','mfa_failed','account_suspended');
```

### 19.5 Data Dictionary

#### `auth.accounts`
*Purpose:* The single root identity row for every human (or service) actor in NIBLAN. Every other module's `account_id` FK points here.

| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `email` | citext | Yes | null | Nullable to support phone-only signup |
| `phone` | varchar(20) | Yes | null | E.164 format |
| `password_hash` | varchar(255) | Yes | null | Argon2id; null if OAuth-only account |
| `status` | `auth_account_status` | No | `'pending_verification'` | |
| `email_verified_at` | timestamptz | Yes | null | |
| `phone_verified_at` | timestamptz | Yes | null | |
| `mfa_enabled` | boolean | No | `false` | |
| `mfa_secret_encrypted` | bytea | Yes | null | Encrypted at application layer (Section 83) before storage |
| `failed_login_attempts` | smallint | No | `0` | Reset on success |
| `locked_until` | timestamptz | Yes | null | |
| `last_login_at` | timestamptz | Yes | null | |
| `last_login_ip` | inet | Yes | null | |

- **Unique:** `uq_accounts_email_active` (partial, `where deleted_at is null`), `uq_accounts_phone_active` (partial).
- **Check:** `chk_accounts_email_or_phone` — `email is not null or phone is not null`.
- **Index:** `idx_accounts_status`, `idx_accounts_last_login_at`.
- **Business Rules:** An account must have at least one verified contact method (email or phone) before `status` can transition to `active`. Password is optional only if ≥1 row exists in `auth.oauth_identities`.
- **Lifecycle:** `pending_verification → active → {suspended ↔ active} → deactivated`; `banned` is terminal and only reachable from any state via Admin action.

#### `auth.sessions`
*Purpose:* Refresh-token-backed session tracking for revocation and device management.

| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `refresh_token_hash` | varchar(255) | No | — | SHA-256 of opaque token; raw token never stored |
| `device_name` | varchar(128) | Yes | null | |
| `ip_address` | inet | Yes | null | |
| `user_agent` | text | Yes | null | |
| `issued_at` | timestamptz | No | `now()` | |
| `expires_at` | timestamptz | No | — | |
| `revoked_at` | timestamptz | Yes | null | |

- **Index:** `idx_sessions_account_id`, `idx_sessions_expires_at` (sweep job), `uq_sessions_refresh_token_hash`.
- **Audit:** non-standard — no `deleted_at` (Section 12.4); hard-deleted by nightly sweep 90 days after `revoked_at`/`expires_at`.
- **Business Rules:** Revoking an account (suspend/ban/deactivate) immediately sets `revoked_at = now()` on all active sessions (trigger, Section 12.3).

#### `auth.oauth_identities`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `provider` | `auth_oauth_provider` | No | — | |
| `provider_user_id` | varchar(255) | No | — | |
| `access_token_encrypted` | bytea | Yes | null | |
| `refresh_token_encrypted` | bytea | Yes | null | |
| `token_expires_at` | timestamptz | Yes | null | |

- **Unique:** `uq_oauth_provider_user` on `(provider, provider_user_id)`.
- **Index:** `idx_oauth_account_id`.

#### `auth.password_reset_tokens` / `auth.email_verification_tokens`
Identical shape, different purpose:

| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `account_id` | uuid | No | — |
| `token_hash` | varchar(255) | No | — |
| `expires_at` | timestamptz | No | — |
| `used_at` | timestamptz | Yes | null |
| `created_at` | timestamptz | No | `now()` |

- **Audit:** non-standard, hard-delete-only (Section 12.4). Single-use: `used_at` set on consumption, row purged in next sweep cycle (TTL 24h after expiry).

#### `auth.mfa_recovery_codes`
| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `account_id` | uuid | No | — |
| `code_hash` | varchar(255) | No | — |
| `used_at` | timestamptz | Yes | null |

10 codes generated per MFA enrollment; each single-use.

#### `auth.login_audit_log`
| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `account_id` | uuid | Yes | null — null if email didn't even resolve to an account (still logged for abuse detection) |
| `attempted_email` | citext | Yes | null |
| `result` | `auth_login_result` | No | — |
| `ip_address` | inet | No | — |
| `user_agent` | text | Yes | null |
| `created_at` | timestamptz | No | `now()` |

Partitioned monthly (Section 54); append-only, no audit columns beyond `created_at`.

### 19.6 Authentication ERD

```mermaid
erDiagram
    ACCOUNTS ||--o{ SESSIONS : "has"
    ACCOUNTS ||--o{ OAUTH_IDENTITIES : "links"
    ACCOUNTS ||--o{ PASSWORD_RESET_TOKENS : "requests"
    ACCOUNTS ||--o{ EMAIL_VERIFICATION_TOKENS : "requests"
    ACCOUNTS ||--o{ MFA_RECOVERY_CODES : "owns"
    ACCOUNTS ||--o{ LOGIN_AUDIT_LOG : "generates"

    ACCOUNTS {
        uuid id PK
        citext email
        varchar phone
        varchar password_hash
        auth_account_status status
        boolean mfa_enabled
    }
    SESSIONS {
        uuid id PK
        uuid account_id FK
        varchar refresh_token_hash
        timestamptz expires_at
        timestamptz revoked_at
    }
    OAUTH_IDENTITIES {
        uuid id PK
        uuid account_id FK
        auth_oauth_provider provider
        varchar provider_user_id
    }
```

### 19.7 Indexes (Module Summary)
`idx_accounts_status`, `idx_accounts_last_login_at`, `idx_sessions_account_id`, `idx_sessions_expires_at`, `idx_oauth_account_id`, `idx_login_audit_account_id_created_at`.

### 19.8 Constraints (Module Summary)
See per-table detail above; module-wide rule: every FK to `auth.accounts.id` is `ON DELETE RESTRICT` at the database level (soft-delete cascade is application-orchestrated per Section 12.3 — the DB itself never hard-deletes an account out from under its children).

### 19.9 Future Expansion
- Passwordless / WebAuthn (`auth.webauthn_credentials`) — placeholder reserved, not in v1.
- Step-up authentication risk scoring table for high-value actions (payments, account recovery).
- Device-bound session pinning (currently device info is descriptive only, not enforced).

### 19.10 Performance Notes
`auth.accounts` is the hottest single table in the system (every authenticated request resolves an account). It is **never partitioned** (low row-growth relative to read volume; partitioning would hurt point-lookup performance for no benefit). `auth.login_audit_log` and `auth.sessions` are the two highest-write-volume tables in this module and are the first candidates for read-replica offload (Section 85) for any analytics/abuse-pattern queries.


---

## 20. Users Module

### 20.1 Purpose
Owns identity *presentation* (profile, avatar, bio), the social graph (follows/blocks), per-account preferences, RBAC role assignment, and registered devices for push.

### 20.2 Owned Tables
`users.profiles`, `users.preferences`, `users.follows`, `users.blocks`, `users.roles`, `users.account_roles`, `users.devices`, `users.voice_verification`.

### 20.3 Enums
```sql
create type users_gender as enum ('male','female','unspecified');
create type users_follow_status as enum ('active','pending'); -- pending reserved for future private-account approval flow
create type users_device_platform as enum ('ios','android','web');
create type users_voice_verification_status as enum ('unverified','pending','verified','failed');
```

### 20.4 Data Dictionary

#### `users.profiles`
*Purpose:* One-to-one extension of `auth.accounts` carrying everything presentational.

| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id`, unique (1:1) |
| `username` | citext | No | — | Public handle |
| `display_name` | varchar(80) | No | — | |
| `bio` | varchar(500) | Yes | null | |
| `avatar_file_id` | uuid | Yes | null | FK → `shared.files.id` |
| `cover_file_id` | uuid | Yes | null | FK → `shared.files.id` |
| `country_code` | char(2) | Yes | null | FK → `shared.countries.code` |
| `locale` | char(5) | No | `'en-US'` | BCP-47 |
| `timezone` | varchar(64) | No | `'UTC'` | IANA name (Section 14) |
| `gender` | `users_gender` | No | `'unspecified'` | |
| `birth_date` | date | Yes | null | Used for age-gating, never displayed publicly |
| `is_profile_public` | boolean | No | `true` | |

- **Unique:** `uq_profiles_account_id`, `uq_profiles_username_active` (partial).
- **Check:** `chk_profiles_username_format` — regex-validated at app layer + DB check for length/charset.
- **Index:** `idx_profiles_username` (also serves citext lookups), `idx_profiles_country_code`.
- **Business Rules:** `username` is immutable after first change-cooldown (30 days) — enforced at application layer, tracked via `users.username_history` (future expansion, not v1).

#### `users.preferences`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK, unique (1:1) |
| `theme` | varchar(16) | No | `'system'` | `light`/`dark`/`system` |
| `reading_font_scale` | numeric(3,2) | No | `1.00` | |
| `notification_preferences` | jsonb | No | `'{}'` | See JSONB schema, Appendix B |
| `ai_personalization_opt_in` | boolean | No | `true` | GDPR-relevant (Section 86) |

#### `users.follows`
| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `follower_account_id` | uuid | No | — |
| `followee_account_id` | uuid | No | — |
| `status` | `users_follow_status` | No | `'active'` |

- **Unique:** `uq_follows_pair` on `(follower_account_id, followee_account_id)`.
- **Check:** `chk_follows_not_self` — `follower_account_id <> followee_account_id`.
- **Index:** `idx_follows_followee` (for "who follows me" / follower-count queries), `idx_follows_follower`.
- **Audit:** non-standard — hard-delete on unfollow (no soft-delete value for a social edge); `deleted_at` omitted.

#### `users.blocks`
Same shape as `follows` (`blocker_account_id`, `blocked_account_id`), hard-delete-only. A block additionally triggers application-layer removal of any existing follow relationship in both directions (not a DB constraint — orchestrated in `service/social_service.go`).

#### `users.roles` / `users.account_roles`
*Purpose:* Lightweight in-product RBAC (distinct from fine-grained Admin permissions, Section 31, which governs back-office access — this governs product-facing badges/capabilities like "Verified Author", "Moderator").

`users.roles`: `id`, `code` (unique, e.g. `'verified_author'`), `name`, `description`.
`users.account_roles`: `account_id`, `role_id`, `granted_at`, `granted_by` — composite PK `(account_id, role_id)` (Section 50).

#### `users.devices`
| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `account_id` | uuid | No | — |
| `platform` | `users_device_platform` | No | — |
| `push_token` | varchar(255) | Yes | null |
| `last_seen_at` | timestamptz | No | `now()` |

- **Unique:** `uq_devices_push_token` (partial, `where push_token is not null`).
- Referenced by `notifications.device_tokens` conceptually, but push delivery reads from here directly to avoid duplicating token state across schemas — Notifications schema holds delivery *attempts*, not token *registration*.

#### `users.voice_verification`
*Purpose:* Stores voiceprint data and verification status for creator voice-authentication gating.

| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id`, unique (1:1) |
| `voiceprint` | bytea | No | — | Encrypted biometric voiceprint data |
| `status` | `users_voice_verification_status` | No | `'unverified'` | |
| `challenge_phrase` | text | No | — | Phrase used during verification |
| `verified_at` | timestamptz | Yes | null | |
| `last_verification_attempt` | timestamptz | Yes | null | |
| `attempts` | smallint | No | `0` | Failed attempt counter |

- **Unique:** `uq_voice_verification_account_id`.
- **Check:** `chk_voice_verification_attempts` — `attempts >= 0`.
- **Business Rules:** Max 5 failed attempts before lockout; reset on successful verification or admin override. Required for `verified_author` role eligibility.

### 20.5 Users ERD

```mermaid
erDiagram
    ACCOUNTS ||--|| PROFILES : "has"
    ACCOUNTS ||--|| PREFERENCES : "has"
    ACCOUNTS ||--o{ FOLLOWS : "follows (as follower)"
    ACCOUNTS ||--o{ ACCOUNT_ROLES : "granted"
    ROLES ||--o{ ACCOUNT_ROLES : "assigned via"
    ACCOUNTS ||--o{ DEVICES : "registers"

    PROFILES {
        uuid id PK
        uuid account_id FK
        citext username
        varchar display_name
        char country_code
    }
    FOLLOWS {
        uuid id PK
        uuid follower_account_id FK
        uuid followee_account_id FK
        users_follow_status status
    }
```

### 20.6 Relationships
`users.profiles.account_id → auth.accounts.id` (1:1, RESTRICT). `users.follows` is a self-referencing many-to-many over `auth.accounts`. `users.account_roles` is the join table for `auth.accounts ↔ users.roles` (many-to-many).

### 20.7 Indexes / Constraints
See per-table detail (20.4). Module-wide: all `account_id` FKs indexed; all join tables have composite PKs doubling as the natural unique constraint (no redundant single-column unique needed).

### 20.8 Future Expansion
`users.username_history` (rename audit trail), `users.profile_views` (analytics, likely OpenSearch-backed instead), private-account follow-request approval flow (the `pending` enum value is reserved for this).

### 20.9 Performance Notes
`users.follows` is the social graph's hot table and will grow faster than any other Users table — at >50M edges, consider a graph-optimized side store (e.g., a dedicated edge cache in Redis: `SET followees:{account_id}`) rather than relying purely on Postgres for "mutual followers" / "suggested follows" style fan-out queries. Flagged for revisit in Section 85.


---

## 21. Books Module

### 21.1 Purpose
Owns the book catalog, authorship/categorization metadata, the binary file references for each format, and every per-account interaction with a book: reading progress, bookmarks, highlights, notes, reviews, and ratings.

### 21.2 Owned Tables
`books.books`, `books.authors`, `books.book_authors`, `books.categories`, `books.book_categories`, `books.chapters`, `books.book_files`, `books.reading_progress`, `books.bookmarks`, `books.highlights`, `books.notes`, `books.reviews`, `books.book_likes`.

### 21.3 Enums
```sql
create type books_status as enum ('draft','in_review','published','unpublished','archived');
create type books_file_format as enum ('epub','pdf','audio');
create type books_review_status as enum ('visible','flagged','removed');
```

### 21.4 Data Dictionary

#### `books.books`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `title` | varchar(300) | No | — | |
| `subtitle` | varchar(300) | Yes | null | |
| `slug` | citext | No | — | URL-safe identifier |
| `description` | text | Yes | null | |
| `isbn` | varchar(20) | Yes | null | |
| `language_id` | char(2) | No | — | FK → `shared.languages.code` |
| `translation_group_id` | uuid | Yes | null | Links language editions (Section 13.3) |
| `cover_file_id` | uuid | Yes | null | FK → `shared.files.id` |
| `total_pages` | integer | Yes | null | |
| `publication_date` | date | Yes | null | |
| `publisher` | varchar(200) | Yes | null | |
| `status` | `books_status` | No | `'draft'` | |
| `published_at` | timestamptz | Yes | null | |
| `view_count` | bigint | No | `0` | Denormalized counter, eventually-consistent via outbox |
| `average_rating` | numeric(3,2) | No | `0.00` | Denormalized from `books.reviews`, refreshed by trigger or batch |

- **Unique:** `uq_books_slug_active` (partial).
- **Check:** `chk_books_total_pages_positive` — `total_pages is null or total_pages > 0`.
- **Index:** `idx_books_status`, `idx_books_language_id`, `gin_books_search_vector` (Section 53), `idx_books_published_at`.
- **Business Rules:** `published_at` set exactly once, on first transition into `'published'`; re-publishing after `'unpublished'` does not reset it.
- **Lifecycle:** `draft → in_review → published ↔ unpublished → archived`.

#### `books.authors`
| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `name` | varchar(200) | No | — |
| `bio` | text | Yes | null |
| `photo_file_id` | uuid | Yes | null |
| `linked_account_id` | uuid | Yes | null — FK → `auth.accounts.id`, set if the author is also a registered NIBLAN user with `'verified_author'` role |

#### `books.book_authors` (M2M)
Composite PK `(book_id, author_id)`, plus `role` varchar(32) default `'author'` (`'author'`/`'translator'`/`'editor'`).

#### `books.categories` / `books.book_categories`
`categories`: `id`, `parent_category_id` (self-FK, nullable, for hierarchy), `name`, `slug`. `book_categories`: composite PK `(book_id, category_id)`.

#### `books.chapters`
| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `book_id` | uuid | No | — |
| `chapter_number` | integer | No | — |
| `title` | varchar(300) | Yes | null |
| `content` | text | Yes | null — null if content lives only in the binary file (`book_files`), populated when NIBLAN renders text natively |
| `word_count` | integer | Yes | null |

- **Unique:** `uq_chapters_book_number` on `(book_id, chapter_number)`.
- **Index:** `idx_chapters_book_id`.

#### `books.book_files`
| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `book_id` | uuid | No | — |
| `format` | `books_file_format` | No | — |
| `file_id` | uuid | No | — FK → `shared.files.id` |

- **Unique:** `uq_book_files_book_format` on `(book_id, format)`.

#### `books.reading_progress`
*Purpose:* Per-account, per-book reading position. High-write table (every page turn).

| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | |
| `book_id` | uuid | No | — | |
| `current_position` | jsonb | No | `'{}'` | `{"chapter_id": "...", "cfi": "...", "page": 142}` — format-dependent (epub CFI vs PDF page) |
| `percent_complete` | numeric(5,2) | No | `0.00` | |
| `last_read_at` | timestamptz | No | `now()` | |
| `completed_at` | timestamptz | Yes | null | |

- **Unique:** `uq_reading_progress_account_book` on `(account_id, book_id)`.
- **Index:** `idx_reading_progress_account_id`, `idx_reading_progress_last_read_at`.
- **Audit:** non-standard — no `created_by`/`updated_by` (always self-authored); standard `created_at`/`updated_at`/`deleted_at` retained.
- **Performance Notes:** Candidate for write-buffering through Redis (Section 63) with periodic flush to Postgres, since exact-second position updates are not all individually durability-critical — only the *latest* position per `(account_id, book_id)` matters.

#### `books.bookmarks` / `books.highlights` / `books.notes`
Three structurally similar annotation tables, each: `id`, `account_id`, `book_id`, `chapter_id` (nullable FK), `position jsonb`, plus:
- `bookmarks`: `label varchar(200) null`.
- `highlights`: `selected_text text not null`, `color varchar(16) default 'yellow'`.
- `notes`: `body text not null` (the highlighted/annotated text plus the user's own note).

All three: **Index** `idx_<table>_account_book` on `(account_id, book_id)`.

#### `books.reviews` / `books.book_likes`
`reviews`: `id`, `account_id`, `book_id`, `rating smallint check (rating between 1 and 5)`, `body text null`, `status books_review_status default 'visible'`. **Unique** `(account_id, book_id)`.
`book_likes`: composite PK `(account_id, book_id)`, hard-delete-only (a "like" toggle has no soft-delete value).

### 21.5 Books ERD

```mermaid
erDiagram
    BOOKS ||--o{ CHAPTERS : "contains"
    BOOKS ||--o{ BOOK_AUTHORS : "credits"
    AUTHORS ||--o{ BOOK_AUTHORS : "credited on"
    BOOKS ||--o{ BOOK_CATEGORIES : "tagged"
    BOOKS ||--o{ BOOK_FILES : "available as"
    BOOKS ||--o{ READING_PROGRESS : "tracked by readers"
    BOOKS ||--o{ HIGHLIGHTS : "annotated"
    BOOKS ||--o{ REVIEWS : "reviewed"
    ACCOUNTS ||--o{ READING_PROGRESS : "reads"
    ACCOUNTS ||--o{ HIGHLIGHTS : "creates"

    BOOKS {
        uuid id PK
        varchar title
        char language_id FK
        books_status status
        numeric average_rating
    }
    READING_PROGRESS {
        uuid id PK
        uuid account_id FK
        uuid book_id FK
        jsonb current_position
        numeric percent_complete
    }
```

### 21.6 Flow Diagrams

**Book Reading Progress Update**
```mermaid
flowchart TD
    A[Client: page turn event] --> B{Position changed materially?}
    B -- No --> Z[No-op, debounce client-side]
    B -- Yes --> C[API: PATCH /books/:id/progress]
    C --> D[(Redis: write-through buffer)]
    D --> E{Flush interval elapsed or session end?}
    E -- No --> F[Hold in Redis]
    E -- Yes --> G[UPSERT books.reading_progress]
    G --> H[Outbox event: reading.progress_updated]
    H --> I[Knowledge Score service: evaluate reading-streak Knowledge Score rule]
    H --> J[Forest service: update node mastery if applicable]
```

**Bookmark / Highlight Creation**
```mermaid
flowchart TD
    A[Client selects text or page] --> B[API: POST /books/:id/highlights]
    B --> C{Validate position within book bounds}
    C -- Invalid --> X[400 Bad Request]
    C -- Valid --> D[INSERT books.highlights]
    D --> E[Outbox event: content.highlight_created]
    E --> F[Achievements service: check 'first highlight' criteria]
```

### 21.7 Relationships / Foreign Keys
`book_authors.book_id → books.id`, `book_authors.author_id → authors.id`, `chapters.book_id → books.id` (RESTRICT — a book with chapters cannot be hard-deleted), `reading_progress.account_id → auth.accounts.id`, `reading_progress.book_id → books.id`.

### 21.8 Constraints (Module Summary)
Composite uniques on every annotation/progress table as listed above; CHECK constraints on `rating`, `total_pages`.

### 21.9 Future Expansion
Series/collections (`books.series`), audiobook-specific playback tables (currently audio books reuse `book_files` with `format = 'audio'` but lack chapter-level audio timestamps — planned), co-reading social annotations (visible to followers).

### 21.10 Performance Notes
`books.reading_progress` is the highest-write table in this module by an order of magnitude — see write-buffering note above. `gin_books_search_vector` (Section 53) is rebuilt incrementally via trigger, not full-table refresh.


---

## 22. Articles Module

### 22.1 Purpose
Owns editorial short-form content: articles, their categorization/tagging, comments, likes, and bookmarks.

### 22.2 Owned Tables
`articles.articles`, `articles.categories`, `articles.tags`, `articles.article_tags`, `articles.comments`, `articles.likes`, `articles.bookmarks`.

### 22.3 Enums
```sql
create type articles_status as enum ('draft','in_review','published','unpublished','archived');
create type articles_comment_status as enum ('visible','flagged','removed');
```

### 22.4 Data Dictionary

#### `articles.articles`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `author_account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `title` | varchar(300) | No | — | |
| `slug` | citext | No | — | |
| `body` | text | No | — | Rich-text/markdown source |
| `excerpt` | varchar(500) | Yes | null | |
| `cover_file_id` | uuid | Yes | null | |
| `language_id` | char(2) | No | — | |
| `translation_group_id` | uuid | Yes | null | |
| `status` | `articles_status` | No | `'draft'` | |
| `published_at` | timestamptz | Yes | null | |
| `view_count` | bigint | No | `0` | |
| `reading_time_minutes` | smallint | Yes | null | Computed at publish time from word count |

- **Unique:** `uq_articles_slug_active` (partial).
- **Index:** `idx_articles_author`, `idx_articles_status`, `idx_articles_published_at`, `gin_articles_search_vector`.
- **Business Rules:** `reading_time_minutes` recomputed server-side on every edit while in `draft`/`in_review`, frozen once `published`.

#### `articles.categories` / `articles.tags` / `articles.article_tags`
`categories`: same shape as `books.categories` (hierarchical, self-FK `parent_category_id`). `tags`: `id`, `name` (unique, citext), `slug`. `article_tags`: composite PK `(article_id, tag_id)`.

#### `articles.comments`
| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `article_id` | uuid | No | — |
| `account_id` | uuid | No | — |
| `parent_comment_id` | uuid | Yes | null — self-FK for threaded replies |
| `body` | varchar(2000) | No | — |
| `status` | `articles_comment_status` | No | `'visible'` |

- **Index:** `idx_comments_article_id`, `idx_comments_parent_comment_id`.
- **Business Rules:** Max nesting depth of 3, enforced at application layer (not a DB constraint — recursive CHECKs are impractical).

#### `articles.likes` / `articles.bookmarks`
Composite PK `(account_id, article_id)` each; `likes` hard-delete-only, `bookmarks` soft-delete-eligible (users expect bookmark history to be recoverable, unlike a like toggle).

### 22.5 Articles ERD

```mermaid
erDiagram
    ARTICLES ||--o{ COMMENTS : "has"
    ARTICLES ||--o{ ARTICLE_TAGS : "tagged"
    TAGS ||--o{ ARTICLE_TAGS : "applied to"
    ACCOUNTS ||--o{ ARTICLES : "authors"
    ACCOUNTS ||--o{ COMMENTS : "writes"
    COMMENTS ||--o{ COMMENTS : "replies to"

    ARTICLES {
        uuid id PK
        uuid author_account_id FK
        varchar title
        articles_status status
        timestamptz published_at
    }
```

### 22.6 Relationships / Constraints
`articles.author_account_id → auth.accounts.id` (RESTRICT). `comments.parent_comment_id → comments.id` (RESTRICT — deleting a comment with replies soft-deletes only, never cascades a hard delete that would orphan reply text).

### 22.7 Future Expansion
Collaborative/multi-author articles (currently single `author_account_id`), article series, paywalled premium articles (ties into Payments entitlements, Section 29).

### 22.8 Performance Notes
`articles.comments` benefits from a covering index `(article_id, created_at)` for chronological pagination; full-text search vector kept in sync via the same trigger pattern as Books (Section 53).


---

## 23. Podcast Module

### 23.1 Purpose
Owns audio shows, episodes, listener subscriptions, and playback progress.

### 23.2 Owned Tables
`podcasts.shows`, `podcasts.episodes`, `podcasts.subscriptions`, `podcasts.play_progress`, `podcasts.comments`.

### 23.3 Enums
```sql
create type podcasts_show_status as enum ('draft','published','unpublished','archived');
```

### 23.4 Data Dictionary

#### `podcasts.shows`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `title` | varchar(300) | No | — | |
| `description` | text | Yes | null | |
| `cover_file_id` | uuid | Yes | null | |
| `host_account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `language_id` | char(2) | No | — | |
| `status` | `podcasts_show_status` | No | `'draft'` | |

- **Index:** `idx_shows_host_account_id`, `idx_shows_status`.

#### `podcasts.episodes`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `show_id` | uuid | No | — | |
| `episode_number` | integer | No | — | |
| `title` | varchar(300) | No | — | |
| `audio_file_id` | uuid | No | — | FK → `shared.files.id` |
| `duration_seconds` | integer | No | — | |
| `transcript` | text | Yes | null | |
| `publish_at` | timestamptz | Yes | null | |

- **Unique:** `uq_episodes_show_number` on `(show_id, episode_number)`.
- **Index:** `idx_episodes_show_id`, `idx_episodes_publish_at`.

#### `podcasts.subscriptions`
Composite PK `(account_id, show_id)`. Soft-delete-eligible (unsubscribe history matters for re-engagement campaigns).

#### `podcasts.play_progress`
| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `account_id` | uuid | No | — |
| `episode_id` | uuid | No | — |
| `position_seconds` | integer | No | `0` |
| `completed` | boolean | No | `false` |

- **Unique:** `uq_play_progress_account_episode`.
- Same write-buffering performance note as `books.reading_progress` (Section 21.10) applies.

#### `podcasts.comments`
Same shape as `articles.comments`, scoped to `episode_id` instead of `article_id`.

### 23.5 Reading/Listening Note
"Podcast" intentionally mirrors the Books module's progress-tracking pattern (`play_progress` ≈ `reading_progress`) so that Knowledge Score/Forest rules (Section 26) can treat "time engaged with content" generically across content types via the Outbox Pattern, regardless of whether the underlying activity is reading or listening.

### 23.6 Relationships
`episodes.show_id → shows.id` (RESTRICT). `shows.host_account_id → auth.accounts.id` (RESTRICT).

### 23.7 Future Expansion
Co-hosts (M2M show↔account), chapter markers within episodes, live recording sessions (would integrate with Reading Rooms' live infrastructure rather than duplicating it).

### 23.8 Performance Notes
`play_progress` write volume scales with concurrent listenership; identical buffering strategy to Books applies (Section 63).


---

## 24. Reading Rooms Module

### 24.1 Purpose
Owns live/scheduled collaborative reading spaces: room metadata, membership, real-time chat persistence, and invitations.

### 24.2 Owned Tables
`reading_rooms.rooms`, `reading_rooms.members`, `reading_rooms.messages`, `reading_rooms.sessions`, `reading_rooms.invitations`.

### 24.3 Enums
```sql
create type reading_rooms_visibility as enum ('public','private','invite_only');
create type reading_rooms_status as enum ('scheduled','active','ended','cancelled');
create type reading_rooms_member_role as enum ('owner','moderator','member');
create type reading_rooms_member_status as enum ('active','removed','left');
```

### 24.4 Data Dictionary

#### `reading_rooms.rooms`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `title` | varchar(200) | No | — | |
| `description` | text | Yes | null | |
| `owner_account_id` | uuid | No | — | |
| `book_id` | uuid | Yes | null | FK → `books.books.id`, nullable (a room need not be book-specific) |
| `article_id` | uuid | Yes | null | FK → `articles.articles.id`, nullable (a room may discuss an article instead of/in addition to a book) |
| `visibility` | `reading_rooms_visibility` | No | `'public'` | |
| `status` | `reading_rooms_status` | No | `'scheduled'` | |
| `max_members` | smallint | No | `50` | |
| `starts_at` | timestamptz | Yes | null | |
| `ends_at` | timestamptz | Yes | null | |

- **Check:** `chk_rooms_max_members_positive`.
- **Index:** `idx_rooms_owner`, `idx_rooms_status`, `idx_rooms_book_id`.

#### `reading_rooms.members`
| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `room_id` | uuid | No | — |
| `account_id` | uuid | No | — |
| `role` | `reading_rooms_member_role` | No | `'member'` |
| `status` | `reading_rooms_member_status` | No | `'active'` |
| `joined_at` | timestamptz | No | `now()` |

- **Unique:** `uq_members_room_account` on `(room_id, account_id)`.
- **Business Rules:** A room must always retain at least one `'owner'`-role active member; ownership transfer is an explicit application-layer operation, never an implicit side-effect of the last owner leaving (the room is auto-ended instead).

#### `reading_rooms.messages`
| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `room_id` | uuid | No | — |
| `account_id` | uuid | No | — |
| `content` | varchar(2000) | No | — |
| `message_type` | varchar(16) | No | `'text'` |

- **Index:** `idx_messages_room_id_created_at` (covering, for pagination).
- **Performance Notes:** This is a high-volume, append-mostly table. Real-time delivery happens over a websocket/pubsub layer (Redis pub/sub) — Postgres here is the durable record, not the delivery path, so write latency to this table does not block message fan-out.

#### `reading_rooms.sessions`
Scheduled live occurrences within a room (a room can have many sessions, e.g. weekly meetups): `id`, `room_id`, `scheduled_start_at`, `scheduled_end_at`, `timezone_at_creation varchar(64)` (Section 14), `status`.

#### `reading_rooms.invitations`
`id`, `room_id`, `inviter_account_id`, `invitee_account_id`, `status` (`pending`/`accepted`/`declined`/`expired`), `expires_at`.

### 24.5 Reading Rooms ERD

```mermaid
erDiagram
    ROOMS ||--o{ MEMBERS : "has"
    ROOMS ||--o{ MESSAGES : "contains"
    ROOMS ||--o{ SESSIONS : "schedules"
    ROOMS ||--o{ INVITATIONS : "sends"
    BOOKS ||--o{ ROOMS : "discussed in"
    ACCOUNTS ||--o{ MEMBERS : "joins"

    ROOMS {
        uuid id PK
        varchar title
        uuid owner_account_id FK
        uuid book_id FK
        reading_rooms_status status
    }
    MEMBERS {
        uuid id PK
        uuid room_id FK
        uuid account_id FK
        reading_rooms_member_role role
    }
```

### 24.6 Flow Diagram — Reading Room Join

```mermaid
flowchart TD
    A[Client: request to join room] --> B{Room visibility?}
    B -- public --> E[Check max_members not exceeded]
    B -- invite_only --> C{Valid pending invitation exists?}
    B -- private --> D{Is owner/moderator approval granted?}
    C -- No --> X[403 Forbidden]
    C -- Yes --> E
    D -- No --> X
    D -- Yes --> E
    E -- Full --> Y[409 Room Full]
    E -- OK --> F[INSERT reading_rooms.members]
    F --> G[Outbox event: room.member_joined]
    G --> H[Notification: notify room moderators]
```

### 24.7 Relationships / Constraints
`members.room_id → rooms.id` (cascade soft-delete per Section 12.3). `rooms.book_id → books.books.id` (SET NULL behavior at app layer if the book is later archived).

### 24.8 Future Expansion
Voice/video session metadata (room audio/video is delivered by a third-party RTC provider; only session start/end and participant list would be persisted here), room-level achievement badges.

### 24.9 Performance Notes
`messages` is partitioned by `created_at` per-quarter once a room's history exceeds the hot-data window (Section 54); older partitions can be moved to cheaper storage per Section 55.


---

## 25. AI Module

### 25.1 Purpose
Owns AI assistant configuration, conversation transcripts, generated-content cache (translations/summaries), vector embeddings for semantic retrieval, and usage/cost accounting.

### 25.2 Owned Tables
`ai.assistants`, `ai.conversations`, `ai.messages`, `ai.embeddings`, `ai.generated_content`, `ai.usage_logs`, `ai.feedback`.

### 25.3 Enums
```sql
create type ai_conversation_status as enum ('active','archived');
create type ai_message_role as enum ('user','assistant','system','tool');
create type ai_embedding_source_type as enum ('book_chapter','article','podcast_transcript','forest_node');
```

### 25.4 AI Data Storage Architecture

AI data splits into three tiers with different durability/cost tradeoffs:

1. **Transcripts (`ai.conversations`, `ai.messages`)** — system of record, full durability, standard Postgres row storage. Never deleted except by explicit user data-deletion request (Section 86) or retention sweep (Section 85).
2. **Embeddings (`ai.embeddings`)** — derived, **rebuildable** from source content at any time by re-running the embedding model; therefore acceptable to store in Postgres via `pgvector` for v1 rather than a dedicated vector database, with a documented migration path to a dedicated vector store (e.g., a managed vector DB) if query latency at scale demands it (Section 85).
3. **Generated content cache (`ai.generated_content`)** — derived and disposable; safe to truncate and regenerate, used purely as a cost-saving cache in front of LLM calls.

#### `ai.assistants`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `name` | varchar(100) | No | — | |
| `description` | text | Yes | null | |
| `model_name` | varchar(64) | No | — | e.g. `claude-sonnet-4-6` |
| `system_prompt` | text | No | — | |
| `config` | jsonb | No | `'{}'` | temperature, max_tokens, tool access list — see Appendix B |
| `is_active` | boolean | No | `true` | |

#### `ai.conversations`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | |
| `assistant_id` | uuid | No | — | |
| `title` | varchar(200) | Yes | null | Auto-generated from first message if not set |
| `context` | jsonb | No | `'{}'` | e.g. `{"book_id": "...", "chapter_id": "..."}` — what the conversation is "about" |
| `status` | `ai_conversation_status` | No | `'active'` | |
| `last_message_at` | timestamptz | Yes | null | |

- **Index:** `idx_conversations_account_id`, `idx_conversations_last_message_at`.

#### `ai.messages`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `conversation_id` | uuid | No | — | |
| `role` | `ai_message_role` | No | — | |
| `content` | text | No | — | |
| `tokens_used` | integer | Yes | null | |
| `model_used` | varchar(64) | Yes | null | Recorded per-message since a conversation's assistant config can change model over time |

- **Index:** `idx_messages_conversation_id_created_at` (covering, ordered retrieval).
- **Audit:** non-standard — messages are immutable once written (no `updated_by`; `updated_at` still present only for soft-delete bookkeeping, e.g. a user retracting a message).

#### `ai.embeddings`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `source_type` | `ai_embedding_source_type` | No | — | |
| `source_id` | uuid | No | — | Polymorphic, no cross-schema FK |
| `embedding` | vector(1536) | No | — | pgvector |
| `model` | varchar(64) | No | — | Embedding model version, for cache-busting on model upgrade |

- **Unique:** `uq_embeddings_source_model` on `(source_type, source_id, model)`.
- **Index:** `idx_embeddings_vector` — HNSW index via pgvector: `create index idx_embeddings_vector on ai.embeddings using hnsw (embedding vector_cosine_ops);`

#### `ai.generated_content`
| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `source_type` | varchar(32) | No | — |
| `source_id` | uuid | No | — |
| `kind` | varchar(32) | No | — (`'summary'`/`'translation'`) |
| `target_language_id` | char(2) | Yes | null |
| `content` | text | No | — |
| `source_version_hash` | char(64) | No | — | Invalidation key tied to source `updated_at`/content hash |

- **Unique:** `uq_generated_content_key` on `(source_type, source_id, kind, target_language_id, source_version_hash)`.

#### `ai.usage_logs`
| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `account_id` | uuid | No | — |
| `conversation_id` | uuid | Yes | null |
| `tokens_used` | integer | No | — |
| `cost_amount` | bigint | No | — (minor currency units) |
| `cost_currency` | char(3) | No | `'USD'` |
| `request_type` | varchar(32) | No | — |

Partitioned monthly (Section 54) — this is a billing-adjacent ledger feeding entitlement/quota checks (Payments Module, Section 29).

#### `ai.feedback`
`id`, `message_id` (FK → `ai.messages.id`), `account_id`, `rating smallint check (rating in (-1,1))`, `comment text null`.

### 25.5 AI ERD

```mermaid
erDiagram
    ASSISTANTS ||--o{ CONVERSATIONS : "powers"
    CONVERSATIONS ||--o{ MESSAGES : "contains"
    MESSAGES ||--o{ FEEDBACK : "rated by"
    ACCOUNTS ||--o{ CONVERSATIONS : "starts"
    ACCOUNTS ||--o{ USAGE_LOGS : "incurs"

    CONVERSATIONS {
        uuid id PK
        uuid account_id FK
        uuid assistant_id FK
        jsonb context
        ai_conversation_status status
    }
    MESSAGES {
        uuid id PK
        uuid conversation_id FK
        ai_message_role role
        text content
        integer tokens_used
    }
```

### 25.6 Flow Diagram — AI Conversation

```mermaid
flowchart TD
    A[User sends message] --> B[API: POST /ai/conversations/:id/messages]
    B --> C[INSERT ai.messages role=user]
    C --> D{Within usage quota?}
    D -- No --> X[402 Quota Exceeded -> Payments upsell]
    D -- Yes --> E[Call LLM with conversation context]
    E --> F[INSERT ai.messages role=assistant]
    F --> G[INSERT ai.usage_logs]
    G --> H[Outbox event: ai.message_exchanged]
    H --> I[Knowledge Score service: award 'AI study session' Knowledge Score if criteria met]
```

### 25.7 Relationships / Constraints
`conversations.account_id → auth.accounts.id`, `conversations.assistant_id → ai.assistants.id`, `messages.conversation_id → conversations.id` (cascade soft-delete).

### 25.8 Future Expansion
Tool-use call logging (`ai.tool_invocations`) for assistants that call external tools, multi-modal message attachments (images/audio in messages, currently text-only), per-assistant fine-tuning dataset export tables.

### 25.9 Performance Notes
`ai.messages` and `ai.usage_logs` are the fastest-growing tables in the entire schema by row count. Both are partitioned monthly. `ai.embeddings` HNSW index build/maintenance is memory-intensive — tracked under Section 76 (Capacity Planning) as a dedicated `maintenance_work_mem` budget item.

---

## 26. Knowledge Forest Module (incl. Knowledge Score, Achievements, Leaderboards)

### 26.1 Purpose
Owns the gamification layer end-to-end: the visual "forest" knowledge map (trees/nodes representing topics and mastery), the Knowledge Score ledger that powers it, the achievement catalog and unlock state, and computed leaderboards. These four sub-domains share one physical module section because they are tightly coupled (Knowledge Score transactions drive both tree growth and achievement criteria) even though they live in separate PostgreSQL schemas (`forest`, `knowledge_forest`, `achievements`, `leaderboards`) per Section 16.1.

### 26.2 Owned Tables
`forest.trees`, `forest.nodes`, `forest.node_progress`, `knowledge_forest.ledger`, `knowledge_forest.milestones`, `achievements.achievements`, `achievements.account_achievements`, `leaderboards.leaderboards`, `leaderboards.entries`.

### 26.3 Enums
```sql
create type forest_growth_stage as enum ('seed','sprout','sapling','tree','ancient_tree');
-- ADR-CANDIDATE-ACH-01: 'achievement' value is deprecated; use knowledge_score_source_type for achievement-related ledger entries instead
create type knowledge_score_source_type as enum ('book_progress','article_read','podcast_listen','reading_room','ai_session','tournament','achievement','manual_admin_grant');
create type achievements_criteria_type as enum ('xp_threshold','count_threshold','streak','manual');
create type leaderboards_period as enum ('daily','weekly','monthly','all_time');
create type leaderboards_scope as enum ('global','country','friends');
```

### 26.4 Data Dictionary

#### `knowledge_forest.ledger`
*Purpose:* The append-only, immutable ledger of all Knowledge Score awarded or (rarely) revoked. This is the **single source of truth** for an account's total Knowledge Score — never a mutable counter column.

| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | |
| `amount` | integer | No | — | Can be negative (revocation, e.g. fraud reversal) |
| `source_type` | `knowledge_score_source_type` | No | — | |
| `source_id` | uuid | Yes | null | Polymorphic reference to the triggering entity |
| `reason` | varchar(200) | Yes | null | Human-readable, for support tooling |

- **Index:** `idx_ledger_account_id_created_at` (covering — every "current total Knowledge Score" computation is `sum(amount) where account_id = ?`, materialized via 26.4.1 below rather than summed live on every read).
- **Audit:** non-standard — immutable, append-only, no `updated_at`/`updated_by`/`deleted_at`. Corrections are new offsetting rows, never edits.
- **Business Rules:** Every insert into `knowledge_forest.ledger` MUST originate from an outbox-event-consuming worker, never directly from a user-facing API call — this is the primary anti-cheat boundary.

##### 26.4.1 Materialized Total Knowledge Score
Because summing `knowledge_forest.ledger` per account on every profile-page load would not scale, a materialized view `knowledge_forest.account_totals (account_id, total_xp, current_level, updated_at)` is refreshed incrementally: each insert into `knowledge_forest.ledger` also updates a denormalized `knowledge_forest.account_totals` row inside the same transaction (trigger-maintained), so `account_totals` is always consistent with the ledger — it is a *cache*, not a second source of truth, and can always be rebuilt by replaying the ledger.

#### `knowledge_forest.milestones`
`level_number` (PK, smallint), `knowledge_score_required` (integer, unique), `title` (varchar(100)). Seed data (Section 82), small reference table.

#### `forest.trees`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | |
| `topic_node_id` | uuid | No | — | FK → `forest.nodes.id` — the topic this tree represents |
| `growth_stage` | `forest_growth_stage` | No | `'seed'` | Derived from `knowledge_invested`, but stored (not computed on read) for fast map rendering |
| `knowledge_invested` | integer | No | `0` | Sum of Knowledge Score transactions tagged to this tree |
| `planted_at` | timestamptz | No | `now()` | |

- **Unique:** `uq_trees_account_topic` on `(account_id, topic_node_id)`.

#### `forest.nodes`
Hierarchical topic taxonomy: `id`, `parent_node_id` (self-FK, nullable), `name`, `slug`, `description`. Effectively a curated content taxonomy, edited by Admin (Section 31), read by all content modules for tagging.

#### `forest.node_progress`
| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `account_id` | uuid | No | — |
| `node_id` | uuid | No | — |
| `mastery_level` | smallint | No | `0` — `0`–`100` |
| `knowledge_score_earned` | integer | No | `0` |

- **Unique:** `uq_node_progress_account_node`.
- **Check:** `chk_node_progress_mastery_range` — `mastery_level between 0 and 100`.

#### `achievements.achievements`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `code` | varchar(64) | No | — | Stable identifier referenced in application code |
| `name` | varchar(150) | No | — | |
| `description` | text | Yes | null | |
| `icon_file_id` | uuid | Yes | null | |
| `criteria_type` | `achievements_criteria_type` | No | — | |
| `criteria_config` | jsonb | No | `'{}'` | e.g. `{"threshold": 10000}` for `knowledge_score_threshold` — see Appendix B |
| `knowledge_score_reward` | integer | No | `0` | |

- **Unique:** `uq_achievements_code`.

#### `achievements.account_achievements`
Composite PK `(account_id, achievement_id)`, plus `earned_at timestamptz not null`, `progress jsonb not null default '{}'` (partial-progress snapshot for streak/count achievements not yet complete — only rows with `earned_at` set represent *unlocked* achievements; in-progress tracking uses the same row, inserted at first progress and updated until completion, never re-inserted).

#### `leaderboards.leaderboards` / `leaderboards.entries`
`leaderboards`: `id`, `type varchar(32)` (e.g. `'xp'`, `'reading_streak'`), `period leaderboards_period`, `scope leaderboards_scope`.
`entries`: `id`, `leaderboard_id`, `account_id`, `rank integer`, `score bigint`, `period_start date`, `period_end date`. **Unique** `(leaderboard_id, account_id, period_start)`.

- **Performance Notes:** `leaderboards.entries` is **fully recomputed** per period by a batch job reading `knowledge_forest.ledger` (or other source ledgers) — it is a derived/cache table, never directly written by user actions, and is safe to truncate-and-rebuild per period. Live "current rank" for a logged-in user is served from Redis (Section 63), not a live query against this table.

### 26.5 Knowledge Forest ERD

```mermaid
erDiagram
    ACCOUNTS ||--o{ TREES : "grows"
    NODES ||--o{ TREES : "represents"
    NODES ||--o{ NODE_PROGRESS : "tracked per"
    ACCOUNTS ||--o{ KS_TRANSACTIONS : "earns"
    ACCOUNTS ||--o{ ACCOUNT_ACHIEVEMENTS : "unlocks"
    ACHIEVEMENTS ||--o{ ACCOUNT_ACHIEVEMENTS : "defines"
    LEADERBOARDS ||--o{ ENTRIES : "ranks"

    TREES {
        uuid id PK
        uuid account_id FK
        uuid topic_node_id FK
        forest_growth_stage growth_stage
        integer xp_invested
    }
    KS_TRANSACTIONS {
        uuid id PK
        uuid account_id FK
        integer amount
        knowledge_score_source_type source_type
    }
```

### 26.6 Relationships / Constraints
`trees.topic_node_id → forest.nodes.id`. `account_achievements.achievement_id → achievements.achievements.id`. No direct FK from `knowledge_forest.ledger.source_id` to source tables (polymorphic, app-validated) — by design, since the ledger must remain insertable even if a referenced source row is later hard-deleted in another schema.

### 26.7 Future Expansion
Seasonal forest resets/prestige mechanics, collaborative "shared forests" for Reading Rooms, achievement *tiers* (bronze/silver/gold variants of the same `code`).

### 26.8 Performance Notes
`knowledge_forest.ledger` will be the largest single table in the database within 18 months of launch at projected DAU (Section 76). Partitioned monthly (Section 54) from day one — not a retrofit. `leaderboards.entries` batch recomputation is scheduled off-peak and uses `INSERT ... ON CONFLICT` upserts to avoid lock contention with live reads.


---

## 27. Tournament Module

### 27.1 Purpose
Owns competitive structured events: tournament definitions, rounds, brackets, participants, matches, and results. Knowledge Score awarding from tournament outcomes is delegated to the Knowledge Score module via outbox events (Section 17).

### 27.2 Owned Tables
`tournaments.tournaments`, `tournaments.rounds`, `tournaments.participants`, `tournaments.matches`, `tournaments.results`.

### 27.3 Enums
```sql
create type tournaments_status as enum ('draft','registration_open','in_progress','completed','cancelled');
create type tournaments_type as enum ('knockout','round_robin','leaderboard_based');
create type tournaments_participant_status as enum ('registered','active','eliminated','withdrawn');
create type tournaments_match_status as enum ('scheduled','in_progress','completed','cancelled','forfeited');
```

### 27.4 Data Dictionary

#### `tournaments.tournaments`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `title` | varchar(200) | No | — | |
| `description` | text | Yes | null | |
| `type` | `tournaments_type` | No | — | |
| `status` | `tournaments_status` | No | `'draft'` | |
| `rules` | jsonb | No | `'{}'` | Scoring rules, eligibility — see Appendix B |
| `prize_pool_amount` | bigint | Yes | null | Minor units |
| `prize_pool_currency` | char(3) | Yes | null | |
| `registration_starts_at` | timestamptz | Yes | null | |
| `registration_ends_at` | timestamptz | Yes | null | |
| `starts_at` | timestamptz | Yes | null | |
| `ends_at` | timestamptz | Yes | null | |

- **Check:** `chk_tournaments_prize_pool_pair` — both amount and currency null, or both set.
- **Index:** `idx_tournaments_status`, `idx_tournaments_starts_at`.

#### `tournaments.rounds`
`id`, `tournament_id`, `round_number integer`, `name varchar(100)`, `starts_at`, `ends_at`. **Unique** `(tournament_id, round_number)`.

#### `tournaments.participants`
| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `tournament_id` | uuid | No | — |
| `account_id` | uuid | No | — |
| `seed` | integer | Yes | null |
| `status` | `tournaments_participant_status` | No | `'registered'` |

- **Unique:** `uq_participants_tournament_account`.

#### `tournaments.matches`
| Column | Type | Nullable | Default |
|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` |
| `round_id` | uuid | No | — |
| `participant_a_id` | uuid | Yes | null — null permitted for a bye |
| `participant_b_id` | uuid | Yes | null |
| `score_a` | integer | Yes | null |
| `score_b` | integer | Yes | null |
| `status` | `tournaments_match_status` | No | `'scheduled'` |
| `started_at` | timestamptz | Yes | null |
| `ended_at` | timestamptz | Yes | null |

- **Check:** `chk_matches_distinct_participants` — `participant_a_id is distinct from participant_b_id`.
- **Index:** `idx_matches_round_id`.

#### `tournaments.results`
*Purpose:* Final, immutable standing per participant per tournament — written once on tournament completion, never edited (a correction is a new row + the old row's `deleted_at`, audit-logged).

`id`, `tournament_id`, `account_id`, `final_rank integer`, `final_score bigint`, `xp_awarded integer`. **Unique** `(tournament_id, account_id)`.

### 27.5 Tournament ERD

```mermaid
erDiagram
    TOURNAMENTS ||--o{ ROUNDS : "structured into"
    TOURNAMENTS ||--o{ PARTICIPANTS : "registers"
    ROUNDS ||--o{ MATCHES : "schedules"
    PARTICIPANTS ||--o{ MATCHES : "competes in"
    TOURNAMENTS ||--o{ RESULTS : "finalizes"

    TOURNAMENTS {
        uuid id PK
        varchar title
        tournaments_type type
        tournaments_status status
    }
    MATCHES {
        uuid id PK
        uuid round_id FK
        uuid participant_a_id FK
        uuid participant_b_id FK
        tournaments_match_status status
    }
```

### 27.6 Flow Diagram — Tournament Flow

```mermaid
flowchart TD
    A[Tournament created: status=draft] --> B[Admin opens registration]
    B --> C[status=registration_open]
    C --> D[Accounts register as participants]
    D --> E{registration_ends_at reached?}
    E -- No --> D
    E -- Yes --> F[Generate bracket/rounds]
    F --> G[status=in_progress]
    G --> H[Matches played, scores recorded]
    H --> I{All rounds complete?}
    I -- No --> H
    I -- Yes --> J[Compute tournaments.results]
    J --> K[status=completed]
    K --> L[Outbox event: tournament.completed]
    L --> M[Knowledge Score service: award xp_awarded per participant]
    L --> N[Notification: results announcement]
```

### 27.7 Relationships / Constraints
`participants.tournament_id → tournaments.id`, `matches.round_id → rounds.id`, `matches.participant_a_id/b_id → participants.id` (RESTRICT). `results.tournament_id → tournaments.id`.

### 27.8 Future Expansion
Team-based tournaments (currently individual-only; would need a `tournaments.teams` table and a redesign of `participants` to reference either an account or a team), spectator/prediction markets.

### 27.9 Performance Notes
Bracket generation is a write-heavy batch operation (`matches` insert burst at round-start) — performed inside a single transaction per round to keep the bracket internally consistent; never built incrementally row-by-row from the API.


---

## 28. Notification Module

### 28.1 Purpose
Owns multi-channel (push/email/in-app) notification delivery state, templates, per-account preferences, and device-token registration for push delivery. Notifications module is a **consumer** of outbox events from every other module — it never decides *why* a notification fires, only *how* and *whether* (per preferences) it is delivered.

### 28.2 Owned Tables
`notifications.templates`, `notifications.notifications`, `notifications.preferences`, `notifications.delivery_logs`, `notifications.device_tokens`.

### 28.3 Enums
```sql
create type notifications_channel as enum ('push','email','in_app','sms');
create type notifications_status as enum ('pending','sent','delivered','failed','read');
```

### 28.4 Data Dictionary

#### `notifications.templates`
`id`, `code varchar(64) unique`, `channel notifications_channel`, `subject_template text`, `body_template text`, `language_id char(2)`. Multilingual via one row per `(code, channel, language_id)` rather than `shared.translations`, since templates need full-string substitution logic, not field-level swap.

#### `notifications.notifications`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | |
| `type` | varchar(64) | No | — | Matches a `notifications.templates.code` |
| `payload` | jsonb | No | `'{}'` | Template variables, e.g. `{"book_title": "...", "room_id": "..."}` |
| `channel` | `notifications_channel` | No | — | |
| `status` | `notifications_status` | No | `'pending'` | |
| `sent_at` | timestamptz | Yes | null | |
| `read_at` | timestamptz | Yes | null | |

- **Index:** `idx_notifications_account_unread_partial` — `(account_id, created_at desc) where read_at is null` (the single most common query: "my unread notifications").
- Partitioned monthly (Section 54).

#### `notifications.preferences`
Composite PK `(account_id, channel, type)`, plus `enabled boolean not null default true`. Absence of a row implies the system default for that `(channel, type)` pair (defaults defined in application config, not the DB).

#### `notifications.delivery_logs`
`id`, `notification_id`, `channel`, `provider varchar(32)` (e.g. `'fcm'`, `'sendgrid'`), `status varchar(32)`, `error text null`, `attempted_at timestamptz`. Append-only, one row per delivery attempt (supports retry-with-backoff visibility).

#### `notifications.device_tokens`
`id`, `account_id`, `platform users_device_platform`, `token varchar(255)`. (Note: overlaps conceptually with `users.devices`, Section 20.4 — `users.devices` is the registration record; this table is retained only for historical delivery-attempt joins and is populated by mirroring, not independently written. Flagged in Section 86 review checklist as a deduplication candidate for v2.)

### 28.5 Flow Diagram — Notification Delivery

```mermaid
flowchart TD
    A[Outbox event consumed, e.g. room.member_joined] --> B[Resolve notifications.templates by type+channel+locale]
    B --> C{Account preference enabled for this type+channel?}
    C -- No --> Z[Skip, no row created]
    C -- Yes --> D[INSERT notifications.notifications status=pending]
    D --> E[Dispatch to provider: FCM/APNs/SendGrid/etc.]
    E --> F[INSERT notifications.delivery_logs]
    F --> G{Provider ack success?}
    G -- Yes --> H[UPDATE status=sent/delivered]
    G -- No --> I{Retries remaining?}
    I -- Yes --> E
    I -- No --> J[UPDATE status=failed]
```

### 28.6 Relationships / Constraints
`notifications.account_id → auth.accounts.id`. `delivery_logs.notification_id → notifications.id`.

### 28.7 Future Expansion
Digest/batched notifications (grouping multiple events into one delivery), quiet-hours scheduling tied to `users.profiles.timezone`.

### 28.8 Performance Notes
`notifications.notifications` and `delivery_logs` are both high-write, time-decaying-relevance tables — strong candidates for aggressive retention (Section 85: 180 days) and the first tables archived per Section 55.

---

## 29. Payments Module

### 29.1 Purpose
Owns billing customers, payment methods, subscription plans, active subscriptions, invoices, transactions, refunds, and promotional codes. This module is the **system of record for entitlements** — what a given account is allowed to access based on payment status.

### 29.2 Owned Tables
`payments.customers`, `payments.payment_methods`, `payments.plans`, `payments.subscriptions`, `payments.invoices`, `payments.transactions`, `payments.refunds`, `payments.promo_codes`, `payments.promo_redemptions`.

### 29.3 Enums
```sql
create type payments_subscription_status as enum ('trialing','active','past_due','cancelled','expired');
create type payments_invoice_status as enum ('draft','open','paid','void','uncollectible');
create type payments_transaction_status as enum ('pending','succeeded','failed','refunded');
create type payments_transaction_type as enum ('charge','refund','adjustment');
```

### 29.4 Data Dictionary

#### `payments.customers`
`id`, `account_id` unique, `provider varchar(32)` (e.g. `'stripe'`), `provider_customer_id varchar(128)`. **Unique** `(provider, provider_customer_id)`.

#### `payments.payment_methods`
`id`, `customer_id`, `provider_payment_method_id`, `type varchar(32)`, `last4 char(4) null`, `brand varchar(32) null`, `expiry_month smallint null`, `expiry_year smallint null`, `is_default boolean default false`.

#### `payments.plans`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `code` | varchar(64) | No | — | unique, e.g. `'pro_monthly'` |
| `name` | varchar(100) | No | — | |
| `price_amount` | bigint | No | — | Minor units |
| `price_currency` | char(3) | No | — | |
| `billing_interval` | varchar(16) | No | — | `'month'`/`'year'` |
| `features` | jsonb | No | `'{}'` | Entitlement flags — see Appendix B |

#### `payments.subscriptions`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | |
| `plan_id` | uuid | No | — | |
| `status` | `payments_subscription_status` | No | `'trialing'` | |
| `current_period_start` | timestamptz | No | — | |
| `current_period_end` | timestamptz | No | — | |
| `cancel_at` | timestamptz | Yes | null | |
| `cancelled_at` | timestamptz | Yes | null | |

- **Index:** `idx_subscriptions_account_id`, `idx_subscriptions_status`, `idx_subscriptions_current_period_end` (renewal-job sweep).
- **Business Rules:** Only one **active-or-trialing** subscription per account at a time, enforced via partial unique index: `create unique index uq_subscriptions_one_active_per_account on payments.subscriptions(account_id) where status in ('trialing','active','past_due');`

#### `payments.invoices`
`id`, `subscription_id`, `amount bigint`, `currency char(3)`, `status payments_invoice_status`, `due_date date`, `paid_at timestamptz null`.

#### `payments.transactions`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `invoice_id` | uuid | Yes | null | |
| `provider_transaction_id` | varchar(128) | No | — | |
| `amount` | bigint | No | — | |
| `currency` | char(3) | No | — | |
| `type` | `payments_transaction_type` | No | — | |
| `status` | `payments_transaction_status` | No | `'pending'` | |

- **Unique:** `uq_transactions_provider_id` — idempotency guard against duplicate webhook delivery.
- **Audit:** non-standard — financial transactions are **never hard-deleted and never soft-deleted**; `deleted_at` is omitted entirely. Corrections are new `adjustment`/`refund` rows. This table is the closest thing in NIBLAN to a true accounting ledger and is held to the same immutability standard as `knowledge_forest.ledger`.

#### `payments.refunds`
`id`, `transaction_id`, `amount bigint`, `reason varchar(200)`, `status payments_transaction_status`.

#### `payments.promo_codes` / `payments.promo_redemptions`
`promo_codes`: `id`, `code citext unique`, `discount_type varchar(16)` (`'percent'`/`'fixed'`), `discount_value integer`, `max_redemptions integer null`, `expires_at timestamptz null`.
`promo_redemptions`: `id`, `promo_code_id`, `account_id`, `subscription_id`. **Unique** `(promo_code_id, account_id)` — one redemption per account per code.

#### `payments.creator_payouts`
*Purpose:* Records platform revenue share payouts to content creators for tips, subscriptions, and ad revenue.

| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `creator_account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `content_type` | varchar(32) | No | — | `'creation'`, `'article'`, `'voice_reading'` |
| `content_id` | uuid | No | — | Polymorphic reference to the content |
| `amount` | bigint | No | — | Gross amount in minor units |
| `platform_fee_amount` | bigint | No | — | Platform fee in minor units |
| `net_amount` | bigint | No | — | Creator net in minor units |
| `currency` | char(3) | No | — | ISO 4217 |
| `source` | varchar(32) | No | — | `'tip'`, `'subscription_share'`, `'ad_revenue'` |
| `status` | varchar(32) | No | `'pending'` | `'pending'`, `'processing'`, `'paid'`, `'failed'` |
| `paid_at` | timestamptz | Yes | null | |

- **Check:** `chk_creator_payouts_amount_positive` — `amount > 0`.
- **Check:** `chk_creator_payouts_fee_nonnegative` — `platform_fee_amount >= 0`.
- **Check:** `chk_creator_payouts_net_nonnegative` — `net_amount >= 0`.
- **Index:** `idx_creator_payouts_creator_id`, `idx_creator_payouts_status`, `idx_creator_payouts_paid_at`.
- **Business Rules:** Platform fee is 40% for tips, 20% for subscription share, 30% for ad revenue. Net amount = gross - platform_fee. Payouts are batched weekly for amounts above minimum threshold.

### 29.5 Payments ERD

```mermaid
erDiagram
    CUSTOMERS ||--o{ PAYMENT_METHODS : "owns"
    CUSTOMERS ||--o{ SUBSCRIPTIONS : "via account"
    PLANS ||--o{ SUBSCRIPTIONS : "subscribed to"
    SUBSCRIPTIONS ||--o{ INVOICES : "generates"
    INVOICES ||--o{ TRANSACTIONS : "settled by"
    TRANSACTIONS ||--o{ REFUNDS : "may have"
    ACCOUNTS ||--|| CUSTOMERS : "is"

    SUBSCRIPTIONS {
        uuid id PK
        uuid account_id FK
        uuid plan_id FK
        payments_subscription_status status
        timestamptz current_period_end
    }
    TRANSACTIONS {
        uuid id PK
        uuid invoice_id FK
        bigint amount
        payments_transaction_status status
    }
```

### 29.6 Flow Diagram — Subscription Purchase

```mermaid
flowchart TD
    A[Client selects plan] --> B[API: POST /payments/subscriptions]
    B --> C{Existing active/trialing subscription?}
    C -- Yes --> X[409 Conflict — must cancel/upgrade existing]
    C -- No --> D[Create/reuse payments.customers row]
    D --> E[Call payment provider: create subscription]
    E --> F{Provider success?}
    F -- No --> Y[Return error to client]
    F -- Yes --> G[INSERT payments.subscriptions status=trialing/active]
    G --> H[INSERT payments.invoices]
    H --> I[Outbox event: subscription.created]
    I --> J[Entitlements cache refreshed: Redis]
    I --> K[Notification: welcome email]
```

### 29.7 Relationships / Constraints
`subscriptions.account_id → auth.accounts.id`, `subscriptions.plan_id → plans.id` (RESTRICT — a plan in use cannot be hard-deleted, only deactivated via `is_active` flag on a future plan-status column, see 29.8).

### 29.8 Future Expansion
Usage-based billing components (would extend `ai.usage_logs` into billable line items), team/family plans (one subscription, multiple `account_id` seats — needs a new `payments.subscription_seats` join table), dunning workflow state machine for `past_due` recovery.

### 29.9 Performance Notes
`payments.transactions` uniqueness on `provider_transaction_id` is the critical idempotency defense against duplicate webhook processing — this index must never be dropped or made non-unique under any migration.


---

## 30. Search Module

### 30.1 Purpose
NIBLAN search is **OpenSearch-backed** for ranking/relevance and cross-entity discovery, with **PostgreSQL owning orchestration metadata only** — index job state, query analytics, saved searches, and synonym configuration. OpenSearch itself holds no data that cannot be rebuilt from Postgres (Principle P1).

### 30.2 Owned Tables (PostgreSQL side)
`search.index_jobs`, `search.query_logs`, `search.saved_searches`, `search.synonyms`.

### 30.3 Data Dictionary

#### `search.index_jobs`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `entity_type` | varchar(32) | No | — | `'book'`/`'article'`/`'podcast_episode'`/`'forest_node'` |
| `entity_id` | uuid | No | — | |
| `action` | varchar(16) | No | — | `'index'`/`'update'`/`'delete'` |
| `status` | varchar(16) | No | `'pending'` | `pending`/`processing`/`done`/`failed` |
| `attempted_at` | timestamptz | Yes | null | |

Consumed from `shared.outbox_events` (any content-module mutation enqueues a job here, decoupling reindex timing from the originating transaction). Partitioned weekly given high churn and short retention (7 days after `done`).

#### `search.query_logs`
`id`, `account_id null` (anonymous search permitted), `query_text varchar(500)`, `filters jsonb`, `result_count integer`, `created_at`. Feeds search-quality analytics and "trending searches." Partitioned monthly.

#### `search.saved_searches`
`id`, `account_id`, `query varchar(500)`, `filters jsonb`, `notify_on_new_results boolean default false`.

#### `search.synonyms`
`id`, `term varchar(100)`, `synonym varchar(100)`, `language_id char(2)`. Feeds the OpenSearch synonym analyzer (Section 30.5) — Postgres is the editable source; a deploy step pushes this into the OpenSearch synonym filter configuration.

### 30.4 OpenSearch Index Mapping

NIBLAN maintains one OpenSearch index per searchable entity type, fronted by an alias for zero-downtime reindexing (`books_v1` → alias `books_search`).

```json
{
  "mappings": {
    "properties": {
      "id":              { "type": "keyword" },
      "title":           { "type": "text", "analyzer": "standard", "fields": { "raw": { "type": "keyword" } } },
      "description":     { "type": "text" },
      "language":        { "type": "keyword" },
      "category_slugs":  { "type": "keyword" },
      "author_names":    { "type": "text" },
      "published_at":    { "type": "date" },
      "average_rating":  { "type": "float" },
      "view_count":      { "type": "long" },
      "status":          { "type": "keyword" }
    }
  },
  "settings": {
    "analysis": {
      "filter": { "NIBLAN_synonyms": { "type": "synonym", "synonyms_path": "analyzers/NIBLAN_synonyms.txt" } },
      "analyzer": { "NIBLAN_text": { "tokenizer": "standard", "filter": ["lowercase", "NIBLAN_synonyms"] } }
    }
  }
}
```

Each content module (Books, Articles, Podcasts, Forest) defines its own mapping following this template; field sets differ but the indexing pipeline (outbox → `search.index_jobs` → OpenSearch bulk API) is identical.

### 30.5 Relationships / Constraints
`search.index_jobs` has no FK to source tables (polymorphic, decoupled by design — the entity may already be hard-deleted by the time a `'delete'` job processes, which is expected and not an error).

### 30.6 Future Expansion
Personalized ranking (re-ranking using `ai.embeddings` similarity + a user's Forest mastery profile), federated search across all content types in a single query (currently one OpenSearch query per entity type, merged client-side).

### 30.7 Performance Notes
`search.index_jobs` backlog depth is a key health metric (Section 78) — sustained backlog growth indicates the indexing worker pool is undersized relative to write volume.

---

## 31. Administration Module

### 31.1 Purpose
Owns back-office RBAC (distinct from product-facing `users.roles`, Section 20), the content moderation queue, user-submitted reports, feature flags, and system-wide settings. Admin Dashboard reads other modules' data through dedicated read-only views, never live cross-schema joins in ad-hoc admin queries (Section 17).

### 31.2 Owned Tables
`admin.roles`, `admin.permissions`, `admin.role_permissions`, `admin.admin_account_roles`, `admin.audit_log`, `admin.feature_flags`, `admin.system_settings`, `admin.moderation_queue`, `admin.reports`.

### 31.3 Enums
```sql
create type admin_moderation_status as enum ('pending','approved','rejected','escalated');
create type admin_report_reason as enum ('spam','harassment','copyright','inappropriate_content','other');
```

### 31.4 Data Dictionary

#### `admin.roles` / `admin.permissions` / `admin.role_permissions`
Standard RBAC join: `roles(id, code unique, name)`, `permissions(id, code unique, description)`, `role_permissions(role_id, permission_id)` composite PK. Distinct schema from `users.roles` (Section 20) — back-office permissions (`'manage_content'`, `'issue_refunds'`, `'ban_account'`) are never exposed as product-facing badges.

#### `admin.admin_account_roles`
`account_id`, `role_id` composite PK, `granted_by`, `granted_at`. Only accounts with ≥1 row here can authenticate into the Admin Dashboard at all (checked at the API gateway layer before any admin route executes).

#### `admin.audit_log`
Admin-specific action log — distinct from `shared.audit_log` (Section 18.6) in that it captures *which admin tool/route* was used, not generic field diffs: `id`, `admin_account_id`, `action varchar(64)`, `target_entity_type`, `target_entity_id`, `metadata jsonb`, `created_at`. Append-only, partitioned monthly.

#### `admin.feature_flags`
`id`, `key varchar(100) unique`, `description text`, `is_enabled boolean default false`, `rollout_percentage smallint default 0`, `rules jsonb default '{}'` (targeting rules — see Appendix B). Mirrored to `shared.feature_flags` for low-latency read access by other services (Section 18.8); this table is the write-owner.

#### `admin.system_settings`
Simple key-value: `key varchar(100) primary key`, `value jsonb`, `description text`. Used for sitewide configuration that doesn't warrant a dedicated table (maintenance-mode toggle, global announcement banner text, etc).

#### `admin.moderation_queue`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `entity_type` | varchar(32) | No | — | |
| `entity_id` | uuid | No | — | |
| `reason` | varchar(200) | No | — | |
| `status` | `admin_moderation_status` | No | `'pending'` | |
| `reviewed_by` | uuid | Yes | null | |
| `reviewed_at` | timestamptz | Yes | null | |

- **Index:** `idx_moderation_queue_status` (queue worklist).

#### `admin.reports`
`id`, `entity_type`, `entity_id`, `reporter_account_id`, `reason admin_report_reason`, `details text null`, `status admin_moderation_status default 'pending'`. Distinct from `moderation_queue`: a `report` is a user complaint; it may or may not generate a `moderation_queue` entry depending on triage rules (application-layer logic, not a DB trigger, since triage rules change frequently).

### 31.5 Admin ERD

```mermaid
erDiagram
    ROLES ||--o{ ROLE_PERMISSIONS : "grants"
    PERMISSIONS ||--o{ ROLE_PERMISSIONS : "granted via"
    ACCOUNTS ||--o{ ADMIN_ACCOUNT_ROLES : "assigned"
    ROLES ||--o{ ADMIN_ACCOUNT_ROLES : "assigned to"
    ACCOUNTS ||--o{ REPORTS : "files"
    REPORTS ||--o{ MODERATION_QUEUE : "may escalate to"

    MODERATION_QUEUE {
        uuid id PK
        varchar entity_type
        uuid entity_id
        admin_moderation_status status
    }
```

### 31.6 Read-Only Cross-Module Views
Admin Dashboard's content/user lookup screens are backed by dedicated views such as `admin.v_account_overview` (joining `auth.accounts`, `users.profiles`, `payments.subscriptions` status, and `knowledge_forest.account_totals`), created with `security_barrier` and granted `SELECT` only to the `admin_readonly` Postgres role (Section 82.3) — this is the one sanctioned exception to the "no ad-hoc cross-schema joins" rule, because it is centrally defined, reviewed, and versioned in this spec rather than scattered across admin feature code.

### 31.7 Relationships / Constraints
`role_permissions`, `admin_account_roles` composite PKs as described. `moderation_queue.reviewed_by → auth.accounts.id`.

### 31.8 Future Expansion
Granular per-resource permissions (currently role-based only, not attribute-based), moderation SLA tracking/escalation timers, A/B experiment assignment tables (currently out of scope, would likely live alongside `feature_flags`).

### 31.9 Performance Notes
`admin.audit_log` and `admin.moderation_queue` are low-volume relative to product tables; no special partitioning urgency, but `admin.audit_log` still follows the standard monthly-partition convention for consistency and future-proofing.


---


---

## 32. Educational Intelligence Module

### 32.1 Purpose
Owns educational analytics, insights, and learning intelligence derived from platform activity across all content modules. Consumes events via the Outbox Pattern; read-only relative to source modules.

### 32.2 Owned Tables
`ei.metrics`, `ei.kpis`, `ei.insights`, `ei.reflections`, `ei.historical_snapshots`.

### 32.3 Enums
```sql
create type ei_metric_type as enum ('knowledge_growth','reading_diversity','learning_consistency','engagement_depth','completion_rate');
create type ei_kpi_type as enum ('weekly_active_learners','monthly_knowledge_growth','average_completion_rate','retention_rate');
create type ei_insight_type as enum ('strength_area','growth_opportunity','learning_pattern','recommendation');
create type ei_snapshot_type as enum ('daily','weekly','monthly');
```

### 32.4 Data Dictionary

#### `ei.metrics`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `metric_type` | `ei_metric_type` | No | — | |
| `value` | numeric(10,4) | No | — | Calculated metric value |
| `unit` | varchar(32) | No | — | Unit of measurement |
| `period_start` | timestamptz | No | — | Start of measurement period |
| `period_end` | timestamptz | No | — | End of measurement period |
| `data_source` | varchar(128) | No | — | Source table or event |

- **Index:** `idx_metrics_account_type_period` on `(account_id, metric_type, period_end desc)`.

#### `ei.kpis`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `kpi_type` | `ei_kpi_type` | No | — | |
| `value` | numeric(10,4) | No | — | Aggregated KPI value |
| `dimension` | varchar(64) | Yes | null | Optional dimension (e.g., category, country) |
| `period_start` | timestamptz | No | — | |
| `period_end` | timestamptz | No | — | |

#### `ei.insights`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `insight_type` | `ei_insight_type` | No | — | |
| `title` | varchar(256) | No | — | Human-readable insight title |
| `description` | text | No | — | Detailed insight text |
| `confidence` | numeric(3,2) | No | — | 0.00–1.00 |
| `supporting_metrics` | jsonb | Yes | null | JSON array of `{metric_type, value, period}` |
| `generated_at` | timestamptz | No | `now()` | |
| `dismissed_at` | timestamptz | Yes | null | |

- **Index:** `idx_insights_account_id_generated_at` on `(account_id, generated_at desc)`.

#### `ei.reflections`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `period_start` | timestamptz | No | — | |
| `period_end` | timestamptz | No | — | |
| `reflection_text` | text | Yes | null | User-written reflection |
| `ai_summary` | text | Yes | null | AI-generated summary of the period |
| `prompts` | jsonb | Yes | null | Prompts shown to the user |

#### `ei.historical_snapshots`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `snapshot_type` | `ei_snapshot_type` | No | — | |
| `snapshot_date` | date | No | — | |
| `account_id` | uuid | Yes | null | NULL for platform-wide snapshots |
| `data` | jsonb | No | — | Full snapshot of all metrics/KPIs for the period |

- **Index:** `idx_snapshots_type_date_account` on `(snapshot_type, snapshot_date, account_id)`.

### 32.5 Relationships / Constraints
`metrics.account_id → auth.accounts.id` (RESTRICT). `insights.account_id → auth.accounts.id` (RESTRICT). `reflections.account_id → auth.accounts.id` (RESTRICT).

### 32.6 Future Expansion
Predictive learning-health scores, institutional cohort analytics tables, real-time streaming metrics pipeline.

### 32.7 Performance Notes
`ei.metrics` and `ei.historical_snapshots` are batch-computed, high-write tables — partitioned monthly. `ei.insights` generation is an offline, scheduled job; insights are served from the table directly (low read volume relative to compute cost).


---

## 33. Content Creation Module

### 33.1 Purpose
Owns the creator content lifecycle: creation records, content type registry, and type metadata for all user-generated content.

### 33.2 Owned Tables
`content_creation.creations`, `content_creation.registry`, `content_creation.types`.

### 33.3 Enums
```sql
create type content_creation_status as enum ('draft','processing','moderation','published','updated','archived');
```

### 33.4 Data Dictionary

#### `content_creation.creations`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `content_type_id` | uuid | No | — | FK → `content_creation.types.id` |
| `title` | varchar(300) | No | — | |
| `description` | text | Yes | null | |
| `status` | `content_creation_status` | No | `'draft'` | |
| `source_book_id` | uuid | Yes | null | FK → `books.books.id` |
| `source_article_id` | uuid | Yes | null | FK → `articles.articles.id` |
| `published_at` | timestamptz | Yes | null | |
| `version` | integer | No | `1` | |
| `metadata` | jsonb | No | `'{}'` | Type-specific extensible attributes |

- **Index:** `idx_creations_account_id`, `idx_creations_status`, `idx_creations_published_at`.

#### `content_creation.registry`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `type_code` | varchar(64) | No | — | Unique, e.g. `'voice_reading'` |
| `type_name` | varchar(100) | No | — | Display name |
| `handler_module` | varchar(64) | No | — | Owning service module |
| `is_enabled` | boolean | No | `true` | |
| `config_schema` | jsonb | No | `'{}'` | JSON Schema for type config validation |

- **Unique:** `uq_registry_type_code`.

#### `content_creation.types`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `type_code` | varchar(64) | No | — | FK → `content_creation.registry.type_code` |
| `display_name` | varchar(100) | No | — | |
| `description` | text | Yes | null | |
| `allowed_effects` | jsonb | No | `'[]'` | Array of permitted effect type codes |
| `max_effects_per_segment` | integer | Yes | null | Null = unlimited |
| `is_searchable` | boolean | No | `true` | |

### 33.5 Relationships / Constraints
`creations.content_type_id → content_creation.types.id` (RESTRICT). `types.type_code → content_creation.registry.type_code` (RESTRICT).

### 33.6 Future Expansion
Collaborative creation (multiple `account_id` editors), creation revision history table, content fork/derivation tracking.

### 33.7 Performance Notes
`content_creation.creations` will grow with creator adoption; index on `(account_id, status)` supports creator-dashboard listing queries.


---

## 34. Voice Reading Module

### 34.1 Purpose
Owns audio recordings of creator content, their processing pipeline, waveform data, and text-audio synchronization.

### 34.2 Owned Tables
`voice_reading.recordings`, `voice_reading.processing_jobs`, `voice_reading.waveforms`, `voice_reading.sync_data`.

### 34.3 Enums
```sql
create type voice_reading_recording_status as enum ('pending','processing','ready','failed','archived');
create type voice_reading_job_type as enum ('transcription','noise_reduction','format_conversion');
create type voice_reading_job_status as enum ('queued','processing','completed','failed');
```

### 34.4 Data Dictionary

#### `voice_reading.recordings`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `creation_id` | uuid | No | — | FK → `content_creation.creations.id` |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `audio_file_id` | uuid | Yes | null | FK → `shared.files.id` |
| `duration_seconds` | integer | Yes | null | |
| `status` | `voice_reading_recording_status` | No | `'pending'` | |
| `transcript_text` | text | Yes | null | Auto-generated or corrected transcript |
| `processing_metadata` | jsonb | No | `'{}'` | Pipeline state, model versions |

- **Index:** `idx_recordings_creation_id`, `idx_recordings_account_id`.

#### `voice_reading.processing_jobs`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `recording_id` | uuid | No | — | FK → `voice_reading.recordings.id` |
| `job_type` | `voice_reading_job_type` | No | — | |
| `status` | `voice_reading_job_status` | No | `'queued'` | |
| `attempt_count` | integer | No | `0` | |
| `result` | jsonb | Yes | null | Output data, errors |

- **Index:** `idx_processing_jobs_recording_id`.

#### `voice_reading.waveforms`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `recording_id` | uuid | No | — | FK → `voice_reading.recordings.id` |
| `waveform_data` | jsonb | No | — | Array of ~1000 normalized amplitude values |
| `sample_rate` | integer | No | — | e.g. 44100 |

- **Unique:** `uq_waveforms_recording_id`.

#### `voice_reading.sync_data`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `recording_id` | uuid | No | — | FK → `voice_reading.recordings.id` |
| `segment_index` | integer | No | — | |
| `start_ms` | integer | No | — | |
| `end_ms` | integer | No | — | |
| `text_start_char` | integer | No | — | |
| `text_end_char` | integer | No | — | |

- **Unique:** `uq_sync_data_recording_segment` on `(recording_id, segment_index)`.

### 34.5 Relationships / Constraints
`recordings.creation_id → content_creation.creations.id` (RESTRICT). `processing_jobs.recording_id → voice_reading.recordings.id` (CASCADE on hard delete — jobs are meaningless without their recording). `waveforms.recording_id → voice_reading.recordings.id` (CASCADE). `sync_data.recording_id → voice_reading.recordings.id` (CASCADE).

### 34.6 Future Expansion
Multi-speaker diarization data, emotion/tone analysis results, real-time streaming chunk tables.

### 34.7 Performance Notes
`waveform_data` JSONB is bounded (~1000 floats ≈ 16KB) and queried by `recording_id` only — no need for separate normalization. `sync_data` may grow large for long-form content; consider partitioning if per-recording segment count exceeds 10k.


---

## 35. Text Edit Module

### 35.1 Purpose
Owns text-based editing workflows for creator content: edit sessions, segments, and applied effects.

### 35.2 Owned Tables
`text_edit.edits`, `text_edit.segments`, `text_edit.effects`.

### 35.3 Enums
```sql
create type text_edit_status as enum ('draft','in_review','approved','rejected');
create type text_edit_effect_type as enum ('highlight','bold','italic','underline','color_change','font_change');
```

### 35.4 Data Dictionary

#### `text_edit.edits`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `creation_id` | uuid | No | — | FK → `content_creation.creations.id` |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `status` | `text_edit_status` | No | `'draft'` | |
| `version` | integer | No | `1` | |
| `validated_at` | timestamptz | Yes | null | |

- **Index:** `idx_edits_creation_id`, `idx_edits_account_id`.

#### `text_edit.segments`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `edit_id` | uuid | No | — | FK → `text_edit.edits.id` |
| `segment_index` | integer | No | — | Ordering within the edit |
| `start_ms` | integer | Yes | null | Temporal start (for synced content) |
| `end_ms` | integer | Yes | null | Temporal end |
| `text_start_char` | integer | No | — | |
| `text_end_char` | integer | No | — | |

- **Unique:** `uq_segments_edit_index` on `(edit_id, segment_index)`.

#### `text_edit.effects`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `segment_id` | uuid | No | — | FK → `text_edit.segments.id` |
| `effect_type` | `text_edit_effect_type` | No | — | |
| `start_ms` | integer | Yes | null | Effect start within segment |
| `duration_ms` | integer | Yes | null | Effect duration |
| `target` | varchar(64) | Yes | null | Target element identifier |
| `config` | jsonb | No | `'{}'` | Effect-specific parameters (color hex, font name) |

- **Index:** `idx_effects_segment_id`.

### 35.5 Relationships / Constraints
`edits.creation_id → content_creation.creations.id` (RESTRICT). `segments.edit_id → text_edit.edits.id` (CASCADE). `effects.segment_id → text_edit.segments.id` (CASCADE).

### 35.6 Future Expansion
Multi-user collaborative edit locks, edit suggestion/review workflow, effect animation keyframes.

### 35.7 Performance Notes
Segments and effects are loaded together for edit playback — a composite index on `(edit_id, segment_index)` with an FK join to effects covers the hot path.


---

## 36. Advertisement Module

### 36.1 Purpose
Owns ad campaign definitions, impression tracking, and placement configuration for creator-monetized and platform-sponsored advertising.

### 36.2 Owned Tables
`advertisement.campaigns`, `advertisement.impressions`, `advertisement.placements`.

### 36.3 Enums
```sql
create type advertisement_campaign_status as enum ('draft','active','paused','completed','cancelled');
create type advertisement_ad_type as enum ('preroll','midroll','postroll','banner','sponsored_content');
create type advertisement_placement_type as enum ('in_content','sidebar','feed','overlay');
```

### 36.4 Data Dictionary

#### `advertisement.campaigns`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` (advertiser) |
| `name` | varchar(200) | No | — | |
| `status` | `advertisement_campaign_status` | No | `'draft'` | |
| `budget_amount` | bigint | Yes | null | Minor units |
| `budget_currency` | char(3) | Yes | null | |
| `start_date` | date | Yes | null | |
| `end_date` | date | Yes | null | |
| `targeting_config` | jsonb | No | `'{}'` | Audience targeting rules |
| `is_religious` | boolean | No | `false` | Flag for religious-content compliance |

- **Check:** `chk_campaigns_budget_pair` — both amount and currency null, or both set.
- **Index:** `idx_campaigns_account_id`, `idx_campaigns_status`.

#### `advertisement.impressions`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `campaign_id` | uuid | No | — | FK → `advertisement.campaigns.id` |
| `creation_id` | uuid | Yes | null | FK → `content_creation.creations.id` (the content carrying the ad) |
| `account_id` | uuid | Yes | null | FK → `auth.accounts.id` (viewer) |
| `completed` | boolean | No | `false` | True if ad was watched to completion |
| `skipped_at_ms` | integer | Yes | null | Millisecond timestamp of skip, if skipped |
| `ad_type` | `advertisement_ad_type` | No | — | |
| `resumed_at` | timestamptz | Yes | null | When content playback resumed after ad |

- **Index:** `idx_impressions_campaign_id`, `idx_impressions_creation_id`.

#### `advertisement.placements`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `campaign_id` | uuid | No | — | FK → `advertisement.campaigns.id` |
| `placement_type` | `advertisement_placement_type` | No | — | |
| `config` | jsonb | No | `'{}'` | Placement-specific parameters |

- **Index:** `idx_placements_campaign_id`.

### 36.5 Relationships / Constraints
`impressions.campaign_id → advertisement.campaigns.id` (RESTRICT). `placements.campaign_id → advertisement.campaigns.id` (CASCADE).

### 36.6 Future Expansion
Programmatic bidding state tables, A/B test variant assignment, frequency-capping enforcement tables.

### 36.7 Performance Notes
`advertisement.impressions` is a high-write table — partitioned monthly. Aggregated reporting reads use materialized views refreshed hourly.


---

## 37. Content Storage Module

### 37.1 Purpose
Owns the physical storage metadata for creator content binaries: blob tracking, storage tiering, and lifecycle management.

### 37.2 Owned Tables
`content_storage.blobs`, `content_storage.lifecycle_rules`.

### 37.3 Enums
```sql
create type content_storage_class as enum ('hot','warm','cold','archive');
create type content_storage_lifecycle_stage as enum ('uploading','active','pending_transition','transferred','deleted');
```

### 37.4 Data Dictionary

#### `content_storage.blobs`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `creation_id` | uuid | No | — | FK → `content_creation.creations.id` |
| `storage_path` | text | No | — | Canonical path in object storage |
| `storage_class` | `content_storage_class` | No | `'hot'` | |
| `size_bytes` | bigint | No | — | |
| `checksum` | char(64) | No | — | SHA-256 |
| `lifecycle_stage` | `content_storage_lifecycle_stage` | No | `'active'` | |

- **Unique:** `uq_blobs_creation_path` on `(creation_id, storage_path)`.
- **Index:** `idx_blobs_creation_id`, `idx_blobs_lifecycle_stage`.

#### `content_storage.lifecycle_rules`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `stage_name` | varchar(64) | No | — | e.g. `'active_to_warm'` |
| `duration_days` | integer | No | — | Days before transition trigger |
| `transition_action` | varchar(32) | No | — | `'move'`, `'compress'`, `'delete'` |
| `target_storage_class` | `content_storage_class` | Yes | null | Destination class |

- **Unique:** `uq_lifecycle_rules_stage_name`.

### 37.5 Relationships / Constraints
`blobs.creation_id → content_creation.creations.id` (RESTRICT).

### 37.6 Future Expansion
Multi-region replication tracking, CDN invalidation job queue, content-delivery optimization metadata.

### 37.7 Performance Notes
`content_storage.blobs` is read-heavy (every content delivery request resolves a path) but low-write relative to impressions or progress tables. A covering index on `(creation_id, lifecycle_stage)` supports both delivery and lifecycle-sweep queries.


---

## 38. Creator Analytics Module

### 38.1 Purpose
Owns per-creator and per-content analytics: daily metrics, creator summaries, and raw engagement events. Consumes Educational Intelligence API; does not query `ei.*` directly.

### 38.2 Owned Tables
`creator_analytics.daily_metrics`, `creator_analytics.creator_summaries`, `creator_analytics.engagement_events`.

### 38.3 Enums
```sql
create type creator_analytics_event_type as enum ('view','like','share','comment','follow','unfollow','revenue');
```

### 38.4 Data Dictionary

#### `creator_analytics.daily_metrics`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `creation_id` | uuid | No | — | FK → `content_creation.creations.id` |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` (creator) |
| `metric_date` | date | No | — | |
| `views` | bigint | No | `0` | |
| `likes` | bigint | No | `0` | |
| `shares` | bigint | No | `0` | |
| `comments` | bigint | No | `0` | |
| `revenue_amount` | bigint | Yes | null | Minor units |
| `revenue_currency` | char(3) | Yes | null | |

- **Unique:** `uq_daily_metrics_creation_date` on `(creation_id, metric_date)`.
- **Index:** `idx_daily_metrics_account_id_date`.

#### `creator_analytics.creator_summaries`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `period_start` | date | No | — | |
| `period_end` | date | No | — | |
| `total_creations` | integer | No | `0` | |
| `total_views` | bigint | No | `0` | |
| `total_revenue` | bigint | No | `0` | Minor units |
| `follower_count` | integer | No | `0` | Snapshot at period_end |

- **Unique:** `uq_creator_summaries_account_period` on `(account_id, period_start, period_end)`.

#### `creator_analytics.engagement_events`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `creation_id` | uuid | No | — | FK → `content_creation.creations.id` |
| `account_id` | uuid | Yes | null | FK → `auth.accounts.id` (viewer); null for anonymous |
| `event_type` | `creator_analytics_event_type` | No | — | |
| `event_timestamp` | timestamptz | No | `now()` | |
| `metadata` | jsonb | No | `'{}'` | Event-specific context |

- **Index:** `idx_engagement_events_creation_timestamp` on `(creation_id, event_timestamp desc)`.

### 38.5 Relationships / Constraints
`daily_metrics.creation_id → content_creation.creations.id` (RESTRICT). `creator_summaries.account_id → auth.accounts.id` (RESTRICT).

### 38.6 Future Expansion
Real-time analytics streaming tables, cohort retention matrices, geographic/demographic breakdown tables.

### 38.7 Performance Notes
`engagement_events` is the highest-write table in this module — partitioned monthly. `daily_metrics` and `creator_summaries` are batch-aggregated and updated by scheduled jobs, not written directly from the API.


---

## 39. Creator Achievements Module

### 39.1 Purpose
Owns creator-specific achievement catalog, unlock state, and progress tracking. Distinct from the platform-wide `achievements` schema (Section 26) which is learner/gamification-focused.

### 39.2 Owned Tables
`creator_achievements.achievements`, `creator_achievements.account_achievements`, `creator_achievements.progress`.

### 39.3 Enums
```sql
create type creator_achievements_criteria_type as enum ('creation_count','follower_milestone','engagement_threshold','quality_streak','revenue_milestone','community_contribution');
```

### 39.4 Data Dictionary

#### `creator_achievements.achievements`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `code` | varchar(64) | No | — | Stable identifier |
| `name` | varchar(150) | No | — | |
| `description` | text | Yes | null | |
| `criteria_type` | `creator_achievements_criteria_type` | No | — | |
| `criteria_config` | jsonb | No | `'{}'` | Thresholds, target values |
| `icon_url` | text | Yes | null | |

- **Unique:** `uq_creator_achievements_code`.

#### `creator_achievements.account_achievements`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `achievement_id` | uuid | No | — | FK → `creator_achievements.achievements.id` |
| `earned_at` | timestamptz | Yes | null | Null = in progress |
| `progress_snapshot` | jsonb | No | `'{}'` | Snapshot at unlock time |

- **Unique:** `uq_creator_account_achievements` on `(account_id, achievement_id)`.

#### `creator_achievements.progress`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `achievement_id` | uuid | No | — | FK → `creator_achievements.achievements.id` |
| `current_value` | integer | No | `0` | |
| `target_value` | integer | No | — | |
| `updated_at` | timestamptz | No | `now()` | |

- **Unique:** `uq_creator_progress_account_achievement` on `(account_id, achievement_id)`.

### 39.5 Relationships / Constraints
`account_achievements.achievement_id → creator_achievements.achievements.id` (RESTRICT). `progress.achievement_id → creator_achievements.achievements.id` (RESTRICT).

### 39.6 Future Expansion
Achievement tiers (bronze/silver/gold), time-limited challenges, team/collaborative creator achievements.

### 39.7 Performance Notes
`creator_achievements.progress` is read on every creator-dashboard load; keep hot data in Redis with a short TTL, invalidated by progress-update events.


---

## 40. Community Feed Module

### 40.1 Purpose
Owns feed item scoring and subscription cursors for the creator/community content discovery feed.

### 40.2 Owned Tables
`community_feed.items`, `community_feed.subscriptions`.

### 40.3 Enums
```sql
create type community_feed_feed_type as enum ('following','trending','recommended','newest');
```

### 40.4 Data Dictionary

#### `community_feed.items`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `creation_id` | uuid | No | — | FK → `content_creation.creations.id` |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` (creator) |
| `feed_type` | `community_feed_feed_type` | No | — | |
| `score` | numeric(10,4) | Yes | null | Ranking score; null for chronological feeds |
| `published_at` | timestamptz | No | `now()` | |

- **Index:** `idx_feed_items_feed_type_score` on `(feed_type, score desc)` partial `where score is not null`.
- **Index:** `idx_feed_items_published_at` on `(published_at desc)`.

#### `community_feed.subscriptions`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `feed_type` | `community_feed_feed_type` | No | — | |
| `last_seen_at` | timestamptz | Yes | null | |
| `cursor` | varchar(255) | Yes | null | Opaque pagination cursor |

- **Unique:** `uq_subscriptions_account_feed_type` on `(account_id, feed_type)`.

### 40.5 Relationships / Constraints
`items.creation_id → content_creation.creations.id` (RESTRICT). `items.account_id → auth.accounts.id` (RESTRICT).

### 40.6 Future Expansion
Feed personalization weights per user, feed A/B test assignment, moderation-state filtering.

### 40.7 Performance Notes
`community_feed.items` is read-heavy; the partial index on `(feed_type, score)` is critical for "trending" and "recommended" feed latency. Item rows are soft-deleted when the underlying `content_creation.creations` is archived.


---

## 41. Synchronization Engine Module

### 41.1 Purpose
Owns cross-device synchronization state for creator content: sync sessions, conflict resolution, and per-device last-sync tracking.

### 41.2 Owned Tables
`synchronization_engine.sync_sessions`, `synchronization_engine.conflicts`, `synchronization_engine.device_states`.

### 41.3 Enums
```sql
create type synchronization_engine_sync_status as enum ('pending','in_progress','completed','failed');
create type synchronization_engine_conflict_resolution as enum ('client_wins','server_wins','merge');
```

### 41.4 Data Dictionary

#### `synchronization_engine.sync_sessions`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `device_id` | varchar(128) | No | — | Client-reported device identifier |
| `started_at` | timestamptz | No | `now()` | |
| `completed_at` | timestamptz | Yes | null | |
| `status` | `synchronization_engine_sync_status` | No | `'pending'` | |
| `changes_count` | integer | Yes | null | Number of changes in this session |

- **Index:** `idx_sync_sessions_account_device` on `(account_id, device_id)`.

#### `synchronization_engine.conflicts`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `session_id` | uuid | No | — | FK → `synchronization_engine.sync_sessions.id` |
| `creation_id` | uuid | No | — | FK → `content_creation.creations.id` |
| `field_path` | varchar(255) | No | — | Dotted path to conflicting field |
| `server_value` | jsonb | Yes | null | |
| `client_value` | jsonb | Yes | null | |
| `resolution` | `synchronization_engine_conflict_resolution` | Yes | null | Null = unresolved |
| `resolved_at` | timestamptz | Yes | null | |

- **Index:** `idx_conflicts_session_id`.

#### `synchronization_engine.device_states`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `device_id` | varchar(128) | No | — | |
| `last_sync_at` | timestamptz | Yes | null | |
| `client_version` | varchar(32) | Yes | null | App version at last sync |

- **Unique:** `uq_device_states_account_device` on `(account_id, device_id)`.

### 41.5 Relationships / Constraints
`sync_sessions.account_id → auth.accounts.id` (RESTRICT). `conflicts.session_id → synchronization_engine.sync_sessions.id` (CASCADE). `device_states.account_id → auth.accounts.id` (RESTRICT).

### 41.6 Future Expansion
Offline-first operation log (`sync_operations`), delta-compression for large content syncs, peer-to-peer sync mesh for Reading Rooms.

### 41.7 Performance Notes
`sync_sessions` and `conflicts` are moderate-write, short-retention tables — 90-day retention per Section 85. Conflict rows are hard-deleted once resolved and confirmed on the client.


---

## 42. Seasons Module

### 42.1 Purpose
Owns season definitions, content manifests, learner continuity tracking, and freeze-token accounting for seasonal learning programs.

### 42.2 Owned Tables
`seasons.seasons`, `seasons.manifests`, `seasons.learning_continuity`, `seasons.freeze_tokens`.

### 42.3 Enums
```sql
create type seasons_status as enum ('upcoming','active','completed');
```

### 42.4 Data Dictionary

#### `seasons.seasons`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `name` | varchar(200) | No | — | |
| `description` | text | Yes | null | |
| `start_date` | date | No | — | |
| `end_date` | date | No | — | |
| `status` | `seasons_status` | No | `'upcoming'` | |
| `theme_config` | jsonb | No | `'{}'` | Visual theme, featured content IDs |

- **Index:** `idx_seasons_status`, `idx_seasons_dates`.

#### `seasons.manifests`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `season_id` | uuid | No | — | FK → `seasons.seasons.id` |
| `content_id` | uuid | No | — | Polymorphic: book, article, or creation ID |
| `content_type` | varchar(32) | No | — | `'book'`, `'article'`, `'creation'` |
| `ordering_index` | integer | No | `0` | Display order |
| `is_featured` | boolean | No | `false` | |

- **Unique:** `uq_manifests_season_content` on `(season_id, content_id, content_type)`.
- **Index:** `idx_manifests_season_id_ordering`.

#### `seasons.learning_continuity`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `season_id` | uuid | No | — | FK → `seasons.seasons.id` |
| `current_streak` | integer | No | `0` | |
| `longest_streak` | integer | No | `0` | |
| `last_activity_at` | timestamptz | Yes | null | |
| `total_activities` | integer | No | `0` | |

- **Unique:** `uq_learning_continuity_account_season` on `(account_id, season_id)`.

#### `seasons.freeze_tokens`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `season_id` | uuid | No | — | FK → `seasons.seasons.id` |
| `used_at` | timestamptz | No | `now()` | |
| `reason` | varchar(200) | Yes | null | |
| `days_covered` | integer | No | — | How many streak-days this token preserves |

- **Index:** `idx_freeze_tokens_account_season`.

### 42.5 Relationships / Constraints
`manifests.season_id → seasons.seasons.id` (CASCADE). `learning_continuity.season_id → seasons.seasons.id` (RESTRICT). `freeze_tokens.season_id → seasons.seasons.id` (RESTRICT).

### 42.6 Future Expansion
Season-specific achievement overrides, team/cohort season leaderboards, season reward distribution tables.

### 42.7 Performance Notes
`seasons.learning_continuity` is read on every activity event to evaluate streak continuation — cache current-streak in Redis per `(account_id, season_id)` with event-driven invalidation.


---

## 43. Publisher Application Module

### 43.1 Purpose
Owns the publisher application workflow: submissions, review state, and credential verification for creators seeking publisher status.

### 43.2 Owned Tables
`publisher_applications.applications`.

### 43.3 Enums
```sql
create type publisher_applications_status as enum ('not_applied','submitted','under_review','approved','suspended','revoked');
```

### 43.4 Data Dictionary

#### `publisher_applications.applications`
| Column | Type | Nullable | Default | Notes |
|---|---|---|---|---|
| `id` | uuid | No | `uuid_generate_v7()` | PK |
| `account_id` | uuid | No | — | FK → `auth.accounts.id` |
| `status` | `publisher_applications_status` | No | `'not_applied'` | |
| `credentials` | jsonb | Yes | null | Verified credentials, portfolio links |
| `reviewed_by` | uuid | Yes | null | FK → `auth.accounts.id` (admin reviewer) |
| `reviewed_at` | timestamptz | Yes | null | |
| `decision_reason` | text | Yes | null | |
| `submitted_at` | timestamptz | Yes | null | |

- **Unique:** `uq_publisher_applications_account_id` (partial, `where deleted_at is null`).
- **Index:** `idx_publisher_applications_status`, `idx_publisher_applications_submitted_at`.

### 43.5 Relationships / Constraints
`applications.account_id → auth.accounts.id` (RESTRICT). `applications.reviewed_by → auth.accounts.id` (RESTRICT).

### 43.6 Future Expansion
Publisher tier/level progression, publisher agreement acceptance tracking, revenue-share configuration.

### 43.7 Performance Notes
Low-volume table; standard indexing is sufficient. Status transitions are audited via `shared.audit_log` (Section 11.2).


## 44. Relationships (Cross-Module Overview)

### 44.1 The Identity Spine
Nearly every table in NIBLAN ultimately traces back to `auth.accounts.id`. This is intentional: `account_id` is the universal join key across modules, and it is the **only** cross-schema FK relationship permitted to appear directly (without going through the Outbox Pattern) in every module, because identity is the one truly global concept in the system.

```mermaid
erDiagram
    ACCOUNTS ||--|| PROFILES : "users"
    ACCOUNTS ||--o{ SUBSCRIPTIONS : "payments"
    ACCOUNTS ||--o{ READING_PROGRESS : "books"
    ACCOUNTS ||--o{ CONVERSATIONS : "ai"
    ACCOUNTS ||--o{ KS_TRANSACTIONS : "xp"
    ACCOUNTS ||--o{ TOURNAMENT_PARTICIPANTS : "tournaments"
    ACCOUNTS ||--o{ NOTIFICATIONS : "notifications"
    ACCOUNTS ||--o{ ROOM_MEMBERS : "reading_rooms"
```

### 44.2 Overall Database ERD (High-Level)

```mermaid
erDiagram
    ACCOUNTS ||--|| PROFILES : "has"
    ACCOUNTS ||--o{ BOOKS : "authors (via book_authors)"
    ACCOUNTS ||--o{ ARTICLES : "authors"
    ACCOUNTS ||--o{ PODCASTS_SHOWS : "hosts"
    ACCOUNTS ||--o{ ROOMS : "owns"
    ACCOUNTS ||--o{ CONVERSATIONS : "starts"
    ACCOUNTS ||--o{ TREES : "grows"
    ACCOUNTS ||--o{ TOURNAMENT_PARTICIPANTS : "joins"
    ACCOUNTS ||--o{ SUBSCRIPTIONS : "holds"
    BOOKS ||--o{ READING_PROGRESS : "tracked"
    BOOKS ||--o{ ROOMS : "discussed in"
    FOREST_NODES ||--o{ TREES : "instantiates"
    KS_TRANSACTIONS }o--|| ACCOUNTS : "credited to"
    TOURNAMENTS ||--o{ TOURNAMENT_PARTICIPANTS : "registers"
    PLANS ||--o{ SUBSCRIPTIONS : "defines"
```

> Full per-module ERDs with column-level detail are presented within each module's own section (19.6, 20.5, 21.5, 22.5, 24.5, 25.5, 26.5, 27.5, 29.5, 31.5). This diagram exists purely to orient a new engineer to the **shape** of the system before they drill into a module.

### 44.3 Relationship Cardinality Summary

| Relationship | Cardinality | Enforcement |
|---|---|---|
| Account ↔ Profile | 1:1 | Unique FK |
| Account ↔ Sessions | 1:N | FK |
| Book ↔ Chapters | 1:N | FK, RESTRICT |
| Book ↔ Authors | N:M | Join table `book_authors` |
| Account ↔ Reading Progress ↔ Book | N:M (via progress) | Composite unique |
| Conversation ↔ Messages | 1:N | FK, cascade soft-delete |
| Tournament ↔ Participants | 1:N | FK |
| Round ↔ Matches | 1:N | FK |
| Account ↔ Subscriptions | 1:N (but ≤1 active) | Partial unique index |
| Achievement ↔ Account | N:M | Join table `account_achievements` |

---

## 45. Foreign Keys

### 45.1 Standard FK Policy
- Every FK is `NOT VALID`-free at creation (validated immediately) except during large backfill migrations (Section 57.4), where `ADD CONSTRAINT ... NOT VALID` followed by `VALIDATE CONSTRAINT` in a subsequent migration avoids a blocking table scan.
- Default referential action is `ON DELETE RESTRICT`. `ON DELETE CASCADE` is used **only** for tables that are pure children with no independent meaning (e.g. `books.book_authors`, `tournaments.matches` relative to `tournaments.rounds`). `ON DELETE SET NULL` is used for optional, non-identifying references (`rooms.book_id`, `*.cover_file_id`).
- No FK ever points at a soft-deletable column's *uniqueness* expecting hard-delete semantics — see Section 12.1's partial-unique-index pattern for how soft delete and uniqueness coexist.

### 45.2 Cross-Schema FK Matrix (representative, non-exhaustive — see each module section for full detail)

| From | To | On Delete |
|---|---|---|
| `users.profiles.account_id` | `auth.accounts.id` | RESTRICT |
| `books.book_authors.book_id` | `books.books.id` | CASCADE |
| `books.reading_progress.account_id` | `auth.accounts.id` | RESTRICT |
| `reading_rooms.rooms.book_id` | `books.books.id` | SET NULL |
| `ai.conversations.account_id` | `auth.accounts.id` | RESTRICT |
| `tournaments.matches.round_id` | `tournaments.rounds.id` | CASCADE |
| `payments.subscriptions.account_id` | `auth.accounts.id` | RESTRICT |
| `notifications.notifications.account_id` | `auth.accounts.id` | RESTRICT |

### 45.3 Application-Orchestrated "Soft Cascades"
Because `ON DELETE CASCADE` performs a **hard** delete, any cascade that must respect soft-delete semantics (e.g., soft-deleting a `reading_rooms.rooms` row should soft-delete its `members`, not hard-delete them) is implemented as an explicit application-layer transaction, documented per-module (Section 12.3 lists the trigger-enforced subset; everything else is service-layer code reviewed against this spec).

---

## 46. Constraints

NIBLAN uses four constraint families, summarized here; full per-table detail is in each module's Data Dictionary.

| Family | Purpose | Example |
|---|---|---|
| `NOT NULL` | Mandatory fields | `books.title not null` |
| `CHECK` | Single-row invariants | `chk_node_progress_mastery_range` |
| `UNIQUE` (incl. partial) | Identity/dedup rules | `uq_accounts_email_active` |
| `FOREIGN KEY` | Referential integrity | Section 45 |

Constraints are **never** disabled in production to "fix" a bad migration — a bad migration is rolled back or corrected, per Section 57.5.

---

## 47. Unique Constraints

Full list of partial/non-trivial unique constraints already declared per table (Sections 19–31). Module-cutting summary of the **partial unique index pattern** (the most architecturally significant unique-constraint idiom in this spec):

| Table | Partial Unique Index | Predicate |
|---|---|---|
| `auth.accounts` | `uq_accounts_email_active` | `where deleted_at is null` |
| `users.profiles` | `uq_profiles_username_active` | `where deleted_at is null` |
| `books.books` | `uq_books_slug_active` | `where deleted_at is null` |
| `articles.articles` | `uq_articles_slug_active` | `where deleted_at is null` |
| `payments.subscriptions` | `uq_subscriptions_one_active_per_account` | `where status in ('trialing','active','past_due')` |
| `users.devices` | `uq_devices_push_token` | `where push_token is not null` |

---

## 48. Check Constraints

| Table | Constraint | Rule |
|---|---|---|
| `auth.accounts` | `chk_accounts_email_or_phone` | `email is not null or phone is not null` |
| `books.books` | `chk_books_total_pages_positive` | `total_pages is null or total_pages > 0` |
| `books.reviews` | implicit (column-level) | `rating between 1 and 5` |
| `users.follows` | `chk_follows_not_self` | `follower_account_id <> followee_account_id` |
| `forest.node_progress` | `chk_node_progress_mastery_range` | `mastery_level between 0 and 100` |
| `tournaments.matches` | `chk_matches_distinct_participants` | `participant_a_id is distinct from participant_b_id` |
| `reading_rooms.rooms` | `chk_rooms_max_members_positive` | `max_members > 0` |
| `payments.tournaments_prize_pool` | `chk_tournaments_prize_pool_pair` | both null or both set |
| `ai.feedback` | implicit | `rating in (-1, 1)` |

All CHECK constraints are kept **single-table, single-row** — no CHECK constraint in NIBLAN references another table (PostgreSQL does not support this natively, and emulating it via subquery-in-CHECK is explicitly disallowed by this spec since it silently breaks under concurrent transactions; use a trigger or application-layer validation instead, per Principle P6).

---

## 49. Default Values

Standard defaults follow Sections 10–11 (`now()` for timestamps, `uuid_generate_v7()` for IDs). Module-specific notable defaults are documented inline per table. General rule: **every column with a sensible default has one** — engineers should never need to pass an explicit value for `status`, counters, or boolean flags on initial insert unless deliberately overriding the default state.

---

## 50. Composite Keys

Composite primary keys are used for pure join/junction tables where the pair itself is the entity (no independent attributes beyond the relationship and its metadata):

| Table | Composite PK |
|---|---|
| `books.book_authors` | `(book_id, author_id)` |
| `books.book_categories` | `(book_id, category_id)` |
| `articles.article_tags` | `(article_id, tag_id)` |
| `users.account_roles` | `(account_id, role_id)` |
| `users.devices` — *not* composite (has independent `id`, since a device has its own lifecycle/attributes beyond the relationship) | — |
| `achievements.account_achievements` | `(account_id, achievement_id)` |
| `admin.role_permissions` | `(role_id, permission_id)` |
| `admin.admin_account_roles` | `(account_id, role_id)` |
| `podcasts.subscriptions` | `(account_id, show_id)` |
| `books.book_likes` | `(account_id, book_id)` |

> **Rule of thumb applied throughout this spec:** if a join table will ever need its own FK targets from a *third* table (e.g., a future "who invited whom to follow" extension), it gets a surrogate `id` instead of a composite PK, even if today it looks like a pure junction. `users.follows` and `users.blocks` follow this rule (surrogate `id` despite being conceptually a join) precisely because Notifications and Admin already need to reference *specific* follow/block events, not just the pair.

---

## 51. Composite Indexes

Composite (multi-column) indexes beyond the PK/unique constraints already listed, chosen to match the system's actual hot query patterns:

| Table | Index | Columns | Serves Query |
|---|---|---|---|
| `knowledge_forest.ledger` | `idx_ledger_account_id_created_at` | `(account_id, created_at)` | "My Knowledge Score history, newest first" |
| `ai.messages` | `idx_messages_conversation_id_created_at` | `(conversation_id, created_at)` | "Load conversation transcript in order" |
| `reading_rooms.messages` | `idx_messages_room_id_created_at` | `(room_id, created_at)` | "Paginate room chat" |
| `notifications.notifications` | `idx_notifications_account_unread_partial` | `(account_id, created_at desc)` partial | "My unread notifications" |
| `articles.comments` | `idx_comments_article_id_created_at` | `(article_id, created_at)` | "Comments in chronological order" |
| `books.reading_progress` | composite unique doubles as index | `(account_id, book_id)` | Point lookup on resume-reading |

---

## 52. Index Strategy

### 52.1 Principles
1. Every FK column is indexed — no exceptions, including low-cardinality FKs, because the cost of an unindexed FK on a DELETE/UPDATE of the parent (full child table scan) always outweighs the small write-cost of the index.
2. Every column appearing in a `WHERE` clause of a documented hot-path query gets either a dedicated index or is covered by a composite index — speculative indexing ("might be useful someday") is avoided; an index proposal must cite the query it serves.
3. Partial indexes are preferred over full indexes whenever a predicate (commonly `deleted_at is null`, or a status filter) is present in the overwhelming majority of queries against that column (Section 47).
4. GIN indexes are used for `jsonb` containment queries (`@>`) only where a documented query needs them (e.g., `admin.feature_flags.rules`), not blanket-applied to every JSONB column.

### 52.2 Index Review Process
Every migration that adds a query path touching >10k rows must include either an `EXPLAIN (ANALYZE, BUFFERS)` plan in the PR description or an accompanying index — enforced in code review (Section 83), not automated tooling, since query-plan judgment doesn't fully automate.

### 52.3 Common SQL Query Examples

```sql
-- Resume reading: fetch latest position for an account across all books
select b.title, rp.percent_complete, rp.last_read_at
from books.reading_progress rp
join books.books b on b.id = rp.book_id
where rp.account_id = $1 and rp.deleted_at is null
order by rp.last_read_at desc
limit 10;

-- Leaderboard top 100 for the current weekly Knowledge Score period
select le.rank, p.username, le.score
from leaderboards.entries le
join leaderboards.leaderboards l on l.id = le.leaderboard_id
join users.profiles p on p.account_id = le.account_id
where l.type = 'xp' and l.period = 'weekly'
  and le.period_start = date_trunc('week', current_date)
order by le.rank
limit 100;

-- Account's current total Knowledge Score and level (materialized cache read)
select total_xp, current_level
from knowledge_forest.account_totals
where account_id = $1;

-- Active subscription check (entitlement gate)
select s.status, p.code as plan_code, p.features
from payments.subscriptions s
join payments.plans p on p.id = s.plan_id
where s.account_id = $1
  and s.status in ('trialing','active','past_due')
limit 1;
```

---

## 53. Full Text Search Strategy

### 53.1 Postgres-Native FTS as a Fallback / Admin Tool
While primary discovery search runs through OpenSearch (Section 30), Postgres maintains its own `tsvector` columns on a handful of tables for (a) admin back-office search that doesn't justify an OpenSearch round-trip, and (b) a degraded-mode fallback if OpenSearch is unavailable.

```sql
alter table books.books add column search_vector tsvector
  generated always as (
    setweight(to_tsvector('simple', coalesce(title, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(subtitle, '')), 'B') ||
    setweight(to_tsvector('simple', coalesce(description, '')), 'C')
  ) stored;

create index gin_books_search_vector on books.books using gin (search_vector);
```

Same pattern applied to `articles.articles`. The `'simple'` dictionary (rather than a language-specific stemmer like `'english'`) is used deliberately, since NIBLAN content is multilingual and a single FTS configuration must not silently mis-stem non-English text — language-aware ranking is OpenSearch's job, not Postgres FTS's.

### 53.2 Synonym/Fuzzy Matching
`pg_trgm` powers `ILIKE`/fuzzy author-name and username search (`idx_profiles_username_trgm` using `gin (username gin_trgm_ops)`), useful for "did you mean" suggestions independent of the main search pipeline.

---

## 54. Partitioning Strategy

### 54.1 Partitioning Policy
Tables are partitioned when **both** of the following hold: (a) the table is high-write/append-mostly, and (b) queries against it are naturally time-bounded (recent data dominates access patterns). Partitioning by `RANGE (created_at)`, monthly granularity by default, is the standard; a few very-high-volume tables use weekly granularity.

| Table | Granularity | Rationale |
|---|---|---|
| `auth.login_audit_log` | Monthly | High write, recent-data-dominant queries |
| `shared.audit_log` | Monthly | Same |
| `shared.outbox_events` | Monthly | High write, short retention |
| `ai.messages` | Monthly | Fastest-growing table by row count |
| `ai.usage_logs` | Monthly | Billing-period aligned, convenient for monthly invoicing jobs |
| `knowledge_forest.ledger` | Monthly | Largest table within 18 months (Section 26.8) |
| `notifications.notifications` | Monthly | High write, short relevance window |
| `reading_rooms.messages` | Quarterly (per active room, once large) | Lower aggregate volume than the above |
| `search.index_jobs` | Weekly | Very high churn, very short retention |
| `admin.audit_log` | Monthly | Consistency with other audit tables, low urgency |

Managed via `pg_partman` (Section 7.1) — partitions are pre-created one period ahead and old partitions are detached (not dropped outright) per the Archiving Strategy (Section 55), giving a safety buffer before physical removal.

### 54.2 What Is NOT Partitioned
Reference/lookup tables (`shared.languages`, `payments.plans`), low-write entity tables (`books.books`, `auth.accounts`), and anything whose primary access pattern is point-lookup by PK or a non-time-based unique key — partitioning these would add planning overhead with zero benefit.

---

## 55. Archiving Strategy

1. **Detach, don't drop.** When a partition ages out of its retention window (Section 85), it is `DETACH`-ed from the parent table (instant, non-blocking) rather than immediately dropped.
2. **Cold storage export.** Detached partitions are exported via `pg_dump` (or direct COPY) to Object Storage as Parquet/CSV before physical deletion, for compliance/historical-analytics access without keeping the data "hot" in Postgres.
3. **Deletion after export confirmation.** The partition table is physically dropped only after the export job confirms a successful, checksummed write to Object Storage — never on a fire-and-forget basis.
4. **Exceptions:** `payments.transactions`, `payments.invoices`, and `knowledge_forest.ledger`/`ai.usage_logs` (insofar as they feed financial reconciliation) are **never** archived out of the primary database within any legally relevant retention window (Section 85/62) — financial and tax-relevant records follow statutory retention, not the standard engineering archiving cadence.


---

## 56. Database Versioning

The schema itself is versioned implicitly through the migration ledger (Section 57) — there is no separate "schema version number" beyond "the set of migrations that have been applied," tracked in the standard migration-tool bookkeeping table (`shared.schema_migrations`, populated by the migration runner, not hand-edited). This document's own version (Section 1–2) is reconciled with the migration ledger at every release: Section 2's revision history must reference the migration range it corresponds to.

---

## 57. Migration Strategy

### 57.1 Tooling
NIBLAN uses a SQL-first migration tool (`golang-migrate`-compatible) — no ORM-driven auto-migrations in any environment, including local dev, to guarantee that what runs in CI is byte-identical to what runs in production.

### 57.2 File Naming Standard
```
V{epoch_millis}__{module}__{verb}_{object}.sql
V{epoch_millis}__{module}__{verb}_{object}.down.sql   (rollback companion)
```
Example: `V1751064000000__payments__create_subscriptions_table.sql`. The epoch-millis prefix guarantees monotonic ordering even with parallel feature branches, avoiding the classic "two engineers picked migration number 014" collision.

### 57.3 Authoring Rules
- One logical change per migration file (one table created, or one column added, or one index added — not all three).
- Every migration has a paired `.down.sql` that is genuinely tested in CI (a migration whose rollback has never been executed is not considered done).
- `CREATE INDEX CONCURRENTLY` is mandatory for any index added to a table already in production with >100k rows (cannot run inside a transaction block — migration tool must support non-transactional steps, flagged explicitly in the migration file header).
- No migration both adds a `NOT NULL` column **and** backfills it in the same statement against a large table — see 45.4.

### 57.4 Safe Large-Table Migration Pattern
For any table likely to exceed 1M rows by the time a structural change ships:
1. Add the column as nullable.
2. Backfill in batches (application job or `UPDATE ... WHERE id IN (SELECT ... LIMIT n)` loop), never a single unbounded `UPDATE`.
3. Add the `NOT NULL` constraint as `NOT VALID` (instant), then `VALIDATE CONSTRAINT` (scans without blocking writes) in a follow-up migration.
4. Add any new index `CONCURRENTLY` in its own migration.

### 57.5 Rollback Policy
A failed migration in production triggers immediate rollback via the paired `.down.sql`, never a manual `ALTER` "fix" applied ad-hoc outside the migration ledger — every schema state change, including emergency fixes, is a numbered migration file, no exceptions, so that the schema_migrations ledger remains the single, complete, replayable history.

---

## 58. Seed Strategy

### 58.1 Seed Categories
| Category | Examples | Mechanism |
|---|---|---|
| Immutable reference data | `shared.languages`, `shared.countries`, `shared.currencies` | Idempotent `INSERT ... ON CONFLICT DO NOTHING`, version-controlled SQL files, run on every environment including production |
| Slow-changing configuration | `knowledge_forest.milestones`, `payments.plans`, `notifications.templates` | Same idempotent pattern, but reviewed via PR like a code change since these affect product behavior |
| Local-dev-only fixture data | Sample books/articles/accounts for local testing | Separate `seed/dev/*.sql`, never run against staging/production, gated by an environment flag in the seed runner |
| Demo/QA environment data | Synthetic accounts, sample tournaments | Generated by a dedicated faker-based tool, never hand-written SQL, regenerated per QA cycle |

### 58.2 Seed Idempotency Rule
Every production-applicable seed script must be safely re-runnable with zero side effects on a second execution — enforced via `ON CONFLICT DO NOTHING`/`DO UPDATE` on natural keys, never relying on "this script only runs once" tribal knowledge.

---

## 59. Backup Strategy

| Backup Type | Frequency | Retention | Mechanism |
|---|---|---|---|
| Full base backup | Daily | 35 days | `pg_basebackup` to Object Storage |
| Continuous WAL archiving | Continuous | 35 days (matches base backup window) | WAL shipping to Object Storage, enables point-in-time recovery (PITR) |
| Logical dump (schema + critical tables) | Weekly | 90 days | `pg_dump`, used for cross-version migration drills and disaster scenarios where physical restore is undesirable |
| Read-replica-based snapshot (Section 85) | Continuous | N/A (not a backup, but reduces RPO risk by having a warm standby) | Streaming replication |

**RPO target:** ≤5 minutes (via continuous WAL archiving). **Backup verification:** automated restore-and-checksum drill weekly against a scratch environment — a backup that has never been test-restored is not considered a valid backup.

---

## 60. Disaster Recovery

| Scenario | Recovery Strategy | RTO Target |
|---|---|---|
| Single-AZ outage | Automatic failover to standby in another AZ (Section 85) | < 2 minutes |
| Region-wide outage | Promote cross-region read replica to primary; DNS/connection-string cutover | < 30 minutes |
| Logical data corruption (bad migration, bad bulk update) | PITR restore to a point just before the corrupting transaction, into a scratch instance; reconcile/replay any legitimate writes since that point from the outbox event log where possible | Variable, target < 4 hours |
| Accidental hard delete of production data | Restore affected table(s) from the most recent backup into a scratch instance, selectively re-insert | Variable, target < 2 hours |

DR drills are run quarterly against a real restore (not a tabletop exercise only), with results logged and reviewed by the Head of SRE per the Approval Matrix (Section 3).

---

## 61. Read Replica Strategy

### 61.1 Topology
One primary (read/write) plus a minimum of two synchronous-or-near-synchronous standbys for HA failover, plus a pool of asynchronous read replicas dedicated to read-heavy workloads (Admin dashboards, analytics, search-indexing backfills, reporting).

### 61.2 Read/Write Split Architecture
Application services connect through a connection-routing layer (PgBouncer in transaction-pooling mode, fronted by a proxy that understands read/write splitting) rather than each service hard-coding two separate connection strings everywhere. Rules:

- All writes, and any read that must observe its own immediately-preceding write (read-your-writes), go to the **primary**.
- Reads that can tolerate **replica lag** (typically <1s, monitored per Section 78) — content browsing, leaderboards, search-orchestration metadata, admin reporting — are routed to replicas via a `@readonly` hint at the repository-method level (a Go struct tag/annotation consumed by the connection router).
- AI conversation reads (a user re-opening their own chat) are **forced to primary** to avoid showing a stale transcript right after sending a message.

### 61.3 Replica Lag Handling
If monitored replica lag exceeds a threshold (default 2s), the router automatically fails read traffic back to the primary for that replica until lag recovers — a deliberate availability/consistency tradeoff favoring correctness over read-scaling under degraded conditions.

---

## 62. Scaling Strategy

### 62.1 Vertical & Horizontal Levers
| Lever | When Applied |
|---|---|
| Vertical scaling (bigger primary instance) | First lever, simplest, used until primary CPU/IO consistently >70% sustained |
| Read replica fan-out | Once read traffic, not write traffic, is the bottleneck |
| Connection pooling tuning | Always-on baseline (Section 86.2) — not a "scale up" lever but a prerequisite for the others to work |
| Partitioning (Section 54) | Applied proactively to known high-growth tables, not reactively |
| Schema-per-module physical split (future) | If a single module's write volume threatens the whole cluster — see Section 85 |

### 62.2 Connection Pool Strategy
- PgBouncer in **transaction pooling mode** sits between every application service and PostgreSQL.
- Each Go service maintains a small internal pool (`pgxpool`, max ~10–20 connections per service instance) and relies on PgBouncer to multiplex hundreds of application-level connections down to a bounded number of real Postgres backend connections (target: primary never exceeds ~300 real backend connections regardless of fleet size).
- Long-running transactions (anything that would hold a transaction-pooled connection for more than a few hundred milliseconds — e.g., a large batch job) use a **separate session-pooling pool** so they don't starve the transaction-pooled fast path used by request/response traffic.

### 62.3 Materialized Views Strategy
Materialized views are used for expensive, infrequently-changing aggregates where a live query would be too costly to run per-request:

| Materialized View | Refreshes | Backs |
|---|---|---|
| `knowledge_forest.account_totals` (Section 26.4.1) | Trigger-maintained incrementally (not a `REFRESH MATERIALIZED VIEW`, true incremental update) | Profile Knowledge Score/level display |
| `books.mv_trending_books` | Hourly, `REFRESH MATERIALIZED VIEW CONCURRENTLY` | Discovery/homepage |
| `admin.mv_daily_active_accounts` | Daily batch | Admin reporting dashboard |

`REFRESH ... CONCURRENTLY` is mandatory wherever a unique index exists on the view, to avoid blocking reads during refresh.

---

## 63. Caching Strategy

### 63.1 Redis Usage Patterns

| Pattern | Example | TTL |
|---|---|---|
| Read-through cache | Book/article metadata by ID, plan/feature flags | 5–15 min |
| Write-through buffer | `books.reading_progress`, `podcasts.play_progress` position updates (Section 21.10) | Flushed to Postgres every 30s or on session end |
| Hot counters | Real-time leaderboard rank, live room member count | Authoritative in Redis between batch recomputations |
| Session/entitlement cache | "Is this account's subscription active" boolean, refreshed on `subscription.*` outbox events | 60s, event-invalidated |
| Rate limiting | Login attempt counters, API rate limits | Sliding window, seconds-to-minutes TTL |
| Pub/Sub | Reading Room live chat fan-out, presence | N/A (ephemeral, not stored) |

### 63.2 Cache Invalidation Rule
Every cache entry derived from a Postgres row is invalidated by the **outbox event** corresponding to that row's mutation (Section 16.3) — never by a fixed TTL alone for anything where staleness would be user-visibly wrong (e.g., entitlement checks). TTL-only expiry is reserved for genuinely low-stakes, naturally-self-correcting data (trending lists, view counts).

---

## 64. Transactions

### 64.1 Transaction Boundary Rule
A database transaction wraps exactly one **business invariant**, never more. Multi-step user actions that span modules (e.g., "complete a tournament" touching `tournaments.results`, `knowledge_forest.ledger`, and a notification) are decomposed into: one transaction for the module's own state change + an outbox event row, with everything downstream happening in **separate** transactions consuming that event — this is what makes the Outbox Pattern (Section 16.3) necessary in the first place.

### 64.2 What Belongs in One Transaction
- `INSERT` into `knowledge_forest.ledger` + the incremental update of `knowledge_forest.account_totals` (Section 26.4.1) — these two must never disagree, so they are always co-committed.
- `payments.subscriptions` status change + `shared.outbox_events` insert — the event must never be "lost" relative to the state change it describes.
- `auth.accounts` status change + the cascading `auth.sessions` revocation (Section 12.3) — security-critical, must be atomic.

---

## 65. Isolation Levels

| Use Case | Isolation Level | Rationale |
|---|---|---|
| Default for all application transactions | `READ COMMITTED` | PostgreSQL default; sufficient for the vast majority of single-row/single-aggregate writes |
| Knowledge Score ledger writes, subscription state transitions, tournament result finalization | `REPEATABLE READ` | Prevents the write-skew class of bug where two concurrent transactions each read a consistent snapshot but together produce an inconsistent outcome (e.g., two concurrent "redeem promo code" attempts both seeing `redemption_count < max_redemptions` as true) |
| Financial reconciliation/reporting batch jobs | `REPEATABLE READ` (often via a replica) | Consistent snapshot across a long-running report query |
| `SERIALIZABLE` | Not used by default anywhere; reserved as an escape hatch for a future invariant too complex for `REPEATABLE READ` + explicit locking to express cleanly | — |

---

## 66. Concurrency Control

NIBLAN combines three concurrency-control techniques depending on contention profile (Sections 67–69). The decision tree:

```mermaid
flowchart TD
    A[Concurrent write to same row/aggregate?] --> B{Conflict frequency?}
    B -- Rare, last-writer-wins acceptable --> C[No special handling — standard UPDATE]
    B -- Rare, but silent overwrite is unacceptable --> D[Optimistic locking: version column]
    B -- Frequent, short critical section --> E[Pessimistic locking: SELECT FOR UPDATE]
    B -- Frequent, needs serialized ledger semantics --> F[Append-only ledger pattern, e.g. knowledge_forest.ledger]
```

---

## 67. Locking Strategy

PostgreSQL's MVCC means most NIBLAN writes never block readers. Explicit locking is reserved for the specific cases below, always at the **narrowest** scope possible (row-level, never table-level, except for rare DDL-time maintenance windows documented in runbooks outside this spec).

---

## 68. Optimistic Locking

### 68.1 Where Used
Tables where a user might edit the "same" logical entity from two devices/tabs and a silent last-write-wins would be a real product bug: `books.books` (author editing metadata), `articles.articles` (draft editing), `ai.assistants` config (admin editing).

### 68.2 Mechanism
A `lock_version integer not null default 0` column (note: distinct from the standard audit columns — added explicitly per-table where optimistic locking applies, not globally). Every `UPDATE` is conditioned on the version the client last read:

```sql
update articles.articles
set body = $1, lock_version = lock_version + 1, updated_at = now()
where id = $2 and lock_version = $3;
-- application checks affected row count == 1; if 0, surface a 409 Conflict to the client
```

---

## 69. Pessimistic Locking

### 69.1 Where Used
Short, high-contention critical sections where optimistic retry would thrash: promo code redemption (Section 29.4), tournament bracket slot assignment (Section 27.9), and the incremental `knowledge_forest.account_totals` update (Section 26.4.1).

```sql
begin;
select redemption_count, max_redemptions
  from payments.promo_codes
  where id = $1
  for update;
-- application checks redemption_count < max_redemptions, then:
update payments.promo_codes set redemption_count = redemption_count + 1 where id = $1;
insert into payments.promo_redemptions (...) values (...);
commit;
```

`SELECT ... FOR UPDATE SKIP LOCKED` is used specifically in the Outbox relay (Section 16.3) and `search.index_jobs` worker pool, where multiple worker processes compete for the same queue and should simply pick up the *next available* row rather than blocking on a locked one.

---

## 70. Row Level Security

### 70.1 Where RLS Is Applied
RLS (`ALTER TABLE ... ENABLE ROW LEVEL SECURITY`) is applied to a deliberately small set of tables where the **application layer is not trusted as the sole enforcement point** — primarily because Admin tooling connects with broader read access and RLS provides defense-in-depth against an admin-tool bug accidentally exposing one account's private data to an operator who shouldn't see it without an explicit override.

| Table | Policy |
|---|---|
| `ai.messages` / `ai.conversations` | Default-deny; readable only by the owning `account_id` (via session-local `app.current_account_id` setting) or a role explicitly granted `bypassrls` for support/abuse-investigation tooling, which itself is logged (Section 31.4) |
| `reading_rooms.messages` (private/invite-only rooms) | Readable only by current active members of that room |
| `payments.payment_methods` | Readable only by the owning account; admin support tooling sees only masked fields (`last4`, `brand`) via a dedicated view, never raw |

### 70.2 What RLS Is NOT Used For
RLS is **not** used as a substitute for module-boundary enforcement (Section 17) or for general multi-tenancy (NIBLAN is not multi-tenant in the SaaS sense) — it is reserved specifically for protecting individual-account privacy against over-broad operator/service access.

### 70.3 Admin Read-Only Views
As introduced in Section 31.6, Admin Dashboard's cross-module read views are the sanctioned path for legitimate cross-account visibility; they are defined with `security_barrier = true` and are themselves subject to RLS where they surface any RLS-protected table.


---

## 71. Encryption

### 71.1 Encryption at Rest
- The underlying PostgreSQL storage volume is encrypted at the disk/volume level (provider-managed AES-256) for every environment, including local dev images used for CI.
- **Application-layer field encryption** (a second layer, independent of disk encryption) is used for a small set of especially sensitive columns, encrypted/decrypted in the Go service before the value ever reaches a SQL statement, so that even a raw database dump or a misconfigured replica does not expose plaintext:

| Column | Encryption |
|---|---|
| `auth.accounts.mfa_secret_encrypted` | AES-256-GCM, envelope-encrypted with a per-row data key wrapped by a KMS master key |
| `auth.oauth_identities.access_token_encrypted` / `refresh_token_encrypted` | Same scheme |
| Any future PII field flagged "Restricted" in Section 72 | Same scheme by default unless explicitly justified otherwise in a PR |

- Object Storage (book files, audio, images, avatars) uses server-side encryption at the bucket level; nothing here is application-layer encrypted since these are not secrets, just access-controlled assets.

### 71.2 Encryption in Transit
- All client-to-API traffic is TLS 1.2+ only.
- All service-to-Postgres traffic uses `sslmode=verify-full` against the managed database endpoint — no service ever connects with `sslmode=disable`, including in CI (CI uses a real cert chain against an ephemeral instance, not a bypass).
- Cross-region replication traffic (Section 85) is encrypted in transit by the managed database provider's replication protocol.

### 71.3 Key Management
KMS-managed master keys, rotated annually (or immediately on suspected compromise); per-row data keys are never reused across rows and are never logged, including in debug-level application logs (enforced via a custom log redaction wrapper around any struct field tagged `sensitive:"true"`).

---

## 72. Data Classification

| Classification | Definition | Examples | Handling |
|---|---|---|---|
| **Public** | Safe for unauthenticated display | Published book titles/covers, public profile display names | No special handling |
| **Internal** | Not secret, but not meant for public display | Internal feature flag rules, admin audit logs | Access restricted to authenticated staff roles |
| **Confidential** | Personal but not highly sensitive | Email, phone, birth date, IP address, reading history | Section 82 RLS where applicable, field-level audit logging (Section 11.2) |
| **Restricted** | Highly sensitive, regulatory/financial/security-critical | Password hashes, MFA secrets, OAuth tokens, payment method details, full payment transaction history | Application-layer encryption (Section 83.1), RLS, strictest least-privilege grants (Section 80) |

Every new column added to the schema must be assigned one of these four classifications in its migration's PR description — enforced via the schema-linting CI check referenced in Section 82.

---

## 73. Retention Policy

| Data | Retention | Disposition After |
|---|---|---|
| `auth.sessions` (revoked/expired) | 90 days | Hard delete |
| `auth.login_audit_log` | 1 year | Archive (Section 55), then delete |
| `shared.outbox_events` (published) | 14 days | Hard delete |
| `notifications.notifications` / `delivery_logs` | 180 days | Archive, then delete |
| `ai.messages` / `ai.conversations` | 3 years, or until account deletion request (whichever first) | Archive, then delete |
| `knowledge_forest.ledger` | Indefinite (gamification history is product value, not just a log) | Never auto-deleted; only deleted via explicit account-deletion (Section 86) |
| `payments.transactions` / `invoices` | 7 years (statutory financial record minimum in most operating jurisdictions — confirm per-market with Legal) | Never archived out of primary retention window described in Section 55.4 |
| `search.query_logs` | 90 days | Hard delete |
| `shared.audit_log` | 2 years | Archive, then delete |
| Soft-deleted rows generally (Section 12) | 30 days recoverable window, then eligible for permanent hard-delete sweep | Hard delete |

Retention is enforced by scheduled jobs reading partition boundaries (Section 54) — never a manual ad-hoc `DELETE` against production.

---

## 74. GDPR / Privacy Considerations

### 74.1 Right to Access
A consolidated "export my data" job reads across every module by `account_id`, including soft-deleted-but-not-yet-purged rows, and produces a structured export (JSON) — this is why **every** table's `account_id`/owning-entity FK is indexed (Section 52.1) even on low-traffic tables: a slow GDPR export job is itself a compliance risk under response-time SLAs.

### 74.2 Right to Erasure
"Delete my account" triggers a multi-stage process, not an instant `DELETE`:
1. Immediate: `auth.accounts.status → 'deactivated'`, all sessions revoked, profile hidden from public view.
2. Within 30 days (grace/recovery window, matching Section 85's soft-delete recovery window): soft-delete cascades across every module's rows tied to that `account_id`.
3. After the grace window: a dedicated **erasure job** hard-deletes or irreversibly anonymizes rows, with module-specific handling:
   - Fully erasable (no other legitimate retention need): `users.profiles`, `ai.conversations`/`messages`, `notifications.*`.
   - Anonymized rather than deleted (other parties' legitimate interest in the data persisting): `articles.comments` (body retained, `account_id` replaced with a sentinel "deleted user" account), `reading_rooms.messages`.
   - Retained under legal basis despite erasure request (financial/statutory): `payments.transactions`/`invoices` — retained per Section 85, but **unlinked from marketing/profile use** going forward.

### 74.3 Consent & Personalization
`users.preferences.ai_personalization_opt_in` (Section 20.4) gates whether `ai.conversations` content may be used to personalize recommendations elsewhere in the product; default is opt-in with a clear, prominent settings-page toggle, per the product's privacy policy — this document does not set the legal default, only documents where it is stored and enforced.

### 74.4 Data Minimization
Fields collected "for future use" without a current product justification are rejected at design-review time (Section 83) — e.g., `auth.accounts` deliberately does not store a raw birthdate-derived age, only `birth_date` itself, computed on read, to avoid storing a redundant derived PII field.

---

## 75. Performance Targets

| Operation | P50 Target | P99 Target |
|---|---|---|
| Account lookup by ID (auth middleware) | < 2 ms | < 15 ms |
| Reading progress upsert | < 5 ms | < 25 ms |
| Book/article point lookup | < 5 ms | < 30 ms |
| AI conversation message append | < 10 ms | < 50 ms |
| Leaderboard top-100 read (Redis-backed) | < 3 ms | < 20 ms |
| Subscription/entitlement check (cached) | < 2 ms | < 10 ms |
| Full-text search (OpenSearch) | < 50 ms | < 200 ms |
| Admin moderation queue list (paginated) | < 100 ms | < 400 ms |

These targets assume the caching/replica strategies in Sections 61–63 are in place; they are **not** targets for a naive, uncached query against the primary under full production load.

---

## 76. Capacity Planning

### 76.1 Projected Table Growth (24-month horizon, illustrative planning figures)

| Table | Projected Rows | Growth Driver |
|---|---|---|
| `auth.accounts` | 25M | User acquisition |
| `books.reading_progress` | 150M | Active readers × books-in-progress |
| `knowledge_forest.ledger` | 2B+ | Every gamified action generates a row |
| `ai.messages` | 500M+ | AI feature adoption × messages per conversation |
| `notifications.notifications` | 1B+ (high churn, partition-pruned) | Per-event fan-out across channels |
| `reading_rooms.messages` | 300M+ | Live chat volume |

### 76.2 Storage Budget Implications
`knowledge_forest.ledger` and `ai.messages` are the two tables that justify monthly partitioning *from launch* rather than waiting for a retrofit (Section 54); both are explicitly modeled into the 24-month storage and IOPS budget reviewed quarterly by SRE alongside Section 47's backup-window sizing (backup duration scales with total data volume, which these tables dominate).

### 76.3 `maintenance_work_mem` / Vacuum Budget
The `ai.embeddings` HNSW index build (Section 25.9) and routine `VACUUM`/`ANALYZE` on the partitioned high-write tables above are budgeted explicitly in the instance's `maintenance_work_mem` and autovacuum worker count configuration — sized for the *largest* partition, not the table average, since `pg_partman` ensures most partitions are bounded but the live/current partition for `knowledge_forest.ledger` will be the busiest object in the cluster.

---

## 77. Monitoring

| Signal | Tool | Alert Threshold (indicative) |
|---|---|---|
| Replication lag (Section 85) | `pg_stat_replication` exporter | > 5s sustained |
| Connection pool saturation (Section 86.2) | PgBouncer stats | > 80% of pool capacity |
| Slow queries | `pg_stat_statements` + APM tracing | p99 > 2× Section 87 target |
| Outbox relay backlog (Section 16.3) | Custom metric: pending rows older than N minutes | > 1000 pending rows older than 5 min |
| `search.index_jobs` backlog (Section 30.7) | Same pattern | > 5000 pending |
| Autovacuum lag / dead tuple ratio | `pg_stat_user_tables` | Dead tuple ratio > 20% on a hot table |
| Disk/IOPS utilization | Infra-level | > 75% sustained |
| Failed login rate (Section 19) | Aggregated from `auth.login_audit_log` | Spike detection (abuse signal) |

---

## 78. Database Metrics

Standing dashboards track, per module: write QPS, read QPS, P50/P95/P99 latency, error rate, and table bloat ratio. The Knowledge Forest/Knowledge Score module and AI module dashboards additionally track **cost-relevant** metrics (rows-per-active-user for `knowledge_forest.ledger`, tokens-per-conversation for `ai.usage_logs`) since these directly inform Section 76 capacity forecasts and Payments' unit-economics model.

---

## 79. Logging

- **Statement-level logging** (`log_min_duration_statement`) is enabled in production for any statement exceeding 250ms, feeding the slow-query review process (Section 77).
- **No PII in logs by default** — log statements are parameterized (`$1, $2...`) at the Postgres log level (values are not logged unless `log_statement = 'all'` is explicitly and temporarily enabled for a scoped debugging session, which itself requires a change-managed approval per Section 80).
- Application-level structured logs reference rows by `id` (UUID) only, never by raw PII value, consistent with the `sensitive:"true"` redaction tagging described in Section 83.3.

---

## 80. Database Security

### 80.1 Least Privilege
Every Postgres role is scoped to exactly the schema(s) its owning service needs (Section 16.1). Concretely:

| Role | Grants |
|---|---|
| `svc_auth` | Full DML on `auth.*`, no access to other schemas |
| `svc_books` | Full DML on `books.*`, `SELECT` on `shared.files`, `shared.languages` |
| `svc_articles` | Full DML on `articles.*`, `SELECT` on `shared.files`, `shared.languages` |
| `svc_podcasts` | Full DML on `podcasts.*`, `SELECT` on `shared.files`, `shared.languages` |
| `svc_payments` | Full DML on `payments.*`, `SELECT` on `auth.accounts` (id/status only, via a narrow view) |
| `admin_readonly` | `SELECT` only, on the dedicated Admin read-views (Section 31.6), never direct table grants |
| `migration_runner` | DDL rights, used only by the CI/CD migration pipeline, never by an application service at runtime |
| `backup_agent` | Replication/backup privileges only, no DML |

No role is ever granted blanket `SELECT`/`ALL` across all schemas, including for debugging — a developer needing broad read access for an investigation uses a time-boxed, audit-logged elevated-access grant (provisioned through the standard access-request workflow, outside this document's scope but referenced here as a hard requirement).

### 80.2 Secrets Management
Database credentials are never stored in application config files or environment-variable defaults checked into source control; they are injected at runtime from a secrets manager (KMS-backed), rotated on a scheduled cadence, with rotation tested in a non-production environment before being enabled in production.

### 80.3 SQL Injection Protection
All application code uses parameterized queries exclusively (Go's `pgx` with `$1`-style placeholders) — string-concatenated SQL is a hard CI lint failure (a static-analysis rule scans for `fmt.Sprintf` flowing into a query string). The only exception is fully static, developer-authored DDL in migration files, which by definition contains no user input.

### 80.4 Audit Logging
Section 11.2 (`shared.audit_log`) and Section 31.4 (`admin.audit_log`) together provide the audit trail required to answer "who changed what, when" for any sensitive entity — both are themselves protected by the same least-privilege model (only the owning service can write; only Admin/Security roles can read).

---

## 81. Threat Model

| Threat | Mitigation |
|---|---|
| Credential stuffing / brute-force login | `auth.accounts.failed_login_attempts` + `locked_until` (Section 19.5), rate limiting at the API gateway, `auth.login_audit_log` anomaly monitoring (Section 77) |
| Session/token theft | Short-lived access tokens, refresh-token hashing (never stored raw, Section 19.5), immediate revocation cascade on account compromise (Section 12.3) |
| SQL injection | Section 80.3 |
| Insider threat / over-broad admin access | Least privilege (Section 80.1), RLS (Section 82), `admin.audit_log` (Section 31.4) |
| Knowledge Score/gamification cheating (client-forged Knowledge Score awards) | Section 26.4's rule that `knowledge_forest.ledger` is only ever written by trusted outbox-consuming workers, never directly from a client-facing API |
| Payment webhook replay/forgery | `payments.transactions` idempotency unique constraint (Section 29.4), webhook signature verification at the application layer (outside DB scope, but the idempotency constraint is the DB-level backstop) |
| Data exfiltration via bulk export abuse | Rate limiting on the GDPR export endpoint (Section 86.1), anomaly alerting on unusually large result-set queries via `pg_stat_statements` |
| Embedding/vector-based content leakage (AI module) | `ai.embeddings` access scoped to `svc_ai` only; embeddings alone are not treated as "safe because they're just numbers" — access control matches the sensitivity of the source content they were derived from |
| Denial of service via expensive queries | Statement timeout configured per role (`SET statement_timeout`), query cost guardrails reviewed in Section 52.2 |

This threat model is reviewed and updated alongside the Approval Matrix's Security sign-off (Section 3) at every major version of this document.


---

## 82. Testing Strategy

| Test Layer | Scope | Tooling |
|---|---|---|
| Migration tests | Every migration runs forward + rollback (Section 57.3) against an ephemeral Postgres instance in CI | CI pipeline + `golang-migrate` |
| Schema lint | Naming conventions (Section 8), missing audit columns, missing FK indexes (Section 52.1), missing data-classification tag (Section 72) | Custom static-analysis script run pre-merge |
| Repository unit tests | Each repository method tested against a real ephemeral Postgres (not mocks) for query correctness, using `testcontainers` | Go test + testcontainers |
| Constraint/invariant tests | Explicit tests that CHECK/UNIQUE constraints reject the invalid case they're meant to reject (Sections 47–48) | Go test |
| Concurrency tests | Optimistic/pessimistic locking paths (Sections 68–69) tested with concurrent goroutines hammering the same row | Go test |
| Load tests | Performance targets (Section 87) validated pre-release against a production-sized synthetic dataset | k6 / pgbench-based harness |
| Backup/restore drills | Section 59.4/60 | Scheduled automation + manual sign-off |

### 82.1 Naming Consistency Audit
As part of the schema lint step above, a dedicated **naming consistency audit** script runs on every PR touching a migration file and on a weekly schedule against the full live schema, checking:
- Every table name is plural, `snake_case`, schema-qualified correctly (Section 8.1).
- Every FK column matches `<referenced_singular>_id` (Section 8.2).
- Every index/constraint name matches its documented prefix pattern (Section 8.3).
- Every enum matches `<module>_<entity>_<attribute>` (Section 8.4).
- No table is missing the standard audit columns (Section 11.1) without an explicit, documented exception comment in the migration file.

Violations block merge; documented exceptions (e.g., hard-delete-only tables, Section 12.4) are allow-listed explicitly by table name in the lint config, not silently skipped by pattern-matching.

---

## 83. Development Workflow

1. **Design first.** Any new table or significant column addition is proposed as a diff to *this document* (a PR against the spec) before the corresponding migration PR is opened — the spec leads the code, never trails it.
2. **Module owner review.** The proposing engineer's module lead (Section 3 Approval Matrix) reviews the schema design PR.
3. **Migration PR.** A separate PR implements the migration following Sections 57 and 70.
4. **CI gates.** Schema lint, migration up/down test, repository unit tests, all must pass.
5. **Staged rollout.** Migration applies to staging first, soak for at least 24 hours (or immediately for low-risk additive changes), then production.
6. **Spec sync.** Once merged, the spec PR (step 1) is merged in the same release, keeping this document and the live schema permanently in sync — a stale spec is treated as a production incident-adjacent issue, not a documentation nice-to-have.

---

## 84. Engineering Principles

These restate and consolidate the database-specific principles (Section 6) as day-to-day engineering heuristics:

- **Boring is good.** Prefer the well-understood Postgres feature over a clever one. UUIDv7 over a bespoke ID scheme; native enums over string-typed status columns; standard partitioning over a custom sharding layer — until proven insufficient.
- **The schema is the contract.** Application code adapts to the schema's invariants; the schema is never quietly "fixed up" by application-layer workarounds for a constraint that should have been a CHECK or a NOT NULL.
- **Every table tells a reviewer its own story.** Column names, types, and constraints should make a table's business rules legible without reading application code — this is why Sections 19–31's data dictionaries exist in this exhaustive a form.
- **Reversibility over speed.** A migration that can be rolled back safely is worth more than a faster migration that can't.
- **Measure before optimizing.** Index and partitioning decisions in this document are justified by a named query or projected volume (Sections 51, 64), not speculation.

---

## 85. Future Database Evolution

| Area | Planned Evolution | Trigger Condition |
|---|---|---|
| `users.follows` social graph | Move hot-path fan-out to a dedicated graph-cache layer (Section 20.9) | >50M follow edges or p99 "suggested follows" latency regression |
| `ai.embeddings` | Migrate from `pgvector` to a dedicated managed vector database | HNSW query latency or index-build time exceeds Section 87 targets at projected Section 76 volume |
| Geographic features | Introduce PostGIS for location-aware Reading Rooms / events | Product requirement for location-based discovery |
| WebAuthn / passwordless auth | Add `auth.webauthn_credentials` (Section 19.9) | Product prioritization |
| Team/family subscription plans | Add `payments.subscription_seats` (Section 29.8) | Product prioritization |
| Physical schema-per-service database split | Split one or more high-load schemas (`xp`, `ai`) into their own physical database cluster | Single-cluster IOPS/CPU ceiling reached despite Section 50's levers |
| Multi-region active-active writes | Revisit UUIDv7's "single timestamp source" assumption (Section 9) for true multi-region write conflict resolution | Product requirement for low-latency writes in multiple geographic regions simultaneously |

This section is reviewed at every quarterly document review (Section 1) and is the designated place to record "we know this will need to change, but not yet" decisions, so they are never silently forgotten.

---

## 86. Review Checklist

Use this checklist before approving **any** schema change PR against this specification:

- [ ] Table/column names follow Section 8 naming conventions.
- [ ] Primary key is UUIDv7 via `uuid_generate_v7()`, unless the table is a justified exception (Section 9.1).
- [ ] Standard audit columns present, or exception explicitly documented (Section 11.1).
- [ ] Soft-delete (`deleted_at`) present, or table is justified as hard-delete-only (Section 12.4).
- [ ] Every FK column is indexed (Section 52.1).
- [ ] Every new unique constraint correctly accounts for soft delete via a partial index if applicable (Section 12.1, 35).
- [ ] Every new enum follows naming standard and is added to Appendix C (Section 87.3).
- [ ] JSONB columns have a documented schema in Appendix B (Section 87.2) if they carry structured data.
- [ ] Data classification assigned to every new column (Section 72).
- [ ] Migration has a tested `.down.sql` (Section 57.3).
- [ ] Large-table-safe migration pattern used if the table exceeds ~1M rows (Section 57.4).
- [ ] Partitioning need assessed against Section 54's criteria.
- [ ] Retention policy entry added/updated if the table holds time-decaying or PII data (Section 85).
- [ ] If the table is RLS-eligible per Section 82.1's criteria, RLS is enabled with a policy.
- [ ] This specification document itself updated in the same release (Section 83, step 6).
- [ ] Naming consistency audit (Section 82.1) passes with zero unexplained violations.

---

## 87. Appendix

### 87.1 Appendix A — Remaining Flow Diagrams

**User Registration**
```mermaid
flowchart TD
    A[Client: submit email/phone + password OR OAuth] --> B{Registration method?}
    B -- Email/Password --> C[Validate uniqueness: uq_accounts_email_active]
    C -- Conflict --> X[409 Conflict]
    C -- OK --> D[INSERT auth.accounts status=pending_verification]
    D --> E[INSERT auth.email_verification_tokens]
    E --> F[Send verification email]
    B -- OAuth --> G[Exchange provider code for profile]
    G --> H{provider_user_id already linked?}
    H -- Yes --> I[Log in existing account]
    H -- No --> J[INSERT auth.accounts status=active]
    J --> K[INSERT auth.oauth_identities]
    D --> L[INSERT users.profiles with default username]
    J --> L
    K --> L
    L --> M[INSERT users.preferences defaults]
    M --> N[Outbox event: account.registered]
    N --> O[Knowledge Score service: award 'welcome' Knowledge Score]
    N --> P[Notification: welcome message]
```

**Subscription Purchase**, **Tournament Flow**, **Reading Room Join**, **AI Conversation**, **Bookmark/Highlight Creation**, **Book Reading Progress**, and **Notification Delivery** flow diagrams are presented inline within their respective module sections (29.6, 27.6, 24.6, 25.6, 21.6, 21.6, 28.5) rather than repeated here, to keep each diagram next to the table definitions it operates against.

### 87.2 Appendix B — JSONB Schema Definitions

| Column | Shape (illustrative JSON Schema) |
|---|---|
| `books.reading_progress.current_position` | `{ "chapter_id": "uuid", "cfi": "string (EPUB CFI) — optional", "page": "integer — optional, PDF-only" }` |
| `users.preferences.notification_preferences` | `{ "push": { "<type>": "boolean" }, "email": { "<type>": "boolean" } }` — overridden per-type by `notifications.preferences` rows when present |
| `ai.assistants.config` | `{ "temperature": "number 0-1", "max_tokens": "integer", "allowed_tools": ["string"] }` |
| `ai.conversations.context` | `{ "book_id": "uuid — optional", "chapter_id": "uuid — optional", "article_id": "uuid — optional" }` |
| `achievements.achievements.criteria_config` | For `knowledge_score_threshold`: `{ "threshold": "integer" }`. For `count_threshold`: `{ "entity": "string", "count": "integer" }`. For `streak`: `{ "unit": "day", "length": "integer" }` |
| `tournaments.tournaments.rules` | `{ "scoring_method": "string", "eligibility": { "min_account_age_days": "integer — optional" } }` |
| `payments.plans.features` | `{ "ai_messages_per_month": "integer | null (unlimited)", "max_reading_rooms": "integer", "ad_free": "boolean" }` |
| `admin.feature_flags.rules` | `{ "country_in": ["string"] , "account_created_after": "date — optional" }` |

### 87.3 Appendix C — Enum Catalog (Consolidated)

| Enum | Values |
|---|---|
| `auth_account_status` | pending_verification, active, suspended, banned, deactivated |
| `auth_oauth_provider` | google, apple, facebook, x |
| `auth_login_result` | success, bad_password, account_locked, mfa_required, mfa_failed, account_suspended |
| `users_gender` | male, female, unspecified |
| `users_follow_status` | active, pending |
| `users_device_platform` | ios, android, web |
| `books_status` | draft, in_review, published, unpublished, archived |
| `books_file_format` | epub, pdf, audio |
| `books_review_status` | visible, flagged, removed |
| `articles_status` | draft, in_review, published, unpublished, archived |
| `articles_comment_status` | visible, flagged, removed |
| `podcasts_show_status` | draft, published, unpublished, archived |
| `reading_rooms_visibility` | public, private, invite_only |
| `reading_rooms_status` | scheduled, active, ended, cancelled |
| `reading_rooms_member_role` | owner, moderator, member |
| `reading_rooms_member_status` | active, removed, left |
| `ai_conversation_status` | active, archived |
| `ai_message_role` | user, assistant, system, tool |
| `ai_embedding_source_type` | book_chapter, article, podcast_transcript, forest_node |
| `forest_growth_stage` | seed, sprout, sapling, tree, ancient_tree |
| `knowledge_score_source_type` | book_progress, article_read, podcast_listen, reading_room, ai_session, tournament, achievement, manual_admin_grant |
| `achievements_criteria_type` | xp_threshold, count_threshold, streak, manual |
| `leaderboards_period` | daily, weekly, monthly, all_time |
| `leaderboards_scope` | global, country, friends |
| `tournaments_status` | draft, registration_open, in_progress, completed, cancelled |
| `tournaments_type` | knockout, round_robin, leaderboard_based |
| `tournaments_participant_status` | registered, active, eliminated, withdrawn |
| `tournaments_match_status` | scheduled, in_progress, completed, cancelled, forfeited |
| `notifications_channel` | push, email, in_app, sms |
| `notifications_status` | pending, sent, delivered, failed, read |
| `payments_subscription_status` | trialing, active, past_due, cancelled, expired |
| `payments_invoice_status` | draft, open, paid, void, uncollectible |
| `payments_transaction_status` | pending, succeeded, failed, refunded |
| `payments_transaction_type` | charge, refund, adjustment |
| `admin_moderation_status` | pending, approved, rejected, escalated |
| `admin_report_reason` | spam, harassment, copyright, inappropriate_content, other |
| `shared_file_status` | pending, ready, quarantined, failed |
| `ei_metric_type` | knowledge_growth, reading_diversity, learning_consistency, engagement_depth, completion_rate |
| `ei_kpi_type` | weekly_active_learners, monthly_knowledge_growth, average_completion_rate, retention_rate |
| `ei_insight_type` | strength_area, growth_opportunity, learning_pattern, recommendation |
| `ei_snapshot_type` | daily, weekly, monthly |
| `content_creation_status` | draft, processing, moderation, published, updated, archived |
| `voice_reading_recording_status` | pending, processing, ready, failed, archived |
| `voice_reading_job_type` | transcription, noise_reduction, format_conversion |
| `voice_reading_job_status` | queued, processing, completed, failed |
| `text_edit_status` | draft, in_review, approved, rejected |
| `text_edit_effect_type` | highlight, bold, italic, underline, color_change, font_change |
| `advertisement_campaign_status` | draft, active, paused, completed, cancelled |
| `advertisement_ad_type` | preroll, midroll, postroll, banner, sponsored_content |
| `advertisement_placement_type` | in_content, sidebar, feed, overlay |
| `content_storage_class` | hot, warm, cold, archive |
| `content_storage_lifecycle_stage` | uploading, active, pending_transition, transferred, deleted |
| `creator_analytics_event_type` | view, like, share, comment, follow, unfollow, revenue |
| `creator_achievements_criteria_type` | creation_count, follower_milestone, engagement_threshold, quality_streak, revenue_milestone, community_contribution |
| `community_feed_feed_type` | following, trending, recommended, newest |
| `synchronization_engine_sync_status` | pending, in_progress, completed, failed |
| `synchronization_engine_conflict_resolution` | client_wins, server_wins, merge |
| `seasons_status` | upcoming, active, completed |
| `publisher_applications_status` | not_applied, submitted, under_review, approved, suspended, revoked |

### 87.4 Appendix D — Example Records

```json
// auth.accounts
{
  "id": "018f2c4a-7b3e-7000-8a1e-3f2d9c8b1a44",
  "email": "reader@example.com",
  "status": "active",
  "email_verified_at": "2026-04-01T10:15:00Z",
  "mfa_enabled": false,
  "created_at": "2026-03-30T08:00:00Z"
}

// books.books
{
  "id": "018f2c4b-1122-7000-9a2e-4f3d9c8b1a55",
  "title": "The Hundred-Year Library",
  "slug": "the-hundred-year-library",
  "language_id": "en",
  "status": "published",
  "published_at": "2026-02-14T00:00:00Z",
  "average_rating": "4.62"
}

// knowledge_forest.ledger
{
  "id": "018f2c4c-3344-7000-9a2e-4f3d9c8b1a66",
  "account_id": "018f2c4a-7b3e-7000-8a1e-3f2d9c8b1a44",
  "amount": 25,
  "source_type": "book_progress",
  "source_id": "018f2c4b-1122-7000-9a2e-4f3d9c8b1a55",
  "reason": "Completed chapter 3"
}

// payments.subscriptions
{
  "id": "018f2c4d-5566-7000-9a2e-4f3d9c8b1a77",
  "account_id": "018f2c4a-7b3e-7000-8a1e-3f2d9c8b1a44",
  "plan_id": "018f2c4e-aaaa-7000-9a2e-4f3d9c8b1a88",
  "status": "active",
  "current_period_start": "2026-06-01T00:00:00Z",
  "current_period_end": "2026-07-01T00:00:00Z"
}
```

### 87.5 Appendix E — Go Package / Repository Mapping (Consolidated)

| Schema | Go Module | Primary Repositories |
|---|---|---|
| `auth` | `services/auth` | `AccountRepository`, `SessionRepository`, `OAuthRepository` |
| `users` | `services/users` | `ProfileRepository`, `SocialGraphRepository`, `DeviceRepository` |
| `books` | `services/books` | `BookRepository`, `ChapterRepository`, `ReadingProgressRepository`, `AnnotationRepository` |
| `articles` | `services/articles` | `ArticleRepository`, `CommentRepository` |
| `podcasts` | `services/podcasts` | `ShowRepository`, `EpisodeRepository`, `PlayProgressRepository` |
| `reading_rooms` | `services/reading_rooms` | `RoomRepository`, `MembershipRepository`, `MessageRepository` |
| `ai` | `services/ai` | `ConversationRepository`, `MessageRepository`, `EmbeddingRepository`, `UsageRepository` |
| `forest`, `knowledge_forest`, `achievements`, `leaderboards` | `services/forest` | `TreeRepository`, `XPLedgerRepository`, `AchievementRepository`, `LeaderboardRepository` |
| `tournaments` | `services/tournaments` | `TournamentRepository`, `MatchRepository`, `ResultRepository` |
| `notifications` | `services/notifications` | `NotificationRepository`, `TemplateRepository`, `DeliveryLogRepository` |
| `payments` | `services/payments` | `SubscriptionRepository`, `InvoiceRepository`, `TransactionRepository` |
| `search` | `services/search` | `IndexJobRepository`, `QueryLogRepository` |
| `admin` | `services/admin` | `RBACRepository`, `ModerationRepository`, `FeatureFlagRepository` |
| `shared` | `pkg/shared` | `FileRepository`, `TranslationRepository`, `OutboxRepository`, `AuditLogRepository` |
| `ei` | `services/ei` | `MetricRepository`, `KPIRepository`, `InsightRepository`, `ReflectionRepository`, `SnapshotRepository` |
| `content_creation` | `services/content_creation` | `CreationRepository`, `RegistryRepository`, `TypeRepository` |
| `voice_reading` | `services/voice_reading` | `RecordingRepository`, `ProcessingJobRepository`, `WaveformRepository`, `SyncDataRepository` |
| `text_edit` | `services/text_edit` | `EditRepository`, `SegmentRepository`, `EffectRepository` |
| `advertisement` | `services/advertisement` | `CampaignRepository`, `ImpressionRepository`, `PlacementRepository` |
| `content_storage` | `services/content_storage` | `BlobRepository`, `LifecycleRuleRepository` |
| `creator_analytics` | `services/creator_analytics` | `DailyMetricRepository`, `CreatorSummaryRepository`, `EngagementEventRepository` |
| `creator_achievements` | `services/creator_achievements` | `AchievementRepository`, `AccountAchievementRepository`, `ProgressRepository` |
| `community_feed` | `services/community_feed` | `FeedItemRepository`, `SubscriptionRepository` |
| `synchronization_engine` | `services/synchronization_engine` | `SyncSessionRepository`, `ConflictRepository`, `DeviceStateRepository` |
| `seasons` | `services/seasons` | `SeasonRepository`, `ManifestRepository`, `LearningContinuityRepository`, `FreezeTokenRepository` |
| `publisher_applications` | `services/publisher_applications` | `ApplicationRepository` |

### 87.6 Appendix F — Glossary

| Term | Definition |
|---|---|
| Aggregate | A cluster of tables treated as one consistency boundary by a single repository (Section 16.2) |
| Outbox Pattern | Transactional write of a domain event alongside its business write, relayed asynchronously (Section 16.3) |
| Soft delete | Marking a row inactive via `deleted_at` rather than physically removing it (Section 12) |
| Partial index | An index built over only the subset of rows matching a `WHERE` predicate (Sections 12.1, 47) |
| RLS | Row Level Security — PostgreSQL's per-row access control mechanism (Section 82) |
| HNSW | Hierarchical Navigable Small World — the index type used by pgvector for approximate nearest-neighbor search (Section 25.4) |
| Voice Verification | Biometric voiceprint authentication stored in `users.voice_verification`; required for `verified_author` role eligibility (Section 20.4) |
| Creator Payout | Platform revenue share recorded in `payments.creator_payouts`; gross amount minus platform fee equals net creator earnings (Section 29.4) |
| Platform Fee | Percentage retained by NIBLAN on creator revenue: 40% for tips, 20–30% for subscription share and ad revenue (Section 29.4) |
| Verified Author | Product-facing RBAC role (`users.roles.code = 'verified_author'`) enabling creator publishing capabilities; requires voice verification (Section 20.4) |

---

*End of NIBLAN Database Architecture Specification v1.1.0.*
