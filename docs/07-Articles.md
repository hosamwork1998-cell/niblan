# NIBLAN Articles Module Architecture

**Document Type:** Enterprise Module Architecture Specification
**Status:** Draft
**Lifecycle State:** Draft (Master Prompt Section 52.1)
**Classification:** Internal — Engineering Confidential

---

## 1. Document Control

> **ADR** = Architecture Decision Record — a documented choice about a significant architectural concern.


| Field | Value |
|---|---|
| Document Title | NIBLAN Articles Module Architecture |
| Document Code | NIBLAN-ARTICLES-001 |
| Version | 0.1.0 |
| Owner | Staff Backend Engineer (Articles Module) — role, not a named individual |
| Audience | Backend Engineering, Frontend Engineering, AI Systems Engineering, QA, Product, DevOps/SRE |
| Related Documents | `NIBLAN-PROMPT-MASTER-001` v1.1.0 (governing prompt), `NIBLAN-SAD-001` v1.0.0 (Tier 2, Frozen), `NIBLAN-DBA-SPEC-001` v1.0.0 (Tier 3, Approved), `NIBLAN-BE-ARCH-001` v1.1.0 (Tier 4, Draft), `NIBLAN-FE-ARCH-001` v1.0.0 (Tier 5, Approved), `NIBLAN-AUTH-001` v0.1.0 (Draft), `NIBLAN-BOOKS-001` v0.1.0 (Tier 6 Reference Module, Draft) |
| Storage Location | `docs/07-Articles.md` |
| Review Cycle | Quarterly, or on any breaking change to `articles.*` schema, the Outbox Event Catalog, or Module Boundaries |

### Document Ownership Block

| Field | Value |
|---|---|
| Document Owner | Staff Backend Engineer (Articles Module) |
| Technical Reviewer(s) | Articles Module Engineering Lead (role), Staff Frontend Engineer (role) |
| Architecture Reviewer | Principal Software Architect |
| Final Approver | Principal Software Architect |
| Current Status (Lifecycle State) | Draft |
| Current Version | 0.1.0 |
| Last Review Date | 2026-07-01 |
| Next Scheduled Review | [PLACEHOLDER: confirm cadence start date once this document enters In Review, Master Prompt Section 52.3] |

---

## 2. Revision History

### Comment System Ownership (H-007)

**Canonical Source of Truth:** `shared.comments` (defined in `02-Database-Architecture.md`) is the single source of truth for all comments across all content types.

- The Articles module does **not** own a private `articles.comments` table.
- The Content Creation module does **not** own a private `content_creation.comments` table.
- All comments — on articles, books, voice readings, text edits — are stored in `shared.comments` with `entity_type` and `entity_id` polymorphic references.

**API Contract:**
- `POST /api/v1/comments` — creates a comment on any entity
- `GET /api/v1/comments?entity_type={type}&entity_id={id}` — lists comments for any entity
- `DELETE /api/v1/comments/{id}` — soft-deletes a comment (author or moderator only)

**Moderation:** All comment moderation actions route to `admin.moderation_queue` with `entity_type = 'comment'`.


### Content Versioning Architecture (H-005)

All editable content (books, articles, voice readings, text edits) uses a unified versioning architecture.

#### Storage Model

| Table | Purpose | Key Columns |
|---|---|---|
| `content_versions` | Version metadata | `id`, `content_type`, `content_id`, `version_number`, `created_by`, `created_at`, `change_summary`, `is_published` |
| `content_version_diffs` | Diff storage | `id`, `version_id`, `diff_format`, `patch_data` (JSONB) |
| `content_version_assets` | Asset references per version | `id`, `version_id`, `asset_type`, `asset_url`, `checksum` |

#### Diff Tracking

- **Text content:** Diff tracked using `diff-match-patch` algorithm (JSONB patch).
- **Audio content:** Versioned by reference; full file stored per version in object storage.
- **Timeline/effects:** JSONB snapshot of the full timeline state per version.
- **Metadata:** JSONB `before`/`after` snapshot.

#### Rollback

1. User selects a previous version from the version history UI.
2. System computes the reverse patch from current → target version.
3. Reverse patch is applied atomically within a transaction.
4. A new version is created with `change_summary = "Rollback to v{N}"`.
5. The rolled-back content enters `draft` state; re-publication requires explicit user action.

#### Version History API

| Endpoint | Method | Description |
|---|---|---|
| `/api/v1/content/{type}/{id}/versions` | GET | List all versions, newest first |
| `/api/v1/content/{type}/{id}/versions/{n}` | GET | View a specific version (read-only) |
| `/api/v1/content/{type}/{id}/versions/{n}/rollback` | POST | Rollback to version N |
| `/api/v1/content/{type}/{id}/versions/compare` | GET | Compare two versions (diff view) |

**Retention:** Versions are retained for 2 years after content deletion. Orphaned versions (content hard-deleted) are archived to cold storage.

[ASSUMPTION - CONFIRM WITH PRODUCT]: Maximum 100 versions per content item; oldest versions auto-archived after limit.


| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 0.1.0 | 2026-07-01 | Staff Backend Engineer (Articles Module) | Initial draft. Generated under `NIBLAN-PROMPT-MASTER-001` v1.1.0, inheriting all reusable architecture from `NIBLAN-BOOKS-001` v0.1.0 and extending only where Articles differ. Five architecture conflicts identified (AC-01 through AC-05); logged in Section 7 and Section 50. |

---

## 3. Approval Matrix

| Role | Approval Scope | Status |
|---|---|---|
| Staff Backend Engineer (Articles Module) — Document Owner | Full document | Pending |
| Principal Software Architect | Architectural coherence, Module Boundaries, inheritance from Books (Sections 8, 11, 30) | Pending |
| Chief Database Architect | Domain Model / schema consistency (Sections 9–16, 18–19) | Pending |
| Staff Backend Engineering Lead | Backend Responsibilities, Events, Caching, Performance (Sections 30, 35–37) | Pending |
| Staff Frontend Engineer | Frontend Responsibilities, SEO Architecture (Sections 31, 28–29) | Pending |
| Head of Security | Security, Privacy, Compliance (Sections 39–41) | Pending |
| Enterprise Documentation Director | Structure, formatting, cross-document consistency | Pending |

> **Status:** This document is `Draft`, version `0.1.0`, per Master Prompt Section 12 and Section 52.1. It must not be implemented against without further review per Master Prompt Section 19. Twelve ADR candidates (Section 47) and the Open Questions (Section 50) represent concrete blockers to advancing beyond Draft status.

---

## 4. Table of Contents

5. Purpose, Scope, and Non-Goals
6. Audience
7. Document Generation Notes (Project State & Architecture Conflict Detection)
8. Domain Overview
9. Module Responsibilities Reconciliation
10. Domain Model
11. Module Boundaries
12. Article Lifecycle
13. Editorial Workflow
14. Reading Lifecycle (Articles-Specific)
15. Annotation Rules (Bookmarks — Article-Specific)
16. Comment Rules (Article-Specific — Not Present in Books)
17. Likes (Favorites)
18. Categories
19. Tags (Article-Specific — Not Present in Books)
20. Recommendation Responsibilities
21. AI Responsibilities
22. Search Responsibilities
23. Notification Responsibilities
24. Knowledge Forest Integration
25. Knowledge Score Integration
26. Achievement Integration
27. Reading Rooms Integration
28. SEO Architecture
29. Slug Strategy
30. Backend Responsibilities
31. Frontend Responsibilities
32. Ownership Rules, Permissions, and Authorization
33. Validation Rules
34. Error Handling Responsibilities
35. Caching Requirements
36. Performance Targets
37. Scalability Strategy
38. Observability, Metrics, and Logging
39. Security Considerations
40. Privacy Considerations
41. Compliance Requirements
42. Accessibility Considerations
43. Internationalization Considerations
44. Future Evolution
45. Cross-References
46. Glossary
47. Architecture Decision References
48. Review Checklist
49. Definition of Done
50. Open Questions / Assumptions Log
51. Appendix

---

## 5. Purpose, Scope, and Non-Goals

### 5.1 Architectural Inheritance Declaration

`NIBLAN-BOOKS-001` is the **Reference Content Module** for this platform. Per the Document Request, this document inherits all reusable architectural patterns from `NIBLAN-BOOKS-001` and documents only the places where Articles differ. This inheritance is never silent: every section below explicitly states whether it is **Identical to Books** (cross-reference only), **Adapted from Books** (reference + delta), or **Articles-Specific** (no Books parallel). This discipline prevents duplication, keeps `NIBLAN-BOOKS-001` as the single source of pattern truth, and ensures this document remains maintainable as that reference evolves.

### 5.2 Module Vision

The Articles module is the system of record for NIBLAN's short-form editorial content and for every per-account interaction a reader has with it: discovery, engagement (likes, bookmarks, comments), and evaluation. It exists so that an author can write, publish, and track readership of an article, and every other NIBLAN system — Search, Knowledge Forest/Knowledge Score/Achievements, AI, Notifications — can build on a single, consistent definition of what an "article" is and what it means to have read one, without re-deriving that definition.

**Key distinction from Books:** An article is a self-contained, author-bylined, short-form text piece with no chapter structure, no file-format variants, and no position-based reading-progress tracking. Its richness comes from editorial workflow (draft → in_review → published), social commentary (threaded comments — absent from Books), free-form tagging (`articles.tags` — absent from Books), and SEO-first presentation, not from multi-chapter progressive reading.

### 5.3 Module Scope

The Articles module owns:

- The article catalog and its metadata: title, slug, body (rich-text/markdown source), excerpt, cover, language, publication date, status, and computed reading time (`articles.articles`).
- Categorization via a hierarchical taxonomy (`articles.categories`) and free-form tagging (`articles.tags`, `articles.article_tags`).
- Per-account bookmarks (`articles.bookmarks`).
- Per-account engagement: likes (`articles.likes`).
- Threaded public comments (`shared.comments`).
- The discovery metadata required by Search (Section 22) and Knowledge Score/Forest (Sections 24–25) via Outbox events.

This is the complete, current set of `articles.*`-owned tables per `NIBLAN-DBA-SPEC-001` Section 22.2. Section 9 reconciles this against the broader responsibility list requested for this module.

### 5.4 Out of Scope

Following the same boundary discipline as `NIBLAN-BOOKS-001` Section 5.4, this document does not describe, own, or redefine:

- Position-based reading progress, reading sessions, or reading history — the Articles module has no `articles.reading_progress` table (see Section 14 for the full analysis).
- Highlights and notes — no `articles.highlights` or `articles.notes` tables exist in the approved schema (Section 9, gap analysis).
- Star-rating reviews — no `articles.reviews` table; likes (`articles.likes`) are the only evaluation mechanism in approved schema (Section 9).
- Scheduled publishing — no `scheduled_publish_at` column exists on `articles.articles` (Section 44, Future Evolution).
- Version history and article revisions — no `articles.versions` table in approved schema (Section 44).
- Citations and references as structured entities — no `articles.citations` or `articles.references` tables in approved schema (Section 44).
- Publications as a first-class entity — no `articles.publications` table (Section 9).
- Cross-content discovery ranking and personalized recommendations — owned by Search (Section 20).
- AI assistant configuration, embeddings, or conversation transcripts — owned by the AI module (Section 21).
- Reading Rooms collaborative session state — owned by Reading Rooms (Section 27); the Articles module has no structural foreign key into `reading_rooms.rooms` (unlike Books; see Section 27 for analysis).
- REST endpoint contracts, OpenAPI, or DTO shapes — forward reference to `NIBLAN-API-SPEC-001` (Tier 7, not yet written).
- Database table, column, or constraint redefinition — `NIBLAN-DBA-SPEC-001` Section 22 remains canonical.

---

## 6. Audience

This document is written for: Backend engineers implementing or extending `internal/modules/articles/`; Frontend engineers implementing the `articles/` feature folder; AI Systems engineers integrating article content with the AI module's embeddings and conversation context; QA engineers writing test plans against Articles business rules; Product managers scoping Articles-adjacent features; and DevOps/SRE engineers operating Articles-module background workers and caches.

---

## 7. Document Generation Notes (Project State & Architecture Conflict Detection)

This section is retained in the published document per Master Prompt Section 46 — a reader opening only this file must be able to understand every Assumption, Placeholder, and Open Question without the originating conversation.

**Project State Snapshot:** No formal Project State Snapshot (Master Prompt Section 47.2) was supplied. Per Section 47.1's Mandatory Pre-Generation Read Rule, this document was produced using the seven supplied source documents — `NIBLAN-PROMPT-MASTER-001` v1.1.0, `NIBLAN-SAD-001` v1.0.0 (Frozen), `NIBLAN-DBA-SPEC-001` v1.0.0 (Approved), `NIBLAN-BE-ARCH-001` v1.1.0 (Draft), `NIBLAN-FE-ARCH-001` v1.0.0 (Approved), `NIBLAN-AUTH-001` v0.1.0 (Draft), and `NIBLAN-BOOKS-001` v0.1.0 (Draft) — as the available approved/frozen context. This is logged as OQ-01 (Section 50).

**Architecture Conflict Detection Summary:**

Five conflicts were identified in a pre-generation comparison pass between the Document Request's responsibility list and the approved/frozen documentation:

**AC-01 (Minor — Naming, Master Prompt §49.2):** `NIBLAN-SAD-001` (Tier 2, Frozen) uses flat, unprefixed table names in illustrative contexts (`bookmarks`, `highlights`). `NIBLAN-DBA-SPEC-001` (Tier 3) defines canonical schema-qualified names (`articles.bookmarks`, `shared.comments`). This is the same conflict already classified Minor in `NIBLAN-BOOKS-001` Section 7 (OQ-02) and `NIBLAN-FE-ARCH-001` OQ-22. This document uses `NIBLAN-DBA-SPEC-001`'s names throughout, per the Source of Truth Hierarchy (Master Prompt Section 50.1). Logged as OQ-02.

**AC-02 (Major — Scope Conflict, Master Prompt §49.2):** The Document Request lists Highlights, Notes, and Reviews/Ratings among Articles' responsibilities. `NIBLAN-DBA-SPEC-001` Section 22.2 defines exactly seven `articles.*` tables (`articles.articles`, `articles.categories`, `articles.tags`, `articles.article_tags`, `shared.comments`, `articles.likes`, `articles.bookmarks`) — none of which is `articles.highlights`, `articles.notes`, or `articles.reviews`. These three tables do exist in the `books.*` schema but have no counterpart in `articles.*`. This is the most significant scope gap in this document; it is a gap between the Document Request and the approved schema, not a contradiction between two approved documents. Per the Anti-Hallucination Protocol (Master Prompt §21), this document does not fabricate these tables. The full analysis is in Section 9. Logged as OQ-03.

**AC-03 (Major — Scope Conflict, Master Prompt §49.2):** The Document Request lists Reading Progress, Reading History, and Reading Sessions. No `articles.reading_progress` or equivalent table exists in `NIBLAN-DBA-SPEC-001` Section 22. The nearest approved reading-engagement signal for articles is `articles.articles.view_count` (a simple counter) and `articles.articles.reading_time_minutes` (a computed field, frozen at publish). Full analysis in Section 14. Logged as OQ-04.

**AC-04 (Minor — Database Security Gap, Master Prompt §49.2):** `NIBLAN-DBA-SPEC-001` Section 68.1's service-role table explicitly lists `svc_auth`, `svc_books`, and `svc_payments` — but does **not** list `svc_articles`. By established project convention (one `svc_*` role per module schema, §68.1 preamble), `svc_articles` should exist with full DML on `articles.*`. Its omission from the table is almost certainly a documentation gap rather than an intentional policy decision, but it cannot be silently assumed. Logged as OQ-05.

**AC-05 (Minor — Module Integration Conflict, Master Prompt §49.2):** The Document Request lists Reading Rooms Integration as an Articles responsibility. `NIBLAN-DBA-SPEC-001` Section 24.4's `reading_rooms.rooms` table carries a nullable `book_id` FK to `books.books.id` but has no `article_id` FK — Reading Rooms are structurally linked to Books, not Articles. A Reading Room can *discuss* an article by convention (via room title or a shared URL), but there is no approved database-level relationship. Section 27 documents the boundary fully. Logged as OQ-06.


