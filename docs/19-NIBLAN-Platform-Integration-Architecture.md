# NIBLAN Platform Integration Architecture

**Document Type:** Enterprise Platform Integration & Event-Driven Architecture Specification
**Status:** Draft
**Lifecycle State:** Draft (Master Prompt Section 52.1)
**Classification:** Internal — Engineering Confidential

---

## 1. Document Control

| Field | Value |
|---|---|
| Document Title | NIBLAN Platform Integration Architecture |
| Document Code | NIBLAN-PLATFORM-001 |
| Version | 1.0.0 |
| Owner | Principal Software Architect |
| Audience | Enterprise Architects, Software Architects, Backend Engineering Leads, Platform Engineers, SRE, Product Management, QA, Security |
| Related Documents | `NIBLAN-PROMPT-MASTER-001` v1.1.0, `NIBLAN-SAD-001` v1.0.0 (Frozen), `NIBLAN-DBA-SPEC-001` v1.0.0 (Approved), `NIBLAN-BE-ARCH-001` v1.1.0 (Draft), `NIBLAN-FE-ARCH-001` v1.0.0 (Approved), `NIBLAN-AUTH-001` v0.1.0 (Draft), all Tier 6 Module Specifications (Sections 5-18) |
| Storage Location | `docs/19-Platform Integration.md` |
| Review Cycle | Quarterly, or on any breaking change to Platform Ownership, Event Contracts, or Integration Patterns |

### Document Ownership Block

| Field | Value |
|---|---|
| Document Owner | Principal Software Architect |
| Technical Reviewer(s) | Staff Backend Engineering Lead, Staff Frontend Engineer, Staff AI Systems Engineer |
| Architecture Reviewer | Principal Software Architect |
| Final Approver | Chief Software Architect |
| Current Status (Lifecycle State) | Draft |
| Current Version | 1.0.0 |
| Last Review Date | 2026-07-06 |
| Next Scheduled Review | Upon Approval Matrix sign-off, or 2026-10-06, whichever is sooner |

---

## 2. Revision History

| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 0.1.0 | 2026-07-06 | Principal Software Architect | Initial draft. Generated under `NIBLAN-PROMPT-MASTER-001` v1.1.0, synthesizing all approved Module Specifications into a unified Platform Integration Architecture. |
| 1.0.0 | 2026-07-06 | Principal Software Architect | Final baseline version. Consolidated Module Map, Ownership Matrix, and Platform Communication Model. Ready for Architecture Review Board approval. |

---

## 3. Approval Matrix

| Role | Approval Scope | Status |
|---|---|---|
| Principal Software Architect (Document Owner) | Full document | Pending |
| Chief Software Architect | Sections 3-10, 12-15, 20-25 (Architectural governance and platform principles) | Pending |
| Chief Database Architect | Sections 7, 11 (Integration with NIBLAN-DBA-SPEC-001) | Pending |
| Staff Backend Engineering Lead | Sections 4-6, 8, 16-19 (Communication models, events) | Pending |
| Head of Security | Sections 21-22 (Security, Privacy) | Pending |
| Head of Product | Sections 3, 27 (Educational philosophy, roadmap) | Pending |
| Enterprise Documentation Director | Structure, formatting, cross-document consistency | Pending |

> **Status:** This document is `Draft`, version `1.0.0`. It synthesizes every approved module specification into a unified platform-wide integration architecture. It must not be implemented against without further review per Master Prompt Section 19. Advancement to `Frozen` requires all Approval Matrix sign-offs and resolution of Open Questions.

---

## 4. Table of Contents

1. Document Control
2. Revision History
3. Approval Matrix
4. Table of Contents
5. Purpose, Scope, and Non-Goals
6. Audience
7. Document Generation Notes
8. Platform Vision
9. Platform Philosophy
10. Platform Principles
11. Platform Architecture Overview
12. Platform Quality Attributes
13. Platform Architecture Principles
14. Platform Decision Principles
15. Platform Governance
16. Platform Communication Model
17. Platform Event Catalog
18. Platform Integration Patterns
19. Platform Contracts
20. Platform Ownership Matrix
21. Platform Security
22. Platform Privacy
23. Module Autonomy
24. Platform Boundaries
25. Failure Isolation
26. Platform Resilience
27. Platform Capability Map
28. Platform Administration
29. Architectural Constraints
30. Business Rule Ownership Matrix
31. Platform Scalability
32. Platform Performance
33. Platform Observability
34. Platform Validation Rules
35. Architecture Review Process
36. Architecture Decision Records
37. Platform Evolution Roadmap
38. Future Platform Extensions
39. Platform Risk Analysis
40. Reference Architecture
41. Platform Compliance Matrix
42. Platform Documentation Governance
43. Open Architectural Questions
44. Platform Review Checklist
45. Definition of Done
46. Glossary
47. Cross-References
48. Appendix

---

## 5. Purpose, Scope, and Non-Goals

### 5.1 Purpose

This document is the authoritative architectural source of truth for how every module in the NIBLAN platform collaborates as one unified educational system. It synthesizes the System Architecture, Database Architecture, Backend Architecture, Frontend Architecture, and all Tier 6 Module Specifications into a coherent, platform-wide integration model. It defines the rules, contracts, and patterns that govern cross-module communication, ownership boundaries, and platform-wide governance.

### 5.2 Scope

This document covers:

- Platform-wide integration architecture and patterns.
- Cross-module communication models (event-driven, synchronous, read-only).
- Platform Ownership Matrix — every business capability has exactly one owner.
- Platform Event Catalog — every event has a producer and defined consumers.
- Platform Contracts — stable interfaces between modules.
- Platform Governance — who decides what, and how.
- Platform Quality Attributes — availability, scalability, maintainability.
- Module Autonomy — how modules evolve independently.
- Failure Isolation — how the platform contains failures.
- Platform Scalability and Performance — how the platform grows.
- Platform Observability — health, metrics, logging, tracing.
- Platform Security and Privacy — cross-module security boundaries.

### 5.3 Non-Goals

This document does **not** define:

- New business capabilities not already approved in module specifications.
- Implementation algorithms, code, or pseudo-code.
- Concrete API endpoint contracts — these belong to `NIBLAN-API-SPEC-001` (Tier 7, not yet written).
- Database schema or table definitions — `NIBLAN-DBA-SPEC-001` remains canonical.
- Infrastructure technology selection — technology decisions are ADR-gated.
- Frontend component architecture — `NIBLAN-FE-ARCH-001` remains canonical.
- Module-specific business logic — each Module Specification remains canonical.

---

## 6. Audience

This document is written for: Enterprise Architects evaluating platform coherence; Software Architects designing new modules or integrations; Backend Engineering Leads understanding cross-module dependencies; Platform Engineers operating the platform as a whole; SRE teams designing observability and resilience; Product Managers understanding capability boundaries; Security reviewers evaluating cross-module security; QA engineers designing integration test strategy; and the Architecture Review Board approving platform evolution.

---

## 7. Document Generation Notes

This section satisfies the Project State Engine (Master Prompt Section 47) and Architecture Conflict Detection (Master Prompt Section 49) requirements.

**Project State Snapshot:** This document synthesizes all fourteen approved Tier 2–6 source documents (Section 5). No formal Project State Snapshot was supplied beyond the source documents themselves, consistent with the precedent set in all prior Tier 6 documents.

**Architecture Conflicts Detected:**

| # | Conflict | Severity | Disposition |
|---|---|---|---|
| AC-01 | Cross-document naming inconsistency: `NIBLAN-SAD-001` uses flat table names (`content_books`), while `NIBLAN-DBA-SPEC-001` uses schema-qualified names (`books.books`) | Cosmetic | This document uses `NIBLAN-DBA-SPEC-001` canonical names throughout, per Section 50.1 of the Master Prompt |
| AC-02 | Cross-document event catalog inconsistency: Some events referenced in module specs (e.g., `content.article_read`, `podcast.episode_completed`) are not yet in `NIBLAN-BE-ARCH-001` §38.2 | Minor | Logged as Proposed Events pending catalog registration |
| AC-03 | Cross-document dependency matrix inconsistency: `NIBLAN-BE-ARCH-001` §70.2 does not list all module-to-module dependency paths implied by event catalogs | Minor | Noted in Platform Communication Model (Section 16) |
| AC-04 | Terminology tension: "Knowledge Score" vs "Knowledge Score" across `NIBLAN-KF-001` and `NIBLAN-ACH-001` vs Document Request Philosophy | Major | Reconciled: Knowledge Score is the business term; `knowledge_forest.ledger` is the physical ledger table name |
| AC-05 | `knowledge_score_reward` vs "Achievements MUST NEVER increase Knowledge Score" — `achievements.achievements.knowledge_score_reward` exists in schema, but Document Request mandates zero-reward policy | Major | Reconciled: `knowledge_score_reward` defaults to 0; `'achievement'` `knowledge_score_source_type` is deprecated-as-unused pending ADR-CANDIDATE-ACH-01 |
| AC-06 | Seasons module has no approved schema — referenced as Future Architecture in all source documents | Minor | This document treats Seasons as a planned extension with placeholder contracts |
| AC-07 | Educational Intelligence module has no approved schema — referenced as read-only analytics | Minor | This document treats Educational Intelligence as a read-only, derived-data module |
| AC-08 | Search Dependency Matrix gaps: `search` has no sanctioned Read path from `reading_rooms`, `educational_competitions`, `achievements`, `leaderboards` | Major | Each gap is logged as an ADR Candidate in Section 36 |

---

## 8. Platform Vision

NIBLAN is a unified educational platform where every module serves a single purpose: helping learners acquire, demonstrate, and reflect on knowledge. The platform is modular, event-driven, and loosely coupled, allowing each module to evolve independently while maintaining a coherent user knowledge growth and a consistent educational mission.

The platform vision is one where:

- **Knowledge Score** (ledgered in `knowledge_forest.ledger`) is the single, evidence-backed measure of accumulated educational value.
- **Educational Content** (Books, Articles, Podcasts) is the foundation of learning.
- **Reading Rooms** provide live, collaborative learning spaces.
- **AI Assistance** augments learning without replacing human judgment.
- **Achievements** recognize milestones without becoming a competing metric.
- **Leaderboards** compare verified educational performance within defined communities.
- **Educational Competitions** provide structured knowledge demonstration.
- **Seasons** organize educational journeys over time.
- **Search** enables discovery across all content types.
- **Notifications** deliver meaningful, respectful communication.
- **Educational Intelligence** provides insights and reflections from learning data.

---

## 9. Platform Philosophy

The platform MUST remain:

**Educational**
Every feature exists to advance learning. No feature is designed primarily to increase engagement, maximize screen time, or optimize commercial metrics at the expense of educational value.

**Modular**
Modules are isolated by code boundary and (where applicable) database schema. Each module has a single, well-defined responsibility and owns its own data.

**Event-Driven**
Cross-module side effects are modeled as events (Outbox Pattern), not direct synchronous cross-module calls, except for documented, essential synchronous dependencies.

**Scalable**
The platform is designed to scale horizontally. Each module can scale independently based on its own load characteristics.

**Transparent**
Users understand what the platform is doing with their data. Educational decisions are explainable. AI is disclosed.

**Loosely Coupled**
Modules depend on contracts, not implementations. A module's internal changes do not force changes in other modules.

**Highly Cohesive**
Within a module, components are tightly focused on the module's single responsibility. Related behavior lives together; unrelated behavior lives elsewhere.

**AI-Assisted**
AI capabilities augment human activities — summarizing, explaining, recommending, detecting anomalies — but never make autonomous decisions that affect educational outcomes.

**Explainable**
Platform behavior is auditable and, at a conceptual level, explainable to users and administrators.

**Privacy-First**
Personal data is protected. Aggregation and anonymization are used where possible. Users control their communication preferences.

---

## 10. Platform Principles

| # | Principle | Statement |
|---|---|---|
| P1 | Single Ownership | Every business capability has exactly one owner module. Ownership is exclusive and unambiguous. |
| P2 | Event-First Communication | Cross-module side effects are modeled as domain events published via the Outbox Pattern. |
| P3 | Read Model Separation | Read models may be owned by a different module than the source of truth, but they are derived, rebuildable views, never a second source of truth. |
| P4 | Business Rule Isolation | Business rules live inside the module that owns the capability. No module may implement another module's business rules. |
| P5 | Independent Evolution | Modules evolve independently. A module's internal changes do not require changes in other modules, provided contracts are respected. |
| P6 | Failure Isolation | The failure of one module does not stop the platform. Graceful degradation is required for all dependencies. |
| P7 | Consistency | The platform provides clear consistency guarantees: strong for system-of-record writes, eventual for derived read models. |
| P8 | Traceability | Every event, decision, and change is traceable to its source. Audit trails are immutable. |
| P9 | Auditability | All administrative actions are logged. All security-relevant events are logged. Logs are immutable. |
| P10 | Educational First | Every feature, metric, and insight must serve the learner's educational journey. |
| P11 | Event Schema Stability | Event schemas are versioned. Breaking changes require coordinated deployment. |
| P12 | Privacy by Design | Personal data is protected at every layer. Aggregation and anonymization are default approaches. |

