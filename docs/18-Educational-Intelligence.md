```markdown
# NIBLAN Educational Intelligence & Insights Architecture

**Document Type:** Enterprise Architecture Specification  
**Status:** Draft  
**Lifecycle State:** Draft (Master Prompt Section 52.1)  
**Classification:** Internal — Engineering Confidential

---

## 1. Document Control

| Field | Value |
|---|---|
| Document Title | NIBLAN Educational Intelligence & Insights Architecture |
| Document Code | NIBLAN-INTELLIGENCE-001 |
| Version | 0.1.0 |
| Owner | Staff Data / Analytics Architect (Educational Intelligence Module) |
| Audience | Backend Engineering, Data Engineering, Frontend Engineering, AI Systems Engineering, Product, Institutional Partners, QA, DevOps/SRE |
| Related Documents | `NIBLAN-PROMPT-MASTER-001` v1.1.0, `NIBLAN-SAD-001` v1.0.0 (Frozen), `NIBLAN-DBA-SPEC-001` v1.0.0 (Approved), `NIBLAN-BE-ARCH-001` v1.1.0, `NIBLAN-FE-ARCH-001` v1.0.0, `NIBLAN-AUTH-001` v0.1.0, `NIBLAN-BOOKS-001` v0.1.0, `NIBLAN-ARTICLES-001` v0.1.0, `NIBLAN-RR-001` v0.2.0, `NIBLAN-AI-001` v0.1.0, `NIBLAN-POD-001` v0.1.0, `NIBLAN-KF-001` v0.1.0, `NIBLAN-ACH-001` v0.1.0, `NIBLAN-LDB-001` v0.1.0, `NIBLAN-COMP-001` v0.1.0, `NIBLAN-SEASON-001` v0.1.0, `NIBLAN-SEARCH-001` v1.0.0 |
| Storage Location | `docs/18-Educational-Intelligence.md` |
| Review Cycle | Quarterly, or on any breaking change to the Intelligence Model, Metric Definitions, or Reporting Architecture |

### Document Ownership Block

| Field | Value |
|---|---|
| Document Owner | Staff Data / Analytics Architect (Educational Intelligence Module) |
| Technical Reviewer(s) | Principal Software Architect, Staff Data Engineer, Staff Backend Engineering Lead, Staff Frontend Engineer, AI Systems Engineer |
| Architecture Reviewer | Principal Software Architect |
| Final Approver | Principal Software Architect |
| Current Status (Lifecycle State) | Draft |
| Current Version | 0.1.0 |
| Last Review Date | 2026-07-05 |
| Next Scheduled Review | Upon Approval Matrix sign-off, or once `ADR-CANDIDATE-INTEL-01` is resolved, whichever is sooner |

---

## 2. Revision History

### Educational Intelligence Metrics Definitions (H-014)

### Creator Analytics Privacy Policy (M-015)

**Data Collected:**
- **Aggregate only:** Creator Analytics shows aggregated data. No individual user's personal data is visible to creators.
- **Anonymized:** All user identifiers are hashed and salted before aggregation.
- **Retention:** Raw analytics events are retained for 90 days, then aggregated and deleted. Aggregated data is retained for 2 years.

**What Creators Can See:**
| Data | Visibility | Aggregation Level |
|---|---|---|
| Total views | Yes | Raw count |
| Unique viewers | Yes | Count (hashed IDs) |
| Watch time | Yes | Average, median, percentiles |
| Completion rate | Yes | Average, by segment |
| Geographic distribution | Yes | Country-level only |
| Device types | Yes | Percentage by category |
| Age/gender | No | — |
| Individual user profiles | No | — |
| Email addresses | No | — |

**Privacy Compliance:**
- GDPR: Users may opt out of analytics collection in their privacy settings. Opt-out users are excluded from all creator analytics.
- CCPA: California users' data is not included in analytics exports.
- Data Processing Agreement: Creators with access to analytics must acknowledge the DPA.

[ASSUMPTION - CONFIRM WITH PRODUCT]: Age/gender collection requires explicit consent and is not part of V1.


### Creator Analytics vs Educational Intelligence (H-017)

**Relationship:** Creator Analytics is a **consumer** of Educational Intelligence.

| Layer | Owner | Data Source | Scope |
|---|---|---|---|
| Educational Intelligence (EI) | `internal/modules/ei/` | `ei.*` schema, `knowledge_forest.*`, `books.*`, `articles.*` | Platform-wide analytics, aggregated across all users |
| Creator Analytics | `internal/modules/creator_analytics/` | Reads from EI API + `content_creation.*` | Per-creator analytics, revenue, follower growth |

**Data Flow:**
```
EI Pipeline (batch)
  -> ei.metrics (aggregated per account)
  -> EI Public API
    -> Creator Analytics Service
      -> Publisher Dashboard
