```markdown
# NIBLAN Project Definition

**Document Type:** Project Definition & Overview
**Document Code:** NIBLAN-PROJECT-000
**Version:** 1.0.0
**Status:** Approved
**Classification:** Internal — Engineering Confidential
**Last Updated:** 2026-07-06

---

## 1. Document Control

| Field | Value |
|---|---|
| Document Title | NIBLAN Project Definition |
| Document Code | NIBLAN-PROJECT-000 |
| Version | 1.0.0 |
| Owner | Chief Software Architect |
| Audience | All Engineering Teams, Product Management, Executive Leadership, QA, DevOps/SRE, Security, Legal/Compliance |
| Related Documents | All 25 documents in the NIBLAN architecture suite (00–25) |
| Storage Location | `docs/00-Project-Definition.md` |

This document is the **single source of truth** for the NIBLAN project's strategic definition, vision, mission, and high-level architectural landscape. It synthesizes every approved architectural decision, module definition, and integration pattern across all 25 documents.

---

## 2. Table of Contents

1. Executive Summary
2. Project Vision
3. Project Mission
4. Business Context & Goals
5. Educational Principles
6. Core Architectural Overview
7. Technology Stack
8. Module Landscape
9. Platform Ownership
10. Integration Model
11. Governance & Documentation
12. Glossary
13. Cross-References

---

## 3. Executive Summary

**NIBLAN** is a global, AI-powered Knowledge Operating System designed to orchestrate the lifecycle of human knowledge consumption, retention, and community engagement. It is not a reading app, a learning management system, or a social platform—it is all of these and more, unified by a single architectural vision and a single educational philosophy.

NIBLAN combines:
- **Digital content storage** (books, podcasts, articles)
- **Real-time interactive workspaces** (Reading Rooms)
- **Educational progression systems** (Knowledge Forest, Knowledge Score, Achievements, Leaderboards, Educational Competitions, Seasons)
- **Advanced AI agents** (reading companions, instant summarizers, quiz generators, and Retrieval-Augmented Generation engines)

The platform is built on a **Modular Monolith** architecture (V1) with a clear, automated path toward distributed **Microservices Architecture** (future phases). This approach minimizes initial infrastructure complexity while keeping domains strictly decoupled to support high scalability and independent evolution.

### 3.1 Core Identity

NIBLAN measures what a reader actually knows—not how long they have been logged in or how many people follow them. The **Knowledge Score** is the platform's account of a person's accumulated, evidence-backed educational value across every category they engage with. The **Knowledge Forest** is that value made visible: a per-account, per-topic visual map that grows as Knowledge Score grows, giving every reader a durable, personal record of what they have learned.

### 3.2 The Knowledge Operating System

NIBLAN operates on a simple but profound premise: every user can be a creator, every piece of content can be a learning experience, and every interaction can be evidence of knowledge. The platform is designed around:

- **Universal participation** — any user can create, publish, and monetize content without gatekeeping.
- **Educational meritocracy** — content quality is determined by the community through genuine engagement metrics, not by editorial privilege.
- **Evidence-backed recognition** — every achievement, leaderboard position, and Knowledge Score increment traces to verified educational activity.
- **Respectful communication** — notifications exist to educate and support, never to manipulate.

---

## 4. Project Vision

### 4.1 Long-Term Technical Aspiration

NIBLAN is envisioned as the ultimate global repository and cognitive companion for human learning. It is not just an application; it is a **Knowledge Operating System**. The technical vision is to construct a resilient, hyper-scalable, and deeply intuitive platform that dynamically maps the user's intellectual growth (the "Knowledge Forest") using real-time telemetry and advanced machine learning models.

### 4.2 Key Strategic Objectives

| Objective | Target Metric | Architectural Solution |
|---|---|---|
| Rapid User Growth | Support 1M monthly active users (MAU) | Stateless services, Auto-scaling K8s pods, CDN edge caching |
| High User Retention | Maximize engagement via real-time rooms | Sub-50ms WebSocket latency, scaled horizontally with Redis |
| Low Operational Cost | Minimize AI model invocation costs | Semantic caching of LLM queries in Redis, local model fallbacks |
| System Reliability | Achieve 99.9% uptime | Automated health probes, multi-replica deployments, DB failover |
| Creator Ecosystem | Smooth publishing of user-generated content | Asynchronous EPUB/PDF parser pipelines using Redis worker queues |

### 4.3 Evolutionary Roadmap

The platform evolves in distinct phases:

| Phase | Timeframe | Key Deliverables |
|---|---|---|
| **Phase 1: Core Platform** | 2026–2027 | Modular monolith, core content, Knowledge Score, Achievements, Leaderboards, AI integration, Search |
| **Phase 2: Educational Expansion** | 2027–2028 | Seasons, Educational Intelligence, advanced AI capabilities, institutional analytics |
| **Phase 3: Institutional & Enterprise** | 2028–2029 | Multi-tenancy, university integration, external API, white-label solutions |
| **Phase 4: Platform Maturity** | 2029–2030 | Microservices migration, active-active multi-region, custom fine-tuned models |

---

## 5. Project Mission

### 5.1 Engineering Mission

The engineering mission is to deliver a low-latency, zero-downtime knowledge platform. We commit to keeping API latencies below 50ms for typical read requests, and processing AI companion queries with streaming responses starting in less than 800ms. We achieve this by optimizing our data layers, leveraging Redis for caching, and writing clean, concurrent Go code.

### 5.2 Product Mission

NIBLAN exists to make every reader meaningfully smarter after every session. It weaves an AI companion throughout the learning journey—explaining difficult passages, generating quizzes, building flashcards, summarizing chapters, recommending the next best piece of content, and connecting new knowledge to the reader's growing Knowledge Forest—without ever requiring any other module to know or care which AI provider, model, or framework powers these capabilities at any given moment.

---

## 6. Business Context & Goals

### 6.1 Strategic Positioning

NIBLAN addresses a fundamental gap in educational technology: **engagement metrics are not evidence of learning**. Reader-facing platforms commonly substitute engagement metrics (streaks, follower counts, time-on-app) for actual learning. NIBLAN's product position is that accumulated, evidenced educational value—not attention or social reach—is the more durable, more trustworthy signal of a reader's growth, and is worth making the platform's central, cross-cutting metric.

### 6.2 Business Goals

| Goal | Description | KPIs |
|---|---|---|
| **Educational Value** | Maximize genuine learning outcomes | Knowledge Score growth per user, completion rates, learning continuity |
| **Creator Economy** | Build a sustainable creator ecosystem | Active creators, published creations, creator revenue, follower growth |
| **Community Trust** | Build a trusted educational platform | Content quality scores, moderation effectiveness, user-reported satisfaction |
| **Platform Reach** | Scale to global user base | MAU, DAU, geographic diversity, language coverage |
| **Operational Excellence** | Maintain a reliable, cost-effective platform | Uptime, MTTR, infrastructure cost per user, response times |

### 6.3 Target Market

NIBLAN serves:
- **Individual learners** seeking a personalized, evidence-backed knowledge journey
- **Content creators** (authors, educators, voice performers, editors) building an audience and monetizing their expertise
- **Educational institutions** (future) leveraging NIBLAN's platform for structured learning and analytics
- **Corporate training** (future) using NIBLAN for employee development

---

## 7. Educational Principles

NIBLAN is guided by a foundational philosophy that prioritizes education over engagement and learning over optimization. These principles are non-negotiable.

### 7.1 Core Educational Philosophy

| Principle | Statement |
|---|---|
| **Education over Engagement** | Every feature exists to advance learning, not to maximize screen time or commercial metrics. |
| **Evidence before Recognition** | No achievement, leaderboard rank, or Knowledge Score increment exists without a traceable educational activity. |
| **Privacy by Default** | A reader's private data is never sent to an AI model without explicit, documented consent. |
| **Augmentation, not Replacement** | AI capabilities exist to deepen human understanding—explaining, surfacing, connecting, and testing—never to replace the reader's own engagement with the material. |
| **Transparency** | Users always know they are interacting with AI. AI-generated content is always marked as such. |
| **Human Judgment for Penalties** | Reductions in Knowledge Score always trace to a verified moderation decision, never to an automated or crowd-sourced signal alone. |
| **Respectful Communication** | Notifications exist to serve the learner's educational journey—to remind, to celebrate, to guide, and to connect—never to pressure, manipulate, or interrupt. |

### 7.2 Non-Gamification Policy

NIBLAN explicitly rejects gamification as a design philosophy.

| Permitted: Recognition | Prohibited: Gamification / Dopamine-Loop Mechanics |
|---|---|
| Achievements celebrate genuine educational milestones that have already occurred. | No extrinsic rewards (points, currency, prizes) that substitute for intrinsic motivation. |
| Leaderboards reflect accumulated evidence of learning (Knowledge Score), not engagement tricks. | No variable-ratio reinforcement schedules (loot boxes, random drops, streaks that reset to zero). |
| Competitions are structured learning challenges with clear educational outcomes. | No artificial scarcity or countdown timers that pressure users to engage. |
| Seasons provide temporal structure for educational cycles. | No leaderboards that rank users on non-educational metrics (screen time, clicks, invites). |

**Design Rule:** Every recognition feature MUST answer "yes" to: *"Would a user still find value in this if no one else could see it?"*

---

## 8. Core Architectural Overview

### 8.1 Architecture by the Numbers

| Metric | Value |
|---|---|
| Modules | 21 (Auth, Users, Books, Articles, Podcasts, Reading Rooms, AI System, Knowledge Forest, Achievements, Leaderboards, Educational Competitions, Seasons, Notifications, Search, Educational Intelligence, Content Creation, Administration, Payments, Community Feed, Content Waves, Synchronization Engine) |
| Database Schemas | 30+ (auth.*, users.*, books.*, articles.*, podcasts.*, reading_rooms.*, ai.*, forest.*, knowledge_score.*, achievements.*, leaderboards.*, tournaments.*, seasons.*, notifications.*, payments.*, search.*, admin.*, shared.*, ei.*, content_creation.*, etc.) |
| Tables | 150+ (across all schemas) |
| Source Files | 5,000+ (backend + frontend + AI service) |
| Events | 80+ (Outbox events across all modules) |
| ADRs | 50+ (approved + candidates) |
| Development Languages | Go (backend), Python (AI service), TypeScript/React/Next.js (frontend) |
| Infrastructure | Kubernetes, PostgreSQL, Redis, OpenSearch, S3-compatible storage |

### 8.2 High-Level Architecture Diagram

```mermaid
flowchart TD
    subgraph Edge["Edge Layer"]
        CF[Cloudflare WAF / DDoS Shield]
        CDN[CDN]
    end

    subgraph Routing["Routing Layer"]
        NGINX[NGINX Ingress: TLS Termination, Rate Limiter]
    end

    subgraph Monolith["Go Modular Monolith Backend"]
        AUTH[Auth & Identity]
        USERS[Users & Profiles]
        BOOKS[Books]
        ARTICLES[Articles]
        PODCASTS[Podcasts]
        RR[Reading Rooms]
        AI_GO[AI Module - Go]
        KF[Knowledge Forest]
        ACH[Achievements]
        LB[Leaderboards]
        COMP[Educational Competitions]
        SEASONS[Seasons]
        NOTIF[Notifications]
        SEARCH[Search - Go]
        INTEL[Educational Intelligence]
        CONTENT[Content Creation]
        PAY[Payments]
        ADMIN[Administration]
    end

    subgraph PythonAI["Python FastAPI AI Service"]
        GATEWAY[AI Gateway]
        ORCH[AI Orchestrator]
        RAG[RAG Pipeline]
        MAL[Model Abstraction Layer]
    end

    subgraph Storage["Data Storage Layer"]
        PG[(PostgreSQL)]
        REDIS[(Redis Cluster)]
        OS[(OpenSearch Cluster)]
        S3[(S3-Compatible Object Storage)]
        QDRANT[(Qdrant Vector DB)]
    end

    subgraph External["External Services"]
        LLM[LLM Providers]
        EMBED[Embedding Providers]
        STRIPE[Stripe]
        FCM[FCM / SendGrid]
    end

    Edge --> Routing
    Routing --> Monolith
    Monolith --> PythonAI
    Monolith --> Storage
    PythonAI --> Storage
    PythonAI --> External
    Monolith --> External
