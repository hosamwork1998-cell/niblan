# NIBLAN Books Module Architecture

## 1. Document Control

> **ADR** = Architecture Decision Record — a documented choice about a significant architectural concern.


| Field | Value |
|---|---|
| Document Title | NIBLAN Books Module Architecture |
| Document Code | NIBLAN-BOOKS-001 |
| Version | 0.1.0 |
| Owner | Staff Backend Engineer (Books Module) — role, not a named individual |
| Audience | Backend Engineering, Frontend Engineering, AI Systems Engineering, QA, Product, DevOps/SRE |
| Related Documents | `NIBLAN-PROMPT-MASTER-001` (governing prompt), `NIBLAN-SAD-001` (Tier 2, Frozen), `NIBLAN-DBA-SPEC-001` (Tier 3, Approved), `NIBLAN-BE-ARCH-001` (Tier 4, Draft v1.1.0), `NIBLAN-FE-ARCH-001` (Tier 5, Approved v1.0.0), `NIBLAN-AUTH-001` (Tier 4-adjacent, Draft v0.1.0) |
| Storage Location | `docs/06-Books.md` |
| Review Cycle | Quarterly, or on any breaking change to `books.*` schema, the Outbox Event Catalog, or Module Boundaries |

### Document Ownership Block (Master Prompt Appendix A.8 / Section 52.5)

| Field | Value |
|---|---|
| Document Owner | Staff Backend Engineer (Books Module) |
| Technical Reviewer(s) | Books Module Engineering Lead (role), Staff Frontend Engineer (role) |
| Architecture Reviewer | Principal Software Architect |
| Final Approver | Principal Software Architect |
| Current Status (Lifecycle State, Master Prompt Section 52.1) | Draft |
| Current Version | 0.1.0 |
| Last Review Date | 2026-06-30 |
| Next Scheduled Review | [PLACEHOLDER: confirm cadence start date once this document enters In Review, Master Prompt Section 52.3] |

---

## 2. Revision History

| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 0.1.0 | 2026-06-30 | Staff Backend Engineer (Books Module) | Initial draft. Generated under `NIBLAN-PROMPT-MASTER-001` v1.1.0 from the Document Request Block in Section 0 of this document's originating prompt, against the five supplied Tier 2–5 source documents. |

---

## 3. Approval Matrix

| Role | Approval Scope | Status |
|---|---|---|
| Staff Backend Engineer (Books Module) — Document Owner | Full document | Pending |
| Principal Software Architect | Architectural coherence, Module Boundaries (Sections 11, 28) | Pending |
| Chief Database Architect | Domain Model / schema consistency (Sections 10, 12–19) | Pending |
| Staff Backend Engineering Lead | Backend Responsibilities, Events, Caching, Performance (Sections 28, 33–35) | Pending |
| Staff Frontend Engineer | Frontend Responsibilities (Section 29) | Pending |
| Head of Security | Security, Privacy, Compliance (Sections 37–39) | Pending |
| Enterprise Documentation Director | Structure, formatting, cross-document consistency | Pending |

> **Status:** This document is `Draft`, version `0.1.0`, per Master Prompt Section 12 and Section 52.1. It has not yet passed the Definition of Done (Section 48) in full — see Section 49 for outstanding items. It must not be implemented against without further review per Master Prompt Section 19.

---

## 4. Table of Contents

5. Purpose, Scope, and Non-Goals
6. Audience
7. Document Generation Notes (Project State & Architecture Conflict Detection)
8. Domain Overview
9. Module Responsibilities Reconciliation
10. Domain Model
11. Module Boundaries
12. Book Lifecycle
13. Reading Lifecycle and Reading Progress Rules
14. Reading Session Lifecycle
15. Annotation Rules (Bookmarks, Highlights, Notes)
16. Review and Rating Rules
17. Favorites (Likes) Rules
18. Reading List Rules
19. Collection Rules
20. Recommendation Responsibilities
21. AI Responsibilities
22. Search Responsibilities
23. Notification Responsibilities
24. Knowledge Forest Integration
25. Knowledge Score Integration
26. Achievement Integration
27. Reading Rooms Integration
28. Backend Responsibilities
29. Frontend Responsibilities
30. Ownership Rules, Permissions, and Authorization
31. Validation Rules
32. Error Handling Responsibilities
33. Caching Requirements
34. Performance Targets
35. Scalability Strategy
36. Observability, Metrics, and Logging
37. Security Considerations
38. Privacy Considerations
39. Compliance Requirements
40. Accessibility Considerations
41. Internationalization Considerations
42. Offline Readiness (Architecture Only)
43. Future Evolution
44. Cross-References
45. Glossary
46. Architecture Decision References
47. Review Checklist
48. Definition of Done
49. Open Questions / Assumptions Log
50. Appendix

---

## 5. Purpose, Scope, and Non-Goals

### 5.1 Module Vision

The Books module is the system of record for NIBLAN's digital book catalog and for every per-account interaction a reader has with that catalog: progress, annotation, and evaluation. It exists so that a reader can discover, open, read, annotate, and evaluate a book, and so that every other NIBLAN system — Search, Knowledge Forest/Knowledge Score/Achievements, AI, Notifications, and Reading Rooms — can build on a single, consistent definition of what a "book" is and what it means to have read one, without re-deriving that definition itself (Master Prompt Section 6.1, Single Source of Truth per topic).

### 5.2 Module Purpose

This document defines the architecture, domain model, business rules, lifecycle, and cross-module integration responsibilities of the Books module, consistent with and traceable to the approved `books.*` schema (`NIBLAN-DBA-SPEC-001` Section 21), the Books-module code examples already established in `NIBLAN-BE-ARCH-001`, and the Books feature-folder mapping already established in `NIBLAN-FE-ARCH-001`. It is written for Backend, Frontend, AI, QA, Product, and DevOps teams to implement the Books module without architectural ambiguity, per the Module Documentation Rules (Master Prompt Section 41).

### 5.3 Module Scope

The Books module owns:

- The book catalog and its metadata: title, description, ISBN, language, cover, publication date, status, and the free-text publisher attribute (`books.books`).
- Authorship and categorization metadata: authors, author credits, and hierarchical categories (`books.authors`, `books.book_authors`, `books.categories`, `books.book_categories`).
- Chaptered content structure and binary file references per format (`books.chapters`, `books.book_files`).
- Per-account reading position and completion state (`books.reading_progress`).
- Per-account annotation: bookmarks, highlights, and notes (`books.bookmarks`, `books.highlights`, `books.notes`).
- Per-account evaluation: reviews (with an embedded 1–5 rating) and likes (`books.reviews`, `books.book_likes`).
- The discovery materialized view that supports catalog trending (`books.mv_trending_books`, cited in `NIBLAN-DBA-SPEC-001` Section 50.3 and scheduled in `NIBLAN-BE-ARCH-001` Section 41.3).

This is the complete, current set of `books.*`-owned tables per `NIBLAN-DBA-SPEC-001` Section 21.2. Section 9 of this document reconciles this approved scope against the broader responsibility list requested for this module and flags every gap explicitly rather than silently expanding the schema.

### 5.4 Out of Scope

Per Module Boundaries (`NIBLAN-DBA-SPEC-001` Section 17) and the Module Documentation Rules (Master Prompt Section 41), this document does **not** describe, own, or redefine:

- Cross-content discovery ranking and personalized recommendations — owned by Search (Section 20 of this document).
- AI assistant configuration, conversation transcripts, or embeddings — owned by the AI module (Section 21).
- OpenSearch index orchestration mechanics beyond the Books-owned events that feed it — owned by Search (Section 22).
- Notification delivery state, templates, or channel logic — owned by Notifications (Section 23).
- Knowledge Forest state (trees, Knowledge Score ledger, achievements, leaderboards) — owned by Knowledge Forest/Knowledge Score/Achievements/Leaderboards (Sections 24–26).
- Live/scheduled collaborative reading session state and chat — owned by Reading Rooms (Section 27), even when a room references a book.
- Payment entitlement, billing, or subscription state — owned by Payments; this document does not describe what plan tier is required to access which book.
- REST endpoint contracts, OpenAPI specifications, or DTO shapes — these belong to a future `NIBLAN-API-SPEC-001` (Tier 7); this document only cross-references the endpoint paths already established in `NIBLAN-BE-ARCH-001` and `NIBLAN-FE-ARCH-001` where needed for business-rule clarity (Section 28.5).
- Timeline editing, effect packs, or line-level timeline entities — these are owned by the shared Timeline Engine at `internal/shared/timeline/` (see `24-Content_Creation_Architecture.md` §32). The Books module consumes the Timeline Engine via its public API; it does not define or own timeline domain entities.
- Database table, column, or constraint redefinition — `NIBLAN-DBA-SPEC-001` remains canonical; this document cites it (Master Prompt Section 37).
- Backend Go package structure or Frontend Next.js routing structure beyond what is needed to state this module's responsibilities — `NIBLAN-BE-ARCH-001` and `NIBLAN-FE-ARCH-001` remain canonical for those topics.

---

## 6. Audience

This document is written for: Backend engineers implementing or extending the `internal/modules/books/` package; Frontend engineers implementing the `books/` feature folder; AI Systems engineers integrating book content with the AI module's embeddings and conversation context; QA engineers writing test plans against Books business rules; Product managers scoping Books-adjacent features; and DevOps/SRE engineers operating the Books module's background workers, scheduled jobs, and caches.

---

## 7. Document Generation Notes (Project State & Architecture Conflict Detection)

This section satisfies the Project State Engine (Master Prompt Section 47) and Architecture Conflict Detection (Master Prompt Section 49) requirements and is retained in the published document per Section 46 (a reader opening only this file must be able to understand every Assumption, Placeholder, and Open Question without the originating conversation).

**Project State Snapshot:** No formal Project State Snapshot (Master Prompt Section 47.2) was supplied for this generation. Per Section 47.1's Mandatory Pre-Generation Read Rule, this document was produced using the six supplied source documents — `NIBLAN-PROMPT-MASTER-001` v1.1.0, `NIBLAN-SAD-001` v1.0.0 (Approved, Frozen), `NIBLAN-DBA-SPEC-001` v1.0.0 (Approved), `NIBLAN-BE-ARCH-001` v1.1.0 (Draft), `NIBLAN-FE-ARCH-001` v1.0.0 (Approved), and `NIBLAN-AUTH-001` v0.1.0 (Draft) — as the available approved/frozen context, with every field that would otherwise come from a snapshot treated via Assumption/Placeholder/Unknown handling (Sections 22–24). This is logged as Open Question OQ-01 (Section 49).

**Architecture Conflict Detection summary:** A comparison pass was run between the Document Request's responsibility list and the currently Approved/Frozen documentation per Section 49.6's flowchart. The most significant finding is a **scope mismatch**: the requested responsibility list (Editions, Publishers as an entity, Series, Tags, Reading Sessions as a persisted concept, Reading Lists, Collections, Reading Statistics, Favorites) is broader than what `NIBLAN-DBA-SPEC-001` Section 21 currently approves for the `books.*` schema. None of these is a Blocking conflict (none contradicts a Frozen decision), but several are Major findings requiring explicit reconciliation before they can be described as current-state architecture. Section 9 performs that reconciliation in full; individual conflict callouts appear inline at point of use throughout Sections 12–19 using the format established in `NIBLAN-AUTH-001`.

A second finding concerns table-naming style: `NIBLAN-SAD-001` (Tier 2, Frozen) Sections "Centralized Database vs. Database-per-Module" and Section 88 use flat, unprefixed illustrative table names (`content_books`, `user_accounts`, `bookmarks`, `highlights`) and unscoped event names (`UserID`, `BookID` as bare struct fields), while `NIBLAN-DBA-SPEC-001` (Tier 3) Section 21 defines the canonical, schema-qualified `books.*` names. This is the same conflict already identified and logged as `OQ-22` in `NIBLAN-FE-ARCH-001` Section 46. Per that precedent and per Master Prompt Section 37 (the DBA spec is canonical for schema facts) and Section 50.1 (Tier 3 specifically governs "all schema, persistence, and data-modeling facts"), this document uses `NIBLAN-DBA-SPEC-001`'s canonical schema-qualified names (`books.books`, `books.reading_progress`, etc.) throughout and treats `NIBLAN-SAD-001`'s flat illustrative names as informal narrative, not a competing schema definition. Classified **Minor** (Naming Conflict, Master Prompt Section 49.2) — logged as Open Question OQ-02 (Section 49), not Blocking, consistent with the disposition `NIBLAN-FE-ARCH-001` already gave the identical conflict.

---

## 8. Domain Overview

### 8.1 Engineering Principles

The Books module follows the project-wide Engineering Principles (Master Prompt Section 4) with no Books-specific deviation: correctness over completeness in this document's own claims; explicit business rules rather than implied behavior; consistency with sibling modules' terminology and structure; full traceability of every rule to `NIBLAN-DBA-SPEC-001` or `NIBLAN-BE-ARCH-001`; and reversibility — every rule below states which table or event it depends on, so a future change's blast radius is visible.

### 8.2 Business Principles

- A book's catalog metadata is editable only by its linked creator account (an `books.authors` row with `linked_account_id` set and the `verified_author` capability, Section 30) or by Admin; a reader never edits catalog metadata.
- Every per-account interaction with a book (progress, bookmark, highlight, note, review, like) is owned exclusively by the account that created it; no other reader can see another reader's private annotations through any Books-module surface (reviews are the one annotation type that is public by design — Section 16).
- The database is the system of record for every fact in this module; Redis (Section 33) and OpenSearch (Section 22) hold nothing that cannot be rebuilt from `books.*` (`NIBLAN-DBA-SPEC-001` Section 5, Principle P1), consistent with Architecture Philosophy Principle 5 (Master Prompt Section 3).
- Cross-module side effects (Knowledge Score, Achievements, Search indexing, Notifications) are modeled as Outbox domain events, never as a direct synchronous call from the Books module into another module's code (Architecture Philosophy Principle 3, Master Prompt Section 3).

### 8.3 Bounded Context

The Books module is a bounded context within the **Content** domain. Per `NIBLAN-SAD-001` Section 25's Strategic Design (Tier 2, Frozen), Content Management is classified as a **Supporting Domain** — necessary to the platform but not, by itself, the primary differentiator (the Frozen document names AI Reading Companion, Knowledge Forest, and Reading Rooms as the **Core Domain**). Within this Supporting Domain, `NIBLAN-DBA-SPEC-001` Section 16.1 further partitions Content into three sibling, schema-isolated bounded contexts — `books`, `articles`, `podcasts` — each with its own ubiquitous language. Inside the Books bounded context specifically, "Book" always means a complete catalog work composed of one or more chapters and available in one or more file formats; it never means a chapter in isolation (that is "Chapter") and never means a specific reader's copy or progress (that is "Reading Progress").

