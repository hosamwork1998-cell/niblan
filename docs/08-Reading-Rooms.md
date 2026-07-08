# NIBLAN Reading Rooms Module Architecture

**Document Type:** Enterprise Module Architecture Specification
**Status:** Draft
**Lifecycle State:** Draft (Master Prompt Section 52.1)
**Classification:** Internal — Engineering Confidential

---

## 1. Document Control

> **ADR** = Architecture Decision Record — a documented choice about a significant architectural concern.


| Field | Value |
|---|---|
| Document Title | NIBLAN Reading Rooms Module Architecture |
| Document Code | NIBLAN-RR-001 |
| Version | 0.2.0 |
| Owner | Staff Backend Engineer (Reading Rooms Module) — role, not a named individual |
| Audience | Backend Engineering, Frontend Engineering, AI Systems Engineering, QA, Product, DevOps/SRE |
| Related Documents | `NIBLAN-PROMPT-MASTER-001` v1.1.0 (governing prompt), `NIBLAN-SAD-001` v1.0.0 (Tier 2, Frozen), `NIBLAN-DBA-SPEC-001` v1.0.0 (Tier 3, Approved), `NIBLAN-BE-ARCH-001` v1.1.0 (Tier 4, Draft), `NIBLAN-FE-ARCH-001` v1.0.0 (Tier 5, Approved), `NIBLAN-AUTH-001` v0.1.0 (Draft), `NIBLAN-BOOKS-001` v0.1.0 (Tier 6 Reference Module, Draft), `NIBLAN-ARTICLES-001` v0.1.0 (Tier 6, Draft), `NIBLAN-AI-001` v0.1.0 (Tier 6, Draft) |
| Storage Location | `docs/08-Reading-Rooms.md` |
| Review Cycle | Quarterly, or on any breaking change to `reading_rooms.*` schema, the Outbox Event Catalog, the WebSocket Message Type Catalog, or Module Boundaries |

### Document Ownership Block (Master Prompt Appendix A.8 / Section 52.5)

| Field | Value |
|---|---|
| Document Owner | Staff Backend Engineer (Reading Rooms Module) |
| Technical Reviewer(s) | Reading Rooms Module Engineering Lead (role), Staff Frontend Engineer (role), Staff Backend Engineering Lead |
| Architecture Reviewer | Principal Software Architect |
| Final Approver | Principal Software Architect |
| Current Status (Lifecycle State, Master Prompt Section 52.1) | Draft |
| Current Version | 0.2.0 |
| Last Review Date | 2026-07-01 |
| Next Scheduled Review | [PLACEHOLDER: confirm cadence start date once this document enters In Review, Master Prompt Section 52.3] |

---

## 2. Revision History

| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 0.1.0 | 2026-07-01 | Staff Backend Engineer (Reading Rooms Module) | Initial draft. Generated under `NIBLAN-PROMPT-MASTER-001` v1.1.0, reconciled against the nine supplied source documents (Section 1) and a supplied conceptual vision draft (Section 7). |
| 0.2.0 | 2026-07-01 | Staff Backend Engineer (Reading Rooms Module) | Non-breaking architectural enhancement. Added Section 54 (Collaboration Governance), Section 55 (Reference Architecture), and Section 56 (Architecture Compliance Matrix); expanded Section 15 (Presence) with a proposed nine-state Presence State Machine (Sections 15.2–15.6); expanded Section 24 (Consistency Model) with Sections 24.3–24.11 covering event ordering, concurrent updates, conflict resolution, eventual consistency, offline synchronization, reconnect recovery, duplicate/delayed event handling, and session recovery. No content in Sections 1–53 modified, removed, or renumbered. Document remains `Draft`; the enhancement request's characterization of this document as "APPROVED" is inconsistent with Section 3's Approval Matrix (all roles Pending) and is not reflected in this document's Status — see Section 56.3. |

---

## 3. Approval Matrix

| Role | Approval Scope | Status |
|---|---|---|
| Staff Backend Engineer (Reading Rooms Module) — Document Owner | Full document | Pending |
| Principal Software Architect | Architectural coherence, Module Boundaries (Sections 11, 25–31) | Pending |
| Chief Database Architect | Domain Model / schema consistency (Sections 10, 12–17) | Pending |
| Staff Backend Engineering Lead | Backend Responsibilities, Events, Real-Time Architecture, Performance (Sections 23, 32, 38–39) | Pending |
| Staff Frontend Engineer | Frontend Responsibilities, WebSocket contract (Section 33) | Pending |
| Head of Security | Security, Privacy, Compliance, Moderation (Sections 41–43) | Pending |
| Enterprise Documentation Director | Structure, formatting, cross-document consistency | Pending |

> **Status:** This document is `Draft`, version `0.2.0`, per Master Prompt Section 12 and Section 52.1. It has not yet passed the Definition of Done (Section 51) in full — see Section 52 for outstanding items. It must not be implemented against without further review per Master Prompt Section 19.

---

## 4. Table of Contents

5. Purpose, Scope, and Non-Goals
6. Audience
7. Document Generation Notes (Project State & Architecture Conflict Detection)
8. Domain Overview
9. Module Responsibilities Reconciliation
10. Domain Model
11. Module Boundaries
12. Room Lifecycle
13. Membership Lifecycle
14. Invitations
15. Presence (Architecture Only)
16. Reading Session Lifecycle
17. Chat / Messaging
18. Shared Reading Progress
19. Collaborative Artifacts (Notes, Highlights, Polls, Announcements) — Reconciliation
20. Roles and Room-Scoped Permissions
21. Privacy / Visibility Model
22. Moderation
23. Real-Time Collaboration & WebSocket Integration
24. Consistency Model
25. Books Integration
26. Articles Integration
27. Authentication Integration
28. Knowledge Forest / Knowledge Score Integration
29. Notifications Integration
30. AI Integration
31. Search Integration
32. Backend Responsibilities
33. Frontend Responsibilities
34. Ownership Rules, Permissions, and Authorization
35. Validation Rules
36. Error Handling Responsibilities
37. Caching Requirements
38. Performance Targets
39. Scalability Strategy
40. Observability, Metrics, and Logging
41. Security Considerations
42. Privacy Considerations
43. Compliance Requirements
44. Accessibility Considerations
45. Internationalization Considerations
46. Future Evolution
47. Cross-References
48. Glossary
49. Architecture Decision References
50. Review Checklist
51. Definition of Done
52. Open Questions / Assumptions Log
53. Appendix
54. Collaboration Governance
55. Reference Architecture
56. Architecture Compliance Matrix

---

## 5. Purpose, Scope, and Non-Goals

### Purpose

This document is the authoritative Tier 6 Module Architecture Specification for the Reading Rooms module — the `reading_rooms` schema and its owning Go package (`internal/modules/reading_rooms/`, `NIBLAN-BE-ARCH-001` Section 70.2's Appendix) — covering domain model, lifecycle rules, real-time collaboration architecture, and cross-module integration contracts, grounded exclusively in facts already approved in `NIBLAN-SAD-001`, `NIBLAN-DBA-SPEC-001`, `NIBLAN-BE-ARCH-001`, `NIBLAN-AUTH-001`, and the sibling module specifications `NIBLAN-BOOKS-001`, `NIBLAN-ARTICLES-001`, and `NIBLAN-AI-001`.

### Scope

This document covers: the five approved `reading_rooms.*` tables (`rooms`, `members`, `messages`, `sessions`, `invitations` — `NIBLAN-DBA-SPEC-001` Section 24.2) and their lifecycles; room-scoped roles and privacy tiers as approved by the schema's enums; the WebSocket real-time architecture as it applies to Reading Rooms (`NIBLAN-BE-ARCH-001` Section 42); and this module's cross-module integration contracts with Books, Articles, Authentication, Knowledge Forest/Knowledge Score, Notifications, AI, and Search.

### Non-Goals

Per the Bounded Domains discipline established by sibling module specs, this document does not define: content persistence mechanics for Books or Articles (owned by `NIBLAN-BOOKS-001`, `NIBLAN-ARTICLES-001`); identity verification or credential mechanics (owned by `NIBLAN-AUTH-001`); LLM execution, prompt engineering, or embedding pipelines (owned by `NIBLAN-AI-001`); or concrete infrastructure/transport implementation choices beyond what `NIBLAN-BE-ARCH-001` Section 42 has already approved (Redis Pub/Sub fan-out, WebSocket framing) — this document does not re-litigate or re-select that transport.

---

## 6. Audience

This document is written for: backend engineers implementing the `reading_rooms` Go module; frontend engineers implementing the WebSocket-driven room UI (cross-referencing `NIBLAN-FE-ARCH-001` Section 30); AI Systems Engineers evaluating whether/how an in-room AI capability should be scoped (Section 30, `ADR-AI-014`); QA engineers designing test coverage for lifecycle state machines (Sections 12–17); and Security/Compliance reviewers verifying moderation, retention, and privacy rules (Sections 22, 41–43).

---

## 7. Document Generation Notes (Project State & Architecture Conflict Detection)

This section satisfies the Project State Engine (Master Prompt Section 47) and Architecture Conflict Detection (Master Prompt Section 49) requirements and is retained in the published document per Section 46 (a reader opening only this file must be able to understand every Assumption, Placeholder, and Open Question without the originating conversation).

**Project State Snapshot:** No formal Project State Snapshot (Master Prompt Section 47.2) was supplied for this generation. This document was produced using the nine supplied source documents listed in Section 1 as the available approved/frozen context, with every field that would otherwise come from a snapshot treated via Assumption/Placeholder/Unknown handling (Sections 22–24). This is logged as Open Question OQ-01 (Section 52).

**Input materials:** In addition to the nine governing/sibling documents, this generation was supplied a conceptual vision draft for Reading Rooms (Document ID `NIBLAN-RR-001`, unversioned "v0.1.0" author draft, hereafter "the Vision Draft") describing a rich collaborative-editing feature set (Presence state machines, Collaborative Notes, Shared Highlights, Polls, Announcements, four-tier roles including "Observer," four-tier privacy including "Enterprise-Enclosed," CRDT/Operational-Transformation consistency, and future voice/video). Per the Anti-Hallucination Protocol (Master Prompt Section 21) and the Current vs. Planned Feature Rules (Master Prompt Section 26), the Vision Draft is treated as **product intent, not approved architecture** — it is not itself a Tier 1–5 source of truth, and none of its unapproved claims are restated here as current-state fact. Section 9 performs a full, line-by-line reconciliation between the Vision Draft's feature list and what `NIBLAN-DBA-SPEC-001` Section 24 and `NIBLAN-BE-ARCH-001` Section 38/42 actually approve. This reconciliation is the single most load-bearing section in this document.

**Architecture Conflict Detection summary:** A comparison pass was run per Section 49.6's flowchart. The headline finding is a **major scope mismatch**: the Vision Draft describes a feature-rich collaborative-editing platform (CRDT-synchronized shared documents, polls, collaborative notes, granular presence heatmaps), while the approved schema (`NIBLAN-DBA-SPEC-001` Section 24) defines a substantially narrower V1: room metadata, three-tier membership, an append-only chat log, scheduled sessions, and invitations — no collaborative-note table, no poll table, no CRDT/OT infrastructure of any kind is approved anywhere in `NIBLAN-SAD-001`, `NIBLAN-DBA-SPEC-001`, or `NIBLAN-BE-ARCH-001`. None of this is a Blocking conflict (nothing in the Vision Draft contradicts a Frozen decision — it simply goes beyond what has been schema-approved so far), but it is classified **Major** per Section 49.2 and is fully reconciled, item by item, in Section 9.

A second finding: `NIBLAN-DBA-SPEC-001` Section 24.6's own Flow Diagram caption references an `Outbox event: room.member_joined`, and `NIBLAN-BE-ARCH-001` Section 42.3 lists WebSocket message types `member_joined`, `member_left`, `presence_update`, `room_ended` for Reading Rooms with an explicit note: *"[PLACEHOLDER: confirm complete WebSocket message type catalog in the Reading Rooms Module Specification...]"* — i.e., **this document is the designated place** to confirm that catalog (Section 23.3) and to formally register the Reading Rooms domain events (Section 32.2) that `NIBLAN-BE-ARCH-001` Section 38.2's authoritative Event Catalog does not yet list. This is not a conflict so much as an explicit, anticipated hand-off; it is nonetheless logged as Open Question OQ-02 (Section 52) because the Event Catalog itself has not yet been updated by a corresponding PR to `NIBLAN-BE-ARCH-001`.

A third finding: `NIBLAN-BE-ARCH-001` Section 70.2's Inter-Module Dependency Matrix does not list any sanctioned dependency path from `reading_rooms` to `notifications`, `search`, `ai`, or `payments`, while several real requirements — inviting a user (notifications), discovering public rooms (search), an in-room AI capability (ai, already flagged Unknown by `NIBLAN-AI-001` Section 53), and enforcing a subscription plan's `max_reading_rooms` limit (`payments.plans.features`, `NIBLAN-DBA-SPEC-001` Section 63 jsonb catalog) — would each require one. These are Major gaps, each reconciled at point of use (Sections 29, 31, 30, 34) and logged as Open Questions OQ-03 through OQ-06 (Section 52).

---

## 8. Domain Overview

### 8.1 Engineering Principles

The Reading Rooms module follows the project-wide Engineering Principles (Master Prompt Section 4) with no module-specific deviation: correctness over completeness in this document's own claims (Section 9's reconciliation exists precisely to enforce this); explicit business rules rather than implied behavior; consistency with sibling modules' terminology and structure (this document mirrors `NIBLAN-BOOKS-001`'s section skeleton); full traceability of every rule to `NIBLAN-DBA-SPEC-001` or `NIBLAN-BE-ARCH-001`; and reversibility — every rule below states which table, enum, or event it depends on.

### 8.2 Business Principles

- A Reading Room is a **collaboration wrapper**, not a content store: it never duplicates or mutates the underlying `books.books` row it optionally references (`reading_rooms.rooms.book_id`, nullable) — it only adds a shared, ephemeral-to-semi-permanent social layer on top of content owned elsewhere (`NIBLAN-DBA-SPEC-001` Section 24.1).
- The database (`reading_rooms.*`) is the system of record for room, membership, message, session, and invitation state; the WebSocket/Redis Pub/Sub layer (`NIBLAN-BE-ARCH-001` Section 42) is the real-time **delivery path**, not a second source of truth — `NIBLAN-DBA-SPEC-001` Section 24.4's own Performance Notes for `reading_rooms.messages` state this explicitly: "Postgres here is the durable record, not the delivery path."
- Room-scoped roles (`owner`/`moderator`/`member`) are entirely distinct from the platform-wide RBAC roles (`SuperAdmin`/`Admin`/`Creator`/`Reader`, `NIBLAN-AUTH-001` Section 34) — a platform `Reader` can be a room `owner`, and the two role systems are evaluated independently (Section 20).
- Cross-module side effects (Knowledge Score signals to Knowledge Forest, referential cleanup from Books) are modeled as Outbox domain events or a single sanctioned synchronous FK, never as an ad hoc direct call into another module's internals (Architecture Philosophy Principle 3, Master Prompt Section 3; `NIBLAN-DBA-SPEC-001` Section 17).

### 8.3 Bounded Context

Per `NIBLAN-SAD-001` Section 25's Strategic Design (Tier 2, Frozen), Reading Rooms is named — alongside AI Reading Companion and Knowledge Forest — as part of the platform's **Core Domain** (its primary differentiator), distinct from the **Supporting Domain** classification given to Content Management (Books/Articles/Podcasts, `NIBLAN-BOOKS-001` Section 8.3). Within this Core Domain, `NIBLAN-DBA-SPEC-001` Section 24.1 scopes the Reading Rooms bounded context narrowly: "live/scheduled collaborative reading spaces: room metadata, membership, real-time chat persistence, and invitations" — it does not extend to collaborative document editing, polling, or annotation ownership. Inside this bounded context, "Room" always means the `reading_rooms.rooms` aggregate; it never means a single chat message (that is "Message") and never means a scheduled occurrence within the room (that is "Session," Section 16).

```mermaid
flowchart TD
    AuthContext["Auth Context\n(auth, NIBLAN-AUTH-001)"] -->|"Sync (narrow): account identity"| RRContext["Reading Rooms Context\n(reading_rooms.*, this document)"]
    UsersContext["Users Context\n(users)"] -->|"Sync (narrow): profile data"| RRContext
    BooksContext["Books Context\n(books.*, NIBLAN-BOOKS-001)"] -.->|"book_id FK (nullable, sync)"| RRContext
    RRContext -->|"Async Outbox out (Section 28)"| ForestContext["Knowledge Forest / Knowledge Score\n(forest/knowledge score, §28)"]
    RRContext -.->|"Gap — no sanctioned path, §29"| NotifContext["Notifications Context\n(§29)"]
    RRContext -.->|"Gap — no sanctioned path, §31"| SearchContext["Search Context\n(§31)"]
    RRContext -.->|"Unknown, ADR-AI-014, §30"| AIContext["AI Context\n(ai, NIBLAN-AI-001 §53)"]
    ArticlesContext["Articles Context\n(articles.*, NIBLAN-ARTICLES-001)"] -.->|"No structural FK — AC-05, §26"| RRContext
```
*Caption: solid arrows are approved (schema FK or `NIBLAN-BE-ARCH-001` Section 70.2 sanctioned dependency); dashed arrows mark a documented gap or Unknown, each cross-referenced to the section that reconciles it. This diagram is this document's restatement of `NIBLAN-BE-ARCH-001` Section 70.2's matrix filtered to `reading_rooms`'s row/column, plus the FK relationship already established from the Books side (`NIBLAN-BOOKS-001` Section 27) and the Articles side (`NIBLAN-ARTICLES-001` Section 27, AC-05).*