```

### 8.3 Architectural Principles

| # | Principle | Statement |
|---|---|---|
| P1 | Single Ownership | Every business capability has exactly one owner module. Ownership is exclusive and unambiguous. |
| P2 | Event-First Communication | Cross-module side effects are modeled as domain events published via the Outbox Pattern. |
| P3 | Read Model Separation | Read models may be owned by a different module than the source of truth, but they are derived, rebuildable views, never a second source of truth. |
| P4 | Business Rule Isolation | Business rules live inside the module that owns the capability. No module may implement another module's business rules. |
| P5 | Independent Evolution | Modules evolve independently. A module's internal changes do not require changes in other modules, provided contracts are respected. |
| P6 | Failure Isolation | The failure of one module does not stop the platform. Graceful degradation is required for all dependencies. |
| P7 | Consistency | The platform provides clear consistency guarantees: strong for system-of-record writes, eventual for derived read models. |
| P8 | Educational First | Every feature, metric, and insight must serve the learner's educational journey. |
| P9 | Privacy by Design | Personal data is protected at every layer. Aggregation and anonymization are default approaches. |

### 8.4 Technology Stack

| Layer | Technology | Version / Notes |
|---|---|---|
| Backend language | Go (Golang) | Native concurrency (goroutines), rapid compile times, low memory overhead |
| Database | PostgreSQL 16+ | ACID compliance, JSONB support, rich indexing, pgvector for embeddings |
| Frontend Framework | Next.js (App Router) + TypeScript | SSR/SSG capabilities, SEO optimization, robust developer ecosystem |
| UI Library | React | Component-based UI, extensive ecosystem |
| Styling | Tailwind CSS | Utility-first, RTL support, logical-property utilities |
| Cache & State | Redis | Sorted Sets (Leaderboards), Pub/Sub, rate limiting, session cache |
| Search Engine | OpenSearch | Multi-language indexing, vector search capacity, k-NN support |
| AI Runtime | Python FastAPI | AI Gateway, Orchestrator, RAG Pipeline, Model Abstraction Layer |
| Vector Database | pgvector + Qdrant (planned) | Embedding storage and semantic search |
| Orchestration | Kubernetes | Declarative container scaling, self-healing, cloud-provider independence |
| Containerization | Docker | Multi-stage builds, consistent environments |
| Observability | OpenTelemetry + Prometheus + Grafana | Logs, metrics, distributed tracing |
| CI/CD | Platform-specific | Automated linting, testing, vulnerability scanning, deployment |
| Messaging | Redis Streams | Event bus, consumer groups, Dead Letter Queue |
| Authentication | JWT (RS256) + Refresh Tokens | Stateless access tokens, stateful session revocation |

---

## 9. Module Landscape

### 9.1 Module Map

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

    subgraph Creator["Creator Domain"]
        ContentCreation["Content Creation System"]
    end

    subgraph Infrastructure["Infrastructure Domain"]
        Auth["Authentication"]
        Users["Users & Profiles"]
        Notif["Notifications"]
        Admin["Administration"]
        Payments["Payments"]
    end

    Auth --> Content
    Auth --> Core
    Auth --> Intelligence
    Auth --> Creator
    Auth --> Infrastructure

    Users --> Content
    Users --> Core
    Users --> Intelligence
    Users --> Creator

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
    AI -->|"advisory"| Creator

    Notif -->|"delivers"| Platform["All Modules"]
```