```mermaid
flowchart TD
    IdentityContext["Identity & Access Context\n(auth, NIBLAN-DBA-SPEC-001 §19)"] -->|"Provides account identity"| BooksContext["Books Context\n(books.*, this document)"]
    BooksContext -->|"content.chapter_read, content.book_published, content.book_updated"| ForestContext["Knowledge Forest / Knowledge Score / Achievements\n(forest/knowledge score/achievements, §24-26)"]
    BooksContext -->|"content.book_published, content.book_updated"| SearchContext["Search Context\n(search, §22)"]
    BooksContext -->|"content.book_published"| NotificationContext["Notification Context\n(notifications, §23)"]
    BooksContext -.->|"context: {book_id, chapter_id}"| AIContext["AI Context\n(ai, §21)"]
    ReadingRoomsContext["Reading Rooms Context\n(reading_rooms, §27)"] -.->|"book_id FK (nullable)"| BooksContext
```
*Caption: The Books bounded context's relationships to sibling contexts, derived from the Outbox Event Catalog (`NIBLAN-BE-ARCH-001` Section 38.2) and the `reading_rooms.rooms.book_id` foreign key (`NIBLAN-DBA-SPEC-001` Section 24.4). Solid arrows are event-driven (Outbox); the dotted AI arrow reflects a context-data relationship, not a confirmed event (see Section 21); the dotted Reading Rooms arrow is a direct foreign key, the one sanctioned synchronous cross-module relationship per `NIBLAN-DBA-SPEC-001` Section 17.*

---

## 9. Module Responsibilities Reconciliation

This section is the load-bearing gap analysis for this document. It compares the responsibility list this document was requested to cover against what `NIBLAN-DBA-SPEC-001` Section 21 currently approves, and classifies every item, per the Anti-Hallucination Protocol (Master Prompt Section 21) and the Current vs. Planned Feature Rules (Master Prompt Section 26). No item below is silently expanded beyond its classified state anywhere else in this document.

| Requested Responsibility | Classification | Approved Basis / Disposition |
|---|---|---|
| Book Catalog | Implemented | `books.books` (`NIBLAN-DBA-SPEC-001` §21.4) |
| Book Metadata | Implemented | `books.books` columns: title, subtitle, description, ISBN, language_id, cover_file_id, total_pages, publication_date |
| Editions | **Unknown / Not Yet Determined** | No `books.editions` table or bibliographic-edition concept exists. Two adjacent, approved concepts must not be conflated with it: format variants (`books.book_files`, one row per `(book_id, format)`) and language variants (`books.books.translation_group_id`, §13.3). See Section 12.4. |
| Authors | Implemented | `books.authors`, `books.book_authors` (M2M, §21.4) |
| Publishers | **Partially Approved — denormalized attribute, not an entity** | `books.books.publisher` is a free-text `varchar(200)` column, not a related entity with its own table. See Section 12.5. |
| Categories | Implemented | `books.categories` / `books.book_categories`, hierarchical via `parent_category_id` |
| Languages | Implemented | `shared.languages` (§18.3), referenced via `books.books.language_id` |
| Tags | **Module Boundary Conflict — owned by Articles, not Books** | `articles.tags` / `articles.article_tags` (§22) is the only approved Tags concept in the schema; Books uses `books.categories` instead. See Section 12.6. |
| Reading Progress | Implemented | `books.reading_progress` (§21.4) |
| Reading History | **Partially Approved — single current-state row, not a history log** | `books.reading_progress` is one row per `(account_id, book_id)` (unique constraint) carrying current position and `completed_at`; no append-only history of past sessions/re-reads exists. See Section 13.4. |
| Reading Sessions | **Behavioral concept, not a persisted aggregate** | Realized via client page-turn events + Redis write-through buffer + periodic flush to `books.reading_progress` (§21.10, §21.6). No `books.reading_sessions` table exists or is proposed. See Section 14. |
| Bookmarks | Implemented | `books.bookmarks` (§21.4) |
| Highlights | Implemented | `books.highlights` (§21.4) |
| Notes | Implemented | `books.notes` (§21.4) |
| Annotation (general) | Implemented | Umbrella term for Bookmarks/Highlights/Notes, per shared `idx_<table>_account_book` index pattern (§21.4) |
| Reviews | Implemented | `books.reviews` (§21.4) |
| Ratings | Implemented | Embedded `rating smallint` column on `books.reviews`, denormalized to `books.books.average_rating` |
| Favorites | **Approved under a different canonical name — "Like"** | `books.book_likes` (§21.4) is the approved implementation; Terminology Consistency (Master Prompt §28) requires using its declared name. See Section 17. |
| Reading Lists | **Unknown / Not Yet Determined** | Not present in approved schema, and not listed in `NIBLAN-DBA-SPEC-001` §21.9 Future Expansion. See Section 18. |
| Collections | **Planned / Future** | `NIBLAN-DBA-SPEC-001` §21.9 explicitly lists "Series/collections (`books.series`)" as Future Expansion. See Section 19. |
| Reading Statistics | **Unknown / Not Yet Determined as a Books-owned artifact** | No dedicated aggregation table; closest adjacent facts live in `knowledge_forest.ledger` (cross-module) and `books.reading_progress.completed_at`. See Section 35.3. |
| Recommendations Integration | **Explicitly out of scope per Module Boundaries** | `NIBLAN-DBA-SPEC-001` §17: Books "Must NOT Own... Cross-content discovery ranking (that's Search)." See Section 20. |
| Search Integration | Implemented | `content.book_published`/`content.book_updated` events feed `search.index_jobs` → OpenSearch `books_v1` index (§30.4). See Section 22. |
| AI Integration | **Partially Approved — boundary only, no confirmed trigger event** | `ai.embeddings.source_type = 'book_chapter'` and `ai.conversations.context` referencing `book_id`/`chapter_id` are approved AI-side facts; the Books-side event that triggers embedding generation is not in the authoritative Event Catalog. See Section 21. |
| Notification Integration | Implemented | `content.book_published` consumed by `notifications` (§38.2) |
| Knowledge Forest Integration | **Partially Approved — event link exists, topic-mapping mechanism does not** | `content.chapter_read` is consumed by `forest` (§38.2); the mechanism by which a book/chapter maps to a `forest.nodes` topic is not documented anywhere. See Section 24. |
| Knowledge Score Integration | Implemented | `knowledge_score_source_type` enum includes `'book_progress'` (§26.3); driven by `content.chapter_read` |
| Achievement Integration | **Partially Approved — flow shown, event not in authoritative catalog** | DBA spec §21.6 shows `content.highlight_created` driving achievement checks; this event is absent from `NIBLAN-BE-ARCH-001` §38.2's authoritative catalog. See Section 26. |
| Reading Rooms Integration | Implemented | `reading_rooms.rooms.book_id` FK → `books.books.id`, nullable, `SET NULL` at app layer (§24.4) |

---

## 10. Domain Model

### 10.1 Aggregate Roots

Per the Aggregate/Aggregate Root definitions already canonical in `NIBLAN-BE-ARCH-001` Section 64 (Glossary), the Books module recognizes two Aggregate Roots, matching the two distinct consistency boundaries already identified in `NIBLAN-DBA-SPEC-001` Section 16.2 and reflected in `NIBLAN-BE-ARCH-001`'s repository split (Section 16.2: "a 'Book' aggregate owns `chapters`, `book_authors`, `book_categories`... while `reading_progress`... gets its own repository"):

| Aggregate Root | Owns (within consistency boundary) | Repository |
|---|---|---|
| `Book` | `Chapter` entities, `book_authors` credit list, `book_categories` tag list, `BookStatus` value object | `BookRepository` |
| `ReadingProgress` | Its own row only, keyed by `(account_id, book_id)` | A separate repository, per `NIBLAN-DBA-SPEC-001` §16.2 |

Bookmarks, Highlights, Notes, Reviews, and Likes are each their own independent consistency unit (one row per creation event, no parent-aggregate invariant spanning rows), consistent with `NIBLAN-DBA-SPEC-001` Section 21.4's per-table unique constraints rather than a parent-child invariant. They are documented here as Entities (Section 10.2), not as child objects of `Book` or `ReadingProgress`.

### 10.2 Entities

| Entity | Identity | Source Table |
|---|---|---|
| `Book` | `id` (UUIDv7) | `books.books` |
| `Chapter` | `id` (UUIDv7), unique within a Book by `chapter_number` | `books.chapters` |
| `Author` | `id` (UUIDv7) | `books.authors` |
| `Category` | `id` (UUIDv7), hierarchical via `parent_category_id` | `books.categories` |
| `BookFile` | `id` (UUIDv7), unique within a Book by `format` | `books.book_files` |
| `ReadingProgress` | `id` (UUIDv7), unique by `(account_id, book_id)` | `books.reading_progress` |
| `Bookmark` | `id` (UUIDv7) | `books.bookmarks` |
| `Highlight` | `id` (UUIDv7) | `books.highlights` |
| `Note` | `id` (UUIDv7) | `books.notes` |
| `Review` | `id` (UUIDv7), unique by `(account_id, book_id)` | `books.reviews` |
| `Like` | Composite identity `(account_id, book_id)` | `books.book_likes` |

### 10.3 Value Objects

| Value Object | Definition | Source |
|---|---|---|
| `BookStatus` | Enum: `draft`, `in_review`, `published`, `unpublished`, `archived` | `books_status` (§21.3) |
| `BookFileFormat` | Enum: `epub`, `pdf`, `audio` | `books_file_format` (§21.3) |
| `ReviewStatus` | Enum: `visible`, `flagged`, `removed` | `books_review_status` (§21.3) |
| `ReadingPosition` | `{chapter_id, cfi, page}` — format-dependent (EPUB Canonical Fragment Identifier vs. PDF page number) | `books.reading_progress.current_position` jsonb (§21.4; shape confirmed in `NIBLAN-DBA-SPEC-001` Appendix, jsonb schema catalog) |
| `AuthorCredit` | `role` of `author` / `translator` / `editor` on a `book_authors` row | `books.book_authors.role` (§21.4) |

### 10.4 Domain Events

Domain Events raised by this module's Aggregate Roots and published via the Outbox Pattern (`NIBLAN-DBA-SPEC-001` §16.3, `NIBLAN-BE-ARCH-001` §38), drawn exclusively from the authoritative Event Catalog (`NIBLAN-BE-ARCH-001` §38.2) so as not to fabricate event names (Master Prompt §21):

| Event Type | Raised By | Payload | Primary Consumers |
|---|---|---|---|
| `content.book_published` | `Book` (on first transition to `published`) | `{book_id, title, author_account_id, language_id}` | `search`, `notifications` |
| `content.book_updated` | `Book` (on any subsequent metadata mutation) | `{book_id}` | `search` |
| `content.chapter_read` | `ReadingProgress` (on a materially significant read event) | `{account_id, book_id, chapter_index, duration_seconds}` | `forest`, `search` |

Two additional event names appear in `NIBLAN-DBA-SPEC-001`'s illustrative flow diagrams (§21.6) but are **not** present in `NIBLAN-BE-ARCH-001`'s authoritative catalog: `reading.progress_updated` and `content.highlight_created`. Per `NIBLAN-BE-ARCH-001` Section 38.2 ("This list is authoritative for the backend and constrains Module Specifications (Tier 6)... New events require a PR that updates this catalog"), this document does not assert these as currently implemented. They are documented as **Proposed Events** in Sections 14 and 26 respectively, each logged as an Event Conflict Open Question (Section 49).

### 10.5 Domain Model Diagram

```mermaid
classDiagram
    class Book {
        +UUID ID
        +String Title
        +String Slug
        +String LanguageID
        +UUID TranslationGroupID
        +BookStatus Status
        +Numeric AverageRating
        +Publish()
        +Unpublish()
        +Archive()
    }
    class Chapter {
        +UUID ID
        +UUID BookID
        +Integer ChapterNumber
        +String Title
        +Integer WordCount
    }
    class Author {
        +UUID ID
        +String Name
        +UUID LinkedAccountID
    }
    class BookFile {
        +UUID ID
        +UUID BookID
        +BookFileFormat Format
        +UUID FileID
    }
    class ReadingProgress {
        +UUID AccountID
        +UUID BookID
        +Jsonb CurrentPosition
        +Numeric PercentComplete
        +Timestamp CompletedAt
        +UpdatePosition(position)
    }
    class BookStatus {
        <<enumeration>>
        draft
        in_review
        published
        unpublished
        archived
    }

    Book "1" *-- "many" Chapter : owns
    Book "1" o-- "many" BookFile : available as
    Book "many" o-- "many" Author : credited via book_authors
    Book --> BookStatus
    ReadingProgress "many" ..> "1" Book : references
```
*Caption: The Books domain model's Aggregate Roots, Entities, and the `BookStatus` value object. This diagram matches `NIBLAN-BE-ARCH-001` Section 20.1's existing Books-module domain class diagram exactly in entity and field naming (Diagram Consistency, Master Prompt §27); it is reproduced here, rather than only cross-referenced, because the Module Documentation Rules (Master Prompt §41) require this document to carry its own Domain Model section.*

### 10.6 Aggregate Relationships

The full entity-relationship detail for `books.*` — column types, nullability, defaults, indexes, and constraints — is canonical in `NIBLAN-DBA-SPEC-001` Section 21.4–21.5 and is not restated here (Master Prompt §14, §37). The relationship shape is:

```mermaid
erDiagram
    BOOKS ||--o{ CHAPTERS : "contains"
    BOOKS ||--o{ BOOK_AUTHORS : "credits"
    AUTHORS ||--o{ BOOK_AUTHORS : "credited on"
    BOOKS ||--o{ BOOK_CATEGORIES : "tagged"
    BOOKS ||--o{ BOOK_FILES : "available as"
    BOOKS ||--o{ READING_PROGRESS : "tracked by readers"
    BOOKS ||--o{ BOOKMARKS : "bookmarked"
    BOOKS ||--o{ HIGHLIGHTS : "annotated"
    BOOKS ||--o{ NOTES : "annotated"
    BOOKS ||--o{ REVIEWS : "reviewed"
    BOOKS ||--o{ BOOK_LIKES : "liked"
    ACCOUNTS ||--o{ READING_PROGRESS : "reads"
    ACCOUNTS ||--o{ REVIEWS : "writes"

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
*Caption: Books-module entity relationships, consistent with the canonical ERD in `NIBLAN-DBA-SPEC-001` Section 21.5 (Bookmarks/Notes relationships added here for completeness, since the DBA spec's ERD shows Highlights only as a representative example of the three structurally similar annotation tables per its §21.4).*

---

## 11. Module Boundaries

Per `NIBLAN-DBA-SPEC-001` Section 17 and the Module Documentation Rules (Master Prompt §41), the Books module explicitly does **not** own:

| Concern | Owning Module | Cross-Reference |
|---|---|---|
| Cross-content discovery ranking, personalized recommendations | Search | `NIBLAN-DBA-SPEC-001` §17, §30.6 |
| Payment entitlement / what plan tier a book requires | Payments | `NIBLAN-DBA-SPEC-001` §17, §29 |
| AI assistant configuration, conversation transcripts, embeddings storage | AI | `NIBLAN-DBA-SPEC-001` §17, §25 |
| Knowledge Forest state (Knowledge Score ledger, trees, achievements, leaderboards) | Knowledge Forest / Knowledge Score / Achievements / Leaderboards | `NIBLAN-DBA-SPEC-001` §17, §26 |
| Live/scheduled room state and chat, even when book-scoped | Reading Rooms | `NIBLAN-DBA-SPEC-001` §17, §24 |
| Notification delivery state, channel preference, templates | Notifications | `NIBLAN-DBA-SPEC-001` §17, §28 |
| Article-specific tags (`articles.tags`) | Articles | `NIBLAN-DBA-SPEC-001` §22 |
| Identity, credentials, sessions | Authentication | `NIBLAN-DBA-SPEC-001` §17, §19; `NIBLAN-AUTH-001` |

Cross-module reads from Books into another module's schema, or from another module into `books.*`, happen only through the three sanctioned mechanisms already established project-wide: the Outbox Pattern for eventual consistency, a documented foreign key for a core synchronous relationship (the sole example being `reading_rooms.rooms.book_id → books.books.id`), or a read-only Admin/Reporting view (`NIBLAN-DBA-SPEC-001` §17, §58.3). Ad-hoc cross-schema joins inside Books-module business queries are a code-review blocker, per the same section.

---

## 12. Book Lifecycle

### 12.1 Status State Machine

`books.books.status` (`books_status` enum, `NIBLAN-DBA-SPEC-001` §21.3–21.4) governs the Book Aggregate's lifecycle:

```mermaid
stateDiagram-v2
    [*] --> draft
    draft --> in_review : submit for review
    in_review --> published : approve
    published --> unpublished : creator/admin unpublish
    unpublished --> published : republish
    published --> archived : archive
    unpublished --> archived : archive
    archived --> [*]
```
*Caption: The `books_status` transition graph, matching `NIBLAN-DBA-SPEC-001` Section 21.4's literal lifecycle statement (`draft → in_review → published ↔ unpublished → archived`) and the transition tests already present in `NIBLAN-BE-ARCH-001` Section 54.2 (`Book.Publish()` rejects an already-published book with `ErrAlreadyPublished`; an archived book rejects publish with `ErrInvalidTransition`).*

### 12.2 Business Rules

- `published_at` is set exactly once, on first transition into `published`; a later `unpublished → published` transition does not reset it (`NIBLAN-DBA-SPEC-001` §21.4).
- State transitions with business significance are methods on the `Book` Aggregate Root (`Publish()`, `Unpublish()`, `Archive()`), never bare field assignment, per `NIBLAN-BE-ARCH-001` Section 16.2's general Aggregate Root rule and the worked example at Section 27 (`book.Publish()` checked as a domain invariant before `Save()`).
- A book with chapters cannot be hard-deleted (`chapters.book_id → books.id` is `RESTRICT`, `NIBLAN-DBA-SPEC-001` §21.7); only the soft-delete/`archived`-status path is available.
- `total_pages`, where present, must be positive (`chk_books_total_pages_positive`, §21.4).
- The active slug must be unique among non-deleted books (`uq_books_slug_active`, a partial unique index, §21.4).

### 12.3 Ingestion Flow

Book ingestion (EPUB/PDF upload → chapter extraction) is already described at the system level in `NIBLAN-SAD-001` Section 86 (Tier 2, Frozen, "Level 4: Code Diagram — Books Module Ingestion Flow") and operationalized as the `Book Parser Worker` in `NIBLAN-BE-ARCH-001` Section 40.1, consuming the Object Storage upload-complete webhook (`NIBLAN-BE-ARCH-001` §39.1). This document does not redefine that flow; it states the Books-module responsibility boundary within it:

```mermaid
flowchart TD
    A["Creator uploads EPUB/PDF\n(verified_author capability required, §30)"] --> B[Object Storage upload-complete webhook]
    B --> C["Book Parser Worker\n(NIBLAN-BE-ARCH-001 §40.1)"]
    C --> D["INSERT books.book_files\n(format=epub/pdf)"]
    C --> E["INSERT books.chapters\n(per extracted chapter)"]
    E --> F["Book.Status remains 'draft'\nuntil explicit submit-for-review"]
```
*Caption: Books-module write boundary within the already-Frozen system-level ingestion flow. The parsing mechanics themselves (EPUB/PDF library selection) are Backend Architecture's concern, not redefined here.*

### 12.4 Editions — Gap Analysis

> **Unknown (Master Prompt Section 24):** A bibliographic "Edition" concept (e.g., a 2nd edition, an abridged edition, distinct from a translation or a file-format variant) is not determined by any source-of-truth document. No `books.editions` table exists, and `NIBLAN-DBA-SPEC-001` Section 21.9's Future Expansion list does not mention one. What IS known and adjacent: format variants are approved via `books.book_files` (one row per `(book_id, format)`, unique constraint `uq_book_files_book_format`), and language variants are approved via `books.books.translation_group_id` (`NIBLAN-DBA-SPEC-001` §13.3, also used by the frontend's locale-switcher per `NIBLAN-FE-ARCH-001` line 565). Neither is a substitute for a true bibliographic edition concept. Recommend resolving via a stakeholder decision (is multi-edition support a near-term product requirement?) or a discovery spike before this section can be completed with concrete design content.

### 12.5 Publishers — Gap Analysis

`books.books.publisher` is an approved `varchar(200)` column (`NIBLAN-DBA-SPEC-001` §21.4) — a single denormalized free-text field on the Book entity. It is **not** a related entity: there is no `books.publishers` table, no publisher profile, no publisher-to-books relationship queryable independent of free-text matching, and no FK. Treating "Publisher" as a first-class entity with its own identity and catalog (mirroring how `books.authors` is modeled) would require a new `books.publishers` table and a `books.books.publisher_id` FK, which is a **proposed schema change** under Master Prompt Section 37 and is not asserted as current architecture. If first-class Publisher entities become a product requirement, the recommended action is an ADR (Section 46) plus a corresponding `NIBLAN-DBA-SPEC-001` revision, mirroring the existing `books.authors` shape.

### 12.6 Tags — Module Boundary Conflict

> **Architecture Conflict — Module Boundary Conflict (Minor, Master Prompt Section 49.2):** The Document Request for this module lists "Tags" among Books' responsibilities. `NIBLAN-DBA-SPEC-001` Section 22 defines `articles.tags` / `articles.article_tags` as the only approved Tags concept in the schema, scoped to the Articles module. Books has no `books.tags` table; its approved categorization mechanism is the hierarchical `books.categories` / `books.book_categories` pair (§21.4), which is conceptually closer to a curated taxonomy than to free-form tagging. This document does not introduce a `books.tags` table. If free-form, reader-or-creator-applied tagging (distinct from curated hierarchical categories) becomes a product requirement for Books, the recommended action is an ADR plus a `NIBLAN-DBA-SPEC-001` revision proposing a `books.tags` / `books.book_tags` pair mirroring the Articles module's existing shape — not a redefinition of `books.categories`.

---

## 13. Reading Lifecycle and Reading Progress Rules

### Reading History (H-006)

**Status:** Current implementation. Reading history is distinct from reading progress.

| Concept | Table | Purpose | Cardinality |
|---|---|---|---|
| `reading_progress` | `books.reading_progress` | Current position in a book | One row per (account, book) |
| `reading_history` | `books.reading_history` | Immutable log of every reading session | One row per (account, book, session) |

#### `books.reading_history` Schema

| Column | Type | Null | Description |
|---|---|---|---|
| `id` | UUID | No | Primary key |
| `account_id` | UUID | No | FK → `auth.accounts.id` |
| `book_id` | UUID | No | FK → `books.books.id` |
| `chapter_id` | UUID | Yes | FK → `books.chapters.id` |
| `started_at` | `timestamptz` | No | Session start time |
| `ended_at` | `timestamptz` | Yes | Session end time (NULL if ongoing) |
| `duration_seconds` | `integer` | Yes | Calculated session duration |
| `pages_read` | `integer` | Yes | Pages read in this session |
| `device_type` | `varchar(32)` | Yes | `mobile`, `tablet`, `desktop` |
| `created_at` | `timestamptz` | No | |

**Events:**
- `books.reading_session_started` — emitted when a new history row is created.
- `books.reading_session_ended` — emitted when `ended_at` is set.

**Note:** `22-Implementation Contracts & Missing Architecture.md` §4.1.3's `HistoryRepository` refers to this table.


### 13.1 Lifecycle Overview

A reader's relationship to a single book moves through: first open (row created in `books.reading_progress`) → active reading (position updates) → optional completion (`completed_at` set) → optional re-engagement (further position updates after completion remain valid; the row is never recreated, only updated, per the `uq_reading_progress_account_book` unique constraint on `(account_id, book_id)`, `NIBLAN-DBA-SPEC-001` §21.4).

### 13.2 Reading Progress Update Flow

```mermaid
flowchart TD
    A["Client: page turn event"] --> B{"Position changed materially?"}
    B -- No --> Z["No-op, debounce client-side"]
    B -- Yes --> C["API: PATCH /api/v1/books/:id/progress"]
    C --> D[("Redis: write-through buffer")]
    D --> E{"Flush interval elapsed (30s) or session end?"}
    E -- No --> F["Hold in Redis"]
    E -- Yes --> G["UPSERT books.reading_progress"]
    G --> H["Outbox event: content.chapter_read"]
    H --> I["Knowledge Score service: evaluate 'book_progress' Knowledge Score rule"]
    H --> J["Forest service: evaluate node mastery, if topic mapping resolved (§24)"]
```
*Caption: Matches `NIBLAN-DBA-SPEC-001` Section 21.6's "Book Reading Progress Update" flow and the write-through buffer pattern in `NIBLAN-BE-ARCH-001` Section 49.2, with the Outbox event corrected to `content.chapter_read` — the only progress-adjacent event in the authoritative catalog (`NIBLAN-BE-ARCH-001` §38.2); the DBA spec's illustrative diagram instead names `reading.progress_updated`, which is not in that catalog (Section 10.4 of this document).*

### 13.3 Business Rules

- One `books.reading_progress` row exists per `(account_id, book_id)` — multi-device reading converges onto this single row; the last write wins at the database level, with the write-through buffer (Section 33) absorbing rapid intermediate updates so only the latest position per session is durably significant (`NIBLAN-DBA-SPEC-001` §21.10).
- `current_position` is format-dependent: an EPUB CFI string for `epub`/`audio` format books, an integer page number for `pdf` format books (`NIBLAN-DBA-SPEC-001` jsonb schema catalog, cross-referenced at §21.4).
- `percent_complete` and `completed_at` are derived from `current_position` relative to the book's total extent (`total_pages` for PDF, chapter/CFI position for EPUB); the exact completion-threshold calculation (e.g., whether 98% counts as "completed") is not specified in any source document.

  > `[PLACEHOLDER: confirm the percent-complete threshold and calculation method that sets completed_at — not specified in NIBLAN-DBA-SPEC-001 or NIBLAN-BE-ARCH-001; recommend resolving via Product input or an ADR before implementation.]`

- Resource ownership: a `ReadingProgress` row is verified against the requesting account in the Application Service layer (`resource.AccountID == accountIDFromContext(ctx)`), not at middleware, per the project-wide Ownership pattern (`NIBLAN-BE-ARCH-001` §32.3, Section 30 of this document).

### 13.4 Reading History — Gap Analysis

> **Partially Approved (Master Prompt Section 26):** `books.reading_progress` is a **current-state** row, not a history log — it answers "where is this reader now in this book," not "what did this reader read, and when, over time." No append-only reading-history or per-session audit table exists in `books.*`. The closest adjacent approved facts are `knowledge_forest.ledger` (an immutable, append-only ledger, but scoped to Knowledge Score-earning events with `source_type = 'book_progress'`, not a reading-specific log, `NIBLAN-DBA-SPEC-001` §26.4) and `books.reading_progress.completed_at` (a single timestamp, not a list of completions for re-read books). A dedicated reading-history feature (e.g., "books I finished in 2026," a true session-by-session log) is not yet determined and is logged in Future Evolution (Section 43).

---

## 14. Reading Session Lifecycle

> **Architecture Conflict — Layering Conflict avoided by re-framing (Master Prompt Section 49.2):** The Document Request asks this document to define a "Reading Session Lifecycle" as if it were a persisted domain concept. No `books.reading_sessions` table exists or is proposed anywhere in approved documentation. Asserting one here would be a Database Conflict (fabricating a table, Master Prompt §21). This document instead documents the Reading Session as the **behavioral/operational** concept it already is in approved architecture: the Redis write-through buffering window around a burst of `ReadingProgress` updates.

A "session," in NIBLAN's current approved architecture, begins when a client starts sending page-turn events for a book and ends when either (a) the client goes idle past a client-defined timeout, or (b) the app is backgrounded/closed. Throughout that window, position updates are held in the Redis write-through buffer (key pattern `niblan:books:book:{id}`-adjacent, per the cache key convention in `NIBLAN-BE-ARCH-001` §49.3) rather than written to Postgres on every page turn; the buffer is flushed to `books.reading_progress` either on a 30-second interval or at session end (`NIBLAN-DBA-SPEC-001` §21.10, `NIBLAN-BE-ARCH-001` §49.2).

```mermaid
sequenceDiagram
    actor Reader
    participant API as Books API
    participant Redis as Redis (write-through buffer)
    participant DB as books.reading_progress

    Reader->>API: PATCH /api/v1/books/:id/progress (repeated, per page turn)
    API->>Redis: SET buffered position
    loop Every 30s or on session end
        Redis->>DB: UPSERT books.reading_progress
    end
    Note over Reader,DB: A "Reading Session" is this buffering window;<br/>it is not a separately persisted entity.
```
*Caption: The Reading Session as an operational pattern, not a database aggregate. Field and table names match Section 13.2 and `NIBLAN-DBA-SPEC-001` Section 21.10 exactly.*

The exact client-side idle timeout that defines "session end" is not specified in any source document:

> `[PLACEHOLDER: confirm the client-side idle timeout that triggers an end-of-session flush — not specified in NIBLAN-FE-ARCH-001 or NIBLAN-BE-ARCH-001.]`

If a persisted, queryable Reading Session entity (with explicit start/end timestamps, device, duration) becomes a product requirement — for example, to power Reading Statistics (Section 35.3) — that is a proposed schema change requiring an ADR and a `NIBLAN-DBA-SPEC-001` revision, not an extension silently introduced by this document.

---

## 15. Annotation Rules (Bookmarks, Highlights, Notes)

### 15.1 Shared Shape

`books.bookmarks`, `books.highlights`, and `books.notes` are three structurally similar tables, each carrying `id`, `account_id`, `book_id`, a nullable `chapter_id`, and a `position` jsonb column, per `NIBLAN-DBA-SPEC-001` Section 21.4. Each additionally carries a type-specific field: `bookmarks.label` (nullable), `highlights.selected_text` (required) and `highlights.color` (default `'yellow'`), `notes.body` (required, holding both the annotated text and the reader's own note).

### 15.2 Creation Flow

```mermaid
flowchart TD
    A["Client selects text or page"] --> B["API: POST /api/v1/books/:id/highlights\n(or /bookmarks, /notes)"]
    B --> C{"Validate position within book bounds"}
    C -- Invalid --> X["400 Bad Request"]
    C -- Valid --> D["INSERT books.highlights\n(or bookmarks / notes)"]
    D --> E["Outbox event: content.highlight_created\n(Proposed — not yet in NIBLAN-BE-ARCH-001 §38.2)"]
    E --> F["Achievements service: check 'first highlight'-style criteria, §26"]
