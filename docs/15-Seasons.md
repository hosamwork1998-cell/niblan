# NIBLAN Seasons Architecture

**Document Type:** Enterprise Seasons Architecture Specification
**Status:** Draft
**Lifecycle State:** Draft (Master Prompt Section 52.1)
**Classification:** Internal — Engineering Confidential

---

## 1. Document Control

| Field | Value |
|---|---|
| Document Title | NIBLAN Seasons Architecture |
| Document Code | NIBLAN-SEASON-001 |
| Version | 0.1.0 |
| Owner | Staff Backend Engineer (Seasons Module) — role, not a named individual |
| Audience | Backend Engineering, Frontend Engineering, AI Systems Engineering, QA, Product, DevOps/SRE, Platform Architecture |
| Related Documents | `NIBLAN-PROMPT-MASTER-001` v1.1.0 (governing), `NIBLAN-SAD-001` v1.0.0 (Tier 2, Frozen), `NIBLAN-DBA-SPEC-001` v1.0.0 (Tier 3, Approved), `NIBLAN-BE-ARCH-001` v1.1.0 (Tier 4, Draft), `NIBLAN-FE-ARCH-001` v1.0.0 (Tier 5, Approved), `NIBLAN-AUTH-001` v0.1.0 (Draft), `NIBLAN-BOOKS-001` v0.1.0 (Draft), `NIBLAN-ARTICLES-001` v0.1.0 (Draft), `NIBLAN-RR-001` v0.2.0 (Draft), `NIBLAN-AI-001` v0.1.0 (Draft), `NIBLAN-ACH-001` v0.1.0 (Draft), `NIBLAN-LEAD-001` v0.1.0 (Draft), `NIBLAN-EC-001` v0.1.0 (Draft), `NIBLAN-KF-001` v0.1.0 (Draft) |
| Storage Location | `docs/15-Seasons.md` |
| Review Cycle | Quarterly, or on any breaking change to Season lifecycle, calendar model, Freeze Token policy, or Cross-Module Contracts |

### Document Ownership Block

| Field | Value |
|---|---|
| Document Owner | Staff Backend Engineer (Seasons Module) |
| Technical Reviewer(s) | Principal Software Architect, Staff Backend Engineering Lead, Product Lead (Educational Engagement) |
| Architecture Reviewer | Principal Software Architect |
| Final Approver | Principal Software Architect |
| Current Status | Draft |
| Current Version | 0.1.0 |
| Last Review Date | 2026-07-03 |
| Next Scheduled Review | [PLACEHOLDER: confirm cadence start date on entry to In Review] |

---

## 2. Revision History

| Version | Date | Author | Summary |
|---|---|---|---|
| 0.1.0 | 2026-07-03 | Staff Backend Engineer (Seasons Module) | Initial draft. Complete Seasons Architecture Specification generated under `NIBLAN-PROMPT-MASTER-001` v1.1.0 against all approved Tier 2–6 source documents. Introduces Temporal Ownership as a first-class architectural concept. |

---

## 3. Approval Matrix

| Role | Scope | Status |
|---|---|---|
| Staff Backend Engineer (Seasons Module) — Document Owner | Full document | Pending |
| Principal Software Architect | Architectural coherence, Temporal Ownership, Module Boundaries, Cross-Module Contracts | Pending |
| Chief Database Architect | Schema consistency for any proposed `seasons.*` or cross-module temporal constructs | Pending |
| Staff Backend Engineering Lead | Backend Responsibilities, Events, Scheduler, Performance | Pending |
| Product Lead (Educational Engagement) | Business rules: Freeze Tokens, Learning Continuity, Season length, Reward strategy | Pending |
| Head of Security | Security, Privacy, Fraud Prevention for Freeze Tokens | Pending |
| Enterprise Documentation Director | Structure, formatting, cross-document consistency | Pending |

> **Status:** This document is `Draft`, version `0.1.0`. It has not yet passed its full Definition of Done (Section 51) and must not be implemented against without further review per Master Prompt Section 19.

---

## 4. Table of Contents

1. Document Control
2. Revision History
3. Approval Matrix
4. Table of Contents
5. Document Generation Notes
6. Vision
7. Purpose
8. Scope
9. Out of Scope
10. Temporal Ownership
11. Season Philosophy
12. Architecture Principles
13. Module Responsibilities
14. Domain Model
15. Bounded Context
16. Aggregate Roots
17. Domain Services
18. Season Lifecycle
19. Season States
20. Season Calendar
21. Educational Calendar
22. Season Manifest
23. Season Progression
24. Learning Continuity
25. Learning Continuity Lifecycle
26. Learning Continuity Policy
27. Freeze Tokens
28. Freeze Token Lifecycle
29. Freeze Token Policies
30. Season Rewards
31. Season Titles
32. Public Profile Integration
33. Season History
34. Knowledge Forest Integration
35. Achievement Integration
36. Leaderboard Integration
37. Competition Integration
38. Reading Room Integration
39. Books, Articles & Podcasts Integration
40. AI Integration
41. Notifications Integration
42. Administration
43. Emergency Operations
44. Security
45. Privacy
46. Performance
47. Scalability
48. Observability
49. Analytics
50. Event Catalog
51. Cross-Module Contracts
52. ADR Candidates
53. Open Questions
54. Architecture Compliance Matrix
55. Review Checklist
56. Definition of Done
57. Appendix

---

## 5. Document Generation Notes

### 5.1 Architecture Conflict Detection

This section satisfies the Project State Engine (Master Prompt Section 47) and Architecture Conflict Detection (Master Prompt Section 49) requirements.

**Project State Snapshot:** No formal Project State Snapshot was supplied. Per Section 47.1's Mandatory Pre-Generation Read Rule, this document was produced using all fourteen supplied source documents as the available approved/frozen context.

**Architecture Conflicts Identified:**

**AC-SEASON-01 — Major: No existing `seasons.*` schema in approved documents.**

`NIBLAN-DBA-SPEC-001` (Tier 3, Approved) does not contain a `seasons` schema or any season-related tables. This document therefore defines the Seasons module at the architectural level without asserting specific table definitions, consistent with the Anti-Hallucination Protocol (Master Prompt Section 21). The exact schema for seasons, season manifests, season history, freeze tokens, learning continuity, and related entities requires a subsequent revision to `NIBLAN-DBA-SPEC-001` following the approval of this architecture document.

**Disposition:** All domain entities in this document are defined as architectural concepts with suggested attribute sets, not as approved schema. Schema approval follows architecture approval per Master Prompt Section 37.

**AC-SEASON-02 — Minor: Knowledge Score/Score terminology conflict.**

The Master Prompt and existing documents use "Knowledge Score" (`knowledge_score_source_type` enum, `knowledge_forest.ledger` table) and "Knowledge Score" (Knowledge Forest terminology) as distinct concepts. This document uses "Knowledge Score" exclusively when referring to the educational scoring system and "Knowledge Score" when referencing the ledger table, consistent with `NIBLAN-KF-001` and `NIBLAN-DBA-SPEC-001` Section 26. No Knowledge Score terminology is introduced in the Seasons context — Learning Continuity is a separate, non-scoring concept.

**AC-SEASON-03 — Minor: Temporal ownership boundary precision.**

`NIBLAN-EC-001` (Educational Competitions) defines tournament scheduling (`tournaments.tournaments` table with `scheduled_start_at`, `scheduled_end_at`, `timezone_at_creation`). The Seasons Architecture claims exclusive ownership of "Competition Scheduling" as a temporal concern. These are not in conflict: `tournaments.tournaments` owns the *competition-specific* scheduling data (match times, bracket progression), while Seasons owns the *season-level* temporal orchestration (when competitions become available, when Training Week begins, when Championship Week occurs). The boundary is: Seasons decides *when*; Educational Competitions decides *how*.

### 5.2 Source of Truth Hierarchy Applied

| Tier | Document | Governs |
|---|---|---|
| Tier 2 (Frozen) | `NIBLAN-SAD-001` v1.0.0 | System boundaries, deployment model, general performance targets |
| Tier 3 (Approved) | `NIBLAN-DBA-SPEC-001` v1.0.0 | All schema facts — where no schema exists, this document proposes architecture only |
| Tier 4 (Draft) | `NIBLAN-BE-ARCH-001` v1.1.0 | Backend patterns, Outbox Pattern, event catalog baseline |
| Tier 5 (Approved) | `NIBLAN-FE-ARCH-001` v1.0.0 | Frontend rendering strategies, feature folders |
| Tier 6 (Draft) | Module specifications (NIBLAN-BOOKS-001 through NIBLAN-EC-001) | Per-module business rules and boundaries |

---

## 6. Vision

NIBLAN Seasons exist to organize long-term educational progression across the platform. A Season is an educational cycle — not a game season — that coordinates educational activities across Books, Articles, Podcasts, Reading Rooms, Educational Competitions, Knowledge Forest, Achievements, and Leaderboards according to a unified educational calendar. Platform Seasons and Content Waves are distinct concepts: Platform Seasons govern the platform's educational calendar, while Content Waves are content-classification labels for creative works and discovery surfaces.

The Seasons module becomes the exclusive temporal owner of every educational lifecycle that depends on time. No other module shall define independent weekly, monthly, or seasonal educational cycles. Seasons orchestrate; they do not own educational content, Knowledge Score, Achievements, Leaderboards, or Educational Competitions.

The vision is a platform where learners knowledge growth coherent, themed educational journeys with clear beginnings, structured progressions, meaningful completions, and preserved historical accomplishments — all governed by a single temporal authority.

---

## 7. Purpose

This document defines the complete architecture governing all time-based educational processes across the NIBLAN platform. It establishes:

- The Seasons module as the exclusive owner of temporal educational orchestration.
- The Season Lifecycle and its state machine.
- The Educational Calendar that coordinates all educational activities.
- Learning Continuity as an education-verified engagement metric.
- Freeze Tokens as a mechanism for preserving continuity during approved inactivity.
- Season Manifests as the immutable educational identity of each season.
- Integration contracts with every module that Seasons coordinates.
- Cross-module event catalog for season-related domain events.
- Governance, security, privacy, observability, and analytics requirements.

This document becomes the single source of truth for every season-related capability. It does not define implementation algorithms, database schemas (pending schema approval), or REST endpoint contracts.

---

## 8. Scope

This specification owns:

- Season Lifecycle management (Draft → Scheduled → Published → Active → Frozen → Completed → Archived).
- Season Manifest definition and immutability governance.
- Educational Calendar orchestration (Learning Phase, Training Week, Championship Week, Season Closing).
- Learning Continuity tracking and verification.
- Freeze Token lifecycle and policy.
- Competition Scheduling at the season level (when competitions are available, not how they run).
- Seasonal Rewards and Season Titles assignment.
- Season History and archival preservation.
- Cross-module temporal coordination contracts.
- All season-related domain events.
- Governance over what modules may define time-based educational cycles (answer: only Seasons).

---

## 9. Out of Scope

## 9.1 Content Waves
Content Waves classify creative works for discovery, search filters, recommendations, collections, educational intelligence, notifications, and seasonal campaigns without affecting Knowledge Score, Platform Seasons, achievements, leaderboards, or competitions.


Per Master Prompt Section 41 and Module Boundary rules (`NIBLAN-DBA-SPEC-001` Section 17):

- Educational content ownership — Books, Articles, Podcasts remain owned by their respective modules.
- Knowledge Score calculation, Knowledge Score ledger entries, or Knowledge Unit recalculation — owned by Knowledge Forest (`NIBLAN-KF-001`).
- Achievement definition, unlocking logic, or criteria — owned by Achievements (`NIBLAN-ACH-001`).
- Leaderboard ranking calculation or score aggregation — owned by Leaderboards (`NIBLAN-LEAD-001`).
- Competition matchmaking, question generation, winner determination, or educational integrity enforcement — owned by Educational Competitions (`NIBLAN-EC-001`).
- Reading Room session mechanics, membership, or chat — owned by Reading Rooms (`NIBLAN-RR-001`).
- AI model selection, prompt engineering, or RAG pipeline — owned by AI System (`NIBLAN-AI-001`).
- Notification delivery channels, templates, or routing — owned by Notifications (`NIBLAN-DBA-SPEC-001` Section 28).
- Authentication, authorization, or identity — owned by Authentication (`NIBLAN-AUTH-001`).
- Concrete database schema — requires subsequent `NIBLAN-DBA-SPEC-001` revision.
- REST endpoint contracts or OpenAPI specifications — belongs to future `NIBLAN-API-SPEC-001` (Tier 7).
- Implementation code or pseudo-code.

---

## 10. Temporal Ownership

### 10.1 Principle of Temporal Ownership

Every time-dependent educational process MUST be owned exclusively by the Seasons Architecture. This principle exists to prevent fragmented, uncoordinated temporal cycles across the platform. When multiple modules independently define weekly, monthly, or seasonal cycles, the learner knowledge growth becomes incoherent.

### 10.2 Temporal Ownership Registry

The following time-dependent educational processes are owned exclusively by Seasons:

| Process | Seasons Responsibility | Excluded Module Responsibility |
|---|---|---|
| Season lifecycle (create → archive) | Full ownership | No other module may define season-like cycles |
| Educational calendar | Full ownership | No module may define independent educational phases |
| Competition scheduling (season-level) | Seasons decides *when* competitions are available | Educational Competitions decides *how* competitions run |
| Seasonal rankings visibility | Seasons decides when rankings are published/archived | Leaderboards calculates rankings |
| Learning Continuity tracking | Full ownership | No module may define an alternative continuity/streak metric |
| Freeze Token management | Full ownership | No module may grant, consume, or define freeze-like tokens |
| Seasonal rewards timing | Seasons decides when rewards are available | Achievements owns achievement unlocking logic |
| Season title assignment | Seasons decides which titles are granted and when | No module may grant season titles independently |
| Season archive and history | Full ownership | Historical data preservation after season completion |
| Season transitions (start, end, phase changes) | Full ownership | Other modules react to events; they do not initiate transitions |

### 10.3 What Other Modules MAY Define

The following are NOT time-dependent educational processes and remain owned by their respective modules:

| Process | Owner | Rationale |
|---|---|---|
| Reading session duration | Books (`NIBLAN-BOOKS-001` Section 14) | A technical buffering concern, not an educational cycle |
| Article view_count timing | Articles (`NIBLAN-ARTICLES-001` Section 14.2) | A simple counter increment, not an educational phase |
| Room session scheduling | Reading Rooms (`NIBLAN-RR-001` Section 16) | A room-level occurrence, not a platform educational cycle |
| AI conversation retention | AI System (`NIBLAN-AI-001` Section 28.1) | A data-retention policy, not an educational cycle |
| Account session expiry | Authentication (`NIBLAN-AUTH-001` Section 18) | A security concern, not an educational process |

### 10.4 Temporal Ownership Diagram