### 9.2 Module Descriptions

| Module | Code | Responsibility | Key Tables | Owning Team |
|---|---|---|---|---|
| **Authentication** | `NIBLAN-AUTH-001` | User identity, credentials, MFA, sessions, RBAC | `auth.accounts`, `auth.sessions` | Backend |
| **Users & Profiles** | `NIBLAN-USERS-001` | Profile management, social graph, preferences, devices | `users.profiles`, `users.follows` | Backend |
| **Books** | `NIBLAN-BOOKS-001` | Book catalog, reading progress, annotations, reviews | `books.books`, `books.reading_progress` | Backend |
| **Articles** | `NIBLAN-ARTICLES-001` | Article catalog, comments, tags, bookmarks | `articles.articles`, `articles.tags` | Backend |
| **Podcasts** | `NIBLAN-POD-001` | Podcast catalog, episodes, transcripts, listening progress | `podcasts.episodes`, `podcasts.transcripts` | Backend |
| **Reading Rooms** | `NIBLAN-RR-001` | Live collaborative reading spaces, chat, presence | `reading_rooms.rooms`, `reading_rooms.messages` | Backend |
| **AI System** | `NIBLAN-AI-001` | AI Gateway, Orchestrator, RAG, embeddings, conversations | `ai.assistants`, `ai.conversations` | AI Systems |
| **Knowledge Forest** | `NIBLAN-KF-001` | Knowledge Score, Category KS, Knowledge Forest visualization | `knowledge_score.ledger`, `forest.trees` | Backend |
| **Achievements** | `NIBLAN-ACH-001` | Achievement definitions, unlock state, badges | `achievements.achievements` | Backend |
| **Leaderboards** | `NIBLAN-LDB-001` | Ranking computation, snapshots, tie-breaking | `leaderboards.leaderboards`, `leaderboards.entries` | Backend |
| **Educational Competitions** | `NIBLAN-COMP-001` | Tournament/match lifecycle, bracket generation, results | `tournaments.tournaments`, `tournaments.results` | Backend |
| **Seasons** | `NIBLAN-SEASON-001` | Season lifecycle, calendar, Learning Continuity, Freeze Tokens | `seasons.seasons`, `seasons.learning_continuity` | Backend |
| **Notifications** | `NIBLAN-NOTIFY-001` | Notification delivery, preferences, digests, nudges | `notifications.notifications`, `notifications.templates` | Backend |
| **Search & Discovery** | `NIBLAN-SEARCH-001` | Unified search, indexing, discovery feeds, personalization | `search.index_jobs`, `search.query_logs` | Backend |
| **Educational Intelligence** | `NIBLAN-INTEL-001` | Educational metrics, KPIs, insights, reflections | `ei.metrics`, `ei.insights` | Data |
| **Content Creation** | `NIBLAN-CONTENT-001` | Voice Readings, Text Edits, publishing, monetization | `content_creation.creations`, `voice_reading.recordings` | Backend |
| **Payments** | `NIBLAN-PAY-001` | Subscriptions, invoices, transactions, creator payouts | `payments.subscriptions`, `payments.transactions` | Backend |
| **Administration** | `NIBLAN-ADMIN-001` | Admin RBAC, moderation queue, feature flags, settings | `admin.roles`, `admin.moderation_queue` | Backend |