---

## 8. Domain Overview

### 8.1 Engineering Principles

**Identical to `NIBLAN-BOOKS-001` Section 8.1.** The Articles module follows the project-wide Engineering Principles (Master Prompt Section 4) with no Articles-specific deviation: correctness over completeness, explicit business rules, full traceability to `NIBLAN-DBA-SPEC-001` or `NIBLAN-BE-ARCH-001`, and reversibility.

### 8.2 Business Principles

- An article is authored by a single `author_account_id` — the FK is on `articles.articles` directly, with no join table (unlike Books' `books.book_authors` M2M). An article cannot currently have co-authors in the approved schema (`NIBLAN-DBA-SPEC-001` §22.7, Future Expansion).
- A reader's engagement with an article (bookmarks, likes, comments) is owned exclusively by the account that created it — except comments, which are public-by-default (Section 16.3), and likes, which are a non-attributable aggregate count from a reader's perspective. This asymmetry mirrors, but is not identical to, Books' public-reviews/private-annotations split.
- The database is the system of record; Redis and OpenSearch hold nothing that cannot be rebuilt from `articles.*`, per Principle P1 (`NIBLAN-DBA-SPEC-001` Section 5).
- Cross-module side effects (Knowledge Score, Search indexing, Notifications) are modeled as Outbox domain events, consistent with `NIBLAN-BOOKS-001` Section 8.2 and Architecture Philosophy Principle 3 (Master Prompt Section 3).

### 8.3 Bounded Context

**Adapted from `NIBLAN-BOOKS-001` Section 8.3.** The Articles module is a bounded context within the **Content** domain, a sibling of `books` and `podcasts` in the same Supporting Domain (`NIBLAN-SAD-001` Section 25, Tier 2 Frozen). Within the Articles bounded context specifically, "Article" always means a single-author, monolithic-body, short-form text piece; never a multi-chapter book, a podcast episode, or a comment on an article.

```mermaid
flowchart TD
    IdentityContext["Identity & Access Context\n(auth, NIBLAN-DBA-SPEC-001 §19)"] -->|"Provides account identity"| ArticlesContext["Articles Context\n(articles.*, this document)"]
    ArticlesContext -->|"article.published"| SearchContext["Search Context\n(search, §22)"]
    ArticlesContext -->|"article.published"| NotificationContext["Notification Context\n(notifications, §23)"]
    ArticlesContext -.->|"context: {article_id}"| AIContext["AI Context\n(ai, §21)"]
    ArticlesContext -->|"article_read Knowledge Score source"| ForestXPContext["Knowledge Forest / Knowledge Score / Achievements\n(forest/knowledge score/achievements, §24-26)"]
    ReadingRoomsContext["Reading Rooms Context\n(reading_rooms, §27)"] -.->|"No article_id FK (see §27, AC-05)"| ArticlesContext
```

*Caption: The Articles bounded context's external relationships. Solid arrows are event-driven (Outbox, `NIBLAN-BE-ARCH-001` §38.2); the dotted AI arrow reflects the approved `ai.conversations.context.article_id` field (`NIBLAN-DBA-SPEC-001` §25.4 jsonb catalog), not a confirmed trigger event (Section 21); the dotted Reading Rooms arrow marks the absence of a structural FK (AC-05, Section 27). Compare `NIBLAN-BOOKS-001` Section 8.3 — the Books context has a solid Reading Rooms arrow because `reading_rooms.rooms.book_id` is an approved FK.*

---

## 9. Module Responsibilities Reconciliation

This section is the load-bearing gap analysis for this document, following the exact pattern of `NIBLAN-BOOKS-001` Section 9. Every item from the Document Request's responsibility list is classified below per the Anti-Hallucination Protocol (Master Prompt §21) and Current vs. Planned Feature Rules (Master Prompt §26). No item is silently expanded beyond its classified state anywhere else in this document.

| Requested Responsibility | Classification | Approved Basis / Disposition |
|---|---|---|
| Article Catalog | **Implemented** | `articles.articles` (`NIBLAN-DBA-SPEC-001` §22.4) |
| Article Metadata | **Implemented** | title, slug, body, excerpt, cover_file_id, language_id, translation_group_id, status, published_at, view_count, reading_time_minutes |
| Authors | **Partially Approved — denormalized FK, not a join table** | `articles.articles.author_account_id` → `auth.accounts.id` (single author, not M2M). No `articles.authors` join table exists. See Section 12.5. |
| Publications | **Unknown / Not Yet Determined** | No `articles.publications` table or equivalent concept exists in any approved document. "Publication" has no schema representation. See Section 9.1. |
| Editorial Workflow | **Implemented** | `articles_status` enum: `draft`, `in_review`, `published`, `unpublished`, `archived`. Same shape as `books_status` (§22.3). See Section 13. |
| Drafts | **Implemented** | `status = 'draft'` (default); `reading_time_minutes` recomputed on every edit (`NIBLAN-DBA-SPEC-001` §22.4 Business Rules) |
| Publishing | **Implemented** | `status → 'published'`; `published_at` set at first transition |
| Scheduled Publishing | **Unknown / Not Yet Determined** | No `scheduled_publish_at` column on `articles.articles`. `published_at` is set at actual publication time, not pre-scheduled. See Section 44. |
| Version History | **Unknown / Not Yet Determined** | No `articles.versions` or `articles.revisions` table in approved schema (`NIBLAN-DBA-SPEC-001` §22). See Section 44. |
| Categories | **Implemented** | `articles.categories` (hierarchical, self-FK `parent_category_id`, same shape as `books.categories`, §22.4) |
| Tags | **Implemented** | `articles.tags` / `articles.article_tags` (§22.4) — **Article-specific; does not exist in `books.*`** (see `NIBLAN-BOOKS-001` §12.6) |
| Rich Content | **Partially Approved — body text column only, no embedded-media table** | `articles.articles.body` is typed `text` ("Rich-text/markdown source", §22.4); no `articles.embedded_media` or structured-content table exists. See Section 32.1. |
| Embedded Media | **Unknown / Not Yet Determined** | No `articles.embedded_media` table. Rich media referenced in body text is a presentational concern. See Section 31.1. |
| References | **Unknown / Not Yet Determined** | No `articles.references` table. See Section 30.2. |
| Citations | **Unknown / Not Yet Determined** | No `articles.citations` table. See Section 29.1. |
| Reading Progress | **Not Approved — absent from `articles.*` schema** | No `articles.reading_progress` or equivalent. The nearest signals are `view_count` (increment) and `reading_time_minutes` (fixed). This is a **major structural difference from Books**. See Section 14. (AC-03) |
| Reading History | **Not Approved** | Same rationale as Reading Progress above. See Section 14. |
| Reading Sessions | **Not Approved** | Same rationale. Unlike Books' Redis write-through buffering of chapter positions, articles have no position to track. See Section 14. |
| Bookmarks | **Implemented** | `articles.bookmarks` composite PK `(account_id, article_id)`; soft-delete-eligible (`NIBLAN-DBA-SPEC-001` §22.4) |
| Highlights | **Not Approved — absent from `articles.*` schema** | No `articles.highlights` table. Unlike `books.highlights`, this concept has no approved counterpart for Articles. (AC-02). See Section 44. |
| Notes | **Not Approved — absent from `articles.*` schema** | No `articles.notes` table. Unlike `books.notes`, this concept has no approved counterpart for Articles. (AC-02). See Section 44. |
| Reviews | **Not Approved — absent from `articles.*` schema** | No `articles.reviews` table. Unlike `books.reviews`, Articles has no star-rating review mechanism. Comments (`shared.comments`) are the approved qualitative-feedback mechanism. (AC-02). See Section 44. |
| Ratings | **Not Approved** | No embedded rating on any `articles.*` table; no `average_rating` column on `articles.articles`. (AC-02). See Section 44. |
| Favorites | **Approved under canonical name "Like"** | `articles.likes` composite PK `(account_id, article_id)`; hard-delete-only (`NIBLAN-DBA-SPEC-001` §22.4). Same pattern as `books.book_likes`. See Section 17. |
| Recommendations | **Explicitly out of scope per Module Boundaries** | Same boundary as Books: `NIBLAN-DBA-SPEC-001` §17 forbids Articles from owning cross-content discovery ranking. See Section 20. |
| Search Integration | **Implemented** | `article.published` event feeds `search.index_jobs` → OpenSearch `entity_type='article'` (`NIBLAN-DBA-SPEC-001` §30.4 `entity_type` column, `NIBLAN-BE-ARCH-001` §38.2) |
| AI Integration | **Partially Approved — context field exists, trigger unknown** | `ai.conversations.context.article_id` (`NIBLAN-DBA-SPEC-001` §25.4 jsonb catalog); AI embedding trigger for article body not determined. See Section 21. |
| Knowledge Forest Integration | **Partially Approved — Knowledge Score source type exists, topic-mapping unknown** | `knowledge_score_source_type = 'article_read'` (`NIBLAN-DBA-SPEC-001` §26.3, full enum confirmed at §26.3 and §26.4). See Sections 24–25. |
| Knowledge Score Integration | **Implemented (Knowledge Score source type)** | `'article_read'` in `knowledge_score_source_type` enum (`NIBLAN-DBA-SPEC-001` §26.3). Worker consumes an Outbox event; see Section 25. |
| Achievement Integration | **Partially Approved — intent exists, specific event not catalog-ratified** | Same gap as Books' `content.highlight_created` — no article-specific achievement event in `NIBLAN-BE-ARCH-001` §38.2. See Section 26. |
| Notification Integration | **Implemented** | `article.published` consumed by `notifications` (`NIBLAN-BE-ARCH-001` §38.2). See Section 23. |
| Reading Rooms Integration | **Not a structural relationship** | No `article_id` FK on `reading_rooms.rooms`; Reading Rooms are linked to Books, not Articles, by the approved schema (AC-05). See Section 27. |

### 9.1 Publications — Gap Analysis

> **Unknown (Master Prompt Section 24):** "Publication" as a named entity (e.g., a named editorial outlet under which articles are published — analogous to a magazine or blog) is not determined by any source-of-truth document. No `articles.publications` table exists, and the only author-attribution model in the approved schema is `articles.articles.author_account_id` — a direct FK to `auth.accounts.id`. If a first-class Publication entity (with its own profile, followers, and article collection) becomes a product requirement, the recommended action is an ADR plus a `NIBLAN-DBA-SPEC-001` revision, mirroring the shape already used for `books.authors` (a separate entity table with an M2M bridge). Logged as OQ-07.

---

## 10. Domain Model

### 10.1 Aggregate Roots

**Adapted from `NIBLAN-BOOKS-001` Section 10.1.** The Articles module has a simpler aggregate structure than Books because it lacks a chapter hierarchy and does not have a `reading_progress` per-reader consistency boundary:

| Aggregate Root | Owns (within consistency boundary) | Repository |
|---|---|---|
| `Article` | `ArticleStatus` value object, `article_tags` tag list, `article_categories` category list | `ArticleRepository` |

Bookmarks, Likes, and Comments are each independent consistency units (one row per creation event, no parent-aggregate invariant spanning rows). They are Entities (Section 10.2), not child objects of `Article`.

> **Articles-vs-Books difference:** Books has a second Aggregate Root (`ReadingProgress`) because per-reader position tracking forms a distinct consistency boundary (`NIBLAN-BOOKS-001` §10.1). Articles has no equivalent — there is no per-reader position state to own (Section 14). The `Article` Aggregate Root is therefore the sole root for this module.

### 10.2 Entities

| Entity | Identity | Source Table |
|---|---|---|
| `Article` | `id` (UUIDv7) | `articles.articles` |
| `Category` | `id` (UUIDv7), hierarchical via `parent_category_id` | `articles.categories` |
| `Tag` | `id` (UUIDv7), unique by `name` (citext) | `articles.tags` |
| `Bookmark` | Composite `(account_id, article_id)` | `articles.bookmarks` |
| `Like` | Composite `(account_id, article_id)` | `articles.likes` |
| `Comment` | `id` (UUIDv7), optionally nested via `parent_comment_id` | `shared.comments` |

> **Articles-vs-Books difference:** The Articles entity set has no `Chapter`, `Author` (as a separate entity with a join table), `BookFile`, or `Review` entity — these are Books-specific. Articles gains `Tag` and `Comment` entities with no Books counterpart.

### 10.3 Value Objects

| Value Object | Definition | Source |
|---|---|---|
| `ArticleStatus` | Enum: `draft`, `in_review`, `published`, `unpublished`, `archived` | `articles_status` (`NIBLAN-DBA-SPEC-001` §22.3) |
| `CommentStatus` | Enum: `visible`, `flagged`, `removed` | `articles_comment_status` (`NIBLAN-DBA-SPEC-001` §22.3) |
| `ReadingTime` | `reading_time_minutes smallint` — computed from word count of `body` at save time; recomputed while `draft`/`in_review`, frozen once `published` | `articles.articles.reading_time_minutes` (`NIBLAN-DBA-SPEC-001` §22.4 Business Rules) |
| `Slug` | `citext` — URL-safe unique identifier for an article, unique among non-deleted articles via `uq_articles_slug_active` | `articles.articles.slug` (`NIBLAN-DBA-SPEC-001` §22.4) |

### 10.4 Domain Services

**Adapted from `NIBLAN-BOOKS-001` Section 10 pattern.** Domain Services are application-layer constructs encapsulating multi-aggregate or cross-concern logic that does not belong on a single Aggregate Root:

| Service | Responsibility |
|---|---|
| `SlugService` | Generates a unique slug from an article's title at creation; detects uniqueness conflicts against `uq_articles_slug_active` before INSERT. See Section 29. |
| `ReadingTimeService` | Computes `reading_time_minutes` from word count on every save while in `draft`/`in_review`; freezes computation on publish. |
| `TagService` | Manages `articles.article_tags` M2M membership; validates referenced tag IDs exist before insertion. |
| `OutboxPublisher` | Writes `article.published` (and any future events) to `shared.outbox_events` within the same database transaction as the triggering write, per the Outbox Pattern (`NIBLAN-DBA-SPEC-001` §16.3). |

> `[PLACEHOLDER: confirm whether a dedicate CommentModerationService is needed or whether moderation flag transitions (visible → flagged → removed) fall within the ArticleService scope — not specified in any parent document.]`

### 10.5 Domain Events

Drawn exclusively from the authoritative Event Catalog (`NIBLAN-BE-ARCH-001` §38.2) per the Anti-Hallucination Protocol (Master Prompt §21):

| Event Type | Raised By | Payload | Primary Consumers | Delivery |
|---|---|---|---|---|
| `article.published` | `Article` (on first transition to `published`) | `{article_id, title, author_account_id}` | `search`, `notifications` | At-least-once |

One additional event is structurally implied by the `knowledge_score_source_type = 'article_read'` enum value (`NIBLAN-DBA-SPEC-001` §26.3) — an Outbox event must eventually drive that Knowledge Score insert — but no article-read event appears in `NIBLAN-BE-ARCH-001` Section 38.2's authoritative catalog.

> **Architecture Conflict — Event Conflict (Major, Master Prompt §49.2):** `NIBLAN-DBA-SPEC-001` §26.3 (Tier 3) establishes `'article_read'` as a valid `knowledge_score_source_type`, which logically requires a trigger event published by the Articles module when a reader completes or significantly engages with an article. However, `NIBLAN-BE-ARCH-001` §38.2 (Tier 4) does not list any `article.*` event other than `article.published`. Per the Source of Truth Hierarchy (Master Prompt §50.2), the authoritative catalog governs; this document cannot assert an `content.article_read` (or equivalent) event exists in implementable form. It is documented as a **Proposed Event** in Section 25 and logged as OQ-08.

### 10.6 Domain Invariants

Invariants are business rules that must hold across all states of an Aggregate Root, enforced by the Aggregate's own methods (domain layer) or by a database constraint (infrastructure layer), never by ad-hoc application logic:

| Invariant | Enforcement Layer | Source |
|---|---|---|
| `published` articles cannot transition back to `draft` | `Article.Publish()` / `Article.Unpublish()` domain method | `articles_status` transition logic (§22.3); same pattern as `NIBLAN-BOOKS-001` §12.2 |
| `archived` articles cannot be published or unpublished | Domain method | Same |
| `published_at` is set exactly once (on first transition to `published`); later `unpublished → published` transitions do not reset it | Domain method + no-op guard | By analogy with `books.books.published_at` rule (`NIBLAN-DBA-SPEC-001` §21.4); same pattern, not separately stated for Articles in source but logically required for the same reasons |
| Article slug must be unique among non-deleted articles | Database partial unique index `uq_articles_slug_active` | `NIBLAN-DBA-SPEC-001` §22.4 |
| A `Review` or `Reading Progress` row cannot exist for an Article | Not a constraint — absence of the table is the enforcement | Section 9 (AC-02, AC-03) |
| `reviews` require a published article | Not applicable to Articles — there are no `articles.reviews` | Section 9 (AC-02) |
| A `Like` is idempotent — liking twice is a no-op | Composite PK `(account_id, article_id)` on `articles.likes` | `NIBLAN-DBA-SPEC-001` §22.4 |
| A `Bookmark` is scoped to an existing, non-deleted article | `article_id` FK constraint | `NIBLAN-DBA-SPEC-001` §22.4 |
| A `Comment` must reference an existing, non-deleted article | `article_id` FK `RESTRICT` | `NIBLAN-DBA-SPEC-001` §22.6 |
| Comment nesting depth ≤ 3 | Application layer (not a DB constraint) | `NIBLAN-DBA-SPEC-001` §22.4 Business Rules |
| `reading_time_minutes` is recomputed on every save while `draft`/`in_review`, and frozen once `published` | Application Service / `ReadingTimeService` (Section 10.4) | `NIBLAN-DBA-SPEC-001` §22.4 Business Rules |

### 10.7 Domain Model Diagram

```mermaid
classDiagram
    class Article {
        +UUID ID
        +UUID AuthorAccountID
        +String Title
        +Slug Slug
        +String Body
        +String Excerpt
        +UUID CoverFileID
        +String LanguageID
        +UUID TranslationGroupID
        +ArticleStatus Status
        +Timestamp PublishedAt
        +BigInt ViewCount
        +Int ReadingTimeMinutes
        +Publish()
        +Unpublish()
        +Archive()
    }
    class ArticleStatus {
        <<enumeration>>
        draft
        in_review
        published
        unpublished
        archived
    }
    class Tag {
        +UUID ID
        +String Name
        +String Slug
    }
    class Category {
        +UUID ID
        +UUID ParentCategoryID
        +String Name
        +String Slug
    }
    class Comment {
        +UUID ID
        +UUID ArticleID
        +UUID AccountID
        +UUID ParentCommentID
        +String Body
        +CommentStatus Status
    }
    class CommentStatus {
        <<enumeration>>
        visible
        flagged
        removed
    }

    Article --> ArticleStatus
    Article "1" o-- "many" Tag : tagged via article_tags
    Article "1" o-- "many" Category : categorized via article_categories
    Article "1" o-- "many" Comment : receives
    Comment o-- Comment : replies to
```

*Caption: The Articles domain model. Note the absence of `Chapter`, `BookFile`, `Author` (as an entity), and `Review` entities — these are Books-specific. `Tag` and `Comment` entities have no Books counterpart.*

### 10.8 Aggregate Relationships

Full column-level detail, constraints, and indexes are canonical in `NIBLAN-DBA-SPEC-001` Section 22.4–22.6 and are not restated here (Master Prompt §14, §37). The relationship shape:

```mermaid
erDiagram
    ARTICLES ||--o{ ARTICLE_TAGS : "tagged"
    TAGS ||--o{ ARTICLE_TAGS : "applied to"
    ARTICLES ||--o{ COMMENTS : "receives"
    COMMENTS ||--o{ COMMENTS : "replies (depth le 3)"
    ARTICLES ||--o{ LIKES : "liked"
    ARTICLES ||--o{ BOOKMARKS : "bookmarked"
    ACCOUNTS ||--o{ ARTICLES : "authors"
    ACCOUNTS ||--o{ COMMENTS : "writes"
    ACCOUNTS ||--o{ LIKES : "likes"
    ACCOUNTS ||--o{ BOOKMARKS : "bookmarks"

    ARTICLES {
        uuid id PK
        uuid author_account_id FK
        varchar title
        citext slug
        articles_status status
        timestamptz published_at
        bigint view_count
        smallint reading_time_minutes
    }
    COMMENTS {
        uuid id PK
        uuid article_id FK
        uuid account_id FK
        uuid parent_comment_id FK
        varchar body
        articles_comment_status status
    }
```

*Caption: Articles-module entity relationships, derived from `NIBLAN-DBA-SPEC-001` Section 22.4–22.6 and Section 22.5's canonical ERD. The absence of a `READING_PROGRESS` entity (present in the Books ERD in `NIBLAN-BOOKS-001` §10.8) is the single most architecturally significant structural difference between these two modules.*

---

## 11. Module Boundaries

**Adapted from `NIBLAN-BOOKS-001` Section 11.** The Articles module explicitly does **not** own:

| Concern | Owning Module | Cross-Reference |
|---|---|---|
| Cross-content discovery ranking, personalized recommendations | Search | `NIBLAN-DBA-SPEC-001` §17, §30.6 |
| Payment entitlement / what plan tier an article requires | Payments | `NIBLAN-DBA-SPEC-001` §17, §29 |
| AI assistant configuration, conversation transcripts, embeddings | AI | `NIBLAN-DBA-SPEC-001` §17, §25 |
| Knowledge Forest state (Knowledge Score ledger, trees, achievements, leaderboards) | Knowledge Forest / Knowledge Score / Achievements / Leaderboards | `NIBLAN-DBA-SPEC-001` §17, §26 |
| Live/scheduled room state and chat | Reading Rooms | `NIBLAN-DBA-SPEC-001` §17, §24; see also AC-05 (Section 7) |
| Notification delivery state, channel preference, templates | Notifications | `NIBLAN-DBA-SPEC-001` §17, §28 |
| Book-specific tags (`books.categories` hierarchical taxonomy) | Books | `NIBLAN-DBA-SPEC-001` §21 |
| Identity, credentials, sessions | Authentication | `NIBLAN-DBA-SPEC-001` §17, §19; `NIBLAN-AUTH-001` |

Additionally: Unlike Books, Articles does **not** own a reading-position tracking concern — there is no per-reader `articles.reading_progress` aggregate to protect (Section 14). This is a deliberate architectural constraint of the current approved schema, not an oversight.

Cross-module reads follow the same three sanctioned mechanisms as Books (`NIBLAN-BOOKS-001` Section 11): Outbox Pattern for eventual consistency, a documented FK for a core synchronous relationship (there is currently **no** approved cross-module FK into `articles.*` from any other module), or a read-only Admin/Reporting view. The GDPR anonymization worker (`NIBLAN-DBA-SPEC-001` §62.2) is the sole approved cross-module author into `shared.comments` (`account_id` → sentinel on account deletion).

---

## 12. Article Lifecycle

### 12.1 Status State Machine

`articles.articles.status` (`articles_status` enum, `NIBLAN-DBA-SPEC-001` §22.3) governs the Article Aggregate's lifecycle. This is structurally identical to `books_status` — the same five states and the same transition model — but driven by an editorial review workflow (Section 13) rather than a file-ingestion-gated workflow:

```mermaid
stateDiagram-v2
    [*] --> draft : article created (default status)
    draft --> in_review : author submits for editorial review
    in_review --> published : editor/admin approves
    in_review --> draft : editor/admin requests changes
    published --> unpublished : author or admin unpublish
    unpublished --> published : author or admin republish
    published --> archived : archive
    unpublished --> archived : archive
    archived --> [*]
```

*Caption: `articles_status` transition graph. The `in_review → draft` transition (returned for changes) is **Articles-specific** — it has no counterpart in `NIBLAN-BOOKS-001`'s state machine (§12.1) because Books' `in_review → draft` path is not described in any source document. Here it is asserted as an Assumption (OQ-09) since an editorial workflow without the ability to send an article back for revision is architecturally incomplete. The remaining transitions follow the same logic as the Books lifecycle.*

### 12.2 Business Rules

- `published_at` is set exactly once, on first transition into `published`; a later `unpublished → published` transition does not reset it — by analogy with the explicit rule for `books.books.published_at` (`NIBLAN-DBA-SPEC-001` §21.4); stated as an Assumption (OQ-09) since `NIBLAN-DBA-SPEC-001` §22.4 does not repeat this rule in the Articles section.
- A `published` article has its `reading_time_minutes` frozen — it is no longer recomputed on body edits (`NIBLAN-DBA-SPEC-001` §22.4 Business Rules).
- State transitions with business significance are methods on the `Article` Aggregate Root (`Publish()`, `Unpublish()`, `Archive()`), never bare field assignment, per the project-wide Aggregate Root rule (`NIBLAN-BE-ARCH-001` §16.2, §27).
- The active slug must be unique among non-deleted articles (`uq_articles_slug_active`, partial unique index, `NIBLAN-DBA-SPEC-001` §22.4).

### 12.3 Article-vs-Book Lifecycle Differences

| Dimension | Article | Book |
|---|---|---|
| Entry path | Author writes body directly in the platform | Creator uploads EPUB/PDF; `Book Parser Worker` extracts chapters |
| `draft → in_review` trigger | Author submits via editorial workflow UI | Author submits after chapter extraction is complete |
| Body unit | Monolithic `body text` column | `books.chapters` rows (one per extracted chapter) |
| File format | Not applicable | `books.book_files` (epub/pdf/audio) |
| `reading_time_minutes` | Computed from word count, frozen at publish | Not present; Books has `total_pages` instead |
| Reading position tracking | None (Section 14) | `books.reading_progress` (CFI / page number) |
| `published_at` recomputed? | No — set once | No — set once |

### 12.4 Authors — Single-Author Constraint

`articles.articles.author_account_id` is a non-nullable FK to `auth.accounts.id` (`RESTRICT`, `NIBLAN-DBA-SPEC-001` §22.6) — a single denormalized field, not a join table. This means:

- An article has exactly one credited author in the current approved schema.
- There is no `articles.authors` entity table and no M2M bridge (`articles.article_authors`) — unlike `books.authors` and `books.book_authors`.
- Collaborative/multi-author articles are `NIBLAN-DBA-SPEC-001` §22.7's first named Future Expansion item. Until that expansion lands, co-authorship cannot be modeled within `articles.*` without a schema change.

> `[PLACEHOLDER: confirm whether a "primary author + guest co-author" scenario can be handled by a convention-only workaround (e.g., the author publishes on behalf of co-authors named in the body) until the §22.7 Future Expansion is implemented, or whether a schema change is needed immediately.]`

---

## 13. Editorial Workflow

### 13.1 Workflow Overview

**Articles-Specific — no Books counterpart.** The editorial workflow is the sequence of human decisions that moves an article from draft to published. Unlike the Books ingestion flow (which involves a file-parsing worker), the Articles editorial workflow is entirely human-and-approval-driven.

```mermaid
flowchart TD
    A["Author creates article\n(status = 'draft')"] --> B["Author edits body, tags, categories\nreading_time_minutes recomputed on each save"]
    B --> C["Author submits for review\n(status → 'in_review')"]
    C --> D{"Editorial review"}
    D -- "Approved" --> E["Editor/Admin: status → 'published'\npublished_at set (if first time)\nreading_time_minutes frozen"]
    D -- "Changes requested" --> F["status → 'draft'\nreview comment communicated to author\n(mechanism: PLACEHOLDER)"]
    F --> B
    E --> G{"Author or Admin action?"}
    G -- "Unpublish" --> H["status → 'unpublished'"]
    G -- "Archive" --> I["status → 'archived'"]
    H --> J{"Re-publish or archive?"}
    J -- "Re-publish" --> E
    J -- "Archive" --> I
```

*Caption: The full Articles editorial workflow state machine, combining the `articles_status` transitions (Section 12.1) with the human-decision points implied by the enum's `in_review` state. The "Changes requested" path (status → `draft`) is an Assumption (OQ-09); the "review comment communicated to author" mechanism is a Placeholder (OQ-10).*

### 13.2 Editorial Permissions

Who can perform which transition is governed by the project-wide RBAC model (Section 32 of this document):

| Transition | Minimum Role Required | Ownership Constraint |
|---|---|---|
| `draft → in_review` | `creator` (scope `write:own_content`) | `articles.articles.author_account_id` match |
| `in_review → published` | `admin` (scope `write:all`) | None — admin scope sufficient |
| `in_review → draft` (return) | `admin` (scope `write:all`) | None |
| `published → unpublished` | `creator` (own article) or `admin` | `author_account_id` match, or admin scope |
| `* → archived` | `admin` (scope `write:all`) | None |

> `[PLACEHOLDER: confirm whether the author themselves can unpublish their own article without admin intervention (the scope table in NIBLAN-BE-ARCH-001 §32.1 does not enumerate article-specific actions; this document conservatively assumes write:own_content covers unpublishing one's own work) — see Section 32.3 Permissions Summary for the full assumption logging.]`

### 13.3 Publishing Flow

```mermaid
sequenceDiagram
    autonumber
    actor Editor
    participant ArticleHandler as Article Handler
    participant ArticleSvc as ArticleService
    participant DB as PostgreSQL (articles.*)
    participant Outbox as shared.outbox_events

    Editor->>ArticleHandler: PATCH /api/v1/articles/{id}/publish
    ArticleHandler->>ArticleSvc: Publish(ctx, articleID)
    ArticleSvc->>DB: SELECT articles WHERE id = $1
    DB-->>ArticleSvc: article row
    ArticleSvc->>ArticleSvc: article.Publish() — domain method, checks status preconditions
    ArticleSvc->>DB: UPDATE articles SET status='published', published_at=now() (if first time)
    ArticleSvc->>Outbox: INSERT shared.outbox_events (event_type='article.published', payload)
    Note over DB,Outbox: Same transaction — Outbox Pattern (NIBLAN-DBA-SPEC-001 §16.3)
    ArticleSvc-->>ArticleHandler: ok
    ArticleHandler-->>Editor: 200 OK
```

*Caption: Extrapolated from the analogous `NIBLAN-BE-ARCH-001` Section 31.4's Books publish flow and the given `article.published` event in `NIBLAN-BE-ARCH-001` §38.2; the specific handler name and service method signature are Assumptions (OQ-11), not given verbatim for Articles in any source document.*

---

## 14. Reading Lifecycle (Articles-Specific)

**Articles-Specific — represents the most significant structural difference from Books.**

### 14.1 No Per-Reader Position Tracking

The Articles module has no `articles.reading_progress` table, no `current_position` concept, and no Redis write-through reading buffer. Unlike `NIBLAN-BOOKS-001` Section 13 (which owns a full per-reader position state machine), this module's approved reading-signal infrastructure consists solely of:

- `articles.articles.view_count` — a `bigint` counter incremented on article open/view (`NIBLAN-DBA-SPEC-001` §22.4). This is an aggregate, non-personalized, and non-reversible counter; it does not identify which reader viewed the article or for how long.
- `articles.articles.reading_time_minutes` — a **computed, static field** frozen at publish time; it is not a per-reader measurement, only an estimated reading duration for display in the article listing.

> **Architecture Conflict — AC-03 (Major, reproduced from Section 7):** The Document Request specifies Reading Progress, Reading History, and Reading Sessions as Articles module responsibilities. The approved schema has no mechanism to support any of them at a per-reader level. This is not a Placeholder — it is a **scope gap** that would require new schema (`articles.reading_progress` or equivalent) and a `NIBLAN-DBA-SPEC-001` revision before this section can be completed with concrete design content. This document does not fabricate such a table. The Knowledge Score integration (Section 25) must work around this gap via a different trigger mechanism than Books' `content.chapter_read` event (see OQ-08).

### 14.2 view_count Increment

The only approved "reading engagement" write for articles:

```mermaid
flowchart TD
    A["Reader opens published article"] --> B["Client: GET /api/v1/articles/{slug}"]
    B --> C["ArticleService: IncrementViewCount(ctx, articleID)"]
    C --> D["UPDATE articles.articles SET view_count = view_count + 1 WHERE id = $1"]
    D --> E["Return article body to client"]
```

*Caption: `view_count` increment is a fire-and-forget counter update, not a position-tracking event. It does not trigger any Outbox event and does not feed the Knowledge Score or Forest workers directly (Section 25).*

> `[PLACEHOLDER: confirm whether view_count increments are debounced per-reader (to avoid a single reader inflating the count) or whether counting the same reader's repeated opens is acceptable. Not specified in NIBLAN-DBA-SPEC-001 §22.4.]`

### 14.3 Reading Session Lifecycle

> **Unknown (Master Prompt §24):** No "Reading Session" entity or behavioral pattern analogous to `NIBLAN-BOOKS-001` Section 14's Redis write-through buffer exists or is proposed for Articles. A short-form article does not require a position-save-on-interrupt mechanism in the way an EPUB chapter does. Whether a time-on-page measurement (for analytics or Knowledge Score-triggering purposes) is required, and how it would be implemented, is not determined by any source-of-truth document. Logged as OQ-12 and Future Evolution (Section 44).

---

## 15. Annotation Rules (Bookmarks — Article-Specific)

### 15.1 Articles vs. Books Annotation Scope

**Major Articles-specific difference.** The Books module has three annotation types (`books.bookmarks`, `books.highlights`, `books.notes`) sharing a common `position` jsonb column anchoring them to a specific location within a chapter. The Articles module has **only bookmarks** in the approved schema (`articles.bookmarks`, `NIBLAN-DBA-SPEC-001` §22.2, §22.4). There are no `articles.highlights` or `articles.notes` tables (AC-02, Section 7).

The reason for this difference is structural: `articles.articles.body` is a monolithic text column with no chapter or position concept, so a position-anchored highlight (requiring a DOM or CFI offset) has no approved storage mechanism. Until either a rich-content addressing scheme or separate highlight/note tables are approved for Articles, the only annotation a reader can create is a whole-article bookmark.

### 15.2 Bookmark Rules

- `articles.bookmarks` is a composite-PK `(account_id, article_id)` table — a bookmark is a binary "saved/not-saved" state per reader per article, not a positioned annotation.
- Unlike `articles.likes`, bookmarks are **soft-delete-eligible** — `NIBLAN-DBA-SPEC-001` §22.4 states: *"bookmarks soft-delete-eligible (users expect bookmark history to be recoverable, unlike a like toggle)."*
- Ownership: visible and editable only to the creating `account_id`.
- Optimistic UI: per `NIBLAN-FE-ARCH-001`'s optimistic-update policy table, "Like an article/book" is explicitly listed as safe for optimistic update; bookmarking is structurally analogous (low risk, instantly reversible) and the same posture is conservatively applied here — stated as an Assumption (OQ-13).

```mermaid
flowchart TD
    A["Reader: bookmark article"] --> B["POST /api/v1/articles/{id}/bookmarks"]
    B --> C["ArticleService: CreateBookmark(ctx, accountID, articleID)"]
    C --> D["INSERT articles.bookmarks (account_id, article_id)\n(idempotent: PK conflict = already bookmarked)"]
    D --> E["Return 201 Created"]
    F["Reader: remove bookmark"] --> G["DELETE /api/v1/articles/{id}/bookmarks"]
    G --> H["ArticleService: DeleteBookmark(ctx, accountID, articleID)"]
    H --> I["Soft-delete: SET deleted_at = now()"]
```

*Caption: Bookmark is a simple, whole-article binary toggle persisted immediately to `articles.bookmarks` without a Redis buffering step — unlike Books' reading-position buffering (NIBLAN-BOOKS-001 §13.2), there is no intermediate state to buffer.*

---

## 16. Comment Rules (Article-Specific)

**Articles-Specific — no Books counterpart.** Books has `books.reviews` (public evaluations with a 1–5 star rating, one per account per book). Articles replaces this with `shared.comments` — a threaded, unconstrained-count public-comment system with no embedded rating.

### 16.1 Comment Shape

`shared.comments` columns: `id`, `article_id`, `account_id`, `parent_comment_id` (nullable self-FK for threaded replies), `body` (varchar 2000), `status` (`articles_comment_status`: `visible`/`flagged`/`removed`) (`NIBLAN-DBA-SPEC-001` §22.4). Max nesting depth of 3, enforced at application layer — not a database constraint because recursive CHECKs on depth are impractical (§22.4 Business Rules rationale).

### 16.2 Comment Lifecycle

```mermaid
stateDiagram-v2
    [*] --> visible : account posts comment (default status)
    visible --> flagged : community/automated flag
    flagged --> visible : moderator clears flag
    flagged --> removed : moderator removes
    visible --> removed : moderator removes directly
    removed --> [*]
```

*Caption: The `articles_comment_status` lifecycle, directly derived from the enum values (`NIBLAN-DBA-SPEC-001` §22.3) following the same pattern used for `books_review_status` in `NIBLAN-BOOKS-001` §16.2.*

### 16.3 Business Rules

- Comments are **public by default** — visible to any reader of the article when `status = 'visible'`. This mirrors Books reviews' public-by-default posture (`NIBLAN-BOOKS-001` §16.3) but with the key difference that there is no star rating embedded in a comment.
- A reader may post **multiple comments** on the same article — unlike Books' one-review-per-account-per-book constraint. There is no unique constraint on `(account_id, article_id)` on `shared.comments`.
- Thread depth is capped at **3 knowledge milestones** (root → reply → reply to reply = max), enforced at application layer. A request to post at depth 4 is rejected by the Application Service before the INSERT.
- `shared.comments.parent_comment_id → shared.comments.id` is `RESTRICT` (`NIBLAN-DBA-SPEC-001` §22.6) — deleting a comment with replies soft-deletes (sets `status = 'removed'`) only; it never cascades a hard delete that would orphan reply text.
- `flagged`/`removed` comments are excluded from public display and from all reader-facing feeds.
- GDPR: `shared.comments` is the one `articles.*` table classified as **anonymize-on-deletion** rather than hard-erase — the body is retained and `account_id` is replaced with a sentinel "deleted user" account (`NIBLAN-DBA-SPEC-001` §62.2). This is because other readers have a legitimate interest in comment threads remaining coherent even after an account deletion.

### 16.4 Comment Creation Flow

```mermaid
sequenceDiagram
    actor Reader
    participant API as Article Handler
    participant Svc as ArticleService
    participant DB as shared.comments

    Reader->>API: POST /api/v1/articles/{id}/comments {body, parent_comment_id?}
    API->>Svc: CreateComment(ctx, dto)
    Svc->>DB: SELECT article WHERE id=$1 AND status='published'
    alt Article not published
        Svc-->>API: ErrNotFound / 404
    else Published
        Svc->>Svc: Validate nesting depth ≤ 3 (if parent_comment_id provided)
        alt Depth > 3
            Svc-->>API: ErrValidation / 422
        else Depth valid
            Svc->>DB: INSERT shared.comments (status='visible')
            Svc-->>API: 201 Created
        end
    end
```

*Caption: Comment creation against a published article only; nesting depth check enforced at application layer per §22.4 Business Rules. Endpoint path is an Assumption (OQ-11).*

---

## 17. Likes (Favorites)

**Adapted from `NIBLAN-BOOKS-001` Section 17.** Per Terminology Consistency (Master Prompt §28), the canonical term is **Like** (per `articles.likes` table name) — "Favorite" is a product-surface synonym, not a separate domain concept.

- `articles.likes` composite PK `(account_id, article_id)` — a toggle, not a list of events (`NIBLAN-DBA-SPEC-001` §22.4).
- **Hard-delete-only** — un-liking removes the row; no soft-delete semantics, same rationale as `books.book_likes` (`NIBLAN-DBA-SPEC-001` §22.4: *"likes hard-delete-only"*).
- `NIBLAN-FE-ARCH-001`'s optimistic-update policy table explicitly lists "Like an article/book" as safe for client-side optimistic UI.
- No `average_like_count` materialized column exists on `articles.articles` (unlike `books.books.average_rating` for reviews) — a like count is a live `COUNT(*)` query or a simple counter increment pattern, not a denormalized aggregate in the approved schema.

> `[PLACEHOLDER: confirm whether a denormalized like_count column should be added to articles.articles for display performance — not specified in NIBLAN-DBA-SPEC-001 §22.4; if so, requires a schema ADR and DBA spec revision.]`

---

## 18. Categories

**Identical to `NIBLAN-BOOKS-001` Section structure, adapted for `articles.categories`.** The Articles module's category taxonomy mirrors the Books module's: `articles.categories` is a hierarchical, self-FK (`parent_category_id`) table with the same shape as `books.categories` — confirmed verbatim by `NIBLAN-DBA-SPEC-001` §22.4: *"`categories`: same shape as `books.categories` (hierarchical, self-FK `parent_category_id`)."*

Key differences from Books' categories:

- `articles.categories` and `books.categories` are **separate, independent tables** — they may or may not carry the same taxonomy values. No source document states whether the admin maintains one unified cross-module taxonomy or separate per-module taxonomies.

> `[PLACEHOLDER: confirm whether articles.categories and books.categories are managed as a shared, synchronized taxonomy or as independently maintained per-module taxonomies — not specified in NIBLAN-DBA-SPEC-001; relevant to Admin tooling design.]`

---

## 19. Tags (Article-Specific)

**Articles-Specific — no Books counterpart.** This is the one annotation/categorization mechanism that exists in Articles but not in Books (see `NIBLAN-BOOKS-001` §12.6 for the Books-side gap analysis explaining why Tags are absent there).

`articles.tags`: `id`, `name` (unique, citext), `slug` (`NIBLAN-DBA-SPEC-001` §22.4). `articles.article_tags`: composite PK `(article_id, tag_id)` (`NIBLAN-DBA-SPEC-001` §22.4, §22.5 ERD).

### 19.1 Tag Business Rules

- Tag `name` is unique across all tags (citext unique constraint) — two tags cannot differ only in case.
- Tag `slug` is derived from `name` by the `SlugService` (Section 10.4 pattern) and is used for URL routing (e.g., `/articles/tag/machine-learning`).
- A tag may be applied to many articles; an article may carry many tags — M2M via `articles.article_tags`.
- Who may create a new Tag (author-on-demand vs. admin-only curation) is not specified in any source document.

> `[PLACEHOLDER: confirm whether tag creation is open to any creator (author creates a new tag inline when tagging an article) or requires admin curation — not specified in NIBLAN-DBA-SPEC-001 §22.4. The distinction affects whether an uncurated, unbounded tag namespace is acceptable or whether a tag-approval workflow is needed.]`

### 19.2 Tags vs. Categories

| Dimension | `articles.tags` | `articles.categories` |
|---|---|---|
| Structure | Flat list (no hierarchy) | Hierarchical tree (`parent_category_id`) |
| Application | Many-to-many via `article_tags` | Many-to-many via `article_categories` (implied; composite join table) |
| Curation | `[PLACEHOLDER]` — open or admin-curated? | Admin-curated taxonomy (assumption by analogy with Books) |
| Use case | Free-form topic labels | Editorial taxonomy (sections, genres, themes) |
| Books equivalent | None (`books.categories` only) | `books.categories` |

---

## 20. Recommendation Responsibilities

**Identical to `NIBLAN-BOOKS-001` Section 20.** The Articles module explicitly **must not own** cross-content discovery ranking (`NIBLAN-DBA-SPEC-001` §17). Its only approved contribution toward discovery is publishing `article.published` and any future `article.updated` events that keep the Search module's OpenSearch index current (Section 22). A "Trending Articles" materialized view analogous to `books.mv_trending_books` is not defined in any source document.

> `[PLACEHOLDER: confirm whether a trending/popular articles materialized view is required, and if so, which module owns it. By analogy with books.mv_trending_books (NIBLAN-BE-ARCH-001 §41.3), an articles-equivalent scheduled job could refresh an articles.mv_trending_articles view — but this is not described in any approved document and would require a DBA spec revision and backend architecture addition.]`

---

## 21. AI Responsibilities

**Adapted from `NIBLAN-BOOKS-001` Section 21.** The Articles module's role in the AI integration is strictly as a **content source**, following the AI Governance Documentation Rules (Master Prompt §36):

- **Data sent to the model:** `articles.articles.body` (the full article text) is the source content for AI-assisted reading features. `ai.conversations.context` includes a nullable `"article_id"` field (confirmed in `NIBLAN-DBA-SPEC-001` §25.4 jsonb schema catalog: `{ "book_id": "...", "chapter_id": "...", "article_id": "..." }`), enabling an AI conversation to be scoped to a specific article.
- **Data explicitly NOT sent:** A reader's private bookmarks are Confidential-classified per-account data (Section 39.1); no source document establishes that they are shared with the AI module.
- **Embedding trigger — Open Question:** No article-to-`ai.embeddings` trigger event exists in `NIBLAN-BE-ARCH-001` §38.2's authoritative catalog (compared with Books, where `content.book_published`'s consumers at least include the intent to embed content, even if not catalog-ratified). `ai.embeddings.source_type` does not include an `'article'` value in any source document.