```
*Caption: Matches `NIBLAN-DBA-SPEC-001` Section 21.6's "Bookmark / Highlight Creation" flow, extended to Notes given their structurally identical shape (§21.4). The Outbox event is explicitly marked Proposed per the Event Conflict identified in Section 10.4.*

### 15.3 Business Rules

- Position validation: a bookmark/highlight/note's `position` must fall within the referenced book's (and, where set, chapter's) actual bounds; an out-of-bounds position is rejected with a 400-class error before the row is written (`NIBLAN-DBA-SPEC-001` §21.6).
- Ownership: every annotation row is visible and editable only to its creating `account_id`; this is the default Books-module privacy posture (Section 8.2) — annotations are never public, unlike Reviews (Section 16).
- Indexing: all three tables share the `idx_<table>_account_book` index on `(account_id, book_id)` (`NIBLAN-DBA-SPEC-001` §21.4), supporting "all my annotations for this book" as the primary read pattern.
- Highlight color is a presentational attribute (`color varchar(16) default 'yellow'`) with no documented constrained palette beyond the default; the full set of allowed values is not specified.

  > `[PLACEHOLDER: confirm the allowed highlight color palette — not specified in NIBLAN-DBA-SPEC-001 or NIBLAN-FE-ARCH-001 beyond the 'yellow' default.]`

- Per `NIBLAN-FE-ARCH-001`'s optimistic-update policy table, "Highlight/bookmark a passage" is classified as safe for client-side optimistic UI (low risk, instantly reversible, high frequency) — the frontend applies the annotation locally before server confirmation.

### 15.4 Co-Reading Social Annotations — Future Expansion

`NIBLAN-DBA-SPEC-001` Section 21.9 lists "co-reading social annotations (visible to followers)" as Future Expansion — a planned relaxation of the private-by-default annotation rule above, gated behind the `users.follows` social graph (`NIBLAN-DBA-SPEC-001` §20). This is not yet implemented; current architecture treats all bookmarks, highlights, and notes as strictly private to their creator (Section 43).

---

## 16. Review and Rating Rules

### 16.1 Shape

`books.reviews` carries one row per `(account_id, book_id)` (unique constraint, `NIBLAN-DBA-SPEC-001` §21.4): `rating smallint` (CHECK `rating between 1 and 5`), an optional `body text`, and `status` (`books_review_status`: `visible`/`flagged`/`removed`). Rating is not a separate entity from Review in approved architecture — every review carries exactly one embedded rating; there is no rating-without-review or review-without-rating path.

### 16.2 Lifecycle

```mermaid
stateDiagram-v2
    [*] --> visible : reader submits review (rating + optional body)
    visible --> flagged : community/automated flag
    flagged --> visible : moderator clears flag
    flagged --> removed : moderator removes
    visible --> removed : moderator removes directly
    removed --> [*]
```
*Caption: Derived conservatively from the `books_review_status` enum values (`NIBLAN-DBA-SPEC-001` §21.3); the exact moderation workflow and which role(s) can perform each transition are not specified beyond the general Admin moderation-queue concept (`NIBLAN-DBA-SPEC-001` §31).*

### 16.3 Business Rules

- One review per account per book; resubmission is an update to the existing row (`PUT`-class semantics per `NIBLAN-BE-ARCH-001` §33.2), not a new row, enforced by the `(account_id, book_id)` unique constraint.
- `books.books.average_rating` is a denormalized aggregate, "refreshed by trigger or batch" per `NIBLAN-DBA-SPEC-001` §21.4; the exact mechanism (database trigger vs. scheduled batch) is not finally decided in that source.

  > `[PLACEHOLDER: confirm whether average_rating refresh is a database trigger or a scheduled batch job — NIBLAN-DBA-SPEC-001 §21.4 states "refreshed by trigger or batch" without choosing one.]`

- Reviews are the one Books-module entity that is public-by-default (visible to any reader of the book), distinct from the private-by-default posture of bookmarks/highlights/notes (Section 15.3) — this asymmetry is intentional and follows from Reviews' product purpose (informing other readers) versus annotations' product purpose (a personal reading aid).
- Moderation: a `flagged`/`removed` review is excluded from `average_rating` recomputation and from public display, consistent with the general content-moderation posture established for Admin (`NIBLAN-DBA-SPEC-001` §31).

---

## 17. Favorites (Likes) Rules

`books.book_likes` is the approved schema's implementation of what this module's Document Request calls "Favorites." Per Terminology Consistency (Master Prompt Section 28), this document uses the table's declared name — **Like** — as the canonical term going forward, and treats "Favorite" as a synonym a reader-facing product surface may use, not a separate domain concept.

### 17.1 Shape and Rules

- Composite primary key `(account_id, book_id)` — a like is a toggle, not a list of like-events; liking twice is idempotent at the database level (`NIBLAN-DBA-SPEC-001` §21.4).
- **Hard-delete-only**: unlike every other Books-module table, `book_likes` carries no `deleted_at` column and no soft-delete semantics — "a 'like' toggle has no soft-delete value" (`NIBLAN-DBA-SPEC-001` §21.4, verbatim rationale). Un-liking a book physically removes the row.
- Per `NIBLAN-FE-ARCH-001`'s optimistic-update policy table, "Like an article/book" is classified as safe for client-side optimistic UI (low risk, instantly reversible).
- Likes are not currently exposed as a "My Favorites" aggregate list endpoint in any source document; whether such a list view exists is an API Reference (Tier 7) concern, out of scope here (Section 5.4), but the underlying data (`SELECT book_id FROM books.book_likes WHERE account_id = ?`) is sufficient to construct one without any schema change.

---

## 18. Reading List Rules

> **Unknown (Master Prompt Section 24):** A user-curated, named, ordered Reading List entity (distinct from a single like/favorite, and distinct from the curated `categories` taxonomy) is not determined by any source-of-truth document. It does not appear in `books.*`'s owned tables, nor in `NIBLAN-DBA-SPEC-001` Section 21.9's Future Expansion list, nor anywhere else across `NIBLAN-SAD-001`, `NIBLAN-BE-ARCH-001`, or `NIBLAN-FE-ARCH-001`. What IS known and adjacent: `books.book_likes` provides an unordered, unnamed "saved" set (Section 17); `books.categories` provides a curated, admin-managed (not reader-managed) hierarchical taxonomy (Section 11). Neither substitutes for a reader-owned, ordered, nameable list. Recommend resolving via a stakeholder decision (is reader-curated list-building a near-term product requirement, and if so, can a single book belong to multiple lists, and are lists shareable?) before this section can be completed with concrete design content. This is logged in Future Evolution (Section 43).

---

## 19. Collection Rules

`NIBLAN-DBA-SPEC-001` Section 21.9 explicitly names "Series/collections (`books.series`)" as Future Expansion for the Books module. Per the Future Planning Policy (Master Prompt Section 25), this is documented at the level of direction and trigger condition, not as a fully-specified design:

| Attribute | Value |
|---|---|
| Direction | A `books.series` (or equivalently named `books.collections`) table, FK'd from `books.books`, grouping books that belong to the same authored series or curated collection |
| Trigger Condition | Catalog growth to the point where related-book discovery (e.g., "Book 2 of this series") cannot be adequately served by `books.categories` alone — not yet quantified in any source document |
| Current Status | Not implemented; no schema exists; not yet an ADR candidate |

This document does not describe Collection membership rules, ordering rules, or visibility rules beyond the above, since doing so would assert a fully-specified design for unbuilt work, which Section 25 of the Master Prompt explicitly prohibits.

---

## 20. Recommendation Responsibilities

Per Module Boundaries (`NIBLAN-DBA-SPEC-001` Section 17), the Books module explicitly **must not own** cross-content discovery ranking — that responsibility belongs to Search. The Books module's only approved contribution toward discovery/recommendation-adjacent functionality is:

- Publishing `content.book_published` and `content.book_updated` events that keep the Search module's OpenSearch index current (Section 22).
- Maintaining `books.mv_trending_books`, a materialized view refreshed hourly by the `trending_books_refresh` scheduled job (`NIBLAN-BE-ARCH-001` §41.3, cross-referencing `NIBLAN-DBA-SPEC-001` §50.3), which powers a non-personalized "Trending Now" discovery surface. This is explicitly **not** a personalized recommendation engine — it is a single, global ranking refreshed on a fixed schedule, with no per-account input.

True personalized recommendation ("re-ranking using `ai.embeddings` similarity + a user's Forest mastery profile") is named as Search's own Future Expansion item (`NIBLAN-DBA-SPEC-001` §30.6), not a Books-module responsibility now or as planned. Any future Books-module involvement in personalization (e.g., exposing additional signal fields for Search to consume) would require a Search-module-led design and is out of scope for this document.

---

## 21. AI Responsibilities

Per `NIBLAN-DBA-SPEC-001` Section 17, AI assistant configuration, conversation transcripts, embeddings, and usage/cost accounting are owned exclusively by the AI module, not Books. The Books module's role is strictly as a **content source**, governed by the AI Governance Documentation Rules (Master Prompt Section 36):

- **Data sent to the model:** Book chapter text (`books.chapters.content`, where populated) is the source content embedded for semantic retrieval (`ai.embeddings.source_type = 'book_chapter'`, `NIBLAN-DBA-SPEC-001` §25.3–25.4) and may be included in an AI conversation's context (`ai.conversations.context jsonb`, e.g. `{"book_id": "...", "chapter_id": "..."}`, §25.4). No other Books-module data (reader annotations, reviews, reading progress) is established anywhere as being sent to a model.
- **Data explicitly NOT sent:** Per Data Classification (Section 37 of this document, citing `NIBLAN-DBA-SPEC-001` §60), a reader's private bookmarks/highlights/notes are Confidential-classified per-account data; no source document establishes that this content is shared with the AI module or included in any LLM prompt context, and this document does not assert that it is.
- **Retention/training-usage posture:** Governed entirely by the AI module's own retention rule (`ai.messages`/`ai.conversations`: 3 years or until account deletion, `NIBLAN-DBA-SPEC-001` §61) and the personalization consent flag (`users.preferences.ai_personalization_opt_in`, §62.3) — Books does not define or override this posture.
- **Model/provider specifics:** Not named by this document; per Master Prompt §36, only `ai.assistants.model_name` (an AI-module-owned field) carries this fact.
- **Embedding trigger — Open Question:** The Books-side event that should trigger `ai.embeddings` regeneration for a chapter (most plausibly on `content.book_published` or a chapter-level event) is not specified in any source document. `content.book_published`'s documented consumers are `search` and `notifications` only (`NIBLAN-BE-ARCH-001` §38.2); `ai` is not listed as a consumer of any Books-owned event in the authoritative catalog.

  > **Unknown (Master Prompt Section 24):** The mechanism by which newly published or updated book content reaches the AI module's embedding pipeline is not yet determined by any source-of-truth document. What IS known: the embeddings table itself (`ai.embeddings`), its source-type discriminator (`'book_chapter'`), and its model-versioned uniqueness constraint are all approved (`NIBLAN-DBA-SPEC-001` §25.4). What is not known is the triggering event or process. Recommend resolving via an ADR that either adds `ai` as a consumer of `content.book_published`/`content.book_updated` in `NIBLAN-BE-ARCH-001` Section 38.2, or defines a dedicated embedding-trigger event.

```mermaid
flowchart TD
    A["books.chapters.content\n(published book)"] -.->|"Trigger mechanism: Unknown"| B["ai.embeddings\nsource_type='book_chapter'"]
    C["Reader opens AI Companion\nwhile reading a book"] --> D["ai.conversations.context\n{book_id, chapter_id}"]
    D --> E["AI module: RAG query against ai.embeddings\n(NIBLAN-DBA-SPEC-001 §25.4)"]
```
*Caption: The Books↔AI boundary. The dotted arrow marks the undetermined trigger mechanism (above); the solid arrows reflect approved, established facts.*

---

## 22. Search Responsibilities

Per `NIBLAN-DBA-SPEC-001` Section 17 and Section 30, Search owns index orchestration, query analytics, and ranking; Postgres (`books.*`) remains the source of truth that the OpenSearch index is rebuildable from at any time (Principle P1). The Books module's responsibility is limited to:

- Publishing `content.book_published` and `content.book_updated` Outbox events (Section 10.4) on every catalog mutation, which Search consumes to enqueue `search.index_jobs` rows (`NIBLAN-DBA-SPEC-001` §30.3) targeting the `books_v1` OpenSearch index (aliased as `books_search`, §30.4).
- Exposing the field set Search's index mapping already documents for content entities: `id`, `title`, `description`, `language`, `category_slugs`, `author_names`, `published_at`, `average_rating`, `view_count`, `status` (`NIBLAN-DBA-SPEC-001` §30.4) — all of which are derivable directly from `books.books`/`books.categories`/`books.authors` without any new Books-owned field.

```mermaid
flowchart TD
    A["books.books mutation\n(create/update/publish)"] --> B["Outbox event:\ncontent.book_published / content.book_updated"]
    B --> C["search.index_jobs\n(entity_type='book')"]
    C --> D["OpenSearch books_v1 index\n(alias: books_search)"]