```mermaid
flowchart TD
    subgraph Seasons["Seasons Module (Temporal Owner)"]
        SL["Season Lifecycle"]
        EC["Educational Calendar"]
        CS["Competition Scheduling"]
        LC["Learning Continuity"]
        FT["Freeze Tokens"]
        SR["Seasonal Rewards"]
        ST["Season Titles"]
        SA["Season Archive"]
    end

    subgraph Content["Content Modules (React to Seasons)"]
        Books["Books"]
        Articles["Articles"]
        Podcasts["Podcasts"]
        RR["Reading Rooms"]
    end

    subgraph Competition["Competition Modules (React to Seasons)"]
        ECs["Educational Competitions"]
    end

    subgraph Knowledge Forest["Knowledge Forest Modules (React to Seasons)"]
        KF["Knowledge Forest"]
        Ach["Achievements"]
        LB["Leaderboards"]
    end

    subgraph Support["Support Modules (React to Seasons)"]
        AI["AI System"]
        Notif["Notifications"]
    end

    SL -->|"orchestrates timing"| EC
    EC -->|"schedules"| CS
    LC -->|"may consume"| FT
    SL -->|"triggers"| SR
    SL -->|"grants"| ST
    SL -->|"archives to"| SA

    Seasons -->|"coordinates"| Content
    Seasons -->|"coordinates"| Competition
    Seasons -->|"coordinates"| Knowledge Forest
    Seasons -->|"coordinates"| Support

    style Seasons fill:#e1f5e1,stroke:#2e7d32,stroke-width:2px
    style Content fill:#e3f2fd,stroke:#1565c0,stroke-width:1px
    style Competition fill:#fff3e0,stroke:#ef6c00,stroke-width:1px
    style Knowledge Forest fill:#f3e5f5,stroke:#6a1b9a,stroke-width:1px
    style Support fill:#fce4ec,stroke:#c62828,stroke-width:1px
```

*Caption: Temporal Ownership structure. The Seasons module owns all temporal orchestration (green) and coordinates Content, Competition, Knowledge Forest, and Support modules, which react to season events but do not define independent educational cycles.*

---

## 11. Season Philosophy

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


### 11.1 Educational Progression

A Season represents a bounded period of educational growth. Learners enter a Season with their existing Knowledge Forest state and exit it with demonstrably expanded knowledge, documented through verified educational activities. The Season provides structure — a beginning, a middle, and an end — that transforms continuous learning into a meaningful narrative arc.

### 11.2 Long-term Learning

Seasons exist to promote sustained engagement over weeks and months, not minutes or hours. The architecture rejects short-term dopamine loops in favor of structured, cumulative educational journeys. Each Season builds upon the previous, with historical continuity preserved in the Season Archive.

### 11.3 Sustainable Motivation

The Season architecture provides motivation through multiple channels: Learning Continuity (habit formation), Season Titles (recognition), Season Rewards (accomplishment), and Championship Week (community). No single mechanism dominates; the architecture provides a portfolio of motivational instruments.

### 11.4 Learning Continuity

Learning Continuity MUST NEVER be a Login Streak. It MUST only advance through verified educational activities. This architectural decision exists to align platform incentives with genuine learning rather than mere presence. See Section 24 for the complete Learning Continuity architecture.

### 11.5 Educational Rhythm

A Season provides a predictable rhythm: a beginning with clear goals, a middle with structured opportunities, and an end with recognition and reflection. This rhythm helps learners plan their educational investment and knowledge growth satisfaction from completion.

### 11.6 Healthy Competition

Championship Week provides competitive elements within an educational framework. Competition is bounded, time-limited, and focused on demonstrating knowledge rather than accumulating arbitrary points. Training Week exists specifically to ensure competition is accessible to all skill knowledge milestones.

### 11.7 Knowledge Preservation

Every completed Season produces an immutable historical record. Learners retain access to their Season History, including titles earned, rewards received, continuity maintained, and competitions participated in. This preservation honors educational effort as a permanent accomplishment.

### 11.8 Community Growth

Seasons create shared experiences across the platform community. When all learners participate in the same Season with the same theme and calendar, community discussion, Reading Room activity, and collaborative learning are naturally amplified.

### 11.9 Seasonal Educational Themes

Every Season MAY define an educational theme (e.g., Philosophy, Artificial Intelligence, Literature, History, Science, Psychology). The theme influences educational recommendations, Reading campaigns, Reading Room topics, and Competition content — without restricting learner freedom or modifying Knowledge Score calculations. See Section 12.6.

---

## 12. Architecture Principles

### 12.1 Core Principles

| ID | Principle | Statement |
|---|---|---|
| SP-1 | Orchestration Only | Seasons coordinates; it never owns another module's business logic. |
| SP-2 | Temporal Exclusivity | No module except Seasons may define platform-level educational time cycles. |
| SP-3 | Continuity is Not Presence | Learning Continuity advances only through verified educational activity, never through login or passive presence. |
| SP-4 | Freeze is Preservation | Freeze Tokens preserve existing state; they never create progress, score, or rewards. |
| SP-5 | Manifest Immutability | A Season Manifest becomes immutable once Active; only explicitly allowed administrative operations may modify it. |
| SP-6 | Historical Permanence | Completed Season records are immutable and permanently accessible. |
| SP-7 | Theme, Not Restriction | Season Themes influence recommendations; they never restrict content access or modify scoring. |
| SP-8 | Coordination via Events | Seasons communicates with other modules exclusively through the Outbox Pattern; no synchronous cross-module calls. |
| SP-9 | Educational Mission First | Every Season MUST have an educational mission that guides its design. |
| SP-10 | Transparency | All season-related processes (rewards, titles, continuity, freezes) are auditable and visible to learners. |

### 12.2 Decision Principles

| ID | Principle | Statement |
|---|---|---|
| SP-11 | Seasons Decide When | Seasons determines the timing of all season-level events. |
| SP-12 | Modules Decide How | Each coordinated module retains full ownership of its internal business logic. |
| SP-13 | No Score Interference | Seasons MUST NEVER calculate, modify, or recalculate Knowledge Score. |
| SP-14 | No Competition Interference | Seasons MUST NEVER own matchmaking, questions, winners, or competition integrity. |
| SP-15 | Event-Driven Coordination | All cross-module coordination is event-driven via the Outbox Pattern. |

### 12.3 Season Theme Architecture

Every Season MAY define an educational theme. Season Themes MUST influence:

- Educational recommendations (AI System provides themed recommendations).
- Reading campaigns (Books/Articles/Podcasts feature themed content).
- Reading Rooms (seasonal discussion topics).
- Educational Competitions (themed question pools).
- Featured content (front-page thematic curation).

Season Themes MUST NOT:
- Modify Knowledge Score calculations.
- Restrict access to non-themed content.
- Modify competition rules or difficulty.
- Override learner preferences.

| Theme Attribute | Description | Example |
|---|---|---|
| Theme Name | Human-readable theme identifier | "The Age of Reason" |
| Theme Description | Educational narrative for the season | "Explore the philosophical foundations of modern thought" |
| Featured Knowledge Categories | `forest.nodes` categories to emphasize | Philosophy, History, Political Science |
| Recommended Content Collections | Curated book/article lists | "Enlightenment Essentials", "Rationalist Texts" |
| Competition Focus Areas | Educational domains for competitions | Philosophy-themed question pools |
| Reading Room Campaigns | Pre-defined room topics | "Kant Study Circle", "Hume Discussion Group" |

---

## 13. Module Responsibilities

### 13.1 Seasons Module Responsibilities

| Responsibility | Owner | Rationale |
|---|---|---|
| Season Lifecycle state machine | Seasons | Core temporal ownership |
| Season Manifest definition and governance | Seasons | Educational identity of each season |
| Educational Calendar orchestration | Seasons | Platform-wide educational rhythm |
| Learning Continuity tracking | Seasons | Exclusive ownership of verified engagement metric |
| Freeze Token lifecycle | Seasons | Preservation mechanism for continuity |
| Competition scheduling (season-level) | Seasons | When competitions are available |
| Seasonal Reward timing | Seasons | When rewards are published |
| Season Title assignment | Seasons | Recognition for season accomplishment |
| Season Archive and History | Seasons | Permanent historical preservation |
| Seasonal Leaderboard visibility control | Seasons | When rankings are published/hidden |
| Cross-module event publication | Seasons | Outbox events for season transitions |
| Season Governance and audit | Seasons | Traceability of all administrative actions |

### 13.2 Explicit Non-Responsibilities

| Responsibility | Actual Owner | Seasons Boundary |
|---|---|---|
| Knowledge Score calculation | Knowledge Forest (`NIBLAN-KF-001`) | Seasons may read; never writes |
| Knowledge Score ledger entries | Knowledge Forest / Knowledge Score (`NIBLAN-DBA-SPEC-001` Section 26) | Seasons consumes Knowledge Score events; never produces |
| Achievement criteria and unlocking | Achievements (`NIBLAN-ACH-001`) | Seasons may trigger seasonal achievement events |
| Leaderboard ranking calculation | Leaderboards (`NIBLAN-LEAD-001`) | Seasons controls visibility timing; never calculates |
| Competition matchmaking and questions | Educational Competitions (`NIBLAN-EC-001`) | Seasons controls availability window |
| Reading Room mechanics | Reading Rooms (`NIBLAN-RR-001`) | Seasons may propose seasonal topics |
| Content creation and management | Books/Articles/Podcasts modules | Seasons may curate themed collections |
| AI recommendations | AI System (`NIBLAN-AI-001`) | Seasons provides theme context; AI generates recommendations |
| Notification delivery | Notifications (`NIBLAN-DBA-SPEC-001` Section 28) | Seasons publishes events; Notifications delivers |

### 13.3 Responsibility Diagram

```mermaid
flowchart LR
    subgraph S["Seasons Module"]
        direction TB
        s1["Season Lifecycle"]
        s2["Educational Calendar"]
        s3["Learning Continuity"]
        s4["Freeze Tokens"]
        s5["Season Manifest"]
    end

    KF["Knowledge Forest"]
    ACH["Achievements"]
    LB["Leaderboards"]
    EC["Educational<br/>Competitions"]
    RR["Reading Rooms"]
    CONTENT["Books / Articles /<br/>Podcasts"]
    AI["AI System"]
    NOTIF["Notifications"]

    S -->|"publishes events"| KF
    S -->|"publishes events"| ACH
    S -->|"controls visibility"| LB
    S -->|"schedules"| EC
    S -->|"proposes topics"| RR
    S -->|"curates themes"| CONTENT
    S -->|"provides theme context"| AI
    S -->|"publishes events"| NOTIF

    KF -->|"consumes"| S
    ACH -->|"consumes"| S
    LB -->|"reads schedule"| S
    EC -->|"reads schedule"| S

    style S fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px
    style KF fill:#fff3e0,stroke:#ef6c00,stroke-width:1px
    style ACH fill:#fff3e0,stroke:#ef6c00,stroke-width:1px
    style LB fill:#fff3e0,stroke:#ef6c00,stroke-width:1px
    style EC fill:#e3f2fd,stroke:#1565c0,stroke-width:1px
    style RR fill:#f3e5f5,stroke:#6a1b9a,stroke-width:1px
    style CONTENT fill:#fce4ec,stroke:#c62828,stroke-width:1px
    style AI fill:#fce4ec,stroke:#c62828,stroke-width:1px
    style NOTIF fill:#fce4ec,stroke:#c62828,stroke-width:1px
```

---

## 14. Domain Model

### 14.1 Core Domain Entities

The following entities define the Seasons domain. These are architectural definitions; concrete schema belongs in a subsequent `NIBLAN-DBA-SPEC-001` revision.

| Entity | Identity | Description |
|---|---|---|
| `Season` | UUIDv7 | The root aggregate representing a single educational cycle |
| `SeasonManifest` | UUIDv7 (1:1 with Season) | The immutable educational identity of a Season |
| `EducationalCalendar` | Embedded within Season | The phased schedule of educational activities within a Season |
| `LearningContinuity` | UUIDv7, unique by `(account_id, season_id)` | A learner's verified engagement record for a Season |
| `FreezeToken` | UUIDv7 | A token that preserves Learning Continuity during approved inactivity |
| `SeasonReward` | UUIDv7 | A reward granted for season participation or accomplishment |
| `SeasonTitle` | UUIDv7 | A historical educational honor granted for season achievement |
| `SeasonArchive` | UUIDv7 (1:1 with completed Season) | The immutable historical record of a completed Season |
| `SeasonCompletionReport` | UUIDv7 (1:1 with completed Season) | The educational summary of a completed Season |

### 14.2 Value Objects

| Value Object | Definition | Constraints |
|---|---|---|
| `SeasonStatus` | Enum: `draft`, `scheduled`, `published`, `active`, `frozen`, `completed`, `archived` | See Section 19 for transition rules |
| `CalendarPhase` | Enum: `learning_phase`, `competition_preparation`, `training_week`, `championship_week`, `season_closing`, `archive_phase` | Sequential within a Season |
| `ContinuityStatus` | Enum: `active`, `frozen`, `broken`, `recovered`, `completed` | Per-learner, per-season |
| `FreezeTokenStatus` | Enum: `available`, `consumed`, `expired`, `revoked` | Lifecycle of a freeze token |
| `SeasonTheme` | Structured theme descriptor | Name, description, featured categories |
| `RewardType` | Enum: `completion_reward`, `participation_recognition`, `educational_milestone`, `historical_reward` | Classification of rewards |
| `TitleType` | Enum: `seasonal_champion`, `top_reader`, `knowledge_contributor`, `reading_room_mentor`, `educational_excellence` | With future extension placeholder |

### 14.3 Aggregate Boundaries

| Aggregate Root | Consistency Boundary | Owned Entities |
|---|---|---|
| `Season` | Season + SeasonManifest + EducationalCalendar | The Season aggregate owns its manifest and calendar as a single consistency boundary |
| `LearningContinuity` | LearningContinuity + FreezeToken references | One continuity record per learner per season; references but does not own freeze tokens |
| `SeasonArchive` | SeasonArchive + SeasonCompletionReport | Immutable after creation; owns its report 1:1 |

### 14.4 Domain Model Diagram

```mermaid
classDiagram
    class Season {
        +UUID ID
        +SeasonStatus Status
        +DateTime StartDate
        +DateTime EndDate
        +SeasonTheme Theme
        +Create()
        +Schedule()
        +Publish()
        +Activate()
        +Freeze()
        +Complete()
        +Archive()
    }

    class SeasonManifest {
        +UUID SeasonID
        +String SeasonName
        +String EducationalMission
        +String Theme
        +List~KnowledgeCategory~ SupportedCategories
        +DateTime StartDate
        +DateTime EndDate
        +RewardDefinition[] Rewards
        +SeasonTitle[] Titles
        +CalendarPhase InitialPhase
    }

    class EducationalCalendar {
        +UUID SeasonID
        +CalendarPhase CurrentPhase
        +DateTime PhaseStartDate
        +DateTime PhaseEndDate
        +TransitionToNextPhase()
    }

    class LearningContinuity {
        +UUID ID
        +UUID AccountID
        +UUID SeasonID
        +ContinuityStatus Status
        +DateTime LastVerifiedActivity
        +Int ConsecutiveDays
        +Int TotalVerifiedActivities
        +Advance(activity)
        +Freeze(token)
        +Recover()
        +Reset()
    }

    class FreezeToken {
        +UUID ID
        +UUID AccountID
        +UUID SeasonID
        +FreezeTokenStatus Status
        +DateTime CreatedAt
        +DateTime ExpiresAt
        +DateTime ConsumedAt
        +Consume()
        +Expire()
        +Revoke()
    }

    class SeasonReward {
        +UUID ID
        +UUID SeasonID
        +RewardType Type
        +String Name
        +String Description
        +Publish()
    }

    class SeasonTitle {
        +UUID ID
        +UUID SeasonID
        +TitleType Type
        +String Name
        +Grant(accountId)
    }

    class SeasonArchive {
        +UUID SeasonID
        +SeasonManifest FinalManifest
        +SeasonCompletionReport Report
        +DateTime ArchivedAt
        +Bool IsImmutable
    }

    Season "1" *-- "1" SeasonManifest : owns
    Season "1" *-- "1" EducationalCalendar : owns
    Season "1" o-- "many" SeasonReward : defines
    Season "1" o-- "many" SeasonTitle : defines
    Season "1" --> "1" SeasonArchive : becomes
    LearningContinuity "many" ..> "1" Season : references
    FreezeToken "many" ..> "1" LearningContinuity : preserves
    SeasonArchive "1" *-- "1" SeasonCompletionReport : owns
```