> **Unknown (Master Prompt §24):** Whether article body text is embedded into `ai.embeddings` for semantic retrieval (the mechanism that enables AI article-companion features analogous to the book companion) is not determined by any source-of-truth document. This is a more significant gap for Articles than for Books, since even Books' embedding trigger is unresolved (`NIBLAN-BOOKS-001` §21, ADR-CANDIDATE-BOOKS-09). Logged as OQ-14.

```mermaid
flowchart TD
    A["articles.articles.body\n(published article)"] -.->|"Trigger mechanism: Unknown\nai.embeddings source_type for articles: Unknown"| B["ai.embeddings\n(no confirmed source_type='article')"]
    C["Reader opens AI Companion\nwhile reading an article"] --> D["ai.conversations.context\n{article_id}"]
    D --> E["AI module: RAG query\n(NIBLAN-DBA-SPEC-001 §25.4)"]
```

*Caption: Articles↔AI boundary. The solid arrows reflect approved facts (the context jsonb field, NIBLAN-DBA-SPEC-001 §25.4); the dotted arrow marks the undetermined trigger and the unconfirmed source_type value.*

---

## 22. Search Responsibilities

**Adapted from `NIBLAN-BOOKS-001` Section 22.** The Articles module's search responsibility is publishing `article.published` via Outbox, which Search consumes to enqueue a `search.index_jobs` row with `entity_type = 'article'` (`NIBLAN-DBA-SPEC-001` §30.4 — the `entity_type` column explicitly lists `'article'` as a value).