```

**Non-Overlapping Scopes:**
- EI computes platform-wide metrics (e.g., average completion rate across all users).
- Creator Analytics computes creator-relative metrics (e.g., "your completion rate is 15% above average").
- EI owns the calculation logic and data model.
- Creator Analytics owns the presentation, filtering, and export logic for the Publisher Dashboard.

**API Contract:**
- `GET /api/v1/ei/metrics?account_id={id}&metric_types={types}&period={period}` — EI API
- `GET /api/v1/creator/analytics?creator_id={id}&dashboard={overview|content|revenue|audience}` — Creator Analytics API (consumes EI + adds creator-specific joins)

**No Direct Table Access:** Creator Analytics MUST NOT query `ei.*` tables directly. It consumes EI through the public API to preserve module boundaries.


| Metric Name | Formula | Data Sources | Update Frequency | Unit |
|---|---|---|---|---|
| **Knowledge Growth** | `(current_total_ks - prior_period_total_ks) / prior_period_total_ks` | `knowledge_forest.account_totals` | Daily | Percentage |
| **Reading Diversity** | `COUNT(DISTINCT category_id) / COUNT(DISTINCT all_categories)` | `books.book_categories`, `articles.article_categories` | Weekly | Ratio (0.0–1.0) |
| **Learning Consistency** | `active_days / total_days_in_period` | `books.reading_history`, `articles.reading_history` | Weekly | Ratio (0.0–1.0) |
| **Engagement Depth** | `SUM(duration_seconds) / COUNT(sessions)` | `books.reading_history`, `ai.ai_sessions` | Daily | Seconds per session |
| **Completion Rate** | `completed_items / started_items` | `books.reading_progress`, `articles.reading_progress` | Daily | Ratio (0.0–1.0) |
| **Retention Rate** | `accounts_active_in_period_N / accounts_active_in_period_N-1` | `auth.accounts`, `books.reading_history` | Monthly | Percentage |
| **Knowledge Velocity** | `SUM(ks_earned) / hours_spent_learning` | `knowledge_forest.ledger`, `books.reading_history` | Weekly | KS per hour |
| **Mastery Breadth** | `COUNT(DISTINCT subject_area) WHERE avg_score > 0.8` | `knowledge_forest.ledger` (by category), `ei.metrics` | Monthly | Count |
| **Learning Streak** | `MAX(consecutive_active_days)` | `books.reading_history` | Daily | Days |
| **Peer Comparison** | `user_percentile = (users_below_user / total_users) * 100` | `knowledge_forest.account_totals` | Weekly | Percentile |

**Data Quality Rules:**
- Sessions < 10 seconds are excluded from Engagement Depth and Learning Consistency.
- Knowledge Growth is capped at 100% to prevent division-by-zero for new accounts.
- Peer Comparison uses only accounts with >7 days of activity.

[ASSUMPTION - CONFIRM WITH PRODUCT]: Active day is defined as any day with >=1 reading session >=5 minutes.


### Educational Intelligence Schema (H-003)

The following tables are added to `NIBLAN-DBA-SPEC-001` under a new `ei.*` schema (Educational Intelligence).

#### `ei.metrics`

| Column | Type | Null | Description |
|---|---|---|---|
| `id` | UUID | No | Primary key (UUIDv7) |
| `account_id` | UUID | No | FK → `auth.accounts.id` |
| `metric_type` | `ei_metric_type` | No | Enum: `knowledge_growth`, `reading_diversity`, `learning_consistency`, `engagement_depth`, `completion_rate` |
| `value` | `decimal(10,4)` | No | Calculated metric value |
| `unit` | `varchar(32)` | No | Unit of measurement (e.g., `points`, `books`, `hours`, `ratio`) |
| `period_start` | `timestamptz` | No | Start of the measurement period |
| `period_end` | `timestamptz` | No | End of the measurement period |
| `data_source` | `varchar(128)` | No | Source table or event (e.g., `books.reading_progress`, `forest.ledger`) |
| `created_at` | `timestamptz` | No | Auto |
| `updated_at` | `timestamptz` | No | Auto |

**Indexes:** `idx_metrics_account_type_period` on `(account_id, metric_type, period_end DESC)`

#### `ei.kpis`

| Column | Type | Null | Description |
|---|---|---|---|
| `id` | UUID | No | Primary key |
| `kpi_type` | `ei_kpi_type` | No | Enum: `weekly_active_learners`, `monthly_knowledge_growth`, `average_completion_rate`, `retention_rate` |
| `value` | `decimal(10,4)` | No | Aggregated KPI value |
| `dimension` | `varchar(64)` | Yes | Optional dimension (e.g., `category='science'`, `country='EG'`) |
| `period_start` | `timestamptz` | No | |
| `period_end` | `timestamptz` | No | |
| `created_at` | `timestamptz` | No | |
| `updated_at` | `timestamptz` | No | |

#### `ei.insights`

| Column | Type | Null | Description |
|---|---|---|---|
| `id` | UUID | No | Primary key |
| `account_id` | UUID | No | FK → `auth.accounts.id` |
| `insight_type` | `ei_insight_type` | No | Enum: `strength_area`, `growth_opportunity`, `learning_pattern`, `recommendation` |
| `title` | `varchar(256)` | No | Human-readable insight title |
| `description` | `text` | No | Detailed insight text |
| `confidence` | `decimal(3,2)` | No | 0.00–1.00 |
| `supporting_metrics` | `jsonb` | Yes | JSON array of `{metric_type, value, period}` |
| `generated_at` | `timestamptz` | No | |
| `dismissed_at` | `timestamptz` | Yes | |
| `created_at` | `timestamptz` | No | |

#### `ei.reflections`

| Column | Type | Null | Description |
|---|---|---|---|
| `id` | UUID | No | Primary key |
| `account_id` | UUID | No | FK → `auth.accounts.id` |
| `period_start` | `timestamptz` | No | |
| `period_end` | `timestamptz` | No | |
| `reflection_text` | `text` | Yes | User-written reflection |
| `ai_summary` | `text` | Yes | AI-generated summary of the period |
| `prompts` | `jsonb` | Yes | Prompts shown to the user |
| `created_at` | `timestamptz` | No | |
| `updated_at` | `timestamptz` | No | |

#### `ei.historical_snapshots`

| Column | Type | Null | Description |
|---|---|---|---|
| `id` | UUID | No | Primary key |
| `snapshot_type` | `ei_snapshot_type` | No | Enum: `daily`, `weekly`, `monthly` |
| `snapshot_date` | `date` | No | |
| `account_id` | UUID | Yes | NULL for platform-wide snapshots |
| `data` | `jsonb` | No | Full snapshot of all metrics/KPIs for the period |
| `created_at` | `timestamptz` | No | |

**Indexes:** `idx_snapshots_type_date_account` on `(snapshot_type, snapshot_date, account_id)`

> **Schema Ownership:** The `ei.*` schema is owned by the Educational Intelligence module (`18-Educational-Intelligence.md`). All other modules (including Creator Analytics) read from `ei.*` via the public API; they do not write directly.


| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 0.1.0 | 2026-07-05 | Staff Data / Analytics Architect (Educational Intelligence Module) | Initial draft. Generated under `NIBLAN-PROMPT-MASTER-001` v1.1.0, defining the architecture for Educational Intelligence & Insights. |

---

## 3. Approval Matrix

| Role | Approval Scope | Status |
|---|---|---|
| Staff Data / Analytics Architect — Document Owner | Full document | Pending |
| Principal Software Architect | Architectural coherence, Module Boundaries, Read-Only Analytics Principle | Pending |
| Chief Database Architect | Conceptual Read Models & Snapshot Architecture (Sections 32, 38) | Pending |
| Staff Backend Engineering Lead | Integration Contracts, Events, Performance (Sections 48, 57, 62) | Pending |
| Staff Frontend Engineer | Dashboard Integration, Profile Integration (Sections 39, 40) | Pending |
| Staff AI Systems Engineer | AI-Assisted Educational Insights (Section 43) | Pending |
| Head of Security | Security, Privacy, Compliance, Anonymization (Sections 67, 68) | Pending |
| Head of Product | Educational Philosophy, KPIs, Learner Knowledge Growth (Sections 6, 7, 24) | Pending |
| Institutional Partners Representative | Institutional Analytics, Reporting (Section 52) | Pending |
| Enterprise Documentation Director | Structure, formatting, cross-document consistency | Pending |

> **Status:** This document is `Draft`, version `0.1.0`. It has not passed the Definition of Done (Section 78) in full — see Section 76 for outstanding items. It must not be implemented against without further review per Master Prompt Section 19.

---

## 4. Table of Contents

5. Vision
6. Purpose
7. Scope
8. Out of Scope
9. Business Context
10. Document Generation Notes
11. Core Philosophy
12. Educational Intelligence Philosophy
13. Architecture Principles
14. Module Responsibilities
15. Bounded Context
16. Domain Model
17. Aggregate Roots
18. Domain Services
19. General Requirements
20. Educational Intelligence Lifecycle
21. Educational Metrics
22. Reading Analytics
23. Podcast Analytics
24. Knowledge Growth Analytics
25. Learning Continuity
26. Learning Reflections
27. Trend Analysis
28. Educational KPIs
29. Dashboards
30. Historical Analytics
31. Aggregated Metrics
32. Personal Learning Timeline
33. Learning Health
34. Learning Pattern Analysis
35. Knowledge Gap Analysis
36. Educational Recommendation Inputs
37. Institutional Analytics
38. Benchmarking
39. Predictive Insights
40. Reporting
41. Reports & Exports
42. Explainability
43. AI-Assisted Educational Insights
44. Educational Wellbeing
45. Books Integration
46. Articles Integration
47. Podcasts Integration
48. Reading Rooms Integration
49. Knowledge Forest Integration
50. Search Integration
51. Seasons Integration
52. Achievements Integration
53. Leaderboards Integration
54. Educational Competitions Integration
55. Educational Insights
56. Event Catalog
57. Security
58. Privacy
59. Observability
60. Administration
61. Educational Intelligence Governance
62. Architectural Constraints
63. Business Rule Ownership
64. Cross-Module Contracts
65. Failure Recovery
66. Data Consistency
67. Scalability
68. Observability Requirements
69. Architecture Compliance Matrix
70. ADR Candidates
71. Open Questions
72. Review Checklist
73. Definition of Done
74. Appendix

---

## 5. Vision

NIBLAN transforms raw educational activity into meaningful personal and institutional insight. Educational Intelligence is the platform's mirror: it shows learners not just what they have done, but what they are learning, how they are growing, and where their educational journey is heading. It exists to make learning legible, reflective, and sustainable — never to gamify, rank, or manipulate.

## 6. Purpose

This document is the authoritative Tier 6 Module Architecture Specification for the Educational Intelligence module. It defines the architecture responsible for transforming platform activity — reading, listening, participating, competing, and learning — into educational insights, metrics, dashboards, and reports. It is grounded exclusively in facts already approved across all prior source documents, and — per Section 10 — in a forward-reference to a not-yet-written Educational Intelligence Read Model (schema) that this document explicitly declines to define fully until a subsequent `NIBLAN-DBA-SPEC-001` revision.

## 7. Scope

This document covers: the Educational Intelligence module's responsibilities, domain model, metric definitions, analytics pipelines, dashboards, reporting, integrations with all content and engagement modules, security, privacy, and governance. It defines the architecture for:
- Educational Metrics and KPIs.
- Learning Reflections and Insights.
- Historical Analytics and Timelines.
- Institutional Analytics and Reporting.
- AI-Assisted Educational Insights (advisory only).

## 8. Out of Scope

Per the Document Request's explicit instructions and the Architectural Constraints, this document does not define:
- The Educational Intelligence Read Model schema — requires a subsequent `NIBLAN-DBA-SPEC-001` revision.
- Knowledge Score calculation or modification (owned exclusively by `NIBLAN-KF-001`).
- Achievement criteria, unlocking, or badges (owned by `NIBLAN-ACH-001`).
- Leaderboard ranking algorithms (owned by `NIBLAN-LDB-001`).
- Educational Competition matchmaking, questions, or winners (owned by `NIBLAN-COMP-001`).
- Season scheduling or rewards (owned by `NIBLAN-SEASON-001`).
- Search ranking or indexing (owned by `NIBLAN-SEARCH-001`).
- AI model selection, prompt engineering, or RAG pipeline (owned by `NIBLAN-AI-001`).
- Authentication, authorization, or identity (owned by `NIBLAN-AUTH-001`).
- Concrete API endpoint contracts (belongs to future `NIBLAN-API-SPEC-001`, Tier 7).
- Implementation code or pseudo-code.

## 9. Business Context

A platform where learners engage with diverse educational content — Books, Articles, Podcasts, Reading Rooms, Competitions, and Seasons — generates a wealth of data about educational behavior. The Educational Intelligence module exists to make that data meaningful: for the learner (to reflect and improve), for the institution (to understand and support), and for the platform (to enhance educational quality). It is a read-only, privacy-preserving layer that transforms events into insights without owning the underlying content or business logic.

---

## 10. Document Generation Notes (Project State & Architecture Conflict Detection)

This section satisfies the Project State Engine (Master Prompt Section 47) and Architecture Conflict Detection (Master Prompt Section 49), consistent with the precedent set in all prior Tier 6 documents.

**Project State Snapshot:** No formal Project State Snapshot was supplied. Logged as OQ-01 (Section 76).

### 10.1 What the Schema Actually Supports

`NIBLAN-DBA-SPEC-001` does not contain a schema for Educational Intelligence. This document therefore defines the architecture at the conceptual level, with suggested attribute sets for read models, aggregations, and reports, without asserting specific tables. The exact schema requires a subsequent revision to `NIBLAN-DBA-SPEC-001` following the approval of this architecture document.

### 10.2 Read-Only Analytics Principle

The Educational Intelligence module MUST be read-only. It MUST consume events from other modules via the Outbox Pattern, but MUST NOT write to their tables. It MUST NOT modify Knowledge Score, Achievements, Leaderboards, Competitions, or Seasons. It MUST only observe, aggregate, analyze, and report.

### 10.3 Conflict with AI System Capability Registry

`NIBLAN-AI-001` Section 16's Capability Registry does not include any AI capability for generating educational insights, learning reflections, or summarizing educational progress. This document therefore recommends a new AI capability registry entry (`ADR-CANDIDATE-INTEL-02`) for AI-assisted Educational Insights, consistent with the pattern established in previous Tier 6 documents.

---

## 11. Core Philosophy

Educational Intelligence exists to improve learning. It is governed by the following core beliefs:

- **Learners deserve to understand their own learning.** Educational Intelligence provides the mirror.
- **Educational Intelligence MUST NEVER exist to maximize engagement.** It exists to deepen understanding.
- **Educational Intelligence MUST NEVER manipulate users.** It presents truth, not persuasion.
- **Educational Intelligence MUST prioritize educational value over platform usage.** It measures learning, not clicks.
- **Educational Intelligence MUST remain transparent, privacy-preserving and explainable.** Every insight is traceable and scrutable.

## 12. Educational Intelligence Philosophy

Per the Document Request's required list, restated as architectural commitments:

| Concept | Architectural Consequence |
|---|---|
| Learning Reflection | Educational Intelligence produces summaries of what has been learned, not just what has been done. |
| Knowledge Evolution | It tracks how a learner's knowledge profile changes over time. |
| Educational Growth | It measures expansion of knowledge categories and depth of engagement. |
| Reading Diversity | It assesses variety across content types, topics, and difficulty. |
| Learning Continuity | It evaluates consistency and sustainability of educational engagement. |
| Educational Health | It monitors balance and well-being, not just productivity. |
| Knowledge Exploration | It recognizes intellectual curiosity and breadth-seeking behavior. |
| Learning Quality | It distinguishes superficial from substantive engagement. |
| Educational Progress | It provides a sense of forward movement against personal benchmarks. |
| Educational Decision Support | It informs learners and institutions about educational strategies. |

## 13. Architecture Principles

| ID | Principle | Statement |
|---|---|---|
| IP-1 | Educational First | Every metric and insight measures educational value, not platform engagement. |
| IP-2 | Privacy by Design | Aggregation and reporting preserve learner privacy. |
| IP-3 | Explainable Intelligence | Every insight is traceable to its source events. |
| IP-4 | Aggregation First | Personal data is aggregated before analysis where possible. |
| IP-5 | Read-only Analytics | Educational Intelligence reads events and writes insights; it never modifies source data. |
| IP-6 | Event-driven Intelligence | Insights are generated from event streams, not from live querying of production tables. |
| IP-7 | Historical Traceability | All insights and reports are versioned and auditable. |
| IP-8 | Transparency | Learners understand what data is used and how insights are generated. |
| IP-9 | Scalability | The analytics pipeline scales with platform activity. |
| IP-10 | Institutional Readiness | Aggregated institutional reporting respects privacy and provides educational value. |
| IP-11 | AI is Advisory Only | AI-generated insights are recommendations, never automated decisions. |

## 14. Module Responsibilities

| Responsibility | Owner | Rationale |
|---|---|---|
| Educational Metrics | Educational Intelligence | Core analytics function |
| Learning Dashboards | Educational Intelligence | Presentation of insights |
| Knowledge Growth Metrics | Educational Intelligence | Tracking knowledge evolution |
| Reading Analytics | Educational Intelligence | Reading-specific insights |
| Educational KPIs | Educational Intelligence | Platform and learner benchmarks |
| Historical Trends | Educational Intelligence | Longitudinal analysis |
| Aggregated Statistics | Educational Intelligence | Rolled-up analytics |
| Institutional Reports | Educational Intelligence | Partner and admin reporting |
| Learning Insights | Educational Intelligence | Meaningful observations from data |
| AI-assisted Educational Insights | Educational Intelligence | Advisory intelligence (AI, but not owning AI logic) |
| Educational Intelligence Views | Educational Intelligence | Read models for dashboards and reports |
| Personal Learning Timeline | Educational Intelligence | Chronological educational journal |

### 14.1 Explicit Non-Responsibilities

| Responsibility | Actual Owner | Educational Intelligence Boundary |
|---|---|---|
| Knowledge Score calculation | Knowledge Forest (`NIBLAN-KF-001`) | May consume Knowledge Forest events; never writes |
| Achievement criteria and unlocking | Achievements (`NIBLAN-ACH-001`) | May consume achievement events; never writes |
| Leaderboard ranking | Leaderboards (`NIBLAN-LDB-001`) | May consume leaderboard events; never writes |
| Competition matchmaking/winners | Educational Competitions (`NIBLAN-COMP-001`) | May consume competition events; never writes |
| Season scheduling and rewards | Seasons (`NIBLAN-SEASON-001`) | May consume season events; never writes |
| Search ranking | Search (`NIBLAN-SEARCH-001`) | May consume search events; never writes |
| Content management | Books/Articles/Podcasts | May consume content events; never writes |
| AI model execution | AI System (`NIBLAN-AI-001`) | May consume AI-assisted insights; never writes |
| Authentication and identity | Authentication (`NIBLAN-AUTH-001`) | May consume identity context; never writes |

## 15. Bounded Context

```mermaid
flowchart TD
    subgraph IntelContext["Educational Intelligence Context (this document)"]
        EM["Educational Metrics"]
        LD["Learning Dashboards"]
        KG["Knowledge Growth Analytics"]
        RA["Reading Analytics"]
        PA["Podcast Analytics"]
        LI["Learning Insights"]
        LR["Learning Reflections"]
        HA["Historical Analytics"]
        IR["Institutional Reporting"]
        TL["Personal Learning Timeline"]
        AI["AI-Assisted Insights (Advisory)"]
    end

    Books["Books Context\n(NIBLAN-BOOKS-001)"] -->|"reading events"| IntelContext
    Articles["Articles Context\n(NIBLAN-ARTICLES-001)"] -->|"reading events"| IntelContext
    Podcasts["Podcasts Context\n(NIBLAN-POD-001)"] -->|"listening events"| IntelContext
    RR["Reading Rooms Context\n(NIBLAN-RR-001)"] -->|"participation events"| IntelContext
    KF["Knowledge Forest Context\n(NIBLAN-KF-001)"] -->|"growth events"| IntelContext
    Ach["Achievements Context\n(NIBLAN-ACH-001)"] -->|"unlock events"| IntelContext
    LB["Leaderboards Context\n(NIBLAN-LDB-001)"] -->|"ranking events"| IntelContext
    Comp["Competitions Context\n(NIBLAN-COMP-001)"] -->|"competition events"| IntelContext
    Season["Seasons Context\n(NIBLAN-SEASON-001)"] -->|"season events"| IntelContext
    Search["Search Context\n(NIBLAN-SEARCH-001)"] -->|"search events"| IntelContext
    AI["AI System Context\n(NIBLAN-AI-001)"] -.->|"advisory insights"| IntelContext

    IntelContext -->|"notifications"| Notif["Notifications Context"]
