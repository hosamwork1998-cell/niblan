# NIBLAN Leaderboards Architecture

## 1. Document Control

> **ADR** = Architecture Decision Record — a documented choice about a significant architectural concern.


| Field | Value |
|---|---|
| Document Title | NIBLAN Leaderboards Architecture |
| Document Code | NIBLAN-LDB-001 |
| Version | 0.1.0 |
| Owner | Staff Backend Engineer (Leaderboards Module) — role, not a named individual |
| Audience | Backend Engineering, Frontend Engineering, AI Systems Engineering, Trust & Safety, QA, Product, DevOps/SRE |
| Related Documents | `NIBLAN-PROMPT-MASTER-001` v1.1.0 (governing prompt), `NIBLAN-SAD-001` v1.0.0 (Tier 2, Frozen), `NIBLAN-DBA-SPEC-001` v1.0.0 (Tier 3, Approved), `NIBLAN-BE-ARCH-001` v1.1.0 (Tier 4, Draft), `NIBLAN-FE-ARCH-001` v1.0.0 (Tier 5), `NIBLAN-AUTH-001` v0.1.0 (Draft), `NIBLAN-BOOKS-001` v0.1.0 (Tier 6, Draft), `NIBLAN-ARTICLES-001` v0.1.0 (Tier 6, Draft), `NIBLAN-RR-001` v0.2.0 (Tier 6, Draft), `NIBLAN-AI-001` v0.1.0 (Tier 6, Draft), `NIBLAN-KF-001` (Knowledge Forest, Tier 6, Draft — the exclusive governing document for Knowledge Score), `NIBLAN-ACH-001` (Achievements, Tier 6, Draft — precedent document for the schema-ownership reconciliation this document performs in Section 11) |
| Storage Location | `docs/13-Leaderboards.md` |
| Review Cycle | Quarterly, or on any breaking change to the `leaderboards.*` schema, the Outbox Event Catalog, or this document's schema-ownership reconciliation with `NIBLAN-KF-001` |

### Document Ownership Block (Master Prompt Appendix A.8 / Section 52.5)

| Field | Value |
|---|---|
| Document Owner | Staff Backend Engineer (Leaderboards Module) |
| Technical Reviewer(s) | Leaderboards Module Engineering Lead (role), Knowledge Forest Module Engineering Lead (role — cross-schema consistency), Staff Frontend Engineer (role) |
| Architecture Reviewer | Principal Software Architect |
| Final Approver | Principal Software Architect |
| Current Status (Lifecycle State, Master Prompt Section 52.1) | Draft |
| Current Version | 0.1.0 |
| Last Review Date | 2026-07-02 |
| Next Scheduled Review | `[PLACEHOLDER: confirm cadence start date once this document enters In Review, Master Prompt Section 52.3]` |

---

## 2. Revision History

| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 0.1.0 | 2026-07-02 | Staff Backend Engineer (Leaderboards Module) | Initial draft. Generated under `NIBLAN-PROMPT-MASTER-001` v1.1.0, reconciled against the twelve supplied source documents (Section 1), following the Tier 6 disaggregated-section template established by `NIBLAN-KF-001` and `NIBLAN-ACH-001`. |

---

## 3. Approval Matrix

| Role | Approval Scope | Status |
|---|---|---|
| Staff Backend Engineer (Leaderboards Module) — Document Owner | Full document | Pending |
| Principal Software Architect | Architectural coherence, Module Boundaries, schema-ownership reconciliation with `NIBLAN-KF-001` (Sections 11, 16) | Pending |
| Chief Database Architect | Domain Model / schema consistency (Sections 15, 19–26) | Pending |
| Staff Backend Engineering Lead | Snapshot Architecture, Refresh Strategy, Events, Performance (Sections 28–29, 49, 45–46) | Pending |
| Knowledge Forest Module Engineering Lead | Knowledge Forest Integration, Knowledge Score consumption boundary (Sections 37, 12) | Pending |
| Achievements Module Engineering Lead | Achievement Integration (Section 38) | Pending |
| Trust & Safety Lead | Fairness Model, Anti-Abuse Architecture, Moderation (Sections 41–42, 40) | Pending |
| Head of Security | Security, Privacy, Compliance (Sections 43–44) | Pending |
| Enterprise Documentation Director | Structure, formatting, cross-document consistency | Pending |

> **Status:** This document is `Draft`, version `0.1.0`, per Master Prompt Section 12 and Section 52.1. It has not yet passed the Definition of Done (Section 55) in full — see Section 52 for outstanding items. It must not be implemented against without further review per Master Prompt Section 19.

---

## 4. Table of Contents

5. Vision
6. Purpose
7. Scope
8. Out of Scope
9. Business Context
10. Audience
11. Document Generation Notes (Project State & Architecture Conflict Detection)
12. Leaderboard Philosophy
13. Architecture Principles
14. Module Responsibilities
15. Domain Model
16. Bounded Context
17. Aggregate Roots
18. Domain Services
19. Ranking Model
20. Leaderboard Categories
21. Global Rankings
22. Country Rankings
23. Regional Rankings
24. Friends Rankings
25. Reading Room Rankings
26. Educational Organization Rankings (Future Extension)
27. Ranking Lifecycle
28. Snapshot Architecture
29. Refresh Strategy
30. Ranking Visibility
31. Public Profile Integration
32. Tie-breaking Strategy
33. Ranking History
34. Historical Snapshots
35. Search Integration
36. AI Integration
37. Knowledge Forest Integration
38. Achievement Integration
39. Administration
40. Moderation
41. Fairness Model
42. Anti-Abuse Architecture
43. Privacy
44. Security
45. Performance
46. Scalability
47. Observability
48. Analytics
49. Event Catalog
50. Cross-Module Contracts
51. ADR Candidates
52. Open Questions
53. Architecture Compliance Matrix
54. Review Checklist
55. Definition of Done
56. Appendix

---

## 5. Vision

A leaderboard is NIBLAN's public, comparative account of accumulated Knowledge Score — never a separate metric of its own, never a proxy for engagement or popularity. Where the Knowledge Forest module (`NIBLAN-KF-001`) answers "how much has this reader learned," Leaderboards answers "how does that learning compare, within a scope the reader can see themselves in" — globally, by country, among friends, or within a shared Reading Room. The vision is a ranking system a reader can trust precisely because it is mechanically incapable of being gamed by anything other than genuine, evidenced educational accomplishment.

## 6. Purpose

This document is the authoritative Tier 6 Module Architecture Specification for the `leaderboards.*` schema — its domain model, ranking scopes, snapshot/refresh architecture, fairness guarantees, and cross-module integration contracts — grounded exclusively in facts already approved in `NIBLAN-SAD-001`, `NIBLAN-DBA-SPEC-001`, `NIBLAN-BE-ARCH-001`, `NIBLAN-FE-ARCH-001`, and the sibling Tier 6 specifications, following the disaggregated-section template and reconciliation discipline established by `NIBLAN-KF-001` and `NIBLAN-ACH-001`.

## 7. Scope