---

## 15. Bounded Context

The Seasons module is a bounded context within the **Educational Orchestration** domain. It is a **Supporting Domain** per `NIBLAN-SAD-001` Section 25's Strategic Design — necessary to the platform but not, by itself, the primary differentiator.

Within the Seasons bounded context:
- "Season" always means a single educational cycle with a defined lifecycle.
- "Learning Continuity" always means verified educational engagement, never login streaks.
- "Freeze Token" always means a continuity preservation mechanism, never a progress accelerator.
- "Season Manifest" always means the educational identity of a season.

### 15.1 Context Map

```mermaid
flowchart TD
    subgraph SeasonsContext["Seasons Context (this document)"]
        S["Season Lifecycle<br/>Educational Calendar<br/>Learning Continuity<br/>Freeze Tokens<br/>Season Archive"]
    end

    KF["Knowledge Forest Context<br/>(NIBLAN-KF-001)"]
    ACH["Achievements Context<br/>(NIBLAN-ACH-001)"]
    LB["Leaderboards Context<br/>(NIBLAN-LEAD-001)"]
    EC["Educational Competitions<br/>(NIBLAN-EC-001)"]
    RR["Reading Rooms Context<br/>(NIBLAN-RR-001)"]
    CONTENT["Content Context<br/>(Books/Articles/Podcasts)"]
    AI["AI Context<br/>(NIBLAN-AI-001)"]
    NOTIF["Notifications Context<br/>(NIBLAN-DBA-SPEC-001 §28)"]
    AUTH["Authentication Context<br/>(NIBLAN-AUTH-001)"]

    S -->|"consumes Knowledge Score events"| KF
    S -->|"triggers achievement checks"| ACH
    S -->|"controls visibility"| LB
    S -->|"schedules availability"| EC
    S -->|"proposes seasonal topics"| RR
    S -->|"curates themed collections"| CONTENT
    S -->|"provides theme context"| AI
    S -->|"publishes season events"| NOTIF

    KF -->|"verified activity events"| S
    ACH -->|"achievement unlocked events"| S
    EC -->|"competition state events"| S
    RR -->|"session participation events"| S
    CONTENT -->|"reading completion events"| S

    style SeasonsContext fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px
```

---

## 16. Aggregate Roots

### 16.1 Season Aggregate

The `Season` aggregate is the primary aggregate root of the Seasons module. It owns:

- Its own lifecycle state (`SeasonStatus`).
- Its `SeasonManifest` (1:1, created with the Season).
- Its `EducationalCalendar` (1:1, embedded scheduling).

The Season aggregate enforces:
- Valid state transitions (see Section 19).
- Manifest immutability once Active.
- Calendar phase sequencing.
- Start and end date consistency.

### 16.2 LearningContinuity Aggregate

The `LearningContinuity` aggregate tracks a single learner's verified engagement within a single Season. It:

- Maintains continuity state (`ContinuityStatus`).
- Records the timestamp of last verified activity.
- References consumed `FreezeToken` instances (by ID, not ownership).
- Enforces that advancement requires verified educational activity.

### 16.3 SeasonArchive Aggregate

The `SeasonArchive` aggregate represents the immutable historical record of a completed Season. It:

- Contains the final `SeasonManifest` snapshot.
- Owns the `SeasonCompletionReport` (1:1).
- Is append-only after creation.
- Serves all historical queries.

---

## 17. Domain Services

| Domain Service | Responsibility |
|---|---|
| `SeasonLifecycleService` | Manages Season state transitions, validates transition preconditions, publishes transition events |
| `CalendarOrchestrationService` | Manages EducationalCalendar phase transitions, coordinates phase entry/exit events |
| `ContinuityTrackingService` | Processes verified activity events, advances LearningContinuity, evaluates freeze eligibility |
| `FreezeTokenService` | Manages FreezeToken lifecycle: creation, consumption, expiration, revocation |
| `RewardDistributionService` | Determines reward eligibility, publishes reward availability events |
| `TitleGrantingService` | Evaluates title criteria, grants Season Titles, records title history |
| `CompetitionSchedulingService` | Maps season calendar phases to competition availability windows |
| `ArchiveCreationService` | Creates immutable SeasonArchive and SeasonCompletionReport upon season completion |
| `HistoricalQueryService` | Serves read-only queries against SeasonArchive |
| `ThemeApplicationService` | Applies seasonal themes to recommendation contexts (coordinates with AI System) |

---

## 18. Season Lifecycle

### 18.1 Lifecycle Overview

The Season Lifecycle defines the complete journey of a Season from conception to permanent archive. Every Season traverses the following states in order:

```
Draft → Scheduled → Published → Active → Frozen (optional) → Completed → Archived
```

### 18.2 Lifecycle Diagram

```mermaid
stateDiagram-v2
    [*] --> draft : Season created
    draft --> scheduled : Admin schedules dates
    scheduled --> published : Admin publishes
    published --> active : Start date reached
    active --> frozen : Admin freezes
    frozen --> active : Admin resumes
    active --> completed : End date reached
    active --> completed : Admin completes early
    completed --> archived : Archive process runs
    archived --> [*]

    note right of draft
        Manifest is editable.
        No learner visibility.
    end note

    note right of active
        Manifest is immutable.
        All educational activities
        are tracked.
    end note

    note right of completed
        Immutable historical
        record created.
    end note
```

### 18.3 Lifecycle Stage Definitions

| State | Purpose | Description |
|---|---|---|
| `draft` | Creation and design | The Season is being designed. The Manifest is fully editable. No learner can see the Season. |
| `scheduled` | Date commitment | The Season has defined start and end dates. The Manifest is still editable. Administrative review may occur. |
| `published` | Learner visibility | The Season is visible to learners. They can see the Manifest, theme, and calendar. The Season has not yet started. |
| `active` | Educational operation | The Season is in progress. The Manifest is now immutable. All educational activities are tracked. Calendar phases progress. |
| `frozen` | Temporary suspension | The Season is temporarily paused. No educational progress is recorded during freeze. The Season may resume. |
| `completed` | Season conclusion | The Season has ended. No new activities are tracked. Reward distribution and title granting occur. Archive is created. |
| `archived` | Permanent preservation | The Season is permanently archived. All records are immutable. Historical queries are served from the archive. |

---

## 19. Season States

### 19.1 State Definitions

For every Season state, the following attributes are defined:

#### Draft

| Attribute | Definition |
|---|---|
| Purpose | Allow Season design and iteration before any public commitment |
| Allowed Operations | Create Manifest, edit all Manifest fields, set dates, define theme, configure rewards, define titles, set calendar phases |
| Forbidden Operations | Publish to learners, track educational activities, grant rewards or titles, appear in public profiles |
| Transition Rules | May transition to `scheduled` when start and end dates are set and Manifest passes validation |
| Published Events | `season.created` |
| Administrative Permissions | `super_admin`, `admin` (scope `write:all`) |

#### Scheduled

| Attribute | Definition |
|---|---|
| Purpose | Commit the Season to a calendar with administrative review |
| Allowed Operations | Edit Manifest (except after approval lock), preview Season, conduct administrative review |
| Forbidden Operations | Visible to learners, track activities, activate before start date |
| Transition Rules | May transition to `published` after administrative approval; may return to `draft` for further edits |
| Published Events | `season.scheduled` |
| Administrative Permissions | `super_admin`, `admin` (scope `write:all`) |

#### Published

| Attribute | Definition |
|---|---|
| Purpose | Make the Season visible to learners before it begins |
| Allowed Operations | Learners may view Manifest, see calendar, prepare for Season; admin may unpublish back to `scheduled` |
| Forbidden Operations | Track educational activities, advance Learning Continuity, open competitions, grant rewards |
| Transition Rules | Automatically transitions to `active` when start date is reached; may return to `scheduled` if unpublished by admin |
| Published Events | `season.published` |
| Administrative Permissions | `super_admin`, `admin` (scope `write:all`) |

#### Active

| Attribute | Definition |
|---|---|
| Purpose | Execute the educational cycle; the Season is in full operation |
| Allowed Operations | All educational tracking occurs; Learning Continuity advances; competitions open per calendar; rewards and titles are granted; calendar phases progress |
| Forbidden Operations | Manifest modification (except explicitly allowed administrative fields), date changes |
| Transition Rules | May transition to `frozen` (admin action); automatically transitions to `completed` when end date is reached; may transition to `completed` early (admin action) |
| Published Events | `season.activated`, `season.calendar_phase_changed` |
| Administrative Permissions | `super_admin`, `admin` (scope `write:all`) for freeze/complete; all authenticated learners for participation |

#### Frozen

| Attribute | Definition |
|---|---|
| Purpose | Temporarily suspend the Season without terminating it |
| Allowed Operations | No educational progress is recorded; existing state is preserved; admin may resume |
| Forbidden Operations | Learning Continuity advancement, competition progression, reward granting, title assignment |
| Transition Rules | May transition back to `active` (admin resume); may transition to `completed` (admin terminates) |
| Published Events | `season.frozen` |
| Administrative Permissions | `super_admin`, `admin` (scope `write:all`) |

#### Completed

| Attribute | Definition |
|---|---|
| Purpose | Conclude the Season and initiate post-season processes |
| Allowed Operations | Reward distribution finalizes; title granting completes; SeasonCompletionReport is generated; archive process begins |
| Forbidden Operations | New educational activities, Learning Continuity advancement, competition progression, Manifest changes |
| Transition Rules | Automatically transitions to `archived` after completion processing finishes |
| Published Events | `season.completed`, `season.rewards_published`, `season.titles_granted` |
| Administrative Permissions | `super_admin`, `admin` (scope `write:all`) for emergency operations only |

#### Archived

| Attribute | Definition |
|---|---|
| Purpose | Permanently preserve the Season as an immutable historical record |
| Allowed Operations | Historical queries only; read access to SeasonArchive, SeasonCompletionReport, all historical data |
| Forbidden Operations | All mutating operations; no changes to any aspect of the archived Season |
| Transition Rules | Terminal state — no transitions possible |
| Published Events | `season.archived` |
| Administrative Permissions | Read-only for all authenticated roles; `super_admin`, `admin` (scope `read:all`) for audit |

### 19.4 State Transition Rules Summary

```mermaid
stateDiagram-v2
    [*] --> draft
    draft --> scheduled : set_dates
    scheduled --> draft : return_to_draft
    scheduled --> published : admin_publish
    published --> scheduled : admin_unpublish
    published --> active : start_date_reached
    active --> frozen : admin_freeze
    frozen --> active : admin_resume
    active --> completed : end_date_reached
    active --> completed : admin_complete_early
    frozen --> completed : admin_terminate
    completed --> archived : archive_process_complete
    archived --> [*]
```

| From | To | Trigger | Authorization | Preconditions |
|---|---|---|---|---|
| `draft` | `scheduled` | Dates set | `admin` / `super_admin` | Start date < end date; Manifest valid |
| `scheduled` | `draft` | Return to draft | `admin` / `super_admin` | No learner visibility yet |
| `scheduled` | `published` | Admin publish | `admin` / `super_admin` | Manifest review complete |
| `published` | `scheduled` | Admin unpublish | `admin` / `super_admin` | Season has not started |
| `published` | `active` | Start date reached | Automatic | System scheduler trigger |
| `active` | `frozen` | Admin freeze | `admin` / `super_admin` | Emergency or planned pause |
| `frozen` | `active` | Admin resume | `admin` / `super_admin` | Freeze reason resolved |
| `active` | `completed` | End date reached | Automatic | Calendar complete |
| `active` | `completed` | Complete early | `super_admin` only | Emergency termination |
| `frozen` | `completed` | Terminate | `super_admin` only | Irreversible from frozen |
| `completed` | `archived` | Archive process | Automatic | Completion processing done |

---

## 20. Season Calendar

### 20.1 Purpose

The Season Calendar defines the temporal structure within an Active Season. It orchestrates the sequence of educational phases, ensuring that platform activities are coordinated and learners knowledge growth a coherent rhythm.

### 20.2 Calendar Phases

| Phase | Purpose | Duration | Activities |
|---|---|---|---|
| `learning_phase` | Foundational learning | Configurable (default: majority of season) | Reading, listening, AI-assisted learning, Reading Room participation |
| `competition_preparation` | Prepare for competition | Configurable (default: 1 week) | Review, practice, form study groups |
| `training_week` | Familiarize with competition environment | 1 week | Training matches using official infrastructure; no permanent titles |
| `championship_week` | Official educational tournament | 1 week | Qualification, elimination matches, finals, champion determination |
| `season_closing` | Recognition and reflection | Configurable (default: 3-5 days) | Reward distribution, title ceremony, completion report generation |
| `archive_phase` | Historical preservation | Automatic | Archive creation, immutable record storage |

### 20.3 Phase Sequencing

```mermaid
timeline
    title Season Calendar Phase Sequence
    section Season
        Learning Phase : Reading activities<br/>Podcast listening<br/>Article engagement<br/>Reading Rooms
        Competition Preparation : Review content<br/>Form groups<br/>Study themes
        Training Week : Practice matches<br/>Environment familiarization<br/>No permanent records
        Championship Week : Qualifications<br/>Eliminations<br/>Finals<br/>Champions crowned
        Season Closing : Rewards published<br/>Titles granted<br/>Report generated
        Archive Phase : Immutable archive<br/>Historical preservation
```

### 20.4 Phase Transition Rules

| Rule | Description |
|---|---|
| Sequential | Phases progress in order; skipping phases requires `super_admin` authorization |
| Automatic | Phase transitions occur at configured dates/times without manual intervention |
| Event-published | Every phase transition publishes a domain event consumed by coordinated modules |
| Irreversible | Once a phase transition occurs, the previous phase cannot be re-entered (except via Season freeze) |

### 20.5 Calendar Orchestration

The Educational Calendar MUST coordinate modules. It MUST NOT own their internal business logic.

```mermaid
flowchart TD
    subgraph Calendar["Educational Calendar"]
        LP["Learning Phase"]
        CP["Competition<br/>Preparation"]
        TW["Training Week"]
        CW["Championship Week"]
        SC["Season Closing"]
        AP["Archive Phase"]
    end

    LP -->|"phase transition"| CP
    CP -->|"phase transition"| TW
    TW -->|"phase transition"| CW
    CW -->|"phase transition"| SC
    SC -->|"phase transition"| AP

    LP -->|"season.learning_phase_started"| KF["Knowledge Forest"]
    LP -->|"season.learning_phase_started"| CONTENT["Content"]
    LP -->|"season.learning_phase_started"| RR["Reading Rooms"]
    CP -->|"season.competition_prep_started"| EC["Educational<br/>Competitions"]
    TW -->|"season.training_week_started"| EC
    CW -->|"season.championship_week_started"| EC
    CW -->|"season.championship_week_started"| LB["Leaderboards"]
    SC -->|"season.closing_started"| ACH["Achievements"]
    SC -->|"season.rewards_published"| NOTIF["Notifications"]
    AP -->|"season.archived"| ARCH["Season Archive"]

    style Calendar fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px
```