```

## 16. Domain Model

### 16.1 Conceptual Entities

| Entity | Identity | Description |
|---|---|---|
| `EducationalMetric` | UUIDv7 | A quantitative measurement of educational activity (e.g., books completed, articles read). |
| `EducationalKPI` | UUIDv7 | A key performance indicator derived from metrics (e.g., Knowledge Diversity Score). |
| `LearningInsight` | UUIDv7 | A meaningful observation derived from analysis (e.g., "You've been exploring philosophy consistently"). |
| `LearningReflection` | UUIDv7 | A natural-language summary of a learner's educational journey. |
| `EducationalTrend` | UUIDv7 | A directional change in a metric over time. |
| `LearningDashboard` | UUIDv7 | A curated view of metrics, KPIs, and insights. |
| `HistoricalSnapshot` | UUIDv7 | A point-in-time record of a learner's or cohort's educational state. |
| `LearningHealth` | UUIDv7 | A conceptual indicator of educational balance and sustainability. |
| `KnowledgeGap` | UUIDv7 | An identified area of educational under-exploration. |
| `PersonalLearningTimeline` | UUIDv7 | A chronological journal of educational events and insights. |

### 16.2 Value Objects

| Value Object | Definition | Constraints |
|---|---|---|
| `MetricPeriod` | `daily`, `weekly`, `monthly`, `seasonal`, `yearly` | Configurable |
| `InsightType` | `progress`, `diversity`, `continuity`, `exploration`, `wellbeing` | Defined catalog |
| `ReportFormat` | `json`, `pdf`, `csv` | Extensible |
| `AggregationLevel` | `personal`, `cohort`, `institutional`, `platform` | Privacy-gated |

### 16.3 Domain Model Diagram

```mermaid
classDiagram
    class EducationalMetric {
        +UUID ID
        +String Name
        +String Description
        +MetricPeriod Period
        +BigDecimal Value
        +DateTime RecordedAt
        +UUID AccountID
        +Calculate()
    }

    class EducationalKPI {
        +UUID ID
        +String Name
        +String Description
        +MetricPeriod Period
        +BigDecimal Value
        +DateTime RecordedAt
        +UUID AccountID
        +Derive()
    }

    class LearningInsight {
        +UUID ID
        +InsightType Type
        +String Title
        +String Description
        +DateTime GeneratedAt
        +UUID AccountID
        +Boolean IsRecommendation
        +Generate()
    }

    class LearningReflection {
        +UUID ID
        +String Summary
        +DateTime PeriodStart
        +DateTime PeriodEnd
        +List~EducationalMetric~ Metrics
        +List~LearningInsight~ Insights
        +DateTime GeneratedAt
        +UUID AccountID
        +Generate()
    }

    class EducationalTrend {
        +UUID ID
        +String MetricName
        +List~MetricValue~ HistoricalValues
        +String Direction
        +BigDecimal RateOfChange
        +UUID AccountID
        +Calculate()
    }

    class HistoricalSnapshot {
        +UUID ID
        +UUID AccountID
        +DateTime SnapshotAt
        +Map~String, BigDecimal~ Metrics
        +Map~String, BigDecimal~ KPIs
        +Boolean IsFrozen
        +Create()
    }

    class LearningHealth {
        +UUID ID
        +UUID AccountID
        +DateTime AssessedAt
        +BigDecimal ContinuityScore
        +BigDecimal DiversityScore
        +BigDecimal BalanceScore
        +String HealthStatus
        +Assess()
    }

    class KnowledgeGap {
        +UUID ID
        +UUID AccountID
        +String Category
        +String Description
        +BigDecimal GapScore
        +DateTime IdentifiedAt
        +Boolean IsAddressed
        +Identify()
    }

    EducationalMetric --> EducationalKPI
    EducationalKPI --> LearningInsight
    LearningInsight --> LearningReflection
    EducationalTrend --> LearningInsight
    HistoricalSnapshot --> LearningReflection
    EducationalMetric --> EducationalTrend
    LearningHealth --> LearningInsight
    KnowledgeGap --> LearningInsight
```

---

## 17. Aggregate Roots

**Educational Intelligence** has a single conceptual Aggregate Root:

**`LearnerAnalytics`** — It owns the learner's educational metrics, KPIs, insights, reflections, timeline, and health. It is the root of consistency for a learner's analytical profile. It does not own the source events; it is derived from them.

**`InstitutionalAnalytics`** — It owns aggregated, anonymized metrics for institutions or cohorts. It is read-only and does not own individual learner data.

---

## 18. Domain Services

| Domain Service | Responsibility |
|---|---|
| `MetricCalculationService` | Computes educational metrics from event streams. |
| `KPIEvaluationService` | Derives KPIs from metrics. |
| `InsightGenerationService` | Transforms metrics and KPIs into meaningful insights. |
| `ReflectionGenerationService` | Generates natural-language summaries of educational journeys. |
| `TrendAnalysisService` | Identifies trends in metrics over time. |
| `HistoricalSnapshotService` | Creates point-in-time records of educational state. |
| `LearningHealthService` | Assesses educational balance and sustainability. |
| `KnowledgeGapAnalysisService` | Identifies gaps in knowledge exploration. |
| `TimelineService` | Maintains the personal learning timeline. |
| `AggregationService` | Aggregates metrics for institutional reporting. |
| `DashboardService` | Provides curated views of metrics, KPIs, and insights. |
| `ReportingService` | Generates reports in various formats. |
| `ExplainabilityService` | Provides traceability for insights. |

---

## 19. General Requirements

The Educational Intelligence module architecture is guided by these general requirements.

- **Implementation-independence:** The architecture is not tied to a specific technology.
- **No code in spec:** The document contains no code or pseudo-code.
- **No invented APIs:** APIs and endpoints are not defined in the architecture spec.
- **No redefinition:** The Educational Intelligence module does not redefine existing modules.
- **RFC-style language:** The document uses MUST, SHOULD and MAY appropriately.
- **Production-ready:** The specification is comprehensive enough for implementation.

---

## 20. Educational Intelligence Lifecycle

Educational intelligence follows a defined lifecycle, from event reception to insight generation and reporting.

```mermaid
stateDiagram-v2
    [*] --> EventReceived: Outbox event consumed
    EventReceived --> EventValidated: Input validation
    EventValidated --> Aggregated: Aggregation (per period)
    Aggregated --> MetricCalculated: Metric calculation
    MetricCalculated --> TrendAnalyzed: Trend analysis
    TrendAnalyzed --> InsightGenerated: Insight generation
    InsightGenerated --> DashboardUpdated: Dashboard update
    DashboardUpdated --> HistoricalSnapshot: Historical snapshot
    HistoricalSnapshot --> Reporting: Reporting
    Reporting --> Archive: Archive (immutable)
    Archive --> [*]