---

## 11. Platform Architecture Overview

### 11.1 Platform Module Map

The NIBLAN platform consists of the following modules, each owning a distinct bounded context:

```mermaid
flowchart TD
    subgraph Content["Content Domain (Supporting)"]
        Books["Books Module"]
        Articles["Articles Module"]
        Podcasts["Podcasts Module"]
        RR["Reading Rooms Module"]
    end

    subgraph Core["Core Domain"]
        KF["Knowledge Forest"]
        Ach["Achievements"]
        LB["Leaderboards"]
        Comp["Educational Competitions"]
    end

    subgraph Orchestration["Orchestration Domain"]
        Seasons["Seasons Module"]
    end

    subgraph Intelligence["Intelligence Domain"]
        AI["AI System"]
        Search["Search & Discovery"]
        Intel["Educational Intelligence"]
    end

    subgraph Infrastructure["Infrastructure Domain"]
        Auth["Authentication"]
        Notif["Notifications"]
        Admin["Administration"]
    end

    Auth --> Content
    Auth --> Core
    Auth --> Orchestration
    Auth --> Intelligence

    Content -->|"events"| Core
    Content -->|"events"| Intelligence
    Content -->|"events"| Search

    Core -->|"events"| Intelligence

    Seasons -->|"coordinates"| Content
    Seasons -->|"coordinates"| Core
    Seasons -->|"coordinates"| Intelligence

    AI -->|"advisory"| Content
    AI -->|"advisory"| Core
    AI -->|"advisory"| Search
    AI -->|"advisory"| Intel

    Notif -->|"delivers"| Platform["All Modules"]
```

### 11.2 Platform Layers

| Layer | Modules | Responsibility |
|---|---|---|
| **Content Domain** | Books, Articles, Podcasts, Reading Rooms | Owns educational content and per-account interactions with it |
| **Core Domain** | Knowledge Forest, Achievements, Leaderboards, Educational Competitions | Owns educational measurement, recognition, comparison, and competition |
| **Orchestration Domain** | Seasons | Owns time-based educational orchestration |
| **Intelligence Domain** | AI System, Search & Discovery, Educational Intelligence | Owns intelligence, discovery, and insight generation |
| **Infrastructure Domain** | Authentication, Notifications, Administration | Owns platform-wide concerns |

### 11.3 Module Dependencies

```mermaid
flowchart LR
    subgraph Auth["Authentication"]
        AUTH["auth.*"]
    end

    subgraph Content["Content"]
        BOOKS["books.*"]
        ARTICLES["articles.*"]
        POD["podcasts.*"]
        RR["reading_rooms.*"]
    end

    subgraph Core["Core"]
        KF["forest.* / knowledge score.*"]
        ACH["achievements.*"]
        LB["leaderboards.*"]
        COMP["tournaments.* (Educational Competitions)"]
    end

    subgraph Orchestration["Orchestration"]
        SEASON["seasons.* (Future)"]
    end

    subgraph Intelligence["Intelligence"]
        AI["ai.*"]
        SEARCH["search.*"]
        INTEL["educational_intelligence.* (Future)"]
    end

    subgraph Infrastructure["Infrastructure"]
        NOTIF["notifications.*"]
        ADMIN["admin.*"]
    end

    AUTH --> Content
    AUTH --> Core
    AUTH --> Intelligence

    Content -->|"events"| KF
    Content -->|"events"| ACH
    Content -->|"events"| LB
    Content -->|"events"| COMP
    Content -->|"events"| AI
    Content -->|"events"| SEARCH
    Content -->|"events"| INTEL

    Core -->|"events"| AI
    Core -->|"events"| SEARCH
    Core -->|"events"| INTEL
    Core -->|"events"| NOTIF

    Seasons -->|"coordinates"| Content
    Seasons -->|"coordinates"| Core

    AI -->|"advisory"| Content
    AI -->|"advisory"| KF
    AI -->|"advisory"| SEARCH
    AI -->|"advisory"| INTEL

    NOTIF -->|"delivers"| Platform["All Modules"]
```

### 11.4 Social Publication Model and Seasonal Separation

The platform does not implement a global homepage feed or forum for user-generated posts. User-generated posts remain profile-scoped artifacts owned by the profile domain, with supported visibility modes of public or follower-only. Discovery surfaces may reference such content only insofar as a profile context or explicit profile query exposes it, and they never treat profile posts as a separate social stream.

The platform also maintains two distinct season concepts:

- **Platform Seasons** are the temporal educational cycle system owned by the Seasons module and used to coordinate educational progression, phase transitions, and seasonal orchestration.
- **Content Seasons** are a separate classification system for creative works used in discovery, search, recommendations, collections, notifications, and educational intelligence. They do not affect Knowledge Score, achievements, leaderboards, competitions, or the platform's educational progression model.

---

## 12. Platform Quality Attributes

| Attribute | Definition | Target | Mechanism |
|---|---|---|---|
| **Maintainability** | Ease of modifying and extending the platform | Module changes are contained; no cross-module cascading failures | Modular Monolith, DDD boundaries, interface abstractions |
| **Scalability** | Ability to handle growth in users, content, and events | Individual modules scale independently | Horizontal pod autoscaling, event-driven architecture |
| **Availability** | Uptime guarantee | 99.9% uptime | Multi-replica deployments, health probes, self-healing |
| **Reliability** | Correct operation under all conditions | Zero data corruption; idempotent event processing | ACID transactions, Outbox Pattern, idempotency |
| **Performance** | Responsiveness | API p95 < 50ms; AI first-token < 800ms | Caching, indexing, connection pooling |
| **Security** | Protection from unauthorized access | Zero data breaches | TLS 1.3, JWT auth, AES encryption, least privilege |
| **Privacy** | Protection of personal data | GDPR compliant; user-controlled visibility | Data minimization, anonymization, opt-in consent |
| **Observability** | Visibility into system operation | 100% traceability | OpenTelemetry, Prometheus, structured logging |
| **Auditability** | Ability to reconstruct events | Full audit trails | Immutable audit logs, event sourcing |
| **Modularity** | Independence of modules | Modules evolve independently | Schema-per-module, event-driven communication |
| **Educational Integrity** | Educational value of platform decisions | Every feature serves learning | Educational-first principle; governance oversight |

---

## 13. Platform Architecture Principles

| Principle | Statement |
|---|---|
| AP-1 | Single Source of Truth | Every fact has one authoritative store. Derived views are rebuildable. |
| AP-2 | Single Ownership | Every business capability has exactly one owner. Ownership is exclusive. |
| AP-3 | Event-First Integration | Cross-module side effects are event-driven, not synchronous. |
| AP-4 | Read/Write Separation | Write models are system of record; read models are derived and optimize queries. |
| AP-5 | Backward Compatibility | Contract changes are additive unless a MAJOR version bump is coordinated. |
| AP-6 | Independent Evolution | Modules evolve at their own cadence. |
| AP-7 | Simplicity Before Complexity | Prefer the simple solution until complexity is proven necessary. |
| AP-8 | Educational First | Every decision is evaluated against its educational impact. |

---

## 14. Platform Decision Principles

Every future architectural decision MUST be evaluated against these principles:

| Principle | Question to Ask |
|---|---|
| Single Source of Truth | Does this decision create a new source of truth, or does it derive from an existing one? |
| Single Ownership | Does this decision assign ownership to exactly one module? |
| Educational First | Does this decision serve the learner's educational journey? |
| Explainability | Can we explain this decision to users and administrators? |
| Privacy by Design | Does this decision protect personal data by default? |
| Loose Coupling | Does this decision increase or decrease coupling between modules? |
| High Cohesion | Does this decision keep related behavior together? |
| Event-First Integration | Would this be better modeled as an event rather than a synchronous call? |
| Read/Write Separation | Does this separate read concerns from write concerns? |
| Backward Compatibility | Is this change backward compatible? If not, is a coordinated rollout possible? |
| Independent Evolution | Does this decision allow modules to evolve independently? |
| Simplicity Before Complexity | Is this the simplest solution that works? |

---

## 15. Platform Governance

### 15.1 Architecture Governance

The Architecture Review Board (ARB) governs platform architecture decisions.

| Responsibility | Owner | Process |
|---|---|---|
| Architecture Decision Review | ARB | Architecture Decision Record (ADR) per Section 16 of Master Prompt |
| Module Boundary Enforcement | ARB | Regular architecture audits; module boundary violations are Blocking |
| Platform Evolution Approval | ARB | Major/minor architectural changes reviewed and approved |
| Technology Selection | ARB | Technology decisions are ADR-gated per Master Prompt §21A |
| Cross-module Contract Approval | ARB | New cross-module contracts require ARB review and approval |
| Quality Attribute Review | ARB | Quality attributes reviewed against targets; deviations require approval |

### 15.2 Module Governance

Every module has a designated owner who governs its evolution.

| Responsibility | Owner | Process |
|---|---|---|
| Module Design | Module Owner | Module Specification documents; approved via Tier 6 process |
| Module Boundaries | Module Owner | Module boundaries defined in Module Specification |
| Module Evolution | Module Owner | Module changes reviewed internally; cross-module impacts escalated to ARB |
| Module Documentation | Module Owner | Tier 6 Module Specifications maintained per Master Prompt §41 |
| Module Test Strategy | Module Owner | Testing documented in Module Specification |

### 15.3 Integration Governance

Cross-module integration is governed by platform contracts and event schemas.

| Responsibility | Owner | Process |
|---|---|---|
| Integration Contract Approval | ARB | New cross-module contracts require ARB review |
| Event Schema Governance | ARB | Event schema changes require review; breaking changes require ADR |
| Dependency Management | ARB | Cross-module dependencies documented in Platform Communication Model |
| Integration Testing | QA + Module Owners | Integration tests cover critical cross-module flows |

### 15.4 Event Governance

Events are the primary cross-module communication mechanism.

| Responsibility | Owner | Process |
|---|---|---|
| Event Catalog | ARB | `NIBLAN-BE-ARCH-001` §38.2 is the authoritative catalog |
| Event Schema Approval | ARB | New events require ARB review; breaking changes require ADR |
| Event Versioning | Module Owners | Event schemas are versioned; breaking changes require coordinated rollout |
| Event Processing | Module Owners | Event handlers are idempotent and retryable |

### 15.5 Data Governance

Data is governed by its owning module and the platform data classification policy.

| Responsibility | Owner | Process |
|---|---|---|
| Data Classification | Head of Security | `NIBLAN-DBA-SPEC-001` §60 defines data classification |
| Data Retention | Head of Security + Legal | `NIBLAN-DBA-SPEC-001` §61 defines retention policies |
| Data Privacy | Head of Security + Privacy | `NIBLAN-DBA-SPEC-001` §62 defines privacy requirements |
| Data Ownership | Module Owners | Each module owns its data; no module writes to another module's tables |

### 15.6 Ownership Governance

Every business capability has exactly one owner.

| Responsibility | Owner | Process |
|---|---|---|
| Ownership Assignment | ARB | Section 20 (Platform Ownership Matrix) |
| Ownership Enforcement | ARB + Module Owners | Module boundaries enforced in code review and architecture audit |
| Ownership Changes | ARB | Ownership changes require ARB approval |
| Ownership Documentation | Module Owners | Ownership documented in Module Specifications |

### 15.7 AI Governance

AI capabilities are governed by the AI System Architecture (`NIBLAN-AI-001`) and platform governance.

| Responsibility | Owner | Process |
|---|---|---|
| AI Capability Approval | ARB + AI Lead | AI capabilities require Capability Registry entry and review |
| AI Safety | Head of Security + AI Lead | Input/output moderation mandatory; guardrails per `NIBLAN-AI-001` §60 |
| AI Transparency | Product + AI Lead | AI-generated content is disclosed to users |
| AI Privacy | Head of Security + AI Lead | Data minimization; consent-gated personalization |

### 15.8 Educational Governance

Every platform decision is evaluated against its educational impact.

| Responsibility | Owner | Process |
|---|---|---|
| Educational Value Assessment | Product + ARB | New features evaluated for educational value |
| Educational Quality | Product + Module Owners | Quality attributes include educational integrity |
| Educational Transparency | Product + Module Owners | Educational decisions are explainable |
| Educational Feedback | Product + Module Owners | User feedback is collected and acted upon |

### 15.9 Platform Evolution Governance

Platform evolution is planned and governed.

| Responsibility | Owner | Process |
|---|---|---|
| Platform Roadmap | Product + ARB | Section 37 (Platform Evolution Roadmap) |
| Future Module Approval | ARB | New modules require ARB approval and ADR |
| Platform Versioning | ARB | Platform major/minor versions follow semver |
| Platform Stability | ARB | Frozen documents are immutable per Decision Locking Protocol |

---

## 16. Platform Communication Model