---

## 9. Module Responsibilities Reconciliation

This section is the load-bearing gap analysis for this document. It compares every capability named in the supplied Vision Draft against what `NIBLAN-DBA-SPEC-001` Section 24 and `NIBLAN-BE-ARCH-001` Sections 38/42 currently approve, and classifies each item per the Anti-Hallucination Protocol (Master Prompt Section 21) and the Current vs. Planned Feature Rules (Master Prompt Section 26). No item below is silently expanded beyond its classified state anywhere else in this document.

| Vision Draft Capability | Classification | Approved Basis / Disposition |
|---|---|---|
| Reading Room (root aggregate) | Implemented | `reading_rooms.rooms` (`NIBLAN-DBA-SPEC-001` §24.4) |
| Room Metadata (title, description, capacity) | Implemented | `rooms.title` varchar(200), `rooms.description` text, `rooms.max_members` smallint (default 50, `chk_rooms_max_members_positive`) |
| Book-Scoped Room | Implemented | `rooms.book_id`, nullable FK → `books.books.id` (§24.4, §24.7) |
| Article-Scoped Room | **Not Approved — schema gap** | No `article_id` column exists on `reading_rooms.rooms`. `NIBLAN-ARTICLES-001` Section 27 (AC-05) already documents this absence in detail and proposes `ADR-CANDIDATE-ARTICLES-09`. See Section 26. |
| Generic `ContentReference` (Book or Article polymorphic) | **Not Approved** | The schema models exactly one typed, nullable FK (`book_id`); there is no polymorphic content-reference value object. See Section 26. |
| Host role | Implemented, under approved name **"owner"** | `reading_rooms_member_role` enum: `owner`/`moderator`/`member` (§24.3). Terminology Consistency (Master Prompt §28) requires using the schema's declared enum values. See Section 20. |
| Moderator role | Implemented | Same enum. |
| Member role | Implemented | Same enum. |
| Observer role (read-only viewer tier) | **Not Approved — schema gap** | `reading_rooms_member_role` has exactly three values; no fourth, view-only tier exists. See Section 20. |
| Membership Status (active/removed/left) | Implemented | `reading_rooms_member_status` enum: `active`/`removed`/`left` (§24.3) |
| Presence State (Active/Idle/Typing/Speaking/Disconnected/Offline) | **Partially Approved — ephemeral only, not persisted** | `NIBLAN-BE-ARCH-001` §42.3 approves exactly one WebSocket message type, `presence_update`, with no persisted `reading_rooms.presence` table and no approved enum of presence sub-states. See Section 15. |
| Reading Session (scheduled group occurrence) | Implemented, under approved name **"Session"** | `reading_rooms.sessions`: `id`, `room_id`, `scheduled_start_at`, `scheduled_end_at`, `timezone_at_creation`, `status` (§24.4) |
| Shared Highlight | **Not Approved — schema gap** | No `reading_rooms.highlights` or equivalent table. Personal highlights are owned by `books.highlights` (`NIBLAN-BOOKS-001` §15), which is per-account and private by default — there is no approved room-shared highlight concept. See Section 19. |
| Collaborative Note | **Not Approved — schema gap** | No `reading_rooms.notes` table. Personal notes are owned by `books.notes` (`NIBLAN-BOOKS-001` §15). See Section 19. |
| Shared Bookmark (room-anchored) | **Not Approved — schema gap** | No room-scoped bookmark table exists; `books.bookmarks` is per-account, owned by Books. See Section 19. |
| Live Polls | **Not Approved — schema gap** | No `reading_rooms.polls` or `poll_responses` table in the approved schema. See Section 19. |
| Announcements (pinned notices) | **Not Approved — schema gap** | No dedicated table; `rooms` has no "pinned metadata" or announcement column. See Section 19. |
| Discussions / Chat | Implemented, under approved name **"Messages"** | `reading_rooms.messages`: `id`, `room_id`, `account_id`, `content` varchar(2000), `message_type` varchar(16) default `'text'` (§24.4) |
| Invitations | Implemented | `reading_rooms.invitations`: `id`, `room_id`, `inviter_account_id`, `invitee_account_id`, `status` (`pending`/`accepted`/`declined`/`expired`), `expires_at` (§24.4) |
| Join Requests (as a state machine distinct from Invitations) | **Not Approved — schema gap, terminology conflict** | The schema has exactly one applicant-facing table, `invitations`, which is host/moderator-initiated ("inviter → invitee"). There is no separate applicant-initiated "join request" table or status set. See Section 14. |
| Privacy Tiers: Public-Discoverable / Public-Restricted / Private-Hidden / Enterprise-Enclosed | **Partially Approved — three tiers exist, not four** | `reading_rooms_visibility` enum: `public`/`private`/`invite_only` (§24.3). No `enterprise`-tenant-scoped tier exists; `NIBLAN-SAD-001` Section 79's future multi-tenancy migration (`organization_id`) is the closest adjacent concept but is itself Future/Unapproved for V1. See Section 21. |
| Room Discovery (public search) | **Not Approved — no sanctioned dependency** | `NIBLAN-BE-ARCH-001` §70.2's Inter-Module Dependency Matrix has no `reading_rooms` → `search` cell. See Section 31. |
| CRDT / Operational Transformation Consistency Engine | **Not Approved — no such infrastructure exists in any Tier 2–4 document** | `NIBLAN-DBA-SPEC-001` §24.4 states real-time delivery uses "a websocket/pubsub layer (Redis pub/sub)"; `NIBLAN-BE-ARCH-001` §42 describes simple pub/sub fan-out with Postgres as durable record — no conflict-resolution algorithm (OT/CRDT/LWW) is approved anywhere, because there is no concurrently-editable shared document to reconcile (no Collaborative Notes table). See Section 24. |
| Voice / Video Streaming | **Explicitly Future** | Not present in any approved document; consistent with `NIBLAN-FE-ARCH-001` Section 40's Future Evolution not naming it either. See Section 46. |
| Moderation: Kick / Ban | Implemented, via approved status transition | `reading_rooms.members.status` → `'removed'` (§24.3). No separate `bans` table; a re-join after removal is a business rule, not a schema construct. See Section 22. |
| Moderation: Automated Content Filtering / Report Queue | **Not Approved — schema gap** | No `reports` or `flags` table in `reading_rooms.*`. See Section 22. |
| Room-Level Analytics Pipeline | **Not Approved — no dedicated aggregation table** | No `reading_rooms.analytics` or equivalent; closest adjacent facts are `knowledge_forest.ledger` (cross-module, Section 28) and the raw `messages`/`sessions` tables themselves. See Section 40.3. |
| AI Contextual Insight (in-room "Ask AI") | **Unknown — ADR Required** | `NIBLAN-AI-001` Section 53 explicitly states this is Unknown; `ADR-AI-014` is the recommended path. See Section 30. |
| Knowledge Forest / Knowledge Score Integration | **Partially Approved — dependency path exists, event catalog entries do not** | `NIBLAN-BE-ARCH-001` §70.2 approves `forest` consuming Outbox events from `reading_rooms` ("Async (Outbox in)"), but no `reading_rooms.*` event appears in the authoritative Event Catalog (§38.2) yet. See Section 28. |
| Notifications Integration (invite alerts, join alerts) | **Not Approved — no sanctioned dependency path** | `NIBLAN-BE-ARCH-001` §70.2's `notifications` row has no `reading_rooms` column entry. See Section 29. |

---

## 10. Domain Model

The domain model below reflects exactly the five tables approved in `NIBLAN-DBA-SPEC-001` Section 24.2 — no entity, value object, or relationship beyond what that schema defines is introduced as current-state architecture.

```mermaid
erDiagram
    ROOMS ||--o{ MEMBERS : "has"
    ROOMS ||--o{ MESSAGES : "contains"
    ROOMS ||--o{ SESSIONS : "schedules"
    ROOMS ||--o{ INVITATIONS : "sends"
    BOOKS ||--o{ ROOMS : "may be discussed in (nullable FK)"
    ACCOUNTS ||--o{ MEMBERS : "joins"
    ACCOUNTS ||--o{ MESSAGES : "authors"
    ACCOUNTS ||--o{ INVITATIONS : "invites / is invited"

    ROOMS {
        uuid id PK
        varchar title
        text description
        uuid owner_account_id
        uuid book_id FK "nullable"
        reading_rooms_visibility visibility
        reading_rooms_status status
        smallint max_members
        timestamptz starts_at
        timestamptz ends_at
    }
    MEMBERS {
        uuid id PK
        uuid room_id FK
        uuid account_id FK
        reading_rooms_member_role role
        reading_rooms_member_status status
        timestamptz joined_at
    }
    MESSAGES {
        uuid id PK
        uuid room_id FK
        uuid account_id FK
        varchar content
        varchar message_type
    }
    SESSIONS {
        uuid id PK
        uuid room_id FK
        timestamptz scheduled_start_at
        timestamptz scheduled_end_at
        varchar timezone_at_creation
        reading_rooms_status status
    }
    INVITATIONS {
        uuid id PK
        uuid room_id FK
        uuid inviter_account_id FK
        uuid invitee_account_id FK
        varchar status
        timestamptz expires_at
    }
```
*Caption: reproduced and extended from `NIBLAN-DBA-SPEC-001` Section 24.5, with `MESSAGES`, `SESSIONS`, and `INVITATIONS` added from that same section's Data Dictionary (§24.4) to give the complete five-table picture in one diagram.*

### 10.1 Aggregate Root

**`ReadingRoom`** (`reading_rooms.rooms`) is the sole aggregate root. It governs `visibility`, `status`, `max_members`, and its optional `book_id` reference. `members`, `messages`, `sessions`, and `invitations` are entities scoped by `room_id` foreign key, not separately-addressable aggregates — a mutation to any of them is validated against its parent room's current `status` (Section 12's State Immutability rule).

### 10.2 Entities

- **Membership** (`reading_rooms.members`): the relationship between an `account_id` and a `room_id`, carrying `role` and `status`. Unique on `(room_id, account_id)` (`uq_members_room_account`) — an account has at most one membership row per room.
- **Message** (`reading_rooms.messages`): an append-mostly chat record. `message_type` is a free-form `varchar(16)` defaulting to `'text'`; the schema does not enumerate an approved closed set of other values, and none beyond `'text'` is asserted as current-state here (Section 17).
- **Session** (`reading_rooms.sessions`): a scheduled, time-bounded occurrence within a room (e.g., a recurring weekly meetup), distinct from the room's own overall `status`.
- **Invitation** (`reading_rooms.invitations`): a host/moderator-initiated, time-limited (`expires_at`) offer of membership to a specific `invitee_account_id`.

### 10.3 Value Objects

No dedicated value-object types (e.g., a `ContentReference` or `ContentAnchor`) are approved in the schema; `book_id` is a plain nullable `uuid` foreign key, not a polymorphic wrapper type (Section 9).

---

## 11. Module Boundaries

```
[Reading Rooms Module Boundary — reading_rooms.* schema]
  ├── Owns: rooms, members, messages, sessions, invitations (NIBLAN-DBA-SPEC-001 §24.2)
  ├── Consumes (Sync, narrow): account identity (auth), profile data (users)
  ├── Consumes (Sync, structural FK): books.books.id via rooms.book_id (the one sanctioned synchronous cross-module relationship, NIBLAN-DBA-SPEC-001 §17)
  └── Publishes (Async, Outbox out): domain events consumed by forest (NIBLAN-BE-ARCH-001 §70.2) — catalog entries pending, see Section 28
```

### Responsibility Assignment Matrix (RACI)

This matrix is this document's restatement of `NIBLAN-BE-ARCH-001` Section 70.2's Inter-Module Dependency Matrix, filtered to the `reading_rooms` row/column and rendered as ownership roles rather than raw dependency-path symbols, per the RACI convention already used by sibling module specs.

| Functional Domain | Reading Rooms | Books | Articles | Authentication | AI System | Notifications | Search | Forest/Knowledge Score |
|---|---|---|---|---|---|---|---|---|
| Room state, membership, chat, sessions, invitations | **Owner** | N | N | N | N | N | N | N |
| Content referenced by a room (book) | Consumer (Sync FK) | **Owner** | N/A (no FK exists) | N | N | N | N | N |
| Identity verification | Consumer (Sync narrow) | N | N | **Owner** | N | N | N | N |
| Contextual AI insight in a room | **Unknown — no sanctioned path** | N | N | N | Would be Owner, if approved | N | N | N |
| Invite/join event delivery | **Gap — no sanctioned path** | N | N | N | N | Would be Owner, if approved | N | N |
| Public room discoverability | **Gap — no sanctioned path** | N | N | N | N | N | Would be Owner, if approved | N |
| Knowledge Forest/Knowledge Score signal from room activity | Publisher (Outbox out, path approved) | N | N | N | N | N | N | **Owner** |

Cells marked "Gap" or "Unknown" are not filled in by inference, per the Anti-Hallucination Protocol (Master Prompt Section 21) — consistent with `NIBLAN-BE-ARCH-001` Section 70.2's own validation note that a blank cell is "the absence of an approved dependency," not an oversight.

---

## 12. Room Lifecycle

The room lifecycle uses exactly the four values of `reading_rooms_status` (`NIBLAN-DBA-SPEC-001` Section 24.3): `scheduled`, `active`, `ended`, `cancelled`. The Vision Draft's four-state model (`Draft` → `Active` → `Suspended` → `Archived`) is **not approved** — there is no `suspended` or `archived` value in the enum, and no separate `draft` pre-persistence state is documented in the schema (a room row is created directly, not staged). This is classified a Minor Terminology/State Conflict (Master Prompt Section 49.2) and logged as OQ-07 (Section 52).

```mermaid
stateDiagram-v2
    [*] --> scheduled : INSERT reading_rooms.rooms
    scheduled --> active : Host starts room / first session begins
    active --> ended : Host/System ends room
    scheduled --> cancelled : Host cancels before start
    ended --> [*]
    cancelled --> [*]
```
*Caption: derived directly from `reading_rooms_status`'s four enum values; no additional states are asserted. The `sessions.status` column reuses the same `reading_rooms_status` enum (`NIBLAN-DBA-SPEC-001` §24.3) — whether a room's own `status` and its child sessions' `status` values are meant to be independently tracked or kept in lockstep is not specified in the schema and is logged as OQ-08 (Section 52).*

### 12.1 State Definitions

- **`scheduled`**: the room row exists (default status on `INSERT`, §24.4) but has not yet transitioned to live activity — matching `rooms.starts_at`, if set, being in the future.
- **`active`**: the room is open to real-time member activity (chat, WebSocket connections, Section 23).
- **`ended`**: the room has concluded; per the soft-delete cascade behavior documented at `NIBLAN-DBA-SPEC-001` Section 12.3 (2186), a room reaching a terminal state does not hard-delete its `members` — deletion (soft or hard) is a distinct operation from the `status` transition described here.
- **`cancelled`**: the room was withdrawn before becoming `active`.

### 12.2 Invariants