```

### Lifecycle State Definitions

| State | Purpose | Entry Conditions | Exit Conditions | Published Events |
|---|---|---|---|---|
| **EventReceived** | Capture raw educational event. | Event consumed from Outbox. | Event validated. | `IntelligenceEventReceived` |
| **EventValidated** | Ensure event is valid and required fields are present. | Event is non-empty and passes validation. | Event passes validation. | `IntelligenceEventValidated` |
| **Aggregated** | Aggregate event into period-based metrics. | Event is valid. | Metrics updated. | `IntelligenceMetricAggregated` |
| **MetricCalculated** | Compute educational metrics. | Metrics are aggregated. | Metrics are updated. | `IntelligenceMetricCalculated` |
| **TrendAnalyzed** | Identify trends in metrics. | Metrics are updated. | Trends identified. | `IntelligenceTrendCalculated` |
| **InsightGenerated** | Generate meaningful observations. | Trends and metrics are available. | Insights generated. | `IntelligenceInsightGenerated` |
| **DashboardUpdated** | Update learner or institutional dashboard. | Insights generated. | Dashboard updated. | `IntelligenceDashboardUpdated` |
| **HistoricalSnapshot** | Create a point-in-time record. | Periodic trigger or event. | Snapshot created. | `IntelligenceSnapshotCreated` |
| **Reporting** | Generate educational reports. | Snapshot created or manual trigger. | Report generated. | `IntelligenceReportGenerated` |
| **Archive** | Permanently preserve reports and snapshots. | Report generated. | Archive complete. | `IntelligenceArchived` |

---

## 21. Educational Metrics

Educational Metrics measure educational progress rather than platform engagement.

### 21.1 Conceptual Metrics

| Metric | Description | Source Events |
|---|---|---|
| **Reading Continuity** | Days with verified reading activity. | `content.chapter_read`, `content.article_read` |
| **Reading Diversity** | Variety of books, articles, and topics read. | `content.chapter_read`, `content.article_read`, metadata |
| **Knowledge Diversity** | Variety of knowledge categories explored. | Knowledge Forest events |
| **Learning Consistency** | Regularity of educational engagement. | All verified activity events |
| **Topic Exploration** | Number of distinct topics engaged. | Knowledge Forest, content metadata |
| **Knowledge Category Coverage** | Percentage of categories with any engagement. | Knowledge Forest events |
| **Educational Progress** | Growth in Knowledge Score (consumed, not calculated). | Knowledge Forest events |
| **Learning Momentum** | Rate of educational activity change. | Activity event velocity |
| **Educational Participation** | Involvement in competitions, reading rooms, seasons. | Competition, RR, Season events |
| **Knowledge Forest Evolution** | Changes in tree growth and mastery knowledge milestones. | Knowledge Forest events |

### 21.2 Metric Calculation Flow

```mermaid
flowchart TD
    A[Outbox Event] --> B{Metric Type?}
    B -- Reading --> C[ReadingMetricCalculator]
    B -- Listening --> D[PodcastMetricCalculator]
    B -- Knowledge --> E[KnowledgeMetricCalculator]
    B -- Participation --> F[ParticipationMetricCalculator]
    C --> G[Aggregate by Period]
    D --> G
    E --> G
    F --> G
    G --> H[Store Metric]
    H --> I[Update Dashboard]
```

---

## 22. Reading Analytics

### 22.1 Reading Metrics

| Metric | Description | Source |
|---|---|---|
| **Books Started** | Total books started. | `books.reading_progress` |
| **Books Finished** | Total books completed. | `books.reading_progress.completed_at` |
| **Articles Read** | Total articles read. | `articles.articles` events (Proposed: `content.article_read`) |
| **Reading Sessions** | Count of active reading sessions (debounced). | Books module events |
| **Reading Diversity** | Variety of reading material. | `books.categories`, `articles.tags` |
| **Reading Habits** | Time-of-day, day-of-week patterns. | Event timestamps |
| **Learning Continuity** | Days with reading activity. | `content.chapter_read`, `content.article_read` |
| **Reading Time Distribution** | Distribution of reading time across genres, categories. | Aggregated |

### 22.2 Reading Analytics Flow

```mermaid
flowchart LR
    A[content.chapter_read] --> B[ReadingMetricCalculator]
    C[content.article_read] --> B
    B --> D[Aggregate: Daily/Weekly/Monthly]
    D --> E[Store Reading Metrics]
    E --> F[Reading Dashboard]
```

---

## 23. Podcast Analytics

### 23.1 Podcast Metrics

| Metric | Description | Source |
|---|---|---|
| **Episodes Started** | Total episodes started. | `podcasts.listening_progress` |
| **Episodes Completed** | Total episodes completed. | `podcasts.listening_progress.completed_at` |
| **Listening Continuity** | Days with listening activity. | `podcasts.listening_progress` events |
| **Listening Diversity** | Variety of shows and categories. | Podcast metadata |
| **Knowledge Categories** | Categories of podcast content. | Knowledge Forest tags (future) |

### 23.2 Podcast Analytics Flow

```mermaid
flowchart LR
    A[podcast.episode_completed] --> B[PodcastMetricCalculator]
    B --> C[Aggregate: Daily/Weekly/Monthly]
    C --> D[Store Podcast Metrics]
    D --> E[Podcast Dashboard]
```

---

## 24. Knowledge Growth Analytics

### 24.1 Knowledge Metrics

| Metric | Description | Source |
|---|---|---|
| **Knowledge Growth** | Increase in Knowledge Score. | Knowledge Forest (`NIBLAN-KF-001`) |
| **Knowledge Category Expansion** | New categories explored. | `forest.node_progress` |
| **Knowledge Forest Evolution** | Changes in tree growth stages. | `forest.trees` |
| **Learning Progress** | Accumulated educational gains. | Knowledge Forest + activity |
| **Educational Balance** | Distribution of learning across categories. | `forest.node_progress` |
| **Learning Diversity** | Variety of categories engaged. | `forest.node_progress` |

### 24.2 Knowledge Growth Flow

```mermaid
flowchart LR
    A[forest.node_progress_updated] --> B[KnowledgeMetricCalculator]
    B --> C[Aggregate: Category, Period]
    C --> D[Store Knowledge Metrics]
    D --> E[Knowledge Dashboard]
```

---

## 25. Learning Continuity

Learning Continuity describes a learner's consistency of educational engagement. It integrates conceptually with the Seasons module.

### 25.1 Continuity Metrics

| Metric | Description | Source |
|---|---|---|
| **Current Streak** | Days with at least one verified activity. | Aggregated from all activity events |
| **Longest Streak** | Maximum streak achieved. | Historical |
| **Total Verified Days** | Days with verified activity. | Aggregated |
| **Continuity Status** | `active`, `frozen`, `broken`, `recovered`. | LearningContinuity aggregate |
| **Break Count** | Number of continuity breaks. | Historical |
| **Recovery Rate** | Rate of recovery from breaks. | Historical |

### 25.2 Continuity Flow

```mermaid
flowchart LR
    A[Activity Event] --> B{Within continuity window?}
    B -- Yes --> C[Continuity Advances]
    B -- No --> D[Continuity Breaks / Freezes]
    C --> E[Continuity Status Updated]
    D --> E
    E --> F[Continuity Metrics Updated]
    F --> G[Continuity Dashboard]
```

---

## 26. Learning Reflections

Learning Reflections are educational summaries generated from historical learning data.

### 26.1 Reflection Types

| Reflection | Description | Frequency |
|---|---|---|
| **Weekly Reflection** | Summary of the week's learning. | Weekly |
| **Monthly Reflection** | Summary of the month's learning. | Monthly |
| **Season Reflection** | Summary of the season's learning. | Per Season |
| **Yearly Reflection** | Summary of the year's learning. | Yearly |
| **Learning Highlights** | Key achievements and milestones. | On demand |
| **Knowledge Expansion** | New categories explored. | On demand |
| **Educational Achievements** | Notable accomplishments. | On demand |
| **Learning Patterns** | Observed learning habits. | On demand |

### 26.2 Reflection Generation Flow

```mermaid
flowchart LR
    A[Period End Trigger] --> B[Collect Period Metrics]
    B --> C[Generate Learning Highlights]
    C --> D[Generate Knowledge Expansion Summary]
    D --> E[Generate Pattern Observations]
    E --> F[Assemble Reflection]
    F --> G[Store Reflection]
    G --> H[Publish Reflection Event]
    H --> I[Notify Learner]
```

### 26.3 Reflection Content

A Learning Reflection MUST include:

- **Overview:** Summary of learning activity for the period.
- **Highlights:** Key achievements and milestones.
- **Knowledge Expansion:** New categories explored, growth in existing categories.
- **Continuity:** Status and trends.
- **Patterns:** Observed learning habits.
- **Suggestions:** Gentle, non-intrusive suggestions for future learning (AI-assisted).

---

## 27. Trend Analysis

### 27.1 Trend Types

| Trend | Description | Source |
|---|---|---|
| **Knowledge Trends** | Changes in Knowledge Score and categories. | Knowledge Forest |
| **Reading Trends** | Changes in reading activity and diversity. | Books, Articles |
| **Podcast Trends** | Changes in listening activity and diversity. | Podcasts |
| **Category Trends** | Changes in engagement with specific categories. | Knowledge Forest, content metadata |
| **Educational Growth Trends** | Changes in overall educational progress. | All sources |
| **Learning Continuity Trends** | Changes in continuity patterns. | Learning Continuity |

### 27.2 Trend Analysis Flow

```mermaid
flowchart LR
    A[Historical Metrics] --> B[Calculate Moving Averages]
    B --> C[Detect Change Points]
    C --> D[Classify Trend Direction]
    D --> E[Calculate Rate of Change]
    E --> F[Store Trend]
    F --> G[Trend Dashboard]
```

---

## 28. Educational KPIs

Educational KPIs remain educational. They are derived from metrics and provide a high-level view of educational performance.

| KPI | Description | Calculation |
|---|---|---|
| **Learning Consistency** | Regularity of engagement. | Streak length / days in period |
| **Knowledge Diversity** | Breadth of knowledge categories. | Number of categories with engagement |
| **Topic Expansion** | Rate of new category exploration. | New categories per period |
| **Reading Completion** | Completion rate of started books/articles. | Completed / Started |
| **Podcast Completion** | Completion rate of started episodes. | Completed / Started |
| **Educational Participation** | Involvement in platform activities. | Number of distinct activity types |
| **Knowledge Growth** | Increase in Knowledge Score. | Δ Knowledge Score |

---

## 29. Dashboards

### 29.1 Learner Dashboard

The Learner Dashboard is a personalized view of educational metrics, KPIs, insights, and reflections.

**Components:**
- **Overview:** Current metrics (streak, books, articles, podcasts).
- **Knowledge Growth:** Knowledge Score trend, category expansion.
- **Reading Analytics:** Books, articles, diversity.
- **Podcast Analytics:** Episodes completed, listening continuity.
- **Learning Continuity:** Streak, status, history.
- **Insights:** Personalized insights and reflections.
- **Trends:** Educational trends.
- **Recommendations:** Gentle suggestions for future learning.

### 29.2 Knowledge Dashboard

The Knowledge Dashboard focuses on Knowledge Forest evolution.

**Components:**
- **Knowledge Score:** Current and historical.
- **Category Coverage:** Categories engaged, gaps.
- **Growth Trends:** Category growth over time.
- **Knowledge Diversity:** Breadth of categories.
- **Exploration Patterns:** How learners explore topics.

### 29.3 Reading Dashboard

The Reading Dashboard focuses on reading analytics.

**Components:**
- **Books Started/Completed:** Counts and trends.
- **Articles Read:** Counts and trends.
- **Reading Diversity:** Categories, genres.
- **Reading Habits:** Time-of-day, day-of-week patterns.
- **Continuity:** Reading streaks.

### 29.4 Podcast Dashboard

The Podcast Dashboard focuses on listening analytics.

**Components:**
- **Episodes Started/Completed:** Counts and trends.
- **Listening Diversity:** Shows, categories.
- **Continuity:** Listening streaks.

### 29.5 Institution Dashboard

The Institution Dashboard provides aggregated, anonymized educational insights.

**Components:**
- **Platform-wide Learning Trends:** Aggregate metrics.
- **Popular Educational Categories:** Most engaged categories.
- **Reading Distribution:** Distribution of reading activity.
- **Podcast Distribution:** Distribution of listening activity.
- **Knowledge Growth Trends:** Aggregate trends.
- **Seasonal Educational Trends:** Trends across seasons.

### 29.6 Administrative Dashboard

The Administrative Dashboard provides oversight of the Educational Intelligence module.

**Components:**
- **Analytics Health:** Pipeline health, latency.
- **Aggregation Health:** Aggregation status.
- **Historical Processing:** Snapshot status.
- **Dashboard Health:** Dashboard generation status.

---

## 30. Historical Analytics

### 30.1 Historical Timeline

The Historical Timeline is a chronological view of a learner's educational journey.

**Components:**
- **Books Completed:** List with dates.
- **Articles Read:** List with dates.
- **Podcasts Finished:** List with dates.
- **Reading Rooms Participated:** List with dates.
- **Knowledge Forest Milestones:** Key growth events.
- **Achievements Unlocked:** List with dates.
- **Seasonal Milestones:** Season completions.
- **Learning Reflections:** Periodic summaries.
- **Educational Insights:** Generated insights.

### 30.2 Historical Metrics

| Metric | Description | Source |
|---|---|---|
| **Historical Reading** | Books/articles read over time. | Historical snapshots |
| **Historical Knowledge Growth** | Knowledge Score over time. | Historical snapshots |
| **Educational Milestones** | Key achievements. | Achievements, Seasons |
| **Learning Evolution** | Changes in learning patterns. | Trend analysis |

---

## 31. Aggregated Metrics

### 31.1 Aggregation Knowledge Milestones

| Level | Description | Privacy |
|---|---|---|
| **Daily** | Per-day aggregation. | Personal |
| **Weekly** | Per-week aggregation. | Personal |
| **Monthly** | Per-month aggregation. | Personal |
| **Seasonal** | Per-season aggregation. | Personal, Cohort |
| **Yearly** | Per-year aggregation. | Personal, Cohort, Institutional |

### 31.2 Aggregation Flow

```mermaid
flowchart TD
    A[Metrics] --> B{Aggregation Level?}
    B -- Daily --> C[Daily Aggregation]
    B -- Weekly --> D[Weekly Aggregation]
    B -- Monthly --> E[Monthly Aggregation]
    B -- Seasonal --> F[Seasonal Aggregation]
    B -- Yearly --> G[Yearly Aggregation]
    C --> H[Store Aggregated Metrics]
    D --> H
    E --> H
    F --> H
    G --> H
    H --> I[Update Dashboards]