---

## 21. Educational Calendar

### 21.1 Architecture

The Educational Calendar is an embedded value object within the Season aggregate. It defines the sequence and timing of calendar phases. The calendar is defined in the Season Manifest during Draft/Scheduled states and becomes immutable when the Season becomes Active.

### 21.2 Calendar Phase Detail

#### Learning Phase

The Learning Phase is the primary educational period of the Season. During this phase:

- Learners engage with Books, Articles, and Podcasts.
- Reading Rooms host season-themed discussions.
- AI System provides themed recommendations.
- Learning Continuity advances through verified activities.
- Knowledge Forest growth occurs normally.

#### Competition Preparation

The Competition Preparation phase signals the approaching Championship Week:

- Educational Competitions module prepares question pools.
- Learners may form study groups in Reading Rooms.
- Review content is highlighted by the AI System.
- Registration for Championship Week opens.

#### Training Week

Training Week exists to familiarize participants with the competition environment:

- Training matches use the official competition infrastructure.
- Practice is supported; no consequences for incorrect answers.
- No champions are produced.
- No permanent titles are granted.
- No official seasonal winners are determined.
- Training participation MAY generate analytical insights for learners.
- Leaderboards may show training performance (clearly marked as unofficial).

```mermaid
flowchart TD
    subgraph TW["Training Week"]
        A["Open training matches"]
        B["Use official infrastructure"]
        C["Practice encouraged"]
        D["No champions"]
        E["No permanent titles"]
        F["Analytical insights OK"]
    end

    A --> B --> C
    C --> D
    C --> E
    C --> F

    style TW fill:#fff8e1,stroke:#f9a825,stroke-width:2px
```

#### Championship Week

Championship Week represents the official educational tournament:

- Qualification matches determine advancement.
- Elimination matches progress toward finals.
- Finals determine Season Champions.
- Result publication occurs after each round.
- Historical preservation of all match results.

Championship Week MUST produce:
- Official Champions (per competition category).
- Competition Titles (granted by Educational Competitions, visibility controlled by Seasons).
- Historical Records (permanent, immutable).

```mermaid
flowchart TD
    subgraph CW["Championship Week"]
        Q["Qualification"]
        E["Elimination Matches"]
        F["Finals"]
        C["Champion Determination"]
        R["Result Publication"]
        H["Historical Preservation"]
    end

    Q -->|"advance"| E
    E -->|"advance"| F
    F -->|"determine"| C
    C -->|"publish"| R
    R -->|"preserve"| H

    style CW fill:#ffebee,stroke:#c62828,stroke-width:2px
```

#### Season Closing

Season Closing handles post-competition activities:

- Final Learning Continuity state is recorded.
- Season Rewards are published.
- Season Titles are granted.
- Season Completion Report is generated.
- Learners receive notification of their season accomplishments.

#### Archive Phase

The Archive Phase creates the permanent historical record:

- SeasonArchive aggregate is created.
- SeasonCompletionReport is finalized and attached.
- All mutable Season state is snapshotted into immutable form.
- Historical queries are redirected to the archive.

---

## 22. Season Manifest

### 22.1 Purpose

Every Season MUST own a Season Manifest. The Manifest represents the educational identity of the Season. It is the single source of truth for what the Season is, what it covers, and what learners can expect.

### 22.2 Manifest Attributes

| Attribute | Type | Description | Mutable After Active? |
|---|---|---|---|
| Season Identifier | UUIDv7 | Unique identifier | No |
| Season Name | String | Human-readable name | No |
| Educational Mission | String | The educational purpose of the Season | No |
| Theme | SeasonTheme | Educational theme | No |
| Educational Objectives | String[] | Specific learning goals | No |
| Supported Knowledge Categories | UUID[] | References to `forest.nodes` | No |
| Competition Calendar | Embedded | Schedule of competition phases | No |
| Learning Calendar | Embedded | Schedule of learning phases | No |
| Reward Definitions | SeasonReward[] | Rewards available this season | Administrative only |
| Seasonal Titles | SeasonTitle[] | Titles available this season | Administrative only |
| Visibility | Enum | `draft`, `scheduled`, `published` | Transitions per lifecycle |
| Start Date | DateTime | Season start | No |
| End Date | DateTime | Season end | No |
| Archive Metadata | Embedded | Archive configuration | Administrative only |

### 22.3 Manifest Immutability

The Season Manifest MUST become immutable once the Season becomes `active`, except for explicitly allowed administrative operations.

**Immutable after Active:**
- Season Name
- Educational Mission
- Theme
- Educational Objectives
- Supported Knowledge Categories
- Competition Calendar
- Learning Calendar
- Start Date
- End Date

**Administratively mutable after Active:**
- Reward Definitions (may add emergency rewards)
- Seasonal Titles (may add emergency titles)
- Archive Metadata (configuration changes)

Any administrative modification MUST be:
- Authorized by `super_admin` only.
- Logged in the administrative audit trail.
- Published as a `season.manifest_administratively_modified` event.
- Documented with reason and authorization reference.

### 22.4 Manifest Versioning

Every Manifest carries a version number that increments on every administrative modification after the Season becomes Active. The version history is preserved for audit purposes.

| Version | State At | Change | Authorized By | Timestamp |
|---|---|---|---|---|
| 1.0.0 | `active` | Initial activation | System | [timestamp] |
| 1.0.1 | `active` | Emergency reward added | `super_admin` [id] | [timestamp] |
| 1.0.2 | `completed` | Archive metadata updated | `super_admin` [id] | [timestamp] |

---

## 23. Season Progression

### 23.1 Progression Model

Season Progression describes how a learner advances through a Season. Progression is multi-dimensional:

| Dimension | Tracked By | Advancement Mechanism |
|---|---|---|
| Learning Continuity | Seasons | Verified educational activities |
| Knowledge Score | Knowledge Forest | Content mastery, reading completion |
| Competition Performance | Educational Competitions | Match results, tournament placement |
| Community Engagement | Reading Rooms | Room participation, discussion |
| Content Completion | Books/Articles/Podcasts | Reading/listening completion |

### 23.2 Seasons Role in Progression

The Seasons module tracks and orchestrates progression timing. It does not calculate progression values owned by other modules.

| Dimension | Seasons Role | Owner |
|---|---|---|
| Learning Continuity | Full ownership — tracks, verifies, reports | Seasons |
| Knowledge Score | Consumes events; never calculates | Knowledge Forest |
| Competition Performance | Schedules when competitions occur; reads results | Educational Competitions |
| Community Engagement | Proposes seasonal room topics; consumes participation events | Reading Rooms |
| Content Completion | Curates themed collections; consumes completion events | Content modules |

---

## 24. Learning Continuity

### 24.1 Core Definition

Learning Continuity represents sustained educational engagement across a Season. It is the primary engagement metric owned by the Seasons module.

**Learning Continuity MUST NEVER be a Login Streak.**

### 24.2 Verified Educational Activities

Learning Continuity MUST only advance through verified educational activities. Examples include:

| Activity | Verification Source | Event |
|---|---|---|
| Reading Books | `content.chapter_read` event (`NIBLAN-BE-ARCH-001` Section 38.2) | `content.chapter_read` |
| Reading Articles | Article completion signal (`NIBLAN-ARTICLES-001` Section 14.2) | Proposed: `content.article_read` |
| Listening to Podcasts | Podcast episode completion | Proposed: `podcast.episode_completed` |
| Participating in Reading Rooms | Room session participation (`NIBLAN-RR-001` Section 16) | `reading_rooms.session_participated` |
| Educational Competitions | Competition participation (`NIBLAN-EC-001`) | `competition.participated` |
| AI-assisted Educational Activities | AI session completion (`NIBLAN-AI-001` Section 28) | `ai.message_exchanged` |
| Other approved educational interactions | Per approved activity registry | Per approved event |

### 24.3 Activities That MUST NOT Advance Continuity

| Activity | Reason Excluded |
|---|---|
| Login | Presence does not imply learning |
| Application Launch | Same as login |
| Screen View | Passive consumption without verification |
| Passive Presence | Being online is not learning |
| Idle Time | No educational activity occurring |
| Background Activity | Not an intentional educational act |

### 24.4 Continuity Philosophy

Learning Continuity MUST represent continuous learning rather than application usage. The architecture intentionally excludes passive signals to align platform incentives with genuine educational engagement.

### 24.5 Continuity Metrics

| Metric | Description | Source |
|---|---|---|
| Consecutive Verified Days | Days with at least one verified activity, without break | Calculated from activity events |
| Total Verified Activities | Count of all verified activities in the Season | Aggregate of activity events |
| Current Streak | Current consecutive days with verified activity | Derived from consecutive days |
| Longest Streak | Maximum consecutive days achieved in the Season | Tracked during Season |
| Activity Diversity | Count of distinct activity types | Derived from activity types |

### 24.6 Universal Streak Engine Delegation

**Architecture Resolution (ISS-02):** The consecutive-day streak calculation underlying `Current Streak` and `Longest Streak` (Section 24.5) is **not implemented independently within the Seasons module**. Seasons delegates all consecutive-day streak tracking to the shared **Universal Streak Engine** (`internal/shared/streak/StreakService`), the platform's single canonical implementation of daily activity streak logic.

The Seasons module is responsible for:
- Receiving verified educational activity events (Section 24.2)
- Forwarding them to `StreakService` with the appropriate `context_type = 'learning_continuity'` and `season_id`
- Reading back the current and longest streak values from the engine's response
- Managing the Learning Continuity lifecycle state machine (Section 25) based on those values
- Managing Freeze Token consumption and recovery (the Freeze Token mechanism is a Seasons-specific capability, not part of the core streak engine)

The Universal Streak Engine is responsible for:
- Maintaining the consecutive-day activity record per `(account_id, context_type, season_id)`
- Detecting streak breaks (a calendar day with no verified activity)
- Providing the `current_streak` and `longest_streak` read values back to the calling module

This delegation eliminates duplicate streak calculation code while preserving all Learning Continuity capabilities documented in this section.



---

## 25. Learning Continuity Lifecycle

### 25.1 Lifecycle Stages

```mermaid
stateDiagram-v2
    [*] --> initialization : Season becomes active
    initialization --> growth : First verified activity
    growth --> maintenance : Steady activity pattern
    maintenance --> growth : Increased activity
    growth --> freeze : Freeze token consumed
    maintenance --> freeze : Freeze token consumed
    freeze --> recovery : Freeze period ends
    freeze --> recovery : Token consumed, activity resumes
    recovery --> growth : Verified activity after freeze
    recovery --> reset : No activity after freeze grace period
    growth --> reset : Continuity break
    maintenance --> reset : Continuity break
    reset --> growth : New activity after reset
    growth --> historical_preservation : Season completes
    maintenance --> historical_preservation : Season completes
    freeze --> historical_preservation : Season completes
    recovery --> historical_preservation : Season completes
    reset --> historical_preservation : Season completes
    historical_preservation --> [*]
```

### 25.2 Stage Definitions

| Stage | Entry Conditions | Exit Conditions | Published Events | Administrative Controls |
|---|---|---|---|---|
| `initialization` | Season becomes `active`; continuity record created | First verified activity received | `learning_continuity.initialized` | Admin may pre-configure; `super_admin` may bulk-initialize |
| `growth` | First verified activity processed | Continuity stabilizes; freeze consumed; break occurs | `learning_continuity.updated` | Admin may manually credit (audit required) |
| `maintenance` | Steady verified activity pattern established | Activity increases; freeze consumed; break occurs | `learning_continuity.maintained` | Admin may manually credit (audit required) |
| `freeze` | Freeze Token consumed | Freeze period expires; activity resumes; Season ends | `learning_continuity.frozen`, `freeze_token.consumed` | Admin may revoke freeze (audit required) |
| `recovery` | Freeze period ends | Verified activity resumes (→ growth); grace period expires (→ reset) | `learning_continuity.recovery_started` | Admin may extend grace period |
| `reset` | Continuity break after freeze grace; or direct break without freeze | New verified activity after reset; Season ends | `learning_continuity.reset` | Admin may restore (audit required) |
| `historical_preservation` | Season completes or learner record archived | Permanent archive created | `learning_continuity.historically_preserved` | None — immutable after archive |

---

## 26. Learning Continuity Policy

### 26.1 Educational Verification

Every activity that advances Learning Continuity MUST be independently verifiable. Verification mechanisms:

| Activity Type | Verification Mechanism | Trust Level |
|---|---|---|
| Book chapter read | `content.chapter_read` Outbox event from Books module | High — event-driven from content module |
| Article read | Article view + time-on-page threshold | Medium — may require enhancement |
| Podcast episode completed | Episode progress event from Podcasts module | High — event-driven |
| Reading Room participation | Session attendance event from Reading Rooms | High — event-driven |
| Competition participation | Official competition result event | High — event-driven |
| AI session | `ai.message_exchanged` event from AI module | Medium — conversational, not necessarily educational |

### 26.2 Minimum Activity Requirements

For a day to count toward Learning Continuity, at least one verified educational activity MUST occur on that calendar day (UTC boundary). The specific activity type does not matter — any approved activity advances continuity.

### 26.3 Grace Periods

| Grace Period | Description | Duration | Behavior |
|---|---|---|---|
| Daily grace | Time window after UTC midnight to still count previous day | `[PLACEHOLDER: confirm duration — not specified]` | Activities within grace period count toward previous day |
| Freeze grace | Time after freeze expiration before continuity breaks | `[PLACEHOLDER: confirm duration — typically 24-48 hours]` | Allows natural resumption without break |
| Recovery grace | Extended grace after freeze for learners to resume | `[PLACEHOLDER: confirm duration]` | Longer than freeze grace for post-freeze recovery |

### 26.4 Freeze Interaction

When a Freeze Token is consumed:

1. Current continuity state is preserved.
2. No new activities are required during the freeze period.
3. Activities during freeze do not advance continuity (they are recorded but streak is frozen).
4. Upon freeze expiration, recovery grace period begins.
5. If activity resumes within recovery grace, continuity continues from preserved state.
6. If no activity within recovery grace, continuity breaks.

### 26.5 Recovery Policy

After a continuity break:

- Consecutive days counter resets to zero.
- Total verified activities count is preserved (not reset).
- Longest streak is preserved (if not exceeded later).
- A new verified activity starts a new consecutive days count from 1.

### 26.6 Abuse Prevention

| Mechanism | Description |
|---|---|
| Event source verification | Only events from approved module Outbox publishers count |
| Rate limiting | Maximum continuity advances per day (typically 1) |
| Activity diversity requirement | `[PLACEHOLDER: confirm whether diversity is required — not specified]` |
| Anti-gaming detection | Anomalous activity patterns flagged for review |
| Manual credit audit trail | All administrative continuity modifications logged |

### 26.7 Auditability

Every Learning Continuity state change MUST be:
- Recorded with timestamp.
- Attributed to source event or administrative action.
- Available for administrative audit.
- Included in learner-facing transparency.

---

## 27. Freeze Tokens

### 27.1 Purpose