```mermaid
flowchart TD
    A["articles.articles mutation\n(create/update/publish)"] --> B["Outbox event: article.published\npayload: {article_id, title, author_account_id}"]
    B --> C["search.index_jobs\n(entity_type='article')"]
    C --> D["OpenSearch articles index\n(entity_type='article' in search.index_jobs)"]
```

*Caption: Matches NIBLAN-BE-ARCH-001 §38.2's given event and NIBLAN-DBA-SPEC-001 §30.4's entity_type column values. The Articles module contributes only the Outbox event, not the indexing pipeline.*

The field set exposed for OpenSearch indexing follows the same pattern as Books: `id`, `title`, `excerpt`, `language_id`, `slug`, `category_slugs`, `tag_names`, `author_account_id`, `published_at`, `view_count`, `status`, `reading_time_minutes` — all derivable from `articles.*` without any new field.

> `[PLACEHOLDER: confirm whether an article.updated event (analogous to content.book_updated in NIBLAN-BE-ARCH-001 §38.2) is also required to keep the search index fresh after a published article is edited. article.updated is not in the authoritative Event Catalog; only article.published is. If post-publish edits are expected, this event must be added to NIBLAN-BE-ARCH-001 §38.2 via the PR process described there.]`

FR-010 (`NIBLAN-SAD-001` §11, High priority): *"Users must be able to search across all books, articles, and profiles with sub-100ms response times"* — this is the governing requirement for the search integration; the 100ms target is a Functional Requirement, and the OpenSearch-based architecture above is the approved means to meet it.