This document covers: the approved `leaderboards.leaderboards`/`leaderboards.entries` schema (`NIBLAN-DBA-SPEC-001` Section 26.4) and its two enums (`leaderboards_period`, `leaderboards_scope`); the ranking scopes those enums approve (global, country, friends) and the reconciliation of the three requested scopes those enums do **not** approve (regional, reading room, educational organization); snapshot generation and refresh architecture; ranking visibility and public presentation; fairness and anti-abuse principles as they apply to ranking integrity specifically (not to Knowledge Score's own evidencing, which `NIBLAN-KF-001` governs exclusively); and this module's cross-module integration contracts with Knowledge Forest, Achievements, Search, AI, and Reading Rooms.

## 8. Out of Scope

Per the Document Request's own Architectural Constraints and Core Philosophy, this document does not: define or modify Knowledge Score calculation, evidencing, decay, or moderation rules (owned exclusively by `NIBLAN-KF-001`, cross-referenced never restated — Section 37); define Achievement criteria, lifecycle, or badge presentation (owned exclusively by `NIBLAN-ACH-001` — Section 38); define Seasonal Leaderboards (explicitly excluded by the Document Request — "Seasonal rankings belong exclusively to the Seasons Architecture," a not-yet-written document, mirroring `NIBLAN-KF-001` Section 46's identical Seasons exclusion); define Learning Continuity Streak mechanics (explicitly excluded by the Document Request, despite `'reading_streak'` being a named example `leaderboards.leaderboards.type` value in `NIBLAN-DBA-SPEC-001` Section 26.4 — Section 20 reconciles this precisely); define Tournament bracket/match standings (a structurally distinct, Tournament-module-owned real-time construct — Section 11's Architecture Conflict Detection draws this boundary explicitly); define LLM execution or embedding mechanics (owned by `NIBLAN-AI-001`); or define concrete infrastructure/API endpoint contracts (Tier 7, not yet written).

## 9. Business Context

Per the Document Request's Core Philosophy, stated as governing fact for this document: leaderboards exist to recognize educational excellence, and must never reward application usage, login frequency, social popularity, follower count, or payment. This positions Leaderboards as a **presentation and comparison layer over Knowledge Score**, not an independent knowledge-forest mechanic — a framing this document treats as a hard architectural constraint (Section 13, Principle AP-1), not merely aspirational language, consistent with how `NIBLAN-KF-001` Section 9 frames Knowledge Score itself as the platform's alternative to engagement-metric substitutes.

## 10. Audience

This document is written for: backend engineers implementing or extending the `leaderboards` Go module (physically co-located within the `forest` package per `NIBLAN-BE-ARCH-001` Section 70.2's Appendix A, Section 16 of this document); frontend engineers implementing public ranking presentation and profile-integrated rank display (Sections 24, 31); AI Systems Engineers evaluating the anomaly-detection capability described in Section 36; Trust & Safety/Moderation reviewing Sections 40–42; and every Tier 6 module owner (Knowledge Forest, Achievements, Reading Rooms) whose own integration sections reference Leaderboards and are, from this point forward, cross-referenced by, not superseded by, this document (Section 11.3).

---

## 11. Document Generation Notes (Project State & Architecture Conflict Detection)

This section satisfies the Project State Engine (Master Prompt Section 47) and Architecture Conflict Detection (Master Prompt Section 49) requirements and is retained in the published document per the precedent set by every prior Tier 6 document in this project — a reader opening only this file must be able to understand every Assumption, Placeholder, and Open Question without the originating conversation.

**Project State Snapshot:** No formal Project State Snapshot (Master Prompt Section 47.2) was supplied for this generation. This document was produced using the twelve supplied source documents (Section 1) as the available approved/frozen context. Logged as Open Question OQ-01 (Section 52).

### 11.1 Finding One: The Requested Ranking Scope Set Exceeds the Approved `leaderboards_scope` Enum

`NIBLAN-DBA-SPEC-001` Section 26.3 approves exactly three `leaderboards_scope` enum values: `'global'`, `'country'`, `'friends'`. The Document Request's Ranking Model asks for five scopes (Global, Country, Regional, Friends, Reading Room) plus a sixth explicitly marked Future Extension (Educational Organization). **Regional and Reading Room scopes are not approved** — no `'regional'` or `'reading_room'` value exists in `leaderboards_scope`, and no source document proposes adding one. This is classified a **Major** Architecture Conflict per Master Prompt Section 49.2 (a documented product request with no approved schema backing), reconciled item-by-item in Sections 23 and 25, and logged as `ADR-CANDIDATE-LDB-01`/`02` (Section 51).

### 11.2 Finding Two: The Requested Exclusion of Non-KS Leaderboard Types Is Already Schema-Anticipated

`leaderboards.leaderboards.type` is a free `varchar(32)`, with `NIBLAN-DBA-SPEC-001` Section 26.4 naming `'knowledge score'` and `'reading_streak'` as examples — confirming the schema already anticipates leaderboard types beyond Knowledge Score. `NIBLAN-KF-001` Section 45 (Leaderboards Integration) already states its own scope is "limited to the KS-typed leaderboards only." This document's Core Philosophy instruction (Section 9) and explicit exclusion of Learning Continuity Streak mechanics align precisely with that existing narrowing — this is **not a new conflict**, but a confirmation of a boundary `NIBLAN-KF-001` had already drawn for itself. Section 20 reconciles this explicitly.

### 11.3 Finding Three: Schema Ownership Reconciliation With `NIBLAN-KF-001` — Mirroring the Achievements Precedent

`NIBLAN-KF-001` Section 7 (Scope) claims coverage of "the approved `forest.*`, `knowledge score.*`, `achievements.*`, and `leaderboards.*` schemas" — all four. `NIBLAN-ACH-001` Section 13 (Module Responsibilities) already resolved the identical tension for `achievements.*`, stating verbatim: *"This document's responsibility, distinct from `NIBLAN-KF-001`'s, is the `achievements.*` schema specifically — never the `knowledge score.*`, `forest.*`, or `leaderboards.*` schemas, which remain exclusively governed by `NIBLAN-KF-001`."*

This document now performs, for `leaderboards.*`, exactly the reconciliation `NIBLAN-ACH-001` already performed for `achievements.*` — **not a novel conflict, but the second application of an already-established pattern.** From this document forward, `leaderboards.*` is exclusively governed by `NIBLAN-LDB-001`; `NIBLAN-KF-001` Section 45's existing narrative description of `leaderboards.leaderboards`/`leaderboards.entries` remains factually compatible (it describes the same physical schema this document also describes) but should be read as cross-referenced by, not superseding, this document going forward — the identical relationship `NIBLAN-ACH-001` itself now has to `NIBLAN-KF-001`'s Section 44.

**Observation, not a blocking finding:** `NIBLAN-KF-001` Sections 44–45 do not cite `NIBLAN-ACH-001` or anticipate this document by name — a minor pre-existing cross-document consistency gap between two already-drafted sibling documents, outside this document's authority to correct. Recommend a future `NIBLAN-KF-001` revision explicitly cross-referencing both `NIBLAN-ACH-001` and `NIBLAN-LDB-001` in its own Sections 44–45. Logged as Open Question OQ-02 (Section 52).

### 11.4 Finding Four: Tournament Bracket Standings Are a Structurally Distinct, Out-of-Scope Construct

`NIBLAN-SAD-001` (line 2747, an illustrative flow diagram) depicts `ZADD tournament:{id}:leaderboard 0 {user_id}` — a Redis-only, per-tournament sorted set keyed by tournament ID, apparently maintained directly by a Tournament-module flow, structurally distinct from the `leaderboards.*` Postgres schema this document governs. `knowledge_score_source_type` does include `'tournament'` (`NIBLAN-DBA-SPEC-001` §26.3) — meaning Knowledge Score *earned through* tournament participation legitimately feeds the KS Ledger and, from there, a KS-typed leaderboard entry exactly like any other Knowledge Score source — but a live, in-tournament **bracket/match standing** (who is currently winning within an active tournament) is a different concept from a cross-account, persistent Knowledge Score ranking, and is not asserted as this document's concern. `NIBLAN-SAD-001` line 431's "FR-008: Leaderboards must update in real-time for active seasonal tournaments" is accordingly read as describing that separate, Tournament-module-owned, seasonal construct (itself out of scope per Section 8's Seasons exclusion) — not the `leaderboards.*` schema this document governs. This boundary is drawn explicitly in Section 16.4 and is not treated as a conflict requiring resolution, since no source document asserts these are the same construct.

```mermaid
flowchart TD
    KSLedger["KS Ledger (knowledge_forest.ledger)\nNIBLAN-KF-001 §13"] -->|"type='knowledge score' leaderboard"| LDBEntries["leaderboards.entries\n(this document's schema)"]
    Tournament["Tournament match outcomes"] -->|"'tournament' knowledge_score_source_type\n— legitimate KS contribution"| KSLedger
    Tournament -.->|"Structurally distinct — Redis-only\nZADD tournament:{id}:leaderboard\nOut of scope, §11.4"| TournamentZSET["Live tournament bracket standing\n(Tournament-module-owned, not leaderboards.*)"]
```
*Caption: distinguishes the two constructs the Document Request's silence on Tournaments could otherwise conflate. Solid arrow: an approved, in-scope KS contribution path. Dotted arrow: an explicitly out-of-scope, structurally separate construct.*

---

## 12. Leaderboard Philosophy

> **Architecture-only chapter, per the Document Request's explicit instruction.**

### 12.1 Educational Recognition

A leaderboard position exists to recognize accumulated, evidenced Knowledge Score (`NIBLAN-KF-001` Section 13) — nothing else. Per the Document Request's Core Philosophy, restated here as this document's own first principle: a rank is a public statement about what an account has demonstrably learned, never about how often that account opened the app.

### 12.2 Fair Competition

Because every ranking input traces to the KS Ledger (`knowledge_forest.ledger`), and every insert into that ledger must originate from an outbox-event-consuming worker rather than a direct user-facing API call (`NIBLAN-DBA-SPEC-001` §26.4's Business Rule, "the primary anti-cheat boundary"), fair competition is structurally enforced at the data-origin layer, not bolted on as a ranking-time filter. Section 41 (Fairness Model) elaborates how this document's own ranking-computation layer preserves, rather than reintroduces risk into, that boundary.

### 12.3 Long-Term Learning

Leaderboard periods (`daily`/`weekly`/`monthly`/`all_time`, Section 27) exist to let a reader see both short-term momentum and durable, accumulated standing — never to pressure a reader into daily-login behavior. The `all_time` period specifically exists to recognize sustained, long-term educational investment as at least as valuable as recent activity.

### 12.4 Merit-Based Ranking

Rank order is a pure function of Knowledge Score (Section 37) and, where scores tie, a documented tie-breaking rule (Section 32) — never a function of payment tier, follower count, or any social signal. This is elaborated as a hard constraint in Section 13 (Principle AP-1) and enforced structurally in Section 41.

### 12.5 Public Educational Identity

A leaderboard entry, where a reader has chosen to be visible (Section 30), is part of that reader's public educational identity — a credential-adjacent statement of demonstrated learning, consistent with `NIBLAN-KF-001` Section 9's framing of Knowledge Score itself as a durable personal record.

### 12.6 Healthy Motivation

Per the Document Request's Core Philosophy, this document treats leaderboards as a reflection of learning already accomplished, not as a mechanic engineered to induce compulsive engagement. This principle informs Section 30 (Ranking Visibility, opt-in framing) and Section 41 (Fairness Model) but does not translate into a specific UX or notification-cadence design in this document, consistent with the Document Request's "architecture only" instruction.

### 12.7 Knowledge Transparency

A reader should be able to understand *why* they hold a given rank — because Section 37 makes the KS-derivation explicit and auditable, a rank is never an opaque number; it traces, in principle, back to specific KS Ledger entries (`NIBLAN-KF-001` Section 26's evidencing model), even though this document does not expose ledger-level detail through the ranking surface itself (Section 24 elaborates what is and is not shown).

### 12.8 Educational Credibility

Because every rank derives from evidenced Knowledge Score rather than self-reported or easily-forged signals, and because the anti-cheat boundary (Section 12.2) is structural rather than advisory, a NIBLAN leaderboard position is intended to carry the same credibility weight `NIBLAN-ACH-001` Section 42 (Achievement Credibility) already establishes for achievements — this document treats that precedent as directly applicable, not independently re-derived.

---

## 13. Architecture Principles

| # | Principle | Source | Constraint |
|---|---|---|---|
| AP-1 | Rank order is a pure function of Knowledge Score and documented tie-breaking only | Document Request Core Philosophy | No column, event, or computation in this document's domain model may factor in payment, follower count, application-usage frequency, or login frequency |
| AP-2 | Leaderboards consume Knowledge Score; they never modify it | Document Request Core Philosophy; `NIBLAN-KF-001` §13 | No write path from `leaderboards.*` to `knowledge_forest.ledger`, `knowledge_forest.account_totals`, or any `forest.*`/`achievements.*` table exists or is proposed anywhere in this document |
| AP-3 | `leaderboards.entries` is a derived, rebuildable cache, never a second source of truth | `NIBLAN-DBA-SPEC-001` §26.4's Performance Notes, verbatim | Any `leaderboards.entries` row can be reconstructed by re-running the batch recomputation against the KS Ledger — Section 28 |
| AP-4 | Ranking scope is limited to what `leaderboards_scope` approves, plus explicitly labeled proposed extensions | Section 11.1 | Regional and Reading Room scopes are documented as ADR Candidates, never as current-state (Sections 23, 25) |
| AP-5 | Seasonal and Streak-based leaderboard types are out of this document's scope by explicit instruction | Document Request Architectural Constraints | Sections 8, 20 |
| AP-6 | Cross-module side effects are Outbox-event-driven only, never a direct synchronous write into another module's schema | Master Prompt Section 3, Principle 3; `NIBLAN-KF-001` §8.2's identical philosophy | Section 49 |

---

## 14. Module Responsibilities

| Responsibility | Owned By Leaderboards | Owned Elsewhere |
|---|---|---|
| `leaderboards.leaderboards`/`leaderboards.entries` schema, ranking scope/period definitions | **Yes** | — |
| Snapshot generation, refresh scheduling, tie-breaking | **Yes** | — |
| Ranking visibility (opt-in/opt-out presentation), public rank display | **Yes** | — |
| Knowledge Score calculation, evidencing, decay, moderation | No | `NIBLAN-KF-001`, exclusively |
| Achievement criteria, badge presentation | No | `NIBLAN-ACH-001`, exclusively |
| Account identity, RBAC | No | `NIBLAN-AUTH-001` |
| Search ranking/indexing internals | No | Search module (`NIBLAN-DBA-SPEC-001` §30) |
| LLM execution, embedding generation | No | `NIBLAN-AI-001` |
| Tournament bracket/match standings | No | Tournament module (not yet documented; Section 11.4) |
| Seasonal leaderboard rules | No | Seasons Architecture (not yet written; Section 8) |
| Learning Continuity Streak rules | No | A future Streaks document (not yet written; Section 8, Section 20) |

---

## 15. Domain Model

```mermaid
erDiagram
    LEADERBOARDS ||--o{ ENTRIES : "ranks"

    LEADERBOARDS {
        uuid id PK
        varchar type
        leaderboards_period period
        leaderboards_scope scope
    }
    ENTRIES {
        uuid id PK
        uuid leaderboard_id FK
        uuid account_id FK
        integer rank
        bigint score
        date period_start
        date period_end
    }
```
*Caption: reproduced directly from `NIBLAN-DBA-SPEC-001` Section 26.4's Data Dictionary — the complete, two-table approved schema this document governs (Section 11.3). No entity, column, or relationship beyond what is shown here is asserted as current-state anywhere in this document.*

### 15.1 Enums (Reproduced From `NIBLAN-DBA-SPEC-001` Section 26.3)

```sql
create type leaderboards_period as enum ('daily','weekly','monthly','all_time');
create type leaderboards_scope as enum ('global','country','friends');
```

---

## 16. Bounded Context

### 16.1 Classification

Per `NIBLAN-SAD-001` Section 25's Strategic Design (Tier 2, Frozen), Knowledge Forest — the classification `NIBLAN-KF-001` Section 8.3 already cites for itself — is a **Core Domain**. This document treats Leaderboards as sharing that same Core Domain classification, since `leaderboards.*` is physically co-located within the same module boundary as `forest.*`/`knowledge score.*`/`achievements.*` (`NIBLAN-BE-ARCH-001` Section 70.2's Appendix A: all four schemas map to `internal/modules/forest/`).

### 16.2 Bounded Context Statement

Within this Core Domain, the Leaderboards bounded context is narrowly scoped to: **computing and presenting comparative rankings derived from Knowledge Score, within an approved scope, for an approved period.** It does not extend to computing Knowledge Score itself (that is `NIBLAN-KF-001`'s bounded context), nor to Achievement criteria (that is `NIBLAN-ACH-001`'s), nor to Tournament standings (Section 11.4).

### 16.3 Physical Co-Location, Distinct Bounded Context

Mirroring `NIBLAN-ACH-001` Section 15's identical framing for Achievements: `leaderboards.*` living in the same Go package (`internal/modules/forest/`) as `forest.*`/`knowledge score.*`/`achievements.*` is a **deployment/physical fact**, not a bounded-context fact. This document treats Leaderboards as its own bounded context for documentation and domain-modeling purposes, consistent with the precedent `NIBLAN-ACH-001` already established for Achievements relative to the same physical module.

### 16.4 Boundary With Tournament Standings

Restated from Section 11.4: a live, in-tournament bracket/match standing is not part of this bounded context. The bounded context this document defines begins only once Knowledge Score has already been credited to the KS Ledger (via any `knowledge_score_source_type`, including `'tournament'`) — it has no visibility into, and no responsibility for, how that Knowledge Score was earned.

```mermaid
flowchart TD
    subgraph CoreDomain["Core Domain: Knowledge Forest (NIBLAN-SAD-001 §25)"]
        Forest["Knowledge Forest\nforest.*, knowledge score.* — NIBLAN-KF-001"]
        Achievements["Achievements\nachievements.* — NIBLAN-ACH-001"]
        Leaderboards["Leaderboards\nleaderboards.* — this document"]
    end
    Forest -->|"KS Ledger, read-only"| Leaderboards
    Forest -->|"KS Ledger, read-only, knowledge_score_threshold criteria"| Achievements
    Leaderboards -.->|"No relationship — §16.4"| TournamentStandings["Tournament bracket standings\n(not yet documented, out of scope)"]
```
*Caption: this is the Leaderboard Domain Model diagram requested for this document, positioned within the platform's Core Domain classification. Solid arrows are approved, read-only, intra-Core-Domain relationships; the dotted arrow denotes an explicit non-relationship.*

---

## 17. Aggregate Roots

**`Leaderboard`** (`leaderboards.leaderboards`) is the aggregate root: it declares `type`, `period`, and `scope`, and governs which `Entry` rows belong to it. **`Entry`** (`leaderboards.entries`) is a dependent entity, scoped by `leaderboard_id` FK, never independently addressable outside its parent Leaderboard — an entry has no meaning without the (type, period, scope) triple its parent declares. This mirrors the Aggregate Root pattern already established by every prior Tier 6 document (e.g., `NIBLAN-ACH-001` Section 16's identical `Achievement`/`AccountAchievement` split).

---

## 18. Domain Services

Per the Backend Architecture's Service Layer pattern (`NIBLAN-BE-ARCH-001` Section 26), this module's Application Layer is expected to declare service interfaces for: **`LeaderboardQueryService`** (read-side: current rank for an account, top-N entries for a given scope/period, Sections 21–25) and **`LeaderboardSnapshotService`** (write-side: the batch recomputation job that populates `leaderboards.entries`, Section 28). This mirrors the read/write service split `NIBLAN-ACH-001` Section 17 already establishes (`AchievementEvaluationService`/`AchievementModerationService`) and `NIBLAN-BOOKS-001` Section 21.3 establishes for Books (`BookService`/`ReadingProgressService`). This document does not name concrete Go interface signatures — that is an implementation detail outside this document's scope, consistent with the Document Request's "Never invent implementation details" instruction.

## 19. Ranking Model

> **Architecture only, per the Document Request's explicit instruction — do NOT define business scoring formulas.** This document does not state how Knowledge Score is calculated (that is `NIBLAN-KF-001`'s exclusive domain, Section 37); it states only how an already-computed score becomes a ranked, scoped, periodized `leaderboards.entries` row.

### 19.1 The Ranking Model, Precisely

A ranking is the function `(type, period, scope) → ordered list of (account_id, score, rank)`, materialized as a batch-computed row set in `leaderboards.entries` (Section 28), keyed uniquely by `(leaderboard_id, account_id, period_start)`. `type` selects *what* is being ranked (Section 20); `period` selects the *time window* (`daily`/`weekly`/`monthly`/`all_time`); `scope` selects *who is being compared against whom* (`global`/`country`/`friends`, plus the two reconciled-as-not-approved extensions in Sections 23 and 25).

```mermaid
flowchart LR
    KS["Knowledge Score\n(knowledge_forest.ledger, NIBLAN-KF-001 §13)"] --> Type["type: which KS-derived metric\n(§20 — 'knowledge score' only, in this document's scope)"]
    Type --> Period["period: daily / weekly / monthly / all_time"]
    Period --> Scope["scope: global / country / friends\n(+ regional, reading_room — not approved, §23/§25)"]
    Scope --> Entries["leaderboards.entries\n(rank, score per account)"]
```
*Caption: this is the Knowledge Score → Leaderboard Flow diagram requested for this document, showing the three independent axes (`type`, `period`, `scope`) that together select a single leaderboard's entries — not a formula for computing score itself.*

### 19.2 Composability

Every approved `(type, period, scope)` combination is, in principle, an independently computable leaderboard row — e.g., `('knowledge score', 'weekly', 'global')` and `('knowledge score', 'weekly', 'country')` are two distinct `leaderboards.leaderboards` rows, each with its own `leaderboards.entries` set. This document does not assert that every combination is actually pre-computed or exposed; which combinations are materialized in practice is a product/operational decision outside this document's architectural scope, `[PLACEHOLDER: not specified in any source document which (type, period, scope) combinations are actually generated in production]`, logged as Open Question OQ-03 (Section 52).

---

## 20. Leaderboard Categories

"Category," in the Document Request's usage, maps to `leaderboards.leaderboards.type` — a free `varchar(32)`, not a closed enum (`NIBLAN-DBA-SPEC-001` §26.4). Per Section 11.2's finding, exactly one type value is within this document's approved scope:

| `type` Value | Meaning | In This Document's Scope? |
|---|---|---|
| `'knowledge score'` | Total Knowledge Score, understood per `NIBLAN-KF-001` Section 13 as the "Total KS leaderboard" | **Yes** — this document's sole in-scope category |
| `'reading_streak'` | Named as a schema example (`NIBLAN-DBA-SPEC-001` §26.4) | **No** — explicitly excluded by the Document Request ("Learning Continuity Streak MUST NOT be defined in this document"); governed, if ever built out, by a future Streaks document |
| Category-level KS (e.g., a per-topic or per-`forest.nodes`-category ranking, distinct from Total KS) | `NIBLAN-KF-001` Section 21 describes Category KS as a concept, but no `leaderboards.leaderboards.type` value for it is named in any source document | **Not approved** — `[PLACEHOLDER: category-scoped (as opposed to Total KS) leaderboard type — not specified in NIBLAN-DBA-SPEC-001 or NIBLAN-KF-001]`, logged as Open Question OQ-04 (Section 52) and `ADR-CANDIDATE-LDB-03` (Section 51) |

Because `type` is an open `varchar`, adding a new category in the future (e.g., a Category-KS leaderboard, once OQ-04 is resolved) requires no schema migration — only an application-layer decision to begin populating `leaderboards.leaderboards` rows with a new `type` string, plus a corresponding update to this document's Section 20 table. This is a materially lower-friction extension path than Sections 23/25's scope gaps, which do require an enum migration.

---

## 21. Global Rankings

**Approved.** `scope = 'global'` ranks all eligible accounts against each other with no filtering boundary. This is the simplest, most fully schema-backed ranking scope this document defines — an `entries` row set for a given `(type='knowledge score', period, scope='global')` leaderboard contains one row per eligible account, ordered by `rank`.

### 21.1 Eligibility

Whether every account is automatically eligible for the Global scope, or whether an opt-in/opt-out mechanism (Section 30) gates inclusion, is addressed in Section 30 — this section defines only the scope's comparison boundary (none), not its visibility rules.

---

## 22. Country Rankings

**Approved.** `scope = 'country'` ranks accounts within the same country against each other. `leaderboards.entries` carries no explicit `country` column — the scoping filter is implicit in which `leaderboards.leaderboards` row (a `scope='country'` row is presumably instantiated per-country, or carries an implicit country association not shown in Section 26.4's Data Dictionary).

> `[PLACEHOLDER: NIBLAN-DBA-SPEC-001 §26.4's Data Dictionary for leaderboards.leaderboards does not show a country/region identifier column, yet leaderboards_scope='country' requires one to know which country a given leaderboard row represents — either a country column is missing from the published Data Dictionary excerpt, or country is encoded elsewhere (e.g., as part of a composite type value, such as 'knowledge score:US'). Not specified in any source document.]`, logged as Open Question OQ-05 (Section 52).

This gap does not block documenting the scope's *intent* (compare accounts within the same country, presumably sourced from `users.profiles`' country field, per the platform's general internationalization data model referenced in sibling documents) — it blocks specifying the exact mechanism, which this document does not invent.

---

## 23. Regional Rankings

**Not approved.** No `'regional'` value exists in `leaderboards_scope` (Section 11.1's Finding One). "Regional" is not defined by any source document as distinct from "Country" — it is `[PLACEHOLDER: undefined granularity — a region could mean sub-country (e.g., a US state), a country grouping (e.g., "Southeast Asia"), or something else entirely; no source document defines this term]`.

| Attribute | Value |
|---|---|
| Direction | Extend `leaderboards_scope` with a `'regional'` value, once "region" is defined as a concrete data concept (contingent on Section 22's own country-representation gap being resolved first, since regional ranking presumably builds on top of whatever country/geography model country ranking ultimately uses) |
| Trigger Condition | Not quantified in any source document |
| Current Status | Not implemented; no schema exists; recommend as `ADR-CANDIDATE-LDB-01` (Section 51) |

This document does not describe regional-ranking computation, boundary definition, or display rules beyond the above, consistent with Master Prompt Section 25's prohibition on fully specifying unbuilt work.

---

## 24. Friends Rankings

**Approved.** `scope = 'friends'` ranks accounts within a reader's social graph against each other. Per `NIBLAN-BE-ARCH-001` Section 70.2's Inter-Module Dependency Matrix, `leaderboards`/`forest`'s row shows a `Sync (narrow)` dependency to `users` — the module that owns the social graph (`NIBLAN-BE-ARCH-001` Section 18's Module Boundaries table: "users: Profiles, social graph, preferences, device tokens"). This document treats that existing `forest → users` sanctioned path as the mechanism by which a Friends-scoped leaderboard query would determine which accounts belong in a given reader's friends comparison set — a read-time filter applied against `users`' social graph, not a `leaderboards.*` schema element of its own. The exact query contract (does the Leaderboards module call a `users` service interface synchronously per request, or does it consume a periodically-refreshed friends-list cache) is `[PLACEHOLDER: not specified in any source document]`, logged as Open Question OQ-06 (Section 52).

---

## 25. Reading Room Rankings

**Not approved.** No `'reading_room'` value exists in `leaderboards_scope` (Section 11.1's Finding One). Unlike Section 23's Regional gap (which is also conceptually undefined), a Reading-Room-scoped leaderboard has a clear, well-defined comparison boundary — "accounts who are or were members of a specific `reading_rooms.rooms` row" (`NIBLAN-RR-001` Section 15's approved `Member` entity) — but no cross-module dependency path from `leaderboards`/`forest` to `reading_rooms` is approved in `NIBLAN-BE-ARCH-001` Section 70.2 (the `forest` row shows `Async (Outbox in)` from `reading_rooms`, meaning `forest` may consume Reading-Rooms-published events for Knowledge Score-awarding purposes, per `knowledge_score_source_type`'s implicit coverage — but this is a one-way, Knowledge Score-crediting relationship, not a membership-query relationship a Reading-Room-scoped leaderboard would need to determine *who to compare*).

| Attribute | Value |
|---|---|
| Direction | Extend `leaderboards_scope` with a `'reading_room'` value, plus a mechanism for a Reading-Room-scoped leaderboard query to determine current/past room membership — most plausibly a new `Sync (narrow)` or `Read (sanctioned)` dependency path from `leaderboards`/`forest` to `reading_rooms`, requiring a `NIBLAN-BE-ARCH-001` §70.2 Dependency Matrix update |
| Trigger Condition | Not quantified in any source document |
| Current Status | Not implemented; no schema exists; no dependency path exists; recommend as `ADR-CANDIDATE-LDB-02` (Section 51) |

This document does not describe Reading-Room-ranking membership-boundary rules, persistence-after-room-ends behavior, or display integration with `NIBLAN-RR-001`'s own UI beyond the above.

---

## 26. Educational Organization Rankings (Future Extension)

**Not approved — explicitly marked Future Extension by the Document Request itself.** No concept of an "Educational Organization" (a school, an institution, a cohort of learners administratively grouped together) appears in any of the twelve source documents supplied for this generation — not in `NIBLAN-DBA-SPEC-001`'s schema, not in `NIBLAN-AUTH-001`'s account model, not in `users.*`. Per the Anti-Hallucination Protocol (Master Prompt Section 21), this document does not guess at what an "Educational Organization" entity would contain (an institution name, a member roster, an administrator role distinct from platform Admin are all plausible but unconfirmed).

| Attribute | Value |
|---|---|
| Direction | An Educational-Organization entity (likely a new schema, possibly its own module) would need to exist before an Educational-Organization-scoped leaderboard could be built on top of it — this is a prerequisite data-model question, not solely a `leaderboards_scope` enum extension |
| Trigger Condition | Not quantified in any source document; the Document Request itself defers this to future architecture |
| Current Status | Not implemented; no schema exists; no organization concept exists anywhere in approved architecture; recommend as `ADR-CANDIDATE-LDB-04` (Section 51), contingent on a prerequisite Educational Organization data-model decision outside this document's scope |

This document does not describe organization-ranking design beyond the above, consistent with Master Prompt Section 25's prohibition on fully specifying unbuilt work and the Document Request's own explicit "(Future Extension)" labeling.

## 27. Ranking Lifecycle

A `leaderboards.entries` row's lifecycle is governed entirely by the batch snapshot process (Section 28) — it has no independent state machine or status enum of its own (unlike, e.g., `podcasts_show_status` or `achievements` lifecycle states in sibling documents). Its lifecycle is a period-bounded existence: created by a snapshot run, valid for its `[period_start, period_end]` window, and superseded (not updated in place across periods — Section 28.2) by the next period's snapshot.

```mermaid
stateDiagram-v2
    [*] --> Pending : leaderboards.leaderboards row exists,\nno entries yet for current period
    Pending --> Computing : Snapshot job begins (§28)
    Computing --> Published : entries UPSERTed,\nrank/score populated
    Published --> Archived : period_end reached,\nsucceeded by next period's snapshot
    Archived --> [*]
```
*Caption: this is the Ranking Lifecycle diagram requested for this document. `Pending`/`Computing`/`Published`/`Archived` are this document's own descriptive labels for the batch-recomputation process's phases — they are not approved enum values (no `leaderboards_entries_status` type exists in `NIBLAN-DBA-SPEC-001` §26.3) and must not be treated as database-level states in implementation.*

### 27.1 Business Rules

- `leaderboards.entries` is "fully recomputed per period by a batch job... safe to truncate-and-rebuild per period" (`NIBLAN-DBA-SPEC-001` §26.4, verbatim) — the lifecycle above is a description of that batch process's phases, not a per-row status field.
- `uq_entries_leaderboard_account_period` (the unique constraint on `(leaderboard_id, account_id, period_start)`) means a given account has at most one entry per leaderboard per period — no duplicate ranking rows.

---

## 28. Snapshot Architecture

> **Architecture only, per the Document Request's explicit instruction — do NOT define implementation algorithms.**

### 28.1 Snapshot Generation

```mermaid
flowchart TD
    A["Scheduled trigger:\nleaderboard_snapshot job, daily 00:05 UTC\nNIBLAN-BE-ARCH-001 §41.3"] --> B["Acquire distributed lock (redsync)\nNIBLAN-BE-ARCH-001 §41.1"]
    B --> C{"Lock acquired?"}
    C -- No --> D["Skip — another pod already running this cycle"]
    C -- Yes --> E["For each (type, period, scope) combination\ndue for this cycle:"]
    E --> F["Read KS Ledger (knowledge_forest.ledger)\nvia NIBLAN-KF-001 §13's read-only path"]
    F --> G["Compute rank order\n(architecture: not this document's concern\nhow ties/exact computation occurs beyond §32)"]
    G --> H["INSERT ... ON CONFLICT UPSERT\ninto leaderboards.entries\nNIBLAN-DBA-SPEC-001 §26.8"]
    H --> I["Publish Leaderboard Snapshot Generated event\n(§49, recommended)"]
    I --> J["Release lock"]
```
*Caption: this is the Snapshot Generation Flow diagram requested for this document. Composes the already-approved Scheduler pattern (`NIBLAN-BE-ARCH-001` Section 41, distributed-lock-guarded scheduled job) with the already-approved batch-recomputation performance note (`NIBLAN-DBA-SPEC-001` §26.8) — no new infrastructure mechanism is introduced.*

### 28.2 Refresh Lifecycle

Per `NIBLAN-BE-ARCH-001` Section 41.3's Scheduled Job Catalog, the `leaderboard_snapshot` job runs **daily at 00:05 UTC**, described there as "Snapshot daily/weekly/monthly leaderboard positions for historical records," owned by the `forest` module. This is the sole approved refresh cadence fact — whether `weekly` and `monthly` period leaderboards are recomputed on every daily run (redundantly, but idempotently, via the `ON CONFLICT` upsert) or only on their own period boundary is `[PLACEHOLDER: not specified beyond the single daily cron trigger in NIBLAN-BE-ARCH-001 §41.3]`, logged as Open Question OQ-07 (Section 52).

### 28.3 Historical Storage

Per `NIBLAN-BE-ARCH-001` Section 41.3's job description ("for historical records") and Section 27's Archived lifecycle phase: each period's `leaderboards.entries` rows, once superseded, remain in the table (the batch job "truncate-and-rebuild[s] per period" — meaning per-period rows are replaced only within that period's own `period_start`, not across periods; a new period gets new rows, not an overwrite of the prior period's rows, since the unique constraint is scoped to `period_start`). This is the schema-level mechanism behind Section 34's Historical Snapshots.

### 28.4 Incremental Updates

**Not approved as a distinct mechanism.** `NIBLAN-DBA-SPEC-001` Section 26.4 describes only full per-period recomputation ("fully recomputed," verbatim) — there is no approved incremental/delta-update mechanism (e.g., adjusting only the entries affected by a single new Knowledge Score transaction rather than recomputing the full leaderboard). This is a deliberate simplicity/correctness tradeoff already made at the schema level, not a gap this document flags for resolution — full recomputation is the approved design.

### 28.5 Cache Strategy

Restated from `NIBLAN-DBA-SPEC-001` Section 26.4 and Section 51.1 (Redis Usage Patterns, "Hot counters: Real-time leaderboard rank... Authoritative in Redis between batch recomputations") and `NIBLAN-BE-ARCH-001` Section 49.3's cache-key table (`niblan:leaderboard:global:weekly`, a Redis sorted set/ZSET): live "current rank" reads for a logged-in user are served from a Redis ZSET, **not** a live query against `leaderboards.entries` — the Postgres table is refreshed only at snapshot cadence (Section 28.2), while the Redis ZSET is understood to be the faster-moving, request-time-authoritative structure between those snapshots. Whether the Redis ZSET is itself only updated at snapshot time (in which case "authoritative between batch recomputations" simply means "the last snapshot's values, served fast") or whether it receives incremental live updates between snapshots (which would imply a mechanism Section 28.4 just found not approved) is `[PLACEHOLDER: NIBLAN-SAD-001 §20's "Redis sorted sets are authoritative between scheduled recomputations" phrasing does not fully resolve whether Redis itself receives live incremental writes or is simply refreshed wholesale at each snapshot]`, logged as Open Question OQ-08 (Section 52).

### 28.6 Read Optimization

`idx_knowledge_ledger_account_id_created_at` and the materialized `knowledge_forest.knowledge_projection` view (`NIBLAN-DBA-SPEC-001` §26.4.1) mean the snapshot job never sums the raw ledger per account from scratch — it reads the already-maintained rollup. `leaderboards.entries` itself, once populated, supports efficient top-N and current-rank reads via its own indexing (not detailed further in `NIBLAN-DBA-SPEC-001` §26.4 beyond the unique constraint), backed by the Redis ZSET (Section 28.5) for the highest-frequency read path.

---

## 29. Refresh Strategy

Restated and consolidated from Sections 28.1–28.2: refresh is **scheduled, not event-driven** — a single daily cron trigger (`leaderboard_snapshot`, `NIBLAN-BE-ARCH-001` §41.3) drives recomputation for whichever `(type, period, scope)` combinations are due, guarded by a distributed lock (`redsync`, `NIBLAN-BE-ARCH-001` §41.1) to prevent duplicate concurrent runs across worker pods. This document does not define a real-time, event-driven refresh path (e.g., recomputing immediately on every new Knowledge Score transaction) — that would contradict Section 28.4's finding that only full, scheduled recomputation is approved.

```mermaid
sequenceDiagram
    participant Scheduler as Scheduler (§41.1)
    participant Lock as Redis (redsync)
    participant Job as leaderboard_snapshot Job
    participant KSLedger as knowledge_forest.knowledge_projection (KS Ledger rollup)
    participant Entries as leaderboards.entries
    participant Redis as Redis ZSET (live rank cache)

    Scheduler->>Lock: Acquire distributed lock
    Lock-->>Scheduler: Granted
    Scheduler->>Job: Execute
    Job->>KSLedger: Read current totals per eligible account
    Job->>Entries: UPSERT rank/score rows for due (type, period, scope) combos
    Job->>Redis: Refresh ZSET(s) from newly computed entries
    Job->>Lock: Release lock
```
*Caption: this is the Refresh Flow diagram requested for this document.*

---

## 30. Ranking Visibility

**Not schema-backed as an explicit opt-in/opt-out column.** Neither `leaderboards.leaderboards` nor `leaderboards.entries` (`NIBLAN-DBA-SPEC-001` §26.4) carries a visibility/opt-out flag of its own. `NIBLAN-KF-001` Section 21 (Knowledge Ownership) does establish that Category KS visibility is reader-controlled ("Comparable: via Leaderboards... which already rank accounts by `knowledge score`") but does not name the specific mechanism by which a reader could exclude themselves from a leaderboard entirely. Per the Leaderboard Philosophy's Healthy Motivation principle (Section 12.6), this document recommends — without asserting as approved — that ranking visibility be reader-configurable, most plausibly via a `users.preferences` flag (owned by the `users` module, consumed not owned by Leaderboards, mirroring the pattern `NIBLAN-AI-001` Section 48.1 already establishes for `ai_personalization_opt_in`). `[PLACEHOLDER: ranking visibility opt-in/opt-out mechanism — not specified in any source document]`, logged as Open Question OQ-09 (Section 52) and `ADR-CANDIDATE-LDB-05` (Section 51).

An account excluded from ranking visibility, if this mechanism is later approved, would most plausibly be excluded from `leaderboards.entries` generation entirely (never appearing, rather than appearing with a masked identity) — but this document does not select between exclusion-from-generation and masked-inclusion, since doing so would assert a design ahead of an approved mechanism.

---

## 31. Public Profile Integration

Per `NIBLAN-KF-001` Section 37 (User Profile Integration, cross-referenced not restated here): a reader's profile is where accumulated Knowledge Score is displayed. This document extends that integration point to state — architecturally, not as a schema fact — that a reader's current rank(s) (per visible scope, Section 30) are a plausible profile-page element, read via `LeaderboardQueryService` (Section 18) at page-load time against the Redis ZSET (Section 28.5), not via a live Postgres query. No `users.profiles` column stores a denormalized "current rank" value — rank is always fetched fresh from the Leaderboards module's own read path, never cached redundantly inside the `users` schema, consistent with Module Boundaries (`NIBLAN-DBA-SPEC-001` §17: no module owns another module's derived data).

```mermaid
sequenceDiagram
    actor Viewer as Viewer (any account, or anonymous — §44's OQ-13)
    participant API as Leaderboards API
    participant Redis as Redis ZSET (§28.5)
    participant Vis as Visibility Check (§30, if approved)
    participant PG as leaderboards.entries (fallback)

    Viewer->>API: GET /api/v1/leaderboards/{scope}/{period}/top
    API->>Vis: Filter accounts opted out (proposed, §30)
    API->>Redis: ZRANGE top-N
    alt Redis hit
        Redis-->>API: Ranked entries
    else Redis miss / cold start
        API->>PG: Fallback read of last snapshot
        PG-->>API: Ranked entries
    end
    API-->>Viewer: 200 OK {rankings}
```
*Caption: this is the Public Ranking Flow diagram requested for this document. The Redis-primary/Postgres-fallback read pattern mirrors Section 28.5's cache strategy exactly; the visibility filter step is explicitly marked proposed, not approved, consistent with Section 30's own disposition.*

---

## 32. Tie-breaking Strategy

**Not specified in any source document.** `leaderboards.entries.score` is a `bigint` (`NIBLAN-DBA-SPEC-001` §26.4) — ties (two accounts with identical KS within the same period) are architecturally possible and not addressed by any approved rule. Per the Document Request's own instruction to generate a dedicated tie-breaking flow diagram, this document presents the *decision points* a tie-breaking rule would need to resolve, without selecting an answer:

```mermaid
flowchart TD
    A["Two or more accounts have identical score\nwithin the same (type, period, scope) leaderboard"] --> B{"Tie-break by\nearlier achievement of that score?"}
    B -- "Not specified" --> C{"Tie-break by\naccount creation date?"}
    C -- "Not specified" --> D{"Tie-break by\naccount_id (arbitrary but deterministic)?"}
    D -- "Not specified" --> E["No approved rule — rank assignment\nfor tied scores is Undetermined"]
```
*Caption: this is the Tie-breaking Flow diagram requested for this document, rendered as an explicit decision-point enumeration rather than a resolved algorithm, since no source document approves any of the candidate rules shown. `[PLACEHOLDER: tie-breaking rule — not specified in any source document]`, logged as Open Question OQ-10 (Section 52) and `ADR-CANDIDATE-LDB-06` (Section 51).*

Whatever rule is eventually chosen, it must be **deterministic** (the same tied inputs always produce the same rank ordering) to satisfy Section 41's Fairness Model — this document asserts that one constraint on the eventual rule without selecting the rule itself.

---

## 33. Ranking History

A reader's own historical rank across past periods is reconstructable from `leaderboards.entries`' retained per-period rows (Section 28.3) — filtering `WHERE account_id = ? AND leaderboard_id = ? ORDER BY period_start`. No dedicated "ranking history" aggregation table or API-shaped view exists beyond this direct query pattern against the retained snapshot rows; this document does not assert one is needed, since the base table already supports the access pattern.

---

## 34. Historical Snapshots

Distinguishing "Ranking History" (Section 33, a single account's rank trajectory) from "Historical Snapshots" (a full leaderboard's complete standing at a past point in time): both are served by the identical mechanism — retained, period-scoped `leaderboards.entries` rows (Section 28.3) — queried either filtered to one account (Section 33) or filtered to one `(leaderboard_id, period_start)` for the full standing (this section). No separate archival table, compression strategy, or retention-limit policy is specified in any source document for how far back historical snapshots are retained. `[PLACEHOLDER: historical snapshot retention policy — not specified in any source document; contrast with knowledge_forest.ledger' own monthly-partitioning retention strategy, NIBLAN-DBA-SPEC-001 §26.8, which is not stated to apply identically to leaderboards.entries]`, logged as Open Question OQ-11 (Section 52).

## 35. Search Integration

**Not approved — a genuine gap, already independently identified by `NIBLAN-KF-001`.** Per `NIBLAN-KF-001` Section 48's finding, restated here as directly applicable to this document's own schema: no `forest`/`knowledge score`/`achievements`/`leaderboards` → `search` dependency path is approved in `NIBLAN-BE-ARCH-001` Section 70.2 — the `search` module's row lists sanctioned Read dependencies only on `books`, `articles`, and `podcasts` (`entity_type` values `'book'`/`'article'`/`'podcast_episode'`/`'forest_node'` — notably, `'forest_node'` **is** an approved `search.index_jobs.entity_type` value per `NIBLAN-DBA-SPEC-001` Section 30.3, referring to `forest.nodes`' topic taxonomy, not to leaderboard rankings). This means leaderboard standings are **not currently indexable or searchable** — a reader cannot, for example, search for "top-ranked readers in France."

**Recommended action**, mirroring `NIBLAN-KF-001`'s own `ADR-CANDIDATE-KF-05`: a PR to `NIBLAN-BE-ARCH-001` §70.2 adding a `search` → `forest` `Read (sanctioned)` cell (if not already added per that document's own recommendation, in which case this document's leaderboard rankings would ride the same approved path once it exists, requiring no separate dependency-matrix change of their own). Logged as Open Question OQ-12 (Section 52) and `ADR-CANDIDATE-LDB-07` (Section 51), explicitly cross-referencing `ADR-CANDIDATE-KF-05` rather than duplicating it.

---

## 36. AI Integration

Per the Document Request's AI Responsibilities instruction: **AI MAY** detect ranking anomalies, detect suspicious behavior, assist moderation, and generate ranking insights; **AI MUST NOT** modify rankings autonomously, change Knowledge Score, or override moderation decisions.

### 36.1 Capability Registry Gap

Checked against `NIBLAN-AI-001` Section 16's Capability Registry (the authoritative list of every AI capability the platform owns — "a capability not in this registry must not be built against the AI system's Internal Contracts," verbatim): **none of the four AI MAY capabilities named above has a registered Capability ID.** The seventeen registered capabilities (AI-CAP-001 through AI-CAP-017) cover summarization, Q&A, translation, quiz/flashcard generation, recommendation-signal provision, semantic search, and conversational-memory concerns — none addresses anomaly detection, suspicious-behavior detection, moderation-assistance, or ranking-insight generation for any domain, not just Leaderboards. This mirrors exactly the gap `NIBLAN-KF-001` Section 42 and Section 47.2 note for AI-assisted classification review, and the gap this document's own sibling `NIBLAN-POD-001` Section 38 notes for AI Topic Extraction — a now-recurring pattern across Tier 6 documents: business modules are requesting AI capabilities faster than `NIBLAN-AI-001`'s registry is being extended to cover them.

| AI MAY Capability | Nearest Registered Analog | Disposition |
|---|---|---|
| Detect ranking anomalies | None — no anomaly-detection capability of any kind is registered | Recommended new registry entry, `ADR-CANDIDATE-LDB-08` |
| Detect suspicious behavior | Loosely adjacent to `NIBLAN-KF-001`'s own AI-assisted classification-manipulation detection (Section 27 there), but that is scoped to classification/tagging, not ranking behavior specifically | Recommended new registry entry, `ADR-CANDIDATE-LDB-08` |
| Assist moderation | No general moderation-assistance capability is registered anywhere in `NIBLAN-AI-001` Section 16 (Books/Articles/Reading Rooms moderation is entirely human-driven per those documents' own Moderation sections) | Recommended new registry entry, `ADR-CANDIDATE-LDB-08` |
| Generate ranking insights | Loosely adjacent to Summarization (AI-CAP-003), but that capability's registered Consuming Modules are "Books, Articles" only, and its Data Sent to Model is chapter/article body text — not ranking data | Recommended new registry entry, `ADR-CANDIDATE-LDB-08` |

### 36.2 The Constraint Side Is Already Enforceable

Unlike the capability gap above, the **AI MUST NOT** side of this section requires no new registry entry to enforce — it is already structurally guaranteed by Architecture Principle AP-2 (Section 13): no write path from any AI-adjacent component to `leaderboards.entries`, `knowledge_forest.ledger`, or any moderation-decision table exists or is proposed anywhere in this document. An AI system with read-only access to ranking data (once Section 36.1's gap is resolved) would have no mechanism to write back a ranking change even if it attempted one — the constraint is enforced by the absence of a write path, not by a policy check that could fail.

```mermaid
flowchart TD
    Entries["leaderboards.entries"] -.->|"Read-only, once ADR-CANDIDATE-LDB-08 approved"| AI["AI System\nanomaly/suspicious-behavior detection"]
    AI -->|"Flags surfaced to"| ModQueue["admin.moderation_queue\n(§40)"]
    ModQueue --> HumanReview["Human moderator decision\n(§40, §41)"]
    HumanReview -.->|"NO write path exists"| Entries
    AI -.->|"NO write path exists\nAP-2, §13"| Entries
```
*Caption: this is the AI Processing Flow diagram requested for this document, showing both the (recommended, not-yet-approved) read path and the (structurally absent, by design) write path.*

---

## 37. Knowledge Forest Integration

Per the Document Request's explicit instruction, restated as this document's own governing constraint: **Leaderboards MUST consume Knowledge Score. Leaderboards MUST NEVER modify Knowledge Score. Knowledge Score MUST remain governed exclusively by `NIBLAN-KF-001`.**

### 37.1 The Consumption Path

Leaderboards reads from `knowledge_forest.account_totals` (the materialized rollup, `NIBLAN-DBA-SPEC-001` §26.4.1) and, where a snapshot needs transaction-level detail rather than the rollup, `knowledge_forest.ledger` directly (Section 28.1) — both read-only, both within the same physical module (Section 16.3), consistent with `NIBLAN-KF-001` Section 45's own description of this exact relationship ("leaderboard ranking is already, by construction, derived from KS, never a competing independent score").

### 37.2 The Non-Modification Guarantee

Restated from Architecture Principle AP-2 (Section 13): this document proposes zero write path from `leaderboards.*` to any `forest.*`/`knowledge score.*` table. This is not merely a stated intention — it is a structural absence, identical in kind to the guarantee `NIBLAN-ACH-001` Section 56.6's dependency diagram already establishes for its own relationship to Knowledge Forest ("No `achievements` → `forest` Outbox path is asserted in the write direction... the edge to `forest`/Knowledge Forest is explicitly Read-only").

### 37.3 Cross-Reference, Not Redefinition

Per the Document Request's explicit instruction ("Do NOT redefine Knowledge Score"), this document does not restate how KS is calculated, evidenced, or decayed — every fact in Sections 37.1–37.2 above is scoped to *how Leaderboards reads* KS, never to *what* KS is or *how* it is produced. For those questions, this document defers entirely to `NIBLAN-KF-001`.

---

## 38. Achievement Integration

Per the Document Request's explicit instruction: **Achievements MAY be displayed alongside rankings. Achievements MUST NEVER directly determine leaderboard order unless explicitly approved by future architecture.**

### 38.1 Display-Only Relationship

`achievements.account_achievements` (`NIBLAN-DBA-SPEC-001` §26.4, governed exclusively by `NIBLAN-ACH-001`) is a plausible read-only companion to a leaderboard entry's presentation — e.g., a public ranking view might show a badge icon (`NIBLAN-ACH-001` Section 20) alongside an account's rank. This document does not assert this presentation exists (it is a frontend/UX concern outside this document's architectural scope), only that it is architecturally permissible **as a read-only, order-non-affecting decoration**.

### 38.2 The Non-Determination Guarantee

Restated as a hard constraint mirroring Section 37.2: `leaderboards.entries.rank`/`score` are computed exclusively from the KS Ledger (Section 28.1) — no `achievements.*` table is read by the snapshot computation, and no achievement count, tier, or rarity factors into rank order anywhere in this document's domain model. 

**Zero-Reward Policy (ISS-01):** Achievements do **not** award Knowledge Score. Per `NIBLAN-ACH-001` §10.1, the `knowledge_score_reward` column is permanently held at `0`, and the `'achievement'` value in `knowledge_score_source_type` is deprecated and unused. Therefore, achievements have zero influence (direct or indirect) on a user's leaderboard rank. 

```mermaid
flowchart TD
    Achievement["Achievement unlocked\nachievements.account_achievements"] -.->|"NO path (Zero KS Reward)\n— achievements never factor into rank, §38.2"| KSLedger["KS Ledger (knowledge_forest.ledger)"]
    KSLedger --> Rank["leaderboards.entries.rank"]
    Achievement -->|"Read-only display alongside rank, §38.1"| Presentation["Public ranking presentation (frontend)"]
```

---

## 39. Administration

Per the platform-wide `admin` module Read-view pattern already established (`NIBLAN-BE-ARCH-001` Section 18's Module Boundaries table: `admin` reads other schemas "via scoped views, not direct table access"; Section 70.2's Dependency Matrix confirms a `Read-view` cell from `admin` to `forest`), Leaderboards inherits this pattern without modification: platform Admin accounts (RBAC scope, `NIBLAN-AUTH-001` Section 34) can read `leaderboards.*` via an Admin-scoped view for operational/support purposes (e.g., investigating a disputed rank), but hold no direct table grant and no Leaderboards-specific write capability beyond what Section 40 (Moderation) separately establishes.

```mermaid
flowchart TD
    Admin["Platform Admin\n(RBAC: moderate:chat-equivalent scope\nfor ranking review)"] -->|"Read-view, NIBLAN-BE-ARCH-001 §70.2"| LeaderboardsSchema["leaderboards.*\n(security_barrier view, §58.3 pattern)"]
    Admin -->|"Ranking Review Requested → decision"| ModQueue["Moderation queue, §40"]
    ModQueue -.->|"Confirmed abuse: adjustment\nflows through KS Ledger, NOT leaderboards.entries directly\n— AP-2, §13"| KSLedger["knowledge_forest.ledger\n(NIBLAN-KF-001, exclusive)"]
```
*Caption: this is the Administration Flow diagram requested for this document. Note the terminal arrow: even an Admin-confirmed ranking dispute is resolved by correcting the KS Ledger (via `NIBLAN-KF-001`'s own moderation-driven reduction mechanism, Section 24 there), never by directly editing a `leaderboards.entries` row — preserving AP-2/AP-3 (Sections 13, 28) even under administrative correction.*

---

## 40. Moderation

Because `leaderboards.entries` is a derived cache (Architecture Principle AP-3), Leaderboards-specific moderation is narrower in scope than content moderation in sibling modules (Books' reviews, Articles'/Podcasts' comments): there is no leaderboard-entry content to moderate (no free text, no user-submitted material) — only **disputes about whether a rank is legitimate**, which trace back to a Knowledge Score dispute (`NIBLAN-KF-001` Section 24, Moderation & Review) rather than a Leaderboards-owned moderation workflow of its own.

### 40.1 Ranking Review Requested

Per the Document Request's Event Catalog list ("Ranking Review Requested"), this document treats a rank dispute as: an account or observer flags a specific `leaderboards.entries` row as suspicious → the flag routes to `admin.moderation_queue` (the same queue `NIBLAN-ACH-001` Section 44 and `NIBLAN-KF-001` Section 24 already use) → a human moderator investigates the *underlying KS Ledger entries* (not the leaderboard row itself, which has no independent evidentiary content) → any correction is made via `NIBLAN-KF-001`'s own moderation-driven KS reduction mechanism → the next scheduled snapshot (Section 28) reflects the corrected standing. This document does not define a Leaderboards-specific moderation-decision workflow distinct from what `NIBLAN-KF-001` Section 24 already establishes for KS disputes generally, consistent with the Document Request's "avoid duplication" instruction.

```mermaid
flowchart TD
    Flag["Account or observer flags\na leaderboards.entries row as suspicious"] --> Event["Ranking Review Requested event, §49"]
    Event --> Queue["admin.moderation_queue\n(shared queue, NIBLAN-ACH-001 §44 / NIBLAN-KF-001 §24)"]
    Queue --> Investigate["Human moderator investigates\nunderlying knowledge_forest.ledger rows\n— NOT the leaderboards row itself, §40.1"]
    Investigate --> Decision{"KS Ledger entries\nconfirmed fraudulent?"}
    Decision -- No --> Close["Close review, no action"]
    Decision -- Yes --> Reverse["NIBLAN-KF-001 moderation-driven\nKS reduction (negative knowledge_forest.ledger row)"]
    Reverse --> NextSnapshot["Reflected automatically at next\nscheduled snapshot, §28 — no direct\nleaderboards.entries edit occurs"]
```
*Caption: this is the Moderation Flow diagram requested for this document, distinct from Section 39's Administration Flow (which shows Admin's read-access and review-initiation role) — this diagram traces the full investigation-to-correction path, terminating at the same KS-Ledger-only correction point Section 39's diagram already establishes.*

### 40.2 What This Document Does Not Define

Per the Document Request's own constraint ("Do NOT define moderation algorithms" — restated from the analogous instruction in `NIBLAN-POD-001`'s Document Request, applied here by the same principle), this document does not specify anomaly-detection thresholds, automated-flagging criteria, or a moderator decision rubric — only the routing architecture above.

---

## 41. Fairness Model

> **Dedicated architectural chapter, per the Document Request's explicit instruction.** Leaderboards MUST always represent verified educational accomplishment.

### 41.1 Merit-Based Ranking

Restated as this section's foundational guarantee: because every `leaderboards.entries.score` value derives exclusively from the KS Ledger (Section 37.1), and every KS Ledger insert must originate from an outbox-event-consuming worker rather than a direct user-facing write (`NIBLAN-DBA-SPEC-001` §26.4's Business Rule — "the primary anti-cheat boundary," verbatim), a rank cannot be forged by any path that bypasses evidenced educational activity. This is not a Leaderboards-specific guarantee this document invents — it is the KS Ledger's own approved anti-cheat design, inherited in full.

### 41.2 Educational Fairness

Because `leaderboards_scope` values (`global`/`country`/`friends`) compare accounts only within a stated, symmetric boundary — never weighting by account tenure, payment tier, or platform-usage frequency (Architecture Principle AP-1) — every account within a given scope competes on identical terms: same metric (`type='knowledge score'`), same time window (`period`), same comparison pool (`scope`).

### 41.3 Abuse Resistance and Fraud Resistance

Leaderboards' own contribution to abuse resistance is narrow and specific: because `leaderboards.entries` is fully rebuildable from the KS Ledger (AP-3), a fraudulent KS award that is later detected and reversed (`knowledge_forest.ledger` supports negative `amount` values for exactly this purpose, per `NIBLAN-DBA-SPEC-001` §26.4 — "Can be negative (revocation, e.g. fraud reversal)") is automatically reflected in the **next** scheduled snapshot with no separate Leaderboards-specific reversal logic required — the correction propagates for free, by construction, because Leaderboards never stores an independent record of *why* a score is what it is, only the current computed value.

### 41.4 Anti-Cheat Principles

| Principle | Enforcement Mechanism | Owning Layer |
|---|---|---|
| No client-forged score | KS Ledger inserts are worker-only, never a direct API write (`NIBLAN-DBA-SPEC-001` §26.4) | `NIBLAN-KF-001`, inherited |
| No leaderboard-entry forgery independent of KS | `leaderboards.entries` has no user-facing write endpoint of its own — it is populated exclusively by the batch snapshot job (Section 28.1) reading the KS Ledger | This document, structural |
| No stale/reversed-fraud persistence | Full per-period recomputation (Section 28.4) means a reversed Knowledge Score transaction cannot leave a "ghost" rank standing past the next snapshot cycle | This document, structural |
| No achievement-count gaming of rank | Section 38.2's structural non-determination guarantee | This document, structural |

### 41.5 Manual Review

Restated from Section 40.1: manual review of a disputed rank is performed against the underlying KS Ledger entries via `NIBLAN-KF-001`'s existing moderation workflow, not via a Leaderboards-specific review mechanism.

### 41.6 Transparency

Per Leaderboard Philosophy's Knowledge Transparency principle (Section 12.7): every `leaderboards.entries.score` value is, in principle, traceable back to specific `knowledge_forest.ledger` rows for the relevant account and period — this document does not specify whether that traceability is exposed through a user-facing "why is my score X" feature (a frontend/product decision, `[PLACEHOLDER: not specified]`), only that the underlying data model supports it architecturally.

### 41.7 Auditability

Because both the KS Ledger (`knowledge_forest.ledger`) and, per `NIBLAN-DBA-SPEC-001`'s platform-wide audit conventions, `admin.moderation_queue` decisions are retained durably, a disputed rank's full resolution history — the original transactions, any reversal, and the moderation decision — is reconstructable after the fact. `leaderboards.entries` itself, being a rebuildable cache (AP-3), is not independently the audit trail — the audit trail lives entirely in the KS Ledger and the moderation queue, both outside this document's schema ownership but both readable by this document's own module for review purposes (Section 39).

---

## 42. Anti-Abuse Architecture

Distinguishing this section from Section 41 (Fairness Model, principles) and Section 40 (Moderation, human-review routing): this section addresses the **structural** question of what prevents abuse from reaching a leaderboard in the first place, consolidated as a single reference.

```mermaid
flowchart TD
    UserAction["User-facing action\n(reading, listening, AI session, etc.)"] --> OutboxEvent["Outbox domain event\n(e.g., content.chapter_read)"]
    OutboxEvent --> Worker["Outbox-consuming worker\nNIBLAN-KF-001 §16"]
    Worker -->|"ONLY approved write path"| KSLedger["knowledge_forest.ledger"]
    DirectAPI["Direct user-facing API call\nattempting to write Knowledge Score"] -.->|"NO path exists — structurally blocked"| KSLedger
    KSLedger --> Snapshot["Snapshot job, §28"]
    Snapshot --> Entries["leaderboards.entries"]
    DirectAPI2["Direct user-facing API call\nattempting to write leaderboards.entries"] -.->|"NO path exists — no such endpoint, §41.4"| Entries
```
*Caption: consolidates Sections 41.1 and 41.4's structural guarantees into a single diagram — the two dotted "NO path exists" arrows are this document's Anti-Abuse Architecture in full: abuse is prevented not by a runtime check that could fail, but by the absence of any write mechanism other than the one, worker-mediated, event-sourced path.*

No rate-limiting, velocity-check, or statistical-anomaly-detection mechanism specific to Leaderboards is approved beyond the platform-wide API rate limiting already established (`NIBLAN-BE-ARCH-001` Section 30.2) — Section 36.1's recommended AI-assisted anomaly detection, if approved, would be an additional, complementary layer on top of this structural guarantee, not a replacement for it.

## 43. Privacy

Per the platform-wide GDPR/retention posture already established (`NIBLAN-DBA-SPEC-001` Section 62, cited identically by every prior Tier 6 document) and Section 30's ranking-visibility discussion: an account's presence in `leaderboards.entries` is, once Section 30's opt-in/opt-out mechanism is approved, subject to that reader's own visibility choice. Absent that mechanism today, no privacy-specific exclusion exists — every eligible account appears in every scope it qualifies for. Account deletion (`NIBLAN-DBA-SPEC-001` Section 62.2's erasure/anonymization sweep, inherited without modification) would remove or anonymize an account's `leaderboards.entries` rows exactly as it does for any other account-linked derived-cache row — this document does not specify hard-delete-vs-anonymize for this specific table, since `leaderboards.entries` is a rebuildable cache (AP-3) that would simply exclude a deleted account from the *next* snapshot regardless of what happens to its historical rows, making the distinction lower-stakes than for a system-of-record table.

`leaderboards.entries.account_id` is, per the platform-wide Data Classification posture (`NIBLAN-DBA-SPEC-001` Section 60), at minimum an **Internal**-classified field when a ranking is scoped to non-public visibility (e.g., a Friends-scoped leaderboard, where the comparison pool itself is private social-graph information owned by `users`) — this document does not assign it a more restrictive classification than that inherited context implies, since no source document does either.

---

## 44. Security

Restated from Section 41's Fairness Model and Section 42's Anti-Abuse Architecture, viewed through a security lens: the primary security property this document's domain model provides is that `leaderboards.entries` has **no direct external attack surface for write forgery** — no endpoint accepts a client-supplied rank or score. The read surface (public ranking queries, Sections 21–25) carries the same platform-wide API security posture as any other read endpoint (`NIBLAN-BE-ARCH-001` Section 30's Middleware Chain: rate limiting, authentication where the scope requires it — e.g., a Friends-scoped query requires an authenticated account to resolve "whose friends," while a Global-scoped top-N query may be servable to anonymous requests, `[PLACEHOLDER: not specified in any source document whether Global leaderboard reads require authentication]`, logged as Open Question OQ-13, Section 52).

| Threat | Mitigation | Owning Layer |
|---|---|---|
| Forged leaderboard entry via direct API write | No such endpoint exists (Section 41.4) | This document, structural |
| Forged KS feeding a legitimate-looking rank | Inherited KS Ledger anti-cheat boundary (Section 41.1) | `NIBLAN-KF-001`, inherited |
| Scraping/enumeration of the Friends scope to infer social-graph membership | Not addressed by any source document — a Friends-scoped leaderboard's very existence for an account could leak social-graph information to an observer who can query it | `[PLACEHOLDER: not specified]`, logged as Open Question OQ-14 (Section 52) |
| Snapshot-job resource exhaustion (an unbounded number of `(type, period, scope)` combinations) | Distributed lock (Section 29) prevents duplicate concurrent runs; combination count is bounded by the small number of approved scope/period/type values (Section 19.2) | This document, structural, given current approved scope |

---

## 45. Performance

Restated from `NIBLAN-DBA-SPEC-001` Section 63 (the platform's Performance Targets table, already cited identically by every prior Tier 6 document): "Leaderboard top-100 read (Redis-backed)" targets **p50 < 3ms, p99 < 20ms** — the sole leaderboard-specific latency figure named in any approved document, applying to the Redis ZSET read path (Section 28.5), not to a live Postgres query against `leaderboards.entries` (which is never the request-time read path once the ZSET is populated). No latency target is named for the snapshot-generation batch job itself, since it is an off-peak scheduled process, not a request-latency-sensitive path (`NIBLAN-DBA-SPEC-001` §26.8: "batch recomputation is scheduled off-peak").

---

## 46. Scalability

`leaderboards.entries` scales with `accounts × leaderboard combinations × retained periods` (Section 34) — materially smaller than the KS Ledger's own projected 2B+ row growth (`NIBLAN-KF-001` Section 52, citing `NIBLAN-DBA-SPEC-001` §26.8), since it is a derived, periodically-truncated-and-rebuilt structure rather than an append-only ledger. No partitioning strategy is named for `leaderboards.entries` in `NIBLAN-DBA-SPEC-001` Section 26.8 (which addresses only `knowledge_forest.ledger`' partitioning needs) — consistent with `NIBLAN-ACH-001` Section 53's identical finding that its own, much-smaller `achievements.*` tables require no partitioning strategy either. The primary scalability lever this document identifies is Section 34's unresolved retention-policy question (OQ-11) — unbounded historical retention would eventually make `leaderboards.entries` grow without bound despite its per-period truncate-and-rebuild design, since old periods' rows are never deleted, only superseded going forward (Section 28.3).

---

## 47. Observability

Per the platform-wide dashboard conventions (`NIBLAN-DBA-SPEC-001` Section 64/67, cited identically by every prior Tier 6 document): this module's dashboards should track, at minimum, `leaderboard_snapshot` job success/failure/duration (via the existing `background_job_total`/`background_job_duration_seconds` metrics, `NIBLAN-BE-ARCH-001` Section 47.2) and Redis ZSET read latency against the Section 45 target. No dedicated `leaderboards.observability` table or bespoke metric beyond the platform-wide standard metrics catalog (`NIBLAN-BE-ARCH-001` Section 47.2) is proposed — this document introduces no new observability infrastructure.

---

## 48. Analytics

**Not approved as a dedicated aggregation table** — mirrors the identical gap `NIBLAN-RR-001` Section 40.3 and `NIBLAN-ACH-001` Section 45 already find for their own modules. No `leaderboards.analytics` table exists; analytics (e.g., "how many accounts are visible on any leaderboard," "distribution of scores within the global scope") would be computed directly from `leaderboards.entries` and the KS Ledger, not from a dedicated aggregation structure.

---

## 49. Event Catalog

Per the Document Request: architectural event catalog only — trigger, producer, consumer, purpose — no messaging technology, no implementation. **None of the events below exists yet in `NIBLAN-BE-ARCH-001` §38.2's authoritative Event Catalog** — each requires a registration PR before implementation, consistent with the identical gap already logged by every prior Tier 6 document proposing new events (`NIBLAN-KF-001` OQ-06, `NIBLAN-ACH-001` Section 55).

| Event (Business Name) | Trigger | Producer Module | Consumer Module(s) | Architectural Purpose |
|---|---|---|---|---|
| Leaderboard Snapshot Generated | Batch snapshot job completes a `(type, period, scope)` recomputation (Section 28.1) | Leaderboards | Notifications (optional — e.g., "your weekly rank is ready"), Analytics | Signals a new, queryable snapshot is available |
| Ranking Updated | An individual account's `rank`/`score` changes between one snapshot and the next (Section 27) | Leaderboards | Notifications (optional — rank-change alerts), Public Profile (cache invalidation, Section 31) | Enables reactive UI/notification behavior without a live poll |
| Ranking Published | A `leaderboards.leaderboards` row's entries become publicly visible for the first time in a period (Section 27's `Published` phase) | Leaderboards | Search (pending Section 35's gap resolution), Notifications | Marks the point at which a scope's standings are considered final for that period |
| Ranking Archived | A period's entries are superseded by the next period's snapshot (Section 27's `Archived` phase) | Leaderboards | Analytics | Marks a historical snapshot as closed, feeding Section 34 |
| Ranking Visibility Changed | A reader toggles their own visibility preference (Section 30, if approved) | Leaderboards (or `users`, mechanism TBD per OQ-09) | Leaderboards (internal, drives inclusion/exclusion at next snapshot) | **Proposed**, contingent on Section 30's own open mechanism question |
| Ranking Review Requested | A rank dispute is flagged (Section 40.1) | Leaderboards (or Admin) | Admin (`admin.moderation_queue`), Knowledge Forest (investigation target) | Initiates the KS-Ledger-level dispute-review path, not a Leaderboards-owned decision |

```mermaid
flowchart TD
    Snapshot["Snapshot job, §28"] --> Generated["Leaderboard Snapshot Generated"]
    Generated --> Updated["Ranking Updated\n(per changed account)"]
    Generated --> Published["Ranking Published"]
    PeriodEnd["Next period's snapshot begins"] --> Archived["Ranking Archived"]
    VisibilityToggle["Reader toggles visibility, §30"] -.->|"Proposed"| VisChanged["Ranking Visibility Changed"]
    Flag["Rank flagged as suspicious"] --> ReviewReq["Ranking Review Requested"]
    ReviewReq --> ModQueue["admin.moderation_queue, §40"]
    Updated --> Notif["Notifications module"]
    Published --> Notif
```
*Caption: this is the Event Flow diagram requested for this document.*

---

## 50. Cross-Module Contracts

> **Dedicated architectural chapter, per the Document Request's explicit instruction.**

### 50.1 Consumed Modules

| Module | What Is Consumed |
|---|---|
| Knowledge Forest (`NIBLAN-KF-001`) | Read-only KS Ledger (`knowledge_forest.ledger`, `knowledge_forest.account_totals`) for snapshot computation (Section 37) — never written to |
| Achievements (`NIBLAN-ACH-001`) | Read-only, display-purpose-only (Section 38) — never factors into rank |
| Users | Social graph, for Friends-scoped comparison-pool resolution (Section 24); ranking-visibility preference, if Section 30's mechanism is approved |
| Authentication | Platform RBAC for admin/moderation actions (Section 39–40) |
| Admin | `admin.moderation_queue` (Section 40) |

### 50.2 Provided Services

`LeaderboardQueryService` and `LeaderboardSnapshotService` (Section 18) are internal to this module; no other module calls them synchronously beyond ordinary read access — all cross-module interaction is either a read-only dependency (Section 50.1) or Outbox-event-driven (Section 49), consistent with `NIBLAN-KF-001` Section 8.2's identical architectural philosophy.

### 50.3 Published Events

Section 49's catalog, in full.

### 50.4 Consumed Events

None currently — this document's snapshot job reads the KS Ledger directly (a synchronous read, Section 28.1), not via an event subscription. Should an event-driven incremental-update mechanism ever be approved (contingent on Section 28.4's finding being revisited), this section would need to list the triggering Knowledge Score-award events; today it does not.

### 50.5 Public Interfaces

No concrete endpoint catalog is defined here (Section 7's Scope boundary; `[PLACEHOLDER: pending a Tier 7 API Reference]`, consistent with every prior Tier 6 document's identical gap).

### 50.6 Dependency Matrix

```mermaid
flowchart TD
    Leaderboards["leaderboards.* (this document)"] -->|"Read-only, KS Ledger, §37"| Forest["forest / Knowledge Forest\nNIBLAN-KF-001"]
    Leaderboards -->|"Read-only, display only, §38"| Achievements["achievements.*\nNIBLAN-ACH-001"]
    Leaderboards -->|"Sync narrow, social graph, §24"| Users["users"]
    Leaderboards -.->|"Gap — no sanctioned path, §35"| Search["search"]
    Leaderboards -.->|"Gap — no sanctioned path, §36.1"| AI["ai"]
    Leaderboards -.->|"Gap — no sanctioned path, §25"| ReadingRooms["reading_rooms"]
    Leaderboards -->|"Outbox out, §49"| Notifications["notifications"]
    Admin["admin"] -->|"Read-view, §39"| Leaderboards
    Leaderboards -.->|"No relationship — §11.4, §16.4"| Tournaments["tournaments\n(bracket standings)"]
```
*Caption: this is the Cross-Module Dependencies diagram requested for this document. Solid edges are approved; dashed edges mark genuinely unsanctioned paths or explicit non-relationships, consistent with this document's discipline throughout. Three gaps are visible at a glance: Search (Section 35), AI (Section 36.1), and Reading Rooms (Section 25) — all logged as ADR candidates (Section 51), none silently assumed.*

## 51. ADR Candidates

Consolidated from every section above, in order of appearance.

| ADR Candidate | Topic | Raised In | Prerequisite |
|---|---|---|---|
| `ADR-CANDIDATE-LDB-01` | Extend `leaderboards_scope` with a `'regional'` value, once "region" is defined as a concrete data concept | Section 23 | Section 22's country-representation gap resolved first |
| `ADR-CANDIDATE-LDB-02` | Extend `leaderboards_scope` with a `'reading_room'` value, plus a `leaderboards` → `reading_rooms` dependency-matrix path | Section 25 | `NIBLAN-BE-ARCH-001` §70.2 Dependency Matrix update |
| `ADR-CANDIDATE-LDB-03` | Define a Category-KS (as opposed to Total-KS) `leaderboards.leaderboards.type` value | Section 20 | `NIBLAN-KF-001`'s own Category KS hierarchy questions (OQ-08 there) |
| `ADR-CANDIDATE-LDB-04` | Educational Organization ranking scope | Section 26 | A prerequisite Educational Organization data-model decision, outside this document's scope entirely |
| `ADR-CANDIDATE-LDB-05` | Ranking visibility opt-in/opt-out mechanism | Section 30 | None |
| `ADR-CANDIDATE-LDB-06` | Deterministic tie-breaking rule | Section 32 | None |
| `ADR-CANDIDATE-LDB-07` | `search` → `forest`/`leaderboards` Read-sanctioned dependency path | Section 35 | Cross-references, does not duplicate, `NIBLAN-KF-001`'s own `ADR-CANDIDATE-KF-05` |
| `ADR-CANDIDATE-LDB-08` | AI Capability Registry entries for ranking-anomaly detection, suspicious-behavior detection, moderation assistance, and ranking-insight generation | Section 36.1 | `NIBLAN-AI-001` Section 16 registry revision |

---

## 52. Open Questions

Consolidated Assumptions/Placeholders/Open Questions log, per Master Prompt Section 22–24's discipline, in order of appearance.

| # | Type | Statement | Section Reference | Resolution Path |
|---|---|---|---|---|
| OQ-01 | Unknown (Project State) | No formal Project State Snapshot was supplied for this generation | Section 11 | Supply on next generation cycle |
| OQ-02 | Observation | `NIBLAN-KF-001` Sections 44–45 do not cite `NIBLAN-ACH-001` or this document by name | Section 11.3 | Recommend a future `NIBLAN-KF-001` revision |
| OQ-03 | Placeholder | Which `(type, period, scope)` combinations are actually materialized in production is unspecified | Section 19.2 | Product/operational decision |
| OQ-04 | Placeholder | Category-scoped (vs. Total) KS leaderboard type not specified | Section 20 | `ADR-CANDIDATE-LDB-03` |
| OQ-05 | Placeholder | How `leaderboards.leaderboards` associates a row with a specific country is not shown in the published Data Dictionary | Section 22 | Confirm exact mechanism with the schema owner |
| OQ-06 | Placeholder | Friends-scope query contract (synchronous call vs. cached list) unspecified | Section 24 | Backend design decision, not necessarily an ADR |
| OQ-07 | Placeholder | Weekly/monthly recomputation cadence detail beyond the single daily cron trigger unspecified | Section 28.2 | Confirm with `NIBLAN-BE-ARCH-001` owner |
| OQ-08 | Placeholder | Whether the Redis ZSET receives live incremental updates or only wholesale snapshot refreshes is not fully resolved | Section 28.5 | Confirm with `NIBLAN-BE-ARCH-001`/`NIBLAN-SAD-001` owner |
| OQ-09 | Placeholder | Ranking visibility opt-in/opt-out mechanism unspecified | Section 30 | `ADR-CANDIDATE-LDB-05` |
| OQ-10 | Placeholder | Tie-breaking rule unspecified | Section 32 | `ADR-CANDIDATE-LDB-06` |
| OQ-11 | Placeholder | Historical snapshot retention policy unspecified | Section 34 | Product/operational decision |
| OQ-12 | Placeholder | Search integration path unsanctioned | Section 35 | `ADR-CANDIDATE-LDB-07` |
| OQ-13 | Placeholder | Whether Global leaderboard reads require authentication is unspecified | Section 44 | Backend/security design decision |
| OQ-14 | Placeholder | Friends-scope leaderboard existence could leak social-graph membership information to an observer | Section 44 | Security review recommended before Friends scope is exposed publicly |

---

## 53. Architecture Compliance Matrix

> **This matrix validates this document's internal consistency and non-conflict with each cited source; it is a self-review artifact under `NIBLAN-PROMPT-MASTER-001` Sections 44–45, not itself an Approval Matrix action under Section 19.**

| Reference Document | Compliance | Notes |
|---|---|---|
| `NIBLAN-PROMPT-MASTER-001` | Compliant | Versioning, Anti-Hallucination, Current-vs-Planned, and Diagram Consistency rules followed throughout; every gap is labeled ADR Candidate/Placeholder/Future Extension per explicit Document Request instruction |
| `NIBLAN-SAD-001` (Tier 2, Frozen) | Compliant | Knowledge Forest Core Domain classification (§25) cited, not altered; no Frozen decision contradicted |
| `NIBLAN-DBA-SPEC-001` (Tier 3, Approved) | Compliant | No new table, column, or enum asserted as current-state; both approved enums (`leaderboards_period`, `leaderboards_scope`) reproduced exactly; every scope/type gap explicitly reconciled (Sections 20, 23, 25, 26) |
| `NIBLAN-BE-ARCH-001` (Tier 4, Draft) | Compliant | Scheduler pattern (§41), Dependency Matrix (§70.2), cache patterns (§49) all cited exactly; three genuine dependency gaps (Search, AI, Reading Rooms) identified, not silently assumed |
| `NIBLAN-FE-ARCH-001` (Tier 5) | Compliant | No frontend-specific claim beyond profile-integration positioning (Section 31), consistent with this document's architecture-only scope |
| `NIBLAN-AUTH-001` (Draft) | Compliant | RBAC citations (Section 39) consistent with platform-wide pattern; no independent auth mechanism proposed |
| `NIBLAN-BOOKS-001` / `NIBLAN-ARTICLES-001` (Tier 6, Draft) | Compliant — Not Duplicated | No content-module architecture restated |
| `NIBLAN-RR-001` (Tier 6, Draft) | Compliant — Not Duplicated | Reading Room ranking scope explicitly reconciled as not-approved (Section 25) rather than assumed; no Reading Rooms architecture restated |
| `NIBLAN-AI-001` (Tier 6, Draft) | Compliant — Not Duplicated | Section 36.1 identifies a genuine Capability Registry gap rather than inventing a capability; no AI mechanics restated |
| `NIBLAN-KF-001` (Tier 6, Draft) | Compliant — Reconciled, Not Contradicted | Section 11.3 performs the schema-ownership reconciliation explicitly, mirroring `NIBLAN-ACH-001`'s own precedent; Knowledge Score is consumed, never redefined (Section 37) |
| `NIBLAN-ACH-001` (Tier 6, Draft) | Compliant — Reconciled, Not Contradicted | This document's Section 11.3/16.3 explicitly follows the precedent `NIBLAN-ACH-001` set for its own `achievements.*` ownership claim; Achievement Integration (Section 38) enforces the display-only, non-determining boundary the Document Request requires |

---

## 54. Review Checklist

```
- [ ] Document Control block complete and accurate (Section 1)
- [ ] Revision History reflects every substantive change (Section 2)
- [ ] Approval Matrix lists every required sign-off role (Section 3)
- [ ] No fabricated table, column, enum, event, or API beyond what NIBLAN-DBA-SPEC-001 §26.3–26.4 approves
- [ ] Every Assumption, Placeholder, and Open Question explicitly labeled and consolidated (Section 52)
- [ ] Terminology matches NIBLAN-KF-001 and NIBLAN-ACH-001 exactly (Knowledge Score, KS Ledger, Total KS)
- [ ] Every Mermaid diagram matches the prose/tables it illustrates
- [ ] Cross-references point to specific sections, not whole documents
- [ ] Core Philosophy constraints (never reward usage/login/popularity/followers/payment) verified against every ranking rule in Sections 19–26
- [ ] Knowledge Score is consumed, never modified or redefined, anywhere in this document (Section 37 verified against every other section)
- [ ] Achievements never directly determine rank order anywhere in this document (Section 38 verified)
- [ ] Seasonal leaderboards and Learning Continuity Streak are not defined anywhere in this document (Section 8 verified)
- [ ] Schema-ownership reconciliation with NIBLAN-KF-001 is explicit, not silently assumed (Section 11.3)
- [ ] Regional and Reading Room scopes are marked ADR Candidate, never asserted as current-state (Sections 23, 25)
```

---

## 55. Definition of Done

This document currently does **not** satisfy the Definition of Done for `Approved` status:

```
- [x] All structural elements of the Document Request's 50-item content list are present, consolidated into 56 sections per the disaggregated Tier 6 template
- [x] Zero unlabeled speculative content — every non-sourced claim is an explicit Assumption, Placeholder, or ADR Candidate (Sections 51–52)
- [x] Every table is complete — no "...", no "etc." inside a data dictionary or catalog row
- [x] Every Mermaid diagram renders valid syntax for its declared diagram type
- [x] Every cross-reference resolves to a real, named section in a real, named document
- [x] The schema-ownership reconciliation with NIBLAN-KF-001 (Section 11.3) is explicit and precedented
- [ ] Approval Matrix (Section 3) fully signed off — currently all Pending
- [ ] 8 ADR Candidates (Section 51) and 14 Open Questions (Section 52) resolved or explicitly accepted as known gaps
- [ ] NIBLAN-KF-001's own Sections 44–45 updated to cross-reference this document (OQ-02) — outside this document's authority to perform
```

Per Master Prompt Section 18's rule that a document failing any Definition of Done item is a draft, this document is correctly labeled `Draft`, version `0.1.0`.

---

## 56. Appendix

### Appendix A — Scope Reconciliation Quick Reference

| Requested Ranking Scope | `leaderboards_scope` Enum Status | This Document's Disposition |
|---|---|---|
| Global | Approved (`'global'`) | Current-state, Section 21 |
| Country | Approved (`'country'`) | Current-state, with a country-representation gap flagged, Section 22 |
| Regional | Not approved | ADR Candidate, Section 23 |
| Friends | Approved (`'friends'`) | Current-state, Section 24 |
| Reading Room | Not approved | ADR Candidate, Section 25 |
| Educational Organization | Not approved, explicitly Future Extension | Future Extension, Section 26 |

### Appendix B — Leaderboard Category (`type`) Quick Reference

| `type` Value | In This Document's Scope | Governing Constraint |
|---|---|---|
| `'knowledge score'` | Yes | Total Knowledge Score, per `NIBLAN-KF-001` §13 |
| `'reading_streak'` | No — explicitly excluded | Learning Continuity Streak document (not yet written) |
| Category-KS (undefined value) | No — not yet defined | `ADR-CANDIDATE-LDB-03` |
| Seasonal (undefined value) | No — explicitly excluded | Seasons Architecture (not yet written) |

### Appendix C — Document Validation Summary

| Check | Result |
|---|---|
| Section numbering matches Table of Contents | Verified — 56 numbered sections, no gaps or duplicates |
| Every Mermaid block declares a valid diagram type | Verified — `flowchart`, `sequenceDiagram`, `stateDiagram-v2`, `erDiagram`, `graph` types used |
| Core Philosophy constraints checked against every ranking-model section | Verified — no payment, follower, usage-frequency, or login-frequency factor appears anywhere in Sections 19–26 |
| Knowledge Score consumption-only boundary checked against every section | Verified — Section 37.2's structural non-modification guarantee is consistent with Architecture Principle AP-2 throughout |
| Achievement display-only boundary checked | Verified — Section 38.2's structural non-determination guarantee is consistent throughout |
| Schema-ownership reconciliation performed explicitly, not silently | Verified — Section 11.3, precedented by `NIBLAN-ACH-001` |
| Seasonal/Streak exclusions honored throughout | Verified — Section 8's exclusions are never violated in Sections 19–26 or elsewhere |

---

*End of NIBLAN Leaderboards Architecture v0.1.0 (Draft).*

*This document is Tier 6 in the Source of Truth Hierarchy, constrained by `NIBLAN-SAD-001` (Tier 2), `NIBLAN-DBA-SPEC-001` (Tier 3), `NIBLAN-BE-ARCH-001`/`NIBLAN-AUTH-001` (Tier 4), `NIBLAN-FE-ARCH-001` (Tier 5), and reconciled against sibling Tier 6 documents `NIBLAN-BOOKS-001`, `NIBLAN-ARTICLES-001`, `NIBLAN-RR-001`, `NIBLAN-AI-001`, `NIBLAN-KF-001`, and `NIBLAN-ACH-001` — with `NIBLAN-KF-001` and `NIBLAN-ACH-001` specifically, this document performs an explicit schema-ownership reconciliation (Section 11.3) rather than a silent assumption of authority.*