```

---

## 32. Personal Learning Timeline

The Personal Learning Timeline is a chronological view of each learner's educational journey.

### 32.1 Timeline Components

The Educational Intelligence module MUST maintain a conceptual chronological view of each learner's educational journey.

It MAY include:

- Books completed
- Articles read
- Podcasts finished
- Reading Rooms participated in
- Knowledge Forest milestones
- Achievements unlocked
- Seasonal milestones
- Learning reflections
- Educational insights

### 32.2 Timeline Rules

- **Read-only:** The timeline is derived from events; it is not directly writable.
- **Chronological:** Events are ordered by time.
- **Comprehensive:** It includes all educational events.
- **Privacy-preserving:** Personal events are visible only to the learner.
- **Not a community publication stream:** The timeline is not for sharing or social interaction. Profile posts and follower-only visibility are treated as profile-scoped content and are not represented as a platform-wide social feed within this module.

### 32.3 Timeline Flow

```mermaid
flowchart LR
    A[Outbox Event] --> B{Timeline Event?}
    B -- Yes --> C[Add to Timeline]
    C --> D[Sort Chronologically]
    D --> E[Store Timeline]
    E --> F[Display on Profile/Dashboard]
```

---

## 33. Learning Health

Learning Health is a conceptual indicator describing the overall balance of a learner's educational journey.

### 33.1 Learning Health Dimensions

| Dimension | Description | Source |
|---|---|---|
| **Learning Continuity** | Consistency of engagement. | Continuity metrics |
| **Knowledge Diversity** | Breadth of categories explored. | Knowledge Forest |
| **Reading Variety** | Diversity of reading material. | Books, Articles |
| **Topic Expansion** | Rate of new topic exploration. | Knowledge Forest |
| **Educational Participation** | Involvement in platform activities. | All sources |
| **Balanced Learning** | Distribution across categories. | Knowledge Forest |

### 33.2 Health Indicators

| Indicator | Description |
|---|---|
| **Healthy** | Balanced, consistent learning. |
| **Narrow Focus** | Limited categories explored. |
| **Inconsistent** | Irregular engagement. |
| **Exploratory** | High diversity, expanding categories. |
| **Gaps** | Missing categories. |
| **Sustained** | Long-term consistency. |

### 33.3 Learning Health Rules

- Learning Health MUST NEVER become a score or ranking.
- Learning Health MUST only be used to generate educational insights and reflections.
- Learning Health MUST be advisory and supportive, not judgmental.

---

## 34. Learning Pattern Analysis

### 34.1 Pattern Types

| Pattern | Description | Source |
|---|---|---|
| **Reading Patterns** | Time-of-day, day-of-week reading habits. | Books, Articles |
| **Listening Patterns** | Time-of-day, day-of-week listening habits. | Podcasts |
| **Learning Time Distribution** | Distribution of learning across time. | All sources |
| **Preferred Knowledge Categories** | Most engaged categories. | Knowledge Forest |
| **Educational Exploration Patterns** | How learners explore topics. | Knowledge Forest |
| **Learning Continuity Patterns** | Streak behaviors. | Continuity metrics |

### 34.2 Pattern Analysis Flow

```mermaid
flowchart LR
    A[Historical Events] --> B[Extract Patterns]
    B --> C[Classify Pattern Types]
    C --> D[Generate Pattern Insights]
    D --> E[Store Patterns]
    E --> F[Update Dashboards]
```

---

## 35. Knowledge Gap Analysis

### 35.1 Gap Types

| Gap | Description | Source |
|---|---|---|
| **Category Coverage** | Missing categories. | Knowledge Forest |
| **Topic Coverage** | Missing topics. | Knowledge Forest |
| **Learning Imbalance** | Over-emphasis on some categories. | Knowledge Forest |
| **Missing Educational Areas** | Unexplored areas. | Knowledge Forest |
| **Suggested Learning Directions** | Recommendations for exploration. | Knowledge Gap Analysis |

### 35.2 Gap Analysis Rules

- Knowledge Gap Analysis MUST NOT calculate Knowledge Score.
- Knowledge Gap Analysis MUST be advisory.
- Knowledge Gap Analysis MUST generate insights, not decisions.

### 35.3 Gap Analysis Flow

```mermaid
flowchart TD
    A[Knowledge Forest Data] --> B[Evaluate Category Coverage]
    B --> C[Identify Gaps]
    C --> D[Assess Imbalance]
    D --> E[Generate Recommendations]
    E --> F[Store Gaps]
    F --> G[Update Dashboards]
```

---

## 36. Educational Recommendation Inputs

Educational Intelligence MUST expose recommendation inputs for external recommendation systems.

### 36.1 Input Types

| Input | Description | Source |
|---|---|---|
| **Learning Trends** | Trends in metrics. | Trend analysis |
| **Knowledge Diversity** | Breadth of categories. | Knowledge Forest |
| **Reading Habits** | Reading patterns. | Books, Articles |
| **Educational Interests** | Preferred categories. | Knowledge Forest |
| **Historical Learning** | Historical metrics. | Historical snapshots |
| **Learning Reflections** | Generated reflections. | Reflections |

### 36.2 Input Rules

- The Educational Intelligence module MUST NOT own recommendation logic.
- Recommendations are generated by external systems.
- Educational Intelligence provides inputs, not decisions.

---

## 37. Institutional Analytics

### 37.1 Institutional Metrics

| Metric | Description | Privacy |
|---|---|---|
| **Platform-wide Learning Trends** | Aggregate trends. | Anonymized |
| **Popular Educational Categories** | Most engaged categories. | Anonymized |
| **Reading Distribution** | Distribution of reading activity. | Anonymized |
| **Podcast Distribution** | Distribution of listening activity. | Anonymized |
| **Knowledge Growth Trends** | Aggregate trends. | Anonymized |
| **Seasonal Educational Trends** | Trends across seasons. | Anonymized |

### 37.2 Institutional Reporting Rules

- Institutional Analytics MUST NOT expose private learner information.
- Reporting MUST be aggregated and anonymized.
- Data MUST be aggregated at the cohort or platform level.

### 37.3 Institutional Flow

```mermaid
flowchart LR
    A[Aggregated Data] --> B[Apply Anonymization]
    B --> C[Generate Reports]
    C --> D[Store Reports]
    D --> E[Provide to Institutions]
```

---

## 38. Benchmarking

### 38.1 Benchmarking Types

| Benchmark | Description |
|---|---|
| **Historical Comparison** | Compare against own history. |
| **Category Comparison** | Compare performance across categories. |
| **Reading Diversity Comparison** | Compare reading diversity. |
| **Learning Continuity Comparison** | Compare continuity. |
| **Knowledge Growth Comparison** | Compare knowledge growth. |

### 38.2 Benchmarking Rules

- Benchmarking MUST compare anonymous aggregated educational trends.
- Benchmarking MUST NOT expose individual learner comparisons.
- Benchmarking MUST be advisory.

---

## 39. Predictive Insights

### 39.1 Predictive Insight Types

| Insight | Description | Advisory Only |
|---|---|---|
| **Learning Continuity Forecast** | Forecast of continuity. | Yes |
| **Educational Trend Forecast** | Forecast of educational trends. | Yes |
| **Knowledge Expansion Forecast** | Forecast of knowledge expansion. | Yes |
| **Reading Habit Forecast** | Forecast of reading habits. | Yes |
| **Learning Risk Indicators** | Indicators of risk. | Yes |

### 39.2 Predictive Rules

- Predictive Insights MUST remain advisory.
- Predictive Insights MUST NEVER become automated decisions.
- Predictive Insights MUST be explainable.

---

## 40. Reporting

### 40.1 Report Types

| Report | Description | Frequency |
|---|---|---|
| **Personal Reports** | Individual learner reports. | On demand |
| **Historical Reports** | Historical analysis. | On demand |
| **Institution Reports** | Aggregated institutional reports. | Periodic |
| **Season Reports** | Season-specific reports. | Per season |
| **Knowledge Reports** | Knowledge-focused reports. | On demand |
| **Learning Reports** | Comprehensive learning reports. | Periodic |

### 40.2 Report Content

A report MUST include:

- **Executive Summary:** Key findings.
- **Metrics:** Relevant metrics.
- **KPIs:** Relevant KPIs.
- **Insights:** Generated insights.
- **Trends:** Identified trends.
- **Recommendations:** Advisory recommendations.

### 40.3 Report Generation Flow

```mermaid
flowchart LR
    A[Report Request] --> B[Collect Data]
    B --> C[Generate Content]
    C --> D[Assemble Report]
    D --> E[Store Report]
    E --> F[Provide to User]
```

---

## 41. Reports & Exports

### 41.1 Export Formats

| Format | Description | Use Case |
|---|---|---|
| **PDF Reports** | Printable reports. | Personal, Institutional |
| **CSV Reports** | Data exports. | Analytics, Research |
| **Institution Reports** | Aggregated reports. | Institutional Partners |
| **Historical Archives** | Long-term storage. | Audit, Research |
| **Future Export Formats** | Extensible. | Future requirements |

### 41.2 Export Rules

- Personal data MUST be anonymized before export.
- Institutional data MUST be aggregated and anonymized.
- Export permissions MUST be governed by RBAC.

---

## 42. Explainability

### 42.1 Explainability Principles

- Every generated insight SHOULD be explainable.
- Users SHOULD understand:
    - Why an insight exists.
    - What educational events contributed.
    - What historical trends influenced it.

### 42.2 Explainability Flow

```mermaid
flowchart LR
    A[Insight] --> B[Identify Contributing Events]
    B --> C[Identify Contributing Metrics]
    C --> D[Identify Influential Trends]
    D --> E[Generate Explanation]
    E --> F[Present Explanation]