---

## 23. Notification Responsibilities

**Adapted from `NIBLAN-BOOKS-001` Section 23.** The Articles module publishes `article.published` consumed by `notifications` per `NIBLAN-BE-ARCH-001` §38.2. No `notifications.templates.code` value for an Articles-originated notification is named in any source document.

> `[PLACEHOLDER: confirm the notifications.templates.code value Articles-originated notifications should resolve to (e.g., a "new article from followed author" template) — not specified in NIBLAN-DBA-SPEC-001 §28.4 or any other source document. Logged as OQ-15.]`

No other Articles-module event (`article.updated`, or a proposed `content.article_read`) is documented as feeding Notifications.

---

## 24. Knowledge Forest Integration

**Adapted from `NIBLAN-BOOKS-001` Section 24.** The approved link from Articles into Forest is the `knowledge_score_source_type = 'article_read'` enum value (`NIBLAN-DBA-SPEC-001` §26.3) — confirming that reading an article is intended to earn Knowledge Score and contribute to Forest node mastery. However, the event that triggers this is a Proposed Event (Section 10.5, OQ-08), and the topic-mapping mechanism is unknown:

```mermaid
flowchart TD
    A["Proposed event: content.article_read\n(not in NIBLAN-BE-ARCH-001 §38.2)"] --> B["Forest/Knowledge Score Worker"]
    B --> C{"Does this article map\nto a forest.nodes topic?"}
    C -- "Mapping mechanism: Unknown" --> D["forest.node_progress update"]
    B --> E["knowledge_forest.ledger\nsource_type='article_read'"]
```

*Caption: Same structural shape as NIBLAN-BOOKS-001 Section 24's Knowledge Forest diagram for books, but more placeholder-dense — both the triggering event and the topic-mapping mechanism are unresolved. The knowledge_score_source_type value itself is the only concrete approved fact here.*

> **Unknown (Master Prompt §24):** The mechanism by which `articles.articles` or `articles.article_tags`/`articles.categories` maps to a `forest.nodes` topic is not specified — the same gap as `NIBLAN-BOOKS-001` §24's `ADR-CANDIDATE-BOOKS-07`. An article may map via its category, its tags, or a separate admin-managed tagging; none of these options is specified. Logged as OQ-16.

---

## 25. Knowledge Score Integration

**Adapted from `NIBLAN-BOOKS-001` Section 25.** `knowledge_score_source_type = 'article_read'` (`NIBLAN-DBA-SPEC-001` §26.3) is the approved Knowledge Score-earning event for article engagement. The project-wide anti-cheat rule applies: every `knowledge_forest.ledger` INSERT originates from an outbox-event-consuming worker, never from a client-facing API call (§26.4).

```mermaid
sequenceDiagram
    participant Trigger as Proposed: content.article_read event
    participant OB as shared.outbox_events
    participant W as Forest/Knowledge Score Worker
    participant Knowledge Score as knowledge_forest.ledger

    Trigger->>OB: Outbox INSERT (event_type='content.article_read') — PROPOSED
    OB->>W: Relay publishes to niblan:articles:content.article_read
    W->>Knowledge Score: INSERT (source_type='article_read', source_id=article_id)
    Note over Knowledge Score: Knowledge Score amount and award rule\nare Knowledge Score-module-owned, not specified here
```

*Caption: Same pattern as NIBLAN-BOOKS-001 Section 25's Knowledge Score integration sequence; the critical difference is that the triggering event (content.article_read) is Proposed — it does not yet appear in NIBLAN-BE-ARCH-001 §38.2's authoritative catalog (OQ-08).*