- **Active Owner Invariant:** `NIBLAN-DBA-SPEC-001` Section 24.4's Business Rule for `reading_rooms.members` states a room must always retain at least one active `'owner'`-role member; ownership transfer is an explicit application-layer operation, never an implicit side effect of the last owner leaving — **the room is auto-`ended` instead** (verbatim from the source table's documented Business Rules).
- **Capacity Invariant:** `chk_rooms_max_members_positive` enforces `max_members > 0` at the database level (§24.4); the application layer additionally enforces that active membership count never exceeds `max_members` (Section 12.3's join flow).
- **Referential Invariant:** `rooms.book_id`, when set, is nulled at the application layer (not cascaded) when the referenced book is archived (`NIBLAN-BOOKS-001` Section 27) — a room is never hard-deleted as a side effect of its referenced book's lifecycle.

---

## 13. Membership Lifecycle

Membership uses `reading_rooms_member_role` (`owner`/`moderator`/`member`) and `reading_rooms_member_status` (`active`/`removed`/`left`) exactly as approved (`NIBLAN-DBA-SPEC-001` Section 24.3). The Vision Draft's separate "PendingRequest" / "Invited" / "Approved" / "Connected" / "Disconnected" / "Banned" state machine conflates three distinct approved concepts — the `invitations.status` enum (Section 14), the `members.status` enum, and ephemeral WebSocket connection state (Section 15) — and is not reproduced as a single state machine here; each concept is modeled separately, matching the schema's own separation.

```mermaid
stateDiagram-v2
    [*] --> active : INSERT reading_rooms.members (via invitation accept, §14, or open join)
    active --> removed : Moderation kick/ban, §22
    active --> left : Member leaves voluntarily
    removed --> [*]
    left --> [*]
```

### 13.1 Join Flow

Reproduced and extended from `NIBLAN-DBA-SPEC-001` Section 24.6's Flow Diagram — Reading Room Join:

```mermaid
flowchart TD
    A[Client: request to join room] --> B{Room visibility?}
    B -- public --> E[Check max_members not exceeded]
    B -- invite_only --> C{Valid pending invitation exists?}
    B -- private --> D{Owner/moderator approval granted?}
    C -- No --> X[403 Forbidden]
    C -- Yes --> E
    D -- No --> X
    D -- Yes --> E
    E -- Full --> Y[409 Room Full]
    E -- OK --> F[INSERT reading_rooms.members]
    F --> G["Outbox event: room.member_joined — pending catalog registration, §32.2"]
    G --> H["Notification: notify room moderators — GAP, no sanctioned path, §29"]
```
*Caption: identical to `NIBLAN-DBA-SPEC-001` Section 24.6, with two annotations added: the outbox event named in that diagram's own caption is not yet in `NIBLAN-BE-ARCH-001` Section 38.2's authoritative catalog (Section 32.2 registers it formally here), and the notification step has no sanctioned dependency path per Section 29's finding.*

### 13.2 Role Transitions

- **Delegation:** an `owner` may promote a `member` to `moderator` or demote a `moderator` back to `member`. Ownership transfer (changing which member holds `owner`) is the explicit application-layer operation referenced in Section 12.2's Active Owner Invariant.
- **Removal:** any transition to `status = 'removed'` is a moderation action (Section 22); a transition to `status = 'left'` is member-initiated.
- **Private-room "approval" and public/invite-only "membership" are the same underlying `INSERT reading_rooms.members` operation** — the schema does not model a separate pending-approval row distinct from the final membership row; the gating logic in Section 13.1's flow happens before the insert, not as a distinct persisted state.

---

## 14. Invitations

`reading_rooms.invitations` uses status values `pending`/`accepted`/`declined`/`expired` (`NIBLAN-DBA-SPEC-001` Section 24.4). This is the schema's **only** approved applicant/offer construct — the Vision Draft's separate "Join Requests" state machine (Filed → UnderReview → Approved/Denied) is **not approved** (Section 9) and is not reproduced here as current-state architecture.

```mermaid
stateDiagram-v2
    [*] --> pending : Host/moderator creates invitation
    pending --> accepted : Invitee accepts before expires_at
    pending --> declined : Invitee declines
    pending --> expired : Clock passes expires_at
    accepted --> [*]
    declined --> [*]
    expired --> [*]
```

### 14.1 Invariants

- **Temporal Integrity:** an invitation cannot transition to `accepted` after `expires_at` has elapsed — an attempt is treated identically to an already-`expired` invitation.
- **Sanction Enforcement:** a `member` row with `status = 'removed'` for a given `(room_id, account_id)` pair blocks issuance of a new invitation to that same pair without an explicit moderator/owner override — this is a business rule layered on top of the schema's `uq_members_room_account` uniqueness constraint, not itself a database-enforced invariant, and is flagged `[PLACEHOLDER: confirm whether re-invitation after removal requires an explicit unban step or is simply disallowed — not specified in NIBLAN-DBA-SPEC-001]`, logged as OQ-09 (Section 52).

---

## 15. Presence (Architecture Only)

Per Section 9's reconciliation, presence is **not a persisted `reading_rooms.*` entity**. `NIBLAN-BE-ARCH-001` Section 42.3 approves exactly one WebSocket message type for it, `presence_update`, broadcast over the same Redis Pub/Sub channel (`niblan:room:{room_id}`) used for chat fan-out (Section 23.1) — there is no `reading_rooms.presence` table, and no approved enumeration of presence sub-states (the Vision Draft's `Active`/`Idle`/`Typing`/`Speaking`/`Disconnected`/`Offline` six-state model is not schema-backed).

```mermaid
flowchart TD
    Client["Client heartbeat / activity signal"] --> WS["WebSocket Handler, NIBLAN-BE-ARCH-001 §42.1"]
    WS --> Redis["PUBLISH niblan:room:{room_id} — type: presence_update"]
    Redis --> Hub["Fan-out to all subscribed pods"]
    Hub --> Peers["Broadcast to connected room members"]
```

### 15.1 What Is and Is Not Approved

- **Approved:** presence is communicated ephemerally, in real time, via the `presence_update` WebSocket message type. Reconnection behavior follows the general heartbeat/timeout contract of `NIBLAN-BE-ARCH-001` Section 42.2 (30-second client ping) and `NIBLAN-AUTH-001` Section 51 (10-second pong timeout drops the socket).
- **Not approved / Unknown:** the exact payload shape of a `presence_update` frame (which sub-states it may carry, if any beyond a binary online/offline signal), whether presence is ever persisted for historical/analytics purposes, and whether a "last active" timestamp is written back to any table are all `[PLACEHOLDER: confirm presence_update payload schema and any persistence requirement — not specified in NIBLAN-BE-ARCH-001 or NIBLAN-DBA-SPEC-001]`, logged as OQ-10 (Section 52).

---

### 15.2 Presence State Machine (Proposed Architectural Extension)

> **Addendum scope note:** This subsection and 15.3–15.6 were appended under Revision 0.2.0 (Section 2) at explicit request, elaborating Section 15's existing, approved position rather than superseding it. Section 15's core conclusion is unchanged and is restated, not revised: presence remains **not a persisted `reading_rooms.*` entity**, and `NIBLAN-BE-ARCH-001` Section 42.3 still approves exactly one WebSocket message type for it (`presence_update`). What follows is a **proposed internal state model** for what that single approved message type's payload could represent — it is architecture-level design guidance, not a newly-approved schema, table, enum, or WebSocket message-type catalog entry. It extends, and does not resolve, Open Question OQ-10 (Section 52); a new open item, OQ-ADD-01, is logged in Section 56.4 tracking this extension's own approval path.

The proposed model defines nine client-observable presence states for a single WebSocket connection, superseding neither the Vision Draft's six-state proposal (already rejected as schema-backed in Section 15's opening paragraph) nor inventing any new persistence layer — every state below is a transient, in-memory/Redis-ephemeral classification of an already-connected socket, never a row in any table.

| Presence State | Meaning | Signal Source |
|---|---|---|
| `Offline` | No active WebSocket connection for this account in this room | Absence of a registered connection (Section 23.1) |
| `Connecting` | WebSocket Upgrade handshake in progress, not yet registered | Client-initiated Upgrade request, pre-registration (Section 23.1) |
| `Online` | Connection registered, subscribed to `niblan:room:{room_id}`, no more specific sub-state active | Successful Upgrade + membership verification (Section 23.1) |
| `Idle` | Connected, but no client-activity signal within a client-defined inactivity threshold | Client-side inactivity heuristic; exact threshold `[PLACEHOLDER: not specified in any approved document]` |
| `Reading` | Connected, client signals active engagement with room-referenced content | Proposed signal only — architecturally adjacent to, but distinct from, the still-unresolved shared reading-progress broadcast question (Section 18, OQ-12); this state does **not** imply a persisted progress mechanism |
| `Typing` | Connected, client signals in-progress chat composition | Client-side compose-box activity signal, ephemeral |
| `Speaking` | Connected, client signals active voice input | **Contingent on voice/video capability, which Section 46 confirms is not approved, scheduled, or infrastructure-selected in any source document.** This state has no backing signal source today; it is included for state-model completeness/future-extensibility only and is inert until/unless a voice/video ADR (Section 46) is separately approved |
| `Away` | Connected, but the account has explicitly self-reported non-availability | Explicit client-side user action, distinct from the system-inferred `Idle` state |
| `Reconnecting` | A previously active connection dropped and the client is attempting to re-establish it | Missed heartbeat pong (10-second timeout, `NIBLAN-AUTH-001` Section 51) transitions any active state into this one |

*Caption: the proposed nine-state model for a single WebSocket connection's presence classification, expanding Section 15's approved single-signal (`presence_update`) architecture with an internal state taxonomy. No table, column, or enum is added to `reading_rooms.*` or any other approved schema by this model.*