### 9.3 Domain Classification

| Domain | Modules | Rationale |
|---|---|---|
| **Content Domain** | Books, Articles, Podcasts, Reading Rooms | Supporting domain—necessary to the platform but not its primary differentiator. |
| **Core Domain** | Knowledge Forest, Achievements, Leaderboards, Educational Competitions | Core domain—these are NIBLAN's primary differentiators and competitive advantages. |
| **Orchestration Domain** | Seasons | Core domain—orchestrates educational progression over time. |
| **Intelligence Domain** | AI System, Search, Educational Intelligence | Supporting domain—augments the Core Domain but does not define the platform's unique value on its own. |
| **Creator Domain** | Content Creation System | Supporting domain—enables user-generated content but is not the primary differentiator. |
| **Infrastructure Domain** | Authentication, Users, Notifications, Administration, Payments | Generic/supporting domain—enables the rest of the platform. |

---

## 10. Platform Ownership

### 10.1 Ownership Principles

| Principle | Statement |
|---|---|
| Exclusive Ownership | Every business capability has exactly one owner. Ownership is exclusive and unambiguous. |
| Data Ownership | Each module owns its schema. No module writes to another module's tables. |
| Event Ownership | Each module owns its domain events. Events are written in the same transaction as business writes. |
| Read-Only Access | Cross-module reads are read-only, via contracts, never direct table access. |
| Admin Read-Views | Admin reads other modules' data via scoped, `security_barrier` views. |