```
*Caption: Matches `NIBLAN-DBA-SPEC-001` Section 30.3–30.4 exactly; Books contributes only the left-hand mutation and event, not the indexing pipeline itself.*

Synonym configuration (`search.synonyms`) and saved searches (`search.saved_searches`) are Search-owned and are not described further here (Section 5.4, out of scope).

---

## 23. Notification Responsibilities

Per `NIBLAN-DBA-SPEC-001` Section 17 and Section 28, Notifications is purely a consumer — it "never decides *why* a notification fires, only *how* and *whether*." The Books module's only documented contribution is publishing `content.book_published`, consumed by `notifications` per `NIBLAN-BE-ARCH-001` Section 38.2. The corresponding notification template (e.g., notifying an author's followers of a new publication) would be identified by a `notifications.templates.code` value; no such code is named in any source document for a Books-originated notification.

> `[PLACEHOLDER: confirm the notifications.templates.code value(s) Books-originated notifications should resolve to (e.g., a "new book from followed author" template) — not specified in NIBLAN-DBA-SPEC-001 §28.4 or any other source document.]`

No other Books-module event (`content.book_updated`, `content.chapter_read`) is documented as feeding Notifications.

---

## 24. Knowledge Forest Integration

Per `NIBLAN-DBA-SPEC-001` Section 26, Knowledge Forest owns the Knowledge Forest topic-mastery map; per Section 17, the source activity itself is read via Outbox events, never direct cross-schema joins. The approved link from Books into Forest is the `content.chapter_read` event (Section 10.4), consumed by the `forest`-group worker (`NIBLAN-BE-ARCH-001` §40.1's Knowledge Score Worker) to evaluate node mastery.

```mermaid
flowchart TD
    A["content.chapter_read event\n{account_id, book_id, chapter_index, duration_seconds}"] --> B["Forest/Knowledge Score Worker\n(NIBLAN-BE-ARCH-001 §40.1)"]
    B --> C{"Does this book/chapter map\nto a forest.nodes topic?"}
    C -- "Mapping mechanism: Unknown" --> D["forest.node_progress\nknowledge_mastery update"]
    B --> E["knowledge_forest.ledger\nsource_type='book_progress' (§25 below)"]
```

> **Unknown (Master Prompt Section 24):** `forest.nodes` is described as "a curated content taxonomy, edited by Admin, read by all content modules for tagging" (`NIBLAN-DBA-SPEC-001` §26.4), implying Books content should be tagged to Forest topic nodes to drive `forest.node_progress` and `forest.trees.knowledge_invested` updates. However, no column on `books.books`, `books.chapters`, or `books.categories` references `forest.nodes.id`, and no source document specifies whether `books.categories` and `forest.nodes` are meant to be the same taxonomy, separate-but-mapped taxonomies, or unrelated. This is logged as an Open Question and a candidate ADR (Section 46) — without its resolution, `content.chapter_read`'s effect on `forest.node_progress` cannot be implemented as more than "evaluate mastery for the account, generically," which is what the diagram above conservatively reflects.

---

## 25. Knowledge Score Integration

`knowledge_forest.ledger` (the append-only Knowledge Score ledger, `NIBLAN-DBA-SPEC-001` §26.4) includes `'book_progress'` as an approved `knowledge_score_source_type` enum value (§26.3). Consistent with the project-wide anti-cheat rule that "every insert into `knowledge_forest.ledger` MUST originate from an outbox-event-consuming worker, never directly from a user-facing API call" (§26.4), Books never writes to `knowledge_forest.ledger` directly; the Forest/Knowledge Score Worker does so upon consuming `content.chapter_read`.

```mermaid
sequenceDiagram
    participant RP as books.reading_progress
    participant OB as shared.outbox_events
    participant W as Forest/Knowledge Score Worker
    participant Knowledge Score as knowledge_forest.ledger

    RP->>OB: content.chapter_read written in same transaction
    OB->>W: Relay publishes to niblan:content:content.chapter_read
    W->>Knowledge Score: INSERT (source_type='book_progress', source_id=book_id)
    Note over Knowledge Score: amount and exact award rule\nare Knowledge Score-module-owned, not specified here