```mermaid
stateDiagram-v2
    [*] --> Offline
    Offline --> Connecting : Client initiates WebSocket Upgrade (§23.1)
    Connecting --> Online : Upgrade succeeds, membership verified
    Connecting --> Offline : Upgrade fails / membership check fails (§23.1, §36)
    Online --> Idle : Inactivity threshold reached
    Idle --> Online : Activity resumes
    Online --> Reading : Content-engagement signal (proposed, §18/OQ-12)
    Reading --> Online : Engagement signal stops
    Online --> Typing : Compose-box activity signal
    Typing --> Online : Timeout / message sent
    Online --> Speaking : Voice signal — inert pending §46 ADR
    Speaking --> Online : Voice signal stops
    Online --> Away : Explicit user action
    Idle --> Away : Explicit user action
    Away --> Online : User clears Away
    Online --> Reconnecting : Missed heartbeat pong (10s, NIBLAN-AUTH-001 §51)
    Idle --> Reconnecting : Missed heartbeat pong
    Reading --> Reconnecting : Missed heartbeat pong
    Typing --> Reconnecting : Missed heartbeat pong
    Away --> Reconnecting : Missed heartbeat pong
    Reconnecting --> Online : Reconnection succeeds (§15.6 Recovery)
    Reconnecting --> Offline : Reconnection attempts exhausted
    Online --> Offline : Client disconnects / closes tab
    Offline --> [*]
```
*Caption: proposed state transitions for the nine-state presence model described above; every transition is triggered by an already-approved connection-lifecycle event (Section 23.1's Upgrade/heartbeat mechanism) or an explicit client-side signal, never a server-inferred business rule requiring new backend logic beyond signal relay.*

### 15.3 Presence Ownership

Consistent with Section 8.2's platform-wide principle that Redis is a rebuildable delivery/cache layer, never a second source of truth, presence ownership under this proposed model is layered exactly as follows, with no change to which component owns what:

- **The client** is the sole origin of every raw signal (keystroke activity for `Typing`, a visibility/focus API reading for `Idle`, an explicit toggle for `Away`) — the backend never infers a presence state the client did not signal, avoiding any new server-side business logic beyond relay and broadcast.
- **The WebSocket Handler** (`NIBLAN-BE-ARCH-001` Section 42.1) is the transport-layer owner that translates a client signal into the single already-approved `presence_update` frame type and validates the sending connection's room membership before relay, identical to its existing responsibility for chat frames (Section 23.1).
- **Redis** — specifically the `niblan:room:presence:{room_id}` HSET already cited in Section 37 (`NIBLAN-BE-ARCH-001` Section 49.3's cache-key table) — is the sole runtime aggregation point for "who is currently in what state," fully rebuildable at any time from currently-registered WebSocket connections plus their most recent signal, per the Caching Philosophy already cited in Section 37 ("no data that cannot be reconstructed from PostgreSQL is allowed to live only in Redis" — presence has no PostgreSQL backing at all, so it is instead reconstructable purely from live connection state, which is the stricter case of the same principle).
- **No module owns a persisted per-member current-presence-state row.** This is unchanged from Section 15's existing approved conclusion.

### 15.4 Presence Synchronization Responsibilities

- The **client** rate-limits its own outbound signal frequency to avoid flooding the channel; a specific frame-level rate limit is not set by this proposal and remains governed by the same open item already logged as OQ-28 (Section 52, per-connection WebSocket message-frame rate limit).
- The **backend** re-validates room membership on every inbound `presence_update` frame, not only at connection time, using the same check already required for `chat_message` frames (Section 17's flow diagram, Step "WS Handler validates room membership").
- **Redis Pub/Sub fan-out** (Section 23.2's existing horizontal-fan-out pattern) is the sole propagation mechanism across pods — no additional synchronization channel is introduced; a presence signal published by any pod reaches every pod subscribed to `niblan:room:{room_id}`, identical in mechanism to chat message fan-out.
- Each pod's **Room Hub** forwards the received frame to its own locally-connected clients, identical to the existing chat fan-out responsibility (Section 23.2's sequence diagram).

### 15.5 Presence Consistency Rules

- **Per-connection last-write-wins:** a given WebSocket connection is the sole author of its own presence state, mirroring the "single-author fields" precedent already established for `rooms.status`/`members.status`/`members.role` in Section 24.1 — there is no multi-author scenario for a single connection's presence, and therefore no conflict-resolution mechanism is required for it.
- **No cross-connection conflict is possible** for a single connection's state, by construction — but an account with multiple simultaneous connections (e.g., a web tab and a mobile app open at once) raises an account-level aggregation question ("is this account present in the room?") that is not resolved by a per-connection model alone. Multi-connection presence aggregation is `[PLACEHOLDER: confirm aggregation rule — e.g., most-active-state-wins across an account's connections — not specified in any approved document]`; logged as a new open item, OQ-ADD-01 (Section 56.4).
- **Eventual consistency across pods:** state visibility to other clients is bounded by Redis Pub/Sub propagation latency, identical to the existing eventual-consistency characterization already given to chat delivery in Section 23.2 — no synchronous cross-pod acknowledgment is proposed or required.

### 15.6 Presence Recovery

On a `Reconnecting → Online` transition, the proposed model resets to a clean `Online` baseline rather than attempting to restore the exact pre-disconnect sub-state (e.g., a connection that was `Typing` when it dropped does not resume as `Typing` on reconnect — it resumes as `Online`, and a fresh `Typing` signal would need to be re-sent by the client if composition is still in progress). This is a deliberate simplification consistent with presence being ephemeral-only (Section 15's core position, restated in Section 15.3): unlike chat message recovery (Section 24.1, where Postgres provides a durable record a reconnecting client can always read via REST), there is no durable store to recover presence sub-state *from* — recovery is "start fresh," not "resume prior state," and this asymmetry between message recovery and presence recovery is intentional, not an oversight.

---

## 16. Reading Session Lifecycle

`reading_rooms.sessions` (`NIBLAN-DBA-SPEC-001` Section 24.4) models scheduled, time-bounded occurrences within a room — "a room can have many sessions, e.g. weekly meetups" (verbatim). It reuses the `reading_rooms_status` enum (Section 12) for its own `status` column.

```mermaid
stateDiagram-v2
    [*] --> scheduled : INSERT reading_rooms.sessions
    scheduled --> active : scheduled_start_at reached / host starts
    active --> ended : scheduled_end_at reached / host ends
    scheduled --> cancelled : Host cancels before start
    ended --> [*]
    cancelled --> [*]
```

### 16.1 Timezone Handling

`sessions.timezone_at_creation varchar(64)` stores the IANA timezone in effect when the session was scheduled. Per `NIBLAN-DBA-SPEC-001` Section 14's platform-wide UTC-storage rule, `scheduled_start_at`/`scheduled_end_at` are stored in UTC (`timestamptz`); `timezone_at_creation` exists specifically so that a session originally scheduled as "7pm every Tuesday" displays correctly to participants even if the room creator's timezone later changes or daylight-saving transitions occur between scheduling and occurrence — this mirrors the identical `timezone_at_creation` pattern already established for `tournaments.tournaments` per `NIBLAN-DBA-SPEC-001` Section 14.

### 16.2 Session vs. Room Status

Because both `rooms.status` and `sessions.status` independently use `reading_rooms_status`, a room can in principle be `active` while a specific session is `scheduled` (not yet started) or `ended` (concluded) — the room stays open across multiple sessions. Whether an `active` room with zero `active` sessions has any distinct real-time behavior (e.g., chat remaining open between scheduled sessions) is `[PLACEHOLDER: confirm room-vs-session status interaction — not specified]`, restated from OQ-08 (Section 52).

---

## 17. Chat / Messaging

`reading_rooms.messages` (`NIBLAN-DBA-SPEC-001` Section 24.4) is the schema's sole approved name for what the Vision Draft calls "Discussions." It is explicitly documented as "a high-volume, append-mostly table" with delivery happening over the WebSocket/Redis Pub/Sub layer, not through Postgres directly (Section 8.2).

```mermaid
flowchart LR
    A["Client sends chat_message frame, §23.3"] --> B["WS Handler validates room membership"]
    B --> C["INSERT reading_rooms.messages"]
    C --> D["PUBLISH niblan:room:{room_id}"]
    D --> E["Broadcast to all subscribed pods/clients"]
```

### 17.1 `message_type` Values

The column is an open `varchar(16)` (default `'text'`), not a closed enum — the schema does not itself restrict which values are valid. The only value asserted as current-state here is `'text'`, matching the column default. Any richer message-type taxonomy (e.g., a system/announcement message type distinct from user chat) is `[PLACEHOLDER: confirm approved message_type value set beyond 'text' — not enumerated in NIBLAN-DBA-SPEC-001]`, logged as OQ-11 (Section 52).

### 17.2 Retention

Per `NIBLAN-DBA-SPEC-001` Section 51 (partitioning strategy), `reading_rooms.messages` is partitioned quarterly per active room "once large," reflecting its documented 300M+ row volume expectation (`NIBLAN-DBA-SPEC-001` Section 61's data-volume table). Per Section 62.2's GDPR handling, on account deletion `reading_rooms.messages` rows are **anonymized, not erased** — `account_id` is replaced with a sentinel "deleted user" account, body retained — because other participants' legitimate interest in the conversational record persisting outweighs full erasure (`NIBLAN-DBA-SPEC-001` Section 62.3's disposition, identical treatment to `shared.comments`).

---

## 18. Shared Reading Progress

No `reading_rooms.*` table stores a room-shared reading-progress vector. `books.reading_progress` (`NIBLAN-BOOKS-001` Section 13) is per-account and owned entirely by the Books module — it is not room-scoped, and no schema column links it to a `room_id`. Whether/how a live room session displays each member's individual progress (broadcasting each member's own `books.reading_progress` position over the room's WebSocket channel, without persisting a room-scoped copy) is architecturally plausible given the existing `books.reading_progress` read path and the `presence_update` message type (Section 15), but is `[PLACEHOLDER: confirm shared reading-progress broadcast mechanism and WebSocket message type — not specified in any approved document]`, logged as OQ-12 (Section 52). No new table or persisted room-progress concept is asserted here.

---

## 19. Collaborative Artifacts (Notes, Highlights, Polls, Announcements) — Reconciliation

Per Section 9's classification, **none** of Collaborative Notes, Shared Highlights, room-anchored Bookmarks, Polls, or Announcements has an approved backing table in `NIBLAN-DBA-SPEC-001` Section 24. This section exists to give these Vision Draft capabilities a single, explicit, consolidated disposition rather than scattering unapproved claims throughout the document.

| Capability | Current State | Path to Approval |
|---|---|---|
| Collaborative Note | Not implemented; no `reading_rooms.notes` table | Requires a `NIBLAN-DBA-SPEC-001` Section 24 schema revision (new table) plus an ADR on real-time conflict handling for concurrent edits (Section 24's Consistency Model gap) |
| Shared Highlight | Not implemented; no `reading_rooms.highlights` table. Personal highlights (`books.highlights`) are private per-account and out of this module's ownership (`NIBLAN-BOOKS-001` §15) | Requires a schema revision and an explicit decision on whether it duplicates or references `books.highlights` |
| Room-anchored Bookmark | Not implemented; personal bookmarks (`books.bookmarks`) are private per-account | Requires a schema revision |
| Live Poll | Not implemented; no `reading_rooms.polls` / `poll_responses` tables | Requires a schema revision; poll results aggregation is a new backend capability, not covered by any current Backend Architecture section |
| Announcement | Not implemented; no dedicated table or `rooms` metadata field for a pinned notice | Could plausibly be modeled as a `messages` row with a distinguished `message_type` (Section 17.1) rather than a new table, but this is a design recommendation, not an approved decision |

Each row above is logged as its own Architectural Decision Candidate in Section 49 (`ADR-CANDIDATE-RR-01` through `ADR-CANDIDATE-RR-05`). None of these capabilities appears anywhere else in this document as though it were current-state architecture; every other section's diagrams and tables are limited to the five approved tables (Section 10).

---

## 20. Roles and Room-Scoped Permissions

Room-scoped roles (`reading_rooms_member_role`: `owner`/`moderator`/`member`) are a **separate authorization dimension** from the platform-wide RBAC roles (`SuperAdmin`/`Admin`/`Creator`/`Reader`, `NIBLAN-AUTH-001` Sections 33–34). A user's platform role determines what they can do across NIBLAN generally (e.g., an `Admin`'s `moderate:chat` platform-level scope); their room role determines what they can do within one specific room. Neither substitutes for the other, and a Reading Rooms authorization check evaluates both independently (Section 34).

| Room Role | Capability Basis |
|---|---|
| `owner` | Full control over the parent `rooms` row (visibility, status transitions per Section 12, `max_members`); the only role that can transfer ownership (Section 12.2); implicitly holds every `moderator` capability |
| `moderator` | Can transition another member's `status` to `'removed'` (Section 22); cannot alter `rooms.visibility` or `status`, and cannot delete the room — these are `[PLACEHOLDER: confirm exact moderator capability boundary — not enumerated in NIBLAN-DBA-SPEC-001, which documents roles but not a permission bitmask]`, logged as OQ-13 (Section 52) |
| `member` | Can post to `messages`, join/leave (`status` → `left`), respond to Sections 14/16's invitation/session mechanics |

A platform `Admin`'s `moderate:chat` scope (`NIBLAN-AUTH-001` Section 34) is understood to grant cross-room moderation capability independent of any room-scoped role — this is a direct application of the already-approved platform RBAC scope, not a new Reading-Rooms-specific grant, and is noted here rather than re-derived.

---

## 21. Privacy / Visibility Model

`reading_rooms_visibility` (`NIBLAN-DBA-SPEC-001` Section 24.3) has exactly three approved values: `public`, `private`, `invite_only`. The Vision Draft's four-tier model is reconciled as follows:

| Vision Draft Tier | Approved Equivalent |
|---|---|
| Public-Discoverable | `public` — subject to Section 31's finding that no search/discovery integration is currently sanctioned; "discoverable" is aspirational pending that gap's resolution |
| Public-Restricted (visible, join requires approval) | Closest approved equivalent is `private` (Section 13.1's join flow: owner/moderator approval required) — not a byte-for-byte match, since `NIBLAN-DBA-SPEC-001` does not distinguish "visible-but-gated" from "hidden-and-gated" |
| Private-Hidden (invite-only, not discoverable) | `invite_only` |
| Enterprise-Enclosed (organization/tenant-scoped) | **Not approved.** `NIBLAN-SAD-001` Section 79's future multi-tenancy (`organization_id`) migration is the only related concept in any source document, and it is itself explicitly Future/V2, not current architecture |

```mermaid
flowchart TD
    V{rooms.visibility} -- public --> Pub["Open join, capacity permitting, §13.1"]
    V -- private --> Priv["Owner/moderator approval required, §13.1"]
    V -- invite_only --> Inv["Valid pending invitation required, §14"]
```

---

## 22. Moderation

Moderation is implemented through the approved `members.status` transition to `'removed'` (Section 13) — there is no separate `reading_rooms.bans` or `reading_rooms.reports` table (Section 9). The Vision Draft's "Automated Shadow Mute" and "Moderator Queue" workflow describes a content-filtering and reporting pipeline with no approved backing infrastructure anywhere in `NIBLAN-DBA-SPEC-001` or `NIBLAN-BE-ARCH-001`.

```mermaid
flowchart TD
    A["Moderator/owner action"] --> B["UPDATE reading_rooms.members SET status = 'removed'"]
    B --> C["WebSocket: member_left frame broadcast, §23.3"]
    C --> D["Client disconnects removed member's active WebSocket session"]
```

### 22.1 What Is and Is Not Approved

- **Approved:** a room `owner`/`moderator` (per Section 20's role capabilities) can remove a member, which is a direct `members.status` update visible immediately via the existing WebSocket broadcast mechanism (Section 23).
- **Not approved / Future:** automated content filtering, a formal report/flag queue, rate-limit-driven auto-muting, and any persisted moderation audit trail beyond whatever general application logging already applies (Section 40) are `[PLACEHOLDER: confirm moderation tooling scope beyond the basic status-removal mechanism — not specified in any approved document]`, logged as OQ-14 (Section 52) and `ADR-CANDIDATE-RR-06` (Section 49).

---

## 23. Real-Time Collaboration & WebSocket Integration

This section is this document's formal completion of the WebSocket message type catalog that `NIBLAN-BE-ARCH-001` Section 42.3 explicitly deferred to "the Reading Rooms Module Specification" (Section 7's second finding).

### 23.1 Connection Lifecycle

Reproduced from `NIBLAN-BE-ARCH-001` Section 42.1 and `NIBLAN-AUTH-001` Section 51 (both Tier 4/4-adjacent, identical content):

```mermaid
sequenceDiagram
    actor Client
    participant WS as WebSocket Handler
    participant Auth as Auth Middleware
    participant Hub as Room Hub
    participant Redis as Redis Pub/Sub
    participant DB as PostgreSQL

    Client->>WS: HTTP Upgrade Request + JWT
    WS->>Auth: Validate JWT
    Auth-->>WS: account_id, session_id
    WS->>DB: Verify room membership (reading_rooms.members)
    WS->>Hub: Register connection (account_id, conn)
    Hub->>Redis: SUBSCRIBE niblan:room:{room_id}
    Note over Client,Redis: Connection established — bidirectional

    loop Heartbeat every 30s
        WS->>Client: Ping frame
        Client->>WS: Pong frame
    end
```

Per `NIBLAN-AUTH-001` Section 51: a 10-second pong timeout drops the socket on failure; each backend pod caps active connections at 50,000 (`NIBLAN-SAD-001` Section 36, Frozen). `NIBLAN-AUTH-001` Section 51 also carries an unresolved open question about mid-session access-token expiry (15 minutes post-connection) that this document does not attempt to resolve — it is that document's open item, cross-referenced here rather than duplicated (Section 52, OQ-15).

### 23.2 Horizontal Fan-Out

Reproduced from `NIBLAN-BE-ARCH-001` Section 42.2: multiple backend pods may each hold connections for the same room; inter-pod fan-out uses Redis Pub/Sub — a message published by any pod to `niblan:room:{room_id}` is received by every pod subscribed to that channel, each of which forwards to its own locally-connected clients.

```mermaid
sequenceDiagram
    autonumber
    actor Member as Room Member
    participant WS as WebSocket Handler (any pod)
    participant DB as reading_rooms.messages
    participant Redis as Redis Pub/Sub
    participant Hub as Room Hub (all pods)

    Member->>WS: chat_message frame
    WS->>DB: INSERT INTO reading_rooms.messages
    WS->>Redis: PUBLISH niblan:room:{room_id}
    Redis-->>Hub: Broadcast to all subscribed pods
    Hub-->>Member: Fan-out to all connected clients on each pod
```

### 23.3 WebSocket Message Type Catalog (Reading Rooms)

Per Section 7's second finding, this table is the authoritative completion of `NIBLAN-BE-ARCH-001` Section 42.3's deferred catalog for the Reading Rooms module. Every message type below either already appears in that section or is a direct, minimal consequence of an already-approved schema/lifecycle fact documented elsewhere in this specification; no type introduces a capability from the Not-Approved list in Section 9.

| Message `type` | Direction | Triggering Schema Event | Approval Status |
|---|---|---|---|
| `chat_message` | Server → clients | `INSERT reading_rooms.messages` (Section 17) | Approved, `NIBLAN-BE-ARCH-001` §42.3 |
| `member_joined` | Server → clients | `INSERT reading_rooms.members` (Section 13.1) | Approved, `NIBLAN-BE-ARCH-001` §42.3 |
| `member_left` | Server → clients | `UPDATE reading_rooms.members SET status IN ('left','removed')` (Sections 13, 22) | Approved, `NIBLAN-BE-ARCH-001` §42.3 |
| `presence_update` | Server → clients | Ephemeral, not schema-backed (Section 15) | Approved, `NIBLAN-BE-ARCH-001` §42.3 |
| `room_ended` | Server → clients | `UPDATE reading_rooms.rooms SET status = 'ended'` (Section 12) | Approved, `NIBLAN-BE-ARCH-001` §42.3 |
| Exact payload schema for each type above | — | — | `[PLACEHOLDER: confirm field-level JSON payload for each message type beyond the single chat_message example in NIBLAN-BE-ARCH-001 §42.3 — not specified]`, logged as OQ-16 |

No additional message types (e.g., a poll-update or note-update frame) are added to this catalog, because their underlying capabilities are Not Approved per Section 9/19.

### 23.4 Frame Schema

Reproduced from `NIBLAN-BE-ARCH-001` Section 42.3, the one concrete example given:

```json
{
  "type": "chat_message",
  "room_id": "018f2c4a-7b3e-7000-8a1e-3f2d9c8b1a44",
  "payload": {
    "message_id": "018f2c4b-...",
    "account_id": "018f2c4a-...",
    "body": "...",
    "sent_at": 1751299200
  }
}
```

---

## 24. Consistency Model

Because no concurrently-editable shared document (Collaborative Notes, Polls) is approved (Section 19), there is no CRDT or Operational-Transformation conflict-resolution requirement in current-state architecture — the Vision Draft's proposal in this area is not reconciled to any approved mechanism because there is nothing yet to reconcile it against.

### 24.1 What Is Approved

- **Message ordering:** `reading_rooms.messages` rows carry a UUIDv7 primary key (`NIBLAN-DBA-SPEC-001` Section 9's platform-wide UUIDv7 convention), which is time-orderable, plus an implicit `created_at` used by `idx_messages_room_id_created_at` (Section 17) for pagination — this provides a durable, database-level total order for chat, independent of WebSocket delivery order.
- **Durability vs. delivery separation:** as already stated in Section 8.2, Postgres is the durable record and Redis Pub/Sub is the delivery path (`NIBLAN-DBA-SPEC-001` Section 24.4) — a client that reconnects after a drop can always recover the authoritative message history via a REST read of `reading_rooms.messages`, independent of whatever it may have missed on the WebSocket channel while disconnected.
- **Single-author fields:** `rooms.status`, `members.status`, and `members.role` are simple last-write-wins columns updated by a single authorizing actor's request (Section 12, Section 20) — there is no concurrent-multi-author scenario for these fields that would require conflict resolution beyond normal database transaction isolation.

### 24.2 What Is Not Determined

Reconnection/offline-recovery UX (whether a client replays missed messages automatically on reconnect, and how far back) is not specified by any approved document; `[PLACEHOLDER: confirm reconnection message-recovery behavior — not specified]`, logged as OQ-17 (Section 52).

---

### 24.3 Event Ordering

Two distinct ordering guarantees already apply and are consolidated here rather than restated as new fact:

- **Within `reading_rooms.messages`:** UUIDv7 primary keys plus `created_at` (Section 24.1) provide a durable, database-level total order for chat, independent of WebSocket delivery order — already established, restated here for completeness of this expanded chapter.
- **Within Outbox-published domain events** (Section 28): `NIBLAN-BE-ARCH-001` Section 36.2's platform-wide Event Guarantees table states events from the same aggregate are published in Outbox insertion order, with the SKIP LOCKED relay mechanism preserving per-`aggregate_id` order. Applied to Reading Rooms once the event(s) recommended in Section 28.1 are catalog-registered, this means multiple events raised by the same `Room` aggregate (e.g., successive membership changes) reach `forest` in the order they were committed — Reading Rooms introduces no ordering behavior beyond this already-approved platform guarantee.

### 24.4 Concurrent Updates

Section 24.1's existing "single-author fields" characterization already covers `rooms.status`, `members.status`, and `members.role`. No `lock_version` or other optimistic-concurrency column is documented for any `reading_rooms.*` table in `NIBLAN-DBA-SPEC-001` Section 24.4 — concurrent update requests against the same row are therefore resolved by standard PostgreSQL transaction commit ordering under the platform's default `READ COMMITTED` isolation level (`NIBLAN-BE-ARCH-001` Section 50.3), not by an application-level conflict check. This is a restatement and precision-narrowing of Section 24.1, not a new mechanism.

### 24.5 Conflict Resolution

Because no concurrently-editable shared artifact is approved for V1 (Section 19's reconciliation — no Collaborative Notes, Polls, or similar), there is currently no scenario in this module's approved scope where two author meaningfully contend for the same logical edit. "Conflict resolution" in the CRDT/Operational-Transformation sense the Vision Draft originally proposed therefore has no applicable target today. Should a genuinely concurrent-editable artifact be approved in the future (Section 19's `ADR-CANDIDATE-RR-01` for a notes table, as one example), that approval would need to carry its own dedicated consistency-model ADR at that time — this document does not pre-select CRDT, Operational Transformation, or any other conflict-resolution technique on that future artifact's behalf, consistent with the Anti-Hallucination Protocol's prohibition on inventing implementation details ahead of an approved need.

### 24.6 Eventual Consistency

Consolidating Section 8.2 and Section 24.1's existing statements into a single explicit characterization: this module provides **strong consistency for durable state**, reachable at any time via a REST read of `reading_rooms.*` tables, and **eventual, at-least-once consistency for real-time notification delivery** over WebSocket/Redis Pub/Sub (`NIBLAN-BE-ARCH-001` Section 36.2's platform-wide at-least-once guarantee, which also governs Outbox-published events per Section 24.3 above). A client that never received a given WebSocket frame (e.g., due to a drop) is never left with corrupted or divergent durable state — only with a delayed view of it, correctable by a REST read (Section 24.1).

### 24.7 Offline Synchronization

`NIBLAN-FE-ARCH-001` Section 30, already cited in Section 33, states the frontend "re-fetches room state via REST on reconnect after a drop" — this existing, approved frontend behavior is the currently-available offline-synchronization *capability*. What remains undetermined is the *policy* layered on top of that capability: whether missed chat messages are automatically replayed on reconnect, and how far back such a replay would look. This is unchanged from the existing Open Question OQ-17 (Section 52) — this subsection describes the available mechanism precisely so that OQ-17's eventual resolution has a clear architectural foundation to build on, without itself resolving OQ-17.

### 24.8 Reconnect Recovery

Combining the already-approved heartbeat/timeout mechanism (Section 23.1), the already-approved frontend re-fetch behavior (Section 24.7 above), and the proposed `Reconnecting` presence state (Section 15.2), the architecturally coherent reconnect-recovery sequence is:

```mermaid
flowchart TD
    A["Active WebSocket connection"] --> B{"Pong received within 10s?\nNIBLAN-AUTH-001 §51"}
    B -- Yes --> A
    B -- No --> C["Connection dropped;\npresence → Reconnecting, §15.2"]
    C --> D["Client attempts WebSocket re-Upgrade, §23.1"]
    D --> E{"Re-Upgrade succeeds?"}
    E -- No --> F["Retry with backoff or\npresence → Offline"]
    F --> D
    E -- Yes --> G["Client re-fetches room state via REST, §24.7\nNIBLAN-FE-ARCH-001 §30"]
    G --> H["Presence resets to Online baseline, §15.6\n(not restored to pre-drop sub-state)"]
    H --> A
```
*Caption: the reconnect-recovery flow, composing three already-established mechanisms (heartbeat timeout, WebSocket re-Upgrade, REST re-fetch) with this addendum's proposed presence-reset behavior; no new backend capability is introduced — this diagram illustrates an orchestration of existing, cited architecture.*

### 24.9 Duplicate Event Handling

`NIBLAN-BE-ARCH-001` Section 36.2's platform-wide Event Guarantees table already states Redis Streams consumer groups ensure a given message is delivered to exactly one consumer instance, with the corollary that any consumer of a Reading-Rooms-sourced event (namely `forest`, per Section 28) must itself be idempotent — reprocessing an already-applied event must produce the same result as processing it once. This is a platform-wide discipline this module inherits without modification; Reading Rooms does not currently consume any cross-module event (Sections 29–31 are all Gap/Unknown), so this subsection applies today only to the events this module publishes, and would apply symmetrically to any future consumption once a sanctioned inbound dependency path is approved.

### 24.10 Delayed Event Handling

`NIBLAN-BE-ARCH-001` Section 40.4's Error Handling in Workers already defines the platform-wide behavior for a delayed or failed event: transient infrastructure failures are retried with exponential backoff; permanent failures are not retried and are logged; messages exceeding the configured retry limit move to the Dead Letter Queue stream (`niblan:dlq:<event_type>`). This applies automatically, without any Reading-Rooms-specific modification, once the event(s) recommended in Section 28.1 are formally catalog-registered — this module introduces no bespoke delay-handling behavior of its own.

### 24.11 Session Recovery

"Session" here refers to the underlying authentication session (`auth.sessions`, `session_id`), not the `reading_rooms.sessions` scheduled-occurrence entity (Section 16) — the two share a name coincidentally, and this subsection concerns only the former. A WebSocket reconnect (Section 24.8) performs a fresh Upgrade handshake, which re-validates the current JWT access token at that moment (Section 23.1); if the underlying refresh-token session is still valid, a fresh access token is obtainable via the platform's standard Token Refresh Flow (`NIBLAN-BE-ARCH-001` Section 31.4) before the reconnect attempt proceeds. Reading Rooms therefore has no session-recovery mechanism of its own — it inherits the platform's existing Authentication session/refresh architecture in full, including that architecture's own still-open question about behavior when an access token expires mid-connection (`NIBLAN-AUTH-001` Section 51, already cross-referenced as OQ-15 in Section 23.1/41/52) — this subsection does not resolve OQ-15, it confirms that Session Recovery, as a concept, resolves to that same open item rather than introducing a distinct one.

---

## 25. Books Integration

Reproduced from `NIBLAN-BOOKS-001` Section 27, which already documents this relationship in full from the Books side:

> `reading_rooms.rooms.book_id` is an approved, nullable foreign key to `books.books.id`, with `SET NULL` behavior at the application layer if the referenced book is later archived (`NIBLAN-DBA-SPEC-001` §24.4, §24.7). This is the one place in the entire system where a synchronous foreign key, rather than an Outbox event, is the sanctioned cross-module relationship (`NIBLAN-DBA-SPEC-001` §17) — because room membership in a book-scoped room is a structural, always-consistent fact, not an eventually-consistent side effect.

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

From the Reading Rooms side, this module's only obligation is to accept `book_id` as an optional foreign key at room creation time and to honor Books' `SET NULL` application-layer contract when notified (mechanism for that notification is `[PLACEHOLDER: confirm whether Books' archival-triggered null-out reaches Reading Rooms via a direct application-layer call, an Outbox event, or a scheduled reconciliation job — NIBLAN-BOOKS-001 §27 and NIBLAN-DBA-SPEC-001 §24.7 both describe the *what* but not the *how*]`, logged as OQ-18, Section 52). Note also that `NIBLAN-BE-ARCH-001` Section 38.2's authoritative Event Catalog has no `book.archived` event — if the mechanism turns out to be Outbox-based, that event must first be added to the catalog, consistent with Section 7's second finding about `reading_rooms`'s own missing catalog entries.

A book-scoped room never mutates the underlying `books.books` row, and Reading Rooms never reads `books.chapters`/`books.reading_progress` directly — any book content displayed inside a room UI is fetched via the Books module's own read path (`NIBLAN-BOOKS-001` Section 12), not duplicated into `reading_rooms.*`.

---

## 26. Articles Integration

Per Section 9's reconciliation and Architecture Conflict **AC-05** (already fully documented from the Articles side in `NIBLAN-ARTICLES-001` Section 27 and logged there as OQ-06): **there is no structural relationship between Reading Rooms and Articles.** `reading_rooms.rooms` has a `book_id` foreign key but no `article_id` foreign key.

```mermaid
erDiagram
    READING_ROOMS_ROOMS {
        uuid id PK
        varchar title
        uuid book_id FK "exists"
    }
```
*Caption: absence diagram, reproduced from `NIBLAN-ARTICLES-001` Section 27 — the `book_id` column is shown specifically to contrast with the fact that no equivalent `article_id` column exists.*

A Reading Room can informally discuss an article (participants share a URL, the room title names the article), but this module has zero database-level obligation toward the Articles module, and no code path in this module reads `articles.articles` or `shared.comments`. `NIBLAN-ARTICLES-001` Section 27 already logs `ADR-CANDIDATE-ARTICLES-09` (add an optional `article_id` FK mirroring `book_id`) as the recommended path if this gap is to be closed; this document defers to that ADR candidate rather than proposing a competing one, and cross-references it here as OQ-06 (shared with `NIBLAN-ARTICLES-001`, restated in Section 52).

---

## 27. Authentication Integration

Reading Rooms depends on `auth` via a **Sync (narrow)** path (`NIBLAN-BE-ARCH-001` Section 70.2) — its `application` layer imports only the Auth module's service interface, never its internals. This is used in exactly two places:

1. **REST request authorization:** standard per-request JWT validation, identical in mechanism to every other authenticated NIBLAN endpoint (`NIBLAN-AUTH-001` Section 38).
2. **WebSocket Upgrade authorization:** JWT validated once, at the HTTP Upgrade request (Section 23.1), yielding `account_id`/`session_id` used to verify room membership before the connection is registered.

Reading Rooms also depends on `users` via a **Sync (narrow)** path (`NIBLAN-BE-ARCH-001` Section 70.2), used to resolve display-relevant profile data (e.g., a member's display name/avatar shown in the member list or chat) — the exact fields read are `[PLACEHOLDER: confirm which users.profiles fields Reading Rooms reads — not specified in any approved document]`, logged as OQ-19 (Section 52).

Platform-wide account-suspension handling (`account.suspended` event, `NIBLAN-BE-ARCH-001` §38.2, consumed by "All modules (session revocation)") applies to Reading Rooms identically to every other module: an actively-connected suspended account's WebSocket session is terminated as part of the general session-revocation mechanism, not via any Reading-Rooms-specific handling.

---

## 28. Knowledge Forest / Knowledge Score Integration

`NIBLAN-BE-ARCH-001` Section 70.2 approves `forest` consuming Outbox events **from** `reading_rooms` ("Async (Outbox in)" on the `forest` row, `reading_rooms` column) — this is a sanctioned, approved dependency direction. However, per Section 7's second finding, **no `reading_rooms.*` event currently appears in the authoritative Event Catalog** (`NIBLAN-BE-ARCH-001` Section 38.2's "Initial Set").

```mermaid
flowchart LR
    RR["reading_rooms module"] -->|"Outbox event (name pending catalog registration)"| Forest["forest module — Owner of knowledge_forest.ledger"]
```

### 28.1 Recommended Event (Not Yet Catalog-Registered)

Consistent with `knowledge_score_source_type`'s existing enum pattern (`NIBLAN-BOOKS-001` Section 25's citation of `NIBLAN-DBA-SPEC-001` Section 26.3, which already includes a `'book_progress'` value for reading activity), a plausible `reading_rooms`-sourced Knowledge Score trigger is participation in a concluded session (Section 16) — e.g., an event resembling `reading_reading_rooms.session_participated` carrying `{account_id, room_id, session_id}`. This is presented as a **recommendation for the Event Catalog PR** referenced in Section 7, not as an already-approved event; it is not asserted elsewhere in this document as current-state architecture, and its exact name, payload, and whether `knowledge_score_source_type` needs a new enum value are `[PLACEHOLDER: confirm via the NIBLAN-BE-ARCH-001 §38.2 catalog-update PR and a corresponding NIBLAN-DBA-SPEC-001 §26.3 enum-value addition if needed]`, logged as OQ-20 (Section 52).

### 28.2 Module Responsibility Boundary

Per the same pattern already established for Books (`NIBLAN-BOOKS-001` Section 25: "driven by `content.chapter_read`... Books does not calculate reward points"), Reading Rooms' only obligation is to emit the event; it never computes Knowledge Score amounts, level thresholds, or achievement unlock logic — those remain exclusively owned by `forest`/`knowledge score`/`achievements` (`NIBLAN-DBA-SPEC-001` Section 17).

---

## 29. Notifications Integration

**Architecture Resolution (Phase 3 Remediation):** The `reading_rooms` → `notifications` dependency path is now sanctioned. `NIBLAN-BE-ARCH-001` Section 70.2's Inter-Module Dependency Matrix has been updated to include `reading_rooms` as an `Async (Outbox out)` producer to `notifications`.

Reading Rooms publishes the following domain events to `shared.outbox_events`, consumed by the Notifications module:

| Event Name | Trigger | Payload |
|---|---|---|
| `reading_room.member_joined` | A new member joins a room | `{account_id, room_id, member_account_id}` |
| `reading_room.member_left` | A member leaves or is removed | `{account_id, room_id, member_account_id}` |
| `reading_room.invitation_created` | A room invitation is sent | `{account_id, room_id, invitee_account_id}` |
| `reading_room.invitation_accepted` | An invitation is accepted | `{account_id, room_id, invitee_account_id}` |
| `reading_room.session_started` | A scheduled session begins | `{account_id, room_id, session_id}` |
| `reading_room.session_ended` | A scheduled session concludes | `{account_id, room_id, session_id}` |
| `reading_room.room_ended` | A room is closed by owner | `{account_id, room_id}` |

> **Cross-reference:** These events are catalog-registered in `NIBLAN-NOTIFY-001` Section 2 (Event Catalog) as N-015 through N-016 (session lifecycle) and N-035 through N-040 (membership/invitation/room lifecycle). `NIBLAN-DBA-SPEC-001` Section 24.6's flow diagram ("Notification: notify room moderators") is now satisfied via `reading_room.member_joined`.

---

## 30. AI Integration

Reproduced verbatim in substance from `NIBLAN-AI-001` Section 53, which already establishes this as Unknown from the AI System's side:

> The Reading Rooms module's integration with the AI system is not established by any approved source document beyond the general bounded-context relationship. No `reading_rooms.*` table is listed as a source for `ai.embeddings`. No conversational AI capability is currently defined as being "in-room" (i.e., accessible within a live Reading Room session).

From the Reading Rooms side, this document adds: `NIBLAN-BE-ARCH-001` Section 70.2's dependency matrix has no `reading_rooms` → `ai` cell, consistent with `NIBLAN-AI-001`'s finding — this is not a contradiction between the two documents, it is the same gap independently confirmed from both directions. `reading_rooms.messages` are anonymized rather than erased on account deletion (Section 17.2), which `NIBLAN-AI-001` Section 53 already notes "implies they have community value" without that implying AI-context use.

**Disposition:** this document does not define an in-room "Ask AI" capability (Section 9's classification: Unknown — ADR Required). If pursued, `NIBLAN-AI-001`'s own recommendation — `ADR-AI-014`, "Reading Rooms AI Integration Scope," Low priority, "Design after Reading Rooms v1 is stable; scope to room-context question answering" (`NIBLAN-AI-001` Section 53's ADR table) — is adopted here as this document's position as well, rather than proposing a competing scope. Logged as OQ-21 (Section 52), shared with `NIBLAN-AI-001` OQ-08.

---

## 31. Search Integration

`NIBLAN-BE-ARCH-001` Section 70.2's `search` row lists `Read (sanctioned)` dependencies only on `books`, `articles`, and `podcasts` — there is no `reading_rooms` entry. This means **public room discoverability (Section 21's `public` visibility tier) has no approved indexing path** — a `public` room is not currently guaranteed to appear in any search/discovery surface; `public` currently governs join-eligibility only (Section 13.1), not findability.

**Recommended action:** a PR to `NIBLAN-BE-ARCH-001` Section 70.2 adding a `search` → `reading_rooms` `Read (sanctioned)` cell (mirroring the existing pattern for Books/Articles/Podcasts), enabling `public`-visibility rooms to be indexed. Logged as OQ-04 (Section 52) and `ADR-CANDIDATE-RR-08`.

---

## 32. Backend Responsibilities

- Enforce every invariant in Sections 12.2, 13, and 14.1 at the application-service layer, in addition to whatever the database's own constraints (`chk_rooms_max_members_positive`, `uq_members_room_account`) already guarantee.
- Own the WebSocket connection lifecycle for Reading Rooms (Section 23.1–23.2), including JWT validation at Upgrade, room-membership verification before registering a connection, and heartbeat/timeout enforcement.
- Publish the domain event(s) recommended in Section 28.1 once formally registered in `NIBLAN-BE-ARCH-001` Section 38.2, using the same `shared.outbox_events` transactional-outbox mechanism as every other module (`NIBLAN-BE-ARCH-001` Section 38.1).
- Maintain the `niblan:room:presence:{room_id}` Redis HSET (`NIBLAN-BE-ARCH-001` Section 49.3) as the live-member-count/presence cache described in Section 15, understanding it as ephemeral and rebuildable, never as a second source of truth for `reading_rooms.members`.
- Expose REST endpoints for room CRUD, membership management, invitation issuance/response, and session scheduling, following the platform's kebab-case plural-noun convention (`/api/v1/reading-rooms`, `NIBLAN-BE-ARCH-001` Section 33's citation of `NIBLAN-SAD-001` Section 32) — concrete endpoint paths beyond this convention are `[PLACEHOLDER: confirm complete endpoint catalog — pending a Tier 7 API Reference, consistent with the same gap already logged in NIBLAN-FE-ARCH-001 Section 46, OQ-02]`, logged as OQ-22 (Section 52).

## 33. Frontend Responsibilities

`NIBLAN-FE-ARCH-001` (Tier 5, Approved) Section 30 already defines the frontend's Reading Rooms WebSocket integration in detail — this section cross-references rather than restates it, and adds only what this document's schema-grounding work (Sections 9, 19, 23) changes about that prior description.

- Per `NIBLAN-FE-ARCH-001` Section 30, the frontend opens a WebSocket connection only when a Reading Room Client Component mounts, closes it on unmount, implements the same 30-second heartbeat contract as the backend, and re-fetches room state via REST on reconnect after a drop.
- **Correction/narrowing relative to `NIBLAN-FE-ARCH-001`'s original Placeholder:** that document's Section 30 left "confirm WebSocket frame payload shapes" as an open Placeholder (its OQ-08/OQ-10). Section 23.3 of this document now supplies the confirmed message *type* catalog (`chat_message`, `member_joined`, `member_left`, `presence_update`, `room_ended`) — the frontend should build its WebSocket client's message-type switch around exactly these five, and must not build UI for any richer message type (poll updates, note updates) until Section 19's Not-Approved items are formally reconciled.
- The frontend must not render UI affordances for Collaborative Notes, Shared Highlights, room-anchored Bookmarks, Polls, or Announcements (Section 19) as though they were shipped V1 capabilities; any such UI is explicitly Future/ADR-gated.
- Per Section 20, the frontend evaluates room-scoped role (`owner`/`moderator`/`member`) and platform RBAC role independently when deciding what UI affordances to show a given user in a given room — a `Reader`-role account that is a room `owner` sees owner-level room controls despite having no elevated platform role.

---

## 34. Ownership Rules, Permissions, and Authorization

- **Room row ownership:** `rooms.owner_account_id` denotes the account that created the room; this is distinct from, but expected to be kept consistent with, exactly one `members` row for that account carrying `role = 'owner'` (Section 12.2's Active Owner Invariant). Whether the schema enforces this consistency via a trigger/constraint or purely at the application layer is `[PLACEHOLDER: confirm — NIBLAN-DBA-SPEC-001 §24.4 documents the business rule narratively but names no enforcing trigger]`, logged as OQ-23 (Section 52).
- **Subscription-gated room creation:** `payments.plans.features` (`NIBLAN-DBA-SPEC-001` Section 63's jsonb catalog) includes a `max_reading_rooms` integer field, implying a subscription-plan-tier limit on how many rooms an account may own. However, `NIBLAN-BE-ARCH-001` Section 70.2's dependency matrix has **no `reading_rooms` → `payments` cell** — there is no sanctioned path for the Reading Rooms module to read an account's plan entitlement at room-creation time. This is classified a Major Architecture Conflict (a documented product rule with no approved enforcement path) and logged as OQ-05 (Section 52) and `ADR-CANDIDATE-RR-09`; the recommended action is a PR adding `reading_rooms` → `payments` as a `Sync (narrow)` dependency, mirroring the existing `books` → `payments` pattern (`NIBLAN-BE-ARCH-001` §70.2, `Async (Outbox out)` on that pairing, though the exact path type for this narrower entitlement-check use case may differ and should be decided by the ADR).
- **Standard authorization check order:** every mutating Reading Rooms request first passes platform-level JWT/RBAC authorization (`NIBLAN-AUTH-001` Section 37's Authorization Flow), then room-scoped role authorization (Section 20), following the same two-layer pattern already established for Books (`NIBLAN-BOOKS-001` Section 30).

---

## 35. Validation Rules

Every validation rule below is traceable to a documented column type/constraint (`NIBLAN-DBA-SPEC-001` Section 24.4), following the same discipline `NIBLAN-FE-ARCH-001` Section 26 already requires of client-side validation.

| Field | Rule | Source |
|---|---|---|
| `rooms.title` | Required, ≤ 200 characters | `varchar(200) not null` |
| `rooms.max_members` | Integer, > 0 | `chk_rooms_max_members_positive` |
| `messages.content` | Required, ≤ 2000 characters | `varchar(2000) not null` |
| `(room_id, account_id)` on `members` | Unique — an account cannot hold two membership rows in the same room | `uq_members_room_account` |
| `invitations.expires_at` | Must be in the future at creation time; enforced against at accept-time (Section 14.1) | Business rule layered on `expires_at timestamptz` |

Any validation rule beyond this table (e.g., profanity filtering on `messages.content`, mentioned nowhere in the approved schema) is Not Approved per Section 22.1 and is not asserted here.

---

## 36. Error Handling Responsibilities

Reading Rooms follows the platform-wide error envelope exactly as defined in `NIBLAN-BE-ARCH-001` Section 34/35 (`NIBLAN-SAD-001` Section 48) — no module-specific envelope shape is introduced. Reading-Rooms-specific error conditions map to the existing general-purpose error codes rather than inventing new ones:

| Condition | HTTP Status | Notes |
|---|---|---|
| Room at capacity (`max_members` reached) | `409 Conflict` | Section 13.1's join flow |
| No valid pending invitation for an `invite_only` room | `403 Forbidden` | Section 13.1 |
| Action attempted on an `ended`/`cancelled` room | `409 Conflict` (State Immutability, Section 12) | e.g., posting a message to an `ended` room |
| WebSocket Upgrade with invalid/expired JWT | Connection refused at Upgrade (no HTTP body) | `NIBLAN-AUTH-001` Section 51 |
| WebSocket Upgrade for a non-member attempting to join a room's socket | `403`-equivalent Upgrade refusal | Section 23.1's membership-verification step |

---

## 37. Caching Requirements

Reading Rooms uses two of the platform's approved cache patterns (`NIBLAN-BE-ARCH-001` Section 49.2), and no others:

| Pattern | Application | TTL / Invalidation |
|---|---|---|
| Pub/Sub | Chat fan-out (Section 23.2) and presence broadcast (Section 15) over `niblan:room:{room_id}` | Ephemeral, no TTL — ceases when no subscribers remain |
| Hot counter / HSET | Live member presence set, key `niblan:room:presence:{room_id}` (`NIBLAN-BE-ARCH-001` Section 49.3's cache-key table) | Authoritative in Redis between reconciliations against `reading_rooms.members`; never the sole record of membership (Section 8.2) |

Per `NIBLAN-BE-ARCH-001` Section 49.1's Caching Philosophy ("no data that cannot be reconstructed from PostgreSQL is allowed to live only in Redis"), both patterns above are fully rebuildable: the presence HSET can always be reconciled against `reading_rooms.members` plus currently-registered WebSocket connections, and Pub/Sub carries no state at all. Room *metadata* (`rooms.title`, `visibility`, etc.) is not called out with its own cache-aside entry in `NIBLAN-BE-ARCH-001` Section 49.2's table; whether it should follow the same cache-aside pattern already used for book/article metadata is `[PLACEHOLDER: confirm — not specified]`, logged as OQ-24 (Section 52).

---

## 38. Performance Targets

Per `NIBLAN-BE-ARCH-001` Section 52.1 (itself inheriting from `NIBLAN-SAD-001` Section 51 and `NIBLAN-DBA-SPEC-001` Section 63), the only Reading-Rooms-specific row in the platform's approved Performance Targets table is:

| Operation | P50 Target | P99 Target | Source |
|---|---|---|---|
| WebSocket message round-trip (Reading Rooms) | `[PLACEHOLDER: not yet measured]` | `[PLACEHOLDER: not yet measured]` | `NIBLAN-BE-ARCH-001` §52.1 |

The Vision Draft's specific "100ms" synchronization-latency target is **not approved** — it does not appear in `NIBLAN-BE-ARCH-001` Section 52.1's table, which explicitly marks this row as an unmeasured Placeholder rather than an achieved or committed figure. This document does not restate the Vision Draft's number as though it were approved; the correct disposition is that the target is still to be established via load testing, per `NIBLAN-BE-ARCH-001` Section 52.1's own note, logged as OQ-25 (Section 52). General REST endpoints exposed by this module (room CRUD, invitation issuance) are expected to meet the platform's general API targets (`< 50ms` P50 read / `< 100ms` P50 write, `NIBLAN-BE-ARCH-001` §52.1) absent any Reading-Rooms-specific exception.

---

## 39. Scalability Strategy

- **Stateless connection handling, room-partitioned fan-out:** consistent with `NIBLAN-BE-ARCH-001` Section 42.2, WebSocket connections are held per-pod but fanned out via Redis Pub/Sub keyed by `room_id` — this means horizontal pod scaling does not require room-affinity routing (any pod can serve any room's connections, since fan-out is channel-based, not pod-pinned).
- **Connection cap:** each backend pod caps active WebSocket connections at 50,000 (`NIBLAN-SAD-001` Section 36, Frozen), governed by memory thresholds and `ulimit` settings — this is a platform-wide cap, not Reading-Rooms-specific, but Reading Rooms and live notifications (`NIBLAN-BE-ARCH-001` Section 42) are the only two features that consume it.
- **High-volume table partitioning:** `reading_rooms.messages`, expected to reach 300M+ rows (`NIBLAN-DBA-SPEC-001` Section 61), is partitioned quarterly per active room "once large" (`NIBLAN-DBA-SPEC-001` Section 51) — this is the primary schema-level scalability mechanism for this module.
- **Isolation:** no source document states a per-room resource-isolation guarantee (i.e., that one very active room cannot degrade throughput for unrelated rooms) beyond the general architectural pattern of Redis Pub/Sub channel-based fan-out, which naturally scopes fan-out cost to a channel's own subscriber count. A stronger, explicit isolation guarantee is `[PLACEHOLDER: confirm — not specified]`, logged as OQ-26 (Section 52).

---

## 40. Observability, Metrics, and Logging

### 40.1 Logging

Per `NIBLAN-BE-ARCH-001` Section 45's platform-wide structured-logging standard, Reading Rooms log entries include `room_id`, `account_id`, and (where applicable) `session_id` as structured diagnostic keys, and never include `messages.content` bodies in log output (Section 41's security/privacy discipline applies identically to logging).

### 40.2 Metrics

Consistent with `NIBLAN-BE-ARCH-001` Section 47's platform metrics conventions, Reading-Rooms-relevant metrics include: active concurrent WebSocket connections (module-scoped view of the platform-wide 50,000-per-pod gauge, Section 39), `reading_rooms.rooms` count by `status` (Section 12), message insert rate, and WebSocket connection-establishment/heartbeat-failure rates.

### 40.3 What Is Not Approved

No dedicated `reading_rooms.analytics` aggregation table or pipeline exists (Section 9's classification) — any room-level engagement analytics (active reading durations, annotation rates) described in the Vision Draft would be computed, if at all, from the raw `messages`/`sessions`/`members` tables via ad hoc reporting queries, not a purpose-built aggregation table. This is `[PLACEHOLDER: confirm analytics requirements — not specified in any approved document]`, logged as OQ-27 (Section 52).

---

## 41. Security Considerations

- **WebSocket Upgrade authentication:** identical mechanism to REST JWT validation (Section 23.1, `NIBLAN-AUTH-001` Section 38) — there is no separate WebSocket-specific token format (`NIBLAN-AUTH-001` Section 51's caption).
- **Room-membership gating on connection:** the WebSocket handler verifies `reading_rooms.members` before registering a connection (Section 23.1) — a non-member cannot subscribe to a room's Redis Pub/Sub channel via the WebSocket path, closing off the most direct route to unauthorized message interception.
- **Payload sanitization:** `messages.content` is rendered client-side through React's default JSX escaping (`NIBLAN-FE-ARCH-001` Section 35's XSS mitigation) — this module introduces no `dangerouslySetInnerHTML` usage for chat content, consistent with that document's platform-wide rule.
- **Rate limiting:** general per-account/per-IP API rate limiting (`NIBLAN-AUTH-001` Section 31) applies to Reading Rooms' REST endpoints; a Reading-Rooms-specific per-connection WebSocket message-frame rate limit (to prevent chat-flooding) is `[PLACEHOLDER: confirm frame-level rate limit — not specified in NIBLAN-BE-ARCH-001 or NIBLAN-AUTH-001]`, logged as OQ-28 (Section 52).
- **Mid-session token expiry:** as already noted in Section 23.1, `NIBLAN-AUTH-001` Section 51's open question about WebSocket behavior when the access token expires mid-connection applies directly to Reading Rooms (the module with the only two WebSocket-consuming features). This document does not resolve that question; it is restated here as directly relevant, not duplicated as a new item.

---

## 42. Privacy Considerations

- **Data classification:** `reading_rooms.messages` content is user-generated and falls under the platform's Confidential classification for account-linked content (`NIBLAN-DBA-SPEC-001` Section 60's data-classification scheme, cross-referenced identically to `NIBLAN-FE-ARCH-001` Section 35); it is visible only to current active members of the room it belongs to (`NIBLAN-DBA-SPEC-001` Section 60's access-scope table: "readable only by current active members of that room").
- **GDPR — anonymization, not erasure:** on account deletion, `reading_rooms.messages` rows are anonymized (`account_id` replaced with a sentinel deleted-user account, body retained), not hard-deleted, per `NIBLAN-DBA-SPEC-001` Section 62.3's disposition for content with legitimate third-party interest in persistence — identical treatment to `shared.comments`.
- **Room deletion vs. member deletion:** the soft-delete cascade discipline documented at `NIBLAN-DBA-SPEC-001` Section 12.3 means a soft-deleted room does not hard-delete its `members` rows; the application layer is responsible for cascading the soft-delete state appropriately (Section 12.1's mention of this pattern) rather than relying on a database-level `ON DELETE CASCADE`, which would perform a hard delete.

---

## 43. Compliance Requirements

No Reading-Rooms-specific compliance requirement beyond the platform-wide GDPR/data-retention rules already cited (Section 42) is documented in any approved source. Enterprise/organizational compliance requirements that might apply to a future tenant-scoped room tier (Section 21's "Enterprise-Enclosed" reconciliation) are out of scope for V1, consistent with `NIBLAN-SAD-001` Section 79's future multi-tenancy migration being itself unapproved for the current architecture.

---

## 44. Accessibility Considerations

Per `NIBLAN-FE-ARCH-001` Section 18's platform-wide WCAG 2.1 AA baseline (itself flagged there as an Assumption, not a ratified target — `NIBLAN-FE-ARCH-001` Section 18), Reading Rooms' real-time chat and presence updates are the primary accessibility-relevant surface this module introduces: `NIBLAN-FE-ARCH-001` Section 18 already specifies that WebSocket-delivered content updating without a page navigation (explicitly naming "Reading Room chat messages, real-time notifications") uses `aria-live` regions so screen reader users are notified of new content — this document adds no new requirement beyond that existing citation.

## 45. Internationalization Considerations

`reading_rooms.messages.content` is stored as `varchar`, using the platform's UTF-8 database encoding (`NIBLAN-DBA-SPEC-001` Section 8's platform-wide encoding standard) — no Reading-Rooms-specific i18n table or translation mechanism exists, and none is needed: unlike catalog content (`NIBLAN-BOOKS-001`), chat messages are user-authored in whatever language the author chooses, not a structured, pre-translated content type. Room `title`/`description` are likewise free-text, author-language fields, not linked to `shared.translations` (`NIBLAN-FE-ARCH-001` Section 19's data-layer i18n mechanism applies to catalog/structural content, not user-generated room metadata).

---

## 46. Future Evolution

The following are genuinely future items — distinguished per the Current vs. Planned Feature Rules (Master Prompt Section 26) from the Section 19 items, which are *requested-but-unapproved* rather than *explicitly deferred*. Items here are named as candidates for later architecture work, not restated as near-term commitments:

- **Collaborative document features** (Notes, Highlights, Polls, Announcements — Section 19): each requires its own schema revision and, for genuinely concurrent-editable artifacts, a consistency-model ADR (Section 24) that does not yet need to exist for V1's chat-and-membership scope.
- **Voice/video streaming:** named in the Vision Draft as a future pluggable extension; no source document approves or schedules it. Would require its own infrastructure ADR (transport, provider) before any schema or module-boundary work begins.
- **Enterprise/tenant-scoped rooms:** contingent entirely on `NIBLAN-SAD-001` Section 79's future multi-tenancy migration (`organization_id`) landing first; Reading Rooms' `visibility` enum (Section 21) would need a new value and an `organization_id` scoping column, not a redesign of the existing three tiers.
- **Article-scoped rooms:** contingent on `ADR-CANDIDATE-ARTICLES-09` (Section 26, `NIBLAN-ARTICLES-001` Section 27) adding an `article_id` FK mirroring the existing `book_id` pattern.
- **In-room AI capability:** contingent on `ADR-AI-014` (Section 30, `NIBLAN-AI-001` Section 53), explicitly deferred until "Reading Rooms v1 is stable."
- **Room discovery / search indexing:** contingent on the `search` → `reading_rooms` dependency-matrix gap (Section 31) being closed.

---

## 47. Cross-References

| Reference | Document | Section(s) |
|---|---|---|
| Governing process rules | `NIBLAN-PROMPT-MASTER-001` | 3–4, 9, 12, 19, 21, 22–24, 26, 28, 37, 46–52 |
| Strategic domain classification, WebSocket cap, future multi-tenancy | `NIBLAN-SAD-001` | 25, 36, 79 |
| Canonical schema, enums, retention, GDPR, data classification | `NIBLAN-DBA-SPEC-001` | 8–9, 12.3, 14, 17, 24, 26.3, 51, 60–63 |
| Module boundaries, event catalog, WebSocket architecture, caching, performance | `NIBLAN-BE-ARCH-001` | 33–35, 38.2, 42, 45, 47, 49, 52.1, 70.2 |
| Frontend WebSocket integration, XSS mitigation, accessibility, i18n data layer | `NIBLAN-FE-ARCH-001` | 18–19, 30, 35, 40, 46 |
| JWT/RBAC, WebSocket authentication, roles | `NIBLAN-AUTH-001` | 33–34, 37–38, 51 |
| Books integration (Reading Rooms FK), reading progress, knowledge score source types | `NIBLAN-BOOKS-001` | 13, 25, 27, 30 |
| Articles integration absence, AC-05 | `NIBLAN-ARTICLES-001` | 7, 27 |
| AI integration Unknown, ADR-AI-014 | `NIBLAN-AI-001` | 53 |
| Not-yet-written, forward-referenced documents | `NIBLAN-API-SPEC-001` (Tier 7, does not yet exist) | n/a |

---

## 48. Glossary

| Term | Definition |
|---|---|
| Room | The `reading_rooms.rooms` aggregate root; a bounded, optionally book-scoped virtual space for real-time collaboration (Section 10.1). |
| Member | An account with a row in `reading_rooms.members` for a given room, carrying a room-scoped `role` and `status` (Section 13). This is distinct from the platform's general concept of a registered user/account. |
| Room-Scoped Role | `owner`/`moderator`/`member` — authorization within one specific room, independent of platform-wide RBAC role (Section 20). |
| Session | A scheduled, time-bounded occurrence within a room (`reading_rooms.sessions`), distinct from the room's own overall lifecycle status (Section 16). |
| Presence | The ephemeral, WebSocket-delivered online/activity signal for a connected member; not a persisted database entity (Section 15). |
| Outbox Event | The transactional-outbox mechanism (`NIBLAN-BE-ARCH-001` Section 38.1) by which this module would publish domain events for other modules (notably `forest`) to consume, pending catalog registration (Section 28). |
| Vision Draft | The supplied conceptual feature description for Reading Rooms used as an input to this document's generation, treated as product intent rather than approved architecture (Section 7). |
| Notification Event | Domain events published by Reading Rooms to `shared.outbox_events` for delivery by the Notifications module (Section 29). |
| Article-Scoped Room | A room linked to an article via `reading_rooms.rooms.article_id` (`NIBLAN-DBA-SPEC-001` §24.4), enabling article-focused discussion. |

Per `NIBLAN-BOOKS-001` Section 45's precedent, terms already defined in `NIBLAN-DBA-SPEC-001` Appendix F are not redefined here; this glossary is scoped to Reading-Rooms-specific and this-document-specific terminology only.

---

## 49. Architecture Decision References

### Existing ADRs / ADR Candidates Relied Upon

| Reference | Decision Needed | Raised In |
|---|---|---|
| `ADR-AI-014` (from `NIBLAN-AI-001`) | Reading Rooms AI Integration Scope | Section 30 |
| `ADR-CANDIDATE-ARTICLES-09` (from `NIBLAN-ARTICLES-001`) | Add `article_id` FK to `reading_rooms.rooms` | **RESOLVED** — `article_id` added in `NIBLAN-DBA-SPEC-001` §24.4 (Phase 3 remediation). |

### New ADR Candidates Raised By This Document

| Recommended ADR | Decision Needed | Raised In |
|---|---|---|
| `ADR-CANDIDATE-RR-01` | Approve a `reading_rooms.notes` table and concurrency model | Section 19 |
| `ADR-CANDIDATE-RR-02` | Approve a `reading_rooms.highlights` table and its relationship (if any) to `books.highlights` | Section 19 |
| `ADR-CANDIDATE-RR-03` | Approve a room-anchored bookmark concept | Section 19 |
| `ADR-CANDIDATE-RR-04` | Approve `reading_rooms.polls`/`poll_responses` tables | Section 19 |
| `ADR-CANDIDATE-RR-05` | Approve an announcement mechanism (dedicated table vs. distinguished `message_type`) | Section 19 |
| `ADR-CANDIDATE-RR-06` | Approve moderation tooling scope beyond basic status-removal (reports, auto-mute) | Section 22.1 |
| `ADR-CANDIDATE-RR-07` | Add `reading_rooms` → `notifications` Outbox path and corresponding event(s) | Section 29 |
| `ADR-CANDIDATE-RR-08` | Add `search` → `reading_rooms` Read (sanctioned) path for room discovery | Section 31 |
| `ADR-CANDIDATE-RR-09` | Add `reading_rooms` → `payments` path to enforce `max_reading_rooms` plan entitlement | Section 34 |

---

## 50. Review Checklist

```
- [ ] Document Control block complete and accurate
- [ ] Revision History reflects every substantive change
- [ ] Approval Matrix lists every required sign-off role
- [ ] No fabricated tables, enums, events, or endpoints — every domain-model claim traces to NIBLAN-DBA-SPEC-001 §24 (Master Prompt §21)
- [ ] Every Vision Draft capability is explicitly reconciled in Section 9, not silently adopted or silently dropped
- [ ] Every Assumption, Placeholder, and Open Question explicitly labeled and consolidated (Section 52)
- [ ] Terminology matches the approved schema's enum values, not the Vision Draft's invented state names (Section 12, 14, 21)
- [ ] Every Mermaid diagram matches the prose/tables it illustrates
- [ ] Cross-references point to specific sections of specific documents, not whole documents (Section 47)
- [ ] Every Inter-Module Dependency Matrix gap (notifications, search, ai, payments) is flagged, not silently assumed sanctioned (Sections 29–31, 34)
- [ ] Security- and privacy-relevant content reviewed against retention/GDPR facts already established in NIBLAN-DBA-SPEC-001 (Sections 41–42)
- [ ] WebSocket message type catalog (Section 23.3) does not exceed the five types NIBLAN-BE-ARCH-001 §42.3 approved plus this document's explicit completion of that same catalog
```

---

## 51. Definition of Done

```
- [x] All required structural elements (Master Prompt Section 7) are present
- [x] Zero unlabeled speculative content — every non-sourced claim is an explicit Assumption, Placeholder, or reconciliation entry (Section 9, Section 52)
- [x] Every table is complete (no trailing "...", no "etc." substituting for a finished list)
- [x] Every Mermaid diagram renders valid syntax for its declared diagram type (erDiagram, stateDiagram-v2, flowchart, sequenceDiagram)
- [x] Every cross-reference resolves to a real, named section in a real, named document, or is explicitly flagged as forward-referencing a not-yet-written document (Section 47)
- [x] Module Responsibilities Reconciliation (Section 9) covers every capability named in the supplied Vision Draft
- [x] Architecture Conflict Detection (Section 7) findings are each fully reconciled at their point of use and consolidated in Section 52
```

This document is a **Draft**, version `0.2.0`, consistent with its own version label (unlike the version/status tension flagged in `NIBLAN-FE-ARCH-001` Section 1 — no such tension exists here). It carries 28 Open Questions (Section 52) plus four addendum-specific items (OQ-ADD-01 through OQ-ADD-04, Section 56.4), including four Major Architecture Conflicts (notifications gap, search gap, payments-entitlement gap, and the broader Vision-Draft-vs-schema scope mismatch) that are not yet resolved by ADR. It does not enter the Frozen state (Master Prompt Section 52.1) until the Approval Matrix (Section 3) is fully signed off and these items are resolved.

---

## 52. Open Questions / Assumptions Log

| # | Type | Statement | Section Reference | Resolution Path |
|---|---|---|---|---|
| OQ-01 | Unknown | No Project State Snapshot was supplied for this generation. | Section 7 | Supply a Project State Snapshot on the next revision cycle |
| OQ-02 | Gap (anticipated hand-off) | Reading Rooms domain events implied by `NIBLAN-DBA-SPEC-001` §24.6 and `NIBLAN-BE-ARCH-001` §42.3 are not yet in the authoritative Event Catalog (§38.2). | Section 7, Section 28.1 | PR to `NIBLAN-BE-ARCH-001` §38.2 |
| OQ-03 | Major Architecture Conflict | No sanctioned `reading_rooms` → `notifications` dependency path exists despite a documented need. | Section 7, Section 29 | `ADR-CANDIDATE-RR-07`; PR to `NIBLAN-BE-ARCH-001` §70.2 |
| OQ-04 | Major Architecture Conflict | No sanctioned `search` → `reading_rooms` dependency path exists; public rooms are not indexable. | Section 7, Section 31 | `ADR-CANDIDATE-RR-08`; PR to `NIBLAN-BE-ARCH-001` §70.2 |
| OQ-05 | Major Architecture Conflict | No sanctioned `reading_rooms` → `payments` path to enforce `max_reading_rooms` entitlement. | Section 7, Section 34 | `ADR-CANDIDATE-RR-09`; PR to `NIBLAN-BE-ARCH-001` §70.2 |
| OQ-06 | Architecture Conflict (AC-05, shared with `NIBLAN-ARTICLES-001`) | No `article_id` FK on `reading_rooms.rooms`. | Section 26 | `ADR-CANDIDATE-ARTICLES-09` |
| OQ-07 | Minor Terminology/State Conflict | Vision Draft's four-state room lifecycle (Draft/Active/Suspended/Archived) does not match the approved `reading_rooms_status` enum. | Section 12 | Resolved by this document's use of the canonical enum; no further action needed unless product wants a `suspended`/`archived` state added |
| OQ-08 | Unknown | Interaction between `rooms.status` and `sessions.status` (both using the same enum) is not specified. | Section 12, Section 16.2 | Confirm with schema owner or via a `NIBLAN-DBA-SPEC-001` clarification |
| OQ-09 | Placeholder | Whether re-invitation after removal requires an explicit unban step is not specified. | Section 14.1 | Product/engineering decision |
| OQ-10 | Placeholder | `presence_update` payload schema and any persistence requirement are not specified. | Section 15.1 | Confirm via `ADR-CANDIDATE-RR` process or a Tier 7 API/protocol spec |
| OQ-11 | Placeholder | Approved `message_type` value set beyond `'text'` is not enumerated. | Section 17.1 | Confirm with schema owner |
| OQ-12 | Placeholder | Shared reading-progress broadcast mechanism (if any) is not specified. | Section 18 | Product/engineering decision |
| OQ-13 | Placeholder | Exact `moderator` capability boundary (permission bitmask) is not enumerated. | Section 20 | Confirm with schema/product owner |
| OQ-14 | Placeholder | Moderation tooling scope beyond basic status-removal is not specified. | Section 22.1 | `ADR-CANDIDATE-RR-06` |
| OQ-15 | Cross-referenced (owned by `NIBLAN-AUTH-001`) | WebSocket behavior on mid-session access-token expiry is unresolved. | Section 23.1, Section 41 | See `NIBLAN-AUTH-001` Section 51 |
| OQ-16 | Placeholder | Exact JSON payload for each WebSocket message type beyond the single `chat_message` example is not specified. | Section 23.3 | Tier 7 API/protocol spec |
| OQ-17 | Placeholder | Reconnection/offline message-recovery UX behavior is not specified. | Section 24.2 | Product/engineering decision |
| OQ-18 | Placeholder | Mechanism for Books' archival-triggered `book_id` null-out reaching Reading Rooms is not specified. | Section 25 | Confirm with Books/Backend Architecture owners; may require a new Outbox event |
| OQ-19 | Placeholder | Which `users.profiles` fields Reading Rooms reads is not specified. | Section 27 | Confirm with Users module owner |
| OQ-20 | Placeholder | Exact name/payload of the recommended Knowledge Forest Knowledge Score event, and whether a new `knowledge_score_source_type` value is needed. | Section 28.1 | PR to `NIBLAN-BE-ARCH-001` §38.2 and possibly `NIBLAN-DBA-SPEC-001` §26.3 |
| OQ-21 | Unknown (shared with `NIBLAN-AI-001` OQ-08) | In-room AI integration scope is undetermined. | Section 30 | `ADR-AI-014` |
| OQ-22 | Placeholder | Complete REST endpoint catalog for this module is not yet documented. | Section 32 | Tier 7 API Reference |
| OQ-23 | Placeholder | Whether owner/`members.role='owner'` consistency is trigger-enforced or application-only is not specified. | Section 34 | Confirm with schema owner |
| OQ-24 | Placeholder | Whether room metadata should use the cache-aside pattern is not specified. | Section 37 | Confirm with Backend Architecture owner |
| OQ-25 | Placeholder | WebSocket round-trip latency target is not yet measured. | Section 38 | Establish baseline via load testing once Reading Rooms reaches a testable state (per `NIBLAN-BE-ARCH-001` §52.1) |
| OQ-26 | Placeholder | Explicit per-room resource-isolation guarantee is not specified. | Section 39 | Confirm with Backend Architecture/SRE owners |
| OQ-27 | Placeholder | Room-level analytics requirements are not specified. | Section 40.3 | Product decision |
| OQ-28 | Placeholder | Per-connection WebSocket message-frame rate limit is not specified. | Section 41 | Confirm with Security/Backend Architecture owners |

---

## 53. Appendix

### A. Reconciliation Summary (Vision Draft → Approved Architecture)

A condensed view of Section 9, for quick reference:

| Approved for V1 | Not Approved for V1 (Section 19/46) |
|---|---|
| Room (book-scoped or standalone), 3-tier visibility, 4-state lifecycle | 4-tier privacy including Enterprise-Enclosed |
| Owner/Moderator/Member roles | Observer role |
| Membership (active/removed/left) | Separate "Join Request" state machine distinct from Invitations |
| Invitations (pending/accepted/declined/expired) | — |
| Chat Messages (append-only, WebSocket-delivered) | Collaborative Notes, Shared Highlights, room-anchored Bookmarks |
| Scheduled Sessions | Live Polls, Announcements |
| Ephemeral Presence (WebSocket-only) | Persisted Presence state machine / heatmaps |
| Redis Pub/Sub delivery + Postgres durable record | CRDT / Operational Transformation |
| — | Voice / Video streaming |

### B. Traceability Matrix

| Relationship | Reference | Section/Location |
|---|---|---|
| Parent Document | `NIBLAN-SAD-001` (Tier 2, Frozen) | Sections 25, 36, 79 |
| Parent Document | `NIBLAN-DBA-SPEC-001` (Tier 3, Approved) | Sections 8–9, 12.3, 14, 17, 24, 26.3, 51, 60–63 |
| Parent Document | `NIBLAN-BE-ARCH-001` (Tier 4, Draft) | Sections 33–35, 38.2, 42, 45, 47, 49, 52.1, 70.2 |
| Sibling Document | `NIBLAN-FE-ARCH-001` (Tier 5, Approved) | Sections 18–19, 30, 35, 40, 46 |
| Sibling Document | `NIBLAN-AUTH-001` (Draft) | Sections 33–34, 37–38, 51 |
| Sibling Document | `NIBLAN-BOOKS-001` (Draft) | Sections 13, 25, 27, 30 |
| Sibling Document | `NIBLAN-ARTICLES-001` (Draft) | Sections 7, 27 |
| Sibling Document | `NIBLAN-AI-001` (Draft) | Section 53 |
| Child Document (not yet written) | `NIBLAN-API-SPEC-001` (Tier 7) | Forward-referenced (Section 32, Section 23.3) |
| Related ADR Candidates | `ADR-AI-014`, `ADR-CANDIDATE-ARTICLES-09`, `ADR-CANDIDATE-RR-01` through `RR-09` | Section 49 |

---

## 54. Collaboration Governance

> **Addendum scope note:** This chapter was appended under Revision 0.2.0 (Section 2) as a non-breaking enhancement. It is a governance-framing synthesis of role, authorization, and lifecycle facts already approved elsewhere in this document (principally Sections 8.2, 12.2, 13.2, 20, 22, and 34) — it introduces no new role, permission bitmask, table, column, or enum beyond what those sections already establish. Where a governance concept requested for this chapter (Escalation Model, Governance Lifecycle, Administrative Boundaries) is this chapter's own organizing terminology rather than a term used verbatim in a prior approved document, that is stated explicitly at first use, consistent with the Terminology Consistency Rules (`NIBLAN-PROMPT-MASTER-001` Section 28).

This chapter MUST define the governance model of collaborative reading within a single Reading Room, consolidating already-approved facts into one coherent reference for engineers implementing authorization, moderation, and role-transition logic.

### 54.1 Ownership Hierarchy

Reading Rooms governance operates on two independent hierarchies, evaluated separately for every authorization decision — this is a restatement, not a redefinition, of Section 20's existing position:

```mermaid
flowchart TD
    subgraph Platform["Platform RBAC — NIBLAN-AUTH-001 §33-34"]
        SA["SuperAdmin"] --> AD["Admin"]
        AD --> CR["Creator"]
        CR --> RD["Reader"]
    end
    subgraph Room["Room-Scoped Role — §20"]
        OW["owner"] --> MO["moderator"]
        MO --> ME["member"]
    end
    AD -.->|"moderate:chat scope\ncross-room override, §20, §54.8"| Room
    Platform -.->|"Evaluated independently — a Reader\ncan hold owner in a given room"| Room
```
*Caption: the two authorization hierarchies governing Reading Rooms, reproduced from Section 20's existing rule that platform RBAC role and room-scoped role are evaluated independently — no room-scoped role substitutes for, or is substituted by, a platform role, except for the single explicit override described in Section 54.8.*

### 54.2 Room Owner Responsibilities

Per Section 20 and Section 12.2: full control over the parent `rooms` row, including `visibility` and `status` transitions (Section 12) and `max_members`; the only role that may perform ownership transfer (Section 54.7); the only role that may delegate the `moderator` role (Section 54.6); implicitly holds every capability `moderator` holds (Section 54.5). The Active Owner Invariant (Section 12.2) binds this responsibility structurally: a room may never reach a state with zero active `owner`-role members while remaining `active` — the room is auto-`ended` instead, never left ownerless.

### 54.3 Moderator Responsibilities

Per Section 20 and Section 22: may transition another member's `status` to `'removed'` (a moderation action, Section 22); may not alter `rooms.visibility` or `status`, and may not delete the room. The precise, granular boundary of moderator capability beyond these two facts (i.e., a full permission bitmask) is not enumerated in `NIBLAN-DBA-SPEC-001` — this is the existing Open Question OQ-13 (Section 52), restated here rather than resolved, since resolving it would require inventing a permission structure not present in any approved document.

### 54.4 Member Responsibilities

Per Section 20: post to `messages` (Section 17); transition their own membership `status` to `'left'` (Section 13); respond to invitations (Section 14) and sessions (Section 16) directed at them. A `member` holds no authority over any other account's membership, role, or the room's own state.

### 54.5 Permission Inheritance

Section 20 states plainly that `owner` "implicitly holds every `moderator` capability." This chapter formalizes that as a strict superset relationship — `owner` ⊇ `moderator` ⊇ `member` — without introducing a granular permission bitmask to enumerate the exact boundary of that superset relationship beyond what Sections 54.2–54.4 already state; the unenumerated boundary remains OQ-13, not resolved by this restatement.

### 54.6 Delegation Rules

Per Section 13.2: an `owner` may promote a `member` to `moderator`, or demote a `moderator` back to `member`. This is stated in the source section as an owner-performed action specifically ("an owner may promote…"); no approved document grants a `moderator` the authority to delegate the `moderator` role to another member — delegation of room-scoped role is therefore an owner-exclusive operation, with no further sub-delegation permitted under current approved architecture.

### 54.7 Ownership Transfer

Per Section 12.2's Active Owner Invariant: ownership transfer (changing which member holds `owner`) is an explicit application-layer operation, never an implicit side effect of the last owner leaving. Per Section 34: whether `rooms.owner_account_id` and the corresponding `members.role = 'owner'` row are kept consistent by a database trigger/constraint or by application logic alone is not specified in `NIBLAN-DBA-SPEC-001` Section 24.4, which documents the business rule narratively but names no enforcing mechanism — this is the existing Open Question OQ-23 (Section 52), restated here in its governance context rather than resolved.

### 54.8 Escalation Model

"Escalation Model" is this chapter's organizing term for a fact already stated in Section 20's closing paragraph: a platform `Admin`'s `moderate:chat` scope (`NIBLAN-AUTH-001` Section 34) grants cross-room moderation capability independent of any room-scoped role held (or not held) by that Admin in a given room. This is the one point in the governance model where the platform-RBAC hierarchy reaches directly into a specific room without going through the room-scoped role hierarchy at all — an escalation path from room-level governance to platform-level governance, available regardless of which room-scoped role, if any, the escalating Admin account holds. This chapter does not expand what a `moderate:chat`-scoped Admin may do beyond what Section 20 already states (moderation capability); a broader claim (e.g., that platform Admin can alter room `visibility` or perform ownership transfer) is not supported by any approved document and is not asserted here.

### 54.9 Governance Lifecycle

"Governance Lifecycle" is this chapter's organizing term connecting the already-approved Room Lifecycle (Section 12) and Membership Lifecycle (Section 13) state machines to which governance actions are valid at each stage, reusing those exact enum values without modification:

| Room `status` (Section 12) | Governance Actions Valid | Governance Actions Blocked |
|---|---|---|
| `scheduled` | Delegation (54.6), ownership transfer (54.7), moderation (54.3) against existing members | Room-ending actions not yet applicable |
| `active` | Delegation, ownership transfer, moderation — full governance surface | — |
| `ended` | None | All governance actions — Section 36's State Immutability rule (`409 Conflict` on action attempted against an `ended`/`cancelled` room) applies to governance actions exactly as it applies to messaging |
| `cancelled` | None | All governance actions — same State Immutability rule |

*This table introduces no new rule; it cross-references Section 12's existing enum and Section 36's existing State Immutability disposition, organized here specifically for governance-action applicability.*

### 54.10 Administrative Boundaries

Room-scoped governance authority (`owner`/`moderator`, Sections 54.2–54.3) terminates strictly at the edge of the `reading_rooms.*` schema — per Module Boundaries (Section 11), a room `owner` or `moderator` has zero authority over `auth.accounts`, `users.profiles`, or any other module's data, regardless of room-scoped role. Symmetrically, the platform-Admin escalation path (Section 54.8) is itself bounded to the moderation capability Section 20 already grants — it is not a general room-configuration override, and no approved document extends it further.

---

## 55. Reference Architecture

> **Addendum scope note:** This chapter was appended under Revision 0.2.0 (Section 2). It explains why the architecture already documented in this specification (Sections 5–53) and formalized further in Section 54 is recommended as the starting pattern for future collaborative modules. It redefines no existing Reading Rooms architecture — every underlying fact cited below is reused, not restated with new meaning, from the section already named.

### 55.1 Why Reading Rooms Is a Reference Pattern

Reading Rooms occupies the platform's **Core Domain** (Section 8.3, `NIBLAN-SAD-001` Section 25, Frozen) — the classification given to the system's primary differentiators, not a generic supporting feature. Within that classification, this module is the platform's first fully-reconciled specification of a **live, multi-user collaborative space built on top of content owned elsewhere** — a pattern distinct from both pure content management (Books, Articles) and pure knowledge forest (Knowledge Forest). Six architectural properties, each already established and cited elsewhere in this document, make it a suitable template rather than a one-off:

1. **A minimal, reconciled bounded-context shape** (Section 10): one aggregate root (`Room`) plus exactly four dependent entities (`Member`, `Message`, `Session`, `Invitation`), each scoped by a foreign key to the aggregate, never separately addressable — a shape arrived at only after explicitly rejecting a much larger Vision Draft feature set (Section 9), demonstrating the discipline of scoping a collaborative module to what is genuinely needed for V1 rather than what sounds compelling in a product vision.
2. **A dual-hierarchy governance model** (Section 20, formalized in Section 54): platform-wide RBAC and context-scoped role evaluated independently, with exactly one, narrowly-scoped escalation path (Section 54.8) — not a bespoke permission system invented per module.
3. **A durable-record-plus-ephemeral-delivery transport split** (Section 8.2, Section 23): PostgreSQL as the system of record, Redis Pub/Sub and WebSocket as a rebuildable, never-authoritative delivery path — a pattern that generalizes to any real-time collaborative feature, not just chat.
4. **A presence-as-ephemeral principle** (Section 15, Section 15.3): liveness/activity signals are never a second source of truth and are always fully reconstructable from live connection state — a discipline that keeps real-time features from silently accumulating their own shadow persistence layer.
5. **An explicit consistency discipline** (Section 24, Sections 24.3–24.11): at-least-once event delivery with idempotent consumers, retry-then-DLQ for delayed events, REST-recoverable durable state, and — critically — an explicit refusal to pre-select a conflict-resolution technique (e.g., CRDT/OT) ahead of an approved need for one (Section 24.5).
6. **A cross-module integration discipline** (Sections 11, 28–31): Outbox-only side effects, narrow synchronous dependencies used only for structural/identity relationships, and explicit, tabulated Gap-logging (not silent invention) whenever a needed dependency path is not yet sanctioned in `NIBLAN-BE-ARCH-001` Section 70.2's Inter-Module Dependency Matrix.

### 55.2 Illustrative Future Collaborative Modules

The following module names — Communities, Clubs, Study Groups, Team Learning, Cohorts, and Collaborative Courses — are supplied here **purely as illustrative examples of the pattern's applicability**. None of these names appears in `NIBLAN-SAD-001`'s canonical module list, none has an approved bounded context, schema, or backend module boundary, and none is scheduled in any Future Evolution section of any approved document reviewed for this specification. Per the Current vs Planned Feature Rules (`NIBLAN-PROMPT-MASTER-001` Section 26), they are named here strictly as hypothetical applications of an already-approved pattern, not as roadmap commitments — a future module with any of these names, if and when actually proposed, would still require its own full Tier 6 Module Architecture Specification, its own Section 9-equivalent reconciliation against whatever product vision motivates it, and its own schema approval through `NIBLAN-DBA-SPEC-001`'s governance process. This chapter does not shortcut that process for any of them.

### 55.3 Concepts That MUST Be Inherited

A future collaborative module built following this reference architecture MUST inherit the following eight concepts, each cross-referenced to its origin in this document rather than redefined:

| # | Inherited Concept | Origin |
|---|---|---|
| 1 | Minimal aggregate-root-plus-dependent-entities bounded-context shape, arrived at through explicit Vision-vs-Approved reconciliation rather than direct adoption of a product vision | Section 9, Section 10 |
| 2 | Dual-hierarchy governance: platform RBAC and context-scoped role evaluated independently, with any escalation path explicit and narrowly scoped | Section 20, Section 54 |
| 3 | Durable-record-in-Postgres, ephemeral-delivery-via-Redis/WebSocket transport split — the delivery layer is never a second source of truth | Section 8.2, Section 23 |
| 4 | Presence (or any other liveness/activity signal) modeled as fully ephemeral and reconstructable, never persisted as a shadow record | Section 15, Section 15.3 |
| 5 | Explicit consistency-model documentation covering event ordering, duplicate/delayed event handling, and reconnect recovery, composed from already-approved platform guarantees rather than inventing new ones | Section 24, Sections 24.3–24.11 |
| 6 | No conflict-resolution technique (CRDT, OT, or otherwise) selected ahead of an approved need for concurrent multi-author editing | Section 24.5 |
| 7 | Outbox-only cross-module side effects; narrow synchronous dependencies reserved for structural/identity relationships only | Section 11, Section 28 |
| 8 | Explicit, tabulated Gap-logging for any needed but not-yet-sanctioned cross-module dependency, rather than silently assuming or inventing one | Sections 29–31, Section 11's Responsibility Assignment Matrix |

### 55.4 What This Chapter Does Not Do

This chapter does not approve, schedule, or scope any future module; does not add a table, enum, event, or API to Reading Rooms itself; and does not modify the bounded-context definition already given in Section 8.3. It is guidance for how future specification work *should* begin, not a substitute for that work.

---

## 56. Architecture Compliance Matrix

> **Addendum scope note:** This chapter was appended under Revision 0.2.0 (Section 2). It validates this addendum (Sections 54–56 and the Section 15/24 expansions) against the nine reference documents named in the enhancement request, reusing the specific section citations already established and verified throughout this document rather than introducing new, unverified section references. **This matrix validates the addendum's internal consistency and non-conflict with each cited source; it is a self-review artifact under `NIBLAN-PROMPT-MASTER-001` Sections 44–45, not itself an Approval Matrix action under Section 19.** The document's `Draft` status (Section 1) and its 28 pre-existing Open Questions (Section 52) are unaffected by this matrix and are not resolved by it.

### 56.1 Scope

Nine reference documents were checked, matching the enhancement request exactly: the Master Documentation Prompt and the eight sibling/parent specifications named in Section 1's Related Documents table. Compliance is assessed only for the content this addendum adds (Sections 54, 55, 56, and the expansions to Sections 15 and 24) — it is not a re-audit of Sections 5–53's pre-existing content, which is unchanged by this revision.

### 56.2 Summary Compliance Table

| Reference Document | Compliance | Notes |
|---|---|---|
| `NIBLAN-PROMPT-MASTER-001` (Master Documentation Prompt) | Compliant | Versioning (§12), Freeze/Approval (§19), Current-vs-Planned labeling (§26), and Diagram Consistency (§27) rules followed throughout the addendum; one discrepancy in the enhancement request itself is flagged, not silently accepted — see Section 56.3 |
| `NIBLAN-SAD-001` (System Architecture, Tier 2, Frozen) | Compliant | No claim in this addendum contradicts a Frozen decision; Core Domain classification (§25) and WebSocket connection cap (§36) are cited, not altered |
| `NIBLAN-DBA-SPEC-001` (Database Architecture, Tier 3, Approved) | Compliant | No new table, column, or enum introduced; all `reading_rooms_*` enum values used exactly as already approved |
| `NIBLAN-BE-ARCH-001` (Backend Architecture, Tier 4, Draft) | Compliant | Sections 24.3–24.11 are fully derivative of already-approved platform-wide event/worker/transaction guarantees; no new backend capability introduced |
| `NIBLAN-FE-ARCH-001` (Frontend Architecture, Tier 5, nominally 1.0.0 but functionally Draft) | Compliant | Reuses already-approved WebSocket/accessibility citations (§18, §30); that document's own version/status discrepancy is pre-existing and unrelated to this addendum |
| `NIBLAN-AUTH-001` (Authentication, Draft) | Compliant | Session Recovery (§24.11) explicitly defers to, rather than resolves, that document's existing open item on mid-session token expiry |
| `NIBLAN-BOOKS-001` (Books Module, Draft) | Compliant — Not Duplicated | No Books content, chapter, or reading-progress architecture is restated; the `Reading` presence state (§15.2) explicitly does not assert a persisted shared-progress mechanism |
| `NIBLAN-ARTICLES-001` (Articles Module, Draft) | Compliant — Not Duplicated | No Articles architecture restated; the pre-existing structural absence (AC-05, no `article_id` FK) is unaffected |
| `NIBLAN-AI-001` (AI System, Draft) | Compliant — Not Duplicated | No AI capability, in-room or otherwise, is proposed by this addendum; Section 55's Reference Architecture chapter explicitly does not touch the existing Unknown/ADR-Required disposition for in-room AI (§30) |

### 56.3 Detailed Compliance Assessment

| Reference Document | Referenced Sections (this addendum) | Architectural Dependencies | Compliance Status | Open Issues |
|---|---|---|---|---|
| `NIBLAN-PROMPT-MASTER-001` | §12 (Versioning), §19 (Freeze/Approval), §21 (Anti-Hallucination), §26 (Current vs Planned), §27 (Diagram Consistency), §28 (Terminology) | Addendum's own MINOR version bump (0.1.0 → 0.2.0), append-only Revision History, non-destructive section numbering | Compliant | **The enhancement request's cover memo asserted this document "is APPROVED."** This is inconsistent with Section 1, Section 3 (Approval Matrix — all roles Pending), and Section 51 (Definition of Done, 28 open items). The document's `Draft` status and version `0.2.0` (post-addendum) are retained; the discrepancy is recorded here rather than acted upon |
| `NIBLAN-SAD-001` | §25 (Core Domain), §36 (WebSocket cap, Frozen) | §25 underlies Section 55.1's rationale; §36 underlies Section 15.3's transport-ownership statement | Compliant | None new |
| `NIBLAN-DBA-SPEC-001` | §24 (schema), §24.3 (`reading_rooms_status`, `reading_rooms_visibility` enums), §24.4 (business rules) | Section 54's governance chapter reuses `reading_rooms_status`, `reading_rooms_member_role`, `reading_rooms_member_status`, `reading_rooms_visibility` exactly as approved; Section 15.2's presence model explicitly introduces no `reading_rooms.presence` table | Compliant | Pre-existing OQ-08, OQ-09, OQ-11 unaffected, carried forward unchanged |
| `NIBLAN-BE-ARCH-001` | §36.2 (Event Guarantees), §40.4 (Worker Error Handling), §31.4 (Token Refresh Flow), §49.1/49.3 (Caching Philosophy), §42.1–42.3 (WebSocket architecture), §50.3 (Isolation knowledge milestones), §70.2 (Dependency Matrix) | Sections 24.3, 24.9, 24.10, 24.11 are direct applications of these already-approved platform guarantees to Reading Rooms; no new backend mechanism is proposed | Compliant | Pre-existing OQ-02 (event catalog registration pending), OQ-03/04/05 (dependency-matrix gaps) unaffected |
| `NIBLAN-FE-ARCH-001` | §18 (accessibility, `aria-live`), §30 (WebSocket integration) | Section 24.7's Offline Synchronization subsection reuses the already-approved "re-fetch on reconnect" frontend behavior verbatim from §30 | Compliant | That document's own pre-existing version(`1.0.0`)/status(functionally Draft) tension, logged as its own OQ-01, is unrelated to and unaffected by this addendum |
| `NIBLAN-AUTH-001` | §51 (WebSocket auth, heartbeat, pong timeout) | Section 24.11 (Session Recovery) and Section 15.2's `Reconnecting` state both depend on §51's 10-second pong-timeout figure | Compliant | Pre-existing OQ-15 (mid-session token expiry) explicitly deferred to, not resolved by, this addendum |
| `NIBLAN-BOOKS-001` | §13 (reading progress, referenced negatively) | Section 15.2's `Reading` presence state explicitly disclaims any persisted shared-progress mechanism, cross-referencing OQ-12 rather than inventing one | Compliant — Not Duplicated | Pre-existing OQ-18 (book-archival null-out mechanism) unaffected |
| `NIBLAN-ARTICLES-001` | §27 (structural absence, AC-05) | None — this addendum does not touch the Books/Articles boundary | Compliant — Not Duplicated | Pre-existing OQ-06 unaffected |
| `NIBLAN-AI-001` | §53 (Unknown/ADR-Required disposition) | Section 55.4 explicitly states the Reference Architecture chapter does not scope or approve any AI capability | Compliant — Not Duplicated | Pre-existing OQ-21/`ADR-AI-014` unaffected |

### 56.4 Addendum-Specific Open Items

The following items are newly raised by this addendum. They are tracked separately from the base document's OQ-01 through OQ-28 (Section 52, unmodified) to avoid any ambiguity about which items existed before this revision.

| # | Type | Statement | Section Reference | Resolution Path |
|---|---|---|---|---|
| OQ-ADD-01 | Placeholder | The proposed nine-state Presence State Machine (Section 15.2) and its multi-connection aggregation question are not yet schema/catalog-approved; this extends, rather than resolves, existing OQ-10 | Section 15.2, Section 15.5 | A new ADR candidate, `ADR-CANDIDATE-RR-10` ("Approve a Reading Rooms Presence State Machine and update `NIBLAN-BE-ARCH-001` §42.3's `presence_update` payload schema accordingly"), plus a Tier 7 API/protocol spec entry |
| OQ-ADD-02 | Placeholder | The `Speaking` presence state (Section 15.2) has no backing signal source until/unless voice/video capability is separately approved | Section 15.2, Section 46 | Contingent on a future voice/video infrastructure ADR, already named as a Future Evolution item in Section 46; no independent resolution path is proposed here |
| OQ-ADD-03 | Placeholder | Multi-connection-per-account presence aggregation (e.g., simultaneous web and mobile sessions) is unspecified | Section 15.5 | Product/engineering decision; candidate for inclusion in `ADR-CANDIDATE-RR-10` above rather than a separate ADR |
| OQ-ADD-04 | Note (not an open question requiring resolution) | The named illustrative future modules in Section 55.2 (Communities, Clubs, Study Groups, Team Learning, Cohorts, Collaborative Courses) are not approved, scheduled, or named in `NIBLAN-SAD-001`'s canonical module list | Section 55.2 | None required — each would independently enter this same documentation governance process if and when actually proposed |

### 56.5 Final Validation Statement

Per the scope stated in Section 56 and Section 56.1: this matrix confirms the addendum (Sections 54–56, and the expansions to Sections 15 and 24) introduces no fabricated table, enum, event, endpoint, or technology; contradicts no Frozen or Approved decision in any of the nine reviewed reference documents; and duplicates no AI, Authentication, Books, or Articles architecture, consistent with the enhancement request's Final Requirements. It does **not** constitute the document-wide Approval Matrix sign-off required by `NIBLAN-PROMPT-MASTER-001` Section 19 — that remains Section 3's responsibility, entirely unaffected by this addendum, and the document remains `Draft`.

---

*End of NIBLAN Reading Rooms Module Architecture v0.2.0 (Draft — see Document Control, Section 1). Sections 54–56, and the expansions to Sections 15 and 24, were appended under Revision 0.2.0 as a non-breaking enhancement; Sections 1–53 are otherwise unmodified from Revision 0.1.0.*
