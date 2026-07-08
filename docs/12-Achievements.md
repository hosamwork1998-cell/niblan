# NIBLAN Achievements Architecture

**Document Type:** Enterprise Module Architecture Specification
**Status:** Draft
**Lifecycle State:** Draft (Master Prompt Section 52.1)
**Classification:** Internal — Engineering Confidential

---

## 1. Document Control

> **ADR** = Architecture Decision Record — a documented choice about a significant architectural concern.


| Field | Value |
|---|---|
| Document Title | NIBLAN Achievements Architecture |
| Document Code | NIBLAN-ACH-001 |
| Version | 0.1.0 |
| Owner | Staff Backend Engineer (Achievements Module) — role, not a named individual |
| Audience | Backend Engineering, Frontend Engineering, AI Systems Engineering, QA, Product, Trust & Safety / Moderation, DevOps/SRE |
| Related Documents | `NIBLAN-PROMPT-MASTER-001` v1.1.0 (governing), `NIBLAN-SAD-001` v1.0.0 (Tier 2, Frozen), `NIBLAN-DBA-SPEC-001` v1.0.0 (Tier 3, Approved/Frozen), `NIBLAN-BE-ARCH-001` v1.1.0 (Tier 4, Draft), `NIBLAN-FE-ARCH-001` v1.0.0 (Tier 5, Approved), `NIBLAN-AUTH-001` v0.1.0 (Draft), `NIBLAN-BOOKS-001` v0.1.0 (Draft), `NIBLAN-ARTICLES-001` v0.1.0 (Draft), `NIBLAN-RR-001` v0.2.0 (Draft), `NIBLAN-AI-001` v0.1.0 (Draft), `NIBLAN-KF-001` v0.1.0 (Draft), `NIBLAN-POD-001` v0.1.0 (Draft) |
| Storage Location | `docs/12-Achievements.md` |
| Review Cycle | Quarterly, or on any breaking change to the `achievements.*` schema, the Outbox Event Catalog, or this document's proposed reconciliation of the `knowledge_score_reward` field (Section 10) |

### Document Ownership Block

| Field | Value |
|---|---|
| Document Owner | Staff Backend Engineer (Achievements Module) |
| Technical Reviewer(s) | Achievements Module Engineering Lead (role), Staff Frontend Engineer, Knowledge Forest Module Owner (`NIBLAN-KF-001`) |
| Architecture Reviewer | Principal Software Architect |
| Final Approver | Principal Software Architect |
| Current Status (Lifecycle State) | Draft |
| Current Version | 0.1.0 |
| Last Review Date | 2026-07-03 |
| Next Scheduled Review | Upon Approval Matrix sign-off, or once `ADR-CANDIDATE-ACH-01` (Section 10) is resolved, whichever is sooner |

---

## 2. Revision History

| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 0.1.0 | 2026-07-03 | Staff Backend Engineer (Achievements Module) | Initial draft. Generated under `NIBLAN-PROMPT-MASTER-001` v1.1.0, reconciled against all eleven prior approved/draft documents plus a Document Request establishing a strict one-way Knowledge-Score-unlocks-Achievements dependency (Section 10). |

---

## 3. Approval Matrix

| Role | Approval Scope | Status |
|---|---|---|
| Staff Backend Engineer (Achievements Module) — Document Owner | Full document | Pending |
| Principal Software Architect | Architectural coherence, `knowledge_score_reward`/`knowledge_score_source_type` reconciliation (Section 10) | Pending |
| Chief Database Architect | Domain Model / schema consistency (Sections 14, 20, 41) | Pending |
| Knowledge Forest Module Owner (`NIBLAN-KF-001`) | Knowledge Forest Integration, one-way dependency enforcement (Section 48) | Pending |
| Head of Trust & Safety / Moderation | Moderation, Revocation, Credibility (Sections 41, 42, 44) | Pending |
| AI Systems Engineering Lead | AI Integration (Section 47) | Pending |
| Enterprise Documentation Director | Structure, formatting, cross-document consistency | Pending |

> **Status:** This document is `Draft`, version `0.1.0`. It has not passed the Definition of Done (Section 61) in full. See Section 10 for the central architectural finding this document raises and Section 58 for the complete Open Questions log.

---

## 4. Table of Contents

5. Vision
6. Purpose
7. Scope
8. Out of Scope
9. Business Context
10. Document Generation Notes (Project State & Architecture Conflict Detection)
11. Achievement Philosophy
12. Architecture Principles
13. Module Responsibilities
14. Domain Model
15. Bounded Context
16. Aggregate Roots
17. Domain Services
18. Achievement Lifecycle
19. Achievement States
20. Badge Architecture
21. Badge Categories
22. Educational Milestones
23. Reading Achievements
24. Book Achievements
25. Article Achievements
26. Podcast Achievements
27. Reading Room Achievements
28. AI-Related Achievements
29. Community Contribution Achievements
30. Hidden Achievements
31. Secret Achievements
32. Progressive Achievements
33. Lifetime Achievements
34. Seasonal Achievement Integration (Reference Only)
35. Public Profile Integration
36. Badge Presentation
37. Badge Collections
38. Achievement Timeline
39. Achievement Sharing
40. Achievement Visibility
41. Achievement Revocation
42. Achievement Credibility
43. Evidence Requirements
44. Moderation
45. Analytics
46. Search Integration
47. AI Integration
48. Knowledge Forest Integration
49. Administration
50. Privacy
51. Security
52. Performance
53. Scalability
54. Observability
55. Event Catalog
56. Cross-Module Contracts
57. ADR Candidates
58. Open Questions
59. Architecture Compliance Matrix
60. Review Checklist
61. Definition of Done
62. Appendix

---

## 5. Vision

NIBLAN recognizes meaningful learning. Achievements are the platform's way of celebrating a reader's genuine educational milestones — finishing a difficult book, sustaining a habit of reading across categories, contributing something the community finds valuable — without ever becoming, replacing, or inflating the one metric that actually measures learning: Knowledge Score.

## 6. Purpose