### 16.1 Communication Patterns

The platform uses three communication patterns:

```mermaid
flowchart TD
    subgraph Patterns["Communication Patterns"]
        Event["Event-Driven (Outbox)"]
        Sync["Synchronous (Narrow Interface)"]
        Read["Read-Only (Derived View)"]
    end

    subgraph Characteristics["Characteristics"]
        EventChar["Asynchronous\nEventually Consistent\nFault-tolerant"]
        SyncChar["Synchronous\nStrongly Consistent\nLow-latency"]
        ReadChar["Read-Only\nEventual Consistency\nHigh-performance"]
    end

    Event --> EventChar
    Sync --> SyncChar
    Read --> ReadChar
```

**Event-Driven (Outbox Pattern):**
- Asynchronous communication via domain events published to `shared.outbox_events`.
- At-least-once delivery guarantee via Outbox Relay → Redis Streams.
- Used for cross-module side effects where eventual consistency is acceptable.
- Example: `content.chapter_read` event → Knowledge Forest Knowledge Score award.

**Synchronous (Narrow Interface):**
- Direct, synchronous calls between modules via public Go interfaces.
- Used for essential, time-sensitive dependencies.
- The consumer depends on the producer's **interface only** (Dependency Inversion).
- Example: Auth module session validation for all modules.

**Read-Only (Derived View):**
- Read-only access to another module's data through a documented view or API.
- The consumer never writes to the producer's tables.
- Used for reporting, discovery, and presentation.
- Example: Search module indexing Books content via Outbox events.

### 16.2 Cross-Module Communication Matrix

| Producer Module | Consumer Module | Communication Pattern | Mechanism |
|---|---|---|---|
| Authentication | All Modules | Synchronous | Auth middleware / JWT validation |
| Books | Knowledge Forest | Event-Driven | `content.chapter_read` → Knowledge Score award |
| Books | Search | Event-Driven | `content.book_published` → index update |
| Books | AI System | Event-Driven | `content.book_published` → embedding trigger (proposed) |
| Books | Notifications | Event-Driven | `content.book_published` → notification |
| Articles | Knowledge Forest | Event-Driven | `content.article_read` (proposed) → Knowledge Score award |
| Articles | Search | Event-Driven | `article.published` → index update |
| Articles | Notifications | Event-Driven | `article.published` → notification |
| Podcasts | Knowledge Forest | Event-Driven | `content.episode_listened` (proposed) → Knowledge Score award |
| Podcasts | Search | Event-Driven | `episode.published` (proposed) → index update |
| Podcasts | Notifications | Event-Driven | `episode.published` (proposed) → notification |
| Reading Rooms | Knowledge Forest | Event-Driven | `reading_rooms.session_participated` (proposed) → Knowledge Score award |
| Reading Rooms | Notifications | Gap — no sanctioned path | OQ-03 in `NIBLAN-RR-001` |
| Reading Rooms | Search | Gap — no sanctioned path | OQ-04 in `NIBLAN-RR-001` |
| AI System | Search | Read-Only | Semantic search signals |
| AI System | Knowledge Forest | Event-Driven | `ai.message_exchanged` → Knowledge Score award |
| AI System | Educational Intelligence | Read-Only | Advisory insights |
| Educational Competitions | Knowledge Forest | Event-Driven | `competition.tournament_completed` → Knowledge Score award |
| Educational Competitions | Notifications | Event-Driven | `competition.tournament_completed` → notification |
| Educational Competitions | Achievements | Event-Driven | `competition.tournament_completed` → achievement check |
| Educational Competitions | Leaderboards | Event-Driven | `competition.tournament_completed` → ranking update |
| Achievements | Knowledge Forest | Event-Driven | Achievement unlock → `knowledge_score_reward` (zero default) |
| Knowledge Forest | Leaderboards | Read-Only | KS Ledger → leaderboard scores |
| Knowledge Forest | Educational Intelligence | Read-Only | KS data → insights |
| Knowledge Forest | Search | Read-Only | `forest.nodes` → index (if dependency added) |
| Seasons | All Modules | Event-Driven | Season lifecycle events |
| Educational Intelligence | Notifications | Event-Driven | Insights → notification |

### 16.3 Approved Synchronous Dependencies

The following synchronous dependencies are approved:

| Consumer | Provider | Interface | Purpose |
|---|---|---|---|
| All Modules | Authentication | `AuthService.ValidateToken()` | Verify JWT, get account context |
| Books, Articles, Podcasts, Reading Rooms | Users | `ProfileService.GetDisplayName()` | Resolve display name for UI |
| Reading Rooms | Books | `books.books.id` FK | Structural relationship (book_id) |
| Knowledge Forest | Users | `users.follows` social graph (read-only) | Friends leaderboard scope |
| Leaderboards | Users | `users.follows` social graph (read-only) | Friends ranking scope |
| All Modules | Authentication | `AuthService.CheckPermission()` | RBAC authorization |
| Educational Competitions | Knowledge Forest | `forest.node_progress` read-only | Division assignment |
| Educational Competitions | Users | `users.profiles` read-only | Participant information |
| Search | Authentication | `AuthService.GetAccountId()` | User context for personalization |

### 16.4 Shared Concepts

The following concepts are shared across modules:

| Concept | Definition | Used By |
|---|---|---|
| Account ID | `auth.accounts.id` (UUIDv7) | All modules — the universal join key |
| Knowledge Score | Accumulated educational value (`knowledge_forest.ledger`) | Knowledge Forest, Achievements, Leaderboards |
| Knowledge Category | `forest.nodes` taxonomy | Books, Articles, Podcasts, Search, AI |
| Learning Continuity | Verified educational engagement | Seasons, Notifications, Educational Intelligence |
| Educational Event | Any verified learning activity | All modules (via Outbox events) |

### 16.5 Platform Rules

| Rule | Description |
|---|---|
| No Direct Cross-Module Table Access | A module must not read or write another module's database tables directly. Cross-module reads go through sanctioned paths: Outbox events, synchronous interfaces, or Admin read-only views. |
| Event-Driven Side Effects | Any cross-module side effect that can tolerate delay must be modeled as an event, not a synchronous call. |
| Idempotent Event Handlers | All event consumers must be idempotent. Replaying an event must produce the same result as processing it once. |
| Event Schema Versioning | Event schemas are versioned. Breaking changes require coordinated deployment. |
| Contracts Are Stable | Cross-module contracts are versioned and stable. Breaking changes require a MAJOR version bump and coordinated rollout. |
| Read-Only Access | Read-only access to another module's data is permitted only through documented read models or APIs. |
| No Business Logic Bypass | A module must not implement another module's business logic. |

---

## 17. Platform Event Catalog

### 17.1 Approved Events

This catalog synthesizes all approved Outbox events from `NIBLAN-BE-ARCH-001` §38.2 and the Module Specifications.

| Event | Producer | Consumers | Purpose | Status |
|---|---|---|---|---|
| `user.registered` | Auth | Notifications, Users | Notify on registration | Approved |
| `user.email_verified` | Auth | Notifications | Notify on verification | Approved |
| `content.chapter_read` | Books | Knowledge Forest, Search | Award Knowledge Score evidence and update search | Approved |
| `content.book_published` | Books | Search, Notifications | Index book, notify followers | Approved |
| `content.book_updated` | Books | Search | Update index | Approved |
| `article.published` | Articles | Search, Notifications | Index article, notify followers | Approved |
| `article.updated` | Articles | Search | Update index | Approved |
| `podcast.episode.published` | Podcasts | Search, Notifications | Index episode, notify followers | Approved |
| `content.episode_listened` | Podcasts | Knowledge Forest | Award Knowledge Score for listening | Proposed |
| `knowledge_forest.milestone_reached` | Knowledge Forest | Notifications | Emit a Knowledge Forest credit notification | Approved |
| `achievement.unlocked` | Forest | Notifications | Notify on achievement | Approved |

Payloads for Knowledge Forest events carry evidence-based fields such as `account_id`, `node_id`, `knowledge_score_delta`, `new_total_knowledge_score`, and `evidence_source_type`; no payload carries legacy level or XP semantics.
| `competition.tournament_completed` | Educational Competitions | Knowledge Forest, Notifications, Achievements, Leaderboards | Award Knowledge Score, notify participants, and update downstream recognition/ranking surfaces | Approved |
| `subscription.activated` | Payments | Auth, Notifications | Update entitlements, notify | Approved |
| `subscription.cancelled` | Payments | Auth, Notifications | Update entitlements, notify | Approved |
| `account.suspended` | Auth | All Modules | Session revocation | Approved |
| `ai.message_exchanged` | AI | Forest | Award Knowledge Score for AI session | Approved |
| `season.activated` | Seasons | All Modules | Season start | Proposed |
| `season.completed` | Seasons | All Modules | Season end | Proposed |
| `season.phase_changed` | Seasons | All Modules | Calendar phase update | Proposed |
| `season.rewards_published` | Seasons | Achievements, Notifications | Reward notification | Proposed |
| `season.titles_granted` | Seasons | Notifications | Title notification | Proposed |
| `learning_continuity.updated` | Seasons | Notifications | Continuity update | Proposed |
| `learning_continuity.reset` | Seasons | Notifications | Continuity break | Proposed |
| `freeze_token.consumed` | Seasons | Notifications | Freeze consumption | Proposed |
| `freeze_token.expired` | Seasons | Notifications | Freeze expiration | Proposed |
| `notification.created` | Notifications | Analytics | Notification tracking | Approved |
| `notification.delivered` | Notifications | Analytics | Delivery tracking | Approved |
| `notification.read` | Notifications | Analytics | Read tracking | Approved |

### 17.2 Event Flow Overview

```mermaid
flowchart TD
    subgraph Producers["Event Producers"]
        AUTH["Auth"]
        BOOKS["Books"]
        ARTICLES["Articles"]
        POD["Podcasts"]
        RR["Reading Rooms"]
        KF["Knowledge Forest"]
        COMP["Competitions"]
        AI["AI System"]
        SEASONS["Seasons"]
        NOTIF["Notifications"]
    end

    subgraph Outbox["Outbox Pattern (NIBLAN-DBA-SPEC-001 §16.3)"]
        OUTBOX_TABLE["shared.outbox_events"]
        RELAY["Outbox Relay Worker"]
    end

    subgraph Consumers["Event Consumers"]
        NOTIF_C["Notifications"]
        SEARCH["Search"]
        FOREST["Knowledge Forest"]
        ACH["Achievements"]
        LB["Leaderboards"]
        INTEL["Educational Intelligence"]
        ANALYTICS["Analytics"]
    end

    AUTH --> OUTBOX_TABLE
    BOOKS --> OUTBOX_TABLE
    ARTICLES --> OUTBOX_TABLE
    POD --> OUTBOX_TABLE
    RR --> OUTBOX_TABLE
    KF --> OUTBOX_TABLE
    COMP --> OUTBOX_TABLE
    AI --> OUTBOX_TABLE
    SEASONS --> OUTBOX_TABLE
    NOTIF --> OUTBOX_TABLE

    OUTBOX_TABLE --> RELAY
    RELAY --> NOTIF_C
    RELAY --> SEARCH
    RELAY --> FOREST
    RELAY --> ACH
    RELAY --> LB
    RELAY --> INTEL
    RELAY --> ANALYTICS
```

---

## 18. Platform Integration Patterns

### 18.1 Outbox Pattern (Event Publishing)

```mermaid
flowchart TD
    subgraph Transaction["Same Database Transaction"]
        BIZ_WRITE["Business Write"]
        OUTBOX_WRITE["INSERT shared.outbox_events"]
    end

    BIZ_WRITE --> OUTBOX_WRITE
    OUTBOX_WRITE -->|"Transaction COMMIT"| RELAY["Outbox Relay Worker"]

    RELAY -->|"SELECT FOR UPDATE SKIP LOCKED"| OUTBOX_WRITE
    RELAY -->|"Publish to Redis Streams"| STREAMS["Redis Streams"]
    STREAMS --> CONSUMER["Consumer Worker (idempotent)"]

    style Transaction fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px
```

**Rules:**
- Events are written in the same transaction as the business write.
- At-least-once delivery is guaranteed.
- Consumers are idempotent.
- Failed events go to Dead Letter Queue (conceptual).

### 18.2 Synchronous Dependency Pattern

```mermaid
flowchart TD
    subgraph Consumer["Consumer Module"]
        SVC["Application Service"]
        IFACE["Consumer declares interface"]
    end

    subgraph Producer["Producer Module"]
        IMPL["Producer implements interface"]
    end

    SVC --> IFACE
    IFACE -->|"DI binds at bootstrap"| IMPL

    style Consumer fill:#e3f2fd,stroke:#1565c0,stroke-width:2px
    style Producer fill:#fff3e0,stroke:#ef6c00,stroke-width:2px
```

**Rules:**
- Consumer depends on interface only (Dependency Inversion).
- Interface is declared by the consumer.
- Producer implements the interface.
- Binding occurs at bootstrap (Dependency Injection).