```

---

## 43. AI-Assisted Educational Insights

### 43.1 AI MAY

AI MAY:

- Generate Learning Reflections.
- Summarize educational progress.
- Identify learning patterns.
- Suggest educational improvements.
- Detect knowledge gaps.
- Recommend learning directions.
- Generate educational summaries.

### 43.2 AI MUST NOT

AI MUST NOT:

- Modify educational metrics.
- Modify historical records.
- Change Knowledge Score.
- Award achievements.
- Determine competition results.
- Modify leaderboard rankings.
- Override human decisions.

### 43.3 AI-Assisted Insight Flow

```mermaid
flowchart LR
    A[Data] --> B[AI Service (Advisory)]
    B --> C[Generate Insight]
    C --> D[Human Review (Optional)]
    D --> E[Present Insight]
```

---

## 44. Educational Wellbeing

### 44.1 Wellbeing Indicators

Educational Intelligence MUST monitor learning balance rather than productivity.

| Indicator | Description |
|---|---|
| **Balanced Reading** | Diversity of reading material. |
| **Balanced Knowledge Categories** | Diversity of categories. |
| **Healthy Learning Rhythm** | Consistent, sustainable engagement. |
| **Long-term Learning Sustainability** | Ability to sustain learning. |
| **Learning Recovery** | Recovery from breaks. |

### 44.2 Wellbeing Rules

- Educational Wellbeing MUST NEVER be used for ranking users.
- Educational Wellbeing MUST NEVER become a competitive metric.
- It MUST only generate supportive educational insights.

---

## 45. Books Integration

### 45.1 Consumed Events

| Event | Source | Purpose |
|---|---|---|
| `content.chapter_read` | Books | Reading activity |
| `content.book_published` | Books | Catalog changes |
| `content.book_updated` | Books | Catalog changes |

### 45.2 Books Analytics

- **Reading Activity:** Chapters read, books started/completed.
- **Completion Events:** Book completion.
- **Reading Progress:** Progress in books.
- **Book Statistics:** Aggregate reading statistics.
- **Educational Aggregations:** Reading metrics by category, period.

---

## 46. Articles Integration

### 46.1 Consumed Events

| Event | Source | Status |
|---|---|---|
| `content.article_read` | Articles | **Proposed** |
| `article.published` | Articles | Approved |

### 46.2 Articles Analytics

- **Article Reading Events:** Articles read.
- **Reading Completion:** Article completion.
- **Article Statistics:** Aggregate article statistics.
- **Educational Insights:** Article-related insights.
- **Historical Trends:** Article reading trends.

---

## 47. Podcasts Integration

### 47.1 Consumed Events

| Event | Source | Status |
|---|---|---|
| `podcast.episode_completed` | Podcasts | **Proposed** |
| `podcast.published` | Podcasts | Approved |
| `podcast.episode.published` | Podcasts | Proposed |

### 47.2 Podcasts Analytics

- **Listening Events:** Episodes started/completed.
- **Episode Completion:** Episode completion.
- **Listening Trends:** Listening patterns.
- **Podcast Analytics:** Aggregate podcast statistics.
- **Educational Aggregation:** Listening metrics by category, period.

---

## 48. Reading Rooms Integration

### 48.1 Consumed Events

| Event | Source | Status |
|---|---|---|
| `room.member_joined` | Reading Rooms | Proposed |
| `room.member_left` | Reading Rooms | Proposed |
| `reading_rooms.session_participated` | Reading Rooms | Proposed |

### 48.2 Reading Rooms Analytics

- **Participation Events:** Room joining/leaving.
- **Discussion Activity:** Participation frequency.
- **Educational Collaboration:** Room activity metrics.
- **Knowledge Exchange Metrics:** Cross-learner interactions.
- **Room Participation Trends:** Trends in room activity.

---

## 49. Knowledge Forest Integration

### 49.1 Consumed Events

| Event | Source | Purpose |
|---|---|---|
| `forest.node_progress_updated` | Knowledge Forest | Knowledge growth |
| `knowledge_forest.ledger` | Knowledge Forest | Knowledge Score changes |

### 49.2 Knowledge Forest Analytics

- **Knowledge Growth Trends:** Changes in Knowledge Score and categories.
- **Knowledge Diversity:** Breadth of categories.
- **Knowledge Evolution:** Changes in category mastery.
- **Historical Knowledge Progress:** Historical trends.

### 49.3 Knowledge Forest Rules

- Educational Intelligence MUST consume Knowledge Forest events.
- Educational Intelligence MUST NEVER calculate Knowledge Score.
- Educational Intelligence MUST NEVER modify Knowledge Forest.

---

## 50. Search Integration

### 50.1 Consumed Events

| Event | Source | Purpose |
|---|---|---|
| `SearchQuerySubmitted` | Search | Search activity |
| `SearchCompleted` | Search | Search results |
| `DiscoveryFeedViewed` | Search | Discovery activity |

### 50.2 Search Analytics

- **Search Activity:** Queries submitted.
- **Discovery Activity:** Discovery feed views.
- **Knowledge Exploration:** Search patterns.
- **Search Trends:** Query trends.
- **Topic Discovery:** Topics discovered.

---

## 51. Seasons Integration

### 51.1 Consumed Events

| Event | Source | Purpose |
|---|---|---|
| `season.activated` | Seasons | Season start |
| `season.completed` | Seasons | Season end |
| `season.archived` | Seasons | Season archive |
| `season.rewards_published` | Seasons | Rewards |
| `season.titles_granted` | Seasons | Titles |

### 51.2 Seasons Analytics

- **Season Progress:** Learner progress.
- **Educational Participation:** Involvement.
- **Season Reflections:** Season summaries.
- **Historical Season Analytics:** Trends across seasons.

### 51.3 Seasons Rules

- Educational Intelligence MUST consume Season events.
- Educational Intelligence MUST NEVER determine Season rewards.

---

## 52. Achievements Integration

### 52.1 Consumed Events

| Event | Source | Purpose |
|---|---|---|
| `achievement.unlocked` | Achievements | Achievement events |

### 52.2 Achievements Analytics

- **Achievement History:** List of unlocked achievements.
- **Achievement Analytics:** Achievement counts, categories.
- **Educational Milestones:** Achievement milestones.
- **Historical Progress:** Historical achievement trends.

---

## 53. Leaderboards Integration

### 53.1 Consumed Events

| Event | Source | Purpose |
|---|---|---|
| `leaderboard.ranking_updated` | Leaderboards | Ranking events |

### 53.2 Leaderboards Analytics

- **Leaderboard Statistics:** Ranking positions.
- **Ranking Trends:** Changes in rank.
- **Historical Rankings:** Historical positions.
- **Participation Trends:** Leaderboard participation.

### 53.3 Leaderboards Rules

- Educational Intelligence MUST NOT calculate rankings.

---

## 54. Educational Competitions Integration

### 54.1 Consumed Events

| Event | Source | Purpose |
|---|---|---|
| `competition.results_finalized` | Competitions | Competition results |

### 54.2 Competitions Analytics

- **Participation Statistics:** Competition participation.
- **Competition History:** Historical competition results.
- **Educational Performance Trends:** Performance trends.
- **Historical Analytics:** Historical competition analytics.

### 54.3 Competitions Rules

- Educational Intelligence MUST NOT determine competition winners.

---

## 55. Educational Insights

Educational Insights transform educational data into meaningful observations.

### 55.1 Insight Types

| Insight | Description | Source |
|---|---|---|
| **Learning Progress Insights** | Progress summaries. | All sources |
| **Knowledge Expansion Insights** | New category discoveries. | Knowledge Forest |
| **Reading Habit Insights** | Reading pattern observations. | Books, Articles |
| **Topic Diversity Insights** | Breadth of topics. | Knowledge Forest |
| **Learning Continuity Insights** | Continuity observations. | Continuity metrics |
| **Exploration Insights** | Exploration patterns. | Knowledge Forest |
| **Educational Balance Insights** | Balance observations. | Learning Health |

### 55.2 Insight Generation Flow

```mermaid
flowchart LR
    A[Metrics & KPIs] --> B[Apply Insight Rules]
    B --> C[Generate Insight]
    C --> D[Validate Insight]
    D --> E[Store Insight]
    E --> F[Update Dashboard]