Freeze Tokens exist to preserve Learning Continuity during approved inactivity. They acknowledge that learners have legitimate reasons for temporary educational absence (travel, illness, personal circumstances) and provide a mechanism to maintain continuity motivation through these periods.

### 27.2 Core Constraints

Freeze Tokens MUST:
- Preserve existing Learning Continuity state.
- Pause the continuity timer during the freeze period.
- Allow normal activity recording (without continuity advancement) during freeze.

Freeze Tokens MUST NEVER:
- Increase educational progress.
- Generate Knowledge Score.
- Generate Achievements.
- Generate Leaderboard positions.
- Create continuity where none existed.
- Be used retroactively after a break has already occurred.

### 27.3 Freeze Token Model

| Attribute | Description |
|---|---|
| Token ID | UUIDv7 |
| Account ID | Owner of the token |
| Season ID | Season in which the token applies |
| Status | `available`, `consumed`, `expired`, `revoked` |
| Created At | When the token was granted |
| Expires At | When the token expires if not consumed |
| Consumed At | When the token was consumed (if applicable) |
| Freeze Duration | How long the freeze lasts once consumed |
| Reason Category | Administrative category for grant |

---

## 28. Freeze Token Lifecycle

### 28.1 Lifecycle Diagram

```mermaid
stateDiagram-v2
    [*] --> creation : Token granted
    creation --> storage : Available to learner
    storage --> consumption : Learner consumes
    storage --> expiration : Expires unused
    consumption --> expiration : Freeze period ends
    creation --> revocation : Admin revokes
    storage --> revocation : Admin revokes
    expiration --> historical_records : Recorded
    consumption --> historical_records : Recorded
    revocation --> historical_records : Recorded
    historical_records --> [*]
```

### 28.2 Stage Definitions

| Stage | Description | Rules |
|---|---|---|
| `creation` | Token is granted to a learner | Authorized by system (automatic) or admin (manual); must have valid reason |
| `storage` | Token is available but not yet consumed | Visible to learner; consumable before expiry; may be revoked by admin |
| `consumption` | Token is consumed, freeze is active | Continuity timer paused; activities recorded without advancement; freeze duration runs |
| `expiration` | Token expires (consumed or unused) | Consumed: freeze period ended; Unused: token wasted; recovery grace begins |
| `revocation` | Token revoked by administrator | Immediate termination of freeze (if active); audit trail required |
| `historical_records` | Token record preserved | Immutable record of token lifecycle; available for audit and transparency |

---

## 29. Freeze Token Policies

### 29.1 Eligibility

| Eligibility Rule | Description |
|---|---|
| Active Season | Freeze Tokens only apply to Active Seasons |
| Active Continuity | Learner must have active (non-broken) continuity to consume a freeze |
| Season Participation | Learner must have recorded at least one verified activity in the Season |
| Token Availability | Learner must have an unconsumed, unexpired token |

### 29.2 Maximum Capacity

| Capacity Rule | Description |
|---|---|
| Tokens per Season | Maximum number of freeze tokens a learner may receive per Season — `[PLACEHOLDER: confirm number]` |
| Tokens per Account | Maximum unused tokens across all seasons — `[PLACEHOLDER: confirm policy]` |
| Freeze Duration | Length of each freeze once consumed — `[PLACEHOLDER: confirm duration (suggestion: 3-7 days)]` |
| Total Freeze per Season | Maximum cumulative freeze time per Season — `[PLACEHOLDER: confirm limit]` |

### 29.3 Expiration Rules

| Rule | Description |
|---|---|
| Unused token expiry | Tokens expire after a configured period if not consumed — `[PLACEHOLDER: confirm duration]` |
| Consumed freeze expiry | Freeze automatically expires after configured freeze duration |
| Season boundary | All unused tokens expire when Season completes |
| No rollover | Tokens do not roll over to subsequent seasons |

### 29.4 Administrative Overrides

| Override | Authorization | Audit Requirement |
|---|---|---|
| Manual grant | `admin` / `super_admin` | Reason, account, season, duration |
| Revocation | `super_admin` only | Reason, original grant reference |
| Extension | `admin` / `super_admin` | Reason, original token reference |
| Bulk grant | `super_admin` only | List of accounts, reason, emergency justification |

### 29.5 Fraud Prevention

| Mechanism | Description |
|---|---|
| Consumption timing | Token must be consumed *before* a continuity break; retroactive consumption is prohibited |
| Activity verification | Tokens only granted to accounts with verified educational activity |
| Rate limiting | Maximum grant frequency per account — `[PLACEHOLDER: confirm limit]` |
| Pattern detection | Automated detection of suspicious freeze request patterns |
| Audit review | All manual grants subject to periodic audit |

### 29.6 Audit Logs

Every Freeze Token operation MUST generate an audit log entry:

| Log Entry | Fields |
|---|---|
| Grant | token_id, account_id, season_id, granted_by, grant_reason, created_at, expires_at, freeze_duration |
| Consumption | token_id, account_id, season_id, consumed_at, continuity_state_at_consumption |
| Expiration | token_id, account_id, season_id, expired_at, expiration_reason (consumed_expiry / unused_expiry / season_end) |
| Revocation | token_id, account_id, season_id, revoked_by, revoke_reason, revoked_at |

### 29.7 Transparency

Learners MUST have visibility into:
- Freeze Tokens available to them.
- Freeze Tokens consumed.
- Freeze Token expiration dates.
- Current freeze status (if active).
- Historical freeze usage across seasons.

---

## 30. Season Rewards

### 30.1 Purpose

Season Rewards recognize educational accomplishment. They provide tangible recognition for participation, achievement, and excellence during a Season.

### 30.2 Reward Principles

Season Rewards MUST:
- Recognize genuine educational accomplishment.
- Be visible on Public Profiles.
- Be preserved in Season History.
- Be distinct from Achievement unlocks.

Season Rewards MUST NOT:
- Replace Knowledge Score.
- Modify Knowledge Score.
- Be tradable or transferable between accounts.
- Expire (permanent historical record).

### 30.3 Reward Categories

| Category | Description | Example |
|---|---|---|
| `completion_reward` | Granted for completing the Season (minimum participation threshold) | "Season 2026-Q3 Participant" badge |
| `participation_recognition` | Granted for sustained engagement | "Active Learner" recognition |
| `educational_milestone` | Granted for reaching specific educational thresholds | "100 Chapters Read" milestone |
| `historical_reward` | Granted for exceptional historical comparison | "Top 10% of All Learners" |

### 30.4 Reward Timing

Rewards are published during the Season Closing phase. The timing is controlled by the Seasons module; the reward definitions are part of the Season Manifest.

### 30.5 Public Profile Presentation

Rewards appear on Public Profiles:
- Current Season rewards: prominently displayed.
- Historical rewards: accessible via season history.
- Reward detail: name, description, season reference, date granted.

---

## 31. Season Titles

### 31.1 Purpose

Season Titles represent historical educational honors. They are permanent recognitions granted for exceptional accomplishment during a Season.

### 31.2 Title Independence

Season Titles MUST be independent from:
- Knowledge Score (titles are not score thresholds).
- Achievements (titles are not achievement unlocks).
- Leaderboards (titles are not ranking positions).
- Competition Titles (competition winners have separate titles owned by Educational Competitions).

### 31.3 Title Types

| Title Type | Description | Granting Criteria |
|---|---|---|
| `seasonal_champion` | Overall outstanding performance | Top performers across all dimensions |
| `top_reader` | Exceptional reading accomplishment | Most books/chapters/articles consumed |
| `knowledge_contributor` | Exceptional community knowledge sharing | Reading Room mentorship, discussion quality |
| `reading_room_mentor` | Outstanding Reading Room leadership | Room creation, facilitation, member support |
| `educational_excellence` | Comprehensive educational achievement | Strong performance across all dimensions |
| `future_extension` | `[PLACEHOLDER]` | Reserved for future title categories |

### 31.4 Title Granting

Titles are granted during Season Closing. The evaluation is performed by the TitleGrantingService, which:

1. Consumes data from all relevant modules (via events).
2. Applies title-specific criteria.
3. Determines title recipients.
4. Publishes `season.title_granted` events.
5. Records titles in Season Archive.

### 31.5 Title Permanence

Season Titles are permanent and immutable:
- Displayed on Public Profiles indefinitely.
- Referenced in Season History.
- Cannot be revoked (except in cases of fraud, which requires `super_admin` action).

---

## 32. Public Profile Integration

### 32.1 Integration Points

The Seasons module integrates with Public Profiles through read-only data presentation:

| Data Element | Visibility | Source |
|---|---|---|
| Current Season | Prominent | Active Season aggregate |
| Historical Seasons | List/Grid | SeasonArchive aggregates |
| Learning Continuity | Current + Historical | LearningContinuity aggregates |
| Freeze Token Count | Current Season only | FreezeToken aggregate (count only) |
| Seasonal Titles | All historical | SeasonTitle records |
| Season Rewards | All historical | SeasonReward records |
| Historical Achievements | Cross-reference | Achievements module (`NIBLAN-ACH-001`) |
| Educational Timeline | Chronological view | SeasonArchive + activity events |

### 32.2 Profile Integration Diagram

```mermaid
flowchart TD
    subgraph Profile["Public Profile"]
        CS["Current Season"]
        HS["Historical Seasons"]
        LC["Learning Continuity"]
        FT["Freeze Token Visibility"]
        ST["Seasonal Titles"]
        SR["Season Rewards"]
        ET["Educational Timeline"]
    end

    S["Seasons Module"]
    KF["Knowledge Forest"]
    ACH["Achievements"]

    S -->|"reads"| CS
    S -->|"reads"| HS
    S -->|"reads"| LC
    S -->|"reads"| FT
    S -->|"reads"| ST
    S -->|"reads"| SR
    S -->|"reads"| ET

    KF -->|"cross-reference"| ET
    ACH -->|"cross-reference"| ET

    style Profile fill:#e3f2fd,stroke:#1565c0,stroke-width:2px
    style S fill:#e8f5e9,stroke:#2e7d32,stroke-width:1px
```

### 32.3 Freeze Token Visibility

Freeze Tokens are visible on Public Profiles as:
- Count of tokens available (current season).
- Count of tokens consumed (current season).
- Historical freeze usage summary (all seasons).
- Individual freeze details: duration, reason category, dates.

Freeze Token visibility MUST NOT reveal:
- Specific personal reasons for freeze.
- Administrative notes on manual grants.
- Pattern analysis that could identify vulnerability.

---

## 33. Season History

### 33.1 Purpose

Every completed Season MUST remain historically accessible. Season History preserves the educational journey for reflection, recognition, and community sharing.

### 33.2 Historical Preservation Scope

| Element | Preservation Method | Accessibility |
|---|---|---|
| Archived Seasons | SeasonArchive aggregate | All authenticated users (own history); public profiles |
| Historical Statistics | SeasonCompletionReport | Own history + anonymized aggregates |
| Historical Titles | Immutable title records | Public (on profiles) |
| Historical Rewards | Immutable reward records | Own history + public (on profiles) |
| Historical Continuity | LearningContinuity snapshot | Own history only |
| Historical Leaderboards | Leaderboard snapshot at season end | Public (archived rankings) |
| Historical Competitions | Competition result references | Public (via Educational Competitions) |

### 33.3 Archive Lifecycle

```mermaid
flowchart TD
    A["Season Completes"] --> B["SeasonCompletionReport Generated"]
    B --> C["SeasonArchive Created"]
    C --> D["Immutable Historical Record"]
    D --> E["Serves Historical Queries"]
    D --> F["Public Profile Integration"]
    D --> G["Anonymized Analytics"]

    style A fill:#fff8e1,stroke:#f9a825,stroke-width:1px
    style D fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px
```

---

## 34. Knowledge Forest Integration

### 34.1 Integration Contract

The Seasons module MUST consume Knowledge Forest information. It MUST NEVER:

- Calculate Knowledge Score.
- Modify Knowledge Score.
- Recalculate Knowledge Units.
- Override Knowledge Forest decisions.

Knowledge Score ownership remains governed exclusively by `NIBLAN-KF-001`.

### 34.2 Consumed Information

| Information | Source | Purpose |
|---|---|---|
| Knowledge Score snapshot | `forest.node_progress` | Season Completion Report |
| Knowledge Score transaction summary | `knowledge_forest.ledger` | Season analytics |
| Tree growth events | Knowledge Forest events | Season Completion Report |
| Mastery level changes | `forest.node_progress` | Educational timeline |

### 34.3 Published Information

| Information | Target | Purpose |
|---|---|---|
| Season theme context | Knowledge Forest | Themed content recommendations |
| Season calendar phase | Knowledge Forest | Timed content campaigns |
| Learning activity events | Knowledge Forest | Knowledge Score calculation (indirect via content module events) |

### 34.4 Integration Diagram

```mermaid
flowchart LR
    S["Seasons Module"]
    KF["Knowledge Forest<br/>(NIBLAN-KF-001)"]

    S -->|"consumes: scores, progress, Knowledge Score summary"| KF
    KF -->|"consumes: season events, theme context"| S

    note["Seasons reads Knowledge Forest data.<br/>Seasons never writes Knowledge Forest data."]

    style S fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px
    style KF fill:#fff3e0,stroke:#ef6c00,stroke-width:1px
```

---

## 35. Achievement Integration

### 35.1 Integration Contract

Seasons MAY unlock seasonal achievements. The Seasons module MUST NEVER own the Achievement system.

Achievement ownership remains governed exclusively by `NIBLAN-ACH-001`.

### 35.2 Seasonal Achievement Triggering

| Achievement Type | Trigger | Seasons Role |
|---|---|---|
| Season participation | Minimum activity threshold reached | Seasons publishes event; Achievements evaluates |
| Season completion | Season completed with continuity | Seasons publishes event; Achievements evaluates |
| Championship participation | Championship Week entered | Seasons publishes event; Achievements evaluates |
| Seasonal champion | Top performance in season | Seasons publishes event; Achievements evaluates |
| Thematic achievements | Theme-specific accomplishments | Seasons provides theme context; Achievements evaluates |

### 35.3 Published Events

| Event | Consumer | Purpose |
|---|---|---|
| `season.participation_threshold_reached` | Achievements | Trigger participation achievements |
| `season.completed` | Achievements | Trigger completion achievements |
| `season.championship_entered` | Achievements | Trigger championship achievements |
| `season.excellence_recognized` | Achievements | Trigger excellence achievements |

---

## 36. Leaderboard Integration

### 36.1 Integration Contract

Leaderboards MUST remain owned by `NIBLAN-LEAD-001`.

The Seasons module MUST define:
- Season scope (which season a leaderboard belongs to).
- Season visibility (when leaderboard is visible to learners).
- Season publication timing (when rankings are published).
- Season archival timing (when leaderboard moves to historical view).

The Seasons module MUST NEVER calculate rankings.

### 36.2 Seasonal Leaderboard Lifecycle

| Phase | Seasons Action | Leaderboards Action |
|---|---|---|
| Season Active | Makes leaderboard visible | Continues ranking calculation |
| Training Week | May show training leaderboard (unofficial) | Calculates training performance |
| Championship Week | Makes championship leaderboard visible | Calculates championship rankings |
| Season Closing | Publishes final rankings | Freezes rankings |
| Season Archived | Redirects to historical view | Serves archived rankings |

### 36.3 Integration Events