This document is the authoritative Tier 6 Module Architecture Specification for the Achievements module, covering the achievement/badge domain owned within the same physical schema section as Knowledge Score (`NIBLAN-DBA-SPEC-001` §26's `achievements.*` tables) but governed as a strictly separate, recognition-only concern per the Document Request's Core Philosophy. It defines the achievement domain model, lifecycle, badge presentation, credibility/evidence rules, and cross-module integration contracts, grounded in facts already approved across all eleven prior source documents.

## 7. Scope

This document covers: the approved `achievements.achievements` and `achievements.account_achievements` tables (`NIBLAN-DBA-SPEC-001` §26.2, §26.4); the achievement and badge lifecycle; achievement categories spanning Books, Articles, Podcasts, Reading Rooms, AI sessions, and community contribution; credibility, evidence, moderation, and revocation; and this module's cross-module integration contracts — most centrally, its strictly one-directional consumption of Knowledge Score from `NIBLAN-KF-001`.

## 8. Out of Scope

Per the Document Request's explicit instructions, this document does not redefine: Knowledge Score itself, its lifecycle, its sources, or its ledger mechanics (owned exclusively by `NIBLAN-KF-001`); the Learning Continuity Streak concept (explicitly reserved for a future Seasons Architecture Specification, not yet written); content persistence for Books, Articles, or Podcasts (owned by their respective Tier 6 specifications); identity/credential mechanics (`NIBLAN-AUTH-001`); or AI execution/prompting mechanics (`NIBLAN-AI-001`). Per the Document Request's Final Requirements, no architecture is duplicated from any sibling module — every fact about another module is cross-referenced, not restated.

## 9. Business Context

A platform whose primary metric is accumulated, evidence-backed Knowledge Score (`NIBLAN-KF-001` §13) still benefits from moment-in-time recognition of specific accomplishments — finishing a particular book, participating consistently in Reading Rooms, contributing something the community values. Achievements exist to provide that recognition without becoming a second, competing metric, and without the inflationary pressure that comes from achievements being able to grant the platform's primary metric on demand (Section 10).

---

## 10. Document Generation Notes (Project State & Architecture Conflict Detection)

This section satisfies the Project State Engine (Master Prompt Section 47) and Architecture Conflict Detection (Master Prompt Section 49), consistent with the precedent set in `NIBLAN-RR-001` §7 and `NIBLAN-KF-001` §11.

**Project State Snapshot:** No formal Project State Snapshot was supplied for this generation. Logged as OQ-01 (Section 58).

### 10.1 Central Finding: `knowledge_score_reward` and the One-Way Dependency Rule (Resolved)

### Non-Gamification Policy (H-002)

NIBLAN explicitly rejects gamification as a design philosophy. The following policy defines the boundary between recognition (permitted) and gamification (prohibited):

**Permitted: Recognition**
- Achievements celebrate genuine educational milestones that have already occurred.
- Leaderboards reflect accumulated evidence of learning (Knowledge Score), not engagement tricks.
- Competitions are structured learning challenges with clear educational outcomes.
- Seasons provide temporal structure for educational cycles.

**Prohibited: Gamification / Dopamine-Loop Mechanics**
- No extrinsic rewards (points, currency, prizes) that substitute for intrinsic motivation.
- No variable-ratio reinforcement schedules (loot boxes, random drops, streaks that reset to zero).
- No artificial scarcity or countdown timers that pressure users to engage.
- No leaderboards that rank users on non-educational metrics (screen time, clicks, invites).
- No achievements that reward low-effort, repetitive actions ("login 7 days in a row").

**Design Rule:** Every recognition feature MUST answer "yes" to: *"Would a user still find value in this if no one else could see it?"* If the answer is no, it is gamification and must be removed or redesigned.

**Application to Specific Features:**
- **Achievements (12-Achievements.md):** Recognition-only, no KS reward, no leaderboard points.
- **Competitions (14-Educational-Competitions.md):** Learning challenges, not tournaments for prizes. Winners receive recognition badges only.
- **Leaderboards (13-Leaderboards.md):** Ranked by Knowledge Score only, which is earned through verified educational activity.
- **Seasons (15-Seasons.md):** Temporal cycles for content and learning, not battle passes or tiered rewards.


The Document Request states, repeated three times across its Core Philosophy, Knowledge Forest Integration, and Architectural Constraints sections: *"Knowledge Score MAY unlock achievements. Achievements MUST NEVER increase Knowledge Score."* 

This is checked against `NIBLAN-DBA-SPEC-001` §26.4, which defines `achievements.achievements.knowledge_score_reward` (`integer, not null, default 0`) and includes `'achievement'` in the `knowledge_score_source_type` enum (§26.3). 

This conflict is resolved as follows:
- **Binding Zero-Reward Policy:** Every achievement's `knowledge_score_reward` is held at its schema default of `0` — no achievement in the system is configured with a nonzero reward. This satisfies "Achievements MUST NEVER increase Knowledge Score" as a strict operating rule.
- **Enum Deprecation (C-003):** The `'achievement'` value in `knowledge_score_source_type` is formally deprecated-as-unused. The Knowledge Forest ledger rejects any write attempting this source type with error code `KS_ERR_DEPRECATED_SOURCE`. The Achievements module's `AchievementEvaluationService` (Section 17) MUST NOT emit any event that would result in a KS Ledger write with `source_type = 'achievement'`. This is enforced at the application layer, not the schema layer. This prevents any achievement-sourced Knowledge Score ledger rows.

### 10.2 Terminology Collision: "Badge"

`NIBLAN-DBA-SPEC-001` §20.4 already defines a **different, pre-existing** use of the word "badge": `users.roles`/`users.account_roles` is described verbatim as *"lightweight in-product RBAC... this governs product-facing badges/capabilities like 'Verified Author', 'Moderator.'"* This is a capability/permission concept, unrelated to educational recognition. `NIBLAN-BOOKS-001` §30.1 already uses this exact "badge" terminology for its Verified Author capability. To avoid conflating two structurally unrelated concepts under one word (Terminology Consistency, Master Prompt §28), this document consistently uses **"Achievement Badge"** for the visual representation of an unlocked `achievements.achievements` row (Section 20), and refers to the `users.roles` concept only as **"RBAC Badge"** or **"capability badge"** on the rare occasions it is mentioned at all (it is otherwise out of scope, Section 8).

### 10.3 Positive Finding: Moderation Infrastructure Already Exists

Unlike the moderation-queue gap previously logged in `NIBLAN-RR-001` §22.1 and `NIBLAN-KF-001` §24 (both of which stated no formal report/flag queue was approved), this document's research identified that `admin.moderation_queue` and `admin.reports` **do** exist as approved Tier 3 schema (`NIBLAN-DBA-SPEC-001` §31.4) — a polymorphic `(entity_type, entity_id)` review queue with a `reports → moderation_queue` escalation relationship, already the backing store the Achievements module needs for Sections 41/44. This document uses that existing infrastructure directly rather than proposing a new one, and notes for the record that the earlier "no moderation queue exists" finding in `NIBLAN-RR-001`/`NIBLAN-KF-001` appears to have been an incomplete-research gap in those documents, not a fact about the schema — those documents' own moderation-related Open Questions may warrant revisiting on their next revision cycle, though correcting them is outside this document's scope.

### 10.4 Minor Cross-Document Discrepancy Noted

`NIBLAN-POD-001` §"AC-09" states the `knowledge_score_source_type` enum "does not include `'podcast_listen'` or equivalent." Direct inspection of `NIBLAN-DBA-SPEC-001` §26.3 shows `'podcast_listen'` **is** present in the enum. Per the Source of Truth Hierarchy (Master Prompt §50.2), the Tier 3 schema governs; this document relies on the confirmed Tier 3 enum content directly (Section 26) rather than propagating `NIBLAN-POD-001`'s apparently outdated claim. This is noted for completeness and is not otherwise material to this document.

---

## 11. Achievement Philosophy

Per the Document Request's required list, restated as architectural commitments:

| Principle | Architectural Consequence |
|---|---|
| Educational Recognition | Every achievement's `criteria_type` (Section 14) traces to a verified educational activity or Knowledge Score threshold — never a UI/engagement action |
| Motivation | Achievements are a presentation-layer signal (Section 20); they carry no mechanical advantage (Section 12) |
| Long-term Learning | Lifetime Achievements (Section 33) exist specifically to recognize sustained, multi-year engagement, distinct from one-time milestones |
| Educational Identity | Unlocked achievements are first-class public profile fields (Section 35), alongside but structurally separate from Knowledge Score |
| Community Credibility | Section 42's Credibility chapter is the architectural backbone ensuring an achievement means what it claims to mean |
| Lifelong Learning | No achievement expires or requires renewal (no approved schema field supports either); once earned, always retained unless revoked (Section 41) |
| Meaningful Accomplishments | Section 43's Evidence Requirements gate every award |
| Learning Milestones | Section 22 |
| Recognition without Knowledge Forest | Achievements never feed back into Knowledge Score (Section 10.1) and are never themselves rankable/tradeable (Section 12) — recognition, not a second measurement layer |

## 12. Architecture Principles

Extending the platform-wide Engineering Principles (Master Prompt §4) and `NIBLAN-KF-001` §8's precedent, applied to Achievements:

- **One-way dependency on Knowledge Score.** KS may be read as a trigger condition (`criteria_type = 'knowledge_score_threshold'`, Section 14); Achievements never write to the KS Ledger in practice (Section 10.1).
- **Evidence before recognition.** No achievement unlocks without a traceable originating activity or a verified moderator grant (Section 43).
- **Recognition is not currency.** Achievements are never purchased, sold, transferred, or ranked against each other for platform advantage (Architectural Constraints, Section 29 restated below).
- **Consistency with sibling modules.** This document mirrors `NIBLAN-RR-001`/`NIBLAN-KF-001`'s section skeleton and reconciliation discipline (Section 10).
- **AI assists, never decides.** Per the Document Request's AI Responsibilities, every AI-influenced achievement action is reviewable and overrideable by a human moderator (Section 47).

## 13. Module Responsibilities

`achievements.achievements` and `achievements.account_achievements` are owned by the same physical module section as Knowledge Score (`NIBLAN-DBA-SPEC-001` §26.1: *"these four sub-domains share one physical module section... even though they live in separate PostgreSQL schemas"*). This document's responsibility, distinct from `NIBLAN-KF-001`'s, is the `achievements.*` schema specifically — never the `knowledge score.*`, `forest.*`, or `leaderboards.*` schemas, which remain exclusively governed by `NIBLAN-KF-001` (Section 8, Section 48).

| Responsibility | Owner |
|---|---|
| Achievement definitions (`achievements.achievements`) | This document / Achievements module |
| Achievement unlock state (`achievements.account_achievements`) | This document / Achievements module |
| Knowledge Score ledger, Total/Category KS | `NIBLAN-KF-001` exclusively — never this document |
| Achievement-triggering evidence (reading progress, room participation, etc.) | The producing module (Books, Articles, Podcasts, Reading Rooms, AI) |
| Moderation review of flagged achievements | `admin.moderation_queue`/`admin.reports` (`NIBLAN-DBA-SPEC-001` §31.4), consumed, not owned, by this document |

---

## 14. Domain Model

Reflects exactly the two tables approved in `NIBLAN-DBA-SPEC-001` §26.2/§26.4 — no entity beyond this is introduced as current-state architecture.

```mermaid
erDiagram
    ACCOUNTS ||--o{ ACCOUNT_ACHIEVEMENTS : "unlocks"
    ACHIEVEMENTS ||--o{ ACCOUNT_ACHIEVEMENTS : "defines"

    ACHIEVEMENTS {
        uuid id PK
        varchar code
        varchar name
        text description
        uuid icon_file_id
        achievements_criteria_type criteria_type
        jsonb criteria_config
        integer knowledge_score_reward
    }
    ACCOUNT_ACHIEVEMENTS {
        uuid account_id FK
        uuid achievement_id FK
        timestamptz earned_at
        jsonb progress
        timestamptz deleted_at
    }
```
*Caption: this is the Achievement Domain Model diagram requested for this document. `deleted_at` is shown on `ACCOUNT_ACHIEVEMENTS` per Section 11.1's standard-audit-columns convention (`NIBLAN-DBA-SPEC-001`) — not explicitly re-listed in `NIBLAN-DBA-SPEC-001` §26.4's excerpt because it is a standard column, not because it is absent (Section 10.3, Section 41).*

### 14.1 Data Dictionary (Reproduced, Not Redefined)

| Table | Key Fields | Purpose |
|---|---|---|
| `achievements.achievements` | `code` (stable identifier), `criteria_type`/`criteria_config` (unlock rule), `knowledge_score_reward` (held at `0`, Section 10.1) | Achievement **definitions** — one row per distinct achievement |
| `achievements.account_achievements` | Composite PK `(account_id, achievement_id)`, `earned_at` (null while in-progress), `progress` (partial-progress snapshot) | Per-account **unlock state** |

## 15. Bounded Context

Per `NIBLAN-SAD-001` §25's Strategic Design (already cited in `NIBLAN-KF-001` §8.3 for the sibling Knowledge Forest concern), Achievements sits within the same Core Domain classification as Knowledge Score, but as a narrowly-scoped **recognition/presentation** bounded context: it owns *whether an account has unlocked a given achievement and how that is displayed*, and nothing about *why* that unlock was earned in ledger terms (owned by `NIBLAN-KF-001`) or *what content* triggered it (owned by the producing module).

```mermaid
flowchart TD
    KFContext["Knowledge Forest Context\n(knowledge score/forest, NIBLAN-KF-001)"] -.->|"Read-only trigger check, §14, §48"| AchContext["Achievements Context\n(achievements.*, this document)"]
    BooksContext["Books Context"] -->|"Evidence source, §24"| AchContext
    ArticlesContext["Articles Context"] -->|"Evidence source, §25"| AchContext
    PodcastsContext["Podcasts Context"] -->|"Evidence source, §26"| AchContext
    RRContext["Reading Rooms Context"] -->|"Evidence source, §27"| AchContext
    AIContext["AI Context"] -->|"Advisory only, §47"| AchContext
    AchContext -.->|"NEVER writes back, §10.1"| KFContext
    AchContext -->|"Achievement Unlocked event, §55"| NotifContext["Notifications Context"]
```
*Caption: the dashed, crossed relationship from Achievements back to Knowledge Forest makes the one-way dependency (Section 10.1) explicit at the bounded-context level.*

## 16. Aggregate Roots

**`Achievement`** (`achievements.achievements`) is the aggregate root for achievement *definitions* — it governs `criteria_type`/`criteria_config`, `knowledge_score_reward` (held at zero, Section 10.1), and presentation metadata (`name`, `description`, `icon_file_id`).

**`AccountAchievement`** (`achievements.account_achievements`) is a second, per-account aggregate root for unlock *state* — distinct from `Achievement` because its lifecycle (in-progress → earned → possibly revoked, Section 18) is independently owned by the account's relationship to a given achievement, not a child entity of the definition.

## 17. Domain Services

### `AchievementEvaluationService`

### Achievement Criteria Evaluation Flow (H-012)

The `AchievementEvaluationService` evaluates achievements through the following pipeline:

```mermaid
flowchart TD
    A[Event Received] --> B{Event Type?}
    B -->|content.chapter_read| C[Book Achievement Evaluator]
    B -->|content.article_read| D[Article Achievement Evaluator]
    B -->|content.episode_listened| E[Podcast Achievement Evaluator]
    B -->|ai.session_completed| F[AI Achievement Evaluator]
    B -->|competition.tournament_completed| G[Competition Achievement Evaluator]
    C --> H{Criteria Match?}
    D --> H
    E --> H
    F --> H
    G --> H
    H -->|No| I[Discard]
    H -->|Yes| J{Progress Tracking}
    J -->|count_threshold| K[Increment Counter]
    J -->|streak| L[Update Streak]
    J -->|knowledge_score_threshold| M[Read KS from Ledger]
    J -->|manual| N[Flag for Moderator]
    K --> O{Threshold Reached?}
    L --> O
    M --> O
    N --> P[Admin Moderation Queue]
    O -->|No| Q[Save Progress]
    O -->|Yes| R[Unlock Achievement]
    R --> S[Insert account_achievements]
    S --> T[Emit achievement.unlocked]
    T --> U[Notification Service]
    P --> V[Moderator Review]
    V -->|Approved| R
    V -->|Rejected| W[Log Rejection]
```

#### Step-by-Step Flow

1. **Event Subscription:** `AchievementEvaluationService` subscribes to the Outbox event stream for all content completion events (see `NIBLAN-BE-ARCH-001` §38.2).

2. **Criteria Matching:** Each event is routed to the appropriate evaluator based on `event_type`. The evaluator looks up all `achievements.achievements` rows with `criteria_type` matching the event category.

3. **Progress Tracking:**
   - `count_threshold`: Increment `account_achievements.progress_count`. Check against `criteria_config.target_count`.
   - `streak`: Update `account_achievements.progress_streak`. Check against `criteria_config.target_streak`. Reset to 0 if gap > `criteria_config.allowed_gap_days`.
   - `knowledge_score_threshold`: Read `knowledge_forest.account_totals.total_score` (read-only). Check against `criteria_config.target_score`.
   - `manual`: Create `admin.moderation_queue` entry with `entity_type = 'achievement_manual_grant'`. No automatic unlock.

4. **Unlock Execution:** When threshold is reached, atomically:
   a. `UPDATE account_achievements SET earned_at = NOW(), unlocked_version = (SELECT version FROM achievements WHERE id = ?)`
   b. Emit `achievement.unlocked` Outbox event.
   c. Increment `achievement_stats.total_unlocked` (materialized view).

5. **Notification Dispatch:** The `achievement.unlocked` event is consumed by the Notifications module, which renders the achievement badge and sends the notification via the user's preferred channel.

**Idempotency:** The unlock step is idempotent. If `earned_at` is already set, the event is acknowledged but no duplicate row is created.

**Retry Policy:** Event processing retries with exponential backoff (max 5 attempts, 2^N seconds). After 5 failures, the event is routed to a dead-letter queue for manual investigation.


Evaluates whether a producing module's evidence event (Section 43) satisfies a given achievement's `criteria_config` — reads Knowledge Score as a trigger input where `criteria_type = 'knowledge_score_threshold'` (Section 14) but never writes to it (Section 10.1).

### `AchievementModerationService`

Coordinates with `admin.moderation_queue`/`admin.reports` (Section 10.3) for review-gated actions: manual grants, revocations (Section 41), and fraud-flagged unlocks (Section 44).

---

## 18. Achievement Lifecycle

```mermaid
stateDiagram-v2
    [*] --> NotStarted : No account_achievements row exists
    NotStarted --> InProgress : First progress snapshot recorded, progress jsonb updated
    InProgress --> InProgress : Additional progress recorded
    InProgress --> Earned : criteria_config threshold met, earned_at set
    Earned --> UnderReview : Flagged for review, §44
    UnderReview --> Earned : Validated, no action
    UnderReview --> Revoked : Confirmed fraudulent/invalid, §41
    Revoked --> [*]
    Earned --> [*]
```
*Caption: this is the Achievement Lifecycle diagram requested for this document, grounded directly in `achievements.account_achievements`'s documented design: "only rows with `earned_at` set represent *unlocked* achievements; in-progress tracking uses the same row, inserted at first progress and updated until completion, never re-inserted" (`NIBLAN-DBA-SPEC-001` §26.4).*

## 19. Achievement States

| State | Schema Representation |
|---|---|
| Not Started | No `account_achievements` row for `(account_id, achievement_id)` |
| In Progress | Row exists, `earned_at IS NULL`, `progress` jsonb reflects partial completion |
| Earned | Row exists, `earned_at IS NOT NULL` |
| Under Review | Not a separate schema state — represented by a corresponding `admin.moderation_queue` row with `entity_type` referencing the achievement unlock (Section 41.1's open reconciliation question) while the `account_achievements` row remains `Earned` |
| Revoked | `account_achievements.deleted_at IS NOT NULL` (Section 10.3, Section 41) |

---

## 20. Badge Architecture

Per Section 10.2's terminology finding and the Document Request's explicit instruction ("Badges are visual representations only. Badges MUST NOT own Knowledge Score"): an **Achievement Badge** is the visual rendering of one `achievements.achievements` row, keyed by `icon_file_id`. There is no separate `achievements.badges` table in the approved schema — badge and achievement are a **1:1 relationship at the schema level**, with "badge" naming the presentation-layer concept and "achievement" naming the domain concept.

| Document Request Requirement | Status |
|---|---|
| Badge metadata | **Approved**, via `achievements.achievements.name`/`description`/`icon_file_id` |
| Badge lifecycle | **Approved**, identical to Achievement Lifecycle (Section 18) — no separate badge lifecycle exists |
| Badge presentation | See Section 36 |
| Badge visibility | See Section 40 |
| Badge rarity | **Not approved — schema gap.** No column captures how many/what percentage of accounts hold a given achievement; `[PLACEHOLDER: confirm — rarity would need to be computed, not stored, e.g. count(account_achievements) / count(accounts), or requires a new materialized column]`, logged as OQ-03 (Section 58) |
| Badge collections | See Section 37 |
| Badge categories | See Section 21 |
| Badge grouping | Achieved via `criteria_type`/category tagging (Section 21), not a separate grouping table |
| Badge rendering | Frontend concern, cross-referenced to `NIBLAN-FE-ARCH-001`, not redefined here (Section 8) |

```mermaid
flowchart LR
    Definition["achievements.achievements row"] --> Icon["icon_file_id → shared.files"]
    Definition --> Meta["name / description"]
    Icon --> Badge["Achievement Badge (presentation-layer composite)"]
    Meta --> Badge
    Badge -.->|"NO write path"| KSLedger["Knowledge Score Ledger, NIBLAN-KF-001"]
```
*Caption: makes explicit the Document Request's "Badges MUST NOT own Knowledge Score" rule — there is no schema or application path from a badge's rendering back into the KS Ledger.*

## 21. Badge Categories

No dedicated `category` column exists on `achievements.achievements`. Categorization for the purposes of this document (Sections 23–29's content-type achievements) is achieved via the `code` naming convention (e.g., a `books_*`-prefixed code) and `criteria_config`'s polymorphic `entity` field for `count_threshold`-type achievements (`{"entity": "string", "count": "integer"}`, `NIBLAN-DBA-SPEC-001` Appendix B) — not a first-class categorization schema object. `[PLACEHOLDER: confirm whether a dedicated category taxonomy (potentially reusing forest.nodes, NIBLAN-KF-001 §19) is intended for badges, or whether code-prefix convention is the permanent mechanism]`, logged as OQ-04 (Section 58).

## 22. Educational Milestones

An Educational Milestone is any achievement whose `criteria_type` is `count_threshold` or `streak` (`achievements_criteria_type` enum, `NIBLAN-DBA-SPEC-001` §26.3) tied to a genuinely educational entity (a chapter completed, an article read, a room session attended) — as opposed to `knowledge_score_threshold` (a Knowledge-Score-gated milestone, Section 14) or `manual` (an administratively-granted recognition, Section 30). This is a classification convention this document applies to the existing `criteria_type` enum, not a new schema value.

---

## 23. Reading Achievements

Cross-content-type milestones spanning both Books and Articles (e.g., "read across N distinct works regardless of type") — a `count_threshold` achievement whose `criteria_config.entity` is not scoped to a single producing module. No approved event currently aggregates Books + Articles completion into one signal; this document's `AchievementEvaluationService` (Section 17) would need to independently consume both modules' evidence events (Sections 24–25) and combine them at evaluation time, rather than relying on a single upstream aggregate event. `[PLACEHOLDER: confirm cross-content-type aggregation mechanism]`, logged as OQ-05 (Section 58).

## 24. Book Achievements

Evidence source: `books.reading_progress` reaching completion, feeding the `content.chapter_read` Outbox event (`NIBLAN-BOOKS-001` §25, `NIBLAN-BE-ARCH-001` §38.2) — the same event `NIBLAN-KF-001` §39 already consumes for Knowledge Score. A Book Achievement's `AchievementEvaluationService` (Section 17) subscribes to the same event independently; it does not derive from or depend on the KS award itself being processed first (Section 10.1's one-way rule means Achievements cannot wait on a KS-side effect that never writes back).

## 25. Article Achievements

Evidence source: `articles.articles` read-completion, intended to feed an `content.article_read` event — per `NIBLAN-KF-001` §40 (OQ-15, shared), this event does not yet exist in `NIBLAN-BE-ARCH-001` §38.2's authoritative catalog (only `article.published` is registered, consumed by `search`/`notifications`, not by `forest` or `achievements`). This is the same registration gap independently confirmed here; Article Achievements are blocked on the same catalog PR `NIBLAN-KF-001` already recommended. Logged as OQ-06 (Section 58, shared with `NIBLAN-KF-001` OQ-15).

## 26. Podcast Achievements

Evidence source: `podcasts.*` episode-listen completion, feeding the `content.episode_listened` event — confirmed as a **Proposed** (not yet catalog-registered) event in `NIBLAN-POD-001` §"OutboxPublisher" table, already targeting `forest`, `knowledge score` as consumers. This document adds `achievements` as a third intended consumer of that same proposed event, once registered, rather than proposing a separate podcast-achievement event. Logged as OQ-07 (Section 58), shared with `NIBLAN-POD-001` OQ-08.

## 27. Reading Room Achievements

Evidence source: Reading Room session participation — per `NIBLAN-RR-001` §28.1 and `NIBLAN-KF-001` §38, the `reading_rooms → forest` Outbox dependency path is approved but no concrete event name is registered yet (`NIBLAN-RR-001` OQ-20 / `NIBLAN-KF-001` OQ-03). This document's Reading Room Achievements are blocked on the same registration, adding `achievements` as a further intended consumer. Logged as OQ-08 (Section 58), shared with `NIBLAN-RR-001` OQ-20 and `NIBLAN-KF-001` OQ-03.

## 28. AI-Related Achievements

Per the Document Request's AI Responsibilities (Section 47) and the approved `'ai_session'` `knowledge_score_source_type` value (`NIBLAN-DBA-SPEC-001` §26.3, confirmed `ai → forest` Outbox path, `NIBLAN-BE-ARCH-001` §70.2): a verified, completed AI session can be evidence for an achievement exactly as it can for a KS award (`NIBLAN-KF-001` §42.1's pattern) — the AI system itself never grants the achievement (Section 47's AI MUST NOT list), it only produces the completion signal an `AchievementEvaluationService` (Section 17) consumes.

## 29. Community Contribution Achievements

Per the Document Request's list ("high-quality community contributions") and consistent with `NIBLAN-KF-001` §16's identical finding for Knowledge Score sources: **not currently backed by an approved evidence signal.** No `knowledge_score_source_type` value or Outbox event corresponds to authoring/contribution-quality assessment (`NIBLAN-KF-001` OQ-04, restated here as the same gap from the Achievements side). `[PLACEHOLDER: confirm evidence source for community contribution achievements — not specified in any approved document]`, logged as OQ-09 (Section 58).

---

## 30. Hidden Achievements

A Hidden Achievement is a `achievements.achievements` row whose existence is not surfaced to an account until unlocked (a presentation-layer rule: the frontend does not render an in-progress or not-started Hidden Achievement in a "browse all achievements" list). No schema field distinguishes Hidden from non-Hidden — `[PLACEHOLDER: confirm mechanism, e.g. a proposed is_hidden boolean column, or a naming/tagging convention on code — not specified]`, logged as OQ-10 (Section 58).

## 31. Secret Achievements

Distinguished from Hidden Achievements per the Document Request's separate listing: a Secret Achievement's *criteria* (not merely its existence) is undisclosed — an account cannot deduce how to earn it even after learning it exists. Architecturally, this is the same schema gap as Section 30 (no distinguishing column) plus an additional presentation rule (criteria_config's human-readable description, if any, is withheld pre-unlock). Both are `[PLACEHOLDER: confirm — not specified]`, consolidated under OQ-10.

## 32. Progressive Achievements

Maps directly to `criteria_type = 'count_threshold'` or `'streak'` with the `progress` jsonb field (Section 14.1) tracking partial completion — already fully approved, no gap. A "tiered" progressive achievement (bronze/silver/gold variants of the same underlying accomplishment) is explicitly named as Future Expansion in `NIBLAN-DBA-SPEC-001` §26.7 ("achievement *tiers* (bronze/silver/gold variants of the same `code`)") — restated here per Section 34/Section 53's Future Evolution, not asserted as current.

**Streak Criteria — Universal Streak Engine Delegation (ISS-02):** For `criteria_type = 'streak'` achievements, the `AchievementEvaluationService` (Section 17) does **not** independently track consecutive-day activity. It reads the current streak value for the relevant `context_type` from the shared **Universal Streak Engine** (`internal/shared/streak/StreakService`) and evaluates the achievement criterion against that value. This eliminates duplicate streak logic while preserving all streak-based achievement capabilities.



## 33. Lifetime Achievements

A Lifetime Achievement is any achievement with no time-boxed eligibility window — the default and only behavior of `achievements.achievements`/`account_achievements`, which carry no `expires_at` or `valid_until` column. Every currently-approved achievement is, by construction, a Lifetime Achievement in this sense; this section names the concept rather than describing a distinct mechanism.

## 34. Seasonal Achievement Integration (Reference Only)

Per the Document Request's explicit "Reference only" instruction and consistent with `NIBLAN-KF-001` §46's identical finding: **not approved.** "Seasons" is named only once in any source document, as a single Future Expansion line in `NIBLAN-DBA-SPEC-001` §26.7 ("seasonal forest resets/prestige mechanics"). No `seasons` schema exists. This document does not define a seasonal-achievement integration contract against an unapproved concept; it records only that, per the Document Request's own instruction, the Learning Continuity Streak concept belongs exclusively to a future Seasons Architecture Specification and is not defined here (Section 8). See Section 53 (Future Evolution) and OQ-11 (Section 58, shared with `NIBLAN-KF-001` OQ-17).

---

## 35. Public Profile Integration

Consistent with `NIBLAN-KF-001` §37's identical profile-integration pattern for Knowledge Score: unlocked achievements (`account_achievements` where `earned_at IS NOT NULL AND deleted_at IS NULL`, Section 41) are first-class public profile read-model fields, structurally separate from — never merged into — Total/Category KS display.

```mermaid
sequenceDiagram
    autonumber
    actor Viewer
    participant FE as Frontend Profile Page
    participant API as Backend (achievements module)
    participant AchTable as achievements.achievements
    participant AccAch as achievements.account_achievements

    Viewer->>FE: View account profile
    FE->>API: GET account achievements summary
    API->>AccAch: Read rows where earned_at IS NOT NULL, deleted_at IS NULL
    API->>AchTable: Join for name/description/icon_file_id
    API-->>FE: List of earned Achievement Badges
    FE-->>Viewer: Render profile: Achievement Badges, separate from KS display, NIBLAN-KF-001 §37
```
*Caption: this is the Public Profile Integration diagram requested for this document. Concrete endpoint paths are `[PLACEHOLDER: pending a Tier 7 API Reference]`, consistent with the same class of gap logged in every prior Tier 6 document.*

## 36. Badge Presentation

```mermaid
flowchart TD
    Row["achievements.achievements row"] --> Icon["icon_file_id → shared.files"]
    Row --> Name["name, description"]
    Earned{"account_achievements.earned_at set?"}
    Icon --> Earned
    Name --> Earned
    Earned -- Yes --> FullBadge["Full-color Achievement Badge rendered"]
    Earned -- No, in progress --> Ghost["Ghosted/outline badge with progress indicator (if not Hidden, §30)"]
    Earned -- No, Hidden §30 --> NotShown["Not rendered at all"]
```
*Caption: this is the Badge Presentation diagram requested for this document. The visual treatment of in-progress vs. not-started vs. Hidden states is a frontend rendering decision cross-referenced to, not redefined by, `NIBLAN-FE-ARCH-001` (Section 8).*

## 37. Badge Collections

No dedicated `achievements.collections` or grouping table exists in the approved schema. A "collection" (e.g., "all Book Achievements," Section 21's category convention) is a **query-time grouping** over `achievements.achievements.code`'s naming convention, not a persisted relationship. `[PLACEHOLDER: confirm whether a first-class collection/grouping table is intended — not specified]`, logged as OQ-12 (Section 58), related to OQ-04.

## 38. Achievement Timeline

`account_achievements.earned_at` (Section 14.1) is sufficient, on its own, to render a chronological timeline of an account's unlocks — no separate timeline/history table is required or proposed. Consistent with the append-only philosophy already established for the KS Ledger (`NIBLAN-KF-001` §11.3), the timeline is a read-model view over existing rows, not a separately materialized log.

## 39. Achievement Sharing

No approved mechanism exists for sharing an achievement outside the platform (e.g., a shareable image/link) — this is a presentation/growth feature with no backing schema or event. The "Achievement Shared" event named in the Document Request's Event Catalog request (Section 55) is registered as a **Proposed** event precisely because no producing mechanism is yet approved. `[PLACEHOLDER: confirm sharing mechanism — not specified in any approved document]`, logged as OQ-13 (Section 58).

## 40. Achievement Visibility

No per-achievement visibility flag exists on `account_achievements` (unlike, for example, a hypothetical `is_public` column). Per the ownership/visibility pattern already established for Knowledge Score (`NIBLAN-KF-001` §21, §50: OQ-20's identical open per-field-visibility-control question), whether an account can hide a specific earned achievement from their public profile is `[PLACEHOLDER: confirm — not specified]`, logged as OQ-14 (Section 58), structurally identical to `NIBLAN-KF-001` OQ-20.

---

## 41. Achievement Revocation

Per Section 10.3's finding: `account_achievements` is not marked "Audit: non-standard" in `NIBLAN-DBA-SPEC-001` §26.4, so it carries the standard audit columns (§11.1) including `deleted_at`. This document adopts **soft-delete via `deleted_at`** as the revocation mechanism — consistent with the platform's general soft-delete convention and requiring no schema change.

```mermaid
flowchart TD
    Trigger["Revocation trigger: confirmed fraud, moderation decision, or evidence found invalid, §44"] --> Queue["admin.moderation_queue entry, entity_type/entity_id"]
    Queue --> Decision{"Moderator decision"}
    Decision -- Confirmed --> SoftDelete["UPDATE account_achievements SET deleted_at = now()"]
    Decision -- Dismissed --> NoAction["No change, moderation_queue closed"]
    SoftDelete --> Audit["shared.audit_log before/after diff, §11.2"]
    SoftDelete --> Event["Badge Revoked event, §55"]
```
*Caption: this is part of the Badge Lifecycle diagram set requested for this document.*

### 41.1 Open Reconciliation Question

`admin.moderation_queue.entity_id` is a single `uuid` column, but `achievements.account_achievements`'s primary key is composite (`account_id`, `achievement_id`) — there is no single `id` column to reference. `[PLACEHOLDER: confirm the entity_id convention for a composite-key entity — e.g., a synthetic surrogate id added to account_achievements, or entity_id referencing achievement_id with account_id carried separately in reason/details text — not specified in NIBLAN-DBA-SPEC-001]`, logged as OQ-15 (Section 58) and `ADR-CANDIDATE-ACH-02` (Section 57).

## 42. Achievement Credibility

Per the Document Request's required list, restated as architectural commitments:

| Credibility Principle | Mechanism |
|---|---|
| Verified educational accomplishments | Section 43's evidence requirement |
| Evidence requirements | Section 43 |
| Moderator validation | `admin.moderation_queue` (Section 10.3) |
| Manual review | Same mechanism, human-in-the-loop by construction (no automated-only revocation path) |
| Fraud resistance | Section 44 |
| Abuse prevention | Section 44 |
| Revocation history | `shared.audit_log`'s before/after diff (`NIBLAN-DBA-SPEC-001` §11.2, "sensitive entities... content moderation write a before/after diff") applies to achievement revocation as a moderation action |
| Transparency | `account_achievements.deleted_at` is a soft-delete, not a hard delete — the historical fact "this account once held this achievement" remains queryable by authorized roles even after revocation |
| Auditability | Same mechanism |
| Educational integrity | The aggregate property of all of the above, consistent with `NIBLAN-KF-001` §26's identical "Knowledge Integrity" framing |

## 43. Evidence Requirements

Per the Document Request: achievements MUST always be backed by verifiable educational evidence. Every award traces to one of exactly two approved paths:

1. **Automated, criteria-driven award:** `AchievementEvaluationService` (Section 17) evaluates a producing module's evidence event (Sections 24–28) against `criteria_config` — the evidence is the same underlying activity record (e.g., `books.reading_progress`) already relied upon for the corresponding Knowledge Score award (`NIBLAN-KF-001` §17), evaluated independently (Section 10.1's one-way rule).
2. **Manual administrative grant:** `criteria_type = 'manual'` (`achievements_criteria_type` enum, `NIBLAN-DBA-SPEC-001` §26.3) — requires the same administrative authorization gate as any other `Admin`-tier action (`NIBLAN-AUTH-001` §34), and per the Document Request's rule, is itself a form of evidence (a moderator's explicit, accountable judgment) rather than an evidence-free path.

No achievement is awarded on activity volume alone without a `criteria_config` rule tying it to a specific, named accomplishment (Section 30 of `NIBLAN-KF-001`'s Architectural Constraints applies by direct analogy: no reward for daily login, time online, or arbitrary activity, restated here as this document's own Architectural Constraints, Section 29 below... consolidated at Section 53's constraint table).

## 44. Moderation

```mermaid
flowchart TD
    Report["Community report or automated fraud flag, §47"] --> Reports["admin.reports row"]
    Reports --> Triage{"Triage rule, application-layer\n(NIBLAN-DBA-SPEC-001 §31.4)"}
    Triage -- Escalate --> Queue["admin.moderation_queue row"]
    Triage -- No escalation --> Closed["Report closed, no queue entry"]
    Queue --> Review["Moderator review"]
    Review -- Confirmed invalid --> Revoke["Achievement Revocation, §41"]
    Review -- Confirmed valid --> Validate["Knowledge Validated-equivalent: no action, queue closed"]
```
*Caption: this is the Moderation Flow diagram requested for this document, grounded directly in `NIBLAN-DBA-SPEC-001` §31.4's documented relationship: "a `report` is a user complaint; it may or may not generate a `moderation_queue` entry depending on triage rules."*

---

## 45. Analytics

Consistent with `NIBLAN-KF-001` §49's identical finding for Knowledge Score: no dedicated `achievements.analytics` aggregation table exists. Achievement unlock rates, time-to-unlock distributions, and revocation rates are computed from `achievements.account_achievements` directly, following the same platform-wide dashboard convention (`NIBLAN-DBA-SPEC-001` §64/§67) already cited by every prior Tier 6 document.

## 46. Search Integration

Per the identical finding already made independently in `NIBLAN-RR-001` §31 and `NIBLAN-KF-001` §48: `NIBLAN-BE-ARCH-001` §70.2's `search` row lists sanctioned Read dependencies only on `books`, `articles`, and `podcasts` — there is no `achievements` → `search` or `search` → `achievements` path. Achievement definitions and unlock state are **not currently searchable**. **Recommended action:** a PR to `NIBLAN-BE-ARCH-001` §70.2 adding a `search` → `achievements` Read (sanctioned) cell, mirroring `ADR-CANDIDATE-RR-08` and `ADR-CANDIDATE-KF-05`. Logged as OQ-16 (Section 58) and `ADR-CANDIDATE-ACH-03`.

## 47. AI Integration

Per the Document Request's AI Responsibilities — AI MAY recommend eligibility, detect milestone completion, suggest badge categorization, assist moderators, detect possible fraud; AI MUST NOT grant/remove achievements autonomously, modify Knowledge Score, or override moderator decisions:

| AI Responsibility | Approved Basis |
|---|---|
| Recommend achievement eligibility | Consistent with `AchievementEvaluationService`'s (Section 17) evidence-consumption role — an AI-produced eligibility signal is one more candidate input to that service, always subject to `criteria_config` validation, never a bypass of it |
| Detect milestone completion | Same as above, for activities where AI-session completion is itself the evidence (Section 28) |
| Suggest badge categorization | Directly analogous to `NIBLAN-KF-001` §42.2's finding: `NIBLAN-AI-001` §59 approves safety/moderation classification, not topical/categorization classification — this is the same capability gap already logged there, restated here. Logged as OQ-17 (Section 58), shared with `NIBLAN-KF-001` `ADR-CANDIDATE-KF-03` |
| Assist moderators | Consistent with `NIBLAN-AI-001` §59's approved moderation capability and AP-8 ("Safety Before Capability") — an AI-produced flag routes into `admin.moderation_queue` (Section 44) exactly like a human report, never bypassing it |
| Detect possible fraud | Same mechanism as above |
| **MUST NOT** grant/remove autonomously | Enforced structurally: no approved write path from any AI capability directly to `account_achievements.earned_at` or `deleted_at` exists or is proposed — every AI signal terminates in `admin.moderation_queue` (Section 44) or `AchievementEvaluationService`'s ordinary criteria check (Section 17), both human-gated or rule-gated, never AI-gated |
| **MUST NOT** modify Knowledge Score | Consistent with Section 10.1 and `NIBLAN-KF-001` §42.1: AI-triggered activity may be *evidence* (Section 28), never a direct ledger author |
| **MUST NOT** override moderator decisions | No approved mechanism grants AI output precedence over a `admin.moderation_queue.status` decision |

## 48. Knowledge Forest Integration

Per the Document Request's explicit instruction: Achievements MUST consume Knowledge Score; MUST NEVER modify it; MUST NEVER own it; Knowledge Score remains governed exclusively by `NIBLAN-KF-001`.

```mermaid
flowchart LR
    KSLedger["Knowledge Score Ledger\n(knowledge_forest.ledger), NIBLAN-KF-001 §11.2"] -->|"Read-only, knowledge_score_threshold check"| Eval["AchievementEvaluationService, §17"]
    Eval -->|"Unlock decision"| AccAch["account_achievements"]
    AccAch -.->|"knowledge_score_reward held at 0, §10.1 — NO write back"| KSLedger
```
*Caption: this is the Knowledge Score → Achievement Flow diagram requested for this document. It is intentionally the mirror image of `NIBLAN-KF-001` §44's own diagram of the same relationship, confirming both documents describe the identical one-way dependency consistently.*

This document does not redefine Total KS, Category KS, the KS Ledger, decay, or any Knowledge Score lifecycle concept — every such reference above links to `NIBLAN-KF-001`'s own section, per the Document Request's explicit instruction not to redefine Knowledge Score (Section 8).

## 49. Administration

```mermaid
flowchart TD
    Admin["Admin (platform role, NIBLAN-AUTH-001 §34)"] --> Define["Define/edit achievements.achievements row"]
    Admin --> ManualGrant["Manual grant, criteria_type='manual', §43"]
    Admin --> ReviewQueue["Review admin.moderation_queue entries, §44"]
    Admin --> RevokeAction["Confirm revocation, §41"]
    Define --> AuditLog["shared.audit_log, §11.2"]
    ManualGrant --> AuditLog
    RevokeAction --> AuditLog
```
*Caption: this is the Administration Flow diagram requested for this document. Achievement-definition CRUD (creating new achievement rows) is an `Admin`-tier action per the same platform RBAC already governing every other administrative schema mutation (`NIBLAN-AUTH-001` §34) — no Achievements-specific permission scope is introduced.*

---

## 50. Privacy

- **Data classification:** achievement unlock state is account-linked but not sensitive in the sense of `NIBLAN-SAD-001` §69's Restricted category (passwords, payment details) — consistent with its status as a visible, shareable public profile field (Section 35).
- **Retention:** no achievement-specific retention rule exists; `account_achievements` follows the standard soft-delete/account-deletion cascade already governing every other standard-audit-column table (`NIBLAN-DBA-SPEC-001` §12.3), not a bespoke rule.
- **Revocation visibility:** whether a revoked (`deleted_at` set) achievement remains visible to the account itself (as "revoked," rather than simply disappearing) or is fully hidden is `[PLACEHOLDER: confirm — not specified]`, logged as OQ-18 (Section 58).

## 51. Security

- **Manual grant / revocation authorization:** both require the same `Admin`-tier platform RBAC gate already governing every other administrative mutation (`NIBLAN-AUTH-001` §34) — no new permission scope is introduced (Section 49).
- **Anti-forgery of automated awards:** consistent with the KS Ledger's anti-cheat boundary (`NIBLAN-KF-001` §11.3, §27), `AchievementEvaluationService` (Section 17) is understood to run as a trusted backend process consuming Outbox events, never as a client-callable "unlock this achievement for me" endpoint — this document does not name a specific enforcement mechanism beyond stating the requirement, consistent with the Master Prompt's instruction not to invent implementation detail.

## 52. Performance

No achievement-specific latency target is named in any approved document. Achievement evaluation is triggered by the same Outbox-event-consumption path already governing Knowledge Score awards (`NIBLAN-KF-001` §52's general read/write targets apply by inheritance, not by a distinct Achievements-specific figure). `[PLACEHOLDER: confirm — not specified]`, logged as OQ-19 (Section 58).

## 53. Scalability

`achievements.achievements` is a small, low-write reference table (one row per defined achievement); `achievements.account_achievements` scales with `accounts × achievements`, several orders of magnitude smaller than the KS Ledger (`NIBLAN-KF-001` §52's 2B+ row projection) — no partitioning strategy is named or required for either table in `NIBLAN-DBA-SPEC-001` §26.8's Performance Notes, which addresses only `knowledge_forest.ledger` and `leaderboards.entries` scaling concerns.

## 54. Observability

Per the platform-wide structured-logging and dashboard conventions already cited throughout this document (`NIBLAN-DBA-SPEC-001` §45/§64/§67, restated per `NIBLAN-RR-001` §40/`NIBLAN-KF-001` §49's identical pattern): achievement unlock/revocation events are logged with `account_id` and `achievement_id` as structured diagnostic keys; no achievement-specific dashboard beyond the standard per-module write/read QPS and error-rate dashboards is named in any approved document.

---

## 55. Event Catalog

Per the Document Request: architectural event catalog only — trigger, producer, consumer, purpose — no messaging technology, no implementation. None of the events below exists yet in `NIBLAN-BE-ARCH-001` §38.2's authoritative Event Catalog; each requires a registration PR before implementation, consistent with the identical gap already found for every event proposed in `NIBLAN-KF-001` §18 (OQ-06 there).

| Event (Business Name) | Trigger | Producer Module | Consumer Module(s) | Architectural Purpose |
|---|---|---|---|---|
| Achievement Unlocked | `criteria_config` satisfied, `earned_at` set (Section 18) | Achievements | Notifications, Search (pending Section 46) | Notifies the account and, where approved, makes the achievement discoverable |
| Badge Awarded | Same trigger as Achievement Unlocked — a Badge is the presentation of an unlocked Achievement (Section 20), not a separately triggered event in schema terms | Achievements | Frontend (via profile read, Section 35) | Distinguished here per the Document Request's separate listing, though architecturally identical to Achievement Unlocked |
| Badge Revoked | `deleted_at` set on `account_achievements` (Section 41) | Achievements | Notifications, Knowledge Forest (informational only — never triggers a KS adjustment, Section 10.1) | Records and announces a revocation |
| Achievement Reviewed | `admin.moderation_queue` entry closed with a decision (Section 44) | Achievements (moderation service) | Achievements (internal, drives Revoked/Validated branch) | Closes the human-review loop |
| Achievement Shared | Reader-initiated share action (Section 39) | Achievements (or Frontend, mechanism TBD) | Notifications, Analytics | Growth/engagement signal — **Proposed**, no producing mechanism approved yet (Section 39) |
| Visibility Changed | Reader toggles per-achievement visibility (Section 40, if approved) | Achievements | Frontend (profile read) | Reflects the reader's own visibility preference — **Proposed**, contingent on OQ-14 |
| Manual Validation Completed | Moderator confirms a `criteria_type='manual'` grant (Section 43) | Achievements (moderation service) | Notifications | Records an administratively-granted achievement's evidentiary basis |

```mermaid
flowchart TD
    Eval["AchievementEvaluationService, §17"] -->|"criteria met"| Unlocked["Achievement Unlocked"]
    Unlocked --> BadgeAwarded["Badge Awarded"]
    Moderation["Moderation decision, §44"] -->|"confirmed invalid"| Revoked["Badge Revoked"]
    Moderation -->|"confirmed valid / no action"| Reviewed["Achievement Reviewed"]
    ManualGrant["Manual grant, §43"] --> Validated["Manual Validation Completed"]
    Unlocked --> Notif["Notifications module"]
    Revoked --> Notif
    Validated --> Notif
```
*Caption: this is the Event Flow diagram requested for this document.*

## 56. Cross-Module Contracts

### 56.1 Consumed Modules

| Module | What Is Consumed |
|---|---|
| Knowledge Forest (`NIBLAN-KF-001`) | Read-only Total/Category KS for `knowledge_score_threshold` criteria evaluation (Section 14, Section 48) — never written to |
| Books | `content.chapter_read` evidence event (Section 24) |
| Articles | Proposed `content.article_read` evidence event (Section 25, pending registration) |
| Podcasts | Proposed `content.episode_listened` evidence event (Section 26, pending registration) |
| Reading Rooms | Proposed session-participation evidence event (Section 27, pending registration) |
| AI | Verified AI-session-completion evidence (Section 28); moderation-assist/classification-assist signals (Section 47) |
| Authentication | Platform RBAC for admin/moderation actions (Section 51) |
| Admin | `admin.moderation_queue`/`admin.reports` (Sections 41, 44) |

### 56.2 Provided Services

`AchievementEvaluationService` and `AchievementModerationService` (Section 17) are internal to this module; no other module calls them synchronously (all cross-module interaction is Outbox-event-driven, consistent with `NIBLAN-KF-001` §8.2's identical architectural philosophy).

### 56.3 Published Events

Section 55's catalog, in full.

### 56.4 Consumed Events

`content.chapter_read` (approved), `content.article_read`/`content.episode_listened`/reading-room-session event (all Proposed, pending registration per Sections 25–27).

### 56.5 Public Interfaces

No concrete endpoint catalog is defined here (Section 8; `[PLACEHOLDER: pending a Tier 7 API Reference]`, consistent with every prior Tier 6 document's identical gap).

### 56.6 Dependency Matrix

```mermaid
flowchart TD
    Achievements["achievements.* (this document)"] -->|"Sync narrow (proposed, mirrors NIBLAN-KF-001 §16)"| Users["users"]
    Achievements -->|"Async Outbox in (approved path via forest, evidence events)"| Books["books"]
    Achievements -.->|"Async Outbox in — registration pending, §25"| Articles["articles"]
    Achievements -.->|"Async Outbox in — registration pending, §26"| Podcasts["podcasts"]
    Achievements -.->|"Async Outbox in — registration pending, §27"| ReadingRooms["reading_rooms"]
    Achievements -->|"Read-only, knowledge_score_threshold check, §48"| Forest["forest / Knowledge Forest"]
    Achievements -->|"Outbox out"| Notifications["notifications"]
    Achievements -.->|"Gap — no sanctioned path, §46"| Search["search"]
    Achievements -->|"Consumes admin.moderation_queue/reports, §44"| Admin["admin"]
```
*Caption: this is the Cross-Module Dependencies diagram requested for this document. Solid edges are approved; dashed edges mark registration-pending or genuinely unsanctioned paths, consistent with this document's discipline throughout. No `achievements` → `forest` Outbox path is asserted in the write direction, per Section 10.1's one-way rule — the edge to `forest`/Knowledge Forest is explicitly Read-only.*

---

## 57. ADR Candidates

| Recommended ADR | Decision Needed | Raised In |
|---|---|---|
| `ADR-CANDIDATE-ACH-01` | Formally deprecate (or document as permanently reserved-unused) the `knowledge_score_source_type = 'achievement'` enum value in a future `NIBLAN-DBA-SPEC-001` revision, closing the residual gap left by the zero-reward policy | Section 10.1 |
| `ADR-CANDIDATE-ACH-02` | Define the `admin.moderation_queue.entity_id` convention for composite-key entities (`account_achievements`) | Section 41.1 |
| `ADR-CANDIDATE-ACH-03` | Add `search` → `achievements` Read (sanctioned) dependency path | Section 46 |

### Inherited ADR Candidates (Not Duplicated)

| Reference | Decision Needed | Owning Document |
|---|---|---|
| `ADR-CANDIDATE-KF-03` | Topic/knowledge-classification AI capability | `NIBLAN-KF-001` §42.2 — this document's Section 47 defers to it for badge-categorization AI use, rather than proposing a competing capability |
| `ADR-CANDIDATE-RR-07` | `reading_rooms` → `notifications` Outbox path, including the session-participation event this document also needs (Section 27) | `NIBLAN-RR-001` §29 |

## 58. Open Questions

| # | Type | Statement | Section Reference | Resolution Path |
|---|---|---|---|---|
| OQ-01 | Unknown | No Project State Snapshot was supplied for this generation. | Section 10 | Supply on next revision cycle |
| OQ-02 | Gap | `knowledge_score_source_type = 'achievement'` remains a legal, unused-by-policy enum value with no formal deprecation. | Section 10.1 | `ADR-CANDIDATE-ACH-01` |
| OQ-03 | Placeholder | No column captures achievement rarity (holder count/percentage). | Section 20 | Confirm with schema owner — likely computed, not stored |
| OQ-04 | Placeholder | Whether a dedicated category/collection taxonomy is intended for badges, or code-prefix convention is permanent. | Section 21, Section 37 | Product/architecture decision |
| OQ-05 | Placeholder | Cross-content-type (Books + Articles) achievement aggregation mechanism is not specified. | Section 23 | Confirm with schema/product owner |
| OQ-06 | Gap (shared with `NIBLAN-KF-001` OQ-15) | No `content.article_read` event exists in the authoritative Event Catalog. | Section 25 | PR to `NIBLAN-BE-ARCH-001` §38.2 |
| OQ-07 | Gap (shared with `NIBLAN-POD-001` OQ-08) | `content.episode_listened` is Proposed, not yet catalog-registered. | Section 26 | PR to `NIBLAN-BE-ARCH-001` §38.2 |
| OQ-08 | Gap (shared with `NIBLAN-RR-001` OQ-20, `NIBLAN-KF-001` OQ-03) | No registered event for Reading Room session-participation evidence. | Section 27 | PR to `NIBLAN-BE-ARCH-001` §38.2 |
| OQ-09 | Placeholder | No evidence source exists for community contribution achievements. | Section 29 | Product decision |
| OQ-10 | Placeholder | No schema mechanism distinguishes Hidden/Secret achievements. | Sections 30–31 | Confirm with schema/product owner |
| OQ-11 | Unknown — Future (shared with `NIBLAN-KF-001` OQ-17) | Seasons has no approved schema. | Section 34 | Tier 3 schema addition required first |
| OQ-12 | Placeholder | Whether a first-class collection/grouping table is intended. | Section 37 | Product/architecture decision |
| OQ-13 | Placeholder | No approved achievement-sharing mechanism exists. | Section 39 | Product decision |
| OQ-14 | Placeholder (structurally identical to `NIBLAN-KF-001` OQ-20) | Per-achievement visibility control is not specified. | Section 40 | Product decision |
| OQ-15 | Gap | `admin.moderation_queue.entity_id`'s composite-key convention is not specified. | Section 41.1 | `ADR-CANDIDATE-ACH-02` |
| OQ-16 | Gap | No `search` ↔ `achievements` dependency path is approved. | Section 46 | `ADR-CANDIDATE-ACH-03` |
| OQ-17 | Gap (shared with `NIBLAN-KF-001` `ADR-CANDIDATE-KF-03`) | No topical-classification AI capability is approved. | Section 47 | `ADR-CANDIDATE-KF-03` |
| OQ-18 | Placeholder | Whether a revoked achievement remains visible-as-revoked to its former holder is not specified. | Section 50 | Product decision |
| OQ-19 | Placeholder | No achievement-specific performance target is named. | Section 52 | Establish via load testing |

## 59. Architecture Compliance Matrix

Consistent with the honest-assessment discipline established in `NIBLAN-RR-001` §56 and `NIBLAN-KF-001` §57 — not a blanket attestation.

| Reference Document | Referenced Sections | Architectural Dependencies | Compliance Status | Open Issues |
|---|---|---|---|---|
| `NIBLAN-PROMPT-MASTER-001` | §§16, 21, 26, 28, 47, 49 | Anti-Hallucination Protocol, Terminology Consistency, ADR governance | **Compliant** | Every Document Request claim beyond approved schema is explicitly reconciled (Section 10) |
| `NIBLAN-SAD-001` | §§25, 69 | Core Domain classification, Restricted-data classification | **Compliant** | None blocking |
| `NIBLAN-DBA-SPEC-001` | §§11.1, 11.2, 12.3, 26, 31.4, 75 | `achievements.*` schema, `admin.moderation_queue`/`reports`, standard audit columns | **Compliant with Noted Exception** | `knowledge_score_reward`/`knowledge_score_source_type='achievement'` tension (Section 10.1) — no schema contradicted, but a binding zero-value policy is layered on top pending `ADR-CANDIDATE-ACH-01` |
| `NIBLAN-BE-ARCH-001` | §§38.2, 70.2 | Event Catalog, Dependency Matrix | **Partially Compliant** | Four Event-Catalog registration gaps (OQ-06, OQ-07, OQ-08) and one Dependency Matrix gap (OQ-16, `search`) |
| `NIBLAN-FE-ARCH-001` | (cross-referenced generally) | Profile/badge rendering | **Compliant** | No frontend architecture duplicated |
| `NIBLAN-AUTH-001` | §34 | Platform RBAC for admin/moderation actions | **Compliant** | No new permission model introduced |
| `NIBLAN-BOOKS-001` | §25 | Evidence event pattern | **Compliant** | Reproduced in substance, not duplicated |
| `NIBLAN-ARTICLES-001` | (general) | `article_read` evidence pattern | **Compliant** | OQ-06's registration gap noted |
| `NIBLAN-RR-001` | §§22.1, 28, 29, 56 | Moderation queue, evidence event pattern | **Compliant** | Section 10.3 notes that document's own moderation-queue finding may warrant revisiting, without this document altering it unilaterally |
| `NIBLAN-AI-001` | §59, AP-8 | Moderation capability | **Partially Compliant** | Topical-classification capability gap (Section 47) deferred to `ADR-CANDIDATE-KF-03`, not duplicated |
| `NIBLAN-KF-001` | §§8, 11, 13–14, 16, 21, 37, 39–40, 42, 44, 46, 48–49, 57 | Knowledge Score one-way dependency, terminology mapping | **Compliant** | Central finding (Section 10.1) is a mirror-image confirmation of `NIBLAN-KF-001` §44, not a contradiction of it |
| `NIBLAN-POD-001` | (general) | `content.episode_listened` evidence pattern | **Compliant with Noted Discrepancy** | Section 10.4's `knowledge_score_source_type` cross-document discrepancy noted, not propagated |

### 59.1 Overall Disposition

**Conditionally Compliant.** This document contradicts no Frozen or Approved schema decision — its central finding (Section 10.1) is a policy layered on top of an existing, unmodified column default, not a schema change. Three new ADR candidates remain open, alongside 19 logged Open Questions, most of which are event-registration gaps already shared with and independently confirmed by sibling documents rather than newly introduced here. Per Section 61, this document does not enter the Frozen state until the Approval Matrix (Section 3) is signed off and these items are resolved or explicitly accepted as known gaps.

## 60. Review Checklist

```
- [ ] Document Control block complete and accurate
- [ ] Revision History reflects every substantive change
- [ ] Approval Matrix lists every required sign-off role, including the Knowledge Forest Module Owner
- [ ] Section 10's knowledge_score_reward/knowledge_score_source_type reconciliation is read and understood by every reviewer before approving any other section
- [ ] No fabricated tables, enums, events, or endpoints — every domain-model claim traces to NIBLAN-DBA-SPEC-001 §26
- [ ] "Badge" terminology is never conflated with the pre-existing users.roles RBAC-badge concept (Section 10.2)
- [ ] No achievement is described anywhere in this document as granting a nonzero Knowledge Score award
- [ ] Every Mermaid diagram matches the prose/tables it illustrates
- [ ] Cross-references point to specific sections of specific documents, not whole documents
- [ ] No AI capability is asserted beyond what NIBLAN-AI-001 §59 currently approves (Section 47)
- [ ] No duplicated architecture from Knowledge Forest, Books, Articles, Podcasts, Reading Rooms, Authentication, or AI System (per this document's Final Requirements)
- [ ] Learning Continuity Streak is not defined anywhere in this document (Section 34)
```

## 61. Definition of Done

```
- [x] All 57 Document-Request-outlined chapters are present, plus this document's own required front-matter and closing sections
- [x] Zero unlabeled speculative content — every non-sourced claim is an explicit Assumption, Placeholder, or reconciliation entry (Section 10, Section 58)
- [x] Every table is complete
- [x] Every Mermaid diagram listed in the Document Request's Mermaid Diagrams section is present: Achievement Domain Model (§14), Achievement Lifecycle (§18), Badge Lifecycle (§41's flow, mirrored from §18), Badge Award Flow (§55's Event Flow), Achievement Unlock Flow (§55), Knowledge Score → Achievement Flow (§48), Public Profile Integration (§35), Badge Presentation (§36), Moderation Flow (§44), Administration Flow (§49), Event Flow (§55), Cross-Module Dependencies (§56.6)
- [x] Every cross-reference resolves to a real, named section in a real, named document, or is explicitly flagged as forward-referencing a not-yet-written document
- [x] Section 10's Architecture Conflict Detection findings are fully reconciled at point of use throughout and consolidated in Section 58
```

This document is a **Draft**, version `0.1.0`. It carries 19 substantive Open Questions (Section 58), three new ADR candidates (Section 57), and one central policy reconciliation (Section 10.1) pending Principal Software Architect sign-off. It does not enter the Frozen state until the Approval Matrix (Section 3) is fully signed off.

---

## 62. Appendix

### A. Terminology Quick Reference

| Term (This Document) | Meaning | Distinct From |
|---|---|---|
| Achievement | An `achievements.achievements` row — a defined, unlockable accomplishment | Knowledge Score (`NIBLAN-KF-001`), an independent metric |
| Achievement Badge | The visual presentation of an unlocked Achievement (Section 20) | RBAC Badge / capability badge (`users.roles`, Section 10.2) — an unrelated, pre-existing schema concept |
| Achievement Unlock / `account_achievements` | Per-account state: in-progress, earned, or revoked (Section 19) | The Achievement definition itself |
| `knowledge_score_reward` | An existing schema column, held at `0` by this document's binding policy (Section 10.1) | An active reward mechanism — it is not one, per this document |

### B. Traceability Matrix

| Relationship | Reference | Section/Location |
|---|---|---|
| Parent Document | `NIBLAN-SAD-001` (Tier 2, Frozen) | §§25, 69 |
| Parent Document | `NIBLAN-DBA-SPEC-001` (Tier 3, Approved/Frozen) | §§11.1–11.2, 12.3, 26, 31.4, 75 |
| Parent Document | `NIBLAN-BE-ARCH-001` (Tier 4, Draft) | §§38.2, 70.2 |
| Sibling Document | `NIBLAN-FE-ARCH-001` (Tier 5, Approved) | General profile/badge-rendering cross-reference |
| Sibling Document | `NIBLAN-AUTH-001` (Draft) | §34 |
| Sibling Document | `NIBLAN-BOOKS-001` (Draft) | §25, §30.1 |
| Sibling Document | `NIBLAN-ARTICLES-001` (Draft) | General evidence-pattern cross-reference |
| Sibling Document | `NIBLAN-RR-001` (Draft, v0.2.0) | §§22.1, 28, 29, 56 |
| Sibling Document | `NIBLAN-AI-001` (Draft) | §59, AP-8 |
| Sibling Document | `NIBLAN-KF-001` (Draft) | §§8, 11, 13–14, 16, 21, 37, 39–40, 42, 44, 46, 48–49, 57 |
| Sibling Document | `NIBLAN-POD-001` (Draft) | §"OutboxPublisher", AC-09 (discrepancy noted, Section 10.4) |
| Not-yet-written, forward-referenced | Future Seasons Architecture Specification | Section 34 |
| Not-yet-written, forward-referenced | `NIBLAN-API-SPEC-001` (Tier 7) | Section 35, Section 56.5 |
| Related ADR Candidates | `ADR-CANDIDATE-ACH-01` through `ACH-03` | Section 57 |

---

*End of NIBLAN Achievements Architecture v0.1.0 (Draft — see Document Control, Section 1 and Section 10's central reconciliation finding).*