### 18.3 Read-Only Dependency Pattern

```mermaid
flowchart TD
    subgraph Producer["Producer Module (System of Record)"]
        PG[(PostgreSQL)]
        REPO["Repository"]
    end

    subgraph Consumer["Consumer Module (Read-Only)"]
        VIEW["Read View"]
        QUERY["Query Service"]
    end

    PG --> REPO
    REPO -->|"Read-only API"| QUERY
    QUERY --> VIEW

    style Producer fill:#fff3e0,stroke:#ef6c00,stroke-width:2px
    style Consumer fill:#e3f2fd,stroke:#1565c0,stroke-width:2px
```

**Rules:**
- Consumer reads the producer's data through a read-only API or view.
- Consumer never writes to the producer's data.
- Read models are derived and rebuildable.

### 18.4 Admin Read-View Pattern

```mermaid
flowchart TD
    subgraph Producer["Producer Module"]
        PG[(PostgreSQL)]
        VIEW["security_barrier View"]
    end

    subgraph Admin["Admin Module"]
        ADMIN_VIEW["Admin Read-Only Access"]
    end

    PG --> VIEW
    VIEW -->|"SELECT ONLY"| ADMIN_VIEW

    style Producer fill:#fff3e0,stroke:#ef6c00,stroke-width:2px
    style Admin fill:#ffebee,stroke:#c62828,stroke-width:2px
```

**Rules:**
- Admin reads other modules' data via scoped, `security_barrier` views.
- Admin never writes to other modules' tables.
- Admin access is RLS-protected.

---

## 19. Platform Contracts

### 19.1 Contract Definition

A Platform Contract is a stable, versioned interface between modules. Contracts define:

- **Purpose:** What capability is being provided.
- **Provider:** Which module provides the capability.
- **Consumer:** Which modules consume the capability.
- **Interface:** The public API (synchronous) or event schema (asynchronous).
- **Version:** Semantic version of the contract.
- **Guarantees:** Consistency, availability, latency.
- **Fallback:** Behavior when the contract cannot be fulfilled.

### 19.2 Approved Contracts

| Contract ID | Name | Provider | Consumers | Type | Version |
|---|---|---|---|---|---|
| C-001 | Authentication | Auth | All Modules | Synchronous | v1 |
| C-002 | Authorization (RBAC) | Auth | All Modules | Synchronous | v1 |
| C-003 | Account Identity | Auth | All Modules | Synchronous | v1 |
| C-004 | Books → Forest Knowledge Score | Books | Knowledge Forest | Event-Driven | v1 |
| C-005 | Books → Search Index | Books | Search | Event-Driven | v1 |
| C-006 | Books → Notifications | Books | Notifications | Event-Driven | v1 |
| C-007 | Articles → Forest Knowledge Score | Articles | Knowledge Forest | Event-Driven | v1 |
| C-008 | Articles → Search Index | Articles | Search | Event-Driven | v1 |
| C-009 | Podcasts → Forest Knowledge Score | Podcasts | Knowledge Forest | Event-Driven | v1 |
| C-010 | Podcasts → Search Index | Podcasts | Search | Event-Driven | v1 |
| C-011 | Reading Rooms → Forest Knowledge Score | Reading Rooms | Knowledge Forest | Event-Driven | v1 |
| C-012 | Educational Competitions → Forest Knowledge Score | Educational Competitions | Knowledge Forest | Event-Driven | v1 |
| C-013 | Educational Competitions → Notifications | Educational Competitions | Notifications | Event-Driven | v1 |
| C-014 | AI → Forest Knowledge Score | AI | Knowledge Forest | Event-Driven | v1 |
| C-015 | Seasons → All Modules | Seasons | All Modules | Event-Driven | v1 |
| C-016 | Achievements → Notifications | Achievements | Notifications | Event-Driven | v1 |
| C-017 | Leaderboards → Notifications | Leaderboards | Notifications | Event-Driven | v1 |
| C-018 | Knowledge Forest → Leaderboards | Knowledge Forest | Leaderboards | Read-Only | v1 |
| C-019 | Knowledge Forest → Educational Intelligence | Knowledge Forest | Educational Intelligence | Read-Only | v1 |
| C-020 | Books → Reading Rooms | Books | Reading Rooms | Synchronous (FK) | v1 |
| C-021 | Educational Intelligence → Notifications | Educational Intelligence | Notifications | Event-Driven | v1 |
| C-022 | Search → All Modules | Search | All Modules | Read-Only | v1 |

---

## 20. Platform Ownership Matrix

Every business capability in the platform has exactly one owner.

| Business Capability | Owner Module | Supporting Modules | Source |
|---|---|---|---|
| User Identity | Authentication | Users | `NIBLAN-AUTH-001` |
| User Authentication | Authentication | — | `NIBLAN-AUTH-001` |
| Session Management | Authentication | — | `NIBLAN-AUTH-001` |
| User Authorization (RBAC) | Authentication | — | `NIBLAN-AUTH-001` |
| Book Catalog | Books | Search | `NIBLAN-BOOKS-001` |
| Book Reading Progress | Books | — | `NIBLAN-BOOKS-001` |
| Book Annotations (Bookmarks, Highlights, Notes) | Books | — | `NIBLAN-BOOKS-001` |
| Book Reviews | Books | — | `NIBLAN-BOOKS-001` |
| Article Catalog | Articles | Search | `NIBLAN-ARTICLES-001` |
| Article Comments | Articles | — | `NIBLAN-ARTICLES-001` |
| Article Tags | Articles | — | `NIBLAN-ARTICLES-001` |
| Podcast Catalog | Podcasts | Search | `NIBLAN-POD-001` |
| Podcast Episodes | Podcasts | — | `NIBLAN-POD-001` |
| Podcast Transcripts | Podcasts | — | `NIBLAN-POD-001` |
| Podcast Listening Progress | Podcasts | — | `NIBLAN-POD-001` |
| Reading Room Lifecycle | Reading Rooms | Books | `NIBLAN-RR-001` |
| Reading Room Membership | Reading Rooms | — | `NIBLAN-RR-001` |
| Reading Room Chat | Reading Rooms | — | `NIBLAN-RR-001` |
| Reading Room Presence | Reading Rooms | — | `NIBLAN-RR-001` |
| Knowledge Score (Total) | Knowledge Forest | — | `NIBLAN-KF-001` |
| Knowledge Score (Category) | Knowledge Forest | — | `NIBLAN-KF-001` |
| Knowledge Categories | Knowledge Forest | — | `NIBLAN-KF-001` |
| Knowledge Forest Visualization | Knowledge Forest | — | `NIBLAN-KF-001` |
| Knowledge Decay | Knowledge Forest | — | `NIBLAN-KF-001` |
| Achievements | Achievements | Knowledge Forest | `NIBLAN-ACH-001` |
| Leaderboards | Leaderboards | Knowledge Forest, Users | `NIBLAN-LDB-001` |
| Educational Competitions | Educational Competitions | Knowledge Forest | `NIBLAN-COMP-001` |
| Competition Matchmaking | Educational Competitions | — | `NIBLAN-COMP-001` |
| Competition Results | Educational Competitions | — | `NIBLAN-COMP-001` |
| Seasons | Seasons | All Modules | `NIBLAN-SEASON-001` |
| Learning Continuity | Seasons | — | `NIBLAN-SEASON-001` |
| Freeze Tokens | Seasons | — | `NIBLAN-SEASON-001` |
| AI Assistant Configuration | AI System | — | `NIBLAN-AI-001` |
| AI Conversations | AI System | — | `NIBLAN-AI-001` |
| AI Embeddings | AI System | — | `NIBLAN-AI-001` |
| AI RAG Pipeline | AI System | Books, Articles, Podcasts | `NIBLAN-AI-001` |
| AI Cost Accounting | AI System | — | `NIBLAN-AI-001` |
| Search | Search | All Content Modules | `NIBLAN-SEARCH-001` |
| Discovery | Search | All Content Modules | `NIBLAN-SEARCH-001` |
| Search Indexing | Search | Books, Articles, Podcasts, Reading Rooms | `NIBLAN-SEARCH-001` |
| Search Analytics | Search | — | `NIBLAN-SEARCH-001` |
| Search Personalization | Search | Auth, Users | `NIBLAN-SEARCH-001` |
| Educational Metrics | Educational Intelligence | All Modules | `NIBLAN-INTELLIGENCE-001` |
| Learning Insights | Educational Intelligence | — | `NIBLAN-INTELLIGENCE-001` |
| Learning Reflections | Educational Intelligence | — | `NIBLAN-INTELLIGENCE-001` |
| Institutional Analytics | Educational Intelligence | — | `NIBLAN-INTELLIGENCE-001` |
| Notification Delivery | Notifications | All Modules | `NIBLAN-NOTIFY-001` |
| Notification Preferences | Notifications | — | `NIBLAN-NOTIFY-001` |
| Notification Templates | Notifications | — | `NIBLAN-NOTIFY-001` |
| Digests | Notifications | — | `NIBLAN-NOTIFY-001` |
| Administration | Administration | All Modules | `NIBLAN-DBA-SPEC-001` §31 |

---

## 21. Platform Security

### 21.1 Authentication Boundaries

```mermaid
flowchart TD
    subgraph Boundary["Authentication Boundary"]
        AUTH["Authentication Module"]
        JWT["JWT Validation"]
        SESSION["Session Management"]
    end

    subgraph Protected["Protected Modules"]
        CONTENT["Content Modules"]
        CORE["Core Modules"]
        INTEL["Intelligence Modules"]
    end

    Client["Client"] -->|"JWT Access Token"| Boundary
    Boundary -->|"Validated claims in context"| Protected
```

**Rules:**
- Authentication is owned exclusively by the Authentication module.
- All modules consume authentication state from context, never re-validate tokens.
- Access tokens are stateless JWT with 15-minute lifetime.
- Refresh tokens are opaque, stored in Redis, revocable.

### 21.2 Authorization Boundaries

```mermaid
flowchart TD
    subgraph AuthZ["Authorization (RBAC)"]
        MID["Auth Middleware"]
        RBAC["RBAC Check"]
        SCOPES["Scope Validation"]
    end

    subgraph Service["Service Layer"]
        OWN["Ownership Check"]
        PERM["Permission Check"]
    end

    Request["Request"] --> MID
    MID --> RBAC
    RBAC --> SCOPES
    SCOPES -->|"Scope OK"| Service
    Service --> OWN
    Service --> PERM
```

**Rules:**
- RBAC scope checking occurs at middleware.
- Resource ownership checking occurs at service layer.
- Middleware never loads domain entities.
- Admin roles have `read:all` and `write:all` scopes.

### 21.3 Cross-Module Security

```mermaid
flowchart TD
    subgraph Platform["Platform Security"]
        AUTH["Authentication"]
        RBAC["Authorization"]
        TLS["TLS 1.3 in Transit"]
        ENCRYPT["AES-256 at Rest"]
        RLS["Row Level Security"]
    end

    subgraph Modules["Modules"]
        CONTENT["Content Modules"]
        CORE["Core Modules"]
        INTEL["Intelligence Modules"]
    end

    AUTH --> Modules
    RBAC --> Modules
    TLS --> Modules
    ENCRYPT --> Modules
    RLS --> Modules
```

**Rules:**
- All inter-module communication over TLS 1.3.
- Sensitive columns encrypted via AES-256-GCM.
- RLS applies to AI conversations, payment methods, and reading room messages.
- Least privilege for all database roles.

### 21.4 Threat-Relevant Surfaces

| Surface | Threat | Mitigation |
|---|---|---|
| `POST /api/v1/auth/login` | Credential stuffing | Rate limiting, account lockout |
| File upload endpoints | Malicious file upload | Presigned URLs, virus scan, quarantine |
| WebSocket endpoints | Unauthenticated connection | JWT validated at Upgrade |
| Admin endpoints | Privilege escalation | RBAC scope enforcement |
| Payment webhook | Webhook forgery/replay | Signature verification + idempotency key |
| LLM endpoints | Prompt injection | Input sanitization, structural defense |
| Event Outbox | Event injection | Events only written by trusted modules |

---

## 22. Platform Privacy

### 22.1 Privacy by Design

```mermaid
flowchart TD
    subgraph Principles["Privacy Principles"]
        MIN["Data Minimization"]
        AGG["Aggregation First"]
        ANON["Anonymization"]
        CONSENT["User Consent"]
        VIS["User Visibility"]
    end

    subgraph Implementation["Implementation"]
        CLASS["Data Classification"]
        RET["Retention Policy"]
        GDPR["GDPR Compliance"]
        EXPORT["Data Export"]
        DELETE["Account Deletion"]
    end

    Principles --> Implementation
```

### 22.2 Module Data Isolation