### 10.2 Core Domain Ownership Matrix

| Capability | Owner | Supporting Modules |
|---|---|---|
| Knowledge Score (Total) | Knowledge Forest | Books, Articles, Podcasts, Reading Rooms, AI, Competitions |
| Knowledge Score (Category) | Knowledge Forest | Books, Articles, Podcasts |
| Knowledge Categories | Knowledge Forest | All content modules |
| Achievements | Achievements | Knowledge Forest (read-only for score thresholds) |
| Leaderboards | Leaderboards | Knowledge Forest (read-only for score data), Users (read-only for social graph) |
| Educational Competitions | Educational Competitions | Knowledge Forest (read-only for division/matchmaking) |
| Seasons | Seasons | All modules (coordinated via events) |
| Learning Continuity | Seasons | All modules (activity events) |
| Freeze Tokens | Seasons | None |

### 10.3 Infrastructure Ownership Matrix

| Capability | Owner | Supporting Modules |
|---|---|---|
| User Identity | Authentication | Users |
| User Authentication | Authentication | None |
| Session Management | Authentication | None |
| RBAC | Authentication | Users (product-facing roles), Admin (back-office roles) |
| User Profiles | Users | Authentication |
| Social Graph (Follows) | Users | None |
| Notifications | Notifications | All modules (event consumers) |
| Payments | Payments | Authentication, Users |
| Administration | Administration | All modules (read-only via views) |

### 10.4 Intelligence Ownership Matrix

| Capability | Owner | Supporting Modules |
|---|---|---|
| AI Assistance | AI System | Books, Articles, Podcasts (content sources) |
| AI Embeddings | AI System | Books, Articles, Podcasts (content sources) |
| Search & Discovery | Search | All content modules (indexing) |
| Educational Insights | Educational Intelligence | All modules (event consumers) |

---

## 11. Integration Model

### 11.1 Communication Patterns

| Pattern | Description | Use Cases |
|---|---|---|
| **Event-Driven (Outbox)** | Asynchronous, eventual consistency, fault-tolerant | Cross-module side effects where eventual consistency is acceptable (e.g., `content.chapter_read` → Knowledge Score award) |
| **Synchronous (Narrow Interface)** | Synchronous, strong consistency, low-latency | Essential, time-sensitive dependencies (e.g., Authentication middleware) |
| **Read-Only (Derived View)** | Read-only, eventual consistency, high-performance | Reporting, discovery, presentation (e.g., Search indexing) |

### 11.2 Key Cross-Module Relationships