| Event | Producer | Consumer | Purpose |
|---|---|---|---|
| `season.leaderboard_visibility_changed` | Seasons | Leaderboards | Control when leaderboard is visible |
| `season.leaderboard_published` | Seasons | Leaderboards | Trigger final ranking publication |
| `season.leaderboard_archived` | Seasons | Leaderboards | Move to historical view |

---

## 37. Competition Integration

### 37.1 Integration Contract

Competitions MUST remain owned by `NIBLAN-EC-001`.

The Seasons module MUST coordinate:
- Competition availability (when competitions open/close).
- Competition phases (preparation, training, championship).
- Competition opening (triggered by calendar phase).
- Competition closing (triggered by calendar phase).
- Championship timing (when championship week occurs).

The Seasons module MUST NEVER own:
- Matchmaking.
- Question generation.
- Winner determination.
- Educational integrity enforcement.
- Competition business logic.

### 37.2 Competition Scheduling

```mermaid
timeline
    title Competition Scheduling within Season
    section Season Calendar
        Learning Phase : Competitions not available
        Competition Preparation : Registration opens<br/>Question pool prepared
        Training Week : Training matches active<br/>Unofficial rankings
        Championship Week : Official competition<br/>Champions determined
        Season Closing : Results published<br/>Historical preservation
```

### 37.3 Integration Events

| Event | Producer | Consumer | Purpose |
|---|---|---|---|
| `season.competition_availability_changed` | Seasons | Educational Competitions | Signal availability window |
| `season.training_week_started` | Seasons | Educational Competitions | Open training matches |
| `season.championship_week_started` | Seasons | Educational Competitions | Begin championship |
| `season.competition_window_closing` | Seasons | Educational Competitions | Signal approaching closure |
| `competition.results_finalized` | Educational Competitions | Seasons | Consume for season closing |

---

## 38. Reading Room Integration

### 38.1 Integration Contract

The Seasons module integrates with Reading Rooms for seasonal participation enhancement.

### 38.2 Seasonal Reading Events

| Event Type | Seasons Role | Reading Rooms Role |
|---|---|---|
| Seasonal Reading Events | Proposes themed room topics | Creates and hosts themed rooms |
| Community Reading Campaigns | Defines campaign schedule and themes | Hosts campaign-specific sessions |
| Seasonal Participation | Tracks participation events | Generates participation events |
| Reading Challenges | Defines challenge parameters | Hosts challenge rooms |
| Educational Events | Provides educational context | Facilitates discussion |

### 38.3 Integration Events

| Event | Producer | Consumer | Purpose |
|---|---|---|---|
| `season.reading_campaign_defined` | Seasons | Reading Rooms | Themed campaign announcement |
| `season.reading_room_topic_proposed` | Seasons | Reading Rooms | Suggested discussion topics |
| `room.seasonal_participation_recorded` | Reading Rooms | Seasons | Continuity advancement |

---

## 39. Books, Articles & Podcasts Integration

### 39.1 Integration Contract

The Seasons module integrates with content modules for themed educational campaigns.

### 39.2 Seasonal Content Participation

| Content Type | Seasons Role | Content Module Role |
|---|---|---|
| Books | Curates themed reading lists | Provides content, tracks reading |
| Articles | Curates themed article collections | Provides content, tracks engagement |
| Podcasts | Curates themed episode lists | Provides content, tracks listening |
| Educational Campaigns | Defines campaign structure | Participates with content |
| Reading Objectives | Sets season-level reading goals | Tracks individual progress |
| Knowledge Themes | Provides theme context | Tags and categorizes content |

### 39.3 Content Event Consumption

The Seasons module consumes content module events for Learning Continuity tracking:

| Event | Source | Seasons Use |
|---|---|---|
| `content.chapter_read` | Books | Advance Learning Continuity |
| `content.article_read` (Proposed) | Articles | Advance Learning Continuity |
| `podcast.episode_completed` (Proposed) | Podcasts | Advance Learning Continuity |
| `content.book_published` | Books | Themed content curation |
| `article.published` | Articles | Themed content curation |

---

## 40. AI Integration

### 40.1 Integration Contract

The Seasons module coordinates with the AI System for themed educational experiences. AI ownership remains governed by `NIBLAN-AI-001`.

### 40.2 AI Capabilities Used by Seasons

AI MAY:
- Recommend seasonal educational goals.
- Recommend educational content aligned with season theme.
- Generate seasonal insights for learners.
- Detect anomalies in Learning Continuity patterns.
- Assist moderation of season-related content.
- Produce educational analytics for Season Completion Reports.

### 40.3 AI Prohibitions

AI MUST NEVER:
- End Seasons.
- Start Seasons.
- Modify Knowledge Score.
- Modify Competition Results.
- Grant Titles.
- Grant Rewards.
- Consume Freeze Tokens.
- Modify Learning Continuity.

### 40.4 Integration Events

| Event | Producer | Consumer | Purpose |
|---|---|---|---|
| `season.theme_defined` | Seasons | AI System | Theme context for recommendations |
| `season.phase_changed` | Seasons | AI System | Phase-aware recommendation adjustment |
| `ai.seasonal_recommendations_ready` | AI System | Seasons | Themed recommendations available |
| `ai.seasonal_insights_generated` | AI System | Seasons | Insights for completion reports |

---

## 41. Notifications Integration

### 41.1 Integration Contract

The Seasons module publishes events consumed by the Notifications module (`NIBLAN-DBA-SPEC-001` Section 28). Seasons never owns notification delivery.

### 41.2 Notification Events

| Notification Trigger | Event | Timing | Recipients |
|---|---|---|---|
| Season Start | `season.activated` | Season start date | All registered learners |
| Season End | `season.completed` | Season end date | All participants |
| Training Week | `season.training_week_started` | Calendar phase transition | Registered competitors |
| Championship Week | `season.championship_week_started` | Calendar phase transition | All participants |
| Reward Availability | `season.rewards_published` | Season Closing phase | Eligible learners |
| Title Granted | `season.titles_granted` | Season Closing phase | Title recipients |
| Learning Continuity Alert | `learning_continuity.at_risk` | Daily check | Learners with breaking continuity |
| Freeze Token Alert | `freeze_token.expiring_soon` | Token nearing expiry | Token holders |
| Freeze Token Expired | `freeze_token.expired` | Token expiry | Token holders |
| Season Archive | `season.archived` | Archive completion | All participants |

---

## 42. Administration

### 42.1 Administrative Responsibilities

| Responsibility | Authorization | Description |
|---|---|---|
| Season Creation | `super_admin` | Create new Season with initial Manifest |
| Season Publishing | `admin` / `super_admin` | Publish Season to learners |
| Season Scheduling | `admin` / `super_admin` | Set and modify dates (before Active) |
| Emergency Freeze | `admin` / `super_admin` | Freeze an Active Season |
| Emergency Resume | `admin` / `super_admin` | Resume a Frozen Season |
| Early Completion | `super_admin` only | Force-complete an Active Season |
| Manifest Override | `super_admin` only | Modify Manifest after Active |
| Archive Management | `admin` / `super_admin` | Manage archive visibility and access |
| Historical Preservation | System | Automatic archive creation |
| Freeze Token Grant | `admin` / `super_admin` | Manual token grant |
| Freeze Token Revoke | `super_admin` only | Revoke active token |
| Continuity Credit | `super_admin` only | Manually credit continuity (audit required) |
| Reward Addition | `super_admin` only | Add emergency rewards after Active |
| Title Grant Override | `super_admin` only | Manually grant titles |

### 42.2 Administrative Governance

Every administrative action MUST be:
- Authorized through RBAC (`NIBLAN-AUTH-001` Section 33–34).
- Logged with timestamp, actor, action, and reason.
- Published as an administrative event.
- Available for audit review.
- Rate-limited where applicable.

---

## 43. Emergency Operations

### 43.1 Emergency Operations Definition

Emergency Operations are administrative actions taken outside the normal Season Lifecycle. They exist to handle exceptional circumstances.

### 43.2 Emergency Operations Catalog

| Operation | Trigger | Authorization | Effect |
|---|---|---|---|
| Season Suspension | Critical platform issue, security incident, data integrity concern | `super_admin` | Season → `frozen`; all progress paused |
| Emergency Resume | Issue resolved | `super_admin` | Season → `active`; progress resumes |
| Reward Delay | Issue with reward calculation/distribution | `admin` / `super_admin` | Delays reward publication; notifications sent |
| Competition Delay | Issue with competition infrastructure | `admin` / `super_admin` | Extends calendar phase; notifications sent |
| Schedule Adjustment | External event requiring date changes | `super_admin` | Modifies dates (emergency only) |
| Communication Strategy | Any emergency requiring learner communication | `admin` / `super_admin` | Publishes announcement via Notifications |
| Historical Audit | Post-emergency investigation | `super_admin` | Full audit of emergency actions |

### 43.3 Emergency Communication

All Emergency Operations MUST trigger communication:
- Affected learners are notified via Notifications module.
- Administrative action is logged with full context.
- Post-emergency report is generated.
- Season Completion Report notes any emergency operations.

---

## 44. Security

### 44.1 Authorization

Season module authorization follows the project-wide RBAC model (`NIBLAN-AUTH-001` Sections 33–34):

| Role | Season Permissions |
|---|---|
| `reader` | View active/published seasons, own continuity, own tokens, own rewards/titles |
| `creator` | Same as reader (no season administrative functions) |
| `admin` | Full season management except emergency overrides and manifest modification after Active |
| `super_admin` | All operations including emergency overrides, manifest modification, bulk operations |

### 44.2 Administrative Permissions

Detailed permission matrix:

| Operation | reader | creator | admin | super_admin |
|---|---|---|---|---|
| View published season | Yes | Yes | Yes | Yes |
| View own continuity | Yes | Yes | Yes | Yes |
| Consume freeze token | Yes | Yes | Yes | Yes |
| Create season | No | No | No | Yes |
| Edit manifest (draft) | No | No | Yes | Yes |
| Publish/unpublish | No | No | Yes | Yes |
| Freeze/resume | No | No | Yes | Yes |
| Complete early | No | No | No | Yes |
| Modify manifest (after Active) | No | No | No | Yes |
| Grant manual tokens | No | No | Yes | Yes |
| Revoke tokens | No | No | No | Yes |
| Credit continuity | No | No | No | Yes |
| View audit logs | No | No | Yes | Yes |

### 44.3 Audit Logs

All security-relevant operations MUST be audited:

| Operation | Logged Fields |
|---|---|
| Season state transition | season_id, from_state, to_state, actor_id, timestamp, reason |
| Manifest modification | season_id, field_changed, old_value, new_value, actor_id, timestamp |
| Token administration | token_id, operation, account_id, actor_id, timestamp, reason |
| Continuity credit | account_id, season_id, credited_by, reason, timestamp |
| Emergency operation | operation_type, season_id, actor_id, timestamp, justification |

### 44.4 Sensitive Operations

Sensitive operations require additional safeguards:

| Operation | Additional Safeguard |
|---|---|
| Early season completion | Requires second `super_admin` approval |
| Manifest modification after Active | Requires documented justification |
| Bulk token grant | Requires documented emergency justification |
| Continuity manual credit | Requires documented reason; subject to periodic audit |
| Token revocation | Requires documented reason |

### 44.5 Season Integrity

Measures to protect Season integrity:
- Manifest immutability after Active (enforced by domain logic).
- State transition validation (enforced by state machine).
- Event ordering guarantees (Outbox Pattern).
- Archive immutability (enforced by append-only design).

### 44.6 Historical Integrity

Measures to protect historical records:
- Archives are append-only after creation.
- No modification of completed season data.
- Audit trail of all archive access.
- Historical queries served from archive, not mutable sources.

---

## 45. Privacy

### 45.1 Data Classification

| Data Element | Classification | Visibility |
|---|---|---|
| Season Manifest | Public | All authenticated users |
| Educational Calendar | Public | All authenticated users |
| Own Learning Continuity | Personal | Account owner + admin |
| Other's Learning Continuity | Sensitive | Admin only (anonymized aggregates public) |
| Own Freeze Tokens | Personal | Account owner + admin |
| Other's Freeze Tokens | Confidential | Admin only |
| Own Season Titles | Public | Account owner (on public profile) |
| Other's Season Titles | Public | All users (on public profiles) |
| Own Season Rewards | Public | Account owner (on public profile) |
| Other's Season Rewards | Public | All users (on public profiles) |
| Season Completion Report | Personal | Account owner + anonymized aggregates |
| Administrative audit logs | Confidential | Admin / super_admin only |

### 45.2 GDPR Considerations

Per `NIBLAN-DBA-SPEC-001` Section 62:

- Season Archive data is retained permanently (educational historical record).
- Account deletion: Personal identifiers in historical records are anonymized, not erased (community value of historical data).
- Learning Continuity data is anonymized on account deletion.
- Freeze Token history is anonymized on account deletion.
- Audit logs are retained per platform retention policy.

### 45.3 Transparency Requirements

Learners MUST have access to:
- Their complete Learning Continuity record.
- Their Freeze Token history.
- Their Season Rewards and Titles.
- The criteria for rewards and titles they did not receive.
- Administrative actions affecting their account.

---

## 46. Performance

### 46.1 Performance Targets

| Operation | P50 Target | P99 Target | Source/Rationale |
|---|---|---|---|
| Season point lookup | < 5 ms | < 30 ms | Consistent with `NIBLAN-DBA-SPEC-001` Section 63 |
| Learning Continuity update | < 5 ms | < 25 ms | Critical path for activity events |
| Freeze Token consumption | < 10 ms | < 50 ms | Learner-facing operation |
| Historical season query | < 20 ms | < 100 ms | Read-heavy after season completion |
| Season list query | < 10 ms | < 50 ms | Frequently accessed listing |
| Calendar phase transition | < 50 ms | < 200 ms | Background scheduler operation |

### 46.2 Performance Architecture

- Active Season data: cache-aside with Redis, TTL 5–15 minutes.
- Learning Continuity: write-through to Redis, periodic flush to PostgreSQL.
- Season Archive: read-through cache, long TTL (archives are immutable).
- Historical queries: served from archive tables with appropriate indexing.

### 46.3 Caching Strategy

| Data | Pattern | TTL | Invalidation |
|---|---|---|---|
| Active Season manifest | Cache-aside | 15 min | On manifest change (rare) |
| Season list | Cache-aside | 5 min | On season state change |
| Learning Continuity | Write-through | Until season end | Real-time updates |
| Season Archive | Read-through | 60 min | Never (immutable) |

---

## 47. Scalability

### 47.1 Scalability Dimensions

| Dimension | Growth Pattern | Scaling Strategy |
|---|---|---|
| Season count | Linear over time | Horizontal table partitioning by season status |
| Learner continuity records | Active seasons × active learners | Partition by season_id |
| Freeze token records | Moderate growth | Partition by season_id |
| Historical archive | Append-only, ever-growing | Separate archive storage; read replicas |
| Event volume | Proportional to platform activity | Outback Pattern scales with platform |

### 47.2 Archive Growth

Archive growth is the primary long-term scalability concern:

| Strategy | Description |
|---|---|
| Separate archive tables | Archive data in dedicated tables with optimized read patterns |
| Read replicas | Historical queries served from read replicas |
| Compression | Older archives may be compressed (configurable) |
| Cold storage | Very old archives may be moved to slower storage (configurable) |

### 47.3 Scheduler Scaling