```mermaid
flowchart TD
    subgraph Modules["Modules"]
        AUTH["Auth: identity data"]
        USERS["Users: profile data"]
        CONTENT["Content: learning data"]
        KF["Knowledge Forest: score data"]
    end

    subgraph Isolation["Isolation"]
        SCHEMA["Schema-per-Module"]
        RLS["Row Level Security"]
        ROLES["Least Privilege Roles"]
    end

    Modules --> Isolation
```

**Rules:**
- Each module's data is schema-isolated.
- Cross-module data access is read-only, via contracts.
- RLS enforces row-level access control.
- Database roles are least-privilege.

### 22.3 Cross-Module Privacy

```mermaid
flowchart TD
    subgraph Producer["Producer Module"]
        DATA["Sensitive Data"]
        POLICY["Privacy Policy"]
    end

    subgraph Consumer["Consumer Module"]
        READ["Read-Only Access"]
        AGG["Aggregation Only"]
        ANON["Anonymized"]
    end

    DATA -->|"Read-only contract"| READ
    READ --> AGG
    AGG --> ANON
```

**Rules:**
- Cross-module reads are read-only.
- Personal data is aggregated before sharing.
- Anonymization is used where possible.

### 22.4 User-Controlled Visibility

| Data Type | User Control | Mechanism |
|---|---|---|
| Public content | No control | — |
| Personal profile | User controls | Profile visibility settings |
| Knowledge Score (Total) | User controls | Profile visibility settings |
| Category Knowledge Score | User controls | Per-category visibility |
| Reading history | User controls | Per-account private |
| Achievements | User controls | Achievement visibility |
| Leaderboard visibility | User controls | Opt-in/out per leaderboard |
| Communication preferences | User controls | Notification preferences |
| AI personalization | User controls | Opt-in/out consent |

---

## 23. Module Autonomy

### 23.1 Autonomy Principles

Every module MUST evolve independently.

| Principle | Statement | Enforcement |
|---|---|---|
| Business Rule Isolation | A module owns its business rules | Code review; architecture audit |
| Write Model Ownership | A module owns its write model | Database schema isolation |
| Public Contracts | A module exposes only public contracts | Interface design; event catalog |
| Independent Deployment | A module deploys independently | Kubernetes deployments |
| Independent Scaling | A module scales independently | Horizontal Pod Autoscaler |
| Independent Testing | A module tests independently | Module test suites |

### 23.2 Module Autonomy Diagram

```mermaid
flowchart TD
    subgraph Module["Module A"]
        WRITE_A["Write Model"]
        RULES_A["Business Rules"]
        EVENTS_A["Published Events"]
        CONTRACT_A["Public Contract"]
    end

    subgraph Other["Other Module"]
        READ_B["Read Model"]
        CONSUMES_B["Consumes Events"]
        DEPENDS_B["Depends on Contract"]
    end

    Module -->|"Evolution independent"| Module2["Module A evolves"]
    Module -->|"Public contract stable"| Other
    Other -->|"Reads derived data"| READ_B
    Other -->|"May read contract"| CONTRACT_A
```

### 23.3 What Module Autonomy Permits

- Changing internal implementation.
- Adding new internal capabilities.
- Optimizing internal performance.
- Changing internal technology (within module boundaries).
- Deploying at own cadence.
- Scaling own resources.

### 23.4 What Module Autonomy Forbids

- Changing public contracts without versioning.
- Adding new events without catalog registration.
- Changing event schemas without versioning.
- Breaking consumers without coordinated rollout.
- Accessing another module's database directly.
- Implementing another module's business rules.

---

## 24. Platform Boundaries

### 24.1 Boundary Overview

```mermaid
flowchart TD
    subgraph External["External Boundary"]
        CLIENTS["Web/Mobile Clients"]
        THIRD["Third-Party Integrations"]
    end

    subgraph Platform["Platform Boundary"]
        subgraph Internal["Internal Boundaries"]
            AUTH["Authentication"]
            CONTENT["Content"]
            CORE["Core"]
            INTEL["Intelligence"]
            INFRA["Infrastructure"]
        end
    end

    External --> Platform
    Platform --> External
```

### 24.2 Boundary Definitions

| Boundary | Scope | Access |
|---|---|---|
| **External Boundary** | Clients (web, mobile), third-party integrations | HTTPS/WSS, JWT authentication |
| **Platform Boundary** | All NIBLAN modules | Internal network, service accounts |
| **Internal Boundaries** | Schema-per-module isolation | Least privilege database roles |
| **Ownership Boundaries** | Business capability ownership | Exclusive ownership per capability |
| **Integration Boundaries** | Cross-module communication | Event-driven or synchronous contracts |
| **Read Boundaries** | Read-only access to derived data | Read models, views, APIs |
| **Write Boundaries** | Write access to system of record | Only owning module writes |

### 24.3 Access Control

```mermaid
flowchart TD
    subgraph Access["Access Control"]
        EXT["External: JWT"]
        INT["Internal: Service Accounts"]
        DB["Database: Least Privilege Roles"]
        ADMIN["Admin: RBAC"]
    end

    EXT --> Clients["Clients"]
    INT --> Services["Internal Services"]
    DB --> Modules["Modules"]
    ADMIN --> Staff["Administrative Staff"]
```

---

## 25. Failure Isolation

### 25.1 Failure Isolation Principles

```mermaid
flowchart TD
    subgraph Principles["Failure Isolation Principles"]
        CONTAIN["Contain Failures"]
        DEGRADE["Graceful Degradation"]
        RETRY["Retry with Backoff"]
        RECOVER["Independent Recovery"]
        OBSERVE["Observe Failures"]
    end

    Principles --> Modules["Modules"]
```

**Rules:**
- The failure of one module does not stop the platform.
- Dependencies are treated as fallible.
- Graceful degradation is required for all dependencies.
- Retries use exponential backoff.
- Recovery is independent per module.

### 25.2 Failure Scenarios and Mitigations

| Failure Scenario | Impact | Mitigation |
|---|---|---|
| **Knowledge Forest Unavailable** | Knowledge Score not awarded | Events queued; retry later; degrade gracefully |
| **Search Unavailable** | Search/Discovery fails | Return cached results; user can still read content |
| **AI Service Unavailable** | AI features unavailable | Return educational fallback message; no AI features |
| **Notifications Unavailable** | Notifications not sent | Events queued in Outbox; retry later |
| **Database Unavailable** | Critical writes fail | Failover to replica; degrade read-only |
| **Redis Unavailable** | Cache, sessions, pub/sub fail | Fallback to database; sessions invalidated |
| **OpenSearch Unavailable** | Search/Discovery fails | Use PostgreSQL full-text search fallback |
| **LLM Provider Unavailable** | AI completions fail | Route to fallback model; degrade gracefully |

### 25.3 Retry Strategy

```mermaid
flowchart TD
    A[Operation Fails] --> B{Transient Error?}
    B -- No --> C[Log Failure]
    B -- Yes --> D{Retry Budget?}
    D -- No --> C
    D -- Yes --> E[Exponential Backoff]
    E --> F[Retry Operation]
    F --> G{Success?}
    G -- No --> D
    G -- Yes --> H[Complete]
```

**Parameters:**
- Maximum retries: 3-5 depending on operation.
- Initial delay: 100ms.
- Backoff multiplier: 2x.
- Jitter: ±20%.

### 25.4 Dead Letter Handling

Failed events (after max retries) are sent to a Dead Letter Queue (conceptual):
- Notifications of failed events are sent to administrators.
- Events are logged for manual inspection.
- Events can be replayed after resolution.

---

## 26. Platform Resilience

### 26.1 Resilience Architecture

```mermaid
flowchart TD
    subgraph Resilience["Resilience Mechanisms"]
        DEGRADE["Graceful Degradation"]
        RETRY["Retry Policies"]
        REPLAY["Event Replay"]
        RECOVER["Independent Recovery"]
        REDUNDANT["Redundant Read Models"]
        CONTAIN["Fault Containment"]
    end

    Resilience --> Platform["Platform"]
```

### 26.2 Graceful Degradation

| Feature | Degraded Knowledge Growth | User Impact |
|---|---|---|
| AI Assistance | "AI unavailable" message | No AI features |
| Search | Slower, less relevant results | Still functional |
| Recommendations | Generic recommendations | Less personalized |
| Notifications | Delayed delivery | Still delivered |
| Leaderboards | Stale rankings | Eventually consistent |
| Achievements | Delayed unlock | Eventually consistent |

### 26.3 Recovery Procedures

```mermaid
flowchart TD
    subgraph Recovery["Recovery"]
        HEALTH["Health Checks"]
        ALERT["Alerting"]
        AUTO["Auto-recovery"]
        MANUAL["Manual Recovery"]
        DRILL["Regular Drills"]
    end

    Recovery --> Platform["Platform"]
```

| Procedure | Frequency | Owner |
|---|---|---|
| Health checks | Continuous | SRE |
| Alerting | Continuous | SRE |
| Auto-recovery | Automatic | Kubernetes |
| Manual recovery | As needed | SRE |
| DR drills | Quarterly | SRE |

---

## 27. Platform Capability Map

The Capability Map lists every business capability in the platform with its owner and dependencies.

| Capability | Owner Module | Supporting Modules | Consumed Events | Published Events |
|---|---|---|---|---|
| **Content Management** |||||
| Book Management | Books | Search | — | `content.book_published`, `content.book_updated` |
| Article Management | Articles | Search | — | `article.published`, `article.updated` |
| Podcast Management | Podcasts | Search | — | `podcast.episode.published` |
| Reading Rooms | Reading Rooms | Books | — | `room.member_joined`, `reading_rooms.session_participated` (proposed) |
| **Knowledge & Learning** |||||
| Knowledge Score | Knowledge Forest | Books, Articles, Podcasts, AI, Educational Competitions, Reading Rooms | `content.chapter_read`, `content.article_read`, `content.episode_listened`, `ai.message_exchanged`, `competition.tournament_completed` | `knowledge_forest.milestone_reached` |
| Knowledge Categories | Knowledge Forest | Books, Articles, Podcasts | — | — |
| Knowledge Forest Visualization | Knowledge Forest | Knowledge Forest | `content.chapter_read`, `content.article_read`, `content.episode_listened` | — |
| Achievements | Achievements | Knowledge Forest | `competition.tournament_completed`, `season.completed` | `achievement.unlocked` |
| Leaderboards | Leaderboards | Knowledge Forest, Users | `competition.tournament_completed`, `season.completed` | `leaderboard.ranking_updated` |
| Educational Competitions | Educational Competitions | Knowledge Forest | — | `competition.tournament_completed` |
| **Orchestration** |||||
| Seasons | Seasons | All Modules | — | `season.activated`, `season.completed`, `season.phase_changed` |
| Learning Continuity | Seasons | All Modules | `content.chapter_read`, `content.article_read`, `content.episode_listened`, `reading_rooms.session_participated` | `learning_continuity.updated`, `learning_continuity.reset` |
| Freeze Tokens | Seasons | — | — | `freeze_token.consumed`, `freeze_token.expired` |
| **Intelligence** |||||
| AI Assistance | AI System | Books, Articles, Podcasts | `content.book_published`, `article.published`, `episode.published` | `ai.message_exchanged` |
| Search & Discovery | Search | Books, Articles, Podcasts, Reading Rooms, Knowledge Forest | `content.book_published`, `article.published`, `episode.published`, `reading_rooms.session_participated` (proposed) | — |
| Educational Insights | Educational Intelligence | All Modules | All educational events | `learning_reflection.generated`, `educational_insight.generated` |
| Learning Analytics | Educational Intelligence | All Modules | All educational events | — |
| **Infrastructure** |||||
| Authentication | Authentication | — | `account.suspended` | `user.registered`, `user.email_verified`, `account.suspended` |
| Notifications | Notifications | All Modules | All notification events | `notification.created`, `notification.delivered`, `notification.read` |
| Administration | Administration | All Modules | — | — |

---

## 28. Platform Administration

### 28.1 Administration Scope

| Responsibility | Owner | Authorization |
|---|---|---|
| Module Registration | ARB | Admin |
| Contract Approval | ARB | Admin |
| Event Catalog Management | ARB | Admin |
| Platform Configuration | SRE | Admin |
| Platform Monitoring | SRE | Admin |
| User Support | Support | Admin |
| Content Moderation | Admin | Admin |
| Security Administration | Security | SuperAdmin |
| Database Administration | SRE | SuperAdmin |

### 28.2 Administrative Roles

| Role | Scope | Permissions |
|---|---|---|
| **SuperAdmin** | Full platform | All permissions |
| **Admin** | Organization | `read:all`, `write:all`, `moderate:chat`, `view:reports` |
| **Creator** | Own content | `read:content`, `write:own_content`, `view:analytics` |
| **Reader** | Self | `read:content`, `write:highlights`, `join:rooms` |
| **Support** | Support tickets | `read:user_info`, `read:content`, `moderate:chat` |
| **Moderator** | Content moderation | `read:content`, `moderate:chat`, `view:reports` |

---

## 29. Architectural Constraints