```

---

## 56. Event Catalog

| Event | Producer Module | Consumer Modules | Trigger | Architectural Purpose |
|---|---|---|---|---|
| `IntelligenceEventReceived` | Educational Intelligence | Internal | Outbox event consumed. | Log event reception. |
| `IntelligenceMetricAggregated` | Educational Intelligence | Internal, Analytics | Metrics aggregated. | Update dashboards. |
| `IntelligenceMetricCalculated` | Educational Intelligence | Internal, Analytics | Metrics calculated. | Update dashboards. |
| `IntelligenceTrendCalculated` | Educational Intelligence | Internal, Analytics | Trends identified. | Update insights. |
| `IntelligenceInsightGenerated` | Educational Intelligence | Internal, Notifications | Insight generated. | Notify learner. |
| `IntelligenceDashboardUpdated` | Educational Intelligence | Internal, Frontend | Dashboard updated. | Refresh dashboards. |
| `IntelligenceSnapshotCreated` | Educational Intelligence | Internal, Analytics | Snapshot created. | Historical records. |
| `IntelligenceReportGenerated` | Educational Intelligence | Internal, Notifications, Institutions | Report generated. | Deliver report. |
| `IntelligenceArchived` | Educational Intelligence | Internal | Archive complete. | Historical preservation. |
| `BookStarted` | Books | Educational Intelligence | Book started. | Reading analytics. |
| `BookCompleted` | Books | Educational Intelligence | Book completed. | Reading analytics. |
| `ArticleRead` | Articles | Educational Intelligence | Article read. | Reading analytics. |
| `PodcastEpisodeCompleted` | Podcasts | Educational Intelligence | Episode completed. | Podcast analytics. |
| `ReadingRoomJoined` | Reading Rooms | Educational Intelligence | Room joined. | Participation analytics. |
| `KnowledgeForestUpdated` | Knowledge Forest | Educational Intelligence | Forest updated. | Knowledge analytics. |
| `AchievementUnlocked` | Achievements | Educational Intelligence | Achievement unlocked. | Achievement analytics. |
| `LeaderboardUpdated` | Leaderboards | Educational Intelligence | Leaderboard updated. | Ranking analytics. |
| `CompetitionCompleted` | Competitions | Educational Intelligence | Competition completed. | Competition analytics. |
| `SeasonCompleted` | Seasons | Educational Intelligence | Season completed. | Season analytics. |
| `SearchCompleted` | Search | Educational Intelligence | Search completed. | Search analytics. |
| `DiscoveryCompleted` | Search | Educational Intelligence | Discovery completed. | Discovery analytics. |
| `LearningReflectionGenerated` | Educational Intelligence | Internal, Notifications | Reflection generated. | Reflect. |
| `HistoricalSnapshotCreated` | Educational Intelligence | Internal, Analytics | Snapshot created. | Historical records. |
| `InstitutionReportGenerated` | Educational Intelligence | Internal, Institutions | Report generated. | Deliver report. |
| `EducationalInsightGenerated` | Educational Intelligence | Internal, Notifications | Insight generated. | Notify learner. |

---

## 57. Security

### 57.1 Authorization

| Operation | Authorization | Rationale |
|---|---|---|
| View own metrics | `reader` | Personal analytics |
| View own insights | `reader` | Personal insights |
| View own timeline | `reader` | Personal timeline |
| View own dashboard | `reader` | Personal dashboard |
| View institutional analytics | `admin` or `institutional_partner` | Aggregated analytics |
| View administrative dashboard | `admin` / `super_admin` | Operational oversight |
| Generate reports | `admin` / `institutional_partner` | Reporting |
| Export data | `admin` / `super_admin` | Data export |

### 57.2 Audit Logs

All security-relevant operations MUST be audited:

| Operation | Logged Fields |
|---|---|
| Report generation | report_id, account_id, type, timestamp |
| Data export | export_id, account_id, format, timestamp |
| Administrative access | account_id, operation, timestamp |
| Dashboard view | account_id, dashboard_type, timestamp |

---

## 58. Privacy

### 58.1 Data Classification

| Data Element | Classification | Handling |
|---|---|---|
| Personal metrics | Confidential | Personal, visible only to learner |
| Personal insights | Confidential | Personal, visible only to learner |
| Personal timeline | Confidential | Personal, visible only to learner |
| Aggregated metrics | Internal | Anonymized, visible to institutions |
| Institutional reports | Internal | Anonymized, visible to institutions |
| Administrative logs | Confidential | Restricted to admin |

### 58.2 Anonymization

- Personal data MUST be aggregated before use in institutional analytics.
- Aggregated data MUST be anonymized.
- Individual learner information MUST NOT be exposed in institutional reports.
- All exports MUST be privacy-preserving.

### 58.3 Retention

| Data | Retention | Disposition |
|---|---|---|
| Metrics | Indefinite | Historical records |
| Insights | Indefinite | Historical records |
| Reflections | Indefinite | Historical records |
| Timelines | Indefinite | Historical records |
| Historical snapshots | Indefinite | Historical records |
| Reports | Configurable | Archive or delete |

---

## 59. Observability

### 59.1 Health Checks

| Check | Description | Failure Action |
|---|---|---|
| Metrics pipeline health | Metrics are being processed. | Alert |
| Aggregation health | Aggregations are completing. | Alert |
| Insight generation health | Insights are being generated. | Alert |
| Historical processing health | Snapshots are being created. | Alert |
| Dashboard health | Dashboards are being updated. | Alert |

### 59.2 Metrics

| Metric | Description | Alert Condition |
|---|---|---|
| `intelligence_event_processing_latency` | Latency of event processing. | > threshold |
| `intelligence_metric_calculation_rate` | Rate of metric calculations. | N/A |
| `intelligence_insight_generation_rate` | Rate of insight generation. | N/A |
| `intelligence_dashboard_update_rate` | Rate of dashboard updates. | N/A |
| `intelligence_report_generation_rate` | Rate of report generation. | N/A |
| `intelligence_snapshot_creation_rate` | Rate of snapshot creation. | N/A |
| `intelligence_pipeline_errors_total` | Pipeline errors. | > 0 |

### 59.3 Tracing

- Intelligence operations carry W3C traceparent.
- Cross-module event processing preserves trace context.

### 59.4 Logging

- No PII in logs by default.
- Account references by UUID only.
- Administrative actions logged at INFO.
- Errors logged at ERROR with full context.

---

## 60. Administration

| Responsibility | Authorization | Description |
|---|---|---|
| Dashboard Configuration | `admin` / `super_admin` | Configure dashboard views. |
| Metric Definition | `admin` / `super_admin` | Define educational metrics. |
| KPI Definition | `admin` / `super_admin` | Define KPIs. |
| Insight Rule Configuration | `admin` / `super_admin` | Configure insight generation. |
| Report Generation | `admin` / `super_admin` | Generate reports. |
| Snapshot Management | `admin` / `super_admin` | Manage snapshots. |
| Export Management | `admin` / `super_admin` | Manage exports. |
| Historical Processing | `admin` / `super_admin` | Manage historical processing. |

---

## 61. Educational Intelligence Governance

| Governance Area | Owner | Description |
|---|---|---|
| Educational Governance | Educational Intelligence + Product | Ensure educational value. |
| Analytics Governance | Educational Intelligence | Ensure analytics quality. |
| Insight Governance | Educational Intelligence | Ensure insight accuracy. |
| Historical Governance | Educational Intelligence | Ensure historical integrity. |
| Reporting Governance | Educational Intelligence | Ensure reporting quality. |
| AI Insight Governance | Educational Intelligence + AI System | Ensure AI advisory only. |
| Institutional Governance | Educational Intelligence + Institutional Partners | Ensure institutional value. |

Every governance decision MUST be auditable.

---

## 62. Architectural Constraints

The Educational Intelligence module MUST NEVER own:

- Books
- Articles
- Podcasts
- Reading Rooms
- Knowledge Forest
- Knowledge Score
- Achievements
- Leaderboards
- Competitions
- Seasons
- Search
- Notifications
- Authentication
- Profiles
- AI Business Logic

The Educational Intelligence module MUST only observe, aggregate, analyze and report.

---

## 63. Business Rule Ownership

| Capability | Owner Module | Coordinator Module | Read Access | Write Access | Administrative Authority |
|---|---|---|---|---|---|
| Books | `NIBLAN-BOOKS-001` | Educational Intelligence | Educational Intelligence (events) | Books | Admin |
| Articles | `NIBLAN-ARTICLES-001` | Educational Intelligence | Educational Intelligence (events) | Articles | Admin |
| Podcasts | `NIBLAN-POD-001` | Educational Intelligence | Educational Intelligence (events) | Podcasts | Admin |
| Reading Rooms | `NIBLAN-RR-001` | Educational Intelligence | Educational Intelligence (events) | Reading Rooms | Admin |
| Knowledge Forest | `NIBLAN-KF-001` | Educational Intelligence | Educational Intelligence (events) | Knowledge Forest | Admin |
| Achievements | `NIBLAN-ACH-001` | Educational Intelligence | Educational Intelligence (events) | Achievements | Admin |
| Leaderboards | `NIBLAN-LDB-001` | Educational Intelligence | Educational Intelligence (events) | Leaderboards | Admin |
| Competitions | `NIBLAN-COMP-001` | Educational Intelligence | Educational Intelligence (events) | Competitions | Admin |
| Seasons | `NIBLAN-SEASON-001` | Educational Intelligence | Educational Intelligence (events) | Seasons | Admin |
| Search | `NIBLAN-SEARCH-001` | Educational Intelligence | Educational Intelligence (events) | Search | Admin |
| AI | `NIBLAN-AI-001` | Educational Intelligence | Educational Intelligence (advisory) | AI | Admin |
| Educational Intelligence | This document | Educational Intelligence | Educational Intelligence (read-only) | Educational Intelligence | Admin |

---

## 64. Cross-Module Contracts

```mermaid
flowchart TD
    subgraph IntelModule["Educational Intelligence Module"]
        Intel["Educational Intelligence"]
    end

    Books["Books Module"] -->|"content.chapter_read, content.book_published"| Intel
    Articles["Articles Module"] -->|"content.article_read (Proposed)"| Intel
    Podcasts["Podcasts Module"] -->|"podcast.episode_completed (Proposed)"| Intel
    RR["Reading Rooms Module"] -->|"room.member_joined, reading_rooms.session_participated (Proposed)"| Intel
    KF["Knowledge Forest Module"] -->|"forest.node_progress_updated, knowledge_forest.ledger"| Intel
    Ach["Achievements Module"] -->|"achievement.unlocked"| Intel
    LB["Leaderboards Module"] -->|"leaderboard.ranking_updated"| Intel
    Comp["Competitions Module"] -->|"competition.results_finalized"| Intel
    Season["Seasons Module"] -->|"season.activated, season.completed"| Intel
    Search["Search Module"] -->|"SearchQuerySubmitted, SearchCompleted"| Intel
    AI["AI System"] -.->|"advisory insights"| Intel

    Intel -->|"notifications"| Notif["Notifications Module"]
    Intel -->|"dashboards"| FE["Frontend"]