| Producer | Consumer | Pattern | Purpose |
|---|---|---|---|
| Books | Knowledge Forest | Event-Driven | `content.chapter_read` → Knowledge Score award |
| Books | Search | Event-Driven | `content.book_published` → index update |
| Books | Notifications | Event-Driven | `content.book_published` → notification |
| Articles | Knowledge Forest | Event-Driven | `content.article_read` → Knowledge Score award |
| Articles | Search | Event-Driven | `article.published` → index update |
| Podcasts | Knowledge Forest | Event-Driven | `content.episode_listened` → Knowledge Score award |
| Podcasts | Search | Event-Driven | `episode.published` → index update |
| Reading Rooms | Knowledge Forest | Event-Driven | `reading_rooms.session_participated` → Knowledge Score award |
| AI System | Knowledge Forest | Event-Driven | `ai.message_exchanged` → Knowledge Score award |
| Educational Competitions | Knowledge Forest | Event-Driven | `competition.tournament_completed` → Knowledge Score award |
| Educational Competitions | Achievements | Event-Driven | `competition.tournament_completed` → achievement check |
| Educational Competitions | Leaderboards | Event-Driven | `competition.tournament_completed` → ranking update |
| Knowledge Forest | Leaderboards | Read-Only | KS Ledger → leaderboard scores |
| Knowledge Forest | Educational Intelligence | Read-Only | KS data → insights |
| Seasons | All Modules | Event-Driven | Season lifecycle events |
| Content Creation | Search | Event-Driven | `voice_reading.published`, `text_edit.published` → index update |
| Content Creation | Notifications | Event-Driven | Creation publication → notifications |

---

## 12. Governance & Documentation

### 12.1 Source of Truth Hierarchy

| Tier | Document Type | Governance | Examples |
|---|---|---|---|
| Tier 1 | ADRs | ARB approval; frozen once Approved | Individual architectural decisions |
| Tier 2 | System Architecture | ARB approval; frozen once Approved | `NIBLAN-SAD-001` |
| Tier 3 | Database Architecture | ARB approval; frozen once Approved | `NIBLAN-DBA-SPEC-001` |
| Tier 4 | Backend Architecture | ARB approval; frozen once Approved | `NIBLAN-BE-ARCH-001` |
| Tier 5 | Frontend Architecture | ARB approval; frozen once Approved | `NIBLAN-FE-ARCH-001` |
| Tier 6 | Module Specifications | Module owner + ARB review | `NIBLAN-BOOKS-001`, `NIBLAN-AI-001`, etc. |
| Tier 7 | API Reference | Module owner + ARB review | `NIBLAN-API-SPEC-001` |
| Tier 8 | Deployment Documentation | SRE + ARB review | Kubernetes manifests, Terraform |

### 12.2 Architecture Decision Records (ADRs)

#### Approved ADRs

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

#### Priority ADR Candidates

| ADR | Title | Priority |
|---|---|---|
| ADR-014 | AI Provider Strategy | Critical |
| ADR-015 | Embedding Model Selection | Critical |
| ADR-019 | Embedding Trigger Event | Critical |
| ADR-022 | Search Ranking Strategy | Critical |
| ADR-026 | Educational Intelligence Strategy | Critical |
| ADR-029 | Educational Intelligence Read Model | Critical |

### 12.3 Documentation Governance

| Responsibility | Owner | Process |
|---|---|---|
| Architecture Decision Review | Architecture Review Board (ARB) | ADR process per Master Prompt §16 |
| Module Boundary Enforcement | ARB | Regular architecture audits; module boundary violations are Blocking |
| Platform Evolution Approval | ARB | Major/minor architectural changes reviewed and approved |
| Module Documentation | Module Owners | Tier 6 Module Specifications maintained per Master Prompt §41 |
| Integration Contract Approval | ARB | New cross-module contracts require ARB review and approval |

### 12.4 Quality Gates

| Pipeline Stage | Validation Gate Check | Gate Metric Threshold Target |
|---|---|---|
| Static Scan | Go Code Linter (`golangci-lint`) | Zero errors allowed |
| Testing Gate | Go Unit Test Suite | Coverage > 80% on changed logic |
| Vulnerability | Container Audit (`Trivy`) | Zero Critical/High CVEs allowed |
| Performance | Load test checks (`k6`) | HTTP Latency p95 < 200ms at 1000 RPS |
| Architecture | Import boundary checks (`go-arch-lint`) | Zero circular package calls |
| Security | Dependency Scan (`Snyk`) | Zero high-risk dependencies |

### 12.5 Platform Evolution Roadmap

```mermaid
gantt
    title NIBLAN Platform Evolution Roadmap
    dateFormat  YYYY-MM
    section Core Platform
    Modular Monolith (V1)              :active, 2026-06, 2027-01
    Read Replicas                      :2026-08, 2027-01
    section Educational Expansion
    AI Capability Expansion            :2027-01, 2027-06
    Seasons Implementation             :2027-01, 2027-06
    Educational Intelligence V1        :2027-01, 2027-06
    section Institutional Expansion
    Multi-tenancy                      :2027-06, 2027-12
    Institutional Analytics            :2027-06, 2027-12
    External Integrations              :2027-09, 2028-03
    section AI Evolution
    AI Orchestration Framework         :2027-06, 2027-12
    Custom Fine-Tuned Models           :2027-12, 2028-06
    section Platform Maturity
    Microservices Migration            :2028-01, 2028-12
    Active-Active Multi-Region         :2028-06, 2029-06
```