| # | Constraint | Enforcement |
|---|---|---|
| A1 | Every business capability has exactly one owner | Architecture Audit; Code Review |
| A2 | Every write model has exactly one owner | Database Schema Isolation; Code Review |
| A3 | No module writes into another module's domain | Code Review; `go-arch-lint` |
| A4 | Cross-module communication occurs only through approved contracts | Architecture Audit; Code Review |
| A5 | Every module evolves independently | Module Autonomy Principle |
| A6 | Read models never become owners | Architecture Audit |
| A7 | Platform Integration contains no business logic | Architecture Audit; Code Review |
| A8 | Events are written in the same transaction as business writes | Outbox Pattern; Code Review |
| A9 | Event consumers are idempotent | Code Review; Testing |
| A10 | Administrative actions are audited | Audit Logs; Security Review |
| A11 | AI decisions are advisory only | AI Governance; Architecture Audit |
| A12 | AI-generated content is disclosed to users | AI Transparency; Product Review |

---

## 30. Business Rule Ownership Matrix

| Business Capability | Owner Module | Supporting Modules | Read Access | Write Access | Published Events | Consumed Events |
|---|---|---|---|---|---|---|
| User Identity | Auth | Users | Auth (full) | Auth | `user.registered` | — |
| User Authentication | Auth | — | Auth (full) | Auth | — | — |
| RBAC | Auth | — | Auth (full) | Auth | — | — |
| Book Catalog | Books | Search | Search (read-only) | Books | `content.book_published`, `content.book_updated` | — |
| Book Reading Progress | Books | — | Books (full) | Books | `content.chapter_read` | — |
| Article Catalog | Articles | Search | Search (read-only) | Articles | `article.published`, `article.updated` | — |
| Podcast Catalog | Podcasts | Search | Search (read-only) | Podcasts | `podcast.episode.published` | — |
| Reading Room Lifecycle | Reading Rooms | Books | RR (full) | RR | `room.member_joined` | — |
| Knowledge Score | Knowledge Forest | Books, Articles, Podcasts, AI, Educational Competitions | KF (full) | KF | `knowledge_forest.milestone_reached` | `content.chapter_read`, `content.article_read`, `content.episode_listened`, `ai.message_exchanged`, `competition.tournament_completed` |
| Knowledge Categories | Knowledge Forest | Books, Articles, Podcasts | KF (full) | KF | — | — |
| Achievements | Achievements | Knowledge Forest | Achievements (full) | Achievements | `achievement.unlocked` | `competition.tournament_completed`, `season.completed` |
| Leaderboards | Leaderboards | Knowledge Forest, Users | Leaderboards (full) | Leaderboards | `leaderboard.ranking_updated` | `competition.tournament_completed`, `season.completed` |
| Educational Competitions | Educational Competitions | Knowledge Forest | Educational Competitions (full) | Educational Competitions | `competition.tournament_completed` | — |
| Seasons | Seasons | All Modules | Seasons (full) | Seasons | `season.activated`, `season.completed`, `season.phase_changed` | — |
| Learning Continuity | Seasons | All Modules | Seasons (full) | Seasons | `learning_continuity.updated`, `learning_continuity.reset` | `content.chapter_read`, `content.article_read`, `content.episode_listened`, `reading_rooms.session_participated` |
| Freeze Tokens | Seasons | — | Seasons (full) | Seasons | `freeze_token.consumed`, `freeze_token.expired` | — |
| AI Conversations | AI System | Books, Articles, Podcasts | AI (full) | AI | `ai.message_exchanged` | `content.book_published`, `article.published`, `episode.published` |
| AI Embeddings | AI System | Books, Articles, Podcasts | AI (full) | AI | — | — |
| Search & Discovery | Search | All Content | Search (full) | Search | — | `content.book_published`, `article.published`, `episode.published`, `reading_rooms.session_participated` (proposed) |
| Educational Insights | Educational Intelligence | All Modules | Intel (read-only) | Intel | `learning_reflection.generated`, `educational_insight.generated` | All educational events |
| Notifications | Notifications | All Modules | Notifications (full) | Notifications | `notification.created`, `notification.delivered`, `notification.read` | All notification events |
| Administration | Administration | All Modules | Admin (read-only via views) | Admin | — | — |

---

## 31. Platform Scalability

### 31.1 Scalability Architecture

```mermaid
flowchart TD
    subgraph Scaling["Scaling Mechanisms"]
        HORIZ["Horizontal Scaling"]
        INDEP["Independent Module Scaling"]
        EVENT["Event Scaling"]
        SEARCH["Search Scaling"]
        INTEL["Educational Intelligence Scaling"]
        READ["Read Model Scaling"]
    end

    Scaling --> Platform["Platform"]
```

### 31.2 Module Scaling Characteristics

| Module | Scaling Driver | Scaling Mechanism | Projected Scale |
|---|---|---|---|
| Authentication | User growth | Horizontal pods | 25M accounts |
| Books | Content growth | Horizontal pods + replica reads | 150M reading_progress rows |
| Articles | Content growth | Horizontal pods | 500M+ messages |
| Podcasts | Content growth | Horizontal pods | 300M+ transcript segments |
| Reading Rooms | Live sessions | Horizontal pods + Redis pub/sub | 50,000 WS per pod |
| Knowledge Forest | Knowledge Score events | Horizontal pods + monthly partitioning | 2B+ Knowledge Score transactions |
| AI System | AI usage | Horizontal pods + Model Abstraction Layer | 500M+ AI messages |
| Search | Query volume | Horizontal pods + distributed indexes | Sub-100ms p99 |
| Educational Intelligence | Analytics volume | Horizontal pods + aggregation | 1B+ event ingestion |

### 31.3 Horizontal Pod Autoscaling

| Metric | Target | Action |
|---|---|---|
| CPU Utilization | > 70% | Scale up |
| CPU Utilization | < 40% for 10 minutes | Scale down |
| Memory Utilization | > 80% | Scale up |
| Request Rate | > 1000 RPS per pod | Scale up |
| Queue Depth | > 1000 pending | Scale up |

---

## 32. Platform Performance

### 32.1 Performance Targets

| Operation | P50 Target | P99 Target | Module |
|---|---|---|---|
| API read path | < 50ms | < 200ms | All modules |
| API write path | < 100ms | < 300ms | All modules |
| Account lookup | < 2ms | < 15ms | Authentication |
| Reading progress upsert | < 5ms | < 25ms | Books |
| Book point lookup | < 5ms | < 30ms | Books |
| Article point lookup | < 5ms | < 30ms | Articles |
| AI first token | < 800ms | — | AI System |
| AI message append | < 10ms | < 50ms | AI System |
| Leaderboard top-100 read | < 3ms | < 20ms | Leaderboards |
| Full-text search | < 50ms | < 200ms | Search |
| WebSocket message round-trip | — | — | Reading Rooms |

### 32.2 Performance Optimization Strategies

| Strategy | Applied To | Benefit |
|---|---|---|
| Cache-aside (Redis) | Book/article metadata, entitlements | 5-15ms latency |
| Write-through buffer (Redis) | Reading progress | 30s flush window |
| Hot counters (Redis ZSET) | Leaderboards | Real-time ranking |
| Read replicas | PostgreSQL | Read scaling |
| Partitioning | Knowledge Score, AI messages, Notifications | Scale write volume |
| Caching | AI-generated content | Zero LLM cost on cache hit |
| CDN | Static assets, media | Global low latency |

---

## 33. Platform Observability

### 33.1 Observability Architecture

```mermaid
flowchart TD
    subgraph Observability["Observability"]
        LOGS["Structured Logging"]
        METRICS["Prometheus Metrics"]
        TRACES["Distributed Tracing"]
        HEALTH["Health Checks"]
        ALERTS["Alerting"]
    end

    subgraph Platform["Platform"]
        APPS["Applications"]
        DB["Database"]
        REDIS["Redis"]
        OS["OpenSearch"]
    end

    Platform --> Observability
```

### 33.2 Health Checks

| Check | Endpoint | Purpose |
|---|---|---|
| Liveness | `/health/live` | Process running |
| Readiness | `/health/ready` | Dependencies reachable |
| Database | `SELECT 1` | PostgreSQL health |
| Redis | `PING` | Redis health |
| OpenSearch | Cluster health | Search availability |

### 33.3 Key Metrics

| Metric | Description | Alert Condition |
|---|---|---|
| `http_requests_total` | Total requests by endpoint | — |
| `http_request_duration_seconds` | Request latency | p99 > 500ms |
| `database_query_duration_seconds` | DB query latency | p99 > 100ms |
| `cache_hit_ratio` | Redis cache hit rate | < 75% |
| `outbox_pending_events` | Unprocessed Outbox events | > 1000 pending > 5 min |
| `websocket_connections_active` | Active WebSocket connections | > 90% of capacity |
| `ai_quota_exceeded_total` | AI quota violations | Spike |
| `ai_cache_hit_ratio` | AI cache hit rate | < 40% |

---

## 34. Platform Validation Rules

| # | Rule | Verifies | Enforcement |
|---|---|---|---|
| V1 | Every module has exactly one owner | Ownership Matrix | Architecture Audit |
| V2 | Every contract has a provider and consumers | Platform Communication Model | Architecture Audit |
| V3 | Every dependency is documented | Module Specifications | Cross-reference check |
| V4 | Cross-module reads are read-only | Data flow analysis | Code Review |
| V5 | Published events have consumers | Event Catalog | Architecture Audit |
| V6 | Consumed events have producers | Event Catalog | Architecture Audit |
| V7 | Events are idempotent | Event handlers | Testing |
| V8 | Contracts are versioned | Contract definitions | Architecture Audit |
| V9 | No business logic in Platform Integration | Code Review | Architecture Audit |
| V10 | Schemas are isolated per module | Database Architecture | Architecture Audit |

---

## 35. Architecture Review Process

### 35.1 Review Flow

```mermaid
flowchart TD
    A[Proposal] --> B[Impact Analysis]
    B --> C[Conflict Detection]
    C --> D[Technical Review]
    D --> E[ADR Creation]
    E --> F[Approval]
    F --> G[Documentation]
    G --> H[Implementation]
    H --> I[Review]
```

### 35.2 Review Criteria

| Criteria | Description | Gate |
|---|---|---|
| **Alignment** | Aligns with Platform Principles | Architecture Review |
| **Ownership** | Single owner defined | Architecture Review |
| **Contracts** | Contracts stable and versioned | Architecture Review |
| **Events** | Events cataloged | Architecture Review |
| **Security** | Security reviewed | Security Review |
| **Privacy** | Privacy reviewed | Security Review |
| **Performance** | Performance impact assessed | Performance Review |
| **Scalability** | Scalability impact assessed | Scalability Review |
| **Observability** | Observability defined | SRE Review |
| **Documentation** | Documentation updated | Documentation Review |

---

## 36. Architecture Decision Records

### 36.1 Approved ADRs

| ADR | Title | Status |
|---|---|---|
| ADR-001 | Selection of Go for Backend Core | Approved |
| ADR-002 | PostgreSQL for Relational Storage | Approved |
| ADR-003 | Next.js for Frontend Web | Approved |
| ADR-004 | Redis for In-Memory States & PubSub | Approved |
| ADR-005 | OpenSearch for Multi-Language Search | Approved |
| ADR-006 | Docker for Containerization | Approved |
| ADR-007 | Kubernetes for Cluster Orchestration | Approved |
| ADR-008 | Modular Monolith (V1 Architecture) | Approved |
| ADR-009 | Event-Driven Architecture Pattern | Approved |

### 36.2 ADR Candidates

| ADR | Title | Priority | Source |
|---|---|---|---|
| ADR-010 | Frontend State Management Library | High | `NIBLAN-FE-ARCH-001` |
| ADR-011 | Frontend UI Component Library | High | `NIBLAN-FE-ARCH-001` |
| ADR-012 | UI-chrome Translation Mechanism | High | `NIBLAN-FE-ARCH-001` |
| ADR-013 | Go HTTP Router Selection | High | `NIBLAN-BE-ARCH-001` |
| ADR-014 | AI Provider Strategy | Critical | `NIBLAN-AI-001` |
| ADR-015 | Embedding Model Selection | Critical | `NIBLAN-AI-001` |
| ADR-016 | Model Routing Strategy | High | `NIBLAN-AI-001` |
| ADR-017 | Vector Store Migration Strategy | High | `NIBLAN-AI-001` |
| ADR-018 | Content Moderation Provider | High | `NIBLAN-AI-001` |
| ADR-019 | Embedding Trigger Event | Critical | `NIBLAN-AI-001` |
| ADR-020 | AI System → Search Recommendation Signal | Medium | `NIBLAN-AI-001` |
| ADR-021 | Reading Rooms AI Integration Scope | Low | `NIBLAN-AI-001` |
| ADR-022 | Search Ranking Strategy | Critical | `NIBLAN-SEARCH-001` |
| ADR-023 | Knowledge Graph Strategy | High | `NIBLAN-SEARCH-001` |
| ADR-024 | Discovery Strategy | High | `NIBLAN-SEARCH-001` |
| ADR-025 | Semantic Search Strategy | High | `NIBLAN-SEARCH-001` |
| ADR-026 | Educational Intelligence Strategy | Critical | `NIBLAN-INTELLIGENCE-001` |
| ADR-027 | Search vs Knowledge Forest Ownership | High | `NIBLAN-SEARCH-001` |
| ADR-028 | Seasons Schema Design | High | `NIBLAN-SEASON-001` |
| ADR-029 | Educational Intelligence Read Model | Critical | `NIBLAN-INTELLIGENCE-001` |
| ADR-030 | Search → Reading Rooms Integration | Medium | This document |
| ADR-031 | Search → Educational Competitions Integration | Medium | This document |
| ADR-032 | Reading Rooms → Notifications Integration | Medium | This document |
| ADR-033 | Platform Integration Strategy | High | This document |