> **Unknown (Master Prompt §24):** What user action triggers the `content.article_read` event — full scroll-through, time-on-page exceeding `reading_time_minutes`, explicit "Mark as Read" UI action, or simply opening the article (which would make `view_count` increment the trigger) — is not determined by any source-of-truth document. This is a product design decision with direct implications for Knowledge Score-farming abuse (per §26.4's anti-cheat principle). Logged as OQ-17.

---

## 26. Achievement Integration

**Identical to `NIBLAN-BOOKS-001` Section 26 (conflict structure).** No article-specific achievement event is present in `NIBLAN-BE-ARCH-001` §38.2's authoritative Event Catalog. Any achievement criteria of the "articles read," "first article bookmarked," or "N articles liked" shape (`achievements_criteria_type`, `NIBLAN-DBA-SPEC-001` §26.3) cannot be implemented against a ratified event contract until an article-engagement event is added to the catalog.

> **Architecture Conflict — Event Conflict (Major, same class as AC-02 in NIBLAN-BOOKS-001 §26):** Achievement integration for Articles depends on the same category of unresolved event gap as Books. `ADR-CANDIDATE-ARTICLES-08` (Section 47) recommends ratifying an `content.article_read` event (resolving the Knowledge Score integration gap simultaneously) or a generalized `content.article_read` event in `NIBLAN-BE-ARCH-001` §38.2. Logged as OQ-08 (shared with Knowledge Score integration).

---

## 27. Reading Rooms Integration

**Articles-Specific — differs from Books.** `reading_rooms.rooms` has no `article_id` FK (AC-05, Section 7). Unlike Books — where `reading_rooms.rooms.book_id` is an approved nullable FK to `books.books.id` (`NIBLAN-DBA-SPEC-001` §24.4), making a Book-scoped Reading Room a first-class structural concept — Articles has no equivalent relationship in the approved schema.

A Reading Room can discuss an article by convention (participants share a URL, the room title names the article), but:

- No database record links the Room to the Article.
- Archiving an article has no structural cascade effect on any Room (there is no FK to cascade from).
- The Articles module has zero obligation toward Reading Rooms in the current approved architecture.

```mermaid
erDiagram
    READING_ROOMS_ROOMS {
        uuid id PK
        uuid book_id FK_nullable
        varchar title
    }
    ARTICLES {
        uuid id PK
        varchar title
    }
    note["No article_id FK exists on reading_rooms.rooms\n(AC-05 — contrast with book_id which does exist)"]
```

*Caption: Absence diagram — explicitly showing that no approved FK links Reading Rooms to Articles. The `book_id` column is shown for contrast. Logged as OQ-06.*

> **Unknown (Master Prompt §24):** Whether adding an optional `article_id` FK to `reading_rooms.rooms` (mirroring `book_id`) is a near-term product requirement is not determined by any source-of-truth document. If it becomes one, the recommended action is an ADR and a `NIBLAN-DBA-SPEC-001` §24 revision to add the column. Logged as `ADR-CANDIDATE-ARTICLES-09` (Section 47).

---

## 28. SEO Architecture

**Articles-Specific — richer SEO requirements than Books.** Articles are the platform's primary SEO-indexable short-form content; `NIBLAN-FE-ARCH-001` (line 1064) explicitly names JSON-LD `Article` schema as a server-side structured-data responsibility alongside `Book` schema. FR-010 (`NIBLAN-SAD-001` §11) mandates search-indexability of articles.

### 28.1 Rendering Strategy

| Surface | Strategy | Rationale |
|---|---|---|
| Public article catalog listing (feed, tag pages, category pages) | Static Generation (SSG/ISR) | SEO-indexable, infrequently changing (`NIBLAN-FE-ARCH-001` §12, line 368) |
| Article detail page (article body) | Server Component | SEO content, structured-data JSON-LD generation (`NIBLAN-FE-ARCH-001` line 1064) |
| Comments, likes, bookmarks (per-reader state) | Client Component, server-state via API client | Personalized, frequently changing — never long-cached |
| Author profile embedded in article header | Server Component | SEO-relevant author attribution |

### 28.2 JSON-LD Structured Data

`NIBLAN-FE-ARCH-001` line 1064 confirms: structured data (JSON-LD `Article` schema) is generated server-side from data already fetched for rendering — not a separate fetch. The required fields for a schema.org `Article` type, mapped to Articles-module data:

| JSON-LD field | Source column | Notes |
|---|---|---|
| `headline` | `articles.articles.title` | |
| `description` | `articles.articles.excerpt` | Falls back to first N chars of `body` if null |
| `image` | `shared.files` row for `articles.articles.cover_file_id` | |
| `author.name` | Via `auth.accounts.id` → `users.profiles.display_name` | Cross-module read: Articles → Users (read-only, cross-module read via API, not a cross-schema join) |
| `datePublished` | `articles.articles.published_at` | |
| `url` | Canonical URL (Section 29.2) | |
| `inLanguage` | `articles.articles.language_id` | |

> *Assumption: Author name display on an article detail page requires a read from `users.profiles.display_name`, which is owned by the Users module — not a cross-schema SQL join (that violates `NIBLAN-DBA-SPEC-001` §17), but a fetch through the internal API, as the established project-wide pattern for reading across module boundaries at the frontend layer (`NIBLAN-FE-ARCH-001` §5).*

### 28.3 hreflang and Language Variants

Per `NIBLAN-FE-ARCH-001` line 1062 and `NIBLAN-DBA-SPEC-001` §13.3: each locale variant of an article page declares `hreflang` alternates pointing to sibling-language rows via `articles.articles.translation_group_id`, so search engines correctly associate language variants of the same article rather than treating them as duplicate content.

---

## 29. Slug Strategy

**Adapted from `NIBLAN-BOOKS-001` §12.2.** Article slugs follow the same uniqueness contract as Books, but because Articles lack a file-upload-based ingestion path, the slug is generated at article-creation time (not after parsing):

### 29.1 Slug Generation Rules

- `slug` is a `citext` column with a partial unique index `uq_articles_slug_active` — unique among non-deleted articles only (`NIBLAN-DBA-SPEC-001` §22.4).
- Generated by `SlugService` (Section 10.4) from `title` at INSERT time: lowercase, whitespace → hyphen, non-alphanumeric removed, maximum length `[PLACEHOLDER: confirm slug max length — not specified in NIBLAN-DBA-SPEC-001 §22.4]`, with a numeric suffix appended if the derived slug already exists.
- Slugs are **immutable after publish** — changing a published article's slug breaks external links and invalidates search-engine page ranking accumulated under the old URL.

> `[PLACEHOLDER: confirm slug immutability policy — NIBLAN-DBA-SPEC-001 §22.4 does not state whether slug edits are permitted before publish only, or entirely locked after creation. The published-immutability rule above is a conservative Assumption consistent with the SEO posture established in Section 28.]`

### 29.2 Canonical URL Strategy

Canonical URLs follow the locale routing convention established project-wide (`NIBLAN-FE-ARCH-001` §11, Section 43 of this document):

```
/{locale}/articles/{slug}
```

Examples: `/en/articles/the-future-of-ai`, `/ar/articles/mustaqbal-aldhaka`

Each language variant carries a `<link rel="canonical">` pointing to its own URL and `hreflang` alternates for all `translation_group_id` siblings (Section 28.3). No source document specifies a Canonical URL for tag pages, category pages, or author article feeds; these are considered derivative listing pages whose canonicalization follows the project-wide ISR pattern (`NIBLAN-FE-ARCH-001` §12).

### 29.3 Citations and References — Gap Analysis

The Document Request lists "Citations" and "References" as Articles module responsibilities. No `articles.citations` or `articles.references` table exists in the approved schema. Inline citations within article body text (e.g., Markdown footnotes or hyperlinks embedded in `body`) are a presentational convention, not a structured schema concept in current architecture.

> **Unknown (Master Prompt §24):** Structured citations and references (e.g., a bibliographic reference list with DOI, author names, and publication year, associated with an article) are not determined by any source-of-truth document. If academic-style citation support becomes a product requirement, the recommended action is an ADR and a `NIBLAN-DBA-SPEC-001` revision proposing `articles.citations` and `articles.references` tables. Logged as OQ-18.

### 29.4 Rich Content and Embedded Media — Gap Analysis

`articles.articles.body` is typed `text` with the notation "Rich-text/markdown source" (`NIBLAN-DBA-SPEC-001` §22.4). The specific rich-text format (Markdown, Tiptap/ProseMirror JSON, HTML, or another) is not specified.

> `[PLACEHOLDER: confirm the rich-text format stored in articles.articles.body — "Rich-text/markdown source" suggests Markdown or a structured editor output (e.g., ProseMirror/Tiptap JSON), but the exact format is not specified in NIBLAN-DBA-SPEC-001 §22.4. This affects both the frontend editor selection (ADR-CANDIDATE-ARTICLES-10, Section 47) and any server-side parsing needed for reading_time_minutes computation or AI embedding extraction.]`

No `articles.embedded_media` table exists for inline images, videos, or other embedded assets referenced within the article body. Media embedded in the body is presumably referenced by URL within the rich text itself. Logged as OQ-19.

---

## 30. Backend Responsibilities

**Adapted from `NIBLAN-BOOKS-001` Section 28.** Per the Backend Documentation Rules (Master Prompt §38), this section states the Articles module's backend responsibilities by reference to `NIBLAN-BE-ARCH-001`, without redefining its layering.

### 30.1 Package Structure

The Articles module lives at `internal/modules/articles/` (`NIBLAN-BE-ARCH-001` §11, module directory listing, line 416), following the same Clean Architecture layering as Books:

| Layer | Articles-Module Content |
|---|---|
| `domain/` | `Article`, `ArticleStatus`, `Tag`, `Comment`, `CommentStatus` types and invariant-checking methods |
| `application/` | `ArticleService` interface and implementation; `ArticleRepository`, `CommentRepository`, `TagRepository` interfaces |
| `infrastructure/` | `PostgresArticleRepository`, `ArticleCacheAdapter` (Redis cache-aside) |
| `interfaces/` | `ArticleHandler`, route registration (`RegisterRoutes`) |

### 30.2 Repository Boundaries

Following `NIBLAN-DBA-SPEC-001` §16.2's aggregate-split convention: `article_repository.go` covers `articles.articles`, `articles.article_tags`, `articles.categories`; `comment_repository.go` covers `shared.comments`; `tag_repository.go` covers `articles.tags`; `like_repository.go` and `bookmark_repository.go` cover their respective tables as thin, independent consistency units.

> *Assumption: the repository split above extrapolates from `NIBLAN-BOOKS-001` §28.2's explicitly-described Books repository structure, applying the same aggregate-split principle stated in `NIBLAN-DBA-SPEC-001` §16.2. No per-repository name is given verbatim for Articles in any source document (OQ-11).*

### 30.3 Events

The Articles module's Application Service layer is the sole publisher of domain events (Section 10.5), writing them to `shared.outbox_events` within the same database transaction as the triggering write, per the Outbox Pattern (`NIBLAN-DBA-SPEC-001` §16.3).

Currently ratified events (in `NIBLAN-BE-ARCH-001` §38.2): `article.published` only.
Proposed events: `content.article_read` (OQ-08, ADR-CANDIDATE-ARTICLES-08).

### 30.4 API Surface (Cross-Reference Only)

Per Section 5.4, this document does not define a REST endpoint catalog. No Articles-module endpoints are given verbatim in `NIBLAN-BE-ARCH-001` (unlike Books, where `NIBLAN-BE-ARCH-001` §16.2 explicitly names `GET /api/v1/books/{id}`, `GET /api/v1/books/{id}/chapters`, and `POST /api/v1/books/{id}/highlights`). The following paths are Assumptions extrapolating the `/api/v1/{module}/` convention:

- `POST /api/v1/articles` — create article (draft)
- `PATCH /api/v1/articles/{id}` — update article (body, tags, categories)
- `PATCH /api/v1/articles/{id}/publish` — editorial publish transition
- `GET /api/v1/articles/{slug}` — fetch published article by slug (public)
- `POST /api/v1/articles/{id}/comments` — post a comment
- `POST /api/v1/articles/{id}/likes` — like an article
- `DELETE /api/v1/articles/{id}/likes` — unlike
- `POST /api/v1/articles/{id}/bookmarks` — bookmark
- `DELETE /api/v1/articles/{id}/bookmarks` — remove bookmark

All are forward-referenced to `NIBLAN-API-SPEC-001` (Tier 7, not yet written) for ratification. Logged as OQ-11.

### 30.5 Scheduled Jobs

No Articles-module scheduled job is listed in `NIBLAN-BE-ARCH-001` §41.3's authoritative scheduler catalog (the three listed jobs are `trending_books_refresh`, `send_scheduled_notifications`, and `cleanup_expired_tokens`). If a `trending_articles_refresh` job is needed (Section 20 Placeholder), it would require a `NIBLAN-BE-ARCH-001` §41 revision.

---

## 31. Frontend Responsibilities

**Adapted from `NIBLAN-BOOKS-001` Section 29.** Per the Frontend Documentation Rules (Master Prompt §39), this section states the Articles module's frontend responsibilities by reference to `NIBLAN-FE-ARCH-001`.

### 31.1 Feature Folder Mapping

`articles/` feature folder maps to `services/articles`, `articles.articles`, and `shared.comments` (`NIBLAN-FE-ARCH-001` line 290). Frontend API client module: `articles-service.ts` (`NIBLAN-FE-ARCH-001` line 648).

### 31.2 Rendering Strategy

Identical to Section 28.1 — Server Components for article detail bodies (SEO), SSG/ISR for catalog/tag/category listings, Client Components for per-reader state (comments, likes, bookmarks).

### 31.3 Embedded Media — Frontend Boundary

The frontend is responsible for parsing and rendering embedded media references within `articles.articles.body` (inline images, iframes, embedded videos) according to whatever rich-text format is confirmed as canonical (Section 29.4 Placeholder). This is a Frontend concern; the Articles module owns only the raw `body text` content.

### 31.4 Optimistic UI

Per `NIBLAN-FE-ARCH-001`'s optimistic-update policy table:

| Action | Optimistic UI? | Source |
|---|---|---|
| Like an article | Yes | `NIBLAN-FE-ARCH-001` optimistic-update policy table (explicitly listed) |
| Bookmark an article | Yes (Assumption — same risk profile as like) | OQ-13 |
| Post a comment | No (conservative default; threaded state too complex to optimistically insert without knowing assigned ID and depth) | Assumption; not listed in `NIBLAN-FE-ARCH-001` policy table |

### 31.5 Type Definitions

`types/articles.ts` mirrors `articles.articles`'s data dictionary and `articles_status` enum field-for-field, following the Terminology Consistency rule (Master Prompt §28) already established by the illustrative `Book` / `BookStatus` interface in `NIBLAN-FE-ARCH-001` Appendix A.

---

## 32. Ownership Rules, Permissions, and Authorization

**Adapted from `NIBLAN-BOOKS-001` Section 30.** The Articles module consumes the project-wide four-role model (`NIBLAN-BE-ARCH-001` §32.1, `NIBLAN-AUTH-001` §34) — it does not define its own roles.

### 32.1 Roles

| Role | Scopes Relevant to Articles |
|---|---|
| `reader` | `read:content`, `write:highlights` (covers comments, likes, bookmarks per convention) |
| `creator` | `read:content`, `write:own_content`, `view:analytics` |
| `admin` | `read:all`, `write:all`, `moderate:chat`, `view:reports` |
| `super_admin` | All scopes |

### 32.2 Two-Level Authorization

**Identical pattern to `NIBLAN-BOOKS-001` Section 30.2:** middleware checks coarse-grained scope; Application Service checks fine-grained ownership.

```mermaid
flowchart TD
    A["Authenticated request: e.g. PATCH /articles/{id}"] --> B["RBAC Middleware: scope check"]
    B -- "Missing scope" --> C["403 Forbidden"]
    B -- "Scope present" --> D["ArticleService: load Article"]
    D --> E{"resource.AuthorAccountID == accountIDFromContext(ctx)?"}
    E -- No, and not admin --> F["ErrForbidden"]
    E -- Yes, or admin scope --> G["Proceed with mutation"]
```

### 32.3 Permissions Summary

| Action | Required Scope | Additional Ownership Check |
|---|---|---|
| Read published article | `read:content` | None (public content) |
| Read draft/in_review article | `read:content` + creator/admin | `author_account_id` match, or admin scope |
| Create/update article body, tags, categories | `write:own_content` (creator) or `write:all` (admin) | `author_account_id` match, unless admin |
| Submit article for review (`draft → in_review`) | `write:own_content` | `author_account_id` match |
| Approve/reject article (`in_review → published/draft`) | `write:all` (admin) | None — admin scope sufficient |
| Post a comment | `write:highlights` (assumed, same convention as Books reviews) | None at creation; `account_id` match required to delete own comment |
| Moderate (flag/remove) a comment | `moderate:chat` or `write:all` (admin) | None |
| Like/unlike an article | `write:highlights` (assumed) | Composite key `(account_id, article_id)` match on unlike |
| Bookmark/remove bookmark | `write:highlights` (assumed) | `account_id` match |

> *Assumption: `write:highlights` conservatively assumed to cover comments, likes, and bookmarks, following the same logic as `NIBLAN-BOOKS-001` §30.3's Assumption for reviews and likes — no dedicated `write:comments` or `write:bookmarks` scope is named in `NIBLAN-BE-ARCH-001` §32.1. Logged as OQ-20.*

---

## 33. Validation Rules

**Adapted from `NIBLAN-BOOKS-001` Section 31.**

| Rule | Enforced At | Source |
|---|---|---|
| Active article slug must be unique | Database partial unique index `uq_articles_slug_active` | `NIBLAN-DBA-SPEC-001` §22.4 |
| Comment body max 2000 characters | Database `varchar(2000)` | `NIBLAN-DBA-SPEC-001` §22.4 |
| Comment nesting depth ≤ 3 | Application Service (not a DB constraint) | `NIBLAN-DBA-SPEC-001` §22.4 Business Rules |
| `Like` is idempotent (liking twice = no-op) | Composite PK conflict handling | `NIBLAN-DBA-SPEC-001` §22.4 |
| Article `status` transitions follow the approved graph | Domain method (`Article.Publish()` etc.) | Section 12.1; same pattern as `NIBLAN-BE-ARCH-001` §27 |
| `tag.name` unique | Database citext unique constraint | `NIBLAN-DBA-SPEC-001` §22.4 |
| `reading_time_minutes` frozen after publish | Application Service guard | `NIBLAN-DBA-SPEC-001` §22.4 Business Rules |
| Comment references an existing, non-deleted, published article | FK `RESTRICT` + Application Service pre-check | `NIBLAN-DBA-SPEC-001` §22.6 |

Request-shape validation (required fields, string lengths, type coercion) is delegated to the validation library selected by `NIBLAN-BE-ARCH-001` §29.2 (currently `ADR-CANDIDATE-004` in that document, not yet resolved).

---

## 34. Error Handling Responsibilities

**Adapted from `NIBLAN-BOOKS-001` Section 32.** The Articles module uses the project-wide `DomainError` type (`NIBLAN-BE-ARCH-001` §34.5) exclusively. Known Articles-specific error conditions, drawn from source material and conservative analogy to Books:

| Condition | Error Code | Source |
|---|---|---|
| Article not found | `ERR_NOT_FOUND` | `NIBLAN-BE-ARCH-001` §34.5 (by analogy — explicit Books example) |
| Posting a comment on an unpublished/archived article | `ERR_NOT_FOUND` or custom validation error | Inferred from §16.4 flow |
| Comment nesting depth exceeded | `ERR_VALIDATION` | Section 16.4 |
| Publishing an already-published article | `ErrAlreadyPublished` (by analogy with `NIBLAN-BE-ARCH-001` §54.2's Books example) | Assumption OQ-11 |
| Publishing an archived article | `ErrInvalidTransition` | Assumption OQ-11 |
| Accessing another account's bookmark | `ErrForbidden` | `NIBLAN-BE-ARCH-001` §32.3 pattern |

All Articles-module API errors use the project-wide error envelope (`NIBLAN-BE-ARCH-001` §35.1). Infrastructure errors (Postgres, Redis) are never surfaced raw past the repository layer.

---

## 35. Caching Requirements

**Adapted from `NIBLAN-BOOKS-001` Section 33.**

| Data | Pattern | TTL / Invalidation |
|---|---|---|
| Article metadata by ID or slug | Cache-aside (read-through) | 5–15 min TTL; invalidated on `article.published` Outbox consumption |
| Tag list (global) | Cache-aside | Longer TTL (tags change infrequently); invalidated on tag create/delete |
| Comment thread (first page) | Cache-aside | Short TTL (< 1 min) or no cache — comments are high-frequency interactive content |
| Like count | Redis counter (INCR/DECR) or derived from DB on cache miss | `[PLACEHOLDER: confirm whether like_count is maintained as a Redis counter or derived from articles.likes count query — not specified in any source document]` |

### 35.1 Cache Key Convention

Canonical key pattern follows `NIBLAN-BE-ARCH-001` §49.3's `niblan:<module>:<entity>:<identifier>` convention: `niblan:articles:article:{id}` or `niblan:articles:article:slug:{slug}`. (By direct analogy with `niblan:books:book:{id}` from `NIBLAN-BOOKS-001` §33.1.)

### 35.2 Invalidation Flow

```mermaid
flowchart TD
    A["Write committed to articles.articles"] --> B["OutboxPublisher inserts article.published / article.updated"]
    B --> C["Outbox Relay → Cache Invalidation Worker"]
    C --> D["DEL niblan:articles:article:{id}"]
    D --> E["Next read miss repopulates from articles.articles"]
```

*Caption: Matches NIBLAN-BE-ARCH-001 §49.4's general cache invalidation flow, specialized to the Articles module's cache key.*

---

## 36. Performance Targets

**Adapted from `NIBLAN-BOOKS-001` Section 34.**

| Operation | P50 Target | P99 Target | Source |
|---|---|---|---|
| Article point lookup by ID or slug | < 5 ms | < 30 ms | `NIBLAN-DBA-SPEC-001` §63 ("Book/article point lookup") |
| Comment list (paginated by `article_id, created_at` covering index) | < 5 ms | < 30 ms | `NIBLAN-DBA-SPEC-001` §63 (general point lookup; §22.8 notes covering index for this pattern) |
| Full-text article search (OpenSearch) | < 50 ms | < 200 ms | `NIBLAN-DBA-SPEC-001` §63 (general full-text search target) |
| `view_count` increment | < 2 ms | < 10 ms | Assumption: simple counter UPDATE; not specified per `NIBLAN-DBA-SPEC-001` §63 |

> `[PLACEHOLDER: confirm whether comment-creation and like/bookmark-toggle require their own P50/P99 targets — not specified in NIBLAN-DBA-SPEC-001 §63 beyond the general point-lookup targets.]`

---

## 37. Scalability Strategy

**Adapted from `NIBLAN-BOOKS-001` Section 35.** Articles' dominant scalability concern is different from Books' (`books.reading_progress` at 150M rows). For Articles, the high-volume tables are:

- `shared.comments` — grows proportionally to user engagement and number of published articles; no cap or per-article limit in the approved schema.
- `articles.likes` — a simple composite-key toggle table; scales linearly with reads × articles but has no concurrent-write contention concern.

`shared.comments` carries `idx_comments_article_id_created_at` (`NIBLAN-DBA-SPEC-001` §39) as a covering index for its dominant read pattern (chronological pagination). No partitioning is specified or implied for any `articles.*` table at current scale.

> `[PLACEHOLDER: confirm at what shared.comments row count (or write QPS) partitioning should be evaluated — not specified in NIBLAN-DBA-SPEC-001; analogous to the books.reading_progress partitioning gap (NIBLAN-BOOKS-001 §35.2, ADR-CANDIDATE-BOOKS-11). Logged as OQ-21.]`

Unlike Books, the Articles module has no write-through Redis buffer (there is no position to buffer, Section 14), so `articles.*` write volume is entirely direct-to-Postgres.

---

## 38. Observability, Metrics, and Logging

**Adapted from `NIBLAN-BOOKS-001` Section 36.**

### 38.1 Logging

Follows `NIBLAN-DBA-SPEC-001` §67's no-PII-in-logs-by-default rule. Comment **body text** (`shared.comments.body`) and article **body** (`articles.articles.body`) must never appear in application logs at any level — these are free-text, potentially-personal fields. Rows are referenced by `id` only in logs.

### 38.2 Metrics

Following the general per-module dashboard pattern (`NIBLAN-DBA-SPEC-001` §66), Articles-specific candidate metrics:

| Metric | Rationale |
|---|---|
| `articles_published_count` | Tracks content growth; input to search index capacity planning |
| `articles_comment_creation_rate` | Tracks engagement volume; feeds comment-table capacity planning |
| `articles_like_toggle_rate` | Tracks engagement volume |
| `articles_view_count_increment_rate` | Proxy for article traffic load |
| `articles_in_review_queue_depth` | Editorial operations metric — how many articles are awaiting editorial decision |

### 38.3 Monitoring

`articles_in_review_queue_depth` is the Articles module's most operationally distinctive metric — a queue that grows without editorial attention signals a content-operations bottleneck, not a system failure. A threshold alert (e.g., > 50 articles in `in_review` for > 24 hours) is a recommended candidate for the platform's alerting configuration.

---

## 39. Security Considerations

**Adapted from `NIBLAN-BOOKS-001` Section 37.** Per the Security Documentation Rules (Master Prompt §29):

### 39.1 Data Classification

| Data | Classification | Source |
|---|---|---|
| Published article title, excerpt, cover | Public | `NIBLAN-DBA-SPEC-001` §60 (Published book/article content is Public by analogy with "Published book titles/covers") |
| Draft/in_review article body | Internal (author/admin only) | Conservative inference from §60's Internal tier definition |
| Comment body (public when `visible`) | Public when visible; Internal when `flagged`/`removed` | Conservative inference |
| Bookmarks | Confidential | By analogy with `books.bookmarks` and the explicit "reading history" Confidential example in §60 |
| Likes | Confidential (per-reader affinity) | Conservative inference — like count is Public, but who liked it is per-account |
| Author `account_id` on an article | Public for published articles | Published attribution is product-intended |

### 39.2 Encryption Posture

No `articles.*` column appears in `NIBLAN-DBA-SPEC-001` §59.1's application-layer-encrypted column list (same posture as Books). Standard disk-level encryption and TLS 1.2+ in transit apply uniformly.

### 39.3 Least Privilege

Per `NIBLAN-DBA-SPEC-001` §68.1: `svc_articles` should have full DML on `articles.*` and `SELECT` on `shared.files`/`shared.languages` — analogous to `svc_books`. However, `svc_articles` is **not listed** in §68.1's explicit service-role table (AC-04, Section 7). This document treats its existence as implied by the established pattern but cannot assert it as documented fact. Logged as OQ-05.

### 39.4 Threat-Relevant Surfaces

| Surface | Threat | Mitigation |
|---|---|---|
| Comment free-text body | Stored XSS — comment body rendered to readers | Output escaping in the frontend renderer; `flagged`/`removed` status to suppress after detection |
| Article body (rich text) | Stored XSS — if body is rendered as raw HTML | Sanitization pipeline at write time (`[PLACEHOLDER: confirm server-side HTML sanitization is applied to article body on save — not specified in any source document]`) |
| `view_count` increment endpoint | Counted-view inflation / abuse | `[PLACEHOLDER: confirm whether any per-IP or per-account deduplication is applied to view_count increments]` |
| `article.published` Outbox event | Cross-module event injection | Outbox Pattern's DB-level write keeps events within the transaction boundary; no external publisher can inject events directly |

---

## 40. Privacy Considerations

**Adapted from `NIBLAN-BOOKS-001` Section 38.** Per `NIBLAN-DBA-SPEC-001` §62:

- **Right to Access:** Every `articles.*` table is indexed on `account_id` (or `author_account_id`) for GDPR export inclusion.
- **Right to Erasure:** Account deletion handling per `NIBLAN-DBA-SPEC-001` §62.2:
  - `articles.articles` — author's own articles: `[PLACEHOLDER: confirm whether a deleted account's published articles are anonymized (author_account_id → sentinel) or fully deleted — §62.2 does not enumerate articles.articles explicitly; recommend DBA spec revision]`. Logged as OQ-22.
  - `shared.comments` — **anonymized** (body retained, `account_id` → sentinel deleted-user account, `NIBLAN-DBA-SPEC-001` §62.2, explicitly listed). This is given verbatim, not inferred.
  - `articles.likes`, `articles.bookmarks` — per-account data; no other party's interest in them → conservative inference is hard-erase on deletion. Logged as OQ-22.

The personalization-consent flag (`users.preferences.ai_personalization_opt_in`) governs whether article-reading activity may inform AI-driven personalization; Articles does not store this flag.

---

## 41. Compliance Requirements

**Adapted from `NIBLAN-BOOKS-001` Section 39.** No Articles-module-specific regulatory regime beyond general GDPR posture (Section 40) is named in any source document. Content-licensing requirements for articles (who owns the copyright to content published through the platform, and under what license) are not addressed in any approved document.

> **Unknown (Master Prompt §24):** Content-licensing requirements for articles are not addressed in `NIBLAN-SAD-001`, `NIBLAN-DBA-SPEC-001`, or `NIBLAN-BE-ARCH-001`. Recommend resolving via a stakeholder/Legal decision. Logged as OQ-23.

---

## 42. Accessibility Considerations

**Identical to `NIBLAN-BOOKS-001` Section 40.** WCAG 2.1 Level AA baseline (`NIBLAN-FE-ARCH-001` accessibility section). Articles-specific applications:

- Article cover images use `articles.articles.title` as default `alt` text when no editorial alt text is supplied.
- Long-form article body is not auto-translated; each language edition is a distinct row (Section 43).
- Comment threads rendered as `<ul>`/`<li>` with proper ARIA nesting attributes to convey depth to screen readers — `[PLACEHOLDER: confirm specific ARIA pattern for threaded comments to depth 3]`.

---

## 43. Internationalization Considerations

**Identical to `NIBLAN-BOOKS-001` Section 41.** Per `NIBLAN-DBA-SPEC-001` §13.3 and `NIBLAN-FE-ARCH-001`:

- Each `articles.articles` row carries a single `language_id` — a row is a single-language artifact.
- `translation_group_id` links all language variants of the same conceptual article.
- RTL languages flagged via `shared.languages.is_rtl`.
- URL routing: `/{locale}/articles/{slug}` with `hreflang` alternates from `translation_group_id` siblings (Section 28.3, Section 29.2).

---

## 44. Future Evolution

Consolidating every Future/Planned/Unknown item surfaced throughout this document, per the Future Planning Policy (Master Prompt §25):

| Item | Status | Source / First Raised |
|---|---|---|
| Multi-author / collaborative articles | Planned (Future Expansion) | `NIBLAN-DBA-SPEC-001` §22.7; Section 12.4 |
| Article series | Planned (Future Expansion) | `NIBLAN-DBA-SPEC-001` §22.7 |
| Paywalled premium articles (Payments entitlement) | Planned (Future Expansion) | `NIBLAN-DBA-SPEC-001` §22.7 |
| Scheduled publishing (`scheduled_publish_at`) | Unknown | Section 9 |
| Version history / article revisions | Unknown | Section 9 |
| Structured citations and references | Unknown | Section 29.3 |
| Embedded media table (`articles.embedded_media`) | Unknown | Section 9, Section 29.4 |
| Highlights for articles (`articles.highlights`) | Unknown / Proposed schema change | Section 9 (AC-02) |
| Notes for articles (`articles.notes`) | Unknown / Proposed schema change | Section 9 (AC-02) |
| Reviews and ratings for articles (`articles.reviews`) | Unknown / Proposed schema change | Section 9 (AC-02) |
| Per-reader article reading progress | Unknown / Proposed schema change | Section 14 (AC-03) |
| Time-on-page reading session tracking | Unknown | Section 14.3 |
| Publications as a first-class entity | Unknown / Proposed schema change | Section 9.1 |
| Article↔Reading Rooms FK (`reading_rooms.rooms.article_id`) | Unknown | Section 27 (AC-05) |
| Trending articles materialized view | Unknown | Section 20 |
| AI embedding support for article content | Unknown | Section 21 |
| `content.article_read` Knowledge Score-triggering event | Open Question (Event Conflict) | Section 25, OQ-08 |
| Articles-specific achievement events | Open Question (Event Conflict) | Section 26 |
| Like count denormalized column | Unknown | Section 17 |
| Rich text format standardization | Unknown | Section 29.4 |

---

## 45. Cross-References

| Topic | Document | Section |
|---|---|---|
| `articles.*` schema, data dictionary, constraints, indexes | `NIBLAN-DBA-SPEC-001` | §22 |
| Shared reference tables (`shared.files`, `shared.languages`) | `NIBLAN-DBA-SPEC-001` | §18 |
| Module Boundaries | `NIBLAN-DBA-SPEC-001` | §17 |
| Outbox Pattern | `NIBLAN-DBA-SPEC-001` | §16.3 |
| Data Classification, Retention, GDPR, Encryption, Threat Model | `NIBLAN-DBA-SPEC-001` | §59–62, §69 |
| Performance Targets, Capacity Planning, Monitoring | `NIBLAN-DBA-SPEC-001` | §63–66 |
| `knowledge_score_source_type` enum including `'article_read'` | `NIBLAN-DBA-SPEC-001` | §26.3 |
| `ai.conversations.context` jsonb schema including `article_id` | `NIBLAN-DBA-SPEC-001` | §25.4 |
| `entity_type='article'` in `search.index_jobs` | `NIBLAN-DBA-SPEC-001` | §30.4 |
| GDPR anonymization of `shared.comments` | `NIBLAN-DBA-SPEC-001` | §62.2 |
| Authoritative Outbox Event Catalog (`article.published`) | `NIBLAN-BE-ARCH-001` | §38.2 |
| Articles module package path | `NIBLAN-BE-ARCH-001` | §11 (line 416) |
| Module schema/path table | `NIBLAN-BE-ARCH-001` | §Appendix A |
| Module dependency matrix (articles row) | `NIBLAN-BE-ARCH-001` | §Appendix C |
| Clean Architecture layering | `NIBLAN-BE-ARCH-001` | §16 |
| RBAC roles/scopes, ownership authorization pattern | `NIBLAN-BE-ARCH-001` | §32 |
| API Standards (pagination, idempotency, response envelope) | `NIBLAN-BE-ARCH-001` | §33, §35 |
| Caching patterns and key conventions | `NIBLAN-BE-ARCH-001` | §49 |
| `articles/` feature folder, `articles-service.ts` | `NIBLAN-FE-ARCH-001` | §10 (line 290), §25 (line 648) |
| JSON-LD Article schema generation | `NIBLAN-FE-ARCH-001` | line 1064 |
| hreflang and `translation_group_id` | `NIBLAN-FE-ARCH-001` | line 1062 |
| Optimistic UI policy (Like an article) | `NIBLAN-FE-ARCH-001` | optimistic-update policy table (line 946) |
| Rendering strategy (Server Components, SSG/ISR) | `NIBLAN-FE-ARCH-001` | §12, line 366–368 |
| Account identity, sessions | `NIBLAN-AUTH-001` | full document |
| Reference Content Module (Books inheritance) | `NIBLAN-BOOKS-001` | full document |
| DDD Bounded Contexts | `NIBLAN-SAD-001` | §24–27 |
| FR-010 (search across books, articles, profiles) | `NIBLAN-SAD-001` | §11 |

---

## 46. Glossary

Terms are defined as used within this document specifically. Where a term is shared with the Books module, the canonical definition is in `NIBLAN-BOOKS-001` §43 and is reproduced here only where an Articles-specific nuance applies.

| Term | Definition (Articles-Specific) |
|---|---|
| Article | A single-author, monolithic-body, short-form text piece; the Aggregate Root of the Articles module. Not a chapter, podcast episode, or comment. Owned at `articles.articles`. |
| `author_account_id` | The single non-nullable FK on `articles.articles` pointing to `auth.accounts.id` — the one credited author of the article. No join table; no co-authorship in current schema. |
| Body | The full article text stored in `articles.articles.body` (typed `text`, "rich-text/markdown source"); the format of its markup is a Placeholder (Section 29.4). Not a database column name used in cross-module SQL joins. |
| Bookmark | A whole-article binary "saved/not-saved" record per `(account_id, article_id)` at `articles.bookmarks`; soft-delete eligible. Distinct from a Books bookmark (which is position-anchored within a chapter). |
| Comment | A threaded public text entry (`shared.comments`) on a published article, up to 3 knowledge milestones of nesting. Not equivalent to a Books review — has no embedded star rating. |
| `CommentStatus` | The `articles_comment_status` enum: `visible`, `flagged`, `removed`. |
| Editorial Workflow | The human-decision sequence `draft → in_review → published` (and associated return/unpublish/archive paths) governing an article's visibility. Distinct from the Books ingestion workflow, which involves a file-parsing worker. |
| Like | The binary per-account engagement recorded at `articles.likes`, composite PK `(account_id, article_id)`, hard-delete on un-like. Also called "Favorite" in some product-surface contexts; this document uses "Like" (the canonical table name). |
| Publication | An editorial outlet entity — this term has **no approved schema representation** in the Articles module (Section 9.1, OQ-07). Not to be confused with the act of publishing (transitioning an article to `published` status). |
| `published_at` | Set exactly once on the first transition of an article to `published` status. Not reset on unpublish/republish cycles. |
| `ReadingTime` | `articles.articles.reading_time_minutes` — a value object computed from the body's word count; recomputed on every save while `draft`/`in_review`, frozen once `published`. A static display field, not a per-reader measurement. |
| Slug | A `citext` URL-safe unique identifier derived from the article's title, unique among non-deleted articles via `uq_articles_slug_active`. Immutable after publish (Section 29.1 Assumption). |
| Tag | A flat, free-form topic label (`articles.tags`) applied to articles via `articles.article_tags` M2M. Has no counterpart in `books.*`. Distinct from a Category (hierarchical, curated). |
| `translation_group_id` | A UUID grouping all language variants of the same conceptual article under the `articles.articles` table; enables `hreflang` alternate declarations and the frontend language-switcher navigation. |
| `view_count` | A `bigint` counter on `articles.articles` incremented on article open. A non-personalized, non-reversible aggregate signal — the only approved reading-engagement write for the current Articles module. |

---

## 47. Architecture Decision References

No ADR exists today specifically for any Articles module decision. The following candidates are raised by this document, each traceable to a specific Architecture Conflict, Placeholder, or Open Question:

| ADR Candidate | Decision Needed | Raised In | Blocking What |
|---|---|---|---|
| `ADR-CANDIDATE-ARTICLES-01` | Ratify `svc_articles` role grants in `NIBLAN-DBA-SPEC-001` §68.1 (currently missing from the explicit role table) | Section 39.3 (AC-04, OQ-05) | Least-privilege enforcement for `articles.*` |
| `ADR-CANDIDATE-ARTICLES-02` | Confirm whether `in_review → draft` (return-for-changes) is a valid editorial transition | Section 12.1 (OQ-09) | Editorial workflow completeness |
| `ADR-CANDIDATE-ARTICLES-03` | Define multi-author support design (new `articles.article_authors` join table, or other approach) | Section 12.4; §22.7 Future Expansion | Section 9 "Authors" row advancement |
| `ADR-CANDIDATE-ARTICLES-04` | Decide whether Highlights and Notes should be added to `articles.*` (`articles.highlights`, `articles.notes` tables) | Section 9 (AC-02, OQ-03) | Section 9 "Highlights / Notes" rows |
| `ADR-CANDIDATE-ARTICLES-05` | Decide whether a Reviews/Ratings model should be added to `articles.*` | Section 9 (AC-02, OQ-03) | Section 9 "Reviews / Ratings" rows |
| `ADR-CANDIDATE-ARTICLES-06` | Define per-reader Reading Progress model for articles — what user action triggers it, what is stored | Section 14 (AC-03, OQ-04) | Section 9 "Reading Progress" rows; Knowledge Score trigger (OQ-08) |
| `ADR-CANDIDATE-ARTICLES-07` | Define Scheduled Publishing mechanism (`scheduled_publish_at` or a scheduling service) | Section 9; Section 44 | Section 9 "Scheduled Publishing" row |
| `ADR-CANDIDATE-ARTICLES-08` | Ratify an `content.article_read` (or `content.article_read`) event in `NIBLAN-BE-ARCH-001` §38.2 to enable Knowledge Score and Achievement integration | Sections 10.5, 25, 26 (OQ-08) | Knowledge Score integration; Achievement integration |
| `ADR-CANDIDATE-ARTICLES-09` | Decide whether `reading_rooms.rooms.article_id` FK should be added (mirroring `book_id`) | Section 27 (AC-05, OQ-06) | Reading Rooms Integration section completion |
| `ADR-CANDIDATE-ARTICLES-10` | Select and ratify the rich-text format for `articles.articles.body` (Markdown, ProseMirror/Tiptap JSON, or other) | Section 29.4 (OQ-19) | Frontend editor selection; `reading_time_minutes` word-count algorithm; AI embedding extraction |
| `ADR-CANDIDATE-ARTICLES-11` | Define Version History / Revision model for Articles | Section 9; Section 44 (OQ-24) | Version History scope |
| `ADR-CANDIDATE-ARTICLES-12` | Define Publications as a first-class entity (`articles.publications` table design) | Section 9.1 (OQ-07) | Author attribution model evolution |

Per Master Prompt §16, this document only references the **need** for each ADR; it does not draft Context/Decision/Alternatives/Consequences sections. Each ADR must be authored and ratified by the relevant stakeholder group before the corresponding Open Question can be closed.

---

## 48. Review Checklist

```
- [ ] Document Control block complete: ID, version, owner, audience, review cycle
- [ ] Revision History entry present for 0.1.0
- [ ] Approval Matrix lists every required sign-off role with status
- [ ] All 5 Architecture Conflicts (AC-01 through AC-05) logged in Section 7 and Section 50
- [ ] All 24 Open Questions (OQ-01 through OQ-24) consolidated in Section 50
- [ ] All 12 ADR Candidates (ADR-CANDIDATE-ARTICLES-01 through -12) in Section 47
- [ ] No fabricated tables, columns, services, endpoints, or libraries (Anti-Hallucination Protocol, Master Prompt §21)
- [ ] No schema content contradicting NIBLAN-DBA-SPEC-001 §22
- [ ] No Event Catalog entries not present in NIBLAN-BE-ARCH-001 §38.2 without an explicit Assumption/Proposed label
- [ ] Every "Identical to Books" section is a cross-reference, not a duplication
- [ ] Every "Adapted from Books" section states the delta explicitly
- [ ] Every "Articles-Specific" section is justified by its absence in NIBLAN-BOOKS-001
- [ ] Domain Invariants table covers all approved business rules from NIBLAN-DBA-SPEC-001 §22
- [ ] All 5 Mermaid state machine diagrams render valid syntax:
      - Article Lifecycle (Section 12.1)
      - Editorial Workflow (Section 13.1)
      - Comment Lifecycle (Section 16.2)
      - Reading Lifecycle / view_count flow (Section 14.2)
      - Bookmark flow (Section 15.2)
- [ ] All additional Mermaid diagrams (context flowchart, domain model class, ERD, permission flow, sequence diagrams, search/AI/Knowledge Score integrations) render valid syntax
- [ ] Cross-References table (Section 45) points to specific section numbers in each referenced document
- [ ] Glossary defines every domain term used in a context that could differ from the Books equivalent
- [ ] Future Evolution (Section 44) uses only "Planned" or "Unknown" — no "Current" claims for unimplemented features
- [ ] Module Responsibilities Reconciliation (Section 9) covers all 34 items from the Document Request
- [ ] Permissions Summary (Section 32.3) cross-references NIBLAN-BE-ARCH-001 §32.1 for all scope strings used
- [ ] Data Classification (Section 39.1) is consistent with NIBLAN-DBA-SPEC-001 §60 and NIBLAN-AUTH-001 §69.1
- [ ] GDPR erasure handling for shared.comments is cited directly from NIBLAN-DBA-SPEC-001 §62.2 (given, not inferred)
- [ ] GDPR erasure for articles.articles.author_account_id is correctly logged as a Placeholder (not given verbatim)
- [ ] Performance targets trace back to NIBLAN-DBA-SPEC-001 §63
- [ ] Cache key convention follows NIBLAN-BE-ARCH-001 §49.3 pattern
- [ ] Terminology is consistent with parent documents (no renaming "Like" to "Favorite" without explicit synonym acknowledgment in Glossary)
- [ ] Version 0.1.0 is consistent with Master Prompt §12/19/52.1 (Draft below 1.0.0)
```

---

## 49. Definition of Done

```
- [x] All 51 sections present and numbered per Table of Contents
- [x] All requested scope areas (Document Request, 64 items) mapped — mapped to 51 sections
      (some items are collapsed into subsections where architecturally co-located)
- [x] Zero unlabeled speculative content — every non-sourced claim is an explicit Assumption,
      Placeholder, or Unknown, consolidated in Section 50
- [x] Architecture Inheritance Declaration (Section 5.1) explicitly states the Books relationship
- [x] Module Responsibilities Reconciliation (Section 9) covers every item from the
      Document Request and applies the correct classification to each
- [x] Every Mermaid diagram is syntactically valid for its declared type (flowchart, stateDiagram-v2,
      sequenceDiagram, erDiagram, classDiagram, graph)
- [x] Every cross-reference names a specific section number in the cited document
- [x] AC-01 through AC-05 all classified (Minor/Major) and carry a disposition
- [x] 12 ADR Candidates raised with decision statement, tracing to a specific section/OQ
- [x] Future Evolution (Section 44) separates Planned (from §22.7) from Unknown items
- [x] No REST API endpoints defined — all paths labeled as Assumptions or forward-referenced
      to NIBLAN-API-SPEC-001
- [x] No database schema defined — all schema content cited to NIBLAN-DBA-SPEC-001 §22
- [x] Books inheritance is explicit for every section (Identical / Adapted / Articles-Specific label)
- [ ] Approval Matrix (Section 3) sign-offs pending — document cannot advance from Draft
      to Approved until all seven rows are signed. This is the single outstanding item
      blocking advancement to version 1.0.0.
```

---

## 50. Open Questions / Assumptions Log

All Assumptions, Placeholders, Unknowns, and Architecture Conflicts consolidated here, per Master Prompt §7 item 13 and the review requirement that a reader opening only this file can understand every open item without external context.

| # | Type | Statement | Section Reference | Resolution Path |
|---|---|---|---|---|
| OQ-01 | Process Note | No Project State Snapshot supplied; document produced from the seven source files directly | Section 7 | No action needed; document self-contained |
| OQ-02 | Architecture Conflict (AC-01, Minor) | Tier 2 (Frozen) uses flat, unprefixed table names in illustrative contexts; Tier 3 uses schema-qualified names. This document uses Tier 3 names throughout. | Section 7 | Same resolution as NIBLAN-BOOKS-001 OQ-02 (NIBLAN-DBA-SPEC-001 names are canonical) |
| OQ-03 | Architecture Conflict (AC-02, Major) | Document Request lists Highlights, Notes, and Reviews/Ratings; no such tables exist in `articles.*`. Articles has only bookmarks and likes as engagement mechanisms. | Sections 7, 9, 15, 44 | `ADR-CANDIDATE-ARTICLES-04`, `-05` |
| OQ-04 | Architecture Conflict (AC-03, Major) | Document Request lists Reading Progress, Reading History, and Reading Sessions; no `articles.reading_progress` table exists in approved schema | Sections 7, 9, 14, 44 | `ADR-CANDIDATE-ARTICLES-06` |
| OQ-05 | Architecture Conflict (AC-04, Minor) | `svc_articles` role not listed in `NIBLAN-DBA-SPEC-001` §68.1's explicit service-role table | Sections 7, 39.3 | `ADR-CANDIDATE-ARTICLES-01`; `NIBLAN-DBA-SPEC-001` §68.1 revision |
| OQ-06 | Architecture Conflict (AC-05, Minor) | No `article_id` FK on `reading_rooms.rooms`; Reading Rooms structurally linked to Books only | Sections 7, 27 | `ADR-CANDIDATE-ARTICLES-09`; stakeholder decision |
| OQ-07 | Unknown | "Publication" as a named editorial entity has no approved schema representation | Sections 9.1, 44 | `ADR-CANDIDATE-ARTICLES-12`; stakeholder decision |
| OQ-08 | Architecture Conflict (Event Conflict, Major) | `knowledge_score_source_type='article_read'` exists but no `content.article_read` event is in `NIBLAN-BE-ARCH-001` §38.2; Knowledge Score and Achievement integration have no ratified trigger event | Sections 10.5, 25, 26, 44 | `ADR-CANDIDATE-ARTICLES-08`; `NIBLAN-BE-ARCH-001` §38.2 revision |
| OQ-09 | Assumption | `in_review → draft` (return-for-changes) transition asserted as architecturally necessary; `published_at` set exactly once (not reset on republish); both adopted by conservative analogy with Books | Sections 12.1, 12.2 | `ADR-CANDIDATE-ARTICLES-02`; confirm in NIBLAN-DBA-SPEC-001 revision or product decision |
| OQ-10 | Placeholder | Mechanism by which an editor communicates change-requests to an author (when returning an article from `in_review` to `draft`) not specified in any source document | Section 13.1 | Stakeholder/product decision; potentially feeds a Notification template (OQ-15) |
| OQ-11 | Assumption | Article-module method signatures (`ArticleService.Publish()`, repository names, endpoint paths) extrapolated from the established Books-module examples in `NIBLAN-BE-ARCH-001` §16; not given verbatim for Articles in any source document | Sections 13.3, 30.2, 30.4, 34 | `NIBLAN-API-SPEC-001` (forward reference; not yet written) |
| OQ-12 | Unknown | Whether a time-on-page reading session metric is required for articles (for analytics or Knowledge Score-triggering purposes) not determined by any source document | Section 14.3 | Stakeholder/product decision |
| OQ-13 | Assumption | Bookmark creation follows the same optimistic-UI policy as "Like an article/book" (explicitly listed in `NIBLAN-FE-ARCH-001` optimistic-update policy table); bookmark is not in the table explicitly | Section 15.2, 31.4 | Confirm with `NIBLAN-FE-ARCH-001` revision |
| OQ-14 | Unknown | Whether article body text is embedded into `ai.embeddings` for semantic retrieval and AI Companion features not determined by any source document; no `source_type='article'` confirmed in `ai.embeddings` | Section 21 | `NIBLAN-BE-ARCH-001` revision (AI integration section); AI module ADR |
| OQ-15 | Placeholder | `notifications.templates.code` value for Articles-originated notifications not specified in `NIBLAN-DBA-SPEC-001` §28.4 or any other source document | Section 23 | `NIBLAN-DBA-SPEC-001` §28 revision; Notifications module specification |
| OQ-16 | Unknown | Mechanism by which `articles.articles` or `articles.article_tags`/`articles.categories` maps to a `forest.nodes` topic not specified in any source document | Section 24 | Forest/Knowledge Score module specification; stakeholder decision |
| OQ-17 | Unknown | What user action triggers the proposed `content.article_read` Knowledge Score event (scroll-complete, time-on-page, "Mark as Read", or view_count increment) not determined by any source document | Section 25 | `ADR-CANDIDATE-ARTICLES-08`; product decision |
| OQ-18 | Unknown | Structured citations and references not determined by any source-of-truth document | Section 29.3 | `ADR-CANDIDATE-ARTICLES-11` or stakeholder decision |
| OQ-19 | Placeholder | Rich-text format for `articles.articles.body` not specified in `NIBLAN-DBA-SPEC-001` §22.4 beyond "Rich-text/markdown source" | Section 29.4 | `ADR-CANDIDATE-ARTICLES-10` |
| OQ-20 | Assumption | `write:highlights` scope conservatively assumed to cover comments, likes, and bookmarks; no dedicated `write:comments` or `write:bookmarks` scope named in `NIBLAN-BE-ARCH-001` §32.1 | Section 32.3 | `NIBLAN-AUTH-001` §35 scope catalog completion; confirm with `NIBLAN-BE-ARCH-001` §32 |
| OQ-21 | Placeholder | No partitioning threshold specified for `shared.comments` in `NIBLAN-DBA-SPEC-001`; analogous to the books.reading_progress partitioning gap | Section 37 | `NIBLAN-DBA-SPEC-001` §37 revision; capacity planning |
| OQ-22 | Placeholder | Erasure handling for `articles.articles` (own articles on account deletion) and `articles.likes`/`articles.bookmarks` not enumerated explicitly in `NIBLAN-DBA-SPEC-001` §62.2 (only `shared.comments` anonymization is given verbatim) | Section 40 | `NIBLAN-DBA-SPEC-001` §62.2 revision |
| OQ-23 | Unknown | Content-licensing requirements for articles (copyright ownership between platform and author) not addressed in any approved document | Section 41 | Legal/stakeholder decision |
| OQ-24 | Unknown | Version History / Article Revision model not specified in `NIBLAN-DBA-SPEC-001` §22 | Section 9, 44 | `ADR-CANDIDATE-ARTICLES-11` |

---

## 51. Appendix

### A.1 Diagram Inventory

All Mermaid diagrams in this document, cross-referenced to their governing section:

| # | Diagram | Type | Section |
|---|---|---|---|
| 1 | Articles Bounded Context | `flowchart TD` | 8.3 |
| 2 | Articles Domain Model | `classDiagram` | 10.7 |
| 3 | Articles Aggregate Relationships (ERD) | `erDiagram` | 10.8 |
| 4 | Article Lifecycle State Machine | `stateDiagram-v2` | 12.1 |
| 5 | Editorial Workflow (full) | `flowchart TD` | 13.1 |
| 6 | Publishing Flow (sequence) | `sequenceDiagram` | 13.3 |
| 7 | view_count Increment Flow | `flowchart TD` | 14.2 |
| 8 | Bookmark Flow | `flowchart TD` | 15.2 |
| 9 | Comment Lifecycle State Machine | `stateDiagram-v2` | 16.2 |
| 10 | Comment Creation Flow (sequence) | `sequenceDiagram` | 16.4 |
| 11 | Search Integration Flow | `flowchart TD` | 22 |
| 12 | AI Integration Boundary | `flowchart TD` | 21 |
| 13 | Knowledge Forest Integration | `flowchart TD` | 24 |
| 14 | Knowledge Score Integration Flow (sequence) | `sequenceDiagram` | 25 |
| 15 | Reading Rooms Absence Diagram | `erDiagram` | 27 |
| 16 | Two-Level Authorization Flow | `flowchart TD` | 32.2 |
| 17 | Cache Invalidation Flow | `flowchart TD` | 35.2 |

### A.2 Articles-vs-Books Structural Comparison

A consolidated one-page comparison for engineers familiar with `NIBLAN-BOOKS-001` orienting to this document:

| Dimension | Books (`books.*`) | Articles (`articles.*`) |
|---|---|---|
| Author model | M2M: `books.book_authors` join table (multiple authors) | Single FK: `articles.articles.author_account_id` (one author) |
| Body structure | Chapters: `books.chapters` rows | Monolithic: `articles.articles.body text` |
| File formats | `books.book_files` (epub/pdf/audio) | None — no file table |
| Reading position tracking | `books.reading_progress` (CFI/page number per reader) | None — `view_count` only (aggregate) |
| Reading progress Redis buffering | Yes (write-through buffer) | None |
| Annotations | `books.bookmarks` (position), `books.highlights`, `books.notes` | `articles.bookmarks` (whole-article only); no highlights; no notes |
| Social evaluation | `books.reviews` (1–5 star rating + text, one per reader) | `articles.likes` (binary toggle) + `shared.comments` (threaded, unlimited) |
| Taxonomy | `books.categories` (hierarchical) only | `articles.categories` (hierarchical) + `articles.tags` (flat free-form) |
| Reading Rooms FK | `reading_rooms.rooms.book_id` (approved FK) | None — no `article_id` FK on Reading Rooms |
| Ingestion path | File upload → `Book Parser Worker` → chapter extraction | Direct rich-text editing in-platform |
| Reading time | None specified | `articles.articles.reading_time_minutes` (computed, frozen at publish) |
| Status enum | `books_status` (`draft`, `processing`, `published`, …) | `articles_status` (`draft`, `in_review`, `published`, `unpublished`, `archived`) — no `processing` state |
| `knowledge_score_source_type` | `book_progress` | `article_read` |
| JSON-LD schema type | `schema.org/Book` | `schema.org/Article` |

### A.3 Module Ownership Quick Reference

| Table | Purpose | Hard-Delete or Soft-Delete | GDPR on Account Erasure |
|---|---|---|---|
| `articles.articles` | Article catalog (Aggregate Root) | Soft-delete (standard `deleted_at`) | `[PLACEHOLDER — OQ-22]` |
| `articles.categories` | Hierarchical taxonomy | Soft-delete | N/A (non-PII) |
| `articles.tags` | Flat topic labels | Soft-delete | N/A (non-PII) |
| `articles.article_tags` | Tag M2M bridge | Cascade with article | N/A |
| `shared.comments` | Threaded public comments | Soft-delete (`status = 'removed'`) + **body retained, `account_id` anonymized** on erasure | Anonymize (given verbatim, `NIBLAN-DBA-SPEC-001` §62.2) |
| `articles.likes` | Binary per-account like toggle | Hard-delete on unlike | `[PLACEHOLDER — OQ-22]` |
| `articles.bookmarks` | Whole-article bookmarks | Soft-delete-eligible | `[PLACEHOLDER — OQ-22]` |

### A.4 Document Generation Compliance Note

This document was produced under `NIBLAN-PROMPT-MASTER-001` v1.1.0 governance. The Architecture Audit Procedure (Master Prompt §45) was run pre-generation, identifying five conflicts (AC-01 through AC-05). The Source of Truth Hierarchy (Master Prompt §50.2) was applied throughout. The Anti-Hallucination Protocol (Master Prompt §21) is satisfied: no table, column, event, service, endpoint, scope string, or configuration value is asserted that is not present in an approved source document, labeled as an Assumption, or explicitly logged as Unknown/Placeholder.

Books Inheritance Rule: every section carries an explicit `Identical to NIBLAN-BOOKS-001` / `Adapted from NIBLAN-BOOKS-001` / `Articles-Specific` label, and no section from `NIBLAN-BOOKS-001` is duplicated here where a cross-reference was sufficient (Master Prompt §14, §37).

The document remains `Draft` / `0.1.0` with all seven Approval Matrix rows pending, per Master Prompt Section 12 and 52.1. Advancement to `Approved` / `1.0.0` requires all seven sign-offs and resolution of zero Critical-classified open items in the Documentation Validation Pipeline (Master Prompt §51). As of this draft, all five Architecture Conflicts are classified Minor or Major (none Blocking), and all 24 Open Questions have documented resolution paths; no Blocking item prevents continued technical work, though the Major conflicts (OQ-03, OQ-04, OQ-08) represent material scope gaps whose resolution will require schema revisions to `NIBLAN-DBA-SPEC-001`.

---

*End of NIBLAN Articles Module Architecture, v0.1.0, Draft. This document is governed by `NIBLAN-PROMPT-MASTER-001` v1.1.0, inherits all reusable patterns from `NIBLAN-BOOKS-001` v0.1.0, and any change follows Master Prompt §12 versioning discipline and §52 lifecycle management.*