---

## 13. Glossary

### 13.1 Core Platform Terms

| Term | Definition |
|---|---|
| **ADR** | Architecture Decision Record — a documented choice about a significant architectural concern. |
| **Aggregate** | A cluster of domain objects (Entities and Value Objects) treated as a single consistency unit. |
| **Aggregate Root** | The primary entity of an Aggregate through which all external interactions are routed. |
| **Bounded Context** | A DDD concept describing the boundary within which a domain model and its ubiquitous language apply consistently. |
| **Clean Architecture** | The layered architecture pattern (Domain, Application, Infrastructure, Interfaces) enforcing inward-pointing dependencies. |
| **CQRS** | Command Query Responsibility Segregation — separating read and update operations. |
| **Domain Event** | A significant state change within a bounded context, published via the Outbox Pattern. |
| **Domain-Driven Design (DDD)** | A software development approach centered on a domain model representing business concepts and rules. |
| **Modular Monolith** | A single deployable application internally partitioned into strictly isolated, domain-aligned modules. |
| **Outbox Pattern** | A pattern ensuring reliable event delivery by writing events in the same transaction as business writes. |
| **Platform Contract** | A stable, versioned interface between modules. |
| **Repository** | An abstraction layer over data persistence infrastructure to retrieve and store aggregates. |
| **Row Level Security (RLS)** | PostgreSQL's per-row access control mechanism. |
| **Value Object** | An immutable, identity-less domain type defined entirely by its attributes. |

### 13.2 Educational Terms

| Term | Definition |
|---|---|
| **Category KS** | Knowledge Score accumulated in a specific Knowledge Category (`forest.node_progress`). |
| **Knowledge Forest** | The visual representation of a user's cumulative learning progression, mapped as a growing forest. |
| **Knowledge Score** | Accumulated, evidence-backed educational value, measured via `knowledge_score.ledger`. |
| **Learning Continuity** | Verified educational engagement tracked across a Season; never a login streak. |
| **Learning Reflection** | A natural-language summary of a learner's educational journey. |
| **Reading Room** | A real-time virtual workspace where users synchronize reading sessions and communicate via WebSockets. |
| **Season** | A bounded educational cycle with a defined lifecycle and calendar. |
| **Total KS** | The sum of all Category KS across all Knowledge Categories (`knowledge_score.account_totals`). |
| **Voice Reading** | A human audio recording of reading a book or article. |
| **Text Edit** | A cinematic experience layer on top of a book or article, with effects, animations, and audio. |

### 13.3 Technology Terms

| Term | Definition |
|---|---|
| **CFI** | Canonical Fragment Identifier — the EPUB specification's standard mechanism for addressing a precise location within an EPUB document. |
| **DAG** | Directed Acyclic Graph — used in the Universal Streak Engine for streak-based achievement progression. |
| **HNSW** | Hierarchical Navigable Small World — an index type used by pgvector for approximate nearest-neighbor search. |
| **JWT** | JSON Web Token — a compact, URL-safe means of representing claims for authentication. |
| **k-NN** | k-Nearest Neighbors — a vector search algorithm used in OpenSearch for semantic search. |
| **OpenSearch** | A distributed, open-source search and analytics suite used for full-text search and vector search. |
| **pgvector** | A PostgreSQL extension for storing and querying vector embeddings. |
| **RAG** | Retrieval-Augmented Generation — the architectural pattern of retrieving relevant source passages before generating an AI response. |
| **SSE** | Server-Sent Events — used for streaming AI responses. |
| **WebSocket** | A communication protocol providing full-duplex communication channels over a single persistent TCP connection. |

### 13.4 Organization Terms

| Term | Definition |
|---|---|
| **ARB** | Architecture Review Board — the governing body for platform architecture decisions. |
| **Module Owner** | The engineering team responsible for a specific module's design, evolution, and documentation. |
| **Platform Owner** | The Principal Software Architect or designated platform architect. |
| **SRE** | Site Reliability Engineering — the team responsible for platform operations, reliability, and scalability. |
| **Trust & Safety** | The team responsible for content moderation, policy enforcement, and user safety. |

---

## 14. Cross-References

### 14.1 Document Suite

| Document Code | Title | Section(s) |
|---|---|---|
| `NIBLAN-PROMPT-MASTER-001` | Master Documentation Prompt | Governing |
| `NIBLAN-PROJECT-000` | Project Definition (this document) | All |
| `NIBLAN-SAD-001` | System Architecture | All |
| `NIBLAN-DBA-SPEC-001` | Database Architecture | All |
| `NIBLAN-BE-ARCH-001` | Backend Architecture | All |
| `NIBLAN-FE-ARCH-001` | Frontend Architecture | All |
| `NIBLAN-PROJECT-001` | Project Source Tree | All |
| `NIBLAN-PROJECT-002` | Project Source Tree Extensions | All |
| `NIBLAN-PROJECT-003` | Content Creation Source Tree | All |
| `NIBLAN-CONTRACT-001` | Implementation Contracts | All |
| `NIBLAN-REFERENCE-001` | Source Code Reference | All |