The Season scheduler (calendar phase transitions) uses the platform's existing scheduled job infrastructure:

- Distributed lock via `redsync` (`NIBLAN-BE-ARCH-001` Section 41.1).
- Single scheduler instance active across pods.
- Phase transitions are lightweight (publish events, update state).

---

## 48. Observability

### 48.1 Metrics

| Metric | Type | Description |
|---|---|---|
| `season_active_count` | Gauge | Number of currently active seasons |
| `season_state_transitions_total` | Counter | Total state transitions by from/to state |
| `learning_continuity_update_rate` | Counter | Rate of continuity updates |
| `freeze_token_consumption_rate` | Counter | Rate of freeze token consumption |
| `calendar_phase_transition_rate` | Counter | Rate of calendar phase transitions |
| `season_completion_rate` | Gauge | Percentage of learners completing active season |
| `historical_query_latency` | Histogram | Latency of archive queries |
| `scheduler_tick_latency` | Histogram | Latency of scheduler check cycle |

### 48.2 Tracing

Distributed tracing follows the platform-wide OTel strategy (`NIBLAN-BE-ARCH-001` Section 52):

- All season operations carry W3C traceparent.
- Cross-module event propagation preserves trace context.
- AI System integration traces across Go→Python boundary.

### 48.3 Logging

Per `NIBLAN-DBA-SPEC-001` Section 67:

- No PII in logs by default.
- Account references by UUID only.
- Administrative actions logged at INFO.
- Security events logged at WARN.
- Errors logged at ERROR with full context.

### 48.4 Health Checks

| Check | Description | Failure Action |
|---|---|---|
| Season scheduler health | Scheduler is running and processing | Alert on failure |
| Calendar phase alignment | Current phase matches expected phase | Alert on misalignment |
| Archive accessibility | Historical records are queryable | Alert on failure |
| Event publishing | Outbox events are being published | Alert on backlog |

---

## 49. Analytics

### 49.1 Educational KPIs

| KPI | Definition | Calculation |
|---|---|---|
| Learning Continuity Rate | Percentage of learners maintaining continuity through season | Learners with unbroken continuity / Total active learners |
| Book Completion Rate | Percentage of learners completing at least one book | Book completers / Total active learners |
| Reading Participation | Percentage of learners engaging with Books/Articles/Podcasts | Readers / Total active learners |
| Competition Participation | Percentage of learners participating in competitions | Competitors / Total active learners |
| Knowledge Growth | Average Knowledge Score change during season | End score − Start score |
| Community Engagement | Average Reading Room participation per learner | Total room sessions / Total active learners |
| Season Completion Rate | Percentage of learners reaching completion threshold | Completers / Total starters |
| Historical Comparison | Current season metrics vs. previous seasons | Season-over-season comparison |

### 49.2 Analytics Architecture

Analytics data is sourced from:
- Season aggregates (owned by Seasons).
- Knowledge Forest snapshots (consumed from `NIBLAN-KF-001`).
- Content module events (consumed from Books/Articles/Podcasts).
- Competition results (consumed from `NIBLAN-EC-001`).
- Reading Room participation (consumed from `NIBLAN-RR-001`).

Analytics MUST NOT:
- Modify any source data.
- Run queries against mutable operational tables for historical analysis.
- Bypass the event-driven architecture.

---

## 50. Event Catalog

### 50.1 Complete Event Catalog

| Event | Trigger | Producer | Consumers | Architectural Purpose |
|---|---|---|---|---|
| `season.created` | Season aggregate created | Seasons | Notifications, Audit | Announce new season creation |
| `season.scheduled` | Dates set, manifest valid | Seasons | Notifications, Calendar | Commit season to calendar |
| `season.published` | Admin publishes season | Seasons | Notifications, Content, AI | Make season visible to learners |
| `season.activated` | Start date reached | Seasons | ALL MODULES | Begin season operation |
| `season.frozen` | Admin freezes | Seasons | ALL MODULES | Pause season |
| `season.resumed` | Admin resumes from freeze | Seasons | ALL MODULES | Resume season |
| `season.completed` | End date reached or admin action | Seasons | ALL MODULES | End season |
| `season.archived` | Archive process complete | Seasons | ALL MODULES | Historical preservation complete |
| `season.manifest_administratively_modified` | Super admin edits manifest | Seasons | Audit, Notifications | Manifest change audit |
| `season.calendar_phase_changed` | Phase transition | Seasons | ALL MODULES | Calendar progression |
| `season.training_week_started` | Calendar phase | Seasons | Educational Competitions, Leaderboards, Notifications | Training week open |
| `season.championship_week_started` | Calendar phase | Seasons | Educational Competitions, Leaderboards, Achievements, Notifications | Championship begin |
| `season.competition_prep_started` | Calendar phase | Seasons | Educational Competitions | Competition prep phase |
| `season.closing_started` | Calendar phase | Seasons | Achievements, Rewards, Notifications | Season closing |
| `season.rewards_published` | Rewards distributed | Seasons | Notifications, Profiles | Rewards available |
| `season.titles_granted` | Titles assigned | Seasons | Notifications, Profiles, Achievements | Titles awarded |
| `season.leaderboard_published` | Final rankings | Seasons | Leaderboards, Notifications | Rankings published |
| `season.leaderboard_archived` | Rankings archived | Seasons | Leaderboards | Historical rankings |
| `season.reading_campaign_defined` | Campaign created | Seasons | Reading Rooms, Content | Themed campaign |
| `season.theme_defined` | Theme finalized | Seasons | AI System, Content | Theme context |
| `season.excellence_recognized` | Excellence determined | Seasons | Achievements | Excellence achievements |
| `season.participation_threshold_reached` | Learner reaches threshold | Seasons | Achievements | Participation achievements |
| `season.competition_availability_changed` | Window change | Seasons | Educational Competitions | Availability signal |
| `season.competition_window_closing` | Window ending | Seasons | Educational Competitions | Closure warning |
| `learning_continuity.initialized` | Continuity record created | Seasons | Profiles | New continuity record |
| `learning_continuity.updated` | Continuity advanced | Seasons | Profiles | Continuity progression |
| `learning_continuity.maintained` | Steady continuity | Seasons | Profiles | Continuity stable |
| `learning_continuity.frozen` | Continuity frozen | Seasons | Profiles | Freeze active |
| `learning_continuity.recovery_started` | Recovery period begins | Seasons | Profiles | Post-freeze recovery |
| `learning_continuity.reset` | Continuity broken | Seasons | Profiles, Notifications | Break occurred |
| `learning_continuity.historically_preserved` | Record archived | Seasons | Archive | Historical preservation |
| `learning_continuity.at_risk` | Continuity about to break | Seasons | Notifications | Risk alert |
| `freeze_token.created` | Token granted | Seasons | Profiles, Audit | Token available |
| `freeze_token.consumed` | Token consumed | Seasons | Profiles, Audit | Freeze activated |
| `freeze_token.expired` | Token expired | Seasons | Profiles, Notifications | Token/Freeze ended |
| `freeze_token.expiring_soon` | Token nearing expiry | Seasons | Notifications | Expiry warning |
| `freeze_token.revoked` | Token revoked | Seasons | Profiles, Audit | Administrative revocation |
| `season.emergency_operation` | Emergency action | Seasons | Notifications, Audit | Emergency alert |

### 50.2 Event Flow Diagram

```mermaid
flowchart TD
    S["Seasons Module"]

    subgraph SeasonEvents["Season Lifecycle Events"]
        SE1["season.created"]
        SE2["season.scheduled"]
        SE3["season.published"]
        SE4["season.activated"]
        SE5["season.frozen"]
        SE6["season.completed"]
        SE7["season.archived"]
    end

    subgraph CalendarEvents["Calendar Events"]
        CE1["season.calendar_phase_changed"]
        CE2["season.training_week_started"]
        CE3["season.championship_week_started"]
    end

    subgraph ContinuityEvents["Continuity Events"]
        LE1["learning_continuity.updated"]
        LE2["learning_continuity.frozen"]
        LE3["learning_continuity.reset"]
    end

    subgraph TokenEvents["Freeze Token Events"]
        FE1["freeze_token.consumed"]
        FE2["freeze_token.expired"]
    end

    S --> SeasonEvents
    S --> CalendarEvents
    S --> ContinuityEvents
    S --> TokenEvents

    SeasonEvents -->|"consumed by"| ALL["All Modules"]
    CalendarEvents -->|"consumed by"| EC["Educational<br/>Competitions"]
    CalendarEvents -->|"consumed by"| LB["Leaderboards"]
    ContinuityEvents -->|"consumed by"| PROF["Profiles"]
    TokenEvents -->|"consumed by"| PROF

    style S fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px
```

---

## 51. Cross-Module Contracts

### 51.1 Contract Summary

For every module that Seasons coordinates, the contract specifies:

| Module | Consumed Services | Published Events | Consumed Events | Scheduling Responsibility | Business Logic Ownership |
|---|---|---|---|---|---|
| Knowledge Forest | Score/progress queries | `season.*` (theme context) | `forest.*` (growth events) | Seasons provides timing | Knowledge Forest owns scoring |
| Achievements | Achievement state queries | `season.*` (trigger events) | `achievement.*` (unlock events) | Seasons provides timing | Achievements owns criteria |
| Leaderboards | Ranking queries | `season.*` (visibility events) | `leaderboard.*` (rank events) | Seasons controls visibility | Leaderboards owns rankings |
| Educational Competitions | Competition state queries | `season.*` (scheduling events) | `competition.*` (result events) | Seasons provides timing | EC owns competition logic |
| Reading Rooms | Room participation queries | `season.*` (campaign events) | `room.*` (participation events) | Seasons proposes topics | RR owns room mechanics |
| Books/Articles/Podcasts | Content queries | `season.*` (theme events) | `content.*` (completion events) | Seasons curates themes | Content modules own content |
| AI System | Recommendation queries | `season.*` (theme/phase events) | `ai.*` (recommendation events) | Seasons provides context | AI owns all AI logic |
| Notifications | Delivery service | `season.*` (all notification events) | None | Seasons triggers | Notifications owns delivery |

### 51.2 Module Ownership Matrix

| Owner Module | Consumed By Seasons | Published Events | Consumed Events | Scheduling Responsibility | Business Logic Ownership | Season Dependency |
|---|---|---|---|---|---|---|
| Knowledge Forest | Score, progress, Knowledge Score data | `forest.node_progress_updated`, `knowledge_forest.ledger` | `season.activated`, `season.phase_changed` | Knowledge Forest | Full ownership of scoring | Consumes season timing |
| Achievements | Achievement unlock state | `achievement.unlocked` | `season.participation_threshold_reached`, `season.completed` | Achievements | Full ownership of criteria | Consumes season events |
| Leaderboards | Ranking data | `leaderboard.rankings_updated` | `season.leaderboard_published`, `season.leaderboard_archived` | Leaderboards | Full ownership of rankings | Visibility controlled by Seasons |
| Educational Competitions | Competition results, state | `competition.results_finalized`, `competition.state_changed` | `season.training_week_started`, `season.championship_week_started` | Educational Competitions | Full ownership of competition logic | Availability controlled by Seasons |
| Reading Rooms | Participation data | `room.session_participation_recorded` | `season.reading_campaign_defined` | Reading Rooms | Full ownership of room mechanics | Consumes season campaigns |
| Books | Reading completion | `content.chapter_read`, `content.book_published` | `season.theme_defined` | Books | Full ownership of content | Consumes season themes |
| Articles | Reading completion | `content.article_read` (proposed), `article.published` | `season.theme_defined` | Articles | Full ownership of content | Consumes season themes |
| Podcasts | Listening completion | `podcast.episode_completed` (proposed) | `season.theme_defined` | Podcasts | Full ownership of content | Consumes season themes |
| AI System | Recommendations, insights | `ai.seasonal_recommendations_ready` | `season.theme_defined`, `season.phase_changed` | AI System | Full ownership of AI logic | Consumes season context |
| Notifications | Delivery | None (consumer only) | All `season.*` notification events | Notifications | Full ownership of delivery | Consumes season triggers |

### 51.3 Failure Isolation

Each cross-module contract includes failure isolation:

| Failure Scenario | Behavior |
|---|---|
| Knowledge Forest unavailable | Seasons continues; score data missing from reports |
| Achievements unavailable | Seasons continues; achievement triggers queued |
| Leaderboards unavailable | Seasons continues; rankings hidden until restored |
| Educational Competitions unavailable | Seasons continues; competitions skipped in calendar |
| Reading Rooms unavailable | Seasons continues; room participation not tracked |
| Content modules unavailable | Seasons continues; content events queued |
| AI System unavailable | Seasons continues; recommendations not generated |
| Notifications unavailable | Seasons continues; events queued in Outbox |

### 51.4 Versioning Strategy

Cross-module contracts are versioned via the event schema:

- Event payloads include a schema version field.
- Consumers validate schema version before processing.
- Major version changes require coordinated deployment.
- Minor version changes are backward compatible.

---

## 52. ADR Candidates

### 52.1 Architectural Decision Records

| ID | Topic | Status | Description |
|---|---|---|---|
| ADR-SEASON-001 | Season Length | Candidate | Duration of a standard season (suggested: 8–12 weeks) |
| ADR-SEASON-002 | Dynamic Season Duration | Candidate | Whether seasons can have variable lengths |
| ADR-SEASON-003 | Season Theme Policy | Candidate | How themes are selected, approved, and evolved |
| ADR-SEASON-004 | Freeze Token Capacity | Candidate | Maximum tokens per learner per season |
| ADR-SEASON-005 | Season Reward Strategy | Candidate | Types of rewards, distribution mechanism |
| ADR-SEASON-006 | Historical Preservation Policy | Candidate | Archive retention, compression, cold storage |
| ADR-SEASON-007 | Competition Calendar Policy | Candidate | How competition phases map to season calendar |
| ADR-SEASON-008 | Season Manifest Versioning | Candidate | Versioning strategy for manifest changes |
| ADR-SEASON-009 | Learning Continuity Recovery | Candidate | Grace period durations, recovery mechanics |
| ADR-SEASON-010 | Season Merge Policy | Candidate | Whether incomplete/aborted seasons can be merged |
| ADR-SEASON-011 | Schema Design | Candidate | Database schema for seasons, continuity, tokens |
| ADR-SEASON-012 | Event Schema Versioning | Candidate | Versioning strategy for season events |
| ADR-SEASON-013 | Leaderboard Visibility Timing | Candidate | When rankings are visible vs. hidden |
| ADR-SEASON-014 | Freeze Token Granting Model | Candidate | Automatic vs. manual vs. earned tokens |

---

## 53. Open Questions

### 53.1 Unresolved Architectural Questions