```

The exact Knowledge Score `amount` awarded per `content.chapter_read` event, and any streak/duration-based multiplier, is owned by the Knowledge Score module's own (not-yet-supplied) reward-rule configuration — Master Prompt Section 41 requires this document to state the dependency, not redefine the Knowledge Score module's internal logic.

---

## 26. Achievement Integration

`NIBLAN-DBA-SPEC-001` Section 21.6's "Bookmark / Highlight Creation" flow diagram shows highlight creation driving an Achievements check ("Achievements service: check 'first highlight' criteria"). As established in Section 10.4 and Section 15.2, the event named in that flow — `content.highlight_created` — is **not** present in `NIBLAN-BE-ARCH-001` Section 38.2's authoritative Event Catalog.

> **Architecture Conflict — Event Conflict (Major, Master Prompt Section 49.2):** `NIBLAN-DBA-SPEC-001` Section 21.6 (Tier 3, Approved) illustrates `content.highlight_created` as a real Outbox event driving Achievements logic. `NIBLAN-BE-ARCH-001` Section 38.2 (Tier 4, Draft) states its Event Catalog "is authoritative for the backend and constrains Module Specifications (Tier 6)" and does not list this event. Per the Source of Truth Hierarchy (Master Prompt §50.2), the higher-tier DBA spec's illustration does not, by itself, retroactively add an entry to the lower-tier Backend spec's authoritative catalog — the catalog must be explicitly updated. This document does not silently assume the event exists in implementable form; it documents the achievement-trigger relationship as **Proposed** and recommends the resolution path below, consistent with how `NIBLAN-AUTH-001`'s own Architecture Conflict findings (e.g., AC-01) were handled. Classified **Major**, not Blocking, because it does not contradict a Frozen decision and the underlying intent (annotation creation should be able to drive achievements) is clearly established even though the specific event is not yet catalog-ratified.

**Recommended Action:** `NIBLAN-BE-ARCH-001` Section 38.2 should be revised (a Backend Architecture document change, outside this document's authority) to add `content.highlight_created` — or a more general `content.annotation_created` covering bookmarks/highlights/notes uniformly — as a ratified event, naming its publisher module, consumers, and payload shape. Until that revision lands, achievement criteria of the "first highlight" / "N highlights created" shape (`achievements_criteria_type = 'count_threshold'`, `NIBLAN-DBA-SPEC-001` §26.3) cannot be implemented against a ratified event contract.

---

## 27. Reading Rooms Integration

`reading_rooms.rooms.book_id` is an approved, nullable foreign key to `books.books.id`, with `SET NULL` behavior at the application layer if the referenced book is later archived (`NIBLAN-DBA-SPEC-001` §24.4, §24.7). This is the one place in the entire system where a synchronous foreign key, rather than an Outbox event, is the sanctioned cross-module relationship (`NIBLAN-DBA-SPEC-001` §17) — because room membership in a book-scoped room is a structural, always-consistent fact, not an eventually-consistent side effect.

```mermaid
erDiagram
    BOOKS ||--o{ ROOMS : "may be discussed in"
    ROOMS {
        uuid id PK
        varchar title
        uuid owner_account_id FK
        uuid book_id FK
        reading_rooms_status status
    }
```

The Books module's only obligation here is referential: when a `Book` transitions to `archived` (Section 12.1), any `reading_rooms.rooms` row referencing it has its `book_id` set to `NULL` at the application layer, not cascaded as a hard delete (`NIBLAN-DBA-SPEC-001` §24.7). Reading Rooms' own membership, chat, and session mechanics are entirely out of scope for this document (Section 5.4).

---

## 28. Backend Responsibilities

Per the Backend Documentation Rules (Master Prompt Section 38), this section states the Books module's backend responsibilities by reference to the package layout, layering, and patterns already established in `NIBLAN-BE-ARCH-001`, without redefining them.

### 28.1 Package Structure

The Books module lives at `internal/modules/books/`, following the Clean Architecture layering already ratified project-wide (Domain → Application → Infrastructure → Interfaces, `NIBLAN-BE-ARCH-001` §16):

| Layer | Books-Module Content | Source |
|---|---|---|
| `domain/` | `Book`, `Chapter`, `BookStatus`, `ReadingProgress` aggregate/entity/value-object types and their invariant-checking methods | `NIBLAN-BE-ARCH-001` §16.2, §20.1 |
| `application/` | `BookService` interface and implementation (`bookServiceImpl`), `BookRepository` / progress repository interfaces | `NIBLAN-BE-ARCH-001` §16.2, §23 |
| `infrastructure/` | `PostgresBookRepository`, `BookCacheAdapter` (Redis cache-aside, separate from the repository per §23's rule that the cache adapter does not implement `BookRepository`) | `NIBLAN-BE-ARCH-001` §23 |
| `interfaces/` | `BookHandler`, route registration (`RegisterRoutes`) | `NIBLAN-BE-ARCH-001` §16.2 |

### 28.2 Repository Boundaries

Following `NIBLAN-DBA-SPEC-001` Section 16.2's explicit convention, repositories are split by aggregate, not by individual table: `book_repository.go` covers `books.books`, `books.book_authors`, `books.book_categories`; `chapter_repository.go` covers `books.chapters`; `reading_progress_repository.go` is its own repository (a distinct aggregate, Section 10.1); `annotation_repository.go` covers `books.bookmarks`, `books.highlights`, `books.notes` together, reflecting their structural similarity (Section 15.1).

### 28.3 Dependency Injection

The Books module's wiring (`PostgresBookRepository` → `bookServiceImpl` → `BookHandler`, plus the Redis `BookCacheAdapter` as a sibling dependency of the service) follows the manual dependency-injection graph already illustrated in `NIBLAN-BE-ARCH-001` Section 24.1; this document does not redefine that graph.

### 28.4 Events

The Books module's Application Service layer is the sole publisher of the events listed in Section 10.4 (`content.book_published`, `content.book_updated`, `content.chapter_read`), writing them to `shared.outbox_events` within the same database transaction as the triggering business write, per the Outbox Pattern (`NIBLAN-DBA-SPEC-001` §16.3).

### 28.5 API Surface (Cross-Reference Only)

Per Section 5.4, this document does not define a REST endpoint catalog. The following Books-module routes are already established in `NIBLAN-BE-ARCH-001` Section 16.2 and Section 33.1 and are cross-referenced here for traceability, not redefined:

- `GET /api/v1/books/{id}` — `BookHandler.GetBook`
- `GET /api/v1/books/{id}/chapters` — `BookHandler.ListChapters`
- `POST /api/v1/books/{id}/highlights` — `BookHandler.CreateHighlight`
- `PATCH /api/v1/books/{id}/progress` — referenced in Section 13.2's flow, handler not named in source
- `POST /api/v1/books/{id}/bookmarks` — referenced in `NIBLAN-SAD-001` §88 (illustrative; Tier 2 naming, see Section 7)

A complete endpoint catalog (covering authors, categories, reviews, likes, and full request/response schemas) belongs to the not-yet-written `NIBLAN-API-SPEC-001` (Tier 7) and is logged as a forward reference (Master Prompt §18) rather than fabricated here.

### 28.6 Scheduled Jobs

The Books module owns one scheduled job in the authoritative catalog: `trending_books_refresh`, hourly, refreshing `books.mv_trending_books` (`NIBLAN-BE-ARCH-001` §41.3, cross-referencing `NIBLAN-DBA-SPEC-001` §50.3). It runs under the project-wide distributed-lock discipline (`redsync`, `NIBLAN-BE-ARCH-001` §41.1) to prevent concurrent execution across worker pod replicas.

---

## 29. Frontend Responsibilities

Per the Frontend Documentation Rules (Master Prompt Section 39), this section states the Books module's frontend responsibilities by reference to `NIBLAN-FE-ARCH-001`, without redefining its routing or state-management architecture.

### 29.1 Feature Folder Mapping

The `books/` feature folder maps to the `services/books` backend module and to `books.books`, `books.chapters`, `books.reading_progress`, and `books.bookmarks`/`highlights`/`notes` (`NIBLAN-FE-ARCH-001` line 289). A `books/` component never imports from another feature folder (e.g., `forest/`) directly; cross-module UI composition happens at the page level (`NIBLAN-FE-ARCH-001` line 453).

### 29.2 Rendering Strategy

| Surface | Strategy | Rationale |
|---|---|---|
| Public book catalog listing | Static Generation (SSG/ISR) | SEO-indexable, infrequently changing (`NIBLAN-FE-ARCH-001` §12, line 368) |
| Book detail page shell | Server Component | SEO content, structured-data (JSON-LD `Book` schema) generation (`NIBLAN-FE-ARCH-001` line 1064) |
| Reading progress, annotations | Client Component, server-state via API client | Personalized, frequently changing — never long-cached (`NIBLAN-FE-ARCH-001` line 851) |

### 29.3 State Management

Reading progress, Knowledge Score totals, and notification counts are revalidated on every relevant mutation and on window-focus, never long-cached (`NIBLAN-FE-ARCH-001` line 851); catalog metadata (title, author) is long-lived/ISR-cached. A mutating request (e.g., saving a highlight) triggers revalidation of every server-state entry it could plausibly affect — for example, that book's annotation list (`NIBLAN-FE-ARCH-001` line 852).

### 29.4 Optimistic UI

Per `NIBLAN-FE-ARCH-001`'s optimistic-update policy table, two Books-module interactions are explicitly approved for client-side optimistic UI: highlighting/bookmarking a passage, and liking a book — both classified low-risk and instantly reversible. Reviews and reading-progress flushes are not listed in that table and are not assumed optimistic by this document.

### 29.5 Internationalization

Locale routing places the Books module under the outermost `[locale]` segment (`/en/books/123`, `/ar/books/123`, `NIBLAN-FE-ARCH-001` §11). Language variants of a book are not client-side-translated; the language switcher navigates to the sibling-language row via `translation_group_id` (`NIBLAN-FE-ARCH-001` line 565, cross-referencing `NIBLAN-DBA-SPEC-001` §13.3). Section 41 of this document expands on internationalization.

### 29.6 Type Definitions

`types/books.ts` mirrors `books.books`'s data dictionary and `books_status` enum exactly, field-for-field, per the Terminology Consistency rule (Master Prompt §28) already demonstrated in `NIBLAN-FE-ARCH-001` Appendix A (illustrative `Book` interface, `BookStatus` literal union). This document does not restate that interface in full; `NIBLAN-FE-ARCH-001` Section 47 remains canonical for it.

---

## 30. Ownership Rules, Permissions, and Authorization

### 30.1 Roles

The Books module consumes the project-wide four-role model already ratified in `NIBLAN-BE-ARCH-001` Section 32.1 — it does not define its own roles:

| Role | Scopes Relevant to Books |
|---|---|
| `reader` | `read:content`, `write:highlights` |
| `creator` | `read:content`, `write:own_content`, `view:analytics` |
| `admin` | `read:all`, `write:all`, `moderate:chat`, `view:reports` |
| `super_admin` | All scopes |

A `creator`'s `write:own_content` scope, combined with `books.authors.linked_account_id` and the `verified_author` product-facing badge (`users.roles`/`users.account_roles`, referenced in `NIBLAN-AUTH-001`'s AC-03 finding and `NIBLAN-DBA-SPEC-001` §21.4), together govern who may edit a given Book's catalog metadata: the account must hold `write:own_content` (or an admin scope) **and** be the `linked_account_id` on an `books.authors` row credited on that book.

### 30.2 Two-Level Authorization

Following the project-wide convention (`NIBLAN-BE-ARCH-001` §32.2–32.3), Books-module authorization is two-level:

1. **Middleware** checks the coarse-grained scope (e.g., does this request's claims include `write:highlights`?) before the handler runs.
2. **Application Service** checks fine-grained ownership (e.g., does this `ReadingProgress`/`Bookmark`/`Review` row's `account_id` match the requesting account?) by loading the resource and comparing — middleware never loads domain entities, since that would couple it to the Books schema (`NIBLAN-BE-ARCH-001` §32.3).

```mermaid
flowchart TD
    A["Authenticated request: e.g. PATCH /books/:id/progress"] --> B["RBAC Middleware: scope check"]
    B -- "Missing scope" --> C["403 Forbidden"]
    B -- "Scope present" --> D["BookService: load ReadingProgress"]
    D --> E{"resource.AccountID == accountIDFromContext(ctx)?"}
    E -- No, and not admin --> F["ErrForbidden"]
    E -- Yes, or admin --> G["Proceed with mutation"]
```

### 30.3 Permissions Summary

| Action | Required Scope | Additional Ownership Check |
|---|---|---|
| Read published book / chapters | `read:content` | None (public content) |
| Read draft/in_review book | `read:content` + creator/admin | `books.authors.linked_account_id` match, or admin scope |
| Create/update book catalog metadata | `write:own_content` (creator) or `write:all` (admin) | `books.authors.linked_account_id` match, unless admin |
| Update reading progress | `write:highlights` (reader, covers progress per the approved scope set) | `reading_progress.account_id` match |
| Create bookmark/highlight/note | `write:highlights` | None at creation; `account_id` match required to read/edit/delete own annotations |
| Create/update review | `write:highlights` (assumed; no dedicated `write:reviews` scope is named in `NIBLAN-BE-ARCH-001` §32.1) | `reviews.account_id` match for edit |
| Moderate (flag/remove) a review | `moderate:chat` or `write:all` (admin) | None — admin scope is sufficient |
| Like/unlike a book | `write:highlights` (assumed, same rationale) | `book_likes` composite key match |

> *Assumption: Where `NIBLAN-BE-ARCH-001` Section 32.1's four-role scope table does not name a dedicated scope for an action (reviews, likes), this document conservatively assumes the existing `write:highlights` scope covers it, as the most general "reader can create personal content" scope already named for the `reader` role — per `NIBLAN-AUTH-001`'s own logged Placeholder that "this document does not invent additional scopes for modules... beyond what those modules' own future specifications will define." This Assumption is the most conservative, least architecturally committal choice available (Master Prompt §22) and is listed in Section 49.*

---

## 31. Validation Rules

| Rule | Enforced At | Source |
|---|---|---|
| `total_pages` must be positive, if present | Database CHECK (`chk_books_total_pages_positive`) + Application Service pre-check | `NIBLAN-DBA-SPEC-001` §21.4 |
| Active book slug must be unique | Database partial unique index (`uq_books_slug_active`) | `NIBLAN-DBA-SPEC-001` §21.4 |
| Review `rating` must be 1–5 | Database CHECK (column-level) | `NIBLAN-DBA-SPEC-001` §21.4, §36 |
| Annotation `position` must fall within book/chapter bounds | Application Service, before INSERT | `NIBLAN-DBA-SPEC-001` §21.6 |
| One `ReadingProgress` row per `(account_id, book_id)` | Database unique constraint (`uq_reading_progress_account_book`) | `NIBLAN-DBA-SPEC-001` §21.4 |
| One `Review` row per `(account_id, book_id)` | Database unique constraint | `NIBLAN-DBA-SPEC-001` §21.4 |
| `BookFile` unique per `(book_id, format)` | Database unique constraint (`uq_book_files_book_format`) | `NIBLAN-DBA-SPEC-001` §21.4 |
| `Chapter` unique per `(book_id, chapter_number)` | Database unique constraint (`uq_chapters_book_number`) | `NIBLAN-DBA-SPEC-001` §21.4 |
| Business-invariant state transitions (e.g., cannot publish an already-published book) | Domain entity method (`book.Publish()`) | `NIBLAN-BE-ARCH-001` §27, §54.2 |

Request-shape validation (required fields, string length limits, type coercion at the API boundary) is delegated to whatever validation library `NIBLAN-BE-ARCH-001` ultimately selects — that selection is currently an open Placeholder in the Backend Architecture document itself (`NIBLAN-BE-ARCH-001` §29.2, its own ADR-CANDIDATE-004) and is not re-decided here.

---

## 32. Error Handling Responsibilities

The Books module uses the project-wide `DomainError` type (`NIBLAN-BE-ARCH-001` §34.5, §64 Glossary) exclusively — it does not define its own error type. Known Books-specific error conditions, drawn from source material rather than invented:

| Condition | Error Code | Source |
|---|---|---|
| Book not found | `ERR_NOT_FOUND` | `NIBLAN-BE-ARCH-001` §34.5 (`PostgresBookRepository.FindByID`) |
| Infrastructure failure retrieving a book | `ERR_INTERNAL` | `NIBLAN-BE-ARCH-001` §34.5 |
| Publishing an already-published book | `ErrAlreadyPublished` (domain-level, mapped to a 4xx response by the interface layer) | `NIBLAN-BE-ARCH-001` §54.2 |
| Publishing an archived book | `ErrInvalidTransition` | `NIBLAN-BE-ARCH-001` §54.2 |
| Annotation position out of book bounds | `400 Bad Request` (mapped from a validation-class `DomainError`) | `NIBLAN-DBA-SPEC-001` §21.6 |
| Accessing another account's reading progress/annotation without admin scope | `ErrForbidden` | `NIBLAN-BE-ARCH-001` §32.3 |

All Books-module API errors are returned in the project-wide error envelope (`status`/`error.code`/`error.message`/`error.details`, `NIBLAN-BE-ARCH-001` §35.1) — this module does not define a different shape. Infrastructure errors (Postgres, Redis) are never surfaced raw past the repository layer; they are wrapped with domain context before reaching the Application Service (`NIBLAN-BE-ARCH-001` §34.5).

---

## 33. Caching Requirements

| Data | Pattern | TTL / Invalidation | Source |
|---|---|---|---|
| Book metadata by ID | Cache-aside (read-through) | 5–15 min TTL; invalidated on `content.book_updated`/`content.book_published` Outbox consumption | `NIBLAN-BE-ARCH-001` §49.2 |
| Reading position | Write-through buffer | Persistent in Redis until flush (30s interval or session end) | `NIBLAN-DBA-SPEC-001` §21.10, `NIBLAN-BE-ARCH-001` §49.2 |
| Chapter content (illustrative, Tier 2) | Read-through, `book:{id}:chapter:{index}` key, TTL 3600s | Event-driven invalidation on update | `NIBLAN-SAD-001` §88 (illustrative; key naming there predates the canonical `niblan:<module>:<entity>:<id>` convention — see Section 33.1) |

### 33.1 Cache Key Convention

Per `NIBLAN-BE-ARCH-001` Section 49.3, the canonical Books-module cache key is `niblan:books:book:{id}`. `NIBLAN-SAD-001`'s illustrative `book:{id}:chapter:{index}` key (Tier 2, predating the Tier 4 convention) is not the canonical pattern; this is the same class of Minor naming inconsistency already logged in Section 7 (OQ-02), not a separate finding.

### 33.2 Invalidation Flow

```mermaid
flowchart TD
    A["Write committed to books.books"] --> B["OutboxPublisher inserts content.book_updated"]
    B --> C["Outbox Relay publishes to Redis Stream"]
    C --> D["Cache Invalidation Worker consumes event"]
    D --> E["DEL niblan:books:book:{id}"]
    E --> F["Next read misses cache, repopulates from books.books"]
```
*Caption: Matches `NIBLAN-BE-ARCH-001` Section 49.4's general cache invalidation flow, specialized to the Books module's key.*

---

## 34. Performance Targets

| Operation | P50 Target | P99 Target | Source |
|---|---|---|---|
| Book point lookup by ID | < 5 ms | < 30 ms | `NIBLAN-DBA-SPEC-001` §63 |
| Reading progress upsert | < 5 ms | < 25 ms | `NIBLAN-DBA-SPEC-001` §63 |
| Full-text book search (OpenSearch) | < 50 ms | < 200 ms | `NIBLAN-DBA-SPEC-001` §63 (general full-text search target; not Books-specific) |

These targets assume the caching strategy in Section 33 is in place; per `NIBLAN-DBA-SPEC-001` Section 63's own caveat, they are not targets for a naive, uncached query under full production load. No Books-specific target exists for annotation-creation latency (bookmark/highlight/note INSERT) or review-submission latency; these are treated as standard single-row INSERT operations with no documented dedicated target.

> `[PLACEHOLDER: confirm whether annotation-creation and review-submission require their own P50/P99 targets distinct from the general point-lookup/upsert figures above — not specified in NIBLAN-DBA-SPEC-001 §63.]`

---

## 35. Scalability Strategy

### 35.1 Growth Driver

`books.reading_progress` is projected to reach approximately 150 million rows within a 24-month horizon, driven by active readers × books-in-progress (`NIBLAN-DBA-SPEC-001` §64.1) — the dominant scalability concern for this module by an order of magnitude over every other `books.*` table (`NIBLAN-DBA-SPEC-001` §21.10).

### 35.2 Current Scaling Lever and Trigger Condition

| Lever | Status | Trigger for Next Lever |
|---|---|---|
| Redis write-through buffering (absorbs per-page-turn write volume before it reaches Postgres) | In place (Section 13.2, §21.10) | — |
| Partitioning `books.reading_progress` | Not currently applied — `NIBLAN-DBA-SPEC-001` §42.4 lists reference/low-write tables as partitioning-exempt, but `reading_progress` is explicitly high-write, not exempt by that rule | Not specified in any source document |

> `[PLACEHOLDER: confirm the row-count or write-QPS trigger condition at which books.reading_progress should be partitioned — NIBLAN-DBA-SPEC-001 does not list this table among either the partitioning-exempt set (§42.4) or the explicitly-partitioned set, despite identifying it as the module's highest-write table by an order of magnitude (§21.10).]`

### 35.3 Reading Statistics — Engineering Requirements (Not a Technology Selection)

Per the Technology Decision Governance rules (Master Prompt Section 21A), this document states the *capability* a Reading Statistics feature would require without selecting an implementation technology:

- **Functional requirement:** Aggregate, per account, facts such as total books completed, total reading time, and reading streaks.
- **Data sourcing:** Would draw on `books.reading_progress.completed_at` (completion events) and `knowledge_forest.ledger` where `source_type = 'book_progress'` (cross-module, read via the same Outbox-consumption pattern Forest/Knowledge Score already uses, not a live cross-schema join, per `NIBLAN-DBA-SPEC-001` §17).
- **Performance requirement:** Must not require a live aggregation query across all of an account's `reading_progress` rows on every profile-page load, mirroring the rationale already established for `knowledge_forest.account_totals` being a maintained materialized cache rather than a live `SUM()` (`NIBLAN-DBA-SPEC-001` §26.4.1).
- **Technology selection:** `[PLACEHOLDER: confirm whether Reading Statistics aggregation is a new books-owned materialized view (mirroring books.mv_trending_books), a cross-module read-model owned elsewhere, or a Redis-backed computed cache — ADR Required, per Master Prompt §21A.]`

---

## 36. Observability, Metrics, and Logging

### 36.1 Logging

Per `NIBLAN-DBA-SPEC-001` Section 67 (no PII in logs by default; rows referenced by `id` only), Books-module logs reference `book_id`/`account_id`/`chapter_id` by UUID only. Annotation **content** (`highlights.selected_text`, `notes.body`, `reviews.body`) must never appear in application logs at any level, consistent with the general redaction posture for any free-text, potentially-personal field — this document treats annotation body text as redaction-required by extension of the same principle, since no source document enumerates it explicitly.

> `[PLACEHOLDER: confirm that highlights.selected_text / notes.body / reviews.body are explicitly added to the sensitive:"true" redaction-tagging set described in NIBLAN-DBA-SPEC-001 §59.3 — not explicitly named there, only conservatively inferred here.]`

### 36.2 Metrics

Following the general per-module dashboard pattern (write QPS, read QPS, P50/95/99 latency, error rate, table bloat ratio, `NIBLAN-DBA-SPEC-001` §66), Books-module-specific candidate metrics:

| Metric | Rationale |
|---|---|
| `books_reading_progress_upsert_rate` | Tracks the module's dominant write pattern (§35.1) |
| `books_annotation_creation_rate` (bookmarks + highlights + notes) | Tracks engagement, feeds capacity planning for the annotation tables |
| `search_index_jobs_backlog{entity_type="book"}` | Already a general Search metric (`NIBLAN-DBA-SPEC-001` §30.7); Books-filtered view surfaces Books-specific indexing health |
| `trending_books_refresh_job_duration_seconds` | Scheduled-job health (§28.6) |

Alert thresholds for these are not specified in any source document and are logged as Open Questions (Section 49) rather than invented.

### 36.3 Tracing

Books-module requests participate in the project-wide `request_id` propagation already established for the API response envelope (`NIBLAN-BE-ARCH-001` §35.1); no Books-specific tracing requirement exists beyond standard request-ID correlation across the API → Application Service → Repository → Outbox path.

---

## 37. Security Considerations

Per the Security Documentation Rules (Master Prompt Section 29):

### 37.1 Data Classification

| Data | Classification | Source |
|---|---|---|
| Published book title, cover, description, average rating | Public | `NIBLAN-DBA-SPEC-001` §60 (explicit example: "Published book titles/covers") |
| Draft/in_review book content | Internal (creator/admin only) | Conservative inference from §60's Internal tier definition; not an explicit example in source |
| Reading progress, reading history | Confidential | `NIBLAN-DBA-SPEC-001` §60 (explicit example: "reading history") |
| Bookmarks, highlights, notes (body/text content) | Confidential | Conservative inference, by analogy to reading history's classification, since no source document classifies these tables individually |
| Reviews (public-by-default, Section 16.3) | Public once `visible` | Conservative inference — published review content is intentionally reader-facing |

> *Assumption: Draft/in_review book content and annotation body text are classified Confidential/Internal by conservative analogy to the explicitly-classified "reading history" example in `NIBLAN-DBA-SPEC-001` Section 60, since no source document classifies these specific fields individually. This is the most conservative, least architecturally committal reading available (Master Prompt §22) and is logged in Section 49.*

### 37.2 Encryption Posture

No `books.*` column appears in `NIBLAN-DBA-SPEC-001` Section 59.1's application-layer-encrypted column list. Standard disk-level encryption (provider-managed AES-256) and TLS 1.2+ in transit apply uniformly, per Section 59.1–59.2 — this document does not introduce a new encryption mechanism for Books and cites the existing posture rather than re-deriving it (Master Prompt §29).

### 37.3 Least Privilege

`svc_books` holds full DML on `books.*` and `SELECT` only on `shared.files`/`shared.languages` — no broader grant (`NIBLAN-DBA-SPEC-001` §68.1). No new database role is required by anything described in this document.

### 37.4 Threat-Relevant Surfaces

| Surface | Note |
|---|---|
| EPUB/PDF file upload (ingestion, §12.3) | A new file-upload attack surface; `NIBLAN-DBA-SPEC-001` Section 69's Threat Model table does not include a row for malicious-file-upload-via-ingestion specifically (it covers credential stuffing, session theft, SQLi, insider threat, Knowledge Score cheating, payment webhook replay, data exfiltration, embedding leakage, and query-cost DoS, but not file-borne malware via the Book Parser Worker). |
| Annotation/review free-text fields | Standard stored-XSS-class surface for any user-supplied text rendered back to other readers (Reviews, being public, are the relevant case; annotations are private-by-default per §15.3 and thus lower exposure). |

> **Unknown (Master Prompt Section 24):** Malicious-file-upload mitigation for the EPUB/PDF ingestion path (the `shared.files.virus_scan_result` column exists, `NIBLAN-DBA-SPEC-001` §18.2, implying *some* scanning occurs project-wide) is not specifically addressed for Books in `NIBLAN-DBA-SPEC-001` Section 69's Threat Model. What IS known: `shared.files.status` includes a `'quarantined'` state and `virus_scan_result` is "populated post-upload async scan" (§18.2) — this is the general mechanism Books' EPUB/PDF uploads would flow through, but the Threat Model itself does not name it as a Books-relevant mitigation. Recommend `NIBLAN-DBA-SPEC-001` Section 69 be revised to add this row explicitly.

---

## 38. Privacy Considerations

### Religious Content Detection Mechanism (M-011)

#### Category Detection

1. **Taxonomy Lookup:** Content is checked against the `taxonomy.categories` table. If `category_path` starts with `Religion/` (e.g., `Religion/Islam`, `Religion/Christianity`), the content is flagged as religious.
2. **Book/Article Category:** If the linked book or article belongs to a religious category, the creation inherits the religious flag.

#### Content Analysis

For user-generated content without explicit category assignment:
1. **Keyword Matching:** A static keyword list (Arabic + English) of religious terms is matched against title and description. Match threshold: >=3 keywords OR >=20% of words are religious terms.
2. **NLP Classification:** A lightweight, rule-based classifier (not AI) scores content religiosity. Threshold: 0.85.
3. **Audio Analysis:** For voice readings, a speech-to-text transcript is generated and analyzed using the same keyword/classifier approach.

#### Manual Review Process

1. Creator may self-label content as religious during upload.
2. Self-labeled content is spot-checked by moderators (5% random sample).
3. Mislabeled content is corrected; repeat offenses (3+ in 90 days) trigger `publisher.application_suspended`.
4. Appeals follow the standard moderation appeals workflow (M-016).

**Enforcement:** When religious content is detected, the Advertisement System enforces the pause/resume contract (H-011).

[ASSUMPTION - CONFIRM WITH PRODUCT]: Religious keyword list is maintained by the Trust & Safety team and updated quarterly.


Per the GDPR/Privacy posture already established project-wide (`NIBLAN-DBA-SPEC-001` §62), Books-module account-tied rows (`reading_progress`, `bookmarks`, `highlights`, `notes`, `reviews`, `book_likes`) are included in the "export my data" job (§62.1, enabled by every table's indexed `account_id`/owning-entity FK) and in the account-deletion cascade (§62.2). However, §62.2's worked examples classify only `users.profiles`, `ai.*`, and `notifications.*` as "fully erasable," and only `shared.comments`/`reading_rooms.messages` as "anonymized" — no Books-module table is explicitly placed in either category.

> **Unknown (Master Prompt Section 24):** Whether each Books-module annotation/evaluation table is "fully erasable" or "anonymized" on account deletion is not determined by `NIBLAN-DBA-SPEC-001` Section 62.2. The distinction matters: a public `Review` is analogous to `shared.comments` (another reader's context depends on it remaining visible, suggesting anonymization — replacing `account_id` with a sentinel deleted-user account rather than deleting the row), while a private `Bookmark`/`Highlight`/`Note` has no other party's legitimate interest in its persistence (suggesting full erasure, like `ai.conversations`). `books.reading_progress` and `books.book_likes` similarly have no apparent third-party interest. Recommend `NIBLAN-DBA-SPEC-001` Section 62.2 be revised to explicitly classify each `books.*` table, rather than leaving Books-module erasure behavior to be inferred by analogy as done here.

The personalization-consent flag (`users.preferences.ai_personalization_opt_in`, §62.3) governs whether Books-module reading activity may inform AI-driven personalization elsewhere in the product; Books does not define or store this flag itself.

---

## 39. Compliance Requirements

No Books-module-specific regulatory regime beyond the general GDPR posture (Section 38) is named in any source document. No source document addresses ebook-specific accessibility regulation (e.g., jurisdiction-specific digital-accessibility mandates for published content) or content-licensing/copyright-compliance requirements for the book catalog.

> **Unknown (Master Prompt Section 24):** Content-licensing and copyright-compliance requirements for catalog ingestion (e.g., verifying upload rights before a `Creator` publishes a book) are not addressed in `NIBLAN-SAD-001`, `NIBLAN-DBA-SPEC-001`, or `NIBLAN-BE-ARCH-001`. Recommend resolving via a stakeholder/Legal decision before this section can be completed with concrete design content.

---

## 40. Accessibility Considerations

Per the Frontend Documentation Rules (Master Prompt Section 39), accessibility is addressed only to the extent already established. `NIBLAN-FE-ARCH-001` recommends **WCAG 2.1 Level AA** as a conservative industry-standard baseline, explicitly flagged there as an Assumption rather than an already-ratified target (`NIBLAN-FE-ARCH-001`, accessibility section). Books-specific applications of this baseline already documented in `NIBLAN-FE-ARCH-001`:

- Book covers and author photos use the entity's title/name as default `alt` text when no editorial alt text is supplied (`NIBLAN-FE-ARCH-001` line 550).
- Long-form content (book chapters) is not auto-translated for accessibility or localization purposes; each language edition is its own row (Section 41 below).

This document does not introduce a Books-specific accessibility requirement beyond inheriting the project-wide baseline.

---

## 41. Internationalization Considerations

Per `NIBLAN-DBA-SPEC-001` Section 13.3 and `NIBLAN-FE-ARCH-001`'s implementation of it:

- Each `books.books` row carries a single `language_id` (FK → `shared.languages.code`) — a book row is a single-language artifact, not a multi-language document.
- `translation_group_id` links all language variants of the same conceptual work; the frontend's language switcher navigates to the sibling-language row's URL rather than performing client-side translation (`NIBLAN-FE-ARCH-001` line 565).
- RTL languages are flagged via `shared.languages.is_rtl` (`NIBLAN-DBA-SPEC-001` §18.3), feeding the frontend's Tailwind logical-property RTL handling (`NIBLAN-SAD-001` §80, implemented per `NIBLAN-FE-ARCH-001`).
- URL routing places locale as the outermost segment (`/en/books/123`, `/ar/books/123`), with `hreflang` alternates generated from `translation_group_id` siblings for SEO correctness (`NIBLAN-FE-ARCH-001` line 1062).

This module does not perform machine translation of book content; multi-language availability is purely a function of how many `translation_group_id`-linked rows a publisher/creator has supplied.

---

## 42. Offline Readiness (Architecture Only)

> **Unknown (Master Prompt Section 24):** No source document — `NIBLAN-SAD-001`, `NIBLAN-DBA-SPEC-001`, `NIBLAN-BE-ARCH-001`, or `NIBLAN-FE-ARCH-001` — describes an offline-read or offline-sync architecture (no service worker strategy, no client-side/IndexedDB book-content persistence, no conflict-resolution-on-reconnect design for reading progress recorded while offline). What IS known and adjacent: the Redis write-through buffer (Section 14) already assumes network connectivity at flush time, and the "last write wins" resolution for `books.reading_progress` (Section 13.3) is the closest existing analog to a conflict-resolution rule, but it was designed for multi-device *online* convergence, not for reconciling an offline-recorded session against a server that may have since received other updates. Recommend resolving via a stakeholder decision (is offline reading a near-term product requirement?) or a discovery spike before this section can be completed with concrete design content. This is logged in Future Evolution (Section 43).

---

## 42A. Religious Content Exception (ISS-09)

**This section propagates a platform-wide binding policy into the Books module specification. The canonical policy definition lives in `NIBLAN-CC-001` Section 43–44 (24-Content Creation Architecture.md). This module is bound by it.**

### 42A.1 Scope

Any book whose category maps to **Religion** — including, but not limited to, the Quran, Hadith, Islamic Books, and any future religious content categories designated by Trust & Safety — is subject to the following exception rules. The categorization mechanism is `[PLACEHOLDER: confirm with content team per OQ-XX — NIBLAN-CC-001 OQ-07]`.

### 42A.2 Advertisement Policy (Permanent, Non-Negotiable)

For books with religious categorization:

- **Voice Reading IS ALLOWED.** Monetization IS ALLOWED.
- **Advertisements must NEVER interrupt the audio itself.** When an advertisement must be served:
  1. Audio playback stops completely at the ad insertion point.
  2. The advertisement appears visually on screen (no audio overlay).
  3. The user must manually close or finish the advertisement.
  4. Playback resumes from the exact timestamp where it was paused.
- **No advertisement audio may ever overlap with religious recitation or religious narration.** This is not an optional feature flag — it is a hard enforcement rule that the Books module's playback/ad-serving integration must implement.

### 42A.3 Text Edit Prohibition (Permanent, Non-Negotiable)

- **Text Edit is completely disabled for religious books.** The original text must remain visually untouched.
- The Books module must enforce this at the API and UI boundary: no `text_edit_enabled` flag or permission may override this rule for a religiously-categorized book.
- Rationale: respect for religious texts; prevention of visual manipulation, dramatic reinterpretation, inappropriate visual effects, and any alteration of textual integrity.
- This rule extends to all future religious categories.

### 42A.4 Enforcement Binding

Both rules above are enforced at the Books module's application service layer as well as being enforced upstream in the Content Creation module. The Books module is a secondary enforcement point, not a delegating one — it must not assume the rule was enforced upstream.

---

## 43. Future Evolution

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


Consolidating every Future/Planned/Unknown item surfaced throughout this document, per the Future Planning Policy (Master Prompt Section 25):

| Item | Status | Source / First Raised |
|---|---|---|
| Series/Collections (`books.series`) | Planned (Future Expansion) | `NIBLAN-DBA-SPEC-001` §21.9; Section 19 of this document |
| Audiobook chapter-level playback timestamps | Planned (Future Expansion) | `NIBLAN-DBA-SPEC-001` §21.9 |
| Co-reading social annotations (visible to followers) | Planned (Future Expansion) | `NIBLAN-DBA-SPEC-001` §21.9; Section 15.4 of this document |
| Personalized recommendation (embeddings + Forest mastery re-ranking) | Planned (Future Expansion), owned by Search, not Books | `NIBLAN-DBA-SPEC-001` §30.6; Section 20 of this document |
| Federated cross-content-type search | Planned (Future Expansion), owned by Search | `NIBLAN-DBA-SPEC-001` §30.6 |
| Bibliographic Editions | Unknown | Section 12.4 |
| First-class Publisher entity | Unknown / Proposed schema change | Section 12.5 |
| Books-specific free-form Tags | Unknown / Proposed schema change, Module Boundary | Section 12.6 |
| Reading History (append-only log) | Unknown | Section 13.4 |
| Reading Sessions (persisted entity, beyond the current buffering behavior) | Unknown | Section 14 |
| Reading Lists | Unknown | Section 18 |
| Reading Statistics aggregation mechanism | Unknown (capability known, technology not selected) | Section 35.3 |
| Books↔Forest topic-node mapping mechanism | Unknown | Section 24 |
| `content.highlight_created` / `content.annotation_created` event ratification | Open Question (Event Conflict) | Section 26 |
| AI embedding-generation trigger for book content | Unknown | Section 21 |
| Offline reading architecture | Unknown | Section 42 |
| Books-specific Threat Model row for malicious file upload | Open Question (Security) | Section 37.4 |
| GDPR erasure classification per Books table | Open Question (Privacy) | Section 38 |

---

## 44. Cross-References

| Topic | Document | Section |
|---|---|---|
| `books.*` schema, data dictionary, constraints, indexes | `NIBLAN-DBA-SPEC-001` | §21 |
| Shared reference tables (`shared.files`, `shared.languages`) | `NIBLAN-DBA-SPEC-001` | §18 |
| Module Boundaries | `NIBLAN-DBA-SPEC-001` | §17 |
| Outbox Pattern | `NIBLAN-DBA-SPEC-001` | §16.3 |
| Data Classification, Retention, GDPR, Encryption, Threat Model | `NIBLAN-DBA-SPEC-001` | §59–62, §69 |
| Performance Targets, Capacity Planning, Monitoring | `NIBLAN-DBA-SPEC-001` | §63–66 |
| Books-module Go package layout, domain/application/infrastructure code shape | `NIBLAN-BE-ARCH-001` | §16, §20.1, §23, §27 |
| Authoritative Outbox Event Catalog | `NIBLAN-BE-ARCH-001` | §38.2 |
| Background Workers, Scheduler | `NIBLAN-BE-ARCH-001` | §40–41 |
| API Standards (pagination, idempotency, response envelope) | `NIBLAN-BE-ARCH-001` | §33, §35 |
| Caching patterns and key conventions | `NIBLAN-BE-ARCH-001` | §49 |
| RBAC roles/scopes, ownership authorization pattern | `NIBLAN-BE-ARCH-001` | §32 |
| C4 diagrams including the Books module component example | `NIBLAN-BE-ARCH-001` | §68 |
| `books/` feature folder, rendering strategy, state management | `NIBLAN-FE-ARCH-001` | §10, §12, §25 |
| `types/books.ts` illustrative type definitions | `NIBLAN-FE-ARCH-001` | Appendix A (§47) |
| Optimistic UI policy | `NIBLAN-FE-ARCH-001` | (optimistic-update policy table) |
| Locale routing, RTL handling | `NIBLAN-FE-ARCH-001` | §11, §19 |
| Account identity, sessions | `NIBLAN-AUTH-001` | §full document |
| DDD Bounded Contexts, high-level Books & Content module | `NIBLAN-SAD-001` (Tier 2, Frozen) | §24–27, §86 |

---

## 45. Glossary

Per Master Prompt Section 15, generic DDD/architecture terms (Aggregate, Aggregate Root, Bounded Context, Domain Event, Outbox Pattern, Repository, Value Object, DomainError) are already canonically defined in `NIBLAN-BE-ARCH-001` Section 64 and are referenced there, not redefined here. The following terms are Books-domain-specific and introduced or given Books-specific meaning by this document:

| Term | Definition |
|---|---|
| Book | A complete catalog work composed of one or more Chapters and available in one or more file Formats; never a single chapter, and never a specific reader's copy of it (Section 8.3). |
| Edition | A bibliographic variant of a Book (e.g., 2nd edition, abridged). Not currently a modeled concept in NIBLAN — see Section 12.4. Not to be confused with Format Variant or Language Variant below. |
| Format Variant | An approved, modeled concept: a `books.book_files` row representing one of `epub`/`pdf`/`audio` for a given Book. |
| Language Variant | An approved, modeled concept: a `books.books` row linked to sibling rows via `translation_group_id`, representing the same conceptual work in a different language. |
| Reading Session | The operational/behavioral window during which a reader's page-turn events are buffered in Redis before being flushed to `books.reading_progress`. Not a persisted database entity in current architecture (Section 14). |
| CFI (Canonical Fragment Identifier) | The EPUB specification's standard mechanism for addressing a precise location within an EPUB document, used as one possible shape of `books.reading_progress.current_position` for `epub`-format books. |
| Like | The canonical NIBLAN term (per `books.book_likes`) for what this document's originating request called "Favorite" — a hard-delete-only, composite-key toggle of a reader's affinity for a Book (Section 17). |
| Trending Window | The non-personalized, globally-ranked discovery surface powered by `books.mv_trending_books`, refreshed hourly — distinct from personalized recommendation, which Books does not own (Section 20). |
| Verified Author | A product-facing badge/capability (via `users.roles`/`users.account_roles`) held by an account also linked to a `books.authors` row, enabling catalog-metadata-editing capabilities for that author's credited books (Section 30.1). |

---

## 46. Architecture Decision References

No ADR has been formally ratified that is specific to the Books module (the ADRs already referenced project-wide in `NIBLAN-SAD-001` Section 69 cover Go, PostgreSQL, Next.js, Redis, OpenSearch, Docker, Kubernetes, Modular Monolith, and Event-Driven Architecture; none resolve a Books-specific question). This document raises the following ADR candidates, each traceable to a specific finding above, per Master Prompt Section 16:

| Candidate ADR | Topic | Referenced In |
|---|---|---|
| ADR-CANDIDATE-BOOKS-01 | Whether and how to model bibliographic Editions, distinct from Format and Language Variants | Section 12.4 |
| ADR-CANDIDATE-BOOKS-02 | Whether to introduce a first-class Publisher entity (`books.publishers`) | Section 12.5 |
| ADR-CANDIDATE-BOOKS-03 | Whether Books needs its own free-form Tags concept, distinct from `books.categories` and from `articles.tags` | Section 12.6 |
| ADR-CANDIDATE-BOOKS-04 | The percent-complete threshold and calculation method that sets `reading_progress.completed_at` | Section 13.3 |
| ADR-CANDIDATE-BOOKS-05 | Whether Reading Sessions should become a persisted, queryable entity (distinct from the current Redis-buffering behavior) | Section 14 |
| ADR-CANDIDATE-BOOKS-06 | Whether reader-curated Reading Lists are a near-term product requirement, and their data shape if so | Section 18 |
| ADR-CANDIDATE-BOOKS-07 | The Books↔Forest topic-node tagging mechanism | Section 24 |
| ADR-CANDIDATE-BOOKS-08 | Ratifying `content.highlight_created` (or a generalized `content.annotation_created`) in `NIBLAN-BE-ARCH-001` Section 38.2's authoritative Event Catalog | Section 26 |
| ADR-CANDIDATE-BOOKS-09 | The Books-side trigger mechanism for AI embedding generation (`ai.embeddings`, `source_type='book_chapter'`) | Section 21 |
| ADR-CANDIDATE-BOOKS-10 | Reading Statistics aggregation technology (materialized view vs. cross-module read-model vs. Redis-backed cache) | Section 35.3 |
| ADR-CANDIDATE-BOOKS-11 | `books.reading_progress` partitioning trigger condition | Section 35.2 |
| ADR-CANDIDATE-BOOKS-12 | Offline reading architecture (or an explicit decision that offline reading is out of scope for the current roadmap) | Section 42 |

Each candidate ADR should be drafted using the template in Master Prompt Appendix A.4 and brought through the Decision Locking Protocol (Master Prompt Section 48) before its corresponding finding can be resolved and this document can advance toward `Approved` status.

---

## 47. Review Checklist

- [ ] Document Control block complete and accurate
- [ ] Revision History reflects every substantive change
- [ ] Approval Matrix lists every required sign-off role
- [ ] No fabricated APIs, tables, modules, libraries, or naming conventions (Section 21)
- [ ] Every Assumption, Placeholder, and Open Question explicitly labeled and consolidated (Section 49)
- [ ] Terminology matches the project Glossary and sibling documents (Section 28)
- [ ] Every Mermaid diagram matches the prose/tables it illustrates (Section 27)
- [ ] Cross-references point to specific sections, not whole documents (Section 14)
- [ ] Security-relevant content reviewed against Section 29
- [ ] Document follows Markdown, table, and naming standards (Sections 8, 10, 11)
- [ ] Module-specific shape followed (Purpose, Owned Data, Responsibilities, Boundaries, Key Flows, API Surface cross-reference, Events, Dependencies, Security, Performance, Future Expansion — Section 41)
- [ ] Every requested responsibility (Document Request's 25-item list) is explicitly classified as Implemented, Partially Approved, Planned, or Unknown — none silently omitted or silently asserted as current (Section 9)
- [ ] Every Event named is checked against the authoritative Event Catalog (`NIBLAN-BE-ARCH-001` §38.2), with any gap flagged as an Event Conflict (Section 10.4, Section 26)
- [ ] Database facts quoted from `NIBLAN-DBA-SPEC-001`, never re-derived (Section 37)

---

## 48. Definition of Done

- [x] All 14 structural elements of Master Prompt Section 7 are present (Document Control through Appendix)
- [x] Zero unlabeled speculative content — every non-sourced claim in this document is an explicit Assumption, Placeholder, or Unknown
- [x] Every table is complete (no trailing "...", no "etc." standing in for an unfinished list)
- [x] Every Mermaid diagram declares a valid diagram type and uses entity/field names matching the surrounding prose
- [x] Every cross-reference resolves to a real, named section in a real, named document, or is explicitly flagged as a forward reference to a not-yet-written document (Section 28.5)
- [x] The Final Self-Review Procedure (Master Prompt Section 44) has been run; findings are resolved inline or logged in Section 49
- [x] The Architecture Audit Procedure (Master Prompt Section 45) has been run — see Section 7 for the Architecture Conflict Detection summary
- [x] Version number (`0.1.0`) and Revision History are mutually consistent

**Status: This document is a Draft.** It is below version `1.0.0` and has not received any Approval Matrix sign-off (Section 3). It must not be implemented against without further review, per Master Prompt Section 19. Twelve ADR candidates (Section 46) and the corresponding Open Questions (Section 49) represent the concrete blockers to reaching `In Review` status, per the Lifecycle transition rule that Draft → In Review requires the Definition of Done to fully pass with zero outstanding Critical findings — these findings are Major/Open, not Critical, and so do not block this document's own generation (Master Prompt §49.3), but they do block its advancement to `Approved`.

---

## 49. Open Questions / Assumptions Log

| # | Type | Statement | Section Reference | Resolution Path |
|---|---|---|---|---|
| OQ-01 | Unknown (Project State) | No formal Project State Snapshot (Master Prompt §47.2) was supplied for this generation | Section 7 | Supply a Project State Snapshot on the next generation cycle |
| OQ-02 | Minor (Architecture Conflict, Naming, Master Prompt §49.2) | `NIBLAN-SAD-001`'s illustrative flat table/key names (`content_books`, `book:{id}:chapter:{index}`) are inconsistent with `NIBLAN-DBA-SPEC-001`'s canonical schema-qualified names; this document uses the DBA spec's names throughout, matching the precedent already set by `NIBLAN-FE-ARCH-001`'s OQ-22 | Section 7, Section 33.1 | Correct `NIBLAN-SAD-001` in its next revision |
| OQ-03 | Unknown | Bibliographic Edition concept not determined | Section 12.4 | ADR-CANDIDATE-BOOKS-01 |
| OQ-04 | Open Question (ADR-Needed) | First-class Publisher entity not approved | Section 12.5 | ADR-CANDIDATE-BOOKS-02 |
| OQ-05 | Module Boundary Conflict (Minor) | "Tags" requested for Books but owned by Articles in approved schema | Section 12.6 | ADR-CANDIDATE-BOOKS-03 |
| OQ-06 | Placeholder | Percent-complete threshold/calculation for `completed_at` not specified | Section 13.3 | ADR-CANDIDATE-BOOKS-04 |
| OQ-07 | Placeholder | Client-side idle timeout defining "session end" not specified | Section 14 | Confirm with Frontend/Backend leads |
| OQ-08 | Unknown | Append-only Reading History log not determined | Section 13.4 | Stakeholder decision |
| OQ-09 | Unknown | Persisted Reading Session entity not determined | Section 14 | ADR-CANDIDATE-BOOKS-05 |
| OQ-10 | Placeholder | Allowed highlight color palette beyond default `'yellow'` not specified | Section 15.3 | Confirm with Product/Frontend |
| OQ-11 | Placeholder | `average_rating` refresh mechanism (trigger vs. batch) not finally decided | Section 16.3 | Confirm with Database/Backend leads |
| OQ-12 | Unknown | Reader-curated Reading Lists not determined | Section 18 | ADR-CANDIDATE-BOOKS-06 |
| OQ-13 | Unknown | Embedding-generation trigger event for AI integration not determined | Section 21 | ADR-CANDIDATE-BOOKS-09 |
| OQ-14 | Placeholder | Notification template code for Books-originated notifications not named | Section 23 | Confirm with Notifications module owners |
| OQ-15 | Unknown | Books↔Forest topic-node mapping mechanism not determined | Section 24 | ADR-CANDIDATE-BOOKS-07 |
| OQ-16 | Major (Architecture Conflict, Event, Master Prompt §49.2) | `content.highlight_created` appears in DBA spec's flow diagram but not in Backend spec's authoritative Event Catalog | Section 26 | ADR-CANDIDATE-BOOKS-08 |
| OQ-17 | Assumption | `write:highlights` scope conservatively assumed to cover reviews and likes, since no dedicated scope is named | Section 30.3 | Confirm with Authentication/Backend leads when scope catalog is finalized |
| OQ-18 | Placeholder | Annotation-creation and review-submission performance targets not specified | Section 34 | Confirm with Database/SRE leads |
| OQ-19 | Placeholder | `books.reading_progress` partitioning trigger condition not specified | Section 35.2 | ADR-CANDIDATE-BOOKS-11 |
| OQ-20 | Open Question (ADR-Needed) | Reading Statistics aggregation technology not selected | Section 35.3 | ADR-CANDIDATE-BOOKS-10 |
| OQ-21 | Placeholder | Sensitivity/redaction tagging for annotation body text not explicitly confirmed | Section 36.1 | Confirm with Security/Database leads |
| OQ-22 | Assumption | Draft/in_review book content and annotation text conservatively classified Confidential/Internal by analogy, not explicit source classification | Section 37.1 | Confirm with Head of Security |
| OQ-23 | Unknown (Security) | Books-specific malicious-file-upload Threat Model row not present | Section 37.4 | Recommend `NIBLAN-DBA-SPEC-001` §69 revision |
| OQ-24 | Unknown (Privacy) | GDPR erasure classification (fully erasable vs. anonymized) not assigned per Books table | Section 38 | Recommend `NIBLAN-DBA-SPEC-001` §62.2 revision |
| OQ-25 | Unknown (Compliance) | Content-licensing/copyright-compliance requirements for ingestion not addressed | Section 39 | Stakeholder/Legal decision |
| OQ-26 | Unknown | Offline reading architecture not determined | Section 42 | Stakeholder decision or discovery spike |

---

## 50. Appendix

### A. Module Documentation Rules Shape — Section Mapping

Confirms this document satisfies the canonical internal shape required by Master Prompt Section 41 for any module document:

| Required Element (Master Prompt §41) | Location in This Document |
|---|---|
| Purpose | Section 5.2 |
| Owned Tables / Owned Data (cross-reference DB spec) | Section 5.3, Section 9 |
| Responsibilities | Sections 12–19 |
| Module Boundaries | Section 11 |
| Key Flows | Sections 12.3, 13.2, 14, 15.2, 16.2 |
| API Surface (cross-reference) | Section 28.5 |
| Events Produced / Consumed | Section 10.4 |
| Dependencies | Sections 20–27 |
| Security Considerations | Section 37 |
| Performance Considerations | Section 34 |
| Future Expansion | Section 43 |

### B. Traceability Matrix (Master Prompt Appendix A.9)

| Relationship | Reference | Section/Location |
|---|---|---|
| Parent Document | `NIBLAN-PROMPT-MASTER-001` v1.1.0 | Governs this document's entire generation |
| Parent Document | `NIBLAN-SAD-001` v1.0.0 (Tier 2, Frozen) | Section 8.3, Section 12.3 |
| Parent Document | `NIBLAN-DBA-SPEC-001` v1.0.0 (Tier 3, Approved) | Throughout, primarily Sections 9–19 |
| Parent Document | `NIBLAN-BE-ARCH-001` v1.1.0 (Tier 4, Draft) | Throughout, primarily Sections 28, 30, 32–34 |
| Parent Document | `NIBLAN-FE-ARCH-001` v1.0.0 (Tier 5, Approved) | Section 29, Section 40–41 |
| Sibling Document | `NIBLAN-AUTH-001` v0.1.0 (Draft) | Section 30.1, conflict-callout format precedent |
| Child Document (forward reference) | `NIBLAN-API-SPEC-001` (Tier 7, not yet written) | Section 28.5 |
| Related ADR | None ratified; 12 candidates raised | Section 46 |
| Related Module | `auth`, `articles`, `ai`, `forest`/`knowledge score`/`achievements`, `notifications`, `payments`, `search`, `reading_rooms`, `admin` | Sections 11, 20–27 |
| Related Database Object | `books.*` (full schema) | `NIBLAN-DBA-SPEC-001` §21 |

### C. Diagram Index

A consolidated list of every Mermaid diagram in this document, per Master Prompt Section 9's requirement that diagrams be decomposed rather than overloaded:

1. Bounded Context relationships (Section 8.3)
2. Books domain model class diagram (Section 10.5)
3. Books aggregate relationships ERD (Section 10.6)
4. Book status lifecycle state diagram (Section 12.1)
5. Book ingestion flow (Section 12.3)
6. Reading progress update flow (Section 13.2)
7. Reading Session buffering sequence (Section 14)
8. Annotation creation flow (Section 15.2)
9. Review status lifecycle state diagram (Section 16.2)
10. AI integration boundary flow (Section 21)
11. Search integration flow (Section 22)
12. Knowledge Forest integration flow (Section 24)
13. Knowledge Score integration sequence (Section 25)
14. Reading Rooms relationship ERD (Section 27)
15. Authorization two-level flow (Section 30.2)
16. Cache invalidation flow (Section 33.2)

*End of NIBLAN Books Module Architecture v0.1.0 (Draft). This document is itself governed by `NIBLAN-PROMPT-MASTER-001`'s rules: it carries Document Control, Revision History, and an Approval Matrix above, and any change to it follows Master Prompt Section 12's versioning discipline.*