### 14.2 Module Specifications

| Document Code | Module | Section(s) |
|---|---|---|
| `NIBLAN-AUTH-001` | Authentication | All |
| `NIBLAN-USERS-001` | Users & Profiles | All |
| `NIBLAN-BOOKS-001` | Books | All |
| `NIBLAN-ARTICLES-001` | Articles | All |
| `NIBLAN-POD-001` | Podcasts | All |
| `NIBLAN-RR-001` | Reading Rooms | All |
| `NIBLAN-AI-001` | AI System | All |
| `NIBLAN-KF-001` | Knowledge Forest | All |
| `NIBLAN-ACH-001` | Achievements | All |
| `NIBLAN-LDB-001` | Leaderboards | All |
| `NIBLAN-COMP-001` | Educational Competitions | All |
| `NIBLAN-SEASON-001` | Seasons | All |
| `NIBLAN-NOTIFY-001` | Notifications | All |
| `NIBLAN-SEARCH-001` | Search & Discovery | All |
| `NIBLAN-INTEL-001` | Educational Intelligence | All |
| `NIBLAN-CONTENT-001` | Content Creation System | All |
| `NIBLAN-PAY-001` | Payments | All |

---

## 15. Appendix: Quick Reference Maps

### 15.1 Module-to-Schema Map

| Backend Module | Owned Schema(s) | Go Package Path |
|---|---|---|
| `auth` | `auth.*` | `internal/modules/auth/` |
| `users` | `users.*` | `internal/modules/users/` |
| `books` | `books.*` | `internal/modules/books/` |
| `articles` | `articles.*` | `internal/modules/articles/` |
| `podcasts` | `podcasts.*` | `internal/modules/podcasts/` |
| `reading_rooms` | `reading_rooms.*` | `internal/modules/reading_rooms/` |
| `ai` | `ai.*` | `internal/modules/ai/` |
| `knowledge_score` | `knowledge_score.*`, `forest.*`, `achievements.*`, `leaderboards.*` | `internal/modules/forest/` |
| `tournaments` | `tournaments.*` | `internal/modules/tournaments/` |
| `seasons` | `seasons.*` | `internal/modules/seasons/` |
| `notifications` | `notifications.*` | `internal/modules/notifications/` |
| `payments` | `payments.*` | `internal/modules/payments/` |
| `search` | `search.*` | `internal/modules/search/` |
| `admin` | `admin.*` | `internal/modules/admin/` |
| `ei` | `ei.*` | `internal/modules/ei/` |
| `content_creation` | `content_creation.*` | `internal/modules/content_creation/` |
| (Shared Kernel) | `shared.*` | `internal/shared/` |

### 15.2 Module-to-Event Map (Key Events)

| Event | Producer | Consumers |
|---|---|---|
| `user.registered` | Auth | Notifications, Users |
| `user.email_verified` | Auth | Notifications |
| `account.suspended` | Auth | All Modules |
| `content.chapter_read` | Books | Knowledge Forest, Search |
| `content.book_published` | Books | Search, Notifications |
| `article.published` | Articles | Search, Notifications |
| `episode.published` | Podcasts | Search, Notifications |
| `content.episode_listened` | Podcasts | Knowledge Forest |
| `room.member_joined` | Reading Rooms | Knowledge Forest, Notifications |
| `reading_rooms.session_participated` | Reading Rooms | Knowledge Forest |
| `ai.message_exchanged` | AI | Knowledge Forest |
| `competition.tournament_completed` | Educational Competitions | Knowledge Forest, Achievements, Leaderboards, Notifications |
| `knowledge_score.milestone_reached` | Knowledge Forest | Notifications |
| `achievement.unlocked` | Achievements | Notifications |
| `leaderboard.ranking_updated` | Leaderboards | Notifications |
| `season.activated` | Seasons | All Modules |
| `season.completed` | Seasons | All Modules |
| `voice_reading.published` | Content Creation | Search, Notifications |
| `text_edit.published` | Content Creation | Search, Notifications |
| `subscription.activated` | Payments | Auth, Notifications |
| `subscription.cancelled` | Payments | Auth, Notifications |

---

*End of NIBLAN Project Definition v1.0.0 (Approved).*

*This document is the foundational Project Definition for the NIBLAN platform. It synthesizes every approved architectural decision, module definition, and integration pattern across all 25 documents in the NIBLAN architecture suite.*
```