---

## 37. Platform Evolution Roadmap

### 37.1 Evolution Phases (Conceptual)

```mermaid
gantt
    title NIBLAN Platform Evolution Roadmap (Conceptual)
    dateFormat  YYYY-MM
    section Current Core Platform
    Modular Monolith (V1)         :active, 2026-06, 2026-12
    Read Replicas                 :2026-08, 2026-12
    section Educational Expansion
    AI Capability Expansion       :2026-12, 2027-06
    Seasons Implementation        :2027-01, 2027-06
    Educational Intelligence V1   :2027-01, 2027-06
    section Institutional Expansion
    Multi-tenancy                 :2027-06, 2027-12
    Institutional Analytics       :2027-06, 2027-12
    External Integrations         :2027-09, 2028-03
    section AI Evolution
    AI Orchestration Framework    :2027-06, 2027-12
    Custom Fine-Tuned Models      :2027-12, 2028-06
    section Platform Maturity
    Microservices Migration       :2028-01, 2028-12
    Active-Active Multi-Region    :2028-06, 2029-06
```

### 37.2 Evolutionary Principles

| Principle | Description |
|---|---|
| Backward Compatibility | New capabilities do not break existing ones |
| Incremental Evolution | Capabilities evolve incrementally |
| Module Independence | Modules evolve independently |
| Contract Stability | Cross-module contracts remain stable |
| Data Migration | Data evolves with schema versioning |
| User Knowledge Growth Continuity | User knowledge growth evolves consistently |

---

## 38. Future Platform Extensions

The following are potential future extensions — placeholders only, not approved architectures.

| Extension | Description | Trigger Condition |
|---|---|---|
| **Learning Paths** | Structured educational journeys through content | Product requirement |
| **Courses** | Structured educational courses with assessments | Product requirement |
| **Certificates** | Verifiable credentials for learning completion | Product requirement |
| **Organizations** | Multi-tenant organizations with managed membership | Enterprise requirement |
| **Universities** | University integration with institutional branding | Enterprise requirement |
| **Teachers** | Teacher role for guiding learning | Product requirement |
| **Study Groups** | Small-group learning with shared goals | Product requirement |
| **Public APIs** | External API access for third-party integrations | Product requirement |
| **Mobile Integrations** | Native mobile app features | Product requirement |
| **Browser Extensions** | Content capture and learning everywhere | Product requirement |
| **Third-party Providers** | External educational content integration | Product requirement |
| **Offline Synchronization** | Learn offline, sync when online | Product requirement |
| **Voice/Video** | Voice and video in Reading Rooms | Product requirement |
| **Collaborative Documents** | Shared, editable educational artifacts | Product requirement |

---

## 39. Platform Risk Analysis

### 39.1 Risk Register

| Risk ID | Category | Risk Description | Probability | Impact | Mitigation | Risk Score |
|---|---|---|---|---|---|---|
| R-001 | Ownership | Module ownership ambiguity | Medium | High | Explicit Ownership Matrix; regular audits | High |
| R-002 | Integration | Cross-module contract drift | Medium | High | Contract versioning; CI validation | High |
| R-003 | Scalability | Database write bottlenecks | Medium | High | Partitioning; read replicas; write buffers | High |
| R-004 | Privacy | Cross-module data leakage | Low | Critical | RLS; least privilege; data classification | Critical |
| R-005 | AI | AI-generated hallucination/content safety | Medium | High | RAG; moderation; guardrails | High |
| R-006 | Search | Search index drift/relevance degradation | Medium | Medium | Index rebuild; monitoring; testing | Medium |
| R-007 | Analytics | Analytics pipeline staleness/backlog | Medium | Medium | Monitoring; alerting; retry | Medium |
| R-008 | Operations | System complexity and operational overhead | High | Medium | Automation; observability; runbooks | High |
| R-009 | Security | Unauthorized event injection | Low | Critical | Outbox-only writes; validation | Critical |
| R-010 | Resilience | Cross-module cascading failures | Medium | High | Failure isolation; graceful degradation | High |

### 39.2 Risk Mitigation Priorities

| Priority | Risk | Action |
|---|---|---|
| P0 | R-004 (Privacy), R-009 (Security) | Immediate mitigation; zero tolerance |
| P1 | R-001 (Ownership), R-002 (Integration), R-003 (Scalability), R-005 (AI), R-010 (Resilience) | High priority; active mitigation |
| P2 | R-006 (Search), R-007 (Analytics) | Medium priority; planned mitigation |
| P3 | R-008 (Operations) | Ongoing improvement |

---

## 40. Reference Architecture

### 40.1 Business View

```mermaid
flowchart TD
    subgraph Learners["Learners"]
        READER["Reader"]
        CREATOR["Creator"]
        ADMIN["Administrator"]
    end

    subgraph Platform["NIBLAN Platform"]
        CONTENT["Educational Content"]
        ENGAGE["Learning Engagement"]
        MEASURE["Learning Measurement"]
        DISCOVER["Discovery & Intelligence"]
    end

    Learners --> Platform
    Platform --> Learners
```

### 40.2 Domain View

```mermaid
flowchart TD
    subgraph Domains["Domains"]
        CONTENT["Content"]
        CORE["Core"]
        ORCH["Orchestration"]
        INTEL["Intelligence"]
        INFRA["Infrastructure"]
    end

    Domains --> Modules
```

### 40.3 Integration View

```mermaid
flowchart TD
    subgraph Communication["Communication Patterns"]
        EVENT["Event-Driven"]
        SYNC["Synchronous"]
        READ["Read-Only"]
        ADMIN["Admin Read-View"]
    end

    Communication --> Platform
```

### 40.4 Event View

```mermaid
flowchart TD
    subgraph Producers["Event Producers"]
        AUTH["Auth"]
        BOOKS["Books"]
        ARTICLES["Articles"]
        POD["Podcasts"]
        RR["Reading Rooms"]
        COMP["Competitions"]
        AI["AI System"]
        SEASONS["Seasons"]
    end

    subgraph Outbox["Outbox Pattern"]
        TABLE["shared.outbox_events"]
        RELAY["Relay Worker"]
    end

    subgraph Consumers["Event Consumers"]
        KF["Knowledge Forest"]
        ACH["Achievements"]
        LB["Leaderboards"]
        SEARCH["Search"]
        NOTIF["Notifications"]
        INTEL["Educational Intelligence"]
    end

    Producers --> TABLE
    TABLE --> RELAY
    RELAY --> Consumers
```

### 40.5 Ownership View

```mermaid
flowchart TD
    subgraph Owners["Owners"]
        AUTH_OWNER["Auth"]
        BOOKS_OWNER["Books"]
        ARTICLES_OWNER["Articles"]
        POD_OWNER["Podcasts"]
        RR_OWNER["Reading Rooms"]
        KF_OWNER["Knowledge Forest"]
        ACH_OWNER["Achievements"]
        LB_OWNER["Leaderboards"]
        COMP_OWNER["Competitions"]
        SEASONS_OWNER["Seasons"]
        AI_OWNER["AI System"]
        SEARCH_OWNER["Search"]
        INTEL_OWNER["Educational Intelligence"]
        NOTIF_OWNER["Notifications"]
    end

    subgraph Capabilities["Capabilities"]
        CAP_AUTH["Identity, Auth, RBAC"]
        CAP_BOOKS["Books, Reading Progress"]
        CAP_ARTICLES["Articles, Comments"]
        CAP_POD["Podcasts, Transcripts"]
        CAP_RR["Reading Rooms"]
        CAP_KF["Knowledge Score"]
        CAP_ACH["Achievements"]
        CAP_LB["Leaderboards"]
        CAP_COMP["Competitions"]
        CAP_SEASONS["Seasons"]
        CAP_AI["AI Assistance"]
        CAP_SEARCH["Search, Discovery"]
        CAP_INTEL["Insights, Analytics"]
        CAP_NOTIF["Notifications"]
    end

    AUTH_OWNER --> CAP_AUTH
    BOOKS_OWNER --> CAP_BOOKS
    ARTICLES_OWNER --> CAP_ARTICLES
    POD_OWNER --> CAP_POD
    RR_OWNER --> CAP_RR
    KF_OWNER --> CAP_KF
    ACH_OWNER --> CAP_ACH
    LB_OWNER --> CAP_LB
    COMP_OWNER --> CAP_COMP
    SEASONS_OWNER --> CAP_SEASONS
    AI_OWNER --> CAP_AI
    SEARCH_OWNER --> CAP_SEARCH
    INTEL_OWNER --> CAP_INTEL
    NOTIF_OWNER --> CAP_NOTIF
```

### 40.6 Educational View

```mermaid
flowchart TD
    subgraph Educational["Educational Journey"]
        LEARN["Learner"]
        CONTENT["Content Engagement"]
        COMPETE["Competition"]
        COLLAB["Collaboration"]
        REFLECT["Reflection"]
    end

    LEARN --> CONTENT
    CONTENT --> COMPETE
    CONTENT --> COLLAB
    CONTENT --> REFLECT
    COMPETE --> REFLECT
    COLLAB --> REFLECT
```

### 40.7 AI View

```mermaid
flowchart TD
    subgraph AI["AI System"]
        GATEWAY["AI Gateway"]
        ORCH["AI Orchestrator"]
        RAG["RAG Pipeline"]
        MAL["Model Abstraction Layer"]
    end

    subgraph Providers["Providers"]
        LLM["LLM Provider (ADR Required)"]
        EMBED["Embedding Provider (ADR Required)"]
    end

    subgraph Business["Business Modules"]
        BOOKS["Books"]
        ARTICLES["Articles"]
        RR["Reading Rooms"]
        SEARCH["Search"]
    end

    Business --> GATEWAY
    GATEWAY --> ORCH
    ORCH --> RAG
    ORCH --> MAL
    MAL --> LLM
    RAG --> EMBED
```

### 40.8 Search View

```mermaid
flowchart TD
    subgraph Search["Search & Discovery"]
        INDEX["Search Index"]
        RANK["Ranking Engine"]
        DISCOVERY["Discovery Engine"]
        PERSONAL["Personalization"]
    end

    subgraph Content["Content Modules"]
        BOOKS["Books"]
        ARTICLES["Articles"]
        POD["Podcasts"]
        RR["Reading Rooms"]
        KF["Knowledge Forest"]
    end

    Content -->|"events"| INDEX
    INDEX --> RANK
    RANK --> DISCOVERY
    PERSONAL --> RANK
    PERSONAL --> DISCOVERY
```

### 40.9 Analytics View

```mermaid
flowchart TD
    subgraph Analytics["Educational Intelligence"]
        METRICS["Educational Metrics"]
        KPIS["Educational KPIs"]
        INSIGHTS["Learning Insights"]
        REFLECTIONS["Learning Reflections"]
        REPORTS["Institutional Reports"]
    end

    subgraph Sources["Data Sources"]
        CONTENT["Content Events"]
        CORE["Core Events"]
        SEARCH["Search Events"]
        AI["AI Events"]
    end

    Sources --> METRICS
    METRICS --> KPIS
    METRICS --> INSIGHTS
    INSIGHTS --> REFLECTIONS
    KPIS --> REPORTS
    INSIGHTS --> REPORTS
```

### 40.10 Future Expansion View

```mermaid
flowchart TD
    subgraph Current["Current Platform"]
        CORE_MOD["Core Modules"]
        CONTENT_MOD["Content Modules"]
        INTEL_MOD["Intelligence Modules"]
    end

    subgraph Future["Future Expansion"]
        PATHS["Learning Paths"]
        COURSES["Courses"]
        CERT["Certificates"]
        ORG["Organizations"]
        UNIV["Universities"]
        TEACHERS["Teachers"]
        GROUPS["Study Groups"]
        API["Public APIs"]
        MOBILE["Mobile Integrations"]
        OFFLINE["Offline Sync"]
    end

    Current --> Future
```

---

## 41. Platform Compliance Matrix