```

---

## 65. Failure Recovery

### 65.1 Failure Scenarios

| Failure | Impact | Recovery Strategy |
|---|---|---|
| **Analytics Failure** | Metrics not updated. | Retry, log, alert. |
| **Aggregation Failure** | Aggregations not complete. | Retry, log, alert. |
| **Insight Failure** | Insights not generated. | Retry, log, alert. |
| **Dashboard Failure** | Dashboards not updated. | Retry, log, alert. |
| **Historical Processing Failure** | Snapshots not created. | Retry, log, alert. |
| **Reporting Failure** | Reports not generated. | Retry, log, alert. |

### 65.2 Recovery Procedures

- **Event Replay:** If event processing fails, events are retried.
- **Recalculation:** If metrics are corrupted, they are recalculated.
- **Historical Reprocessing:** If historical processing fails, snapshots are recreated.
- **Graceful Degradation:** Dashboards display stale data with a warning.

---

## 66. Data Consistency

### 66.1 Consistency Guarantees

- **Eventual Consistency:** Metrics and insights are eventually consistent with source events.
- **Aggregation Consistency:** Aggregations are consistent with underlying metrics.
- **Historical Consistency:** Historical snapshots are immutable and consistent.
- **Snapshot Consistency:** Snapshots are point-in-time consistent.
- **Duplicate Prevention:** Event processing is idempotent.

### 66.2 Conflict Resolution

- **Last Write Wins:** If conflicting updates are received, the most recent update wins.
- **Idempotency:** Event processing is idempotent to prevent duplicates.

---

## 67. Scalability

### 67.1 Horizontal Scaling

- **Distributed Aggregation:** Aggregations are distributed across nodes.
- **Distributed Reporting:** Reports are generated in parallel.
- **Distributed Dashboards:** Dashboards are served from distributed caches.
- **Historical Partitioning:** Historical data is partitioned by time.

### 67.2 Future Expansion

- Analytics will scale with user growth and content volume.
- The architecture is designed for a future transition to a distributed analytics cluster.

---

## 68. Observability Requirements

### 68.1 Health Checks

- **Analytics Health:** The analytics pipeline is operational.
- **Aggregation Health:** Aggregations are processing.
- **Insight Health:** Insights are being generated.
- **Historical Processing Health:** Snapshots are being created.
- **Dashboard Health:** Dashboards are being updated.

### 68.2 Metrics

| Metric | Description |
|---|---|
| `intelligence_event_processing_latency` | Latency of event processing. |
| `intelligence_metric_calculation_rate` | Rate of metric calculations. |
| `intelligence_insight_generation_rate` | Rate of insight generation. |
| `intelligence_dashboard_update_rate` | Rate of dashboard updates. |
| `intelligence_report_generation_rate` | Rate of report generation. |
| `intelligence_snapshot_creation_rate` | Rate of snapshot creation. |
| `intelligence_pipeline_errors_total` | Pipeline errors. |

### 68.3 Alerting

- **High Latency:** Alert if processing latency exceeds a threshold.
- **High Failure Rate:** Alert if failure rate exceeds a threshold.
- **Pipeline Stalled:** Alert if pipeline stalls.

### 68.4 Operational Dashboards

- **Analytics Dashboard:** Analytics health, latency, success rate.
- **Aggregation Dashboard:** Aggregation health, volume, latency.
- **Insight Dashboard:** Insight generation rate, volume.
- **Historical Dashboard:** Snapshot creation rate, volume.

---

## 69. Architecture Compliance Matrix

| Requirement | Owner | Verification Method | Dependent Modules | Risk Level |
|---|---|---|---|---|
| Educational Intelligence is read-only. | Educational Intelligence | Architecture Audit | All | Critical |
| Educational Intelligence does not own content. | Educational Intelligence | Architecture Audit | Books, Articles, Podcasts, RR | Critical |
| Metrics measure educational progress. | Educational Intelligence | Audit, Testing | All | High |
| Insights are explainable. | Educational Intelligence | Audit, Testing | Educational Intelligence | High |
| Privacy is preserved. | Educational Intelligence, Security | Audit, Testing | All | Critical |
| Aggregations are anonymized. | Educational Intelligence, Security | Audit, Testing | All | Critical |
| AI is advisory only. | Educational Intelligence, AI | Audit, Testing | AI, Educational Intelligence | High |
| Events are consumed via Outbox. | Educational Intelligence | Audit, Monitoring | All | High |
| Historical data is immutable. | Educational Intelligence | Audit, Testing | Educational Intelligence | High |
| Reports are generated on demand. | Educational Intelligence | Performance Testing | Educational Intelligence | Medium |
| Dashboards are updated. | Educational Intelligence | Monitoring | Educational Intelligence | Medium |

---

## 70. ADR Candidates

| ADR ID | Topic | Priority | Section(s) |
|---|---|---|---|
| ADR-INTEL-001 | Educational Intelligence Strategy | Critical | 5, 6, 13 |
| ADR-INTEL-002 | Learning Reflection Strategy | High | 26 |
| ADR-INTEL-003 | Historical Snapshot Strategy | High | 30 |
| ADR-INTEL-004 | Aggregation Strategy | High | 31 |
| ADR-INTEL-005 | Institutional Reporting Strategy | High | 37 |
| ADR-INTEL-006 | Predictive Insight Strategy | Medium | 39 |
| ADR-INTEL-007 | AI-assisted Insight Strategy | High | 43 |
| ADR-INTEL-008 | Dashboard Strategy | Medium | 29 |
| ADR-INTEL-009 | Future Real-time Analytics | Low | 67 |
| ADR-INTEL-010 | Future Cross-platform Analytics | Low | 67 |
| ADR-INTEL-011 | Educational Intelligence Read Model Schema | Critical | 16 |

---

## 71. Open Questions

| # | Type | Statement | Section Reference | Resolution Path |
|---|---|---|---|---|
| OQ-01 | Unknown | No Project State Snapshot was supplied. | 10 | Supply next cycle. |
| OQ-02 | Placeholder | Educational Intelligence Read Model schema is not defined. | 16 | `ADR-INTEL-011`; subsequent `NIBLAN-DBA-SPEC-001` revision. |
| OQ-03 | Placeholder | `content.article_read` event is Proposed, not yet catalog-registered. | 46 | PR to `NIBLAN-BE-ARCH-001` Section 38.2. |
| OQ-04 | Placeholder | `podcast.episode_completed` event is Proposed, not yet catalog-registered. | 47 | PR to `NIBLAN-BE-ARCH-001` Section 38.2. |
| OQ-05 | Placeholder | `reading_rooms` events for participation are Proposed, not yet catalog-registered. | 48 | `NIBLAN-RR-001` Section 28.1. |
| OQ-06 | Placeholder | Exact learning health scoring algorithm is not defined. | 33 | Product/engineering decision. |
| OQ-07 | Placeholder | Exact knowledge gap detection algorithm is not defined. | 35 | Product/engineering decision. |
| OQ-08 | Placeholder | Predictive insight algorithms are not defined. | 39 | `ADR-INTEL-006`; product/engineering decision. |
| OQ-09 | Placeholder | Report content structure is not fully specified. | 40 | Product/engineering decision. |
| OQ-10 | Placeholder | Export format support is not fully specified. | 41 | Product/engineering decision. |
| OQ-11 | Placeholder | Dashboard widget catalog is not fully specified. | 29 | Product/engineering decision. |
| OQ-12 | Placeholder | Timeline event types are not fully specified. | 32 | Product/engineering decision. |
| OQ-13 | Placeholder | Learning wellbeing indicators are not fully specified. | 44 | Product/engineering decision. |
| OQ-14 | Placeholder | Benchmarking comparison types are not fully specified. | 38 | Product/engineering decision. |

---

## 72. Review Checklist

```
- [ ] Document Control block complete and accurate
- [ ] Revision History reflects every substantive change
- [ ] Approval Matrix lists every required sign-off role
- [ ] No fabricated APIs, tables, modules, libraries, or naming conventions
- [ ] Every Assumption, Placeholder, and Open Question explicitly labeled and consolidated
- [ ] Terminology matches the project Glossary and sibling documents
- [ ] Every Mermaid diagram matches the prose/tables it illustrates
- [ ] Cross-references point to specific sections, not whole documents
- [ ] Security-relevant content reviewed against Section 29
- [ ] Document follows Markdown, table, and naming standards
- [ ] Educational Intelligence module responsibilities are exclusive and non-overlapping.
- [ ] All content modules are correctly attributed as content owners.
- [ ] AI integration respects AI module boundaries.
- [ ] Ownership boundaries are explicit and non-conflicting.
- [ ] Read-only analytics principle is enforced.
- [ ] Privacy-preserving aggregation is defined.
- [ ] Every metric measures educational progress, not engagement.
- [ ] Every ADR candidate is identified and prioritized.
```

---

## 73. Definition of Done

- [x] All required structural elements are present.
- [x] Zero unlabeled speculative content.
- [x] Every table is complete.
- [x] Every Mermaid diagram is valid.
- [x] Every cross-reference resolves.
- [x] Final Self-Review Procedure completed.
- [x] Architecture Audit Procedure completed.
- [x] Version number matches latest Revision History entry.
- [x] Educational Intelligence ownership is defined (Section 14).
- [x] All integrations are documented (Sections 45-54).
- [x] All Mermaid diagrams are complete.
- [x] All architectural conflicts are documented (Section 69).
- [x] All cross-references are validated.
- [x] All ADR candidates are identified (Section 70).
- [x] Read-only analytics principle is documented (Section 10).
- [x] Privacy-preserving aggregation is documented (Section 58).
- [x] Educational metrics are defined (Section 21).
- [x] Learning reflections are defined (Section 26).
- [x] Historical analytics are defined (Section 30).
- [x] Personal Learning Timeline is defined (Section 32).

---

## 74. Appendix

### 74.1 Glossary

| Term | Definition |
|---|---|
| **Educational Intelligence** | The transformation of platform activity into meaningful educational insights. |
| **Learning Reflection** | A natural-language summary of a learner's educational journey. |
| **Educational Metric** | A quantitative measurement of educational activity. |
| **Educational KPI** | A key performance indicator derived from metrics. |
| **Learning Insight** | A meaningful observation derived from analysis. |
| **Educational Trend** | A directional change in a metric over time. |
| **Historical Snapshot** | A point-in-time record of educational state. |
| **Learning Health** | A conceptual indicator of educational balance and sustainability. |
| **Knowledge Gap** | An identified area of educational under-exploration. |
| **Personal Learning Timeline** | A chronological journal of educational events and insights. |

### 74.2 Abbreviations

| Abbreviation | Full Form |
|---|---|
| ADR | Architecture Decision Record |
| AI | Artificial Intelligence |
| KPI | Key Performance Indicator |
| OTel | OpenTelemetry |
| RBAC | Role-Based Access Control |
| SAD | System Architecture Document |
| SRE | Site Reliability Engineering |

### 74.3 Referenced Documents

| Document | Section(s) |
|---|---|
| `NIBLAN-SAD-001` | 25, 36, 79 |
| `NIBLAN-DBA-SPEC-001` | 8–9, 16.3, 17, 30, 51, 60–63 |
| `NIBLAN-BE-ARCH-001` | 12, 16.2, 21, 23, 38.2, 42, 45, 47, 49, 52.1, 70.2 |
| `NIBLAN-FE-ARCH-001` | 18–19, 30, 35, 40, 46 |
| `NIBLAN-AUTH-001` | 33–34, 37–38, 51 |
| `NIBLAN-BOOKS-001` | 13, 25, 27, 30 |
| `NIBLAN-ARTICLES-001` | 7, 27 |
| `NIBLAN-RR-001` | 12, 23, 45 |
| `NIBLAN-AI-001` | 12, 16, 24, 38, 39, 53 |
| `NIBLAN-POD-001` | 7, 40, 41, 45, 46 |
| `NIBLAN-KF-001` | 8, 11, 13, 16, 19, 21, 27, 37, 39, 42, 44, 46, 48, 49, 57 |
| `NIBLAN-ACH-001` | 10, 17, 28, 35, 40, 41, 42, 46, 47 |
| `NIBLAN-LDB-001` | 11, 16, 20, 37, 38 |
| `NIBLAN-COMP-001` | 10, 14, 35, 37, 44 |
| `NIBLAN-SEASON-001` | 10, 34, 37 |
| `NIBLAN-SEARCH-001` | 9, 10, 28, 38 |

### 74.4 Related Modules

- **Books Module** (`NIBLAN-BOOKS-001`): Content source.
- **Articles Module** (`NIBLAN-ARTICLES-001`): Content source.
- **Podcasts Module** (`NIBLAN-POD-001`): Content source.
- **Reading Rooms Module** (`NIBLAN-RR-001`): Participation source.
- **Knowledge Forest Module** (`NIBLAN-KF-001`): Knowledge source.
- **Achievements Module** (`NIBLAN-ACH-001`): Achievement source.
- **Leaderboards Module** (`NIBLAN-LDB-001`): Ranking source.
- **Educational Competitions Module** (`NIBLAN-COMP-001`): Competition source.
- **Seasons Module** (`NIBLAN-SEASON-001`): Season source.
- **Search Module** (`NIBLAN-SEARCH-001`): Search source.
- **AI Module** (`NIBLAN-AI-001`): Advisory AI insights.
- **Authentication Module** (`NIBLAN-AUTH-001`): User authentication and context.

### 74.5 Architecture Notes

- The Educational Intelligence module is read-only.
- The Educational Intelligence module is privacy-preserving.
- The Educational Intelligence module is scalable.
- The Educational Intelligence module is explainable.
- The Educational Intelligence module is event-driven.

### 74.6 Future Extensions

| Extension | Description | Trigger Condition |
|---|---|---|
| **Real-time Analytics** | Real-time educational insights. | Product requirement. |
| **Cross-platform Analytics** | Analytics across multiple platforms. | Platform expansion. |
| **Advanced Predictive Insights** | More sophisticated predictions. | AI capability maturity. |
| **Institutional Benchmarking** | Benchmarking across institutions. | Institutional demand. |
| **Educational Recommender System** | Full recommendation engine. | Product requirement. |

### 74.7 Document History

| Version | Date | Author | Summary of Changes |
|---|---|---|---|
| 0.1.0 | 2026-07-05 | Staff Data / Analytics Architect (Educational Intelligence Module) | Initial draft. |

---

*End of NIBLAN Educational Intelligence & Insights Architecture v0.1.0 (Draft).*
```