| ID | Question | Context | Recommended Path |
|---|---|---|---|
| OQ-SEASON-001 | What is the standard Season length? | Affects calendar design, continuity mechanics | ADR-SEASON-001; stakeholder input |
| OQ-SEASON-002 | How many Freeze Tokens per learner per season? | Affects continuity difficulty, learner knowledge growth | ADR-SEASON-004; product research |
| OQ-SEASON-003 | What is the Freeze Token freeze duration? | Affects continuity preservation strength | ADR-SEASON-004; product research |
| OQ-SEASON-004 | What activities count as "verified educational activities"? | Affects continuity inclusivity | Cross-module alignment; product input |
| OQ-SEASON-005 | Should there be a daily activity diversity requirement? | Affects continuity advancement rules | ADR-SEASON-009; product research |
| OQ-SEASON-006 | What are the grace period durations? | Affects continuity strictness | ADR-SEASON-009; product input |
| OQ-SEASON-007 | How are Season Themes selected? | Affects theme governance | ADR-SEASON-003; content team input |
| OQ-SEASON-008 | What schema tables are needed? | Requires DBA spec revision | ADR-SEASON-011; DBA collaboration |
| OQ-SEASON-009 | Should leaderboards be visible during Learning Phase? | Affects competitive dynamics | ADR-SEASON-013; product input |
| OQ-SEASON-010 | Can a learner participate in multiple seasons simultaneously? | Affects season overlap policy | Product decision |
| OQ-SEASON-011 | What is the reward distribution mechanism? | Affects reward implementation | ADR-SEASON-005; product input |
| OQ-SEASON-012 | How are `content.article_read` and `podcast.episode_completed` events defined? | These events do not exist in the authoritative catalog | PR to `NIBLAN-BE-ARCH-001` Section 38.2 |
| OQ-SEASON-013 | What is the `reading_rooms.*` event for session participation? | Reading Rooms event catalog incomplete | `NIBLAN-RR-001` Section 28.1 |
| OQ-SEASON-014 | Should manual continuity credits be allowed? | Affects continuity integrity | Governance decision |
| OQ-SEASON-015 | What is the archive compression/cold storage trigger? | Affects long-term storage costs | ADR-SEASON-006; SRE input |

---

## 54. Architecture Compliance Matrix

| Requirement | Owner | Verification Method | Dependent Modules | Risk Level |
|---|---|---|---|---|
| Temporal exclusivity — no module defines independent educational cycles | Seasons | Architecture review; code review | All modules | Critical |
| Learning Continuity advances only through verified activities | Seasons | Event-driven verification; audit | Books, Articles, Podcasts, RR, EC, AI | Critical |
| Freeze Tokens preserve but never create progress | Seasons | Domain logic validation; audit | None (internal) | Critical |
| Season Manifest immutable after Active | Seasons | State machine enforcement | None (internal) | Critical |
| Seasons never calculates Knowledge Score | Seasons | Module boundary review | Knowledge Forest | Critical |
| Seasons never owns competition logic | Seasons | Module boundary review | Educational Competitions | Critical |
| Seasons never calculates leaderboard rankings | Seasons | Module boundary review | Leaderboards | Critical |
| Seasons never owns achievement criteria | Seasons | Module boundary review | Achievements | Critical |
| All cross-module coordination via Outbox events | Seasons | Event catalog review; code review | All coordinated modules | High |
| Historical records are immutable | Seasons | Archive design review; audit | None (internal) | High |
| Administrative actions are auditable | Seasons | Audit log review | Authentication | High |
| Freeze Token fraud prevention | Seasons | Security review | Authentication | High |
| Season calendar phase sequencing | Seasons | Scheduler testing | All coordinated modules | High |
| Public profile integration | Seasons | Integration testing | Profiles | Medium |
| Analytics accuracy | Seasons | Data validation | Knowledge Forest, Content | Medium |
| Archive scalability | Seasons | Performance testing | Database | Medium |
| Emergency operations | Seasons | Operational runbook | Notifications | Medium |
| Theme application | Seasons | Integration testing | AI System, Content | Low |
| Notification timing | Seasons | Event timing validation | Notifications | Low |

---

## 55. Review Checklist

### 55.1 Completeness

- [x] All requested chapters are present (Vision through Appendix).
- [x] Season Lifecycle is fully defined with all seven states.
- [x] Season Calendar defines all six phases.
- [x] Learning Continuity is fully specified.
- [x] Freeze Token lifecycle is fully specified.
- [x] Season Manifest attributes are defined.
- [x] Cross-module contracts are specified for all nine integrated modules.
- [x] Event Catalog contains all required events.

### 55.2 Consistency

- [x] All terminology matches previous approved documents.
- [x] No Knowledge Score terminology is used outside of table references.
- [x] No Game terminology is used.
- [x] Learning Continuity is never described as Login Streak.
- [x] Knowledge Score ownership remains with Knowledge Forest.
- [x] RBAC roles match `NIBLAN-AUTH-001`.
- [x] Event naming follows platform conventions.

### 55.3 Ownership

- [x] No duplicated ownership exists.
- [x] No module violates Knowledge Forest ownership.
- [x] No module violates Competition ownership.
- [x] No module violates Achievement ownership.
- [x] No module violates Leaderboard ownership.
- [x] No module violates AI ownership.

### 55.4 Module Isolation

- [x] No architectural cycles are introduced.
- [x] No conflicting terminology exists.
- [x] All cross references are valid.
- [x] Outbox Pattern is used for all cross-module communication.

### 55.5 Cross References

- [x] References to `NIBLAN-PROMPT-MASTER-001` (governing).
- [x] References to `NIBLAN-SAD-001` (Tier 2, Frozen).
- [x] References to `NIBLAN-DBA-SPEC-001` (Tier 3, Approved).
- [x] References to `NIBLAN-BE-ARCH-001` (Tier 4, Draft).
- [x] References to `NIBLAN-FE-ARCH-001` (Tier 5, Approved).
- [x] References to `NIBLAN-AUTH-001` (Authentication).
- [x] References to `NIBLAN-BOOKS-001` (Books).
- [x] References to `NIBLAN-ARTICLES-001` (Articles).
- [x] References to `NIBLAN-RR-001` (Reading Rooms).
- [x] References to `NIBLAN-AI-001` (AI System).
- [x] References to `NIBLAN-ACH-001` (Achievements).
- [x] References to `NIBLAN-LEAD-001` (Leaderboards).
- [x] References to `NIBLAN-EC-001` (Educational Competitions).
- [x] References to `NIBLAN-KF-001` (Knowledge Forest).

### 55.6 Diagrams

- [x] Context Diagram (Section 10.4).
- [x] Module Dependency Diagram (Section 13.3).
- [x] Season Lifecycle State Machine (Section 18.2).
- [x] Season States detailed (Section 19).
- [x] Learning Continuity Lifecycle (Section 25.1).
- [x] Freeze Token Lifecycle (Section 28.1).
- [x] Season Manifest Structure (Section 22).
- [x] Educational Calendar (Section 20.5).
- [x] Competition Schedule (Section 37.2).
- [x] Cross Module Integration (Section 51.1).
- [x] Event Flow (Section 50.2).
- [x] Public Profile Integration (Section 32.2).

### 55.7 Security

- [x] Authorization model defined (Section 44).
- [x] Administrative permissions specified (Section 44.2).
- [x] Audit logs defined (Section 44.3).
- [x] Sensitive operations identified (Section 44.4).
- [x] Season integrity protections defined (Section 44.5).
- [x] Historical integrity protections defined (Section 44.6).

### 55.8 Performance

- [x] Performance targets specified (Section 46).
- [x] Caching strategy defined (Section 46.3).
- [x] Scalability dimensions addressed (Section 47).

### 55.9 Scalability

- [x] Archive growth addressed (Section 47.2).
- [x] Scheduler scaling addressed (Section 47.3).
- [x] Failure recovery addressed (implicit in failure isolation).

### 55.10 Future Compatibility

- [x] ADR Candidates identified (Section 52).
- [x] Open Questions logged (Section 53).
- [x] Future Extension titles marked (Section 31.3).
- [x] Placeholder items identified throughout.

---

## 56. Definition of Done

This document MUST NOT be considered complete until:

- [x] **All ownership is defined.** Every architectural capability has a designated owner module. No capability has ambiguous or duplicated ownership.
- [x] **All integrations are documented.** Cross-module contracts are specified for Knowledge Forest, Achievements, Leaderboards, Educational Competitions, Reading Rooms, Books, Articles, Podcasts, AI System, and Notifications.
- [x] **All Mermaid diagrams are generated.** Context diagrams, state machines, lifecycle diagrams, integration diagrams, and event flow diagrams are complete.
- [x] **All architectural conflicts are documented.** AC-SEASON-01 through AC-SEASON-03 are identified and dispositioned.
- [x] **All cross references are validated.** Every reference to an existing document points to a verified section or capability.
- [x] **All ADR candidates are identified.** Fourteen ADR candidates are cataloged in Section 52.
- [x] **All open questions are logged.** Fifteen open questions are documented in Section 53.
- [x] **No Knowledge Score terminology exists outside of references.** Knowledge Score and Knowledge Score are correctly distinguished.
- [x] **No Game terminology exists.** Educational Competition terminology is used throughout.
- [x] **Learning Continuity is never described as Login Streak.** The distinction is maintained throughout.
- [x] **Temporal ownership is exclusive.** No other module is permitted to define educational time cycles.
- [x] **Compliance matrix is complete.** Every requirement has an owner, verification method, and risk level.
- [x] **Review checklist is complete.** All items are verified.
- [x] **Architecture principles are defined.** Ten core principles and five decision principles are specified.
- [x] **Event catalog is complete.** All required events are defined with trigger, producer, consumer, and purpose.

---

## 57. Appendix

### 57.1 Glossary

| Term | Definition |
|---|---|
| **Season** | A bounded educational cycle with a defined lifecycle, calendar, and set of coordinated activities |
| **Season Manifest** | The immutable educational identity of a Season, containing theme, objectives, calendar, and rewards |
| **Educational Calendar** | The phased schedule of educational activities within an Active Season |
| **Learning Continuity** | Verified educational engagement tracked across a Season; never a login streak |
| **Freeze Token** | A mechanism that preserves Learning Continuity during approved inactivity |
| **Season Reward** | Recognition granted for season participation or accomplishment |
| **Season Title** | A permanent historical educational honor granted for season achievement |
| **Season Archive** | The immutable historical record of a completed Season |
| **Temporal Ownership** | The exclusive right of the Seasons module to define time-dependent educational processes |
| **Training Week** | A calendar phase for practice competition without permanent consequences |
| **Championship Week** | The official educational tournament phase of a Season |
| **Season Theme** | An educational focus area that influences recommendations and campaigns |
| **Educational Mission** | The stated educational purpose of a Season |
| **Season Completion Report** | The educational summary of a completed Season |

### 57.2 Abbreviations

| Abbreviation | Expansion |
|---|---|
| ADR | Architecture Decision Record |
| DBA | Database Architecture |
| EC | Educational Competitions |
| KF | Knowledge Forest |
| KPI | Key Performance Indicator |
| OTel | OpenTelemetry |
| RBAC | Role-Based Access Control |
| RR | Reading Rooms |
| SAD | System Architecture Document |
| SSE | Server-Sent Events |
| TTL | Time To Live |
| UTC | Coordinated Universal Time |

### 57.3 Referenced Documents

| Document ID | Title | Version | Tier |
|---|---|---|---|
| `NIBLAN-PROMPT-MASTER-001` | Master Documentation Prompt | v1.1.0 | Governing |
| `NIBLAN-SAD-001` | System Architecture | v1.0.0 | Tier 2 (Frozen) |
| `NIBLAN-DBA-SPEC-001` | Database Architecture | v1.0.0 | Tier 3 (Approved) |
| `NIBLAN-BE-ARCH-001` | Backend Architecture | v1.1.0 | Tier 4 (Draft) |
| `NIBLAN-FE-ARCH-001` | Frontend Architecture | v1.0.0 | Tier 5 (Approved) |
| `NIBLAN-AUTH-001` | Authentication & Identity Architecture | v0.1.0 | Tier 6 (Draft) |
| `NIBLAN-BOOKS-001` | Books Module Architecture | v0.1.0 | Tier 6 (Draft) |
| `NIBLAN-ARTICLES-001` | Articles Module Architecture | v0.1.0 | Tier 6 (Draft) |
| `NIBLAN-RR-001` | Reading Rooms Module Architecture | v0.2.0 | Tier 6 (Draft) |
| `NIBLAN-AI-001` | AI System Architecture | v0.1.0 | Tier 6 (Draft) |
| `NIBLAN-ACH-001` | Achievements Module Architecture | v0.1.0 | Tier 6 (Draft) |
| `NIBLAN-LEAD-001` | Leaderboards Module Architecture | v0.1.0 | Tier 6 (Draft) |
| `NIBLAN-EC-001` | Educational Competitions Module Architecture | v0.1.0 | Tier 6 (Draft) |
| `NIBLAN-KF-001` | Knowledge Forest Module Architecture | v0.1.0 | Tier 6 (Draft) |

### 57.4 Related Modules

| Module | Relationship | Cross-Reference |
|---|---|---|
| Knowledge Forest | Consumes score/progress; publishes theme context | Section 34 |
| Achievements | Triggers seasonal achievements; consumes unlock events | Section 35 |
| Leaderboards | Controls visibility timing; consumes ranking data | Section 36 |
| Educational Competitions | Schedules availability; consumes results | Section 37 |
| Reading Rooms | Proposes seasonal topics; consumes participation | Section 38 |
| Books | Curates themed reading lists; consumes completion events | Section 39 |
| Articles | Curates themed article collections; consumes completion events | Section 39 |
| Podcasts | Curates themed episode lists; consumes completion events | Section 39 |
| AI System | Provides theme context; consumes recommendations | Section 40 |
| Notifications | Publishes all notification triggers | Section 41 |
| Authentication | RBAC authorization for all operations | Section 44 |

### 57.5 Architecture Notes

1. **Schema Independence:** This document defines architecture only. No database schema is asserted as approved. A subsequent revision to `NIBLAN-DBA-SPEC-001` is required to define concrete tables, columns, and constraints.

2. **Event Completeness:** Some events referenced in this document (e.g., `content.article_read`, `podcast.episode_completed`) do not yet exist in the authoritative Event Catalog (`NIBLAN-BE-ARCH-001` Section 38.2). These are marked as Proposed and require catalog registration.

3. **Reading Rooms Events:** The Reading Rooms module's event catalog is incomplete per `NIBLAN-RR-001`. Season integration depends on event catalog completion.

4. **No Implementation Code:** This document contains no application code, pseudo-code, or implementation algorithms per the Master Prompt Section 38 documentation rules.

5. **Technology Neutrality:** Where specific technologies are not established in approved documents, this document uses `[PLACEHOLDER]` or defines requirements without technology selection.

### 57.6 Future Extensions

| Extension | Description | Trigger Condition | Status |
|---|---|---|---|
| Multi-season overlap | Allow learners in multiple seasons simultaneously | Product requirement | Not approved |
| Season guilds/teams | Team-based season participation | Product requirement | Not approved |
| Inter-season continuity | Carry continuity between seasons | Product requirement | Not approved |
| Season marketplace | Exchange season rewards | Product requirement | Not approved |
| Dynamic theme generation | AI-generated season themes | AI capability maturity | Not approved |
| Cross-platform seasons | Seasons spanning multiple platforms | Platform expansion | Not approved |
| Season NFTs | Blockchain-based season credentials | Product requirement | Not approved |

### 57.7 Document History

| Version | Date | Author | Summary |
|---|---|---|---|
| 0.1.0 | 2026-07-03 | Staff Backend Engineer (Seasons Module) | Initial draft. Complete Seasons Architecture Specification. |

---

> **End of Document**
>
> This document is the single source of truth for all season-based educational orchestration across the NIBLAN platform.
>
> Document Code: `NIBLAN-SEASON-001`
> Version: `0.1.0`
> Status: `Draft`
> Last Updated: `2026-07-03`
