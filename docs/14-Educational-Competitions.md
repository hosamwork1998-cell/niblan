# NIBLAN Educational Competitions Architecture

**Document Type:** Enterprise Module Architecture Specification
**Status:** Draft
**Lifecycle State:** Draft (Master Prompt Section 52.1)
**Classification:** Internal — Engineering Confidential

---

## 1. Document Control

> **ADR** = Architecture Decision Record — a documented choice about a significant architectural concern.


| Field | Value |
|---|---|
| Document Title | NIBLAN Educational Competitions Architecture |
| Document Code | NIBLAN-COMP-001 |
| Version | 0.1.0 |
| Owner | Staff Backend Engineer (Competitions Module) — role, not a named individual |
| Audience | Backend Engineering, Frontend Engineering, AI Systems Engineering, QA, Product, Trust & Safety / Moderation, DevOps/SRE |
| Related Documents | `NIBLAN-PROMPT-MASTER-001` v1.1.0 (governing), `NIBLAN-SAD-001` v1.0.0 (Tier 2, Frozen), `NIBLAN-DBA-SPEC-001` v1.0.0 (Tier 3, Approved/Frozen), `NIBLAN-BE-ARCH-001` v1.1.0 (Tier 4, Draft), `NIBLAN-FE-ARCH-001` v1.0.0 (Tier 5, Approved), `NIBLAN-AUTH-001` v0.1.0 (Draft), `NIBLAN-BOOKS-001` v0.1.0 (Draft), `NIBLAN-ARTICLES-001` v0.1.0 (Draft), `NIBLAN-RR-001` v0.2.0 (Draft), `NIBLAN-AI-001` v0.1.0 (Draft), `NIBLAN-KF-001` v0.1.0 (Draft), `NIBLAN-POD-001` v0.1.0 (Draft), `NIBLAN-ACH-001` v0.1.0 (Draft), `NIBLAN-LDB-001` v0.1.0 (Draft) |
| Storage Location | `docs/14-Educational-Competitions.md` |
| Review Cycle | Quarterly, or on any breaking change to the `tournaments.*` schema, the Outbox Event Catalog, or this document's Question Bank / Divisions / Titles reconciliations (Section 10) |

### Document Ownership Block

| Field | Value |
|---|---|
| Document Owner | Staff Backend Engineer (Competitions Module) |
| Technical Reviewer(s) | Competitions Module Engineering Lead (role), Staff Frontend Engineer, Knowledge Forest Module Owner (`NIBLAN-KF-001`), Leaderboards Module Owner (`NIBLAN-LDB-001`), Achievements Module Owner (`NIBLAN-ACH-001`) |
| Architecture Reviewer | Principal Software Architect |
| Final Approver | Principal Software Architect |
| Current Status (Lifecycle State) | Draft |
| Current Version | 0.1.0 |
| Last Review Date | 2026-07-03 |
| Next Scheduled Review | Upon Approval Matrix sign-off, or once `ADR-CANDIDATE-COMP-01` (Section 10) is resolved, whichever is sooner |

---

## 2. Revision History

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


| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 0.1.0 | 2026-07-03 | Staff Backend Engineer (Competitions Module) | Initial draft. Generated under `NIBLAN-PROMPT-MASTER-001` v1.1.0, reconciled against all thirteen prior approved/draft documents plus a Document Request establishing Educational Competitions as a knowledge-demonstration mechanism strictly subordinate to Knowledge Score, and forward-referencing a not-yet-written Seasons Architecture and Question Bank governance (Section 10). |

---

## 3. Approval Matrix

| Role | Approval Scope | Status |
|---|---|---|
| Staff Backend Engineer (Competitions Module) — Document Owner | Full document | Pending |
| Principal Software Architect | Architectural coherence, Question Bank / Divisions / Titles reconciliation (Section 10) | Pending |
| Chief Database Architect | Domain Model / schema consistency (Sections 14, 19–20) | Pending |
| Knowledge Forest Module Owner (`NIBLAN-KF-001`) | Knowledge Forest Integration, `knowledge_score_awarded` reconciliation (Section 44) | Pending |
| Leaderboards Module Owner (`NIBLAN-LDB-001`) | Leaderboard Integration (Section 47) | Pending |
| Achievements Module Owner (`NIBLAN-ACH-001`) | Achievement Integration (Section 46) | Pending |
| Head of Trust & Safety / Moderation | Anti-Cheat, Human Moderation, Appeals (Sections 39, 36–37) | Pending |
| AI Systems Engineering Lead | AI Responsibilities, AI Integration (Sections 35, 51) | Pending |

> **Status:** This document is `Draft`, version `0.1.0`. It has not passed the Definition of Done (Section 67) in full. See Section 10 for the central architectural findings this document raises and Section 64 for the complete Open Questions log.

---

## 4. Table of Contents

5. Vision
6. Purpose
7. Scope
8. Out of Scope
9. Business Context
10. Document Generation Notes (Project State & Architecture Conflict Detection)
11. Competition Philosophy
12. Architecture Principles
13. Module Responsibilities
14. Domain Model
15. Bounded Context
16. Aggregate Roots
17. Domain Services
18. Competition Lifecycle
19. Competition Bank Architecture (Question Bank)
20. Question Architecture
21. Competition Formats
22. Competition Types
23. One vs One Competitions
24. Public Competitions
25. Private Competitions
26. AI-Assisted Competitions
27. Competition Divisions
28. Matchmaking Architecture
29. Educational Fairness
30. Educational Integrity
31. Knowledge Category Matching
32. Difficulty Matching
33. Question Selection
34. Question Validation
35. AI Responsibilities
36. Human Moderation
37. Appeals
38. Match Review
39. Anti-Cheat
40. Spectator Mode
41. Results Architecture
42. Competition Knowledge Evidence
43. Competition History
44. Public Profiles
45. Competition Titles
46. Achievement Integration
47. Leaderboard Integration
48. Knowledge Forest Integration
49. Season Integration
50. Reading Room Integration
51. AI Integration
52. Notifications Integration
53. Search Integration
54. Administration
55. Privacy
56. Security
57. Performance
58. Scalability
59. Observability
60. Analytics
61. Event Catalog
62. Cross-Module Contracts
63. ADR Candidates
64. Open Questions
65. Architecture Compliance Matrix
66. Review Checklist
67. Definition of Done
68. Appendix

---

## 5. Vision

NIBLAN readers demonstrate what they know against each other, fairly and transparently, in structured educational competitions — never as a substitute for learning, never as entertainment for its own sake, and never in a way that lets competitive performance shortcut or inflate the platform's actual measure of knowledge.

## 6. Purpose

This document is the authoritative Tier 6 Module Architecture Specification for the Educational Competitions module, covering the `tournaments.*` schema (`NIBLAN-DBA-SPEC-001` §27) and the competition lifecycle, formats, matchmaking, fairness/integrity, and cross-module integration contracts built on top of it. It is grounded exclusively in facts already approved across all thirteen prior source documents, and — per Section 10 — in several forward-references to not-yet-written governing documents (a Seasons Architecture and a Question Bank governance specification) that this document explicitly declines to redefine.

## 7. Scope

This document covers: the approved `tournaments.tournaments`, `tournaments.rounds`, `tournaments.participants`, `tournaments.matches`, and `tournaments.results` tables; the competition and match lifecycles; competition formats already sanctioned by the `tournaments_type` enum; matchmaking and division architecture as a consumer (never a modifier) of Knowledge Score; fairness, evidence, appeals, and anti-cheat; and this module's cross-module integration contracts with Knowledge Forest, Achievements, Leaderboards, Reading Rooms, AI, Notifications, and Search.

## 8. Out of Scope

Per the Document Request's explicit instructions, this document does not define: Knowledge Score itself, its lifecycle, or its ledger mechanics (owned exclusively by `NIBLAN-KF-001`); leaderboard ranking/display mechanics (owned exclusively by `NIBLAN-LDB-001`); achievement unlock/badge mechanics (owned exclusively by `NIBLAN-ACH-001`); season scheduling or calendar governance (owned exclusively by a future Seasons Architecture Specification, `docs/15-Seasons.md`, not yet written); question authoring, generation, or the Question Bank's own governance (explicitly reserved for future architecture, Section 19); or AI execution/prompting mechanics (`NIBLAN-AI-001`). No architecture is duplicated from any sibling module — every fact about another module is cross-referenced, not restated.

## 9. Business Context

A platform whose primary metric is accumulated Knowledge Score (`NIBLAN-KF-001` §13) benefits from a structured, competitive format in which readers can demonstrate that knowledge head-to-head — but only if the competition itself remains subordinate to, and evidentially traceable back to, genuine knowledge demonstration. Educational Competitions exist to provide that format without becoming a second, competing objective, an entertainment product, or a mechanism that can grant Knowledge Score, achievements, or leaderboard standing on any basis other than demonstrated knowledge (Section 10, Section 29).

---

## 10. Document Generation Notes (Project State & Architecture Conflict Detection)

This section satisfies the Project State Engine (Master Prompt Section 47) and Architecture Conflict Detection (Master Prompt Section 49), consistent with the precedent set in `NIBLAN-RR-001` §7, `NIBLAN-KF-001` §11, and `NIBLAN-ACH-001` §10.

**Project State Snapshot:** No formal Project State Snapshot was supplied. Logged as OQ-01 (Section 64).

### 10.1 What the Schema Actually Supports

`tournaments.tournaments`/`rounds`/`participants`/`matches`/`results` (`NIBLAN-DBA-SPEC-001` §27) already implement a competitive-structure engine: bracket/round scheduling, per-match scores, per-participant final standings, and an already-confirmed one-way `competition.tournament_completed` → `forest` Outbox path for Knowledge Score awarding. This is a solid foundation for a large share of the Document Request. Three categories of the Document Request, however, have **no corresponding schema at all**:

| Requested Capability | Schema Reality |
|---|---|
| Question Bank / Question Architecture (Sections 19–20, 31–34) | No `questions`, `question_bank`, or similar table exists anywhere in `NIBLAN-DBA-SPEC-001`. `tournaments.matches` stores only `score_a`/`score_b` integers — no reference to a question, an answer, or an evaluation record. |
| Competition Divisions (Section 27) | No division/tier/rank table exists. `tournaments.participants` has `seed` (an integer, bracket-seeding position) and `status` only — no skill-division field. |
| Competition Titles (Section 45) | No titles table exists. `tournaments.results` has `final_rank`/`final_score`/`knowledge_score_awarded` only — no separate honorific/title entity. |

None of this is a contradiction of approved architecture (Master Prompt §49's Blocking category does not apply — nothing here contradicts a Frozen decision) — it is a genuine, large Unknown/Not-Approved space, consistent with the Document Request's own acknowledgment that Question Bank authoring "remains governed by future architecture" and that Season scheduling belongs to a not-yet-written `docs/15-Seasons.md`. Per the Anti-Hallucination Protocol (Master Prompt §21) and Current vs. Planned Feature Rules (§26), this document describes these three domains at the architecture-only level the Document Request requests, explicitly and consistently marked Placeholder/ADR Candidate/Future Extension throughout (Sections 19–20, 27, 45), rather than inventing schema for any of them.

### 10.2 `knowledge_score_awarded` — Who Calculates It?

The Document Request states: *"Competitions MUST consume Knowledge Score. Competitions MUST NEVER calculate Knowledge Score."* `tournaments.results.knowledge_score_awarded` (`NIBLAN-DBA-SPEC-001` §27.4) is an integer column on the *tournaments* schema, populated before the `competition.tournament_completed` event fires and is consumed by `forest` (§27.6's Flow Diagram: *"Compute `tournaments.results`" → "status=completed" → "Outbox event: competition.tournament_completed" → "Knowledge Score service: award `knowledge_score_awarded` per participant"*). Read literally, this sequencing implies the Competitions module computes `knowledge_score_awarded` and Knowledge Forest merely executes the award — which would be Competitions calculating Knowledge Score, contradicting the Document Request.

This document adopts the same reconciliation pattern already used in `NIBLAN-ACH-001` §10.1 for an analogous tension: rather than contradicting either the schema or the Document Request, it interprets `knowledge_score_awarded` as a **Knowledge-Forest-populated field, written back to `tournaments.results` for historical display purposes** (a denormalized read cache of what Knowledge Forest actually granted), not a Competitions-calculated value — consistent with the platform-wide principle already established in `NIBLAN-BOOKS-001` §25 ("Books does not calculate reward points") and restated in `NIBLAN-KF-001` §39 for every other content module. This reading is the most conservative one consistent with both documents, but it is an interpretation, not a confirmed fact — `[PLACEHOLDER: confirm whether knowledge_score_awarded is written by the Competitions module (calculation) or by Knowledge Forest (write-back cache) — NIBLAN-DBA-SPEC-001 §27.6's flow diagram is ambiguous on this exact point]`, logged as OQ-02 (Section 64) and `ADR-CANDIDATE-COMP-01`.

### 10.3 Event Catalog / Dependency Matrix Mismatch (Minor, Inherited Pattern)

`NIBLAN-BE-ARCH-001` §38.2's Event Catalog lists `competition.tournament_completed` as consumed by both `forest` and `notifications`, but §70.2's Inter-Module Dependency Matrix shows only a `tournaments → forest` Outbox-out cell — no `tournaments → notifications` cell. This is the same class of matrix/catalog mismatch already found independently in `NIBLAN-RR-001` §29 and is not a new pattern this document introduces; it is noted and the Event Catalog (the more specific of the two sources) is treated as authoritative for this pairing. Logged as OQ-03 (Section 64).

### 10.4 Prize Pool vs. "MUST NEVER Depend on Payment"

`tournaments.tournaments` has nullable `prize_pool_amount`/`prize_pool_currency` fields, while the Document Request's Architectural Constraints state Competitions "MUST NEVER... Depend on payment." These are not in conflict once precisely scoped: the constraint, read in context with the rest of the Document Request's Core Philosophy (competitions measure demonstrated knowledge, not purchasing power), governs **eligibility and scoring inputs** — no account may pay to enter, pay for an easier bracket, or pay to influence a result. A nullable, optional prize pool is a **reward output**, structurally identical to how a Titles or Achievement reward is an output (Sections 45–46), not an eligibility gate. No `tournaments → payments` dependency path exists in `NIBLAN-BE-ARCH-001` §70.2, meaning prize-pool *disbursement* is not currently wired to any payment mechanism regardless — this document does not activate or architect that disbursement path; it remains dormant schema, flagged for its own ADR if pursued (`ADR-CANDIDATE-COMP-02`, Section 63). Logged as OQ-04 (Section 64).

---

## 11. Competition Philosophy

Per the Document Request's required list, restated as architectural commitments:

| Concept | Architectural Consequence |
|---|---|
| Educational Competition | A `tournaments.tournaments` row whose purpose is knowledge demonstration, not entertainment (Section 9) |
| Knowledge Demonstration | Every match outcome traces to evaluated answers against a governed Question Bank (Section 19, pending its own governance) — never to arbitrary activity |
| Fair Evaluation | Section 29's Educational Fairness chapter |
| Intellectual Competition | Distinguished from arcade/chance-based competition by Section 29's Architectural Constraints |
| Respectful Learning | Section 39's Anti-Cheat and Section 36's Human Moderation protect this at the individual-match level |
| Educational Integrity | Section 30's dedicated chapter |
| Healthy Competition | Section 27's Divisions exist specifically so competition is matched to genuine skill level, not systematically lopsided |
| Learning Motivation | Recognition flows through Achievements (Section 46) and Titles (Section 45) — never through inflating Knowledge Score directly (Section 48) |

## 12. Architecture Principles

Extending the platform-wide Engineering Principles (Master Prompt §4) and the identical pattern established in `NIBLAN-KF-001` §8 / `NIBLAN-ACH-001` §12:

- **One-way dependency on Knowledge Score.** Educational Competitions read KS for division eligibility (Section 27) and matchmaking similarity (Section 28), but never write to it directly — a KS award is always Knowledge Forest's own action, triggered by a competition event, never computed by Competitions (Section 10.2).
- **Educational Competitions are a demonstration surface, not a second metric.** No competition-specific score, rank, or title (Section 45) is ever presented as equivalent to or a substitute for Knowledge Score.
- **Evidence before result.** No match outcome is final without an auditable evaluation trail (Section 42).
- **Human review for disputes.** Every appeal (Section 37) terminates in a human moderator decision, never an automated-only resolution.
- **Consistency with sibling modules.** This document mirrors the section skeleton and reconciliation discipline of `NIBLAN-RR-001`, `NIBLAN-KF-001`, and `NIBLAN-ACH-001`.

## 13. Module Responsibilities

| Responsibility | Owner |
|---|---|
| Competition/tournament definitions, rounds, participants, matches, results | This document / Competitions module (`tournaments.*`) |
| Knowledge Score ledger, Total/Category KS, decay | `NIBLAN-KF-001` exclusively — never this document (Section 48) |
| Achievement unlock/badge mechanics | `NIBLAN-ACH-001` exclusively — this document only publishes triggering events (Section 46) |
| Leaderboard ranking/display | `NIBLAN-LDB-001` exclusively — this document only publishes triggering results (Section 47) |
| Season scheduling, calendar, phase control | A future Seasons Architecture Specification (`docs/15-Seasons.md`, not yet written) exclusively — this document only exposes phase-aware hooks (Section 49) |
| Question authoring, generation, Question Bank governance | Future architecture, not yet written (Section 19) — this document only consumes, never owns |
| Moderation queue infrastructure | `admin.moderation_queue`/`admin.reports` (`NIBLAN-DBA-SPEC-001` §31.4), consumed per the precedent established in `NIBLAN-ACH-001` §10.3, not re-invented here |

---

## 14. Domain Model

Reflects exactly the five tables approved in `NIBLAN-DBA-SPEC-001` §27.2/§27.4 — no entity beyond this (question, division, or title) is introduced as current-state architecture.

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
        jsonb rules
        bigint prize_pool_amount
        char prize_pool_currency
    }
    ROUNDS {
        uuid id PK
        uuid tournament_id FK
        integer round_number
    }
    PARTICIPANTS {
        uuid id PK
        uuid tournament_id FK
        uuid account_id FK
        integer seed
        tournaments_participant_status status
    }
    MATCHES {
        uuid id PK
        uuid round_id FK
        uuid participant_a_id FK
        uuid participant_b_id FK
        integer score_a
        integer score_b
        tournaments_match_status status
    }
    RESULTS {
        uuid id PK
        uuid tournament_id FK
        uuid account_id FK
        integer final_rank
        bigint final_score
        integer knowledge_score_awarded
    }
```
*Caption: this is the Domain Model diagram grounding this document, reproduced exactly from `NIBLAN-DBA-SPEC-001` §27.5, extended with `ROUNDS` and `RESULTS`' full field sets from §27.4's Data Dictionary. No Question, Division, or Title entity appears, per Section 10.1's finding.*

### 14.1 Enums (Reproduced, Not Redefined)

| Enum | Values |
|---|---|
| `tournaments_status` | `draft`, `registration_open`, `in_progress`, `completed`, `cancelled` |
| `tournaments_type` | `knockout`, `round_robin`, `leaderboard_based` |
| `tournaments_participant_status` | `registered`, `active`, `eliminated`, `withdrawn` |
| `tournaments_match_status` | `scheduled`, `in_progress`, `completed`, `cancelled`, `forfeited` |

## 15. Bounded Context

Per `NIBLAN-SAD-001` §25's Strategic Design and the identical pattern established for Knowledge Score and Achievements (`NIBLAN-KF-001` §8.3, `NIBLAN-ACH-001` §15): Educational Competitions is a Core Domain concern, narrowly scoped to *structuring and adjudicating* competitive events — it owns bracket/round/match state and final standings, and nothing about the questions asked, the Knowledge Score awarded, the achievements unlocked, or the leaderboard position resulting from a competition.

```mermaid
flowchart TD
    QBContext["Question Bank Context\n(not yet written, §19)"] -.->|"Question references — Placeholder"| CompContext["Competitions Context\n(tournaments.*, this document)"]
    KFContext["Knowledge Forest Context"] -.->|"Read-only, division/matchmaking eligibility, §27–28"| CompContext
    CompContext -.->|"NEVER writes back, §10.2"| KFContext
    CompContext -->|"competition.tournament_completed"| AchContext["Achievements Context"]
    CompContext -->|"competition.tournament_completed"| LdbContext["Leaderboards Context"]
    SeasonsContext["Seasons Context\n(not yet written, §49)"] -.->|"Phase control — Placeholder"| CompContext
    CompContext -->|"Outbox out"| NotifContext["Notifications Context"]
```

## 16. Aggregate Roots

**`Tournament`** (`tournaments.tournaments`) is the primary aggregate root — governs `type`, `status`, `rules`, and the optional `prize_pool_amount`/`currency` pair. `Round`, `Participant`, `Match`, and `Result` are entities scoped by `tournament_id` (directly or via `round_id`), not independently addressable aggregates.

## 17. Domain Services

### `CompetitionLifecycleService`

Coordinates status transitions (Section 18), bracket/round generation on registration close, and final `results` computation (Section 41) — mirroring `NIBLAN-RR-001` §13's `RoomLifecycleService` naming pattern.

### `MatchmakingService`

Evaluates fair pairing (Section 28) using Knowledge Score and category similarity as read-only inputs (Section 10's one-way rule) — never writes to any KF table.

### `CompetitionModerationService`

Coordinates with `admin.moderation_queue`/`admin.reports` for appeals (Section 37), match review (Section 38), and anti-cheat actions (Section 39) — mirrors `NIBLAN-ACH-001` §17's `AchievementModerationService`.

## 18. Competition Lifecycle

```mermaid
stateDiagram-v2
    [*] --> draft : Admin creates tournament
    draft --> registration_open : Admin opens registration
    registration_open --> in_progress : registration_ends_at reached, bracket generated
    in_progress --> completed : All rounds complete, results computed
    draft --> cancelled : Admin cancels before registration
    registration_open --> cancelled : Admin cancels during registration
    in_progress --> cancelled : Admin cancels mid-tournament
    completed --> [*]
    cancelled --> [*]
```
*Caption: this is the Competition Lifecycle diagram requested for this document, reproduced directly from the `tournaments_status` enum (Section 14.1) and `NIBLAN-DBA-SPEC-001` §27.6's Flow Diagram.*

---

## 19. Competition Bank Architecture (Question Bank)

Per the Document Request's dedicated "QUESTION BANK ARCHITECTURE" instruction block: the Competition module MUST consume questions from a governed Question Bank, and MUST NOT own it. Per Section 10.1's finding, **no Question Bank schema exists anywhere in `NIBLAN-DBA-SPEC-001`.** This chapter therefore describes the *shape of the consumption contract* Competitions requires, without inventing the Question Bank's own schema, ownership module, or algorithms — consistent with the Document Request's own instruction that "question authoring remains governed by future architecture."

| Document Request Requirement | Disposition |
|---|---|
| Question Bank ownership | **Not this module.** Explicitly out of scope (Section 8); belongs to a future, not-yet-named Question Bank governance specification |
| Question lifecycle | Future architecture's responsibility; Competitions consumes only questions in an approved/published state (by analogy to `books.books.status = 'published'`, `NIBLAN-BOOKS-001` §14) |
| Question metadata | Future architecture's responsibility; Competitions requires, at minimum, a stable question identifier, a Knowledge Category tag (Section 31), and a difficulty tag (Section 32) to function — this is a **consumption requirement**, not a schema this document defines |
| Knowledge category mapping | Plausibly reuses `forest.nodes` (`NIBLAN-KF-001` §19), consistent with that taxonomy's stated purpose as "read by all content modules for tagging" (`NIBLAN-DBA-SPEC-001` §26.4) — `[PLACEHOLDER: confirm — not specified]`, logged as OQ-05 |
| Difficulty metadata | No approved difficulty scale exists anywhere in the ten-plus source documents; `[PLACEHOLDER: confirm — not specified]`, logged as OQ-06 |
| Language support | By analogy to `shared.languages`/`shared.translations` (`NIBLAN-DBA-SPEC-001` §18.3, already the platform's i18n mechanism cited in `NIBLAN-FE-ARCH-001` §19) — a plausible, not confirmed, reuse |
| Version references | `[PLACEHOLDER: confirm — not specified]`, logged as OQ-07 |
| Review workflow | Plausibly reuses `admin.moderation_queue` (Section 13's precedent), not confirmed |
| Deprecation policy | `[PLACEHOLDER: confirm — not specified]`, logged as OQ-08 |
| AI-assisted classification | See Section 35 |
| Human approval workflow | Plausibly reuses `admin.moderation_queue`, not confirmed |

```mermaid
flowchart LR
    QB["Question Bank\n(future architecture, not yet written)"] -.->|"Consumption contract only"| Comp["Competitions Module\n(this document)"]
    Comp -->|"question_id reference only"| Match["tournaments.matches — no question schema exists here today"]
```
*Caption: this is part of the Question Flow diagram set requested for this document. The dashed edge marks the entire Question Bank relationship as Placeholder/Future, per Section 10.1.*

**Recommended action:** author a dedicated `NIBLAN-QB-001` Question Bank Architecture Specification, analogous in tier and rigor to `NIBLAN-KF-001`, before any Question Bank schema work begins. Logged as `ADR-CANDIDATE-COMP-03` (Section 63).

## 20. Question Architecture

Per the Document Request's "QUESTION ARCHITECTURE" instruction block: this section defines how questions **participate in** competitions — ownership, validation, difficulty, categories, AI-assisted classification, human moderation — explicitly not question generation, which the Document Request assigns to "AI Architecture" (i.e., a future extension of `NIBLAN-AI-001`, not this document).

| Aspect | Disposition |
|---|---|
| Question ownership | Question Bank (Section 19), never Competitions |
| Validation | Section 34 |
| Difficulty classification | Section 32 |
| Knowledge categories | Section 31 |
| AI-assisted classification | Section 35 — AI MAY recommend/classify, per the Document Request's AI Responsibilities, never finalize without human approval |
| Human moderation | Section 36 |

A match's relationship to a question is, per Section 19's finding, entirely unbacked by current schema: `tournaments.matches` records only `score_a`/`score_b` — there is no `match_questions` or `match_answers` table. Every claim in Sections 31–34 below therefore describes the **required shape** of that relationship once a Question Bank exists, not an implemented mechanism.

---

## 21. Competition Formats

Per the Document Request's dedicated "COMPETITION FORMATS" instruction block, checked against the closed `tournaments_type` enum (Section 14.1: exactly `knockout`, `round_robin`, `leaderboard_based`):

| Requested Format | Status |
|---|---|
| Single Elimination | **Approved** — maps to `tournaments_type = 'knockout'` |
| Double Elimination | **Future Extension** (per Document Request's own label) — not in the enum; would require a new enum value and a losers-bracket concept not present in `tournaments.rounds`/`matches` today |
| Swiss System | **ADR Candidate** (per Document Request's own label) — not in the enum; Swiss pairing (opponents matched by running score each round) is architecturally closer to `round_robin` than `knockout` but is not the same algorithm, and no `tournaments_type` value distinguishes them today. `ADR-CANDIDATE-COMP-04` |
| League Format | **Future Extension** — closest existing approved value is `round_robin`, but a "league" (ongoing, multi-season standings) implies persistence beyond one `tournaments.tournaments` row, which is not modeled |
| Invitational Competitions | Maps to Section 25 (Private Competitions) — an invitational is a private-visibility competition with a restricted registration set, not a distinct `tournaments_type` |
| Community Events | Closest existing approved value is `leaderboard_based` — an ongoing, score-accumulation format without a bracket, consistent with `tournaments_type`'s third enum value |

## 22. Competition Types

Restated from Section 21's mapping as the formal type reference: `knockout` (Single Elimination bracket), `round_robin` (every participant plays every other participant), `leaderboard_based` (ongoing score accumulation, no bracket) — the three, and only three, currently approved competition types.

## 23. One vs One Competitions

A 1v1 competition is not a distinct `tournaments_type` — it is a `knockout`-type tournament whose bracket happens to resolve in single-participant-pair matches, which is already `tournaments.matches`' default shape (`participant_a_id`/`participant_b_id`, exactly two slots per match, `chk_matches_distinct_participants`). No schema change is required; 1v1 is the base case the schema was designed around, not an extension of it.

## 24. Public Competitions

A Public Competition has no restriction on `tournaments.participants` registration beyond `rules.eligibility` (`{"min_account_age_days": "integer — optional"}`, `NIBLAN-DBA-SPEC-001` Appendix B) — any eligible account may register during `registration_open`. No dedicated `visibility` column exists on `tournaments.tournaments`; "public" here means the absence of an invitation-gating mechanism (Section 25), not a stored flag. `[PLACEHOLDER: confirm whether a discoverability/listing flag is needed beyond the eligibility rule — not specified]`, logged as OQ-09.

## 25. Private Competitions

**Not approved — schema gap.** No invitation, access-code, or restricted-registration mechanism exists on `tournaments.tournaments`/`participants` — unlike Reading Rooms, which has a full `reading_rooms_visibility` enum and an `invitations` table (`NIBLAN-RR-001` §14, §21), the Tournament schema has no equivalent. A Private/Invitational Competition (Section 21) is therefore `[PLACEHOLDER: confirm mechanism — likely requires a new visibility enum value and an invitations table mirroring the Reading Rooms pattern, NIBLAN-DBA-SPEC-001 §24.4 — not specified]`, logged as OQ-10 and `ADR-CANDIDATE-COMP-05`.

## 26. AI-Assisted Competitions

Per the Document Request's AI Responsibilities (Section 35) and the approved `'ai_session'` `knowledge_score_source_type`/Outbox pattern already established (`NIBLAN-KF-001` §42.1, `NIBLAN-ACH-001` §28): an "AI-assisted" competition is one where AI plays an advisory role (question recommendation, cheat detection, Section 35) — it is not a competition *against* an AI opponent, which is a distinct, unaddressed concept. `[PLACEHOLDER: confirm whether AI-as-opponent is in scope — not specified in the Document Request or any source document]`, logged as OQ-11.

---

## 27. Competition Divisions

Per the Document Request's dedicated "COMPETITION DIVISIONS" instruction block: **not approved — schema gap**, per Section 10.1's finding. `tournaments.participants` has `seed` (bracket-position integer) and `status` only — no division/tier field. This chapter describes the required architecture at the level the Document Request requests (architecture only, no ranking algorithm), pending schema approval.

| Document Request Requirement | Disposition |
|---|---|
| Division Architecture (Novice, Reader, Scholar, Master, Grand Scholar) | Proposed as an ordered, named tier set — `[PLACEHOLDER: confirm exact tier names/count and their storage — a new participants.division column, or a separate accounts-level division table if divisions persist across tournaments — not specified]`, logged as OQ-12 |
| Promotion Rules | Architecture principle only: promotion is evaluated between competitions, never mid-match, consistent with the Immutability principles already established for mid-session state elsewhere (`NIBLAN-RR-001` §12) |
| Demotion Rules | Same principle |
| Eligibility | Per the Document Request's explicit instruction: "Division assignment MUST consume Knowledge Score but MUST NEVER modify Knowledge Score" — a read-only KS threshold check (Section 48), structurally identical to `NIBLAN-KF-001` §44's achievement-threshold pattern |
| Division Visibility | Presentation-layer concern, cross-referenced to `NIBLAN-FE-ARCH-001`, not redefined here |
| Historical Division Records | Requires its own append-only or point-in-time record if divisions are to be historically auditable — no such table exists; `[PLACEHOLDER: confirm — not specified]`, logged as OQ-13 |

```mermaid
flowchart LR
    KS["Knowledge Score, read-only, NIBLAN-KF-001"] -->|"Threshold check"| DivisionEval["Division Eligibility Evaluation"]
    DivisionEval --> Assign["Division assignment (schema TBD, §27)"]
    Assign -.->|"NO write back"| KS
```

Consistent with Master Prompt §21's instruction, no ranking or promotion/demotion algorithm is defined — only the architectural rule that division state is KS-derived and KS-immutable-with-respect-to (never modified by division assignment).

## 28. Matchmaking Architecture

Per the Document Request's dedicated "MATCHMAKING" instruction block: architecture only, never a matching algorithm.

```mermaid
flowchart TD
    Enter["Account enters matchmaking queue"] --> Profile["Read Knowledge Score category profile, read-only, NIBLAN-KF-001 §19"]
    Profile --> Division["Read Division, §27, if approved"]
    Division --> Queue["Queued, awaiting pairing"]
    Queue --> Pair{"Compatible opponent found?"}
    Pair -- No --> Queue
    Pair -- Yes --> Match["tournaments.matches row created, participant_a/b assigned"]
    Match --> Started["status=in_progress"]
```
*Caption: this is the Matchmaking diagram requested for this document.*

| Document Request Requirement | Disposition |
|---|---|
| Knowledge similarity | Read-only comparison of Category KS (`NIBLAN-KF-001` §19.2) between queued accounts — no algorithm defined (Master Prompt §21) |
| Category similarity | Same mechanism, scoped to the competition's declared Knowledge Category (Section 31) |
| Difficulty balancing | See Section 32 |
| Fair pairing | The architectural goal Sections 27–28 jointly serve; no fairness metric or formula is defined here |
| Queue lifecycle | `[PLACEHOLDER: confirm — no queue table exists in tournaments.* today; a queue is inherently ephemeral/session-scoped state, plausibly Redis-backed by analogy to NIBLAN-RR-001 §37's presence cache pattern, not confirmed]`, logged as OQ-14 |

## 29. Educational Fairness

Per the Document Request's "COMPETITION FAIRNESS & INTEGRITY" instruction block, item 2 ("General Fairness"):

| Concept | Mechanism |
|---|---|
| Educational fairness | Sections 27–28's division/matchmaking architecture |
| Match integrity | Section 39's Anti-Cheat |
| Transparency | Section 42's Competition Knowledge Evidence |
| Appeals | Section 37 |
| Manual review | Section 36 |
| Anti-abuse | Section 39 |
| Anti-cheat | Section 39 |
| Auditability | Section 42, `shared.audit_log` (`NIBLAN-DBA-SPEC-001` §11.2) applied to competition moderation actions exactly as already established for Achievement revocation (`NIBLAN-ACH-001` §42) |

## 30. Educational Integrity

Per the Document Request's "COMPETITION FAIRNESS & INTEGRITY" instruction block, item 1 ("Educational Integrity") — distinguished from Section 29 as the evidentiary/procedural dimension rather than the structural/matchmaking dimension:

| Concept | Mechanism |
|---|---|
| Fair questions | Section 34's Question Validation (pending Question Bank governance, Section 19) |
| Transparent evaluation | Section 42 |
| Human review | Section 36 |
| AI assistance limits | Section 35's explicit MUST NOT list |
| Appeals | Section 37 |
| Evidence | Section 42 |
| Audit logs | `shared.audit_log`, per Section 29 |

---

## 31. Knowledge Category Matching

A competition's declared Knowledge Category plausibly reuses `forest.nodes` (Section 19's OQ-05) — matching participants and selecting questions (Section 33) within the same category, consistent with the platform's single existing category taxonomy rather than a second, competition-specific one. This is a recommendation for consistency, not a confirmed integration (OQ-05 applies identically here).

## 32. Difficulty Matching

No approved difficulty scale exists (Section 19's OQ-06). This document's Matchmaking Architecture (Section 28) and Question Selection (Section 33) both require one to function; until OQ-06 is resolved, difficulty balancing is described only as an architectural requirement, never a concrete scale (e.g., a 1–5 or Beginner/Intermediate/Advanced scale) — inventing one here would violate the Document Request's explicit "Never define matching algorithms" instruction and this document's own Anti-Hallucination discipline.

## 33. Question Selection

```mermaid
flowchart TD
    Category["Competition's declared Knowledge Category, §31"] --> Pool["Candidate question pool from Question Bank, §19 (Placeholder)"]
    Pool --> Difficulty["Filter by difficulty band, §32 (Placeholder)"]
    Difficulty --> Selection["Selection mechanism — algorithm not defined, Master Prompt §21"]
    Selection --> Match["Question(s) attached to a tournaments.matches instance — schema gap, §19"]
```
*Caption: this is part of the Question Flow diagram set requested for this document. Every stage after "Competition's declared Knowledge Category" depends on the not-yet-approved Question Bank (Section 19).*

## 34. Question Validation

Per the Document Request: validation is a Question Bank governance responsibility (Section 19), not a Competitions responsibility — this module consumes only questions already in an approved/validated state, by the same "consume, never own" principle already established for every other cross-module content dependency in this document (Section 13). What Competitions *does* own is verifying, at question-selection time, that a referenced question is still in a valid, non-deprecated state (Section 19's Deprecation Policy, OQ-08) before attaching it to a live match — a consumption-time check, not a content-validation act.

## 35. AI Responsibilities

Per the Document Request's "AI RESPONSIBILITIES & LIMITS" instruction block, checked against `NIBLAN-AI-001`'s actually-approved capabilities (§59 moderation, §70 anomaly logging for jailbreak patterns — Section 10's research):

| AI Responsibility | Approved Basis |
|---|---|
| Recommend questions | Plausible extension of Question Bank governance (Section 19), not this module — if AI-assisted question recommendation is pursued, it belongs to the future Question Bank specification, not here |
| Classify questions | Same disposition — and the same topical-classification capability gap already found in `NIBLAN-KF-001` §42.2 and `NIBLAN-ACH-001` §47 (`NIBLAN-AI-001` §59 approves safety classification, not topical classification) applies identically here. Logged as OQ-15, shared with `ADR-CANDIDATE-KF-03` |
| Detect cheating | **Not an approved AI capability.** `NIBLAN-AI-001` §70's "Anomaly logging" covers jailbreak-pattern detection in AI chat inputs specifically — not competition-performance anomaly detection. `[PLACEHOLDER: confirm — not specified]`, logged as OQ-16 and `ADR-CANDIDATE-COMP-06` |
| Detect anomalies | Same disposition as above |
| Assist moderation | Consistent with `NIBLAN-AI-001` §59's approved moderation capability and AP-8 — an AI-produced flag routes into `admin.moderation_queue` (Section 36) exactly like a human report |
| **MUST NOT** decide winners autonomously | Enforced structurally: no approved write path from any AI capability to `tournaments.results`/`matches.score_a`/`score_b` exists or is proposed |
| **MUST NOT** modify Knowledge Score | Consistent with Section 10.2 and `NIBLAN-KF-001` §42.1 |
| **MUST NOT** override moderators | No approved mechanism grants AI output precedence over an `admin.moderation_queue.status` decision (Section 36) |

---

## 36. Human Moderation

Reuses `admin.moderation_queue`/`admin.reports` (`NIBLAN-DBA-SPEC-001` §31.4), consistent with the precedent established in `NIBLAN-ACH-001` §10.3/§44 — no new moderation infrastructure is proposed. A competition-related report or AI-produced flag (Section 35) creates an `admin.reports` row; triage (application-layer logic, not a DB trigger) determines whether it escalates to `admin.moderation_queue` for human review.

## 37. Appeals

```mermaid
flowchart TD
    Dispute["Participant disputes a match/result"] --> Report["admin.reports row, entity_type referencing the match/result"]
    Report --> Triage{"Triage rule"}
    Triage -- Escalate --> Queue["admin.moderation_queue entry"]
    Triage -- No escalation --> Closed["Closed, no further action"]
    Queue --> Review["Moderator reviews Competition Knowledge Evidence, §42"]
    Review -- Uphold original result --> NoChange["No change"]
    Review -- Overturn --> Correction["New results row + old row's deleted_at set, NIBLAN-DBA-SPEC-001 §27.4"]
```
*Caption: this is the Appeals diagram requested for this document, grounded directly in `tournaments.results`' documented correction pattern ("a correction is a new row + the old row's `deleted_at`, audit-logged," `NIBLAN-DBA-SPEC-001` §27.4).*

## 38. Match Review

```mermaid
flowchart TD
    Trigger{"Review trigger"}
    Trigger -- Appeal, §37 --> Flagged["Flagged match/result under review"]
    Trigger -- Proactive spot-check --> Sample["Sampled high-stakes match (e.g., championship round)"]
    Flagged --> Evidence["Cross-check Competition Knowledge Evidence, §42"]
    Sample --> Evidence
    Evidence -- Sound --> Validated["No adjustment"]
    Evidence -- Unsound --> ToModeration["Route to Human Moderation, §36"]
```
*Caption: this is the Competition Review diagram requested for this document, directly parallel to `NIBLAN-KF-001` §25's Knowledge Validation Flow.*

## 39. Anti-Cheat

Per the Document Request's Architectural Constraints and Fairness instruction blocks:

| Vector | Mitigation |
|---|---|
| Automated/scripted answering | `[PLACEHOLDER: no approved detection mechanism — Section 35's finding that "detect cheating" is not yet an approved AI capability applies directly]` |
| Collusion between matched participants | Section 39's Appeals/Match Review provide a post-hoc remedy; no proactive detection mechanism is approved |
| Result manipulation via appeal abuse | Mitigated structurally by Section 37's mandatory human-review gate — an appeal alone never changes a result |
| Division/matchmaking gaming (deliberately underperforming to reach a lower division) | `[PLACEHOLDER: no approved detection mechanism — not specified]` |

Consistent with `NIBLAN-KF-001` §27's identical Anti-Abuse Strategy pattern for Knowledge Score, this document names the vectors and defers concrete detection mechanisms to `ADR-CANDIDATE-COMP-06` (Section 35) rather than inventing implementation detail (Master Prompt §21). Logged as OQ-17.

## 40. Spectator Mode

**Not approved — no schema or event support.** No `tournaments.*` table or `NIBLAN-BE-ARCH-001` WebSocket message type (§42.3's catalog covers only Reading Rooms, `NIBLAN-RR-001` §23.3) supports live match observation by non-participants. `[PLACEHOLDER: confirm — not specified in any approved document]`, logged as OQ-18 and `ADR-CANDIDATE-COMP-07`.

---

## 41. Results Architecture

`tournaments.results` (Section 14.1) is the final, immutable standing record — "written once on tournament completion, never edited" (`NIBLAN-DBA-SPEC-001` §27.4). A correction is always a new row plus the old row's `deleted_at` set, never an in-place edit — identical in spirit to the KS Ledger's append-only philosophy (`NIBLAN-KF-001` §11.3) and Achievement revocation's soft-delete pattern (`NIBLAN-ACH-001` §41).

```mermaid
flowchart TD
    AllRounds["All rounds complete, §18"] --> Compute["Compute final_rank, final_score per participant"]
    Compute --> Insert["INSERT tournaments.results"]
    Insert --> Status["tournaments.status = completed"]
    Status --> Event["competition.tournament_completed Outbox event, §61"]
```

## 42. Competition Knowledge Evidence

Per the Document Request's dedicated "COMPETITION KNOWLEDGE EVIDENCE" instruction block: every competition outcome MUST be explainable and auditable.

| Document Request Requirement | Status |
|---|---|
| Knowledge Categories | Section 31 — plausible, not confirmed (OQ-05) |
| Question References | **Not approved** — no schema field on `tournaments.matches` references a question (Section 19) |
| Participant Answers | **Not approved** — no schema exists to record an answer (Section 19) |
| Evaluation Results | `matches.score_a`/`score_b` are the only approved evaluation artifact — a final numeric score, not a per-question evaluation breakdown |
| Review History | `admin.moderation_queue`/`admin.reports` (Section 36) |
| Moderator Decisions | Same, plus `shared.audit_log`'s before/after diff |
| Audit Logs | `shared.audit_log` (`NIBLAN-DBA-SPEC-001` §11.2) |
| Transparency | Structurally limited today to score-level, not question-level, transparency — a genuine gap pending Question Bank integration |
| Explainability | Same limitation |

This is the clearest illustration in this document of Section 10.1's central finding: the Document Request's evidentiary bar ("every competition outcome MUST be explainable and auditable" down to individual questions/answers) exceeds what the current schema can support. This document does not claim otherwise; full explainability is achievable only once the Question Bank (Section 19) and a `match_answers`-equivalent table are approved. Logged as OQ-19 and consolidated under `ADR-CANDIDATE-COMP-03`.

## 43. Competition History

`tournaments.results` (retained, never hard-deleted per Section 41's correction pattern) is sufficient, on its own, to render an account's full competition history — no separate history/log table is required, consistent with the identical finding already made for Achievement Timeline (`NIBLAN-ACH-001` §38) and the KS Ledger (`NIBLAN-KF-001` §11.3).

## 44. Public Profiles

Consistent with the identical profile-integration pattern established in `NIBLAN-KF-001` §37 and `NIBLAN-ACH-001` §35: an account's competition history (`tournaments.results` rows, Section 43) and any earned Titles (Section 45) are candidate public profile read-model fields, structurally separate from Knowledge Score and Achievement Badge display. Concrete endpoint paths are `[PLACEHOLDER: pending a Tier 7 API Reference]`, consistent with every prior Tier 6 document's identical gap.

## 45. Competition Titles

Per the Document Request's dedicated "COMPETITION TITLES" instruction block: Titles are explicitly distinct from Knowledge Score, Achievements, Badges, and Leaderboard positions. Per Section 10.1's finding, **no titles schema exists** — this chapter defines the concept architecture-only, pending approval.

| Document Request Requirement | Disposition |
|---|---|
| Seasonal Champion Titles | Contingent on the not-yet-written Seasons Architecture (Section 49) — cannot be architected until that document exists |
| Division Titles | Contingent on Section 27's Division architecture being approved first |
| Tournament Winner Titles | The one category with a plausible immediate basis — derivable from `tournaments.results.final_rank = 1`, though no dedicated Title table stores this as a distinct, named honorific today |
| Historical Titles | Requires an append-only Titles table, analogous to `tournaments.results`' own immutability pattern — `[PLACEHOLDER: confirm — not specified]` |
| Public Profile Integration | Section 44 |
| Title Visibility | Same open question as Achievement Visibility (`NIBLAN-ACH-001` §40, OQ-14 there) — structurally identical, not yet resolved for either |
| Title Lifecycle | `[PLACEHOLDER: confirm — not specified]` |
| Title Revocation Policy | By analogy to Achievement Revocation's soft-delete pattern (`NIBLAN-ACH-001` §41), if a Titles table is approved with standard audit columns (`NIBLAN-DBA-SPEC-001` §11.1) |
| Historical Preservation | Titles, once schema-approved, should follow the same "never hard-delete, soft-delete only" convention already used platform-wide |

```mermaid
flowchart LR
    Result["tournaments.results, final_rank=1"] -.->|"No Title table exists — schema gap"| Title["Competition Title (proposed entity)"]
    Title -.-> Profile["Public Profile, §44"]
```

Logged as OQ-20 and `ADR-CANDIDATE-COMP-08` — recommended as its own schema proposal (a `tournaments.titles` or platform-level `titles.*` table) rather than invented here.

---

## 46. Achievement Integration

Per the Document Request: Competitions MAY unlock achievements; Achievements remain governed exclusively by `NIBLAN-ACH-001`. The `competition.tournament_completed` event (Section 61) is already named as a plausible evidence source for achievements in `NIBLAN-ACH-001` §28's AI-Related Achievements discussion and is consistent with the approved `'tournament'` `knowledge_score_source_type` value's parallel role for Knowledge Score (`NIBLAN-KF-001` §16). This document publishes the event; `NIBLAN-ACH-001`'s own `AchievementEvaluationService` (that document's §17) is responsible for any resulting unlock — this document does not define achievement criteria or unlock logic (Section 8).

## 47. Leaderboard Integration

Per the Document Request: Competitions MAY publish competition results; Leaderboards remain governed exclusively by `NIBLAN-LDB-001`. `leaderboards.leaderboards`/`entries` (`NIBLAN-DBA-SPEC-001` §26.4) already supports a `type` dimension beyond `'knowledge score'` (e.g., `'reading_streak'`, per that section's own example) — a competition-results-based leaderboard type is architecturally consistent with that existing extensibility, but this document does not assert a specific `type` value is already registered for it; that is `NIBLAN-LDB-001`'s own scope to confirm. `[PLACEHOLDER: confirm whether a competition-specific leaderboard type exists or is planned — deferred entirely to NIBLAN-LDB-001]`, logged as OQ-21.

## 48. Knowledge Forest Integration

Per the Document Request's explicit instruction: Competitions MUST consume Knowledge Score; MUST NEVER own it; MUST NEVER calculate it.

```mermaid
flowchart LR
    KSLedger["Knowledge Score Ledger\n(knowledge_forest.ledger), NIBLAN-KF-001"] -->|"Read-only, division/matchmaking eligibility, §27-28"| Comp["Competitions Module"]
    Comp -->|"competition.tournament_completed event"| Forest["Knowledge Forest"]
    Forest -->|"Awards KS, writes knowledge_score_awarded back per §10.2's reconciliation"| Results["tournaments.results.knowledge_score_awarded"]
    Comp -.->|"NEVER calculates the amount, §10.2"| Forest
```
*Caption: this is part of this document's confirmation of the Knowledge Score → Achievement/Competition relationship, mirroring `NIBLAN-KF-001` §44's and `NIBLAN-ACH-001` §48's identical diagrams for their own modules — all three documents describe the same one-way dependency consistently.*

This document does not redefine Total KS, Category KS, the KS Ledger, decay, or any Knowledge Score lifecycle concept — every such reference links to `NIBLAN-KF-001`'s own section (Section 8).

## 49. Season Integration

Per the Document Request's dedicated "SEASON INTEGRATION" instruction block: Educational Competitions MUST NOT own season scheduling; that belongs exclusively to a future Seasons Architecture Specification (`docs/15-Seasons.md`), which does not yet exist among this document's thirteen source documents. This document therefore describes only the **phase-awareness contract** Competitions must expose, not the calendar/scheduling logic itself.

| Requested Phase | Competition-Side Contract |
|---|---|
| Registration | Maps directly to the approved `tournaments_status = 'registration_open'` (Section 14.1) — no gap |
| Preparation | `[PLACEHOLDER: no corresponding tournaments_status value — not specified]` |
| Training Week | Per the Document Request: "Participants practice... No official rankings or champions are produced." Architecturally, this implies a tournament instance whose `results` are never promoted to Title/Leaderboard status (Sections 45, 47) despite completing normally — `[PLACEHOLDER: confirm mechanism, e.g. a proposed is_official boolean on tournaments.tournaments — not specified]`, logged as OQ-22 |
| Qualification | `[PLACEHOLDER: no corresponding tournaments_status value — not specified]` |
| Championship Week | Per the Document Request: "Official elimination rounds... Titles are awarded." Maps to a `knockout`-type tournament (Section 21) with `is_official = true` (if OQ-22's proposed flag is approved) feeding Section 45's Title architecture |
| Results Publication | Section 41's existing `results` computation, gated by whichever official/unofficial distinction OQ-22 resolves |

```mermaid
flowchart LR
    Seasons["Seasons Architecture\n(docs/15-Seasons.md, not yet written)"] -.->|"Phase control signal"| Comp["Competitions Module"]
    Comp -->|"registration_open / in_progress / completed"| Phases["Existing tournaments_status values"]
    Comp -.->|"Preparation / Qualification — no mapping, OQ-22"| Phases
```

This document does not invent `docs/15-Seasons.md`'s calendar, scoring, or phase-transition rules — it states only what Competitions must be able to expose once that document exists. Logged as `ADR-CANDIDATE-COMP-09`.

---

## 50. Reading Room Integration

No approved dependency path exists between `tournaments` and `reading_rooms` in `NIBLAN-BE-ARCH-001` §70.2's Dependency Matrix (neither row references the other). `NIBLAN-RR-001` itself makes no mention of competitions or tournaments anywhere in its Cross-References (that document's §47). This document does not invent one: a "Reading Room hosts a live competition" concept, while plausible product direction, has no schema or event backing today. `[PLACEHOLDER: confirm — not specified in any approved document]`, logged as OQ-23.

## 51. AI Integration

Consolidates Section 35's AI Responsibilities into the standard "AI Integration" chapter format used by every prior Tier 6 document (`NIBLAN-KF-001` §42, `NIBLAN-ACH-001` §47): no AI capability is asserted here beyond what `NIBLAN-AI-001` §59/§70 currently approves (moderation-assist, jailbreak anomaly logging); every AI-adjacent Competitions capability requested (question recommendation/classification, cheat/anomaly detection) is either deferred to future Question Bank governance (Section 19) or logged as its own ADR candidate (Section 35's OQ-15, OQ-16).

## 52. Notifications Integration

The `competition.tournament_completed` event (Section 61) is already confirmed as consumed by `notifications` per `NIBLAN-BE-ARCH-001` §38.2's Event Catalog (Section 10.3), notwithstanding that section's noted Dependency Matrix mismatch. Match-level notifications (e.g., "your match is starting") are `[PLACEHOLDER: confirm — no match-level event is registered in the Event Catalog today]`, logged as OQ-24.

## 53. Search Integration

Per the identical finding already made independently in `NIBLAN-RR-001` §31, `NIBLAN-KF-001` §48, and `NIBLAN-ACH-001` §46: `NIBLAN-BE-ARCH-001` §70.2's `search` row lists sanctioned Read dependencies only on `books`, `articles`, and `podcasts` — there is no `tournaments` ↔ `search` path. Competition definitions and results are **not currently searchable/discoverable**. **Recommended action:** a PR adding `search` → `tournaments` Read (sanctioned), mirroring `ADR-CANDIDATE-RR-08`, `ADR-CANDIDATE-KF-05`, and `ADR-CANDIDATE-ACH-03`. Logged as OQ-25 and `ADR-CANDIDATE-COMP-10`.

## 54. Administration

```mermaid
flowchart TD
    Admin["Admin (platform role, NIBLAN-AUTH-001 §34)"] --> Create["Create/edit tournaments.tournaments row"]
    Admin --> OpenReg["Transition status: draft → registration_open"]
    Admin --> Cancel["Cancel tournament, any pre-completed state"]
    Admin --> ReviewQueue["Review admin.moderation_queue entries, §36"]
    Admin --> Correction["Confirm results correction, §41"]
    Create --> AuditLog["shared.audit_log, §29"]
    Correction --> AuditLog
```
*Caption: this is the Administration Flow diagram implied by the Document Request's Administration section item. Every mutation shown requires the same `Admin`-tier platform RBAC gate already governing every other administrative schema mutation in this document series (`NIBLAN-AUTH-001` §34) — no Competitions-specific permission scope is introduced.*

Consistent with the already-approved `tournament_reset` scheduled job (`NIBLAN-BE-ARCH-001` §"Daily at 00:10... Transition completed tournaments, emit winner events"), routine lifecycle transitions are automated where the schema already supports it; manual admin action is reserved for creation, cancellation, and correction.

---

## 55. Privacy

- **Data classification:** competition participation and results are account-linked but public-facing by design (a competition's purpose is demonstrated knowledge, visible for comparison) — consistent with the visibility already established for Knowledge Score (`NIBLAN-KF-001` §21) and Achievements (`NIBLAN-ACH-001` §35).
- **Retention:** `tournaments.results` follows the standard correction-via-new-row pattern (Section 41); no bespoke retention rule exists beyond the platform's standard account-deletion cascade (`NIBLAN-DBA-SPEC-001` §12.3).
- **Prize pool data:** `prize_pool_amount`/`currency` (Section 10.4), where populated, would be Confidential-adjacent financial data if ever activated — this document does not architect that disbursement path (Section 10.4).

## 56. Security

- **Registration/moderation authorization:** consistent with every other administrative action in this document series, gated by existing platform RBAC (`NIBLAN-AUTH-001` §34) — no new permission scope introduced (Section 54).
- **Anti-forgery of results:** `tournaments.results`' immutable, correction-via-new-row design (Section 41) is itself the primary integrity control, structurally identical in philosophy to the KS Ledger's anti-cheat boundary (`NIBLAN-KF-001` §11.3, §27).
- **Match-level tampering:** `matches.score_a`/`score_b` mutation authorization (who may record a score, and when) is `[PLACEHOLDER: confirm — not specified beyond general Admin/system-process assumptions]`, logged as OQ-26.

## 57. Performance

No competition-specific latency target is named in any approved document. Competition/match state transitions inherit the platform's general read/write targets (`NIBLAN-KF-001` §52, `NIBLAN-ACH-001` §52's identical pattern) rather than a distinct figure. `[PLACEHOLDER: confirm — not specified]`, logged as OQ-27.

## 58. Scalability

`tournaments.*` is a comparatively low-volume schema relative to the KS Ledger's 2B+ row projection (`NIBLAN-KF-001` §52) or Reading Rooms' 300M+ row message volume (`NIBLAN-RR-001` §39) — no partitioning strategy is named or required in `NIBLAN-DBA-SPEC-001` §27, which is silent on this module's scale characteristics. Matchmaking queue scalability (Section 28) is contingent on OQ-14's unresolved storage mechanism.

## 59. Observability

Per the platform-wide structured-logging and dashboard conventions cited throughout this document series (`NIBLAN-DBA-SPEC-001` §45/§64/§67): competition/match state transitions are logged with `tournament_id`, `match_id`, and `account_id` as structured diagnostic keys; no competition-specific dashboard beyond the standard per-module write/read QPS and error-rate dashboards is named in any approved document.

## 60. Analytics

Consistent with the identical finding already made for Knowledge Score (`NIBLAN-KF-001` §49) and Achievements (`NIBLAN-ACH-001` §45): no dedicated `tournaments.analytics` aggregation table exists. Participation rates, completion rates, and appeal-overturn rates (Section 37) are computed from `tournaments.*` tables directly, following the same platform-wide dashboard convention.

---

## 61. Event Catalog

The one event already registered in `NIBLAN-BE-ARCH-001` §38.2's authoritative catalog is `competition.tournament_completed` (`{tournament_id, winner_account_id}`, consumed by `forest`, `notifications`, at-least-once). Every other event below is **Proposed** — not yet catalog-registered — consistent with this document's discipline throughout.

| Event (Business Name) | Trigger | Producer | Consumer(s) | Status |
|---|---|---|---|---|
| `competition.tournament_completed` | All rounds complete, results computed (Section 41) | Competitions | Forest, Notifications | **Approved** (`NIBLAN-BE-ARCH-001` §38.2) |
| Registration Opened | `status` → `registration_open` (Section 18) | Competitions | Notifications | Proposed |
| Match Started | `matches.status` → `in_progress` | Competitions | Notifications (Section 52's OQ-24) | Proposed |
| Match Completed | `matches.status` → `completed` | Competitions | Achievements (Section 46), Competitions (internal, drives round progression) | Proposed |
| Result Corrected | New `results` row + old row `deleted_at` set (Section 41) | Competitions | Notifications, Leaderboards (Section 47) | Proposed |
| Appeal Filed | `admin.reports` row created (Section 37) | Competitions | Competitions (moderation service, internal) | Proposed |
| Appeal Resolved | `admin.moderation_queue` entry closed (Section 37) | Competitions | Notifications | Proposed |

```mermaid
flowchart TD
    Complete["All rounds complete, §41"] --> TC["competition.tournament_completed — APPROVED"]
    TC --> Forest["Forest module"]
    TC --> Notif["Notifications module"]
    RegOpen["status → registration_open"] --> RO["Registration Opened — Proposed"]
    MatchStart["matches.status → in_progress"] --> MS["Match Started — Proposed"]
    MatchComplete["matches.status → completed"] --> MC["Match Completed — Proposed"]
    MC --> Ach["Achievements module"]
    Appeal["admin.reports created, §37"] --> AF["Appeal Filed — Proposed"]
    AF --> Resolution["Appeal Resolved — Proposed"]
    Resolution --> Notif
```
*Caption: this is the Event Flow diagram requested for this document.*

## 62. Cross-Module Contracts

### 62.1 Consumed Modules

| Module | What Is Consumed |
|---|---|
| Knowledge Forest (`NIBLAN-KF-001`) | Read-only Total/Category KS for division/matchmaking eligibility (Sections 27–28) — never written to |
| Question Bank (future, Section 19) | Question references, difficulty/category metadata — entirely Placeholder |
| Seasons (future, Section 49) | Phase-control signal — entirely Placeholder |
| Authentication | Platform RBAC for admin/moderation actions (Section 56) |
| Admin | `admin.moderation_queue`/`admin.reports` (Sections 36–38) |

### 62.2 Provided Services

`CompetitionLifecycleService`, `MatchmakingService`, `CompetitionModerationService` (Section 17) are internal to this module; no other module calls them synchronously, consistent with the Outbox-event-driven philosophy already established across this document series.

### 62.3 Published Events / Consumed Events

Section 61, in full.

### 62.4 Public Interfaces

No concrete endpoint catalog is defined here (Section 8); `[PLACEHOLDER: pending a Tier 7 API Reference]`.

### 62.5 Dependency Matrix

```mermaid
flowchart TD
    Comp["tournaments.* (this document)"] -->|"Sync narrow (approved)"| Users["users"]
    Comp -->|"Async Outbox out (approved)"| Forest["forest / Knowledge Forest"]
    Comp -.->|"Matrix/Catalog mismatch, §10.3"| Notifications["notifications"]
    Comp -->|"Outbox out (proposed, §46)"| Achievements["achievements"]
    Comp -->|"Outbox out (proposed, §47)"| Leaderboards["leaderboards"]
    Comp -.->|"Gap — no sanctioned path, §53"| Search["search"]
    Comp -.->|"Gap — no sanctioned path, §50"| ReadingRooms["reading_rooms"]
    Comp -.->|"Placeholder, future doc, §19"| QuestionBank["Question Bank (not yet written)"]
    Comp -.->|"Placeholder, future doc, §49"| Seasons["Seasons (not yet written)"]
    Comp -->|"Consumes admin.moderation_queue/reports, §36"| Admin["admin"]
```
*Caption: this is the Cross Module Dependencies diagram requested for this document. Solid edges are approved; dashed edges mark registration-pending, unsanctioned, or entirely-future-document paths, consistent with this document's discipline throughout.*

---

## 63. ADR Candidates

| Recommended ADR | Decision Needed | Raised In |
|---|---|---|
| `ADR-CANDIDATE-COMP-01` | Confirm whether `knowledge_score_awarded` is Competitions-calculated or Knowledge-Forest-written-back | Section 10.2 |
| `ADR-CANDIDATE-COMP-02` | Decide whether prize-pool disbursement is activated, and if so add a `tournaments` → `payments` dependency | Section 10.4 |
| `ADR-CANDIDATE-COMP-03` | Author `NIBLAN-QB-001` Question Bank Architecture Specification | Section 19, Section 42 |
| `ADR-CANDIDATE-COMP-04` | Approve a Swiss System `tournaments_type` value and pairing model | Section 21 |
| `ADR-CANDIDATE-COMP-05` | Approve a Private/Invitational Competition mechanism (visibility enum + invitations table) | Section 25 |
| `ADR-CANDIDATE-COMP-06` | Approve a competition-specific anti-cheat/anomaly-detection capability | Section 35, Section 39 |
| `ADR-CANDIDATE-COMP-07` | Approve a Spectator Mode mechanism | Section 40 |
| `ADR-CANDIDATE-COMP-08` | Approve a Titles schema | Section 45 |
| `ADR-CANDIDATE-COMP-09` | Approve the official-vs-unofficial (Training Week / Championship Week) distinction mechanism | Section 49 |
| `ADR-CANDIDATE-COMP-10` | Add `search` → `tournaments` Read (sanctioned) dependency path | Section 53 |

### Inherited ADR Candidates (Not Duplicated)

| Reference | Decision Needed | Owning Document |
|---|---|---|
| `ADR-CANDIDATE-KF-03` | Topic/knowledge-classification AI capability | `NIBLAN-KF-001` §42.2 — this document's Section 35 defers to it |
| `ADR-CANDIDATE-RR-08` / `ADR-CANDIDATE-KF-05` / `ADR-CANDIDATE-ACH-03` | Search dependency-matrix gaps, same pattern | `NIBLAN-RR-001`, `NIBLAN-KF-001`, `NIBLAN-ACH-001` — this document's `ADR-CANDIDATE-COMP-10` follows the same recommended pattern |

## 64. Open Questions

| # | Type | Statement | Section Reference | Resolution Path |
|---|---|---|---|---|
| OQ-01 | Unknown | No Project State Snapshot was supplied. | Section 10 | Supply on next revision cycle |
| OQ-02 | Gap | `knowledge_score_awarded` calculation ownership is ambiguous in the source schema's flow diagram. | Section 10.2 | `ADR-CANDIDATE-COMP-01` |
| OQ-03 | Minor Gap (inherited pattern) | Event Catalog / Dependency Matrix mismatch for `competition.tournament_completed` → `notifications`. | Section 10.3 | PR to `NIBLAN-BE-ARCH-001` §70.2 |
| OQ-04 | Placeholder | Prize pool disbursement mechanism is dormant/unwired. | Section 10.4 | `ADR-CANDIDATE-COMP-02` |
| OQ-05 | Placeholder | Whether competitions reuse `forest.nodes` for Knowledge Category is unconfirmed. | Section 19, Section 31 | Confirm with schema owner |
| OQ-06 | Placeholder | No approved difficulty scale exists. | Section 19, Section 32 | Product/architecture decision |
| OQ-07 | Placeholder | Question version-reference mechanism is unspecified. | Section 19 | Question Bank governance |
| OQ-08 | Placeholder | Question deprecation policy is unspecified. | Section 19 | Question Bank governance |
| OQ-09 | Placeholder | Whether a discoverability/listing flag is needed for Public Competitions. | Section 24 | Product decision |
| OQ-10 | Gap | No Private/Invitational Competition mechanism exists. | Section 25 | `ADR-CANDIDATE-COMP-05` |
| OQ-11 | Placeholder | Whether AI-as-opponent is in scope is unspecified. | Section 26 | Product decision |
| OQ-12 | Gap | No Division schema exists. | Section 27 | Schema proposal, part of Division ADR |
| OQ-13 | Placeholder | No historical division-record mechanism exists. | Section 27 | Schema proposal |
| OQ-14 | Placeholder | Matchmaking queue storage/lifecycle mechanism is unspecified. | Section 28 | Confirm with Backend Architecture owner |
| OQ-15 | Gap (shared with `ADR-CANDIDATE-KF-03`) | No topical-classification AI capability is approved. | Section 35 | `ADR-CANDIDATE-KF-03` |
| OQ-16 | Gap | No competition cheat/anomaly-detection AI capability is approved. | Section 35, Section 39 | `ADR-CANDIDATE-COMP-06` |
| OQ-17 | Placeholder | No proactive anti-cheat detection mechanism exists for several named vectors. | Section 39 | `ADR-CANDIDATE-COMP-06` |
| OQ-18 | Gap | No Spectator Mode schema/event support exists. | Section 40 | `ADR-CANDIDATE-COMP-07` |
| OQ-19 | Gap | Question/answer-level evidence does not exist; evidence is score-level only. | Section 42 | `ADR-CANDIDATE-COMP-03` |
| OQ-20 | Gap | No Titles schema exists. | Section 45 | `ADR-CANDIDATE-COMP-08` |
| OQ-21 | Placeholder | Competition-specific leaderboard type is unconfirmed. | Section 47 | Deferred to `NIBLAN-LDB-001` |
| OQ-22 | Placeholder | No official-vs-unofficial tournament distinction mechanism exists. | Section 49 | `ADR-CANDIDATE-COMP-09` |
| OQ-23 | Placeholder | No Reading Room ↔ Competitions integration path exists. | Section 50 | Product/architecture decision |
| OQ-24 | Placeholder | No match-level notification event is registered. | Section 52 | PR to `NIBLAN-BE-ARCH-001` §38.2 |
| OQ-25 | Gap | No `search` ↔ `tournaments` dependency path is approved. | Section 53 | `ADR-CANDIDATE-COMP-10` |
| OQ-26 | Placeholder | Match-score mutation authorization is not fully specified. | Section 56 | Confirm with Security/Backend Architecture owners |
| OQ-27 | Placeholder | No competition-specific performance target is named. | Section 57 | Establish via load testing |

## 65. Architecture Compliance Matrix

Consistent with the honest-assessment discipline established across this document series — not a blanket attestation.

| Reference Document | Referenced Sections | Architectural Dependencies | Compliance Status | Open Issues |
|---|---|---|---|---|
| `NIBLAN-PROMPT-MASTER-001` | §§16, 21, 26, 47, 49 | Anti-Hallucination Protocol, ADR governance | **Compliant** | Every Document Request claim beyond approved schema is explicitly reconciled (Section 10) |
| `NIBLAN-SAD-001` | §25 | Core Domain classification | **Compliant** | None blocking |
| `NIBLAN-DBA-SPEC-001` | §§11.1–11.2, 12.3, 27, 75 | `tournaments.*` schema | **Compliant — no schema contradicted** | Large Unknown space (Question Bank, Divisions, Titles) explicitly flagged, not invented (Section 10.1) |
| `NIBLAN-BE-ARCH-001` | §§38.2, 70.2 | Event Catalog, Dependency Matrix | **Partially Compliant** | Multiple registration gaps (OQ-03, OQ-24) and dependency-matrix gaps (OQ-10, OQ-23, OQ-25) |
| `NIBLAN-FE-ARCH-001` | (general) | Profile/results rendering | **Compliant** | No frontend architecture duplicated |
| `NIBLAN-AUTH-001` | §34 | Platform RBAC | **Compliant** | No new permission model introduced |
| `NIBLAN-BOOKS-001` | §25 | "Never calculate reward" precedent | **Compliant** | Pattern applied consistently (Section 10.2) |
| `NIBLAN-ARTICLES-001` | (general) | No direct dependency | **Compliant** | Not applicable |
| `NIBLAN-RR-001` | §§29, 56 | Matrix-mismatch precedent | **Compliant** | Section 10.3 references, does not duplicate |
| `NIBLAN-AI-001` | §§59, 70 | Moderation, anomaly-logging capabilities | **Partially Compliant** | Two capability gaps (cheat detection, topical classification) deferred to ADR, not invented |
| `NIBLAN-KF-001` | §§8, 11, 16, 19, 21, 27, 39, 42, 44, 49, 57 | One-way KS dependency | **Compliant** | Mirror-image confirmation of that document's own findings |
| `NIBLAN-POD-001` | (none directly relevant) | — | **Not Applicable** | No integration point identified |
| `NIBLAN-ACH-001` | §§10, 17, 28, 35, 40–42, 46–47 | Reconciliation-pattern precedent, achievement-trigger consumption | **Compliant** | Achievement unlock logic correctly deferred (Section 46) |
| `NIBLAN-LDB-001` | (general) | Leaderboard type extensibility | **Compliant** | Ranking mechanics correctly deferred (Section 47) |

### 65.1 Overall Disposition

**Conditionally Compliant.** This document contradicts no Frozen or Approved schema decision. It carries the largest Unknown/Not-Approved surface area of any document in this series to date (Question Bank, Divisions, Titles, Private Competitions, Spectator Mode) — this is a direct, honest consequence of the Document Request's scope exceeding what `tournaments.*` currently implements, not a defect introduced by this document. Ten new ADR candidates and 27 Open Questions remain. Per Section 67, this document does not enter the Frozen state until the Approval Matrix (Section 3) is signed off and these items are resolved or explicitly accepted as known gaps.

## 66. Review Checklist

```
- [ ] Document Control block complete and accurate
- [ ] Revision History reflects every substantive change
- [ ] Approval Matrix lists every required sign-off role, including Knowledge Forest, Leaderboards, and Achievements module owners
- [ ] Section 10's knowledge_score_awarded, matrix-mismatch, and prize-pool reconciliations are read and understood before approving any other section
- [ ] No fabricated tables, enums, events, or endpoints — every domain-model claim traces to NIBLAN-DBA-SPEC-001 §27
- [ ] Question Bank, Divisions, and Titles are consistently marked Placeholder/ADR Candidate/Future Extension everywhere they appear, never asserted as implemented
- [ ] No competition result is described anywhere in this document as calculating a Knowledge Score amount
- [ ] Every Mermaid diagram matches the prose/tables it illustrates
- [ ] Cross-references point to specific sections of specific documents, not whole documents
- [ ] No duplicated architecture from Knowledge Forest, Achievements, Leaderboards, Reading Rooms, Authentication, or AI System
- [ ] Season scheduling and the Learning Continuity Streak concept are not defined anywhere in this document
```

## 67. Definition of Done

```
- [x] All 58 Document-Request-outlined chapters are present, plus the additional dedicated chapters explicitly instructed (Divisions, Educational Integrity, Titles, Season Integration, Competition Knowledge Evidence) and this document's own required front-matter and closing sections
- [x] Zero unlabeled speculative content — every non-sourced claim is an explicit Assumption, Placeholder, or reconciliation entry (Section 10, Section 64)
- [x] Every table is complete
- [x] Every Mermaid diagram listed in the Document Request's Mermaid Diagrams section is present: Competition Lifecycle (§18), Match Lifecycle (§18's status transitions, §41), Matchmaking (§28), Question Flow (§19, §33), Competition Review (§38), Appeals (§37), Event Flow (§61), Cross Module Dependencies (§62.5)
- [x] Every cross-reference resolves to a real, named section in a real, named document, or is explicitly flagged as forward-referencing a not-yet-written document
- [x] Section 10's Architecture Conflict Detection findings are fully reconciled at point of use throughout and consolidated in Section 64
```

This document is a **Draft**, version `0.1.0`. It carries 27 Open Questions (Section 64), ten new ADR candidates (Section 63), and — more than any prior document in this series — a substantial Unknown/Not-Approved architectural surface (Question Bank, Divisions, Titles, Private Competitions) that is honestly flagged rather than invented. It does not enter the Frozen state until the Approval Matrix (Section 3) is fully signed off.

---

## 68. Appendix

### A. Terminology Quick Reference

| Term | Meaning | Distinct From |
|---|---|---|
| Competition / Tournament | A `tournaments.tournaments` row (used interchangeably; the schema's own name is "tournament") | Knowledge Score, Achievements, Leaderboards — all consumed, never owned (Section 8) |
| Division | A proposed skill-tier assignment (Section 27) | Not yet schema-approved |
| Title | A proposed historical-honor entity (Section 45) | Not an Achievement, Badge, or Leaderboard position |
| Question Bank | A future, not-yet-written governing specification (Section 19) | Not part of this document's schema |
| `knowledge_score_awarded` | An existing `tournaments.results` column, populated per Section 10.2's reconciliation (Knowledge-Forest-written-back, not Competitions-calculated) | Not evidence that Competitions calculates Knowledge Score |

### B. Traceability Matrix

| Relationship | Reference | Section/Location |
|---|---|---|
| Parent Document | `NIBLAN-SAD-001` (Tier 2, Frozen) | §25 |
| Parent Document | `NIBLAN-DBA-SPEC-001` (Tier 3, Approved/Frozen) | §§11.1–11.2, 12.3, 27, 75 |
| Parent Document | `NIBLAN-BE-ARCH-001` (Tier 4, Draft) | §§38.2, 70.2 |
| Sibling Document | `NIBLAN-FE-ARCH-001` (Tier 5, Approved) | General profile/results-rendering cross-reference |
| Sibling Document | `NIBLAN-AUTH-001` (Draft) | §34 |
| Sibling Document | `NIBLAN-BOOKS-001` (Draft) | §25 ("never calculate reward" precedent) |
| Sibling Document | `NIBLAN-RR-001` (Draft, v0.2.0) | §§29, 56 |
| Sibling Document | `NIBLAN-AI-001` (Draft) | §§59, 70 |
| Sibling Document | `NIBLAN-KF-001` (Draft) | §§8, 11, 16, 19, 21, 27, 39, 42, 44, 49, 57 |
| Sibling Document | `NIBLAN-ACH-001` (Draft) | §§10, 17, 28, 35, 40–42, 46–47 |
| Sibling Document | `NIBLAN-LDB-001` (Draft) | General leaderboard-type extensibility |
| Not-yet-written, forward-referenced | `docs/15-Seasons.md` | Section 49 |
| Not-yet-written, forward-referenced | `NIBLAN-QB-001` Question Bank Architecture | Section 19, Section 42 |
| Not-yet-written, forward-referenced | `NIBLAN-API-SPEC-001` (Tier 7) | Section 44, Section 62.4 |
| Related ADR Candidates | `ADR-CANDIDATE-COMP-01` through `COMP-10` | Section 63 |

---

*End of NIBLAN Educational Competitions Architecture v0.1.0 (Draft — see Document Control, Section 1 and Section 10's central reconciliation findings).*