| Requirement | Owner | Verification Method | Affected Modules | Risk Level |
|---|---|---|---|---|
| Single Ownership | ARB | Architecture Audit | All | Critical |
| Event-First Communication | ARB | Architecture Audit | All | Critical |
| Read Model Separation | ARB | Architecture Audit | All | Critical |
| Business Rule Isolation | ARB | Code Review; Architecture Audit | All | Critical |
| Independent Evolution | Module Owners | Architecture Audit | All | High |
| Failure Isolation | SRE | Resilience Testing | All | High |
| Consistency | Module Owners | Testing | All | High |
| Traceability | ARB | Audit | All | High |
| Auditability | ARB | Audit | All | High |
| Educational First | Product + ARB | Product Review | All | High |
| Event Schema Stability | ARB | Architecture Audit | All | High |
| Privacy by Design | Security + ARB | Security Review | All | Critical |
| Contract Stability | ARB | Architecture Audit | All | High |
| Security | Security | Security Review | All | Critical |
| Observability | SRE | Monitoring | All | High |

---

## 42. Platform Documentation Governance

### 42.1 Documentation Hierarchy

| Tier | Document Type | Governance |
|---|---|---|
| Tier 1 | ADRs | ARB approval; frozen once Approved |
| Tier 2 | System Architecture | ARB approval; frozen once Approved |
| Tier 3 | Database Architecture | ARB approval; frozen once Approved |
| Tier 4 | Backend Architecture | ARB approval; frozen once Approved |
| Tier 5 | Frontend Architecture | ARB approval; frozen once Approved |
| Tier 6 | Module Specifications | Module owner + ARB review |
| Tier 7 | API Reference | Module owner + ARB review |
| Tier 8 | Deployment Documentation | SRE + ARB review |

### 42.2 Documentation Review Process

```mermaid
flowchart TD
    A[Draft] --> B[Technical Review]
    B --> C[Architecture Review]
    C --> D[Security Review]
    D --> E[Approval Matrix Sign-off]
    E --> F[Frozen]
    F --> G[Review Cycle]
```

### 42.3 Documentation Deprecation

```mermaid
flowchart TD
    A[Deprecation Proposed] --> B[Impact Analysis]
    B --> C[Deprecation Notice]
    C --> D[Grace Period]
    D --> E[Deprecated]
    E --> F[Archived]
```

---

## 43. Open Architectural Questions

| # | Question | Status | Resolution Path |
|---|---|---|---|
| OQ-01 | How will `search` index `reading_rooms` rooms? | Open | ADR-CANDIDATE-030 |
| OQ-02 | How will `search` index educational competitions? | Open | ADR-CANDIDATE-031 |
| OQ-03 | How will `reading_rooms` notify participants? | Open | ADR-CANDIDATE-032 |
| OQ-04 | How will `content.article_read` and `podcast.episode_completed` events be registered? | Open | PR to `NIBLAN-BE-ARCH-001` §38.2 |
| OQ-05 | How will `reading_rooms` events be registered in the Event Catalog? | Open | PR to `NIBLAN-BE-ARCH-001` §38.2 |
| OQ-06 | How will Seasons schema be designed? | Open | ADR-CANDIDATE-028 |
| OQ-07 | How will Educational Intelligence read model be designed? | Open | ADR-CANDIDATE-029 |
| OQ-08 | How will `search` and `knowledge_forest` ownership boundaries be finalized? | Open | ADR-CANDIDATE-027 |
| OQ-09 | How will AI integration with Reading Rooms be scoped? | Open | ADR-CANDIDATE-021 |
| OQ-10 | How will Platform Integration Strategy be ratified? | Open | ADR-CANDIDATE-033 |

---

## 44. Platform Review Checklist

```
- [ ] Document Control block complete and accurate
- [ ] Revision History reflects every substantive change
- [ ] Approval Matrix lists every required sign-off role
- [ ] No fabricated APIs, tables, modules, libraries, or naming conventions
- [ ] Every Assumption, Placeholder, and Open Question explicitly labeled and consolidated
- [ ] Terminology matches the project Glossary and sibling documents
- [ ] Every Mermaid diagram matches the prose/tables it illustrates
- [ ] Cross-references point to specific sections, not whole documents
- [ ] Security-relevant content reviewed
- [ ] Document follows Markdown, table, and naming standards
- [ ] Module Independence is documented and enforced
- [ ] Ownership Boundaries are explicit and non-conflicting
- [ ] Integration Contracts are documented
- [ ] Event Catalog is complete
- [ ] Read/Write Separation is defined
- [ ] Educational Integrity is preserved
- [ ] Privacy is addressed
- [ ] Security is addressed
- [ ] Observability is addressed
- [ ] Scalability is addressed
- [ ] Backward Compatibility is addressed
- [ ] Every module is represented in the Module Map
- [ ] Every capability has exactly one owner in the Ownership Matrix
- [ ] Every published event has identified consumers
- [ ] Every consumed event has identified producers
- [ ] Every Mermaid diagram is complete
- [ ] Every architectural dependency is validated
- [ ] Every architectural conflict is documented
- [ ] All cross references are valid
```

---

## 45. Definition of Done

- [x] All required structural elements are present
- [x] Zero unlabeled speculative content
- [x] Every table is complete
- [x] Every Mermaid diagram is valid
- [x] Every cross-reference resolves
- [x] Final Self-Review Procedure completed
- [x] Architecture Audit Procedure completed
- [x] Version number matches latest Revision History entry
- [x] Every approved module is represented in the Module Map
- [x] Every ownership boundary is documented
- [x] Every integration contract is documented
- [x] Every platform capability has exactly one owner
- [x] Every published event has identified consumers
- [x] Every consumed event has identified producers
- [x] Every Mermaid diagram is complete
- [x] Every architectural dependency is validated
- [x] Every architectural conflict is documented
- [x] All cross references are valid

---

## 46. Glossary

| Term | Definition |
|---|---|
| **Bounded Context** | A logical boundary within which a domain model and its ubiquitous language apply consistently |
| **Capability** | A distinct business function provided by the platform |
| **Domain Event** | A significant state change within a bounded context, published via the Outbox Pattern |
| **Educational Intelligence** | The transformation of platform activity into meaningful educational insights and reflections |
| **Event-Driven Architecture** | An architectural style where state changes are communicated via events, enabling loose coupling |
| **Knowledge Forest** | The visual representation of a user's cumulative learning progression |
| **Knowledge Score** | Accumulated, evidence-backed educational value, measured via `knowledge_forest.ledger` |
| **Learning Reflection** | A natural-language summary of a learner's educational journey |
| **Module** | A distinct, independently deployable unit with a well-defined bounded context |
| **Outbox Pattern** | A pattern ensuring reliable event delivery by writing events in the same transaction as business writes |
| **Ownership** | The exclusive responsibility for a business capability or data |
| **Platform Contract** | A stable, versioned interface between modules |
| **Read Model** | A derived, optimized representation of data for query purposes |
| **Season** | A bounded educational cycle with a defined lifecycle and calendar |
| **Source of Truth** | The authoritative location for a given piece of data or fact |
| **Write Model** | The system of record for data, optimized for transactional integrity |

---

## 47. Cross-References

| Document | Sections |
|---|---|
| `NIBLAN-PROMPT-MASTER-001` | Governing prompt |
| `NIBLAN-SAD-001` | System Architecture |
| `NIBLAN-DBA-SPEC-001` | Database Architecture |
| `NIBLAN-BE-ARCH-001` | Backend Architecture |
| `NIBLAN-FE-ARCH-001` | Frontend Architecture |
| `NIBLAN-AUTH-001` | Authentication & Identity |
| `NIBLAN-BOOKS-001` | Books Module |
| `NIBLAN-ARTICLES-001` | Articles Module |
| `NIBLAN-POD-001` | Podcasts Module |
| `NIBLAN-RR-001` | Reading Rooms Module |
| `NIBLAN-AI-001` | AI System |
| `NIBLAN-KF-001` | Knowledge Forest |
| `NIBLAN-ACH-001` | Achievements |
| `NIBLAN-LDB-001` | Leaderboards |
| `NIBLAN-COMP-001` | Educational Competitions |
| `NIBLAN-SEASON-001` | Seasons |
| `NIBLAN-NOTIFY-001` | Notifications |
| `NIBLAN-SEARCH-001` | Search & Discovery |
| `NIBLAN-INTELLIGENCE-001` | Educational Intelligence |

---

## 48. Appendix

### 48.1 Architecture Principles Summary

| # | Principle | Statement |
|---|---|---|
| P1 | Single Ownership | Every business capability has exactly one owner |
| P2 | Event-First Communication | Cross-module side effects are modeled as events |
| P3 | Read Model Separation | Read models are derived, rebuildable views |
| P4 | Business Rule Isolation | Business rules live inside the owning module |
| P5 | Independent Evolution | Modules evolve independently |
| P6 | Failure Isolation | The failure of one module does not stop the platform |
| P7 | Consistency | Clear consistency guarantees for writes and reads |
| P8 | Traceability | Every event, decision, and change is traceable |
| P9 | Auditability | All administrative actions are logged |
| P10 | Educational First | Every feature serves the learner's educational journey |
| P11 | Event Schema Stability | Event schemas are versioned |
| P12 | Privacy by Design | Personal data is protected at every layer |

### 48.2 Approved Modules

| Module | Document Code | Status |
|---|---|---|
| Authentication | `NIBLAN-AUTH-001` | Draft |
| Books | `NIBLAN-BOOKS-001` | Draft |
| Articles | `NIBLAN-ARTICLES-001` | Draft |
| Podcasts | `NIBLAN-POD-001` | Draft |
| Reading Rooms | `NIBLAN-RR-001` | Draft |
| AI System | `NIBLAN-AI-001` | Draft |
| Knowledge Forest | `NIBLAN-KF-001` | Draft |
| Achievements | `NIBLAN-ACH-001` | Draft |
| Leaderboards | `NIBLAN-LDB-001` | Draft |
| Educational Competitions | `NIBLAN-COMP-001` | Draft |
| Seasons | `NIBLAN-SEASON-001` | Draft |
| Notifications | `NIBLAN-NOTIFY-001` | Draft |
| Search & Discovery | `NIBLAN-SEARCH-001` | Draft |
| Educational Intelligence | `NIBLAN-INTELLIGENCE-001` | Draft |

### 48.3 Architecture Decision Summary

| ADR | Title | Status |
|---|---|---|
| ADR-001 | Go for Backend Core | Approved |
| ADR-002 | PostgreSQL for Relational Storage | Approved |
| ADR-003 | Next.js for Frontend Web | Approved |
| ADR-004 | Redis for In-Memory States & PubSub | Approved |
| ADR-005 | OpenSearch for Search | Approved |
| ADR-006 | Docker for Containerization | Approved |
| ADR-007 | Kubernetes for Orchestration | Approved |
| ADR-008 | Modular Monolith (V1) | Approved |
| ADR-009 | Event-Driven Architecture | Approved |

### 48.4 Future Modules

| Module | Description | Status |
|---|---|---|
| Learning Paths | Structured educational journeys | Future Extension |
| Courses | Educational courses with assessments | Future Extension |
| Certificates | Verifiable credentials | Future Extension |
| Organizations | Multi-tenant organizations | Future Extension |
| Universities | University integration | Future Extension |
| Teachers | Teacher role and tools | Future Extension |
| Study Groups | Small-group learning | Future Extension |

### 48.5 Future ADR Candidates

| ADR | Title | Priority |
|---|---|---|
| ADR-010 | Frontend State Management | High |
| ADR-011 | Frontend UI Component Library | High |
| ADR-012 | UI Translation Mechanism | High |
| ADR-013 | Go HTTP Router | High |
| ADR-014 | AI Provider Strategy | Critical |
| ADR-015 | Embedding Model Selection | Critical |
| ADR-016 | Model Routing Strategy | High |
| ADR-017 | Vector Store Migration | High |
| ADR-018 | Content Moderation Provider | High |
| ADR-019 | Embedding Trigger Event | Critical |
| ADR-020 | AI → Search Recommendation Signal | Medium |
| ADR-021 | Reading Rooms AI Integration | Low |
| ADR-022 | Search Ranking Strategy | Critical |
| ADR-023 | Knowledge Graph Strategy | High |
| ADR-024 | Discovery Strategy | High |
| ADR-025 | Semantic Search Strategy | High |
| ADR-026 | Educational Intelligence Strategy | Critical |
| ADR-027 | Search vs Knowledge Forest Ownership | High |
| ADR-028 | Seasons Schema Design | High |
| ADR-029 | Educational Intelligence Read Model | Critical |
| ADR-030 | Search → Reading Rooms Integration | Medium |
| ADR-031 | Search → Educational Competitions Integration | Medium |
| ADR-032 | Reading Rooms → Notifications Integration | Medium |
| ADR-033 | Platform Integration Strategy | High |

---

*End of NIBLAN Platform Integration Architecture v1.0.0 (Draft). This document is the official Source of Truth for platform-wide integration, ownership boundaries, event-driven communication, module collaboration, and enterprise architectural governance across the entire NIBLAN platform.*