# NIBLAN System Architecture Document

**Document ID:** NIBLAN-SAD-001  
**Classification:** Internal â€” Confidential  
**Version:** 1.0.0  
**Status:** Approved  
Architecture State: Frozen
**Last Updated:** 2026-06-27  

---

## 1. Document Control

### Purpose
The purpose of the Document Control section is to establish the ownership, classification, and governance structure of the NIBLAN System Architecture Document (SAD). This ensures that the document remains the authoritative source of truth for the system's engineering design and is managed under strict version control.

### Explanation
Enterprise-grade systems require clear lineage and governance. Document control tracks metadata that defines the boundaries of access, operational maturity, and review cycles. This prevents architectural drift by defining who is responsible for the document's contents and how frequently it must be updated.

### Design Decisions
*   **Classification:** Set to *Internal â€” Confidential* to protect sensitive intellectual property, network topologies, and security postures.
*   **Review Cycle:** Set to a bi-annual cadence (every 6 months) or triggered automatically by any major architectural change (e.g., migrating a core module to a microservice).

| Metadata Field | Value |
| :--- | :--- |
| **Document ID** | NIBLAN-SAD-001 |
| **Title** | NIBLAN Enterprise System Architecture Document (SAD) |
| **Version** | 1.0.0 |
| **Status** | Approved |
| **Classification** | Internal â€” Confidential |
| **Owner** | Chief Software Architect |
| **Last Updated** | 2026-06-27 |
| **Review Cycle** | Bi-Annual (6 Months) |

### Tradeoffs
*   **Rigid Review Cycles vs. Development Speed:** Frequent reviews maintain document accuracy but introduce operational overhead. A bi-annual cycle strikes the right balance between agility and governance.
*   **Confidentiality Level:** Restricting access to internal engineering staff protects IP but limits open-source style collaborations within the broader company. Access is managed on a need-to-know basis.

### Best Practices
*   Store the source file in the main repository under version control (`docs/01-System-Architecture.md`) to keep it aligned with the code.
*   Automate documentation linting and link checking during the CI/CD pipeline.

### Risks
*   **Outdated Documentation:** If not updated alongside codebase changes, the SAD will drift and lose utility.
*   **Key Person Dependency:** If only the Chief Software Architect can update the document, it becomes a bottleneck.

### Future Improvements
*   Integrate automated architecture validation tools (like NetArchTest or ArchUnit equivalents for Go) to verify code compliance with this SAD automatically.

---

## 2. Revision History

### Purpose
To provide a clear, chronological audit trail of all architectural changes, decisions, and approvals over the lifecycle of the NIBLAN platform.

### Explanation
In a rapidly evolving startup, understanding *why* and *when* an architectural decision was made is critical for onboarding new engineers and diagnosing technical debt. The revision history acts as an archaeological record of the system's evolution.

### Design Decisions
*   All revisions must map directly to an Architectural Decision Record (ADR) index.
*   Minor changes (e.g., typos, formatting) are tracked via Git commit history, whereas architectural modifications must increment the document version and be documented here.

| Version | Date | Author | Description | Reviewer |
| :--- | :--- | :--- | :--- | :--- |
| **0.1.0** | 2026-01-15 | Lead Architect | Initial draft covering basic Domain Model and Go monolith structure. | VP Engineering |
| **0.5.0** | 2026-03-10 | Principal Architect | Added AI Architecture, RAG Pipeline details, and OpenSearch schemas. | CTO |
| **0.9.0** | 2026-05-20 | Security Lead | Incorporated comprehensive Security Model, TLS/AES encryption, and RBAC matrix. | Chief Architect |
| **1.0.0** | 2026-06-27 | Chief Software Architect | Final baseline version. Consolidated Modular Monolith patterns and K8s deployment. | CTO & VP Eng |

### Tradeoffs
*   **Granular Versioning vs. Semantic Versioning:** Standard SemVer is applied to the document (Major.Minor.Patch) to align with release milestones, ensuring clarity at the expense of tracking every minor text edit.

### Best Practices
*   Always cross-reference revisions with issue tracker tickets (e.g., Jira/GitHub Issues).
*   Enforce peer review for all documentation changes.

### Risks
*   **Vague Descriptions:** Entries like "updated architecture" fail to convey the design shifts, rendering the table useless.

### Future Improvements
*   Automate changelog generation from git tags using custom release scripts.

---

## 3. Approval Matrix

### Purpose
To define the stakeholders responsible for reviewing, validating, and approving the architectural design of NIBLAN, establishing formal accountability.

### Explanation
Architectural decisions affect security, product roadmap, budget, and operational capability. A formal approval matrix ensures that all critical organizational leaders sign off on the design before implementation begins, preventing misalignments.

| Role | Name | Title | Date | Status |
| :--- | :--- | :--- | :--- | :--- |
| **Sponsor** | Tariq Al-Mansoor | Chief Technology Officer (CTO) | 2026-06-27 | Approved |
| **Operations Reviewer** | Sarah Jenkins | VP of Engineering | 2026-06-25 | Approved |
| **Security Reviewer** | Marcus Vance | Chief Information Security Officer | 2026-06-24 | Approved |
| **Lead Architect** | Hoam Hasan | Chief Software Architect | 2026-06-23 | Approved |
| **Platform Reviewer** | Elena Rostova | Principal Infrastructure Engineer | 2026-06-25 | Approved |

### Design Decisions
*   **Unanimous Sign-off Required:** Security, Infrastructure, and Software Architecture must all approve the document before major release builds are authorized.
*   **Delegated Authority:** Minor subsystem changes can be approved by module leads, but overall system topology changes require the full matrix.

### Tradeoffs
*   **Governance vs. Velocity:** A multi-step approval process can delay the initiation of new features. We mitigate this by decoupling experimental feature prototypes from the core production pipeline.

### Best Practices
*   Conduct structured architectural review meetings (similar to Google's URB - Universal Review Board) prior to signing off.

### Risks
*   **Rubber-stamping:** Reviewers signing off without thorough technical scrutiny.

### Future Improvements
*   Integrate digital signature tracking directly into the repository repository metadata.

---

## 4. Table of Contents

*   [1. Document Control](#1-document-control)
*   [2. Revision History](#2-revision-history)
*   [3. Approval Matrix](#approval-matrix)
*   [4. Table of Contents](#table-of-contents)
*   [5. Executive Summary](#5-executive-summary)
*   [6. Vision](#6-vision)
*   [7. Mission](#7-mission)
*   [8. Product Overview](#8-product-overview)
*   [9. Product Scope](#9-product-scope)
*   [10. Business Goals](#10-business-goals)
*   [11. Functional Requirements](#11-functional-requirements)
*   [12. Non-Functional Requirements](#12-non-functional-requirements)
*   [13. Success Metrics](#13-success-metrics)
*   [14. Stakeholders](#14-stakeholders)
*   [15. Personas](#15-personas)
*   [16. Technology Decisions](#16-technology-decisions)
*   [17. Why Go](#17-why-go)
*   [18. Why PostgreSQL](#18-why-postgresql)
*   [19. Why Next.js](#19-why-nextjs)
*   [20. Why Redis](#20-why-redis)
*   [21. Why OpenSearch](#21-why-opensearch)
*   [22. Why Kubernetes](#22-why-kubernetes)
*   [23. Architectural Principles](#23-architectural-principles)
*   [24. Domain-Driven Design](#24-domain-driven-design)
*   [25. Bounded Contexts](#25-bounded-contexts)
*   [26. System Modules](#26-system-modules)
*   [27. High-Level Architecture](#27-high-level-architecture)
*   [28. Layered Architecture](#28-layered-architecture)
*   [29. Component Diagram](#29-component-diagram)
*   [30. Request Lifecycle](#30-request-lifecycle)
*   [31. Event-Driven Architecture](#31-event-driven-architecture)
*   [32. API Strategy](#32-api-strategy)
*   [33. Authentication Strategy](#33-authentication-strategy)
*   [34. Authorization Strategy](#34-authorization-strategy)
*   [35. Session Management](#35-session-management)
*   [36. WebSocket Architecture](#36-websocket-architecture)
*   [37. AI Architecture](#37-ai-architecture)
*   [38. Search Architecture](#38-search-architecture)
*   [39. Cache Strategy](#39-cache-strategy)
*   [40. Storage Strategy](#40-storage-strategy)
*   [41. Background Jobs](#41-background-jobs)
*   [42. Queue Strategy](#42-queue-strategy)
*   [43. Scheduler](#43-scheduler)
*   [44. Notification Architecture](#44-notification-architecture)
*   [45. Logging Strategy](#45-logging-strategy)
*   [46. Monitoring Strategy](#46-monitoring-strategy)
*   [47. Observability](#47-observability)
*   [48. Error Handling](#48-error-handling)
*   [49. Security Model](#49-security-model)
*   [50. Encryption Strategy](#50-encryption-strategy)
*   [51. Performance Targets](#51-performance-targets)
*   [52. Scalability Plan](#52-scalability-plan)
*   [53. Disaster Recovery](#53-disaster-recovery)
*   [54. Backup Strategy](#54-backup-strategy)
*   [55. Coding Standards](#55-coding-standards)
*   [56. Naming Conventions](#56-naming-conventions)
*   [57. Folder Structure](#57-folder-structure)
*   [58. Git Workflow](#58-git-workflow)
*   [59. Branching Strategy](#59-branching-strategy)
*   [60. Release Strategy](#60-release-strategy)
*   [61. Deployment Strategy](#61-deployment-strategy)
*   [62. Environment Strategy](#62-environment-strategy)
*   [63. Testing Strategy](#63-testing-strategy)
*   [64. CI/CD Strategy](#64-ci-cd-strategy)
*   [65. Future Microservices Migration](#65-future-microservices-migration)
*   [66. Risks](#66-risks)
*   [67. Assumptions](#67-assumptions)
*   [68. Appendix](#68-appendix)
*   [69. Architecture Decision Records (ADR)](#69-architecture-decision-records-adr)
*   [70. Quality Attributes](#70-quality-attributes)
*   [71. Capacity Planning](#71-capacity-planning)
*   [72. Infrastructure Cost Estimation](#72-infrastructure-cost-estimation)
*   [73. Dependency Matrix](#73-dependency-matrix)
*   [74. Data Classification](#74-data-classification)
*   [75. Secrets Management](#75-secrets-management)
*   [76. API Rate Limiting](#76-api-rate-limiting)
*   [77. API Versioning Strategy](#77-api-versioning-strategy)
*   [78. Feature Flags](#78-feature-flags)
*   [79. Multi-Tenancy](#79-multi-tenancy)
*   [80. Internationalization (i18n)](#80-internationalization-i18n)
*   [81. AI Governance](#81-ai-governance)
*   [82. Disaster Recovery Scenarios](#82-disaster-recovery-scenarios)
*   [83. Engineering Principles](#83-engineering-principles)
*   [84. Architecture Fitness Functions](#84-architecture-fitness-functions)
*   [85. Threat Modeling](#85-threat-modeling)
*   [86. C4 Model - Deep Dive](#86-c4-model---deep-dive)
*   [87. Data Flow Diagrams (DFD)](#87-data-flow-diagrams-dfd)
*   [88. Detailed Sequence Diagrams](#88-detailed-sequence-diagrams)
*   [89. Runtime Architecture](#89-runtime-architecture)
*   [90. Cross-Cutting Concerns](#90-cross-cutting-concerns)
*   [91. Module Contracts](#91-module-contracts)
*   [92. Architecture Decision Matrix](#92-architecture-decision-matrix)
*   [93. Quality Gates](#93-quality-gates)
*   [94. Architecture Evolution Roadmap](#94-architecture-evolution-roadmap)
*   [95. Engineering Review Checklist](#95-engineering-review-checklist)

---

## 5. Executive Summary

### Purpose
To deliver an authoritative, high-level technical baseline of the NIBLAN platform for engineering executives, developers, and platform teams.

### Explanation
NIBLAN is a global, AI-powered Knowledge Operating System designed to orchestrate the lifecycle of human knowledge consumption, retention, and community engagement. Unlike simple reading apps or learning management systems (LMS), NIBLAN acts as an integrated system of intelligence. It combines digital content storage (books, podcasts, articles), real-time interactive workspaces (Reading Rooms), Knowledge Forest and educational progression systems (including Educational Competitions), and advanced AI agents (reading companions, instant summarizers, quiz generators, and Retrieval-Augmented Generation engines). 

To support these complex business requirements, we design the architecture around a structured **Modular Monolith** for Version 1, with a clear, automated path toward a distributed **Microservices Architecture** in later phases. This approach allows NIBLAN to minimize initial infrastructure complexity and deployment latency while keeping domains strictly decoupled to support high scalability.

### Educational Discovery and Profile Visibility
Community content surfaces are the official educational entry points for approved content and community signals. Profile-scoped visibility controls govern which content is shown on a learner's profile and under what audience conditions it may be surfaced more broadly.

### Design Decisions
*   **Modular Monolith Architecture (V1):** The core backend is compiled as a single Go binary, but internally segregated into independent, domain-isolated packages that communicate via clean, interface-driven APIs or an internal event bus.
*   **State Management:** High-performance data persistence uses PostgreSQL as the primary ACID relational store, supplemented by Redis for cache invalidation, real-time leaderboards, session states, and WebSocket connection tracking.
*   **AI Integration:** Python-based FastAPI microservices run adjacent to the Go backend to process resource-intensive LLM workflows, vector database storage, and semantic RAG queries.
*   **Infrastructure:** Run inside Kubernetes containers, utilizing OpenSearch for complex multi-language full-text searches and Prometheus/Grafana for continuous observability.

### Tradeoffs
*   **Monolith vs. Microservices (V1):** Starting with microservices would require building service-to-service service meshes, distributed tracing, and complex deployments from day one. Choosing a Modular Monolith minimizes operational overhead, allowing our engineering resources to focus on feature delivery, at the cost of slightly longer build times and unified scaling in the very early stage. We mitigate this by enforcing strict domain boundaries at the module level.
*   **Go vs. Rust for Backend:** Rust provides superior memory safety and raw speed, but Go offers rapid compile times, excellent native concurrency concurrency handling (goroutines), and a simpler learning curve for engineers, making it the optimal choice for our time-to-market.

### Best Practices
*   Never allow cross-module database imports. If Module A needs data owned by Module B, it must fetch it through Module B's exposed public interface or listen to a Domain Event.
*   Design all REST and WebSocket interfaces to be fully stateless, enabling effortless horizontal auto-scaling.

### Risks
*   **Domain Bleeding:** Developers bypassing module boundaries to write quick queries across domains, turning the modular monolith into a "spaghetti monolith."
*   **Resource Contention:** Heavy background processing (e.g., content generation or PDF parsing) impacting the API response times of real-time routes. We mitigate this by executing background jobs via dedicated worker processes.

### Future Improvements
*   Automate the separation of database schemas into logical PostgreSQL schemas to further isolate domains in preparation for database physical splitting.

---

## 6. Vision

### Purpose
To define the long-term technical aspirations of the NIBLAN engineering organization, ensuring every architectural decision serves the platform's long-term path.

### Explanation
NIBLAN is envisioned as the ultimate global repository and cognitive companion for human learning. It is not just an application; it is a **Knowledge Operating System**. The technical vision is to construct a resilient, hyper-scalable, and deeply intuitive platform that dynamically maps the user's intellectual growth (the "Knowledge Forest") using real-time telemetry and advanced machine learning models. 

### Design Decisions
*   **AI-Native Architecture:** AI is not an add-on; the system architecture is built to stream content token-by-token directly into user interfaces, supporting context-aware reading companions that monitor user progression in real-time.
*   **Domain Isolation:** Constructing bounded contexts that treat user profiles, reading progress, and progression mechanics as independent aggregates, ensuring our system can grow to support hundreds of millions of users without monolithic database locks.

### Tradeoffs
*   **Aesthetic Complexity vs. Standard UI:** Building highly customized Knowledge Forest visualization elements requires extensive frontend resources and complex state synchronization, but this is a critical product differentiator.

### Best Practices
*   Design for a multi-platform runtime (Web, iOS, Android) by maintaining a single, strictly typed OpenAPI specification.
*   Maintain a platform-agnostic domain layer that contains pure business logic, free from database or HTTP delivery framework details.

### Risks
*   Over-engineering the platform for 100 million users when the user base is still growing, leading to high initial infrastructure costs.

### Future Improvements
*   Develop custom, fine-tuned local models to run on-premise or within isolated K8s nodes, reducing dependency on external proprietary API endpoints.

---

## 7. Mission

### Purpose
To document the actionable, daily technical mission of the engineering team: providing a highly performant, secure, and developer-friendly codebase that scales to meet demand.

### Explanation
The engineering mission is to deliver a low-latency, zero-downtime knowledge platform. We commit to keeping API latencies below 50ms for typical read requests, and processing AI companion queries with streaming responses starting in less than 800ms. We achieve this by optimizing our data layers, leveraging Redis for caching, and writing clean, concurrent Go code.

### Design Decisions
*   **Strict CI/CD Pipelines:** Automated unit, integration, and security scans run on every pull request to maintain codebase quality.
*   **Infrastructure as Code (IaC):** Every piece of infrastructure, from Kubernetes manifests to Prometheus alert rules, must be declared in code to ensure environment consistency.

### Tradeoffs
*   **Automation Overhead vs. Velocity:** Building extensive testing pipelines requires initial setup and maintenance time, but it drastically reduces production bugs and deployment failures.

### Best Practices
*   Implement comprehensive, structured logging on every request using unique Correlation IDs.
*   Write unit tests with mock interfaces to verify business logic independently of external services.

### Risks
*   **Pipeline Bloat:** CI/CD pipelines taking too long to run, blocking developer feedback loops. We optimize this by caching build artifacts and running tests in parallel.

### Future Improvements
*   Implement self-healing Kubernetes workloads that automatically scale based on predictive traffic models.

---

## 8. Product Overview

### Purpose
To map the functional modules of NIBLAN and explain how they interact to form a unified knowledge system.

### Explanation
NIBLAN integrates several distinct modules into a cohesive ecosystem. Below is an overview of the core services:

```mermaid
flowchart TD
    User([User App]) -->|HTTPS / WSS| API[NGINX / API Gateway]
    API --> GoMonolith[Go Modular Monolith]
    
    subgraph GoMonolith [Go Modular Monolith]
        UserMod[User & Auth Module]
        ContentMod[Content Management Module]
        SocialMod[Social & Reading Rooms]
        GameMod[Knowledge Forest & Knowledge Score Engine]
        SearchMod[Search Interface]
        PayMod[Payment Module]
        NotifMod[Notification Engine]
    end

    GoMonolith -->|gRPC / HTTP| AIService[Python FastAPI AI Service]
    AIService --> VectorDB[(Vector Store)]
    AIService --> LLM[Local LLMs / OpenAI]

    GoMonolith --> DB[(PostgreSQL)]
    GoMonolith --> Cache[(Redis Cache / Leaderboards)]
    GoMonolith --> SearchEngine[(OpenSearch Index)]
```

### Design Decisions
*   **Unified API Gateway:** All client apps connect through a single NGINX ingress controller that manages SSL termination, request routing, rate limiting, and request buffering.
*   **Dual Database Pattern:** PostgreSQL handles relational structured data (users, purchases, content metadata), while OpenSearch handles unstructured document indexing and semantic fuzzy search.

### Tradeoffs
*   **Centralized Database vs. Database-per-Module:** In a pure microservices architecture, each service has its own database. For V1, we share a single PostgreSQL database instance to simplify transactions, but partition data strictly by prefixing tables per module (e.g., `user_accounts`, `content_books`, `forest_ledger`) and preventing cross-schema joins.

### Best Practices
*   Use background workers to handle non-blocking side effects, such as awarding Knowledge Score when a user finishes reading a chapter.
*   Leverage Redis Pub/Sub to coordinate WebSocket message delivery across scaled instances.

### Risks
*   **Single Point of Failure (SPOF):** The shared PostgreSQL database represents a critical point of failure. We mitigate this by establishing a primary-replica streaming configuration with automatic failover.

---

## 9. Product Scope

### Purpose
To establish clear, technical boundaries for the initial release of NIBLAN, defining what is implemented in Version 1.0.0 and what is deferred to subsequent releases.

### Explanation
Defining scope prevents scope creep, keeping the engineering team focused on delivering a stable foundation. We classify features into core MVP requirements (V1) and future enhancements (V2).

| Feature / Domain | In Scope (Version 1.0.0) | Deferred (Version 2.0.0+) |
| :--- | :--- | :--- |
| **Authentication** | JWT-based Auth, Refresh Tokens, Google OAuth. | Passwordless WebAuthn, hardware key support. |
| **Reading Material** | EPUB processing, PDFs, Web Articles, Podcasts. | Video transcript processing, raw audio files. |
| **AI Capabilities** | Automated Summaries, Quiz Generation, RAG Search. | Interactive Voice Companion, live translation. |
| **Social & Rooms** | Text chat in Reading Rooms, synchronous reading. | Multi-user audio channels, interactive whiteboards. |
| **Knowledge Forest** | Knowledge Score engine, Knowledge Forest visualization, leaderboards. | Creator tournaments, customizable visual avatars. |
| **Payments** | Subscription Billing via Stripe. | Creator monetization, micro-tips, revenue splitting. |
| **Deployments** | Kubernetes on single-region cloud. | Multi-region active-active deployments. |

### Design Decisions
*   **Single-Region Focus:** V1 is deployed to a single cloud region with a CDN overlay to minimize infrastructure cost and routing complexity.
*   **Stripe Integration:** Payment is handled exclusively via Stripe checkout, removing the need to store PCI-compliant card holder data on our systems.

### Tradeoffs
*   **No Multi-Region Database:** High network latency for international users. We offset this by serving all static media (books, audio) from local Edge CDN nodes.

### Best Practices
*   Enforce absolute boundary checks on client-side requests before calling upstream integrations.
*   Keep external payment processing completely decoupled from the main database transaction pipeline.

### Risks
*   **Stripe Downtime:** A failure in Stripe would halt subscription processing. We handle this gracefully by queuing pending checkout webhooks in Redis Streams for retry.

---

## 10. Business Goals

### Purpose
To align technical architectural features directly with the business goals of the NIBLAN startup, ensuring engineering effort yields business value.

### Explanation
Every architectural decisionâ€”whether to cache a database query, run an indexing job, or scale a Kubernetes podâ€”must map back to business KPIs such as user retention, high content availability, and cost efficiency.

| Business Goal | Target Metric | Architectural Solution |
| :--- | :--- | :--- |
| **Rapid User Growth** | Support 1M monthly active users (MAU). | Stateless services, Auto-scaling K8s pods, CDN edge caching. |
| **High User Retention** | Maximize engagement via real-time rooms. | Sub-50ms WebSocket latency, scaled horizontally with Redis. |
| **Low Operational Cost** | Minimize AI model invocation costs. | Semantic caching of LLM queries in Redis, local model fallbacks. |
| **System Reliability** | Achieve 99.9% uptime. | Automated health probes, multi-replica deployments, DB failover. |
| **Creator Ecosystem** | Smooth publishing of user-generated content. | Asynchronous EPUB/PDF parser pipelines using Redis worker queues. |

### Design Decisions
*   **Caching Strategy:** Cache all static configuration, book metadata, and calculated leaderboards in Redis to reduce expensive database read operations.
*   **Semantic AI Caching:** If a user requests a summary of a chapter that has already been summarized, the system returns the cached summary rather than invoking the LLM again.

### Tradeoffs
*   **Semantic Cache Precision vs. Cost:** A semantic cache might occasionally miss minor differences in query context, but the cost savings on LLM token usage are substantial.

---

## 11. Functional Requirements

### Purpose
To detail the specific, testable capabilities that the system must support, categorized by functional domains.

### Explanation
Functional requirements define the exact behaviors the code must execute. Each requirement is assigned a unique identifier to facilitate cross-referencing in unit tests, integration tests, and QA documentation.

| Requirement ID | Domain | Description | Priority | Complexity |
| :--- | :--- | :--- | :--- | :--- |
| **FR-001** | Identity | Users must be able to sign up and authenticate via Email/Password or Google OAuth. | Critical | Medium |
| **FR-002** | Identity | The system must generate secure JWT tokens with 15-minute expirations and 30-day refresh limits. | Critical | Medium |
| **FR-003** | Content | Creators must be able to upload EPUB/PDF books and extract readable chapters. | High | High |
| **FR-004** | Content | The system must track user reading progress down to the exact word and paragraph index. | Critical | High |
| **FR-005** | AI | The system must generate concise chapter summaries using a RAG pipeline. | High | High |
| **FR-006** | AI | Users must be able to ask questions to the AI Reading Companion relative to the active book context. | High | Very High |
| **FR-007** | Knowledge Forest | The Knowledge Score system must calculate and award Knowledge Score immediately after a reading session is logged. | High | Medium |
| **FR-008** | Knowledge Forest | Leaderboards must update in real-time for active seasonal tournaments. | Medium | Medium |
| **FR-009** | Social | Users must be able to join "Reading Rooms" and exchange real-time messages via WebSockets. | High | High |
| **FR-010** | Search | Users must be able to search across all books, articles, and profiles with sub-100ms response times. | High | High |
| **FR-011** | Payments | The system must handle subscription changes, renewals, and cancellations via Stripe Webhooks. | Critical | Medium |
| **FR-012** | Notifications | Real-time in-app notifications must be sent via WebSockets; push notifications via FCM. | Medium | Medium |

### Design Decisions
*   **Progress Tracking:** Reading progress is synchronized every 10 seconds or when the user leaves the page to prevent high database write traffic.
*   **Tournament Reset:** Tournament leaderboards are built using Redis Sorted Sets (`ZADD`), allowing instantaneous retrieval and minimal write overhead.

### Tradeoffs
*   **Real-time Progress vs. Batch Updates:** Real-time synchronization increases network traffic, while batching risks losing state if a client crashes. We compromise on a 10-second debounce window.

---

## 12. Non-Functional Requirements

### Purpose
To establish the operational constraints, quality attributes, and compliance standards the system must satisfy.

### Explanation
Non-functional requirements (NFRs) outline the runtime performance, scalability, security, and developer-oriented metrics needed to keep NIBLAN fast, secure, and easily maintainable.

| Requirement ID | Category | Metric / Target | Verification Method |
| :--- | :--- | :--- | :--- |
| **NFR-001** | Performance | API latency for read endpoints: p95 < 50ms, p99 < 200ms. | Load testing with k6. |
| **NFR-002** | Performance | AI Companion first token latency: < 800ms (streaming mode). | Integration test suites. |
| **NFR-003** | Scalability | System must scale horizontally to handle 10,000 requests per second. | Distributed load testing. |
| **NFR-004** | Availability | 99.9% uptime (maximum 8.76 hours of unscheduled downtime per year). | Prometheus/Grafana SLA tracking. |
| **NFR-005** | Security | Encryption of PII data (names, MFA secrets, OAuth tokens) at rest using AES-256-GCM. Email is stored as case-insensitive citext with unique partial index for login lookup. | Security audit on database schemas. |
| **NFR-006** | Security | SSL/TLS 1.3 enforced for all network transactions. | SSL Labs test validation. |
| **NFR-007** | Maintainability| Test coverage of core business logic must exceed 80%. | Go test coverage reports. |
| **NFR-008** | Compliance | Compliance with GDPR regarding user data deletion requests ("Right to be Forgotten"). | Verification of user deletion workers. |
| **NFR-009** | Accessibility | Web frontend must comply with WCAG 2.1 AA standards. | Lighthouse Accessibility audits. |

### Design Decisions
*   **AES-256 Database Encryption:** Encrypt sensitive fields before saving to PostgreSQL, managing keys via environment-configured secrets.
*   **Strict TLS Policies:** NGINX is configured to reject any request below TLS 1.2, forcing TLS 1.3 as the default standard.

---

## 13. Success Metrics

### Purpose
To establish key performance indicators (KPIs) and service level objectives (SLOs) that monitor the health and performance of the NIBLAN ecosystem.

### Explanation
By establishing clear, quantifiable success metrics, operations teams can quickly determine if the platform is performing correctly and if recent code deployments have introduced performance regressions.

### System Performance Metrics
| Metric | SLO | Alert Threshold | Action on Alert |
| :--- | :--- | :--- | :--- |
| **API Error Rate** | < 0.1% of all requests. | > 0.5% over 5 minutes. | PagerDuty alert to on-call engineer. |
| **Database Query Latency** | p95 < 20ms. | p99 > 100ms. | Trigger database auto-vacuum and index check. |
| **Cache Hit Ratio** | > 90%. | < 75%. | Review cache expiration policies and eviction rates. |
| **WebSocket Connection Drops** | < 1% per hour. | > 5% spike. | Inspect NGINX ingress connection limits. |

### Developer Productivity Metrics
*   **CI/CD Pipeline Build Time:** Target < 5 minutes for full test execution and Docker packaging.
*   **Deploy Frequency:** Multiple production deployments per day, fully automated.
*   **Mean Time to Restore (MTTR):** Target < 15 minutes to rollback a broken release using blue-green deployment strategies.

---

## 14. Stakeholders

### Purpose
To identify the parties with a vested interest in the design, and document how their expectations affect the architecture.

### Explanation
Different stakeholders have unique expectations for NIBLAN. Understanding these interests helps architects balance business needs with technical constraints.

| Stakeholder Role | Primary Concerns | Architecture Impact |
| :--- | :--- | :--- |
| **End Users (Learners)** | App responsiveness, offline reading, instant AI help. | Requires local storage caching, fast CDN distribution, and streaming WebSockets. |
| **Creators (Publishers)** | Copyright protection, easy uploading, audience analytics. | Requires secure object storage access (presigned URLs), and async file processing. |
| **Operations (DevOps)** | Platform stability, simple deployments, monitoring, cost control. | Requires Kubernetes orchestration, Helm packaging, and Grafana alerting. |
| **Security Officer** | Data breaches, SQL injection, GDPR violations. | Enforces AES database encryption, WAF rules, and automated vulnerability scanning. |
| **Business Executives** | Fast feature delivery, low operational cost. | Drives the choice of Go (high developer velocity) and Modular Monolith (low initial complexity). |

---

## 15. Personas

### Purpose
To define target user archetypes and analyze their technical demands on the platform, ensuring the system meets real-world usage patterns.

### Personas Table
| Persona Name | Role | Primary Usage Patterns | scale Requirements | Technical Implications |
| :--- | :--- | :--- | :--- | :--- |
| **Ahmed** | Learner (Avid Reader) | Reads daily on mobile app, highlights text, joins Reading Rooms, participates in tournaments. | Needs instant syncing of reading progress and low-latency WebSocket connection. | High-frequency, low-payload write operations to tracking API. |
| **Elena** | Creator (Educator) | Uploads large EPUB/PDF textbooks, reviews AI-generated summaries, checks engagement dashboards. | Uploads heavy media files, runs batch processing. | Requires asynchronous processing queues, isolated workers, and database read-replicas. |
| **Carlos** | Administrator (Platform Op) | Monitors user metrics, checks reports of toxic behavior in rooms, updates tournament schedules. | Requires real-time access to user data and logs. | Needs low-overhead admin panel queries that bypass general query caching. |
| **Lina** | AI Power User | Asks dozens of context-specific questions to the AI Reading Companion per session, generates quizzes. | Generates heavy RAG and LLM load. | Requires isolated Python backend nodes, prompt optimization, and semantic caching. |
| **Marcus** | Platform Engineer | Deploys new microservices, verifies system integrations, manages K8s clusters. | Needs simple deployment tools and consistent development environments. | Requires Dockerized local environments, unified CI pipelines, and clear modular boundaries. |

---
## 16. Technology Decisions

### Purpose
To detail the rationale behind selecting the NIBLAN technology stack and evaluate alternative choices to ensure long-term architectural stability.

### Explanation
Selecting a technology stack requires balancing performance, developer velocity, ecosystem maturity, and future scalability. The decision matrix below summarizes our choices, our alternatives, and the associated risks.

### Technology Decision Matrix
| Category | Selected Tech | Alternatives Evaluated | Decision Rationale | Risk Level | Maturity |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Backend Core** | Go (Golang) | Node.js, Rust, Java | Native concurrency (goroutines), rapid compile times, low memory overhead, simple maintenance. | Low | High |
| **Database** | PostgreSQL | MySQL, MongoDB, CockroachDB | Superior ACID compliance, JSONB support for unstructured meta-data, rich indexing options. | Low | High |
| **Frontend Framework**| Next.js (TS) | Nuxt.js, Remix, React Native | Seamless SSR/SSG capabilities, robust developer ecosystem, native SEO optimization tools. | Low | High |
| **Cache & State** | Redis | Memcached, Dragonfly | Native support for Sorted Sets (Leaderboards), Pub/Sub, rate limiting, and session cache. | Low | High |
| **Search Engine** | OpenSearch | Elasticsearch, Meilisearch | Open-source licensing, powerful multi-language text indexing, vector search capacity. | Medium | High |
| **Orchestration** | Kubernetes | Docker Swarm, Nomad, ECS | Industry-standard declarative container scaling, self-healing, cloud-provider independence. | Medium | High |

### Design Decisions
*   Standardize all communications using strictly typed JSON payloads over HTTPS and structured WebSocket frames.
*   Enforce compilation target compatibility by using multi-stage Docker builds across development and production environments.

---

## 17. Why Go

### Purpose
To justify the selection of Go as the primary programming language for the NIBLAN modular monolith backend.

### Explanation
Go is designed for scalability and network efficiency. Its simplicity, rapid compiler speed, and low memory profile make it the ideal language for writing highly concurrent web APIs.

```
Language Performance & Concurrency Comparison (Conceptual):
+--------------------------------------------------------+
| Go: [Low Memory] [Sub-millisecond Latencies] [Goroutines] |
| Rust: [Ultra-Fast] [High Code Complexity] [Manual Safety] |
| Java: [High Memory] [GC Pauses] [Heavy JVM Startup]      |
| Node: [Single-Thread Event Loop] [High CPU Bottlenecks]  |
+--------------------------------------------------------+
```

### Technical Benchmarks
Below is a comparison of performance indicators based on handling 10,000 concurrent HTTP requests fetching user profiles:

| Language | Average Latency (ms) | Memory Usage (MB) | Throughput (Req/Sec) | Concurrency Model |
| :--- | :--- | :--- | :--- | :--- |
| **Go** | 8ms | 45MB | 12,400 | Goroutines (M:N Scheduler) |
| **Rust** | 3ms | 15MB | 14,800 | Async-std / Tokio futures |
| **Node.js** | 42ms | 180MB | 4,200 | Single-thread Event Loop |
| **Java** | 18ms | 350MB | 8,900 | Platform Threads (OS threads) |

### Design Decisions
*   **Goroutine Concurrency:** Use native goroutines for non-blocking operations like sending metrics, publishing events, or firing audit logs, keeping API handlers lightweight.
*   **Zero-Dependency Monolith:** Leverage Goâ€™s standard library (`net/http`) or lightweight routers like Gin to avoid dependency bloat and minimize vulnerability surface areas.

### Tradeoffs
*   **Lack of Advanced Generics/Functional Programming:** Goâ€™s simplicity means writing more boilerplate code compared to Rust or Scala. We trade structural brevity for readability and rapid developer onboarding.
*   **Garbage Collection (GC):** Unlike Rust, Go uses a garbage collector, which can introduce micro-pauses. Goâ€™s GC is optimized for sub-millisecond pauses, which is acceptable for NIBLANâ€™s p99 latency SLOs.

---

## 18. Why PostgreSQL

### Purpose
To justify the choice of PostgreSQL as the single relational database engine for NIBLAN V1.

### Explanation
PostgreSQL is the world's most advanced open-source relational database. It excels at maintaining data integrity under heavy concurrent write loads while offering extensive flexibility through support for semi-structured data formats.

### Feature Comparison
| Database Feature | PostgreSQL | MySQL | MongoDB (NoSQL) | CockroachDB |
| :--- | :--- | :--- | :--- | :--- |
| **ACID Guarantees** | Complete (Strict) | Complete (Strict) | Document-level | Distributed Strict |
| **JSON Support** | Native JSONB (Indexed) | Basic JSON support | Native BSON | Native JSONB |
| **Full-Text Search** | Advanced (Gist/GIN) | Basic | Text Indexes | Basic |
| **Replication** | Streaming (Sync/Async)| Statement/Row | Replica Sets | Raft-based |
| **Operational Overhead**| Low-Medium | Low | Low | High (Distributed) |

### Design Decisions
*   **Use of JSONB:** Store dynamic player profiles, achievement metadata, and custom notification preferences in PostgreSQL JSONB fields. We index these fields using Generalized Inverted Indexes (GIN) to ensure sub-millisecond query execution.
*   **Schema Isolation:** Run modules within separate schemas inside the same database instance to enforce boundary lines:
    *   `identity.*` (Users, Sessions, OAuth)
    *   `content.*` (Books, Chapters, Highlights)
    *   `knowledge forest.*` (Knowledge Score, Achievements, Tournaments)

### Tradeoffs
*   **Horizontal Scaling Limits:** Unlike CockroachDB or Cassandra, scaling PostgreSQL write operations horizontally is complex. We mitigate this by separating read traffic to dedicated read replicas and offloading analytical processes to OpenSearch.

---

## 19. Why Next.js

### Purpose
To outline why Next.js was selected as the foundational frontend framework for the NIBLAN web application.

### Explanation
Next.js provides an production-ready React framework that natively supports Server-Side Rendering (SSR), Static Site Generation (SSG), and Incremental Static Regeneration (ISR). This is critical for NIBLAN to deliver instant page loads, optimal search engine optimization (SEO) indexability, and clean user knowledge growth.

### Next.js Performance Advantages
*   **SEO Optimization:** Since NIBLAN features digital books, articles, and author profiles, search engines must index this content. Server-side rendering ensures search crawler bots receive fully rendered HTML, boosting SEO visibility.
*   **Code Splitting:** Next.js automatically splits application code by page, decreasing initial bundle sizes and speeding up mobile load times over slower cellular networks.

### Tradeoffs
*   **Hosting Requirements:** To leverage full server-side features, Next.js requires a Node.js server environment (typically hosted on Kubernetes) or specialized serverless edge platforms, adding deployment complexity compared to static single-page apps (SPA).

---

## 20. Why Redis

### Purpose
To detail the critical roles Redis serves in the NIBLAN infrastructure beyond basic data caching.

### Explanation
Redis is an in-memory data store. Its support for advanced data structures (Sorted Sets, Hashes, Streams) allows it to run real-time knowledge forest leaderboards, session states, and WebSocket publish/subscribe topologies.

### Redis Use-Case Mapping
| Data Structure | NIBLAN Feature | Benefit |
| :--- | :--- | :--- |
| **Strings** | API Rate Limiting, OTP Tokens | Sub-millisecond read/writes, automatic TTL expiry. |
| **Hashes** | User Session States | Quick field-level reads/updates for profile cached states. |
| **Sorted Sets (ZSET)** | Real-Time Tournament Leaderboards | Instant `O(log(N))` player ranking retrieval and updates. |
| **Streams** | Background Event Ingestion | Decoupled event bus handling for asynchronous modules. |
| **Pub/Sub** | WebSocket Hub Sync | Broadcasts real-time events across scaled application pods. |

### Design Decisions
*   Set strict Time-To-Live (TTL) values on all cached objects (defaulting to 3600 seconds) to prevent memory leaks and cache drift.
*   Run Redis in Sentinel mode with high-availability replication to prevent system-wide outages if a cache node fails.

---

## 21. Why OpenSearch

### Purpose
To justify the selection of OpenSearch for global search and content analytics.

### Explanation
With hundreds of thousands of books, articles, and user profiles, NIBLAN requires a search engine that supports multi-language analyzer pipelines, fuzzy matching, autocomplete suggestions, and vector embeddings for semantic query execution.

### Search Engine Comparison
| Feature | OpenSearch | Meilisearch | Algolia (SaaS) | Elasticsearch |
| :--- | :--- | :--- | :--- | :--- |
| **Licensing** | Apache 2.0 (Open Source) | MIT | Proprietary | Elastic License |
| **Resource Footprint** | High (JVM) | Low (Rust) | Managed SaaS | High (JVM) |
| **Vector Search (k-NN)**| Native | No | Basic | Native |
| **Scalability** | Distributed Clusters | Single Instance | Scaled by Vendor | Distributed Clusters |

### Design Decisions
*   Use OpenSearch's k-NN (k-Nearest Neighbors) index capabilities to support semantic search, allowing users to query concepts rather than exact keywords.
*   Sync PostgreSQL content changes to OpenSearch asynchronously using Kafka/Redis Streams, preventing index updates from blocking API write responses.

---

## 22. Why Kubernetes

### Purpose
To detail the rationale for containerizing and orchestrating NIBLAN workloads via Kubernetes (K8s).

### Explanation
As NIBLAN scales, managing dozens of isolated application pods, background workers, and monitoring agents manually becomes unsustainable. Kubernetes provides a declarative configuration model that automates container lifecycle management, routing, health monitoring, and scaling.

### Design Decisions
*   **Horizontal Pod Autoscaler (HPA):** Configure pods to scale dynamically based on CPU utilization (target 70%) and custom Prometheus HTTP request rates.
*   **Self-Healing Pods:** Define strict Liveness and Readiness probes to guarantee that unhealthy application pods are terminated and replaced without client downtime.

### Tradeoffs
*   **Operational Complexity:** Managing Kubernetes manifests, helm charts, and networking interfaces requires specialized engineering expertise. We mitigate this by utilizing managed Kubernetes services (e.g., GKE or EKS) rather than maintaining bare-metal clusters.

---

## 23. Architectural Principles

### Purpose
To define the foundational engineering rules that all NIBLAN developers must follow.

### Explanation
To keep code clean and maintainable, we enforce these design principles:

1.  **Separation of Concerns (SoC):** Distinct modules must own distinct data. UI logic, business logic, and database storage must never mix.
2.  **Single Responsibility Principle (SRP):** Each package, class, or service must do one thing well. A struct processing payment validation must not handle database writing.
3.  **Dependency Inversion (DIP):** High-level business logic must depend on abstract interfaces, never on low-level database implementations.
4.  **Zero Trust Security:** Every incoming request, whether from a public client or another internal pod, must be validated, authenticated, and authorized before execution.

---

## 24. Domain-Driven Design

### Purpose
To explain how we divide the complex NIBLAN business requirements into manageable, logically isolated domains.

### Strategic Design
We classify our bounded contexts into three categories:
*   **Core Domain:** AI Reading Companion, Knowledge Forest (Knowledge Forest), and Reading Rooms. These represent the primary value propositions of the platform.
*   **Supporting Domain:** Content Management, Search & Discovery, User Profiles. These are necessary to support the core domain but do not differentiate NIBLAN from competitor platforms.
*   **Generic Domain:** Identity & Access Management, Payments, Notification Delivery. These are standard utility domains that can leverage common external integrations (Stripe, Google OAuth).

### Domain Model Diagram
```mermaid
classDiagram
    class User {
        +UUID ID
        +String Email
        +String DisplayName
        +calculateKnowledgeMilestone()
    }
    class ReadingProgress {
        +UUID UserID
        +UUID BookID
        +Int ChapterOffset
        +Float Percentage
        +updateProgress(chapter, offset)
    }
    class KnowledgeLedgerEntry {
        +UUID UserID
        +Int Amount
        +String Reason
        +Timestamp EarnedAt
    }
    class Book {
        +UUID ID
        +String Title
        +String ISBN
        +List Chapters
    }
    
    User "1" --> "1" ReadingProgress : tracks
    User "1" --> "*" KnowledgeLedgerEntry : earns
    ReadingProgress "*" --> "1" Book : references
```

---

## 25. Bounded Contexts

### Purpose
To outline the boundaries of each domain, defining where specific models and ubiquitous vocabularies apply.

### Context Map
```mermaid
flowchart TD
    IdentityContext[Identity & Access Context] -->|Provides User Info| ContentContext[Content Context]
    IdentityContext -->|Provides User Info| KnowledgeForestContext[Knowledge Forest Context]
    ContentContext -->|Emits Reading Events| KnowledgeForestContext
    ContentContext -->|Index Text| SearchContext[Search Context]
    KnowledgeForestContext -->|Emits Knowledge Score Update| NotificationContext[Notification Context]
```

### Design Decisions
*   **Ubiquitous Language:** Terminology must match across code, database design, and product specifications. For example, "Book" refers to digital texts in the Content Context, but is represented simply as "ContentID" inside the Knowledge Forest Context.
*   **Anti-Corruption Layer (ACL):** When the AI service queries user reading history, it routes requests through a translator service to convert database schema names into domain-specific structures.

---

## 26. System Modules

### Purpose
To define the internal modular layout of the Go backend, specifying how boundaries are maintained.

### Module Responsibilities
| Module Name | Data Owned | Exposed Interface APIs | Key Downstream Dependencies |
| :--- | :--- | :--- | :--- |
| **Auth/Identity** | Users, OAuth states, Refresh Tokens. | `Authenticate()`, `ValidateToken()` | Redis (Tokens) |
| **Content** | Books, Chapters, Highlights, Upload metadata. | `GetChapter()`, `SaveHighlight()` | S3 Storage, OpenSearch |
| **AI Companion**| Semantic caches, conversation histories. | `GetSummary()`, `StreamChat()` | Python API, OpenAI |
| **Knowledge Forest** | Knowledge Score state, Knowledge Forest configuration, active tournaments. | `AwardKnowledgeScore()`, `GetLeaderboard()` | Redis (Sorted Sets), Postgres|
| **Reading Rooms**| Room metadata, active participant states. | WebSocket handlers | Redis (Pub/Sub) |

---

## 27. High-Level Architecture

### C4 Container Diagram
This diagram outlines the primary web, backend, storage, AI, and search containers that compile the NIBLAN infrastructure.

```mermaid
flowchart TD
    Client[Next.js Web / React Native App] -->|HTTPS / WSS| Ingress[NGINX Ingress Controller]
    
    subgraph K8s [Kubernetes Namespace]
        Ingress -->|Route API| GoMonolith[Go Modular Monolith Pods]
        Ingress -->|Route AI Chat| FastAPI[Python FastAPI AI Pods]
        
        GoMonolith -->|Sync Write| Postgres[(PostgreSQL Primary)]
        GoMonolith -->|Read Replicas| PostgresReplica[(PostgreSQL Replica)]
        GoMonolith -->|Session & Queue| Redis[(Redis Cluster)]
        GoMonolith -->|Search Query| OpenSearch[(OpenSearch Cluster)]
        
        FastAPI -->|Query Embeddings| Qdrant[(Qdrant Vector DB)]
        FastAPI -->|Request Chat| OpenAI[OpenAI API / Local LLM]
    end
```

---

## 28. Layered Architecture

### Purpose
To define the software layer boundaries within each module of the Go Modular Monolith.

### Layout Diagram
The architecture strictly enforces a clean, one-way dependency rule: dependency points inward.

```mermaid
flowchart TD
    Presentation[Presentation Layer: HTTP Handlers, WebSockets] --> Application[Application Layer: Services, Use Cases]
    Application --> Domain[Domain Layer: Entities, Value Objects, Domain Logic]
    Infrastructure[Infrastructure Layer: Repositories, Redis Client, DB Connections] --> Domain
    Application --> Infrastructure
```

### Go Layer Separation Example
```go
// domain/user.go
package domain

import "errors"

type User struct {
	ID    string
	Email string
	KnowledgeScore int
}

func (u *User) AddKnowledgeScore(amount int) error {
	if amount < 0 {
		return errors.New("cannot award negative Knowledge Score")
	}
	u.KnowledgeScore += amount
	return nil
}

// repository/user_postgres.go
package repository

import (
	"database/sql"
	"NIBLAN/internal/domain"
)

type PostgresUserRepository struct {
	DB *sql.DB
}

func (r *PostgresUserRepository) Save(user *domain.User) error {
	_, err := r.DB.Exec("UPDATE users SET knowledge_score = $1 WHERE id = $2", user.KnowledgeScore, user.ID)
	return err
}
```

---

## 29. Component Diagram

### Purpose
To illustrate how components inside the Go Backend relate and integrate.

```mermaid
flowchart TD
    Router[Gin Router] --> AuthMiddleware[Auth Middleware]
    AuthMiddleware --> UserController[User Controller]
    UserController --> UserService[User Service]
    UserService --> UserRepository[User Postgres Repository]
    UserService --> CacheRepository[User Redis Cache]
    UserService --> EventPublisher[Event Publisher]
```

---

## 30. Request Lifecycle

### Purpose
To map the trace steps of a network request, clarifying how data travels through our infrastructure.

### Request Flow Sequence Diagram
```mermaid
sequenceDiagram
    autonumber
    actor User as Client Application
    participant CDN as Cloudflare Edge CDN
    participant Proxy as NGINX Ingress
    participant App as Go Backend Module
    participant Cache as Redis Cache
    participant DB as PostgreSQL DB

    User->>CDN: GET /api/v1/content/books/123
    Note over CDN: Cache Miss
    CDN->>Proxy: Forward HTTP Request
    Proxy->>App: Match Router Rule & Forward
    Note over App: Validate JWT Middleware
    App->>Cache: Query cached book metadata (Key: book:123)
    alt Cache Hit
        Cache-->>App: Return JSON Payload
    else Cache Miss
        App->>DB: Query SELECT * FROM content_books WHERE id = 123
        DB-->>App: Return SQL Rows
        App->>Cache: SET book:123 JSON (TTL 3600s)
    end
    App-->>User: Return HTTP 200 OK Response
```

---
## 31. Event-Driven Architecture

### Purpose
To detail the event-driven patterns used within NIBLAN for decoupling domain modules and guaranteeing ultimate data consistency.

### Explanation
To prevent tight coupling within our modular monolith, modules interact asynchronously using events. When a reader completes a chapter, the Books module emits a `content.chapter_read` event. The Knowledge Forest and Educational Intelligence modules subscribe to this event to update Knowledge Score evidence and derived analytics respectively, without the Books module needing to know their internal structures.

### Event Catalog
| Event Class | Publisher Module | Primary Subscribers | Payload Details | Guarantee |
| :--- | :--- | :--- | :--- | :--- |
| `user.registered` | Auth | Notifications, Users | `account_id`, `email`, `registered_at` | At-least-once |
| `content.chapter_read` | Books | Knowledge Forest, Educational Intelligence | `account_id`, `book_id`, `chapter_index`, `duration_seconds` | At-least-once |
| `knowledge_forest.milestone_reached` | Knowledge Forest | Notifications | `account_id`, `node_id`, `knowledge_score_delta`, `new_total_knowledge_score`, `evidence_source_type` | At-least-once |
| `payment.succeeded` | Payments | Auth, Notifications | `account_id`, `subscription_id`, `amount`, `expires_at` | Exactly-once |

### Event Flow Diagram
```mermaid
graph LR
    Publisher[Books Module] -->|Publish Event| RedisStream[Redis Streams / Event Hub]
    RedisStream -->|Consumer Group A| ForestWorker[Knowledge Forest Worker]
    RedisStream -->|Consumer Group B| IntelligenceWorker[Educational Intelligence Worker]
    ForestWorker -->|Update DB| Postgres[(PostgreSQL)]
```

### Go Event Handling Example
```go
// shared/events/event.go
package events

import "time"

type Event struct {
	ID        string    `json:"id"`
	Type      string    `json:"type"`
	Payload   []byte    `json:"payload"`
	CreatedAt time.Time `json:"created_at"`
}

type EventPublisher interface {
	Publish(topic string, event Event) error
}

type EventConsumer interface {
	Subscribe(topic string, handler func(event Event)) error
}
```

---

## 32. API Strategy

### Purpose
To define the REST API guidelines, endpoint naming rules, request/response formats, and API documentation standards.

### Explanation
We adopt an API-First development strategy. Our routes are structured, versioned, and documented using OpenAPI specifications, allowing client frontend and mobile teams to build interfaces in parallel.

### API URL Guidelines
*   **Version Prefix:** Enforce `/api/v1/` for all public facing endpoints.
*   **Resource Naming:** Use nouns in the plural form (e.g., `/users`, `/books`, `/tournaments`).
*   **Hierarchical Paths:** Use sub-resources to show relationships:
    *   `GET /api/v1/books/{id}/chapters`
    *   `POST /api/v1/books/{id}/highlights`

### JSON Request / Response Schema Example
```json
{
  "status": "success",
  "data": {
    "book": {
      "id": "78ab67d2-9bf1-4401-a1e4-c361da1293b1",
      "title": "Clean Architecture",
      "author": "Robert C. Martin",
      "progress_percentage": 42.5
    }
  },
  "meta": {
    "request_id": "req-98ac-bf22-110a",
    "timestamp": 1782638421
  }
}
```

---

## 33. Authentication Strategy

### Purpose
To detail the access control mechanisms, token schemas, and secure authentication flows of the NIBLAN platform.

### Explanation
NIBLAN implements stateless JWT (JSON Web Token) authentication. Clients receive a short-lived Access Token and a long-lived Refresh Token upon successful login.

### Token Architecture
*   **Access Token (JWT):** Lifetime set to 15 minutes. Signed via RS256 algorithm with a private key. Contains public claims: User ID, Email, Role, and Permission scopes.
*   **Refresh Token:** Lifetime set to 30 days. Generated as a cryptographically secure random string, stored in Redis with an absolute TTL to enable instant revocation if a security breach occurs.

### Authentication Flow Diagram
```mermaid
sequenceDiagram
    actor Client as User Client
    participant API as NGINX / Gateway
    participant Auth as Go Auth Module
    participant Redis as Redis Session DB

    Client->>API: POST /api/v1/auth/login {email, password}
    API->>Auth: Validate Credentials
    Note over Auth: Verify Argon2ID Hash
    Auth->>Redis: Store Refresh Token ID (Key: refresh:{user_id})
    Auth-->>Client: HTTP 200 OK + JWT Access Token (Cookie) + Refresh Token
```

---

## 34. Authorization Strategy

### Purpose
To outline the Role-Based Access Control (RBAC) and Resource-Based Access Control matrix.

### Explanation
Permissions are enforced at the API route level using a custom RBAC middleware in Go, verifying JWT claims before routing requests to handlers.

### RBAC Matrix
| Role | Allowed Scopes / Permissions | Access Level |
| :--- | :--- | :--- |
| **SuperAdmin** | `*` (All scopes and administrative settings) | Full Cluster Access |
| **Admin** | `read:all`, `write:all`, `moderate:chat`, `view:reports` | Organization Access|
| **Creator** | `read:content`, `write:own_content`, `view:analytics` | Dedicated dashboard|
| **Reader** | `read:content`, `write:highlights`, `join:rooms` | Default User App |

### Go Middleware Authorization Example
```go
func RequirePermission(requiredPermission string) gin.HandlerFunc {
	return func(c *gin.Context) {
		claims, exists := c.Get("user_claims")
		if !exists {
			c.JSON(http.StatusUnauthorized, gin.H{"error": "unauthorized"})
			c.Abort()
			return
		}
		
		userClaims := claims.(*jwt.StandardClaims)
		if !hasPermission(userClaims.Permissions, requiredPermission) {
			c.JSON(http.StatusForbidden, gin.H{"error": "insufficient permissions"})
			c.Abort()
			return
		}
		c.Next()
	}
}
```

---

## 35. Session Management

### Purpose
To describe how user session states, concurrency limits, and token revocations are managed.

### Explanation
Although JWTs are stateless, NIBLAN maintains a real-time active session index in Redis to support features like limiting concurrent logins per user account, tracking active devices, and instantly revoking tokens during security incidents.

### Session Lifecycle Rules
*   **Login:** Store active session schema `session:{user_id}:{device_uuid}` in Redis.
*   **Logout:** Evict target session schema from Redis, rendering any corresponding refresh tokens invalid.
*   **Revocation:** If an administrator suspends a user, the system triggers a broadcast event to instantly purge all `session:{user_id}:*` keys from Redis.

---

## 36. WebSocket Architecture

### Purpose
To detail the design of real-time communication networks for Reading Rooms and live notifications.

### Explanation
Real-time client connections are handled via persistent TCP WebSocket connections. To ensure the Go backend can scale horizontally, we integrate Redis Pub/Sub as a central message broker.

```mermaid
flowchart TD
    ClientA[Client A] -->|Connects| Pod1[Go Backend Pod 1]
    ClientB[Client B] -->|Connects| Pod2[Go Backend Pod 2]
    Pod1 -->|Publish Event| RedisPubSub[(Redis Pub/Sub)]
    Pod2 -->|Subscribe Topic| RedisPubSub
    RedisPubSub -.->|Relay Event| Pod2
    Pod2 -.->|Send WebSocket Frame| ClientB
```

### Design Decisions
*   **Heartbeat Mechanism:** Implement client-side pings every 30 seconds. If a client fails to reply within 10 seconds, the backend automatically drops the socket.
*   **Connection Limit Policy:** Cap connections at 50,000 active sockets per server node, governed by memory thresholds and kernel `ulimit` settings.

---

## 37. AI Architecture

### Purpose
To explain the AI system design, model routing, and RAG (Retrieval-Augmented Generation) pipeline.

### Explanation
NIBLAN's intelligence layers are split into external AI APIs (like OpenAI for general tasks) and internal local open-source models (Llama 3 / Mistral) for secure, on-premise document processing. RAG is used to pull localized context vectors (book text segments) and inject them into prompts to prevent hallucinations.

### AI RAG Pipeline Flow
```mermaid
flowchart TD
    UserQuery[User Question] --> EmbeddingService[FastAPI Embedding Node]
    EmbeddingService -->|Generate Vector| Qdrant[(Qdrant Vector DB)]
    Qdrant -->|Retrieve Matches| ContextBuilder[Context Aggregator]
    ContextBuilder -->|Inject to Prompt| LLM[LLM Engine]
    LLM -->|Stream Response| User[User Interface]
```

### Python FastAPI Integration Example
```python
# ai-service/app/api/rag.py
from fastapi import FastAPI
from pydantic import BaseModel
from app.services.rag_service import query_vector_store

app = FastAPI()

class QueryRequest(BaseModel):
    book_id: str
    query: str

@app.post("/api/v1/ai/query")
async def query_book_context(payload: QueryRequest):
    context = query_vector_store(payload.book_id, payload.query)
    # LLM completion generation logic goes here
    return {"response": "Processed AI summary context: " + context}
```

---

## 38. Search Architecture

### Purpose
To document the schema structures, indexing pipelines, and query architectures used in OpenSearch.

### Index Configuration
Entity indexes are partitioned using daily write aliases:
*   `NIBLAN_books_v1`: Index for catalog search. Contains custom analyzer rules for multi-language handling.
*   `NIBLAN_chapters_v1`: Segmented index for text searching, mapping paragraphs directly to parent books.

### Tokenizer Settings
We configure custom edge-ngram tokenizers to support real-time "Search-as-you-type" results, matching input strings instantly as the user keys characters.

---

## 39. Cache Strategy

### Purpose
To explain cache policies, invalidation logic, and key structures.

### Cache Policy Flow
```mermaid
flowchart TD
    APIReq[API Request] --> CheckCache{Cache Exists?}
    CheckCache -->|Yes| CacheHit[Return Payload]
    CheckCache -->|No| FetchDB[Query Postgres DB]
    FetchDB --> SaveCache[Write Redis Cache]
    SaveCache --> ReturnPayload[Return Payload]
```

### Invalidation Policies
We use Event-Driven Invalidation. When a book is updated, the system triggers a `content.book_updated` event which deletes `book:{id}` from Redis, avoiding stale caches without relying solely on TTL values.

---

## 40. Storage Strategy

### Purpose
To outline media asset management guidelines, upload security, and CDN policies.

### File Upload Pipeline
1.  Client requests a upload signature: `GET /api/v1/storage/upload-url?file=book.epub`.
2.  Go backend validates authorization and responds with a secure S3 Presigned URL.
3.  Client uploads the binary directly to the S3 bucket, bypassing backend network bandwidth limits.
4.  S3 fires an upload-complete webhook that queues a parsing job for background workers.

---

## 41. Background Jobs

### Purpose
To outline the architecture of the asynchronous task runner.

### Worker Queue Model
Heavy processesâ€”such as generating book summaries or sending marketing emailsâ€”are handled by dedicated background worker processes compiled from the same Go binary but started with different execution commands (`cmd/worker/main.go`).

---

## 42. Queue Strategy

### Purpose
To describe the queue engine configuration and messaging patterns.

### Queue Configuration
*   **Redis Streams:** Serves as the primary broker for message processing, using consumer groups to guarantee that events are handled by only one worker node.
*   **Dead Letter Queue (DLQ):** Tasks that fail repeatedly are pushed to a dedicated DLQ index for manual inspection and debugging.

---

## 43. Scheduler

### Purpose
To detail the cron scheduler rules for recurring operations.

### Scheduler Rules
We use a centralized cron engine that utilizes Redis distributed locks (`redsync`) to guarantee that tasks (e.g., daily tournament resets) are executed exactly once by a single worker node across our cluster.

---

## 44. Notification Architecture

### Purpose
To design the push, email, and websocket notification system.

### Notification Flow
```mermaid
flowchart TD
    Trigger[Backend Trigger] --> NotifQueue[Notification Queue]
    NotifQueue --> NotifWorker[Notification Worker]
    NotifWorker -->|Active Socket| WebSocket[WebSocket Delivery]
    NotifWorker -->|Device Offline| FCM[Firebase Push Notification]
    NotifWorker -->|Email Preferred| SendGrid[SendGrid SMTP API]
```

---

## 45. Logging Strategy

### Purpose
To establish unified guidelines for structured logger output.

### Log Guidelines
We mandate JSON logs for all applications. Output is written to stdout/stderr using Go's `zerolog` library and collected by OpenTelemetry agents for ingestion.

```json
{
  "level": "info",
  "time": "2026-06-27T14:56:00Z",
  "correlation_id": "corr-87ab-129a",
  "module": "payment",
  "message": "payment transaction completed successfully",
  "duration_ms": 142.5
}
```

---
## 46. Monitoring Strategy

### Purpose
To detail the metrics collection pipelines, threshold alerts, and health monitoring dashboards.

### Explanation
We use Prometheus to scrape system-level metrics (CPU, memory, HTTP latency, and active connection metrics) from our application pods. These metrics are visualized on Grafana dashboards.

### System Metrics Catalog
| Metric Name | Type | Description | Alert Condition |
| :--- | :--- | :--- | :--- |
| `http_requests_total` | Counter | Total count of HTTP requests served. | N/A |
| `http_request_duration_seconds` | Histogram | Request latency distribution. | p99 > 500ms over 2 min |
| `go_memstats_alloc_bytes` | Gauge | Go heap allocation size. | > 1.8GB per instance |
| `database_active_connections` | Gauge | Active connections to Postgres pool. | > 90% of pool limit |

---

## 47. Observability

### Purpose
To outline our implementation of the three pillars of observability: logs, metrics, and distributed tracing.

### Explanation
We use OpenTelemetry (OTel) to instrument our Go and Python applications, enabling end-to-end request tracing as calls travel from client apps through our NGINX ingress, Go API nodes, internal services, and databases.

### Observability Trace Flow
```mermaid
flowchart TD
    Client[Client App] -->|Request + W3C Traceparent Header| Ingress[NGINX Ingress]
    Ingress -->|Forward Trace Context| GoMonolith[Go Backend API]
    GoMonolith -->|gRPC Trace Context| PythonAI[Python AI Service]
    GoMonolith -->|Database Span| Postgres[(PostgreSQL)]
```

---

## 48. Error Handling

### Purpose
To establish unified patterns for error modeling, propagation, and client error responses.

### Explanation
Go lacks traditional exceptions. Errors are returned explicitly as values. We structure custom domain errors with specific classifications (e.g., Validation, Internal, Unauthorized) to return consistent API responses.

### Error Envelope Schema
When an error occurs, the API returns a standardized JSON structure:
```json
{
  "status": "error",
  "error": {
    "code": "ERR_CONTENT_NOT_FOUND",
    "message": "The requested book was not found on our servers.",
    "details": {
      "book_id": "78ab67d2-9bf1-4401-a1e4"
    }
  }
}
```

### Go Error Implementation Example
```go
// shared/errors/errors.go
package errors

import "fmt"

type ErrorCode string

const (
	ErrNotFound     ErrorCode = "ERR_NOT_FOUND"
	ErrUnauthorized ErrorCode = "ERR_UNAUTHORIZED"
	ErrValidation   ErrorCode = "ERR_VALIDATION"
)

type DomainError struct {
	Code    ErrorCode
	Message string
	Err     error
}

func (e *DomainError) Error() string {
	if e.Err != nil {
		return fmt.Sprintf("[%s] %s: %v", e.Code, e.Message, e.Err)
	}
	return fmt.Sprintf("[%s] %s", e.Code, e.Message)
}
```

---

## 49. Security Model

### Purpose
To outline our defense-in-depth security architecture.

### Security Layers
We secure our application boundaries across multiple abstraction layers:

```mermaid
flowchart TD
    Cloudflare[Edge Layer: Cloudflare WAF, DDOS Shield] --> Nginx[Routing Layer: NGINX SSL Termination, Rate Limiter]
    Nginx --> GoBackend[Application Layer: Input Validation, JWT Verification, CSRF Guard]
    GoBackend --> Postgres[Database Layer: Row-Level Security, Encrypted Columns, Read Replicas]
```

### Threat & Mitigation Matrix
| Threat Vector | Severity | Mitigation Strategy |
| :--- | :--- | :--- |
| **SQL Injection** | Critical | Enforce parameterized queries via database drivers. |
| **Cross-Site Scripting (XSS)** | High | Enforce strict Content Security Policy (CSP) headers. |
| **Credential Stuffing** | High | Rate limiting login endpoints, Argon2id password hashing.|
| **Data Breach (at rest)** | Critical | Database volume encryption, column-level PII encryption. |

---

## 50. Encryption Strategy

### Purpose
To define the encryption standards applied to data in transit and at rest.

### Explanation
We encrypt all sensitive communications and data stores to safeguard user privacy and satisfy regulatory compliance requirements.

### Encryption Specifications
*   **Data in Transit:** Enforce TLS 1.3 with secure cipher suites (e.g., TLS_AES_256_GCM_SHA384).
*   **Data at Rest:** All disk volumes in our Kubernetes cluster are encrypted using AES-256.
*   **PII Fields:** Sensitive columns (such as email addresses and user names) are encrypted at the application level using AES-256-GCM before writing to PostgreSQL, ensuring that database read access alone does not expose customer identities.

---

## 51. Performance Targets

### Purpose
To define the Service Level Objectives (SLOs) that govern system responsiveness and throughput.

### Performance Targets Table
| Metric Description | Target Metric Value | Measurement Strategy |
| :--- | :--- | :--- |
| **API Latency (Read Paths)** | p50 < 50ms, p99 < 200ms | Prometheus histogram metric tracking |
| **API Latency (Write Paths)**| p50 < 100ms, p99 < 300ms | Prometheus histogram metric tracking |
| **Search Queries** | p95 < 100ms | OpenSearch search performance metrics |
| **AI Stream First Token** | < 800ms | Python FastAPI integration logging |
| **Max Concurrent Users** | 100,000 active users | Load testing simulations with k6 |
| **System Uptime** | 99.9% availability | Prometheus scrape checks |

---

## 52. Scalability Plan

### Purpose
To outline the strategies for scaling the application as traffic volumes increase.

### Horizontal Auto-scaling Policies
Application pods scale horizontally inside Kubernetes based on target metrics:
*   **Scale Up Trigger:** If average CPU utilization exceeds 70% or active HTTP requests exceed 1,000 per pod for 3 consecutive minutes, spin up additional pods.
*   **Scale Down Trigger:** If CPU utilization drops below 40% for 10 minutes, scale down pods to optimize resource usage.

### Database Scaling Strategies
1.  **Read Replicas:** Route all read operations (queries) to dedicated read replicas, reserving the primary master node for write transactions.
2.  **Partitioning:** Partition large tables (e.g., `knowledge_ledger_entries`) by time range (e.g., monthly partitions) to keep index sizes small and queries fast.

---

## 53. Disaster Recovery

### Purpose
To define the Recovery Point Objective (RPO), Recovery Time Objective (RTO), and failover procedures.

### Disaster Recovery Targets
*   **RPO (Recovery Point Objective):** Target < 5 minutes (maximum acceptable data loss interval).
*   **RTO (Recovery Time Objective):** Target < 15 minutes (maximum acceptable system recovery window).

### Failover Procedures
1.  **Failover Trigger:** Automated health checks detect primary database node failure.
2.  **Replication Check:** Verify replica synchronization status.
3.  **Promote Replica:** Promote the healthiest read replica to primary master database node.
4.  **Route Updates:** Update application configuration maps to route write traffic to the new master node.

---

## 54. Backup Strategy

### Purpose
To detail the database backup and validation procedures.

### Backup Schedule
*   **Full Backups:** Executed daily at 01:00 UTC, encrypted using AES-256 and uploaded to S3-compatible cloud storage.
*   **Incremental Backups:** Write-Ahead Logs (WAL) are archived to S3 object storage every 60 seconds, enabling Point-In-Time Recovery (PITR).
*   **Validation Tests:** An automated restore pipeline deploys backup archives to an isolated staging environment weekly to verify data integrity.

---

## 55. Coding Standards

### Purpose
To document the code style guidelines and engineering practices for our Go backend.

### Go Code Style Rules
*   **Interface Segregation:** Accept interfaces, return concrete structs.
*   **Explicit Error Checks:** Every error returned must be handled or explicitly wrapped:
    ```go
    if err != nil {
        return fmt.Errorf("failed to fetch user metadata: %w", err)
    }
    ```
*   **Table-Driven Testing:** Use table-driven patterns to write consistent unit tests:
    ```go
    func TestCalculateXP(t *testing.T) {
        tests := []struct {
            name     string
            input    int
            expected int
        }{
            {"regular session", 10, 100},
            {"short session", 2, 20},
        }
        for _, tt := range tests {
            t.Run(tt.name, func(t *testing.T) {
                // Test implementation goes here
            })
        }
    }
    ```

---
## 56. Naming Conventions

### Purpose
To establish consistent naming conventions across all layers of the NIBLAN system, including codebases, databases, APIs, git repositories, and infrastructure modules.

### Coding & System Layer Naming Rules
| Component | Naming Rule | Correct Example | Incorrect Example |
| :--- | :--- | :--- | :--- |
| **Go Packages** | Singular, lowercase, short words. | `user`, `content`, `auth` | `users`, `user_module` |
| **Go Structs** | PascalCase, descriptive nouns. | `ReadingProgress` | `readingProgress` |
| **Database Tables** | Lowercase, snake_case, plural nouns. | `user_accounts`, `books` | `UserAccounts`, `book` |
| **Database Keys** | Snake_case, descriptive suffixes. | `pk_user_id`, `fk_book_id` | `UserPK`, `book_foreign` |
| **REST Endpoints** | Lowercase, kebab-case, plural nouns. | `/api/v1/user-profiles` | `/api/v1/userProfile` |
| **Frontend Components**| PascalCase, self-descriptive. | `ReadingRoomCard.tsx` | `readingroomcard.tsx` |
| **Infrastructure Variables**| UPPERCASE, snake_case. | `DATABASE_REPLICA_URL` | `DbReplicaUrl` |

---

## 57. Folder Structure

### Purpose
To define the directory tree structure for the NIBLAN repository, organizing applications, shared libraries, deploy configurations, and developer tools.

### Repository Directory Tree
```
NIBLAN/
  apps/
    backend/                   # Go modular monolith backend
      cmd/
        api/                    # REST and WebSocket application entry point
        worker/                 # Background job worker entry point
        migrate/                # Database schema migration runner
      internal/
        config/                 # Environment config mappings
        bootstrap/              # Application dependency injection wire framework
        modules/                # Domain isolated business modules
          user/                 # User domain module
            handler/            # HTTP delivery handlers
            service/            # Business use cases
            repository/         # Postgres and Redis database interface models
            domain/             # Domain aggregates, entities, and value objects
            dto/                # Request/response transfer schemas
            routes.go           # Route definitions
          content/              # Content domain module
          ai/                   # AI integration module
          knowledge forest/         # Knowledge Forest and Knowledge Score module
          social/               # Social activities and Reading Rooms
          search/               # Search indexing and query interfaces
          notification/         # Multi-channel notification pipeline
          payment/              # Subscription and Stripe logic
        shared/                 # Domain-agnostic utility modules
          middleware/           # Router middleware (Auth, CORS, Rate Limit)
          errors/               # Structured error envelopes
          events/               # Internal Event Bus definitions
          database/             # Relational driver setups
          cache/                # Redis connection configuration
          logger/               # Structured logging wrappers
      Dockerfile                # Multistage production Docker build
      go.mod
    frontend/                   # Next.js web application
      src/
        app/                    # Next.js App Router directories
        components/             # UI elements (Shadcn/UI components)
        hooks/                  # Custom React hooks
        services/               # API query services
        store/                  # State management configurations (Zustand)
      Dockerfile
    ai-service/                 # FastAPI Python AI and RAG module
      app/
        api/                    # REST endpoints
        rag/                    # Embedding and Vector store queries
      Dockerfile
  infrastructure/
    kubernetes/                 # K8s manifest files
      base/
      overlays/
        dev/
        staging/
        production/
    terraform/                  # Infrastructure IaC scripts
  deploy/
    scripts/                    # Setup automation utilities
    charts/                     # Helm deployment packages
```

---

## 58. Git Workflow

### Purpose
To detail the feature branching and code integration guidelines.

### Integration Workflow
1.  **Branch Creation:** Engineers pull a clean branch from `develop`. Branch names must match standard prefixes: `feature/JIRA-123-description` or `bugfix/JIRA-456-description`.
2.  **Pull Request Submission:** Once coding is complete, the developer submits a PR targeting the `develop` branch.
3.  **Peer Reviews:** At least two senior engineers must review the code, verify test coverage, and approve the PR before merge.
4.  **Automatic Scans:** CI pipelines must successfully execute all unit tests, linters, and vulnerability scans.
5.  **Merge Rule:** Enforce `Squash and Merge` for feature branches to keep the git commit history clean and readable.

---

## 59. Branching Strategy

### Purpose
To map the branching model across environments, tracking code progression from local development to production.

### Git Branching Model
```mermaid
gitGraph
    commit
    branch develop
    checkout develop
    commit
    branch feature/Knowledge Score-101
    checkout feature/Knowledge Score-101
    commit
    commit
    checkout develop
    merge feature/Knowledge Score-101
    branch release/v1.0.0
    checkout release/v1.0.0
    commit
    checkout main
    merge release/v1.0.0 tag: "v1.0.0"
    checkout develop
    merge release/v1.0.0
```

---

## 60. Release Strategy

### Purpose
To define versioning protocols, deployment schedules, and feature rollout strategies.

### Release Standards
*   **Semantic Versioning (SemVer):** Version releases follow the `MAJOR.MINOR.PATCH` format.
*   **Feature Flags:** Utilize feature flags to decouple code deployments from feature releases, enabling progressive rollouts to target user groups.
*   **Release Cadence:** Minor and patch releases are scheduled weekly, while major releases are aligned with product marketing roadmap milestones.

---

## 61. Deployment Strategy

### Purpose
To detail the Kubernetes deployment configuration, zero-downtime updates, and health checking rules.

### Kubernetes Deployment Lifecycle
```mermaid
flowchart TD
    TriggerRelease[Commit Merged to main] --> BuildImage[Build & Tag Docker Image]
    BuildImage --> PushRegistry[Push Image to Container Registry]
    PushRegistry --> UpdateManifest[Update Helm Values File]
    UpdateManifest --> K8sRollout[Kubernetes Rolling Update]
    K8sRollout --> HealthProbes{Liveness & Readiness Probes Pass?}
    HealthProbes -->|Yes| Complete[Release Succeeded]
    HealthProbes -->|No| Rollback[Automated Rollback to Previous Stable Version]
```

---

## 62. Environment Strategy

### Purpose
To define environment boundaries and access controls.

### Environment Specification Matrix
| Environment | Primary Purpose | Database Content | Access Limits | Domain Pattern |
| :--- | :--- | :--- | :--- | :--- |
| **Local** | Local developer testing. | Seeded mock datasets | Developers only | `localhost:3000` |
| **Development**| CI pipeline merge verification. | Anonymized mock data | Developers, QA leads | `dev.NIBLAN.io` |
| **Staging** | Pre-production testing and QA. | Cloned production data | QA, product leads | `staging.NIBLAN.io`|
| **Production** | Live system user traffic. | Production database | System Administrators | `NIBLAN.io` |

---

## 63. Testing Strategy

### Purpose
To define the testing pipeline hierarchy and validation metrics.

### Testing Pyramid
```
      [ E2E / UI Tests ]        <-- Playwright / Cypress (Target: Critical paths)
     [ Integration Tests ]       <-- Database queries, external APIs, and cache
    [ Unit / Handler Tests ]      <-- Table-driven tests (Target: >80% coverage)
```

---

## 64. CI/CD Strategy

### Purpose
To document the steps of the CI/CD pipeline automation.

### Pipeline Stages
*   **Stage 1: Code Validation:** Execute Go linters (`golangci-lint`) and code format checks.
*   **Stage 2: Unit Testing:** Run the unit test suite and generate code coverage reports.
*   **Stage 3: Vulnerability Scanning:** Scan codebase for hardcoded credentials and audit Docker files.
*   **Stage 4: Container Build:** Compile and build multi-stage production Docker images.
*   **Stage 5: Deployment:** Deploy application container updates to staging and production Kubernetes environments.

---

## 65. Future Microservices Migration

### Purpose
To outline the roadmap and strategies for migrating the modular monolith backend into microservices.

### Migration Roadmap
```mermaid
flowchart TD
    Monolith[Modular Monolith Backend] --> IdentifyBoundaries[Identify Clean Bounded Contexts]
    IdentifyBoundaries --> IsolateSchema[Isolate Database Schemas]
    IsolateSchema --> StranglerFig[Apply Strangler Fig Pattern: Extract Modules]
    StranglerFig --> ServiceA[User Microservice]
    StranglerFig --> ServiceB[Content Microservice]
    StranglerFig --> ServiceC[Knowledge Forest Microservice]
    ServiceA --> InterServiceComm{Service Communication}
    ServiceB --> InterServiceComm
    ServiceC --> InterServiceComm
    InterServiceComm -->|Sync API calls| gRPC[gRPC Interfaces]
    InterServiceComm -->|Async events| EventBroker[Event Broker: Kafka]
```

---

## 66. Risks

### Purpose
To document the primary risks facing the platform and outline corresponding mitigation plans.

### Risk Register Table
| Risk ID | Category | Risk Description | Prob. | Impact | Risk Score | Mitigation Plan |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **R-001** | Scalability | Database queries lock under heavy concurrent traffic. | Med | High | High | Enforce database indexing, implement read-replicas, and optimize caching. |
| **R-002** | Operations | Third-party AI API changes introduce breaking changes. | Med | Med | Med | Build an abstraction layer and maintain local backup models. |
| **R-003** | Security | Malicious users exploit WebSocket connections. | Med | High | High | Implement strict authentication checks on WebSocket connections. |
| **R-004** | Compliance | Failure to delete user data properly violates GDPR. | Low | High | Med | Implement a background worker to handle user deletion requests. |

---

## 67. Assumptions

### Purpose
To document the assumptions that guide the architectural design of NIBLAN.

### Architectural Assumptions
*   **Network Stability:** The backend operates under the assumption of network connectivity between Kubernetes clusters, Postgres, and Redis.
*   **Scale Growth:** Initial scale starts at 10,000 monthly active users (MAU), scaling to 1,000,000 MAU within twelve months of release.
*   **Development Skills:** The development team possesses strong capabilities in Go backend development and React frontend patterns.

---

## 68. Appendix

### A. Glossary of Terms
*   **DDD (Domain-Driven Design):** An approach to software development that centers the design on a domain model representing the business domain's concepts and rules.
*   **Aggregate:** A cluster of domain objects (Entities and Value Objects) that can be treated as a single unit.
*   **Aggregate Root:** The primary entity of an Aggregate through which all external interactions are routed to guarantee invariants.
*   **Entity:** A domain object defined by its unique identity rather than its attributes.
*   **Value Object:** A domain object defined entirely by its attributes; it has no identity and is immutable.
*   **Repository:** An abstraction layer over the data persistence infrastructure to retrieve and store aggregates.
*   **Domain Service:** A service that carries domain logic that does not naturally belong to a specific entity or value object.
*   **Application Service:** A service coordinating domain objects and transactions to execute user use cases; it contains no business rules.
*   **CQRS (Command Query Responsibility Segregation):** An architectural pattern that separates read and update operations for a data store.
*   **Outbox Pattern:** A pattern where domain events are written to an outbox table in the same transaction as state changes, ensuring at-least-once delivery.
*   **Saga:** A design pattern to manage distributed transactions across microservices through a sequence of local transactions and compensating transactions.
*   **Idempotency:** A property where an operation can be applied multiple times without changing the result beyond the initial application.
*   **Retry:** A pattern that attempts to re-execute a failed operation (often with exponential backoff) to handle transient failures.
*   **Circuit Breaker:** A pattern that prevents an application from repeatedly trying to execute an operation that is likely to fail, shielding system resources.
*   **Bulkhead:** An isolation pattern that partitions system resources (e.g., connection pools) to prevent a failure in one service from bringing down others.
*   **Event Bus:** A centralized infrastructure channel enabling publish-subscribe communication between decoupled modules or services.
*   **Event Sourcing:** A pattern where state changes are recorded as a chronological sequence of immutable event objects.
*   **Redis:** An in-memory key-value data structure store used as a database, cache, message broker, and leaderboard engine.
*   **OpenSearch:** A distributed, open-source search and analytics suite used for full-text search, vector search, and analytical queries.
*   **JWT (JSON Web Token):** A compact, URL-safe means of representing claims to be transferred between two parties, used for authentication.
*   **Access Token:** A short-lived token used to authenticate requests to protected APIs.
*   **Refresh Token:** A long-lived token used to obtain a new access token without requiring user re-authentication.
*   **WebSocket:** A communication protocol providing full-duplex communication channels over a single persistent TCP connection.
*   **Worker:** A background execution thread or process dedicated to handling asynchronous task queues.
*   **Job:** A single unit of work queued for asynchronous execution by background workers.
*   **Queue:** A first-in-first-out data structure used to distribute jobs to background worker processes.
*   **Projection:** A read model generated by processing event streams, optimized for fast querying.
*   **Read Model:** A data store schema optimized for query performance (CQRS read-side).
*   **Write Model:** A data store schema optimized for transactional safety and normalized domain logic updates (CQRS write-side).
*   **Knowledge Forest:** The visual representation of a user's cumulative learning progression, mapped as a growing forest.
*   **Reading Room:** A real-time virtual workspace where users synchronize reading sessions and communicate via WebSockets.
*   **Creator Economy:** The monetization ecosystem in NIBLAN supporting creator subscription models, tips, and content royalties.

### B. Environment Variables Reference
*   `APP_ENV`: Set environment context (`local`, `dev`, `staging`, `production`).
*   `DATABASE_URL`: Connection string for the primary PostgreSQL database.
*   `REDIS_URL`: Connection URL for the high-availability Redis Cluster.
*   `JWT_SECRET`: Signing key for encoding user JWT access tokens.
*   `STRIPE_SECRET_KEY`: Private key for accessing the Stripe payment gateway.

---


---

## 69. Architecture Decision Records (ADR)

### Purpose
To document the critical architectural decisions for the NIBLAN platform, providing historical context, rationales, alternatives evaluated, and criteria for future re-evaluations.

### Explanation
Architectural Decision Records (ADRs) capture the "why" behind key system characteristics. By keeping these decisions in version control, the engineering team maintains structural integrity and prevents architectural drift.

### ADR Summary Matrix
| ADR ID | Decision Title | Status | Primary Driver | Target File / Location |
| :--- | :--- | :--- | :--- | :--- |
| **ADR-001** | Selection of Go for Backend Core | Approved | Concurrency & Performance | `docs/ADR/001-Backend-Go.md` |
| **ADR-002** | PostgreSQL for Relational Storage | Approved | ACID Compliance & JSONB | `docs/ADR/002-Postgres.md` |
| **ADR-003** | Next.js for Frontend Web | Approved | Server-side Rendering & SEO | `docs/ADR/003-Nextjs.md` |
| **ADR-004** | Redis for In-Memory States & PubSub | Approved | Low Latency & Rich Structures | `docs/ADR/004-Redis.md` |
| **ADR-005** | OpenSearch for Multi-Language Search| Approved | Text Analyzers & Vector Search | `docs/ADR/005-OpenSearch.md` |
| **ADR-006** | Docker for Containerization | Approved | Portability & Consistency | `docs/ADR/006-Docker.md` |
| **ADR-007** | Kubernetes for Cluster Orchestration| Approved | Declarative Scaling & Healing | `docs/ADR/007-Kubernetes.md` |
| **ADR-008** | Modular Monolith (V1 Architecture) | Approved | Simple Dev & Deployment | `docs/ADR/008-Modular-Monolith.md` |
| **ADR-009** | Event-Driven Architecture Pattern | Approved | Decoupling & Async Processing| `docs/ADR/009-Event-Driven.md` |

### ADR-001: Go for Backend Core
*   **Context:** The NIBLAN backend must handle high concurrency, low latency, and lightweight resource requirements under heavy API and WebSocket traffic.
*   **Problem:** Choose a backend language that guarantees sub-50ms API read times, simple dependency management, and high developer velocity.
*   **Decision:** Standardize the backend on Go.
*   **Alternatives Considered:** Java (rejected due to high memory footprint and GC tuning complexity), Node.js (rejected due to single-thread CPU bottlenecks), Rust (rejected due to steep learning curve and slower initial velocity).
*   **Trade-offs:** We lose advanced compiler-enforced safety mechanics (like Rust's borrow checker) but gain compile speed and rapid team scaling.
*   **Consequences:** Compile times remain under 10 seconds; runtime overhead is minimal; native goroutines simplify concurrent scheduling.
*   **Future Revisit Conditions:** If system requirements demand hard real-time execution bounds (microsecond latency), evaluate Rust for specific sub-services.

### ADR-002: PostgreSQL for Relational Storage
*   **Context:** NIBLAN requires strict transactions for payments, knowledge forest calculations, and profile relations.
*   **Problem:** Select a database that handles highly relational domain models while offering extensibility for unstructured documents.
*   **Decision:** PostgreSQL as the single relational database engine.
*   **Alternatives Considered:** MySQL (rejected due to weaker JSON handling and licensing constraints), MongoDB (rejected due to lack of cross-document transaction safety), CockroachDB (rejected due to high operational cost at MVP stage).
*   **Trade-offs:** PostgreSQL does not scale writes horizontally out-of-the-box, meaning we must manage read-replicas and partitioning.
*   **Consequences:** Complete transaction reliability, fast JSONB processing for flexible schemas, and rich index structures.
*   **Future Revisit Conditions:** Scale beyond 100,000 writes/sec or transition to distributed globally-sharded clusters (e.g., CockroachDB).

### ADR-003: Next.js for Frontend Web
*   **Context:** NIBLAN content needs high organic discoverability and search-engine indexability.
*   **Problem:** Choose a React-based web framework that combines static generation for catalog items with dynamic renders for interactive Reading Rooms.
*   **Decision:** Next.js with TypeScript and App Router.
*   **Alternatives Considered:** Single Page App React (rejected due to poor SEO performance), Remix (rejected due to smaller community and lesser ecosystem tooling).
*   **Trade-offs:** Higher server side CPU resource usage and complex deployment configurations compared to standard static SPAs.
*   **Consequences:** Optimal Web Vitals score, sub-second LCP times, and robust SEO rendering pipelines.
*   **Future Revisit Conditions:** Significant framework performance regressions or shift to fully edge-native frameworks.

### ADR-004: Redis for In-Memory States
*   **Context:** Knowledge Forest leaderboards, active room channels, and session cache items require microsecond response times.
*   **Problem:** Choose an in-memory database that natively supports sorted sets, event streaming, and pub/sub.
*   **Decision:** Redis Cluster.
*   **Alternatives Considered:** Memcached (rejected due to lack of data structures beyond simple strings), Dragonfly (rejected due to relative community immaturity).
*   **Trade-offs:** High memory cost since all data sits in RAM; persistence guarantees are weaker than Postgres.
*   **Consequences:** Zero-latency leaderboards, scalable rate limiting, and seamless WebSocket coordination across pods.
*   **Future Revisit Conditions:** Redis licensing modifications impacting production usage or cloud provider support limits.

### ADR-005: OpenSearch for Search
*   **Context:** Book indexing and semantic fuzzy searches must support multi-language tokenizers and k-NN vector queries.
*   **Problem:** Select an open-source, highly scalable search engine.
*   **Decision:** OpenSearch.
*   **Alternatives Considered:** Elasticsearch (rejected due to license changes), Meilisearch (rejected due to lack of native k-NN index scaling).
*   **Trade-offs:** High JVM memory footprint and index storage overhead.
*   **Consequences:** Scalable search clusters, vector search integration, and powerful multi-language analyzer pipelines.
*   **Future Revisit Conditions:** If cloud providers offer cost-optimized vector alternatives that render dedicated clusters redundant.

### ADR-006: Docker for Containerization
*   **Context:** Application environments must be identical across local dev, staging, and production clusters.
*   **Problem:** Standardize runtime environments to prevent "it works on my machine" errors.
*   **Decision:** Build Docker containers using multi-stage builds.
*   **Alternatives Considered:** Direct binary deployments (rejected due to host dependency drift).
*   **Trade-offs:** Container registry storage costs and compilation step additions.
*   **Consequences:** Consistent, isolated environments, small production image sizes, and fast deployments.
*   **Future Revisit Conditions:** Industry emergence of superior, lighter virtualization options (e.g., WASM runtimes).

### ADR-007: Kubernetes for Cluster Orchestration
*   **Context:** Scaling dozens of Go API nodes, Python FastAPI AI nodes, and monitoring agents.
*   **Problem:** Select an orchestration platform that manages scaling, self-healing, rolling updates, and network discovery.
*   **Decision:** Kubernetes (managed clusters).
*   **Alternatives Considered:** Docker Swarm (rejected due to limited feature set and scaling issues), Nomad (rejected due to smaller ecosystem).
*   **Trade-offs:** High learning curve and configuration file overhead.
*   **Consequences:** Automated auto-scaling, infrastructure-as-code portability, and declarative cluster management.
*   **Future Revisit Conditions:** High cloud costs leading to bare-metal migration or transition to specialized serverless container frameworks.

### ADR-008: Modular Monolith (V1 Architecture)
*   **Context:** The architecture of NIBLAN must support rapid feature evolution while remaining prepared for future microservices splits.
*   **Problem:** Avoid premature microservices overhead while maintaining strict domain separation.
*   **Decision:** Modular Monolith architecture.
*   **Alternatives Considered:** Pure Microservices (rejected due to high deployment complexity and communication latencies in early stage).
*   **Trade-offs:** Monolithic build times and unified release cycles.
*   **Consequences:** Clean interface-based module communication, simple deployments, and low early-stage latency.
*   **Future Revisit Conditions:** When individual modules require independent scaling patterns or different deployment cadences.

### ADR-009: Event-Driven Architecture Pattern
*   **Context:** Processing side-effects like Knowledge Score allocation, audit logging, and search indexing must not block main HTTP request threads.
*   **Problem:** Decouple transaction routes from operational side-effects.
*   **Decision:** Event-driven architecture with Redis Streams.
*   **Alternatives Considered:** Synchronous HTTP calls (rejected due to performance degradation and cascading failures).
*   **Trade-offs:** Eventual consistency, asynchronous debugging complexity, and retry management overhead.
*   **Consequences:** Sub-50ms API response times, fault-tolerant worker processing, and loose coupling of business domains.
*   **Future Revisit Conditions:** Scalability thresholds requiring transition to Apache Kafka or RabbitMQ.

---

## 70. Quality Attributes

### Purpose
To define the critical system attributes, quality metrics, and architectural mechanisms that guarantee NIBLAN's enterprise-grade operations.

### Explanation
Quality attributes (non-functional requirements) measure system behavior. We document our strategies and metrics to keep the engineering team focused on operational excellence.

### Quality Attribute Matrix
| Attribute | Primary Driver | Core Mechanism | Target Metric |
| :--- | :--- | :--- | :--- |
| **Availability** | Multi-replica workloads | K8s replication controllers, health probes | 99.9% uptime |
| **Reliability** | Transaction safety | PostgreSQL transactional bounds, event retries | < 0.1% transaction failure |
| **Maintainability**| Domain isolation | DDD boundaries, interface abstractions | SonarQube Quality Gate A |
| **Extensibility** | Open-closed design | Clean architecture, event-driven triggers | New module setup < 1 day |
| **Scalability** | Horizontal scaling | Stateless pods, K8s HPA, Redis cluster | Scale from 10K to 10M MAU |
| **Performance** | Low Latency | Redis caching, SQL indexing, CDN caching | p95 HTTP read < 50ms |
| **Testability** | Table-driven testing | Dependency injection, interfaces, mocking | > 80% test coverage |
| **Security** | Zero Trust | TLS 1.3, JWT auth, AES DB encryption, WAF | A+ rating on SSL Labs |
| **Recoverability** | Backup protocols | Point-in-time recovery, weekly dry-runs | RTO < 15m, RPO < 5m |
| **Observability** | Telemetry | OpenTelemetry, Prometheus, Jaeger traces | Trace propagation > 99.9% |
| **Portability** | Platform neutrality | Docker packaging, Standard SQL queries | Cloud-agnostic execution |
| **Usability** | User retention | i18n, LTR/RTL support, sub-second loads | WCAG 2.1 AA compliant |

### Availability
*   **Purpose:** Ensure that the NIBLAN platform remains operational for global users.
*   **Importance:** Downtime results in loss of engagement, tournament progression failures, and customer churn.
*   **Design Decisions:** Deploy multi-replica configurations across isolated cloud availability zones.
*   **Architecture Support:** Kubernetes monitors pod health and automatically restarts failed instances.
*   **Metrics:** Uptime percentage: Target 99.9%.
*   **Future Goals:** Active-active multi-region database replication to achieve 99.99% availability.

### Reliability
*   **Purpose:** Guarantee consistent and correct system performance under all operating conditions.
*   **Importance:** Data corruption or lost Knowledge Score updates ruin user trust in the knowledge forest system.
*   **Design Decisions:** Database writes are wrapped in strict ACID transactions.
*   **Architecture Support:** Redis Streams guarantee at-least-once message delivery with explicit acknowledgments.
*   **Metrics:** Zero-error rates in payment and Knowledge Score calculation pathways.
*   **Future Goals:** Implement distributed transaction mechanisms (Saga pattern) during microservices migration.

### Maintainability
*   **Purpose:** Keep the codebase easy to modify, debug, and refactor.
*   **Importance:** Spaghetti code slows down feature development and increases regression bugs.
*   **Design Decisions:** Strictly enforce layered boundaries (Presentation -> Application -> Domain -> Infrastructure).
*   **Architecture Support:** Modular monolith design isolates domains inside independent Go packages.
*   **Metrics:** Cycle time for features, static code quality ratings (SonarQube).
*   **Future Goals:** Automated linting rules that fail PR builds if circular dependencies are introduced.

### Extensibility
*   **Purpose:** Allow easy integration of new features, such as the future Creator Economy.
*   **Importance:** Business models evolve; the system must adapt without structural rewrites.
*   **Design Decisions:** Domain models communicate exclusively using abstract interfaces and events.
*   **Architecture Support:** New modules subscribe to existing event topics without modifying publishing code.
*   **Metrics:** Engineering effort (developer days) to build a new independent integration module.
*   **Future Goals:** Exposed developer API keys and webhooks for external third-party integrations.

### Scalability
*   **Purpose:** Handle exponential user growth without performance degradation.
*   **Importance:** Launch events and viral campaigns can double concurrent traffic overnight.
*   **Design Decisions:** Stateless application nodes scale horizontally.
*   **Architecture Support:** Auto-scaling groups trigger new K8s pods as CPU or request metrics spike.
*   **Metrics:** Request throughput (RPS) and CPU utilization scaling efficiency.
*   **Future Goals:** Auto-sharding of PostgreSQL instances as user volumes cross scale boundaries.

### Performance
*   **Purpose:** Provide a fast, responsive user interface.
*   **Importance:** High latency degrades user knowledge growth and directly impacts user retention metrics.
*   **Design Decisions:** Multi-layer cache pipeline (Edge -> Redis cache -> Database queries).
*   **Architecture Support:** Database indexes, parameterized queries, and optimized JSONB payloads.
*   **Metrics:** Read path latency p95 < 50ms, Search latency < 100ms.
*   **Future Goals:** Edge side rendering using globally distributed serverless functions.

### Testability
*   **Purpose:** Enforce validation of business logic.
*   **Importance:** Manual testing slows down release cycles and leads to regression issues.
*   **Design Decisions:** Inject mock interfaces into domain structures during test setup.
*   **Architecture Support:** Separation of repository interfaces from database drivers allows isolation of mock logic.
*   **Metrics:** Test coverage target: > 80% code coverage.
*   **Future Goals:** Execute automated end-to-end user scenarios using Playwright on every merge candidate.

### Security
*   **Purpose:** Safeguard data from unauthorized access or breaches.
*   **Importance:** Regulatory non-compliance (GDPR) leads to heavy fines and brand damage.
*   **Design Decisions:** Implement a Zero-Trust network layout inside Kubernetes.
*   **Architecture Support:** Enforce database volume encryption, transit TLS 1.3, and JWT validation.
*   **Metrics:** Code security rating, vulnerability counts in container images.
*   **Future Goals:** Automated dynamic application security testing (DAST) in build pipelines.

### Recoverability
*   **Purpose:** Restore system operations quickly after catastrophic failures.
*   **Importance:** Hardware failures and region outages must not lead to permanent data loss.
*   **Design Decisions:** Establish daily full encrypted S3 backups with continuous WAL archiving.
*   **Architecture Support:** PostgreSQL streaming replication with automated promotion of replicas.
*   **Metrics:** RTO < 15 minutes, RPO < 5 minutes.
*   **Future Goals:** Regular automated disaster recovery dry-run drills with no manual configuration.

### Observability
*   **Purpose:** Provide full transparency into system execution states.
*   **Importance:** Distributed debugging is impossible without trace maps.
*   **Design Decisions:** Standardize logs on JSON formatted structures.
*   **Architecture Support:** Trace propagation using OpenTelemetry standards across all nodes.
*   **Metrics:** Correlation ID coverage on log outputs (Target: 100%).
*   **Future Goals:** Implement AI-powered anomaly detection alerts based on log patterns.

### Portability
*   **Purpose:** Run NIBLAN on any public cloud or on-premise hardware setup.
*   **Importance:** Avoid dependency lock-in with specific cloud infrastructure providers.
*   **Design Decisions:** Standardize all software deployment models on Kubernetes and Docker.
*   **Architecture Support:** Use Terraform to manage cloud-agnostic resources.
*   **Metrics:** Engineering hours needed to redeploy the entire platform to a new cloud provider.
*   **Future Goals:** Support deployment of localized AI workloads on hybrid edge nodes.

### Usability
*   **Purpose:** Deliver a fast, inclusive, and accessible interface.
*   **Importance:** Usability improves conversion rates and ensures accessibility compliance.
*   **Design Decisions:** Fully support RTL layouts, standard internationalization protocols, and keyboard accessibility.
*   **Architecture Support:** Dynamic browser optimization features embedded inside Next.js components.
*   **Metrics:** Google Lighthouse accessibility score: Target > 95.
*   **Future Goals:** Seamless multi-device synchronization of interactive sessions.

---

## 71. Capacity Planning

### Purpose
To define the infrastructure scaling phases and node requirements as user volume grows.

### Explanation
To manage costs and prevent resource bottlenecks, we outline the exact CPU, memory, database, and caching configurations required to support different scales of monthly active users.

### Capacity Requirements Table
| Resource Metric | Phase 1: 10K Users | Phase 2: 100K Users | Phase 3: 1M Users | Phase 4: 10M Users |
| :--- | :--- | :--- | :--- | :--- |
| **API Pods (Go)** | 2 replicas | 5 replicas | 20 replicas | 100 replicas |
| **API CPU Allocation**| 2 Cores total | 10 Cores total | 40 Cores total | 200 Cores total |
| **API RAM Allocation**| 4 GB total | 20 GB total | 80 GB total | 400 GB total |
| **AI Pods (FastAPI)**| 1 replica | 3 replicas | 10 replicas | 50 replicas |
| **Database Instance** | 1x PostgreSQL (2 vCPU) | Master + 1 Replica | Master + 3 Replicas | Master + 10 Replicas |
| **Database Storage** | 50 GB SSD | 500 GB SSD | 5 TB SSD | 50 TB SSD |
| **Redis Instance** | 1x Redis Cache (1 GB)| Redis Master/Replica | 3-node Redis Cluster | 9-node Redis Cluster |
| **WebSocket Sockets** | < 1,000 | < 10,000 | < 100,000 | < 1,000,000 |
| **Search Engine Nodes**| 1x Node | 3x Nodes (Cluster) | 6x Nodes (Cluster) | 20x Nodes (Cluster) |
| **Bandwidth (Monthly)**| 500 GB | 5 TB | 50 TB | 500 TB |

### Infrastructure Scaling Topology
```mermaid
flowchart TD
    UserTraffic[Incoming User Traffic] --> WAF[Cloudflare WAF / CDN]
    WAF --> LoadBalancer[Load Balancer]
    
    subgraph K8sScaling [Kubernetes Pod Scaling Topology]
        LoadBalancer -->|10K Scale: 2 Pods| MonolithSmall[Go API Monolith]
        LoadBalancer -->|1M Scale: HPA scaling| MonolithLarge[Go API Monolith Cluster]
    end
    
    subgraph StorageScaling [Storage Scaling Topology]
        MonolithLarge -->|Writes| PostgresMaster[(Postgres Master)]
        PostgresMaster -->|Sync Replication| Replica1[(Postgres Read Replica 1)]
        PostgresMaster -->|Sync Replication| Replica2[(Postgres Read Replica 2)]
        MonolithLarge -->|Reads| Replica1
        MonolithLarge -->|Reads| Replica2
    end
```

---

## 72. Infrastructure Cost Estimation

### Purpose
To estimate the monthly hosting and infrastructure costs associated with scaling NIBLAN from development to enterprise operations.

### Cost Breakdown Table (Monthly USD)
| Component | Dev Environment | MVP Stage (10K) | Startup Stage (100K) | Growth Stage (1M) | Enterprise (10M) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **App Servers (K8s)**| $50 | $150 | $500 | $2,000 | $10,000 |
| **Database (Postgres)**| $25 | $100 | $300 | $1,200 | $6,000 |
| **Cache (Redis)** | $10 | $30 | $150 | $600 | $2,500 |
| **Search (OpenSearch)**| $30 | $100 | $400 | $1,500 | $8,000 |
| **Object Storage (S3)**| $10 | $50 | $250 | $1,000 | $5,000 |
| **CDN & Security** | $0 (Free tier) | $200 | $500 | $2,000 | $10,000 |
| **Observability Stack**| $25 | $100 | $300 | $1,000 | $5,000 |
| **AI LLM APIs** | $50 | $500 | $3,000 | $15,000 | $80,000 |
| **Total Monthly Cost**| **$200** | **$1,230** | **$5,400** | **$24,300** | **$126,500** |

---

## 73. Dependency Matrix

### Purpose
To define the communication rules and boundary limits between NIBLAN modules.

### Dependency Matrix Table
| Module Name | Allowed Dependencies | Forbidden Dependencies | Communication Channels |
| :--- | :--- | :--- | :--- |
| **Identity/Auth** | Shared Utilities | Content, Knowledge Forest, Social | Synchronous REST |
| **Content** | Identity/Auth, Utilities | Knowledge Forest, Social, Payment | Async Events, REST |
| **Knowledge Forest** | Identity/Auth, Utilities | Content, Social, Payment | Redis Streams (Events) |
| **Social / Rooms** | Identity/Auth, Utilities | Content, Knowledge Forest, Payment | WebSockets, Events |
| **Payment** | Identity/Auth, Utilities | Content, Knowledge Forest, Social | Sync REST / Async Webhooks |
| **AI Companion** | Content, Utilities | Knowledge Forest, Social, Payment | FastAPI, REST |

### Dependency Flowchart
```mermaid
flowchart TD
    subgraph CoreServices [Core Monolith Module Communications]
        AuthModule[Identity & Auth Module]
        ContentModule[Content Module]
        GameModule[Knowledge Forest Module]
        SocialModule[Social & Reading Rooms]
        PaymentModule[Payment Module]
    end

    ContentModule -->|Sync Verify Token| AuthModule
    GameModule -->|Sync Verify Token| AuthModule
    SocialModule -->|Sync Verify Token| AuthModule
    PaymentModule -->|Sync Verify Token| AuthModule

    ContentModule -.->|Publish Event: content.chapter_read| GameModule
    GameModule -.->|Publish Event: knowledge_forest.milestone_reached| SocialModule
```

---

## 74. Data Classification

### Purpose
To categorize user and system data, outlining encryption, access controls, and retention policies.

### Classification Matrix
| Classification | Example Data Types | Encryption Rules (Transit / Rest) | Access Policy | Retention Policy |
| :--- | :--- | :--- | :--- | :--- |
| **Public** | Book catalog metadata, user Knowledge Forest state, display names. | TLS 1.3 / No column encryption | Publicly accessible | Indefinite |
| **Internal** | System performance metrics, debug logs, error codes. | TLS 1.3 / AES-256 Volume encryption| Read: Engineering team| 30 Days (Log retention)|
| **Confidential** | User subscription statuses, purchase history. | TLS 1.3 / AES-256 Volume encryption| Read: Finance, Support | 7 Years (Tax audit compliance) |
| **Restricted** | Password hashes, session tokens, email, payments. | TLS 1.3 / AES-256 Column encryption| Write only (System accounts)| GDPR-compliant (Delete on request) |

---

## 75. Secrets Management

### Purpose
To define security protocols for managing passwords, API keys, certificates, and database tokens.

### Explanation
Hardcoded credentials inside application code present severe security risks. NIBLAN stores and rotates secrets dynamically.

### Secrets Architecture
*   **Kubernetes Secrets:** Local dev and staging configurations leverage native Kubernetes secrets injected into pods as environment variables.
*   **HashiCorp Vault Integration:** Production clusters authenticate via Vault using Kubernetes Service Accounts to fetch database credentials dynamically, ensuring secrets are never written to disk.
*   **Rotation Schedule:** All third-party integration keys (Stripe, OpenAI) are rotated automatically every 90 days. Database passwords rotate monthly.
*   **Certificate Management:** Let's Encrypt certificates are managed and auto-renewed via K8s `cert-manager`.

---

## 76. API Rate Limiting

### Purpose
To protect the NIBLAN API endpoints from denial-of-service (DoS) attacks and brute-force attempts.

### Explanation
We use Redis to implement a Token Bucket rate-limiting algorithm at the NGINX gateway level, restricting the frequency of requests to prevent resource exhaustion.

### Rate Limiting Limits Table
| Endpoint Category | Window Size | Burst Allowance | Maximum Request Cap | HTTP Status on Expiry |
| :--- | :--- | :--- | :--- | :--- |
| **Authentication (/auth/*)**| 1 Minute | 5 Requests | 10 Requests | 429 Too Many Requests |
| **AI Companion (/ai/*)** | 1 Minute | 10 Requests | 30 Requests | 429 Too Many Requests |
| **Search Engine (/search)**| 1 Minute | 20 Requests | 60 Requests | 429 Too Many Requests |
| **Content API (/books/*)** | 1 Minute | 60 Requests | 120 Requests | 429 Too Many Requests |
| **Admin Operations** | 1 Minute | 10 Requests | 30 Requests | 429 Too Many Requests |
| **WebSockets (Connect)** | 1 Minute | 2 Requests | 5 Requests | 429 Too Many Requests |

---

## 77. API Versioning Strategy

### Purpose
To detail the protocol for updating API endpoints without breaking existing web and mobile client applications.

### Strategy Implementation
*   **URI Versioning:** Version indicators are embedded directly in the URL structure: `https://NIBLAN.io/api/v1/...`
*   **Backward Compatibility:** Field deletions, renaming, or type changes are prohibited inside active versions. Instead, append new optional fields.
*   **Breaking Changes Strategy:** When major shifts occur, increment the version tag to `/api/v2/`.
*   **Deprecation Policy:** Deprecated versions are supported for exactly 12 months after the release of a new version.
*   **Sunset Header:** Deprecated endpoints return a standard `Sunset` HTTP header specifying the end-of-life timestamp.

---

## 78. Feature Flags

### Purpose
To describe the architecture for progressive feature rollouts, canary testing, and emergency shutdowns.

### Explanation
Feature flags allow us to toggle runtime features on or off without redeploying code. This minimizes risk and enables testing features in production environments.

### Feature Flag Flow
```mermaid
flowchart TD
    ClientReq[Client Request] --> CheckFlags{Query Zustand/Backend Flag Cache}
    CheckFlags -->|canary-ai-companion = true| ServeNewAI[Render AI Companion UI]
    CheckFlags -->|canary-ai-companion = false| ServeOldAI[Render Static Book UI]
    
    AdminDashboard[Admin Flag Portal] -->|Modify State| RedisFlags[(Redis Flag Registry)]
    RedisFlags -->|Sync State| GoMonolith[Go Monolith Pods]
```

### Core Capabilities
*   **Canary Deployments:** Route a small percentage of request traffic (e.g., 5%) to new modules based on user ID hashing.
*   **Emergency Kill-Switch:** Toggle critical operational flags to immediately disable high-load modules (e.g., chat Rooms) under severe system stress.

---

## 79. Multi-Tenancy

### Purpose
To document the NIBLAN multi-tenancy model and analyze future SaaS scaling paths.

### Explanation
For Version 1.0.0, NIBLAN operates under a **Single-Tenant Shared Schema** model, serving global consumers from a single unified database. 

### Why Single-Tenant / Shared Database for V1
*   **Domain Consistency:** Knowledge Forest tournaments and leaderboards are global, requiring unified player indices.
*   **Reduced Overhead:** Minimizes database licensing costs and deployment footprint in early stages.

### Future Migration Path to Multi-Tenancy (B2B SaaS)
If NIBLAN pivots to sell dedicated corporate knowledge platforms, we will adopt a **Logical Partitioning Model**:
*   Introduce an `organization_id` tenant identifier as a foreign key on all transactional tables.
*   Enforce Postgres **Row-Level Security (RLS)** policies to restrict database views dynamically based on the user's active tenant authentication context.

---

## 80. Internationalization (i18n)

### Purpose
To details the strategies for localizing content, formats, languages, and layouts for a global audience.

### Explanation
As a global platform, NIBLAN must support users from multiple cultural backgrounds, including Right-to-Left (RTL) reading directions (e.g., Arabic, Hebrew) and localized currencies.

### Key Architectural Decisions
*   **Language Selection:** Next.js uses URL path routing to determine localization contexts (`/ar/books/123`, `/en/books/123`).
*   **RTL Layout Handling:** Tailwind CSS layouts utilize logic-based alignments (`start` instead of `left`, `end` instead of `right`) to support seamless RTL switching.
*   **Database Unicode Support:** Enforce PostgreSQL `UTF-8` character encoding on all databases to store Arabic, Cyrillic, and Asian alphabets correctly.
*   **Timezone Normalization:** Store all timestamps in the database in Coordinated Universal Time (UTC), formatting times locally on user devices.

---

## 81. AI Governance

### Purpose
To outline the control strategies for LLM prompt structures, hallucination detection, cost management, and security.

### Explanation
Deploying AI services requires robust governance to track model cost efficiency, maintain prompt versioning history, and prevent prompt injection vulnerabilities.

### AI Model Management Matrix
| Feature Goal | Selected Model | Fallback Model | Purpose | Safety Check |
| :--- | :--- | :--- | :--- | :--- |
| **Chapter Summaries** | OpenAI GPT-4o-mini | Mistral-7B (Local) | Fast, cost-efficient summaries | Length & consistency validation |
| **Interactive Chat** | OpenAI GPT-4o | Llama-3-70B (Local) | Complex contextual analysis | Prompt sanitization check |
| **Quiz Generation** | Claude 3.5 Haiku | Mistral-7B (Local) | Structured JSON outputs | Schema validation engine |

### Core Security Controls
*   **Prompt Versioning:** Prompts are versioned and stored in the code repository under `ai-service/prompts/` to ensure predictable outcomes.
*   **Prompt Injection Protection:** Input validation frameworks strip systemic tags (e.g., "ignore previous instructions") before sending prompts to LLMs.
*   **Moderation API Check:** Run all user inputs through moderation checks before calling processing models to prevent toxic queries.

---

## 82. Disaster Recovery Scenarios

### Purpose
To catalog critical component failure scenarios and outline precise mitigation and recovery flows.

### Disaster Scenario Recovery Flows
```mermaid
flowchart TD
    DBFail[Postgres Master Failure Detected] --> FailoverProc[Promote Read Replica to Master]
    FailoverProc --> UpdateEnv[Update App Config Map env values]
    UpdateEnv --> RestartWorkers[Kubernetes rolling restart of workers]

    RedisFail[Redis Cache Node Failure] --> SentinelTrigger[Sentinel promotes replica]
    SentinelTrigger --> ReconnectClients[Clients auto-reconnect via WebSocket]
```

### Incident Recovery Matrix
*   **Database Outage:** 
    *   *Action:* Trigger automated replica promotion via container orchestrator.
    *   *RTO:* 5 Minutes. *RPO:* < 10 Seconds.
*   **OpenAI API Outage:** 
    *   *Action:* Route active requests to local Llama-3 instances hosted in the K8s cluster.
    *   *RTO:* Instantaneous (automated router handler logic switch).
*   **Region Failure:** 
    *   *Action:* Update DNS records to route traffic to passive backup region.
    *   *RTO:* 15 Minutes. *RPO:* < 5 Minutes.

---

## 83. Engineering Principles

### Purpose
To detail the coding and software architecture rules enforced across the NIBLAN engineering organization.

### Core Engineering Rules
1.  **Never Expose Database Directly:** Domain entities must be converted to Data Transfer Objects (DTOs) before sending responses to clients.
2.  **No SELECT *:** All database queries must specify target columns explicitly to reduce payload size and protect database index utilization.
3.  **Repository Pattern:** Application services must communicate with repositories via abstract interfaces, decoupling storage implementations.
4.  **No Business Logic in HTTP Handlers:** Handlers are strictly limited to parsing requests, calling services, and returning responses.
5.  **Mandatory Struct Validation:** All incoming HTTP payloads must pass strict validation rules using struct tag validation libraries.

---

## 84. Architecture Fitness Functions

### Purpose
To define automated tests that check the compliance of the codebase with the architectural design principles outlined in this SAD.

### Explanation
We run automated architectural fitness checks during our CI pipeline executions to verify that developers do not introduce design violations.

### Automated Checks
*   **Dependency Validation (Go):** Utilize `go-arch-lint` to fail compilation builds if modules import prohibited directories (e.g., `user` importing `payment`).
*   **Test Coverage Gates:** CI builds fail if test coverage on modified packages falls below 80%.
*   **Linter Gates:** Reject PR integrations with code complexity scores exceeding threshold limits.

---

## 85. Threat Modeling

### Purpose
To analyze the security posture of NIBLAN using the STRIDE threat model framework.

### STRIDE Threat Model Matrix
| Threat Category | Potential Attack Scenario | Risk Level | Mitigation Design Decision | Observability Alert |
| :--- | :--- | :--- | :--- | :--- |
| **Spoofing** | Adversary attempts to hijack user JWT session tokens. | High | Enforce HTTPS TLS 1.3, configure HttpOnly/Secure cookies. | Log anomalies in authentication origins. |
| **Tampering** | User attempts to update another reader's progress. | Critical | Implement backend resource-level permission checks. | 403 Forbidden count spike alerts. |
| **Repudiation** | User claims they did not initiate a deletion request. | Med | Maintain secure audit logs for critical actions in DB. | SIEM tracking on audit trail. |
| **Info Disclosure** | SQL Injection exposing user profiles database. | Critical | Parameterized queries, ORM implementation. | WAF alert on database payloads. |
| **Denial of Service** | Botnet floods the API endpoints with request queues. | High | Implement Redis rate limiting and Cloudflare WAF protections. | HTTP 429 response rate alerts. |
| **Elevated Privilege**| User accesses administrative dashboard controls. | Critical | Role-Based Access Control verified at the middleware level. | Access violation alerts in dashboard. |




---

## 86. C4 Model - Deep Dive

### Purpose
To deliver a complete, multi-tiered visual mapping of the NIBLAN system hierarchy using Simon Brown's C4 model architecture standards.

### Explanation
We structure the C4 model into knowledge milestones of increasing detail: System Context (Level 1) mapping the external integrations, Container Diagram (Level 2) showing our structural database, cache, and service splits, and Component Diagrams (Level 3) documenting the internal modules of our backend engine.

### Level 1: System Context Diagram
This diagram outlines the boundaries of the NIBLAN platform and how users and external systems interact with it.

```mermaid
flowchart TD
    User([NIBLAN Reader / Creator]) -->|Reads books, chats, tracks progress| NIBLAN[NIBLAN Knowledge Platform]
    NIBLAN -->|Processes payments| Stripe[Stripe Payment Gateway]
    NIBLAN -->|Sends push notifications| FCM[Firebase Cloud Messaging]
    NIBLAN -->|Retrieves LLM models| OpenAI[OpenAI API Engine]
    NIBLAN -->|Sends transactional email| SendGrid[SendGrid Email API]
```

### Level 2: Container Diagram
The container diagram partitions NIBLAN into runtime blocks, mapping databases, message brokers, and API engines.

```mermaid
flowchart TD
    Client[Next.js Web / Mobile Client] -->|HTTPS / WSS| Ingress[NGINX Ingress Controller]
    
    subgraph Container Boundaries
        Ingress -->|API Routes| GoMonolith[Go Backend Monolith]
        Ingress -->|AI Stream Routes| FastAPI[Python FastAPI AI Service]
        
        GoMonolith -->|Event Streams| Redis[(Redis Cluster)]
        GoMonolith -->|Transactional Data| Postgres[(PostgreSQL Database)]
        GoMonolith -->|Search Indexes| OpenSearch[(OpenSearch Cluster)]
        GoMonolith -->|Media Storage| S3[S3-Compatible Object Storage]
        
        FastAPI -->|Vector Queries| Qdrant[(Qdrant Vector Database)]
    end
```

### Level 3: Component Diagrams (Major Backend Modules)

#### 1. Identity & Access Module
Manages auth tokens, authorization knowledge milestones, and profile sessions.
```mermaid
flowchart TD
    Router[Gin Ingress] --> AuthHandler[Auth Handler]
    AuthHandler --> TokenService[JWT Token Service]
    AuthHandler --> OAuthService[Google OAuth Service]
    TokenService --> SessionRepo[Session Redis Repository]
    OAuthService --> UserRepo[User Postgres Repository]
```

#### 2. Books & Content Module
Manages book ingestion, reading progress logging, and highlights.
```mermaid
flowchart TD
    Router[Gin Ingress] --> ContentHandler[Content Handler]
    ContentHandler --> IngestionService[EPUB Ingestion Service]
    ContentHandler --> ProgressService[Reading Progress Service]
    IngestionService --> StorageClient[S3 Storage Client]
    ProgressService --> PostgresRepo[Progress Postgres Repository]
```

#### 3. AI Service Module
Orchestrates prompt pipelines, vectors, and model routing.
```mermaid
flowchart TD
    FastAPIRouter[FastAPI Router] --> AIHandler[AI Handler]
    AIHandler --> PromptEngine[Prompt Versioning Engine]
    AIHandler --> RAGService[RAG Context Service]
    RAGService --> QdrantClient[Qdrant Client]
    AIHandler --> ModelRouter[Model Router Client]
```

#### 4. Knowledge Forest Module
Calculates knowledge milestones, processes tournaments, and logs Knowledge Score events.
```mermaid
flowchart TD
    EventBus[Internal Event Bus] --> EventListener[Event Listener]
    EventListener --> XPEngine[Knowledge Score Allocation Engine]
    XPEngine --> LeaderboardService[Leaderboard Service]
    LeaderboardService --> RedisRepo[Redis Sorted Set Repository]
    XPEngine --> PostgresRepo[Knowledge Score Postgres Repository]
```

#### 5. Social & Reading Rooms Module
Manages real-time room communication states and voice channels.
```mermaid
flowchart TD
    WSServer[WebSocket Server] --> RoomHandler[Room Handler]
    RoomHandler --> RoomStateService[Room State Service]
    RoomStateService --> RedisHub[Redis Pub/Sub Sync]
    RoomHandler --> VoiceService[Live Voice Bridge]
```

#### 6. Notification Module
Orchestrates notification pipelines (in-app, push, email).
```mermaid
flowchart TD
    EventBus[Event Bus] --> NotifConsumer[Notification Consumer]
    NotifConsumer --> Dispatcher[Dispatcher Service]
    Dispatcher --> FCMClient[FCM Push Client]
    Dispatcher --> MailClient[SendGrid Client]
    Dispatcher --> WSClient[WebSocket In-App Client]
```

#### 7. Payment Module
Integrates Stripe checkout and resolves subscription changes.
```mermaid
flowchart TD
    Router[Gin Router] --> WebhookHandler[Stripe Webhook Handler]
    WebhookHandler --> SubscriptionService[Subscription Service]
    SubscriptionService --> StripeClient[Stripe SDK Client]
    SubscriptionService --> PostgresRepo[Payment Postgres Repository]
```

#### 8. Admin Module
Provides system monitoring, metrics reporting, and moderation controls.
```mermaid
flowchart TD
    Router[Gin Ingress] --> AdminHandler[Admin Handler]
    AdminHandler --> MetricsService[System Metrics Service]
    AdminHandler --> ModerationService[Moderation Service]
    MetricsService --> PrometheusClient[Prometheus Scrape Client]
```

### Level 4: Code Diagram (Books Module Ingestion Flow)
This diagram illustrates the interface implementation structure of the Books Module's ingestion pipeline.

```mermaid
classDiagram
    class BookIngestionController {
        -IngestionService IngestionService
        +UploadBook(context)
    }
    class IngestionService {
        <<interface>>
        +ProcessBook(file)
    }
    class EPUBIngestionService {
        -StorageProvider StorageProvider
        -DatabaseProvider DatabaseProvider
        +ProcessBook(file)
    }
    class StorageProvider {
        <<interface>>
        +UploadFile(key, reader)
    }
    class S3StorageProvider {
        -S3Client S3Client
        +UploadFile(key, reader)
    }

    BookIngestionController --> IngestionService
    EPUBIngestionService ..|> IngestionService
    EPUBIngestionService --> StorageProvider
    S3StorageProvider ..|> StorageProvider
```

---

## 87. Data Flow Diagrams (DFD)

### Purpose
To visually map the path of data as it travels through processing stages, database containers, and external services.

### DFD Level 0: System Data Flows
The high-level data flow diagram tracks input boundaries and output targets.

```mermaid
flowchart TD
    User([NIBLAN User]) -->|1. Register/Login| NIBLAN[NIBLAN Monolith]
    User -->|2. Read & Interact| NIBLAN
    NIBLAN -->|3. Save States| Postgres[(PostgreSQL)]
    NIBLAN -->|4. Index Data| OpenSearch[(OpenSearch)]
    NIBLAN -->|5. Track Sessions| Redis[(Redis Cache)]
    NIBLAN -->|6. Payment checkout| Stripe[Stripe Gateway]
    NIBLAN -->|7. Push Updates| FCM[FCM Notification Service]
```

### DFD Level 1: Subsystem Data Flow Matrix
Tracks data states across core operations:

```mermaid
flowchart TD
    subgraph DFD Registration & Login
        RegInput[User Reg Input] --> AuthProcess[Verify & Hash Credentials]
        AuthProcess --> DBWrite[Write User Profile to PostgreSQL]
        DBWrite --> EventPub[Emit UserRegistered Event]
    end
    
    subgraph DFD Reading & Progress
        ReadAction[Read Chapter Action] --> ProgressLog[Track Progress Log]
        ProgressLog --> DBUpdate[Update postgres progress_logs]
        DBUpdate --> CacheUpdate[Set Redis progress:user:book cache]
    end
    
    subgraph DFD AI Pipeline
        AIQuery[Context Question] --> VectorQuery[Match Vectors in Qdrant]
        VectorQuery --> LLMQuery[Build Context Prompt & Query OpenAI]
        LLMQuery --> StreamOutput[Stream Tokens to Ingress Client]
    end
```

---

## 88. Detailed Sequence Diagrams

### Purpose
To illustrate step-by-step transaction interactions across actors and technical containers.

### 1. User Registration
```mermaid
sequenceDiagram
    actor User as Client Application
    participant API as NGINX Gateway
    participant Auth as Go Auth Module
    participant DB as PostgreSQL
    participant Events as Redis Event Stream

    User->>API: POST /api/v1/auth/register {email, password}
    API->>Auth: Route Request
    Note over Auth: Validate Email & Hash Password (Argon2id)
    Auth->>DB: INSERT INTO user_accounts (email, password_hash)
    DB-->>Auth: Insert Success (User ID)
    Auth->>Events: Publish Event: user.registered
    Auth-->>User: HTTP 201 Created (Token Payload)
```

### 2. Login
```mermaid
sequenceDiagram
    actor User as Client
    participant Auth as Go Auth Module
    participant Redis as Redis Cache

    User->>Auth: POST /api/v1/auth/login {email, password}
    Note over Auth: Query Postgres & Verify Password Hash
    Auth->>Redis: SET session:token_id (TTL 15m)
    Auth-->>User: HTTP 200 OK (Tokens in secure cookies)
```

### 3. Refresh Token
```mermaid
sequenceDiagram
    actor User as Client
    participant Auth as Go Auth Module
    participant Redis as Redis Cache

    User->>Auth: POST /api/v1/auth/refresh {refresh_token}
    Auth->>Redis: GET refresh:{refresh_token_id}
    alt Refresh Token Valid
        Note over Auth: Generate New Access Token (JWT)
        Auth-->>User: HTTP 200 OK (New Access Token)
    else Expired / Invalid
        Auth-->>User: HTTP 401 Unauthorized
    end
```

### 4. Read Book
```mermaid
sequenceDiagram
    actor User as Client
    participant Content as Go Content Module
    participant Cache as Redis Cache

    User->>Content: GET /api/v1/books/{id}/chapters/{index}
    Content->>Cache: GET book:{id}:chapter:{index}
    alt Cache Hit
        Cache-->>Content: Return cached HTML/EPUB chunk
    else Cache Miss
        Note over Content: Query Postgres DB
        Content->>Cache: SET book:{id}:chapter:{index} (TTL 3600s)
    end
    Content-->>User: HTTP 200 OK (Chapter payload)
```

### 5. Save Bookmark
```mermaid
sequenceDiagram
    actor User as Client
    participant Content as Go Content Module
    participant DB as PostgreSQL

    User->>Content: POST /api/v1/books/{id}/bookmarks {offset}
    Content->>DB: INSERT INTO bookmarks (user_id, book_id, offset)
    DB-->>Content: Transaction Succeeded
    Content-->>User: HTTP 200 OK
```

### 6. Highlight Text
```mermaid
sequenceDiagram
    actor User as Client
    participant Content as Go Content Module
    participant DB as PostgreSQL

    User->>Content: POST /api/v1/books/{id}/highlights {range, text}
    Content->>DB: INSERT INTO highlights (user_id, book_id, text_range)
    DB-->>Content: Write Success
    Content-->>User: HTTP 201 Created
```

### 7. Generate AI Summary
```mermaid
sequenceDiagram
    actor User as Client
    participant Content as Go Monolith
    participant AI as Python AI Service
    participant Cache as Redis Semantic Cache

    User->>Content: POST /api/v1/books/{id}/summarize {chapter}
    Content->>Cache: GET summary:book:{id}:chapter:{index}
    alt Cache Hit
        Cache-->>Content: Return summary payload
    else Cache Miss
        Content->>AI: Request Summary Generation
        Note over AI: RAG Query & LLM Generation
        AI-->>Content: Return Generated Summary
        Content->>Cache: SET summary:book:{id}:chapter:{index}
    end
    Content-->>User: HTTP 200 OK
```

### 8. Generate Quiz
```mermaid
sequenceDiagram
    actor User as Client
    participant Content as Go Monolith
    participant AI as Python AI Service

    User->>Content: POST /api/v1/books/{id}/quiz {chapter}
    Content->>AI: Fetch Quiz (JSON Schema target)
    Note over AI: LLM Generates 5 MCQ items
    AI-->>Content: Return JSON Quiz Array
    Content-->>User: HTTP 200 OK
```

### 9. Join Reading Room
```mermaid
sequenceDiagram
    actor User as Client
    participant WS as WebSocket Monolith Hub
    participant Redis as Redis Pub/Sub

    User->>WS: Upgrade Connection to WebSocket (WSS)
    Note over WS: Verify JWT Session
    WS->>Redis: SUBSCRIBE room:{room_id}
    WS-->>User: WSS Connection Established
```

### 10. Room Chat
```mermaid
sequenceDiagram
    actor User as Client A
    participant WS as WebSocket Hub
    participant Redis as Redis Pub/Sub
    actor ClientB as Client B

    User->>WS: Send Chat Message Frame (WS frame)
    WS->>Redis: PUBLISH room:{room_id} message_data
    Redis-->>WS: Deliver Message Data
    WS->>ClientB: Send Message Event (WS frame)
```

### 11. Voice Session
```mermaid
sequenceDiagram
    actor User as Client
    participant WS as WebSocket Monolith Hub
    participant Voice as WebRTC Voice Bridge

    User->>WS: Initiate Voice Connection Request
    WS->>Voice: Register Channel Handshake
    Voice-->>WS: Return SDP Offer
    WS-->>User: SDP Offer Forwarded
```

### 12. Tournament Participation
```mermaid
sequenceDiagram
    actor User as Client
    participant Game as Go Knowledge Forest Module
    participant Redis as Redis Sorted Set

    User->>Game: POST /api/v1/tournaments/{id}/join
    Note over Game: Verify Eligibility & Level
    Game->>Redis: ZADD tournament:{id}:leaderboard 0 {user_id}
    Game-->>User: HTTP 200 OK (Tournament Active state)
```

### 13. Subscription Purchase
```mermaid
sequenceDiagram
    actor User as Client
    participant Pay as Go Payment Module
    participant Stripe as Stripe API Engine

    User->>Pay: POST /api/v1/payments/subscribe {price_id}
    Pay->>Stripe: Create Checkout Session
    Stripe-->>Pay: Session URL
    Pay-->>User: HTTP 200 OK (Redirect to Stripe Session URL)
```

### 14. Notification Delivery
```mermaid
sequenceDiagram
    participant Event as Event Queue
    participant Consumer as Notification Consumer
    participant WS as WebSocket Server
    actor Client as User Client

    Event->>Consumer: Trigger Notification Job (e.g., system alert)
    Consumer->>WS: Query Active WS Connection for user
    alt Client Online
        WS->>Client: Send WebSocket Message (instant delivery)
    else Client Offline
        Consumer->>Client: Fallback to FCM Push Notification
    end
```

### 15. Search Request
```mermaid
sequenceDiagram
    actor User as Client
    participant Search as Go Search Module
    participant OS as OpenSearch Cluster

    User->>Search: GET /api/v1/search?q=clean+code
    Search->>OS: Query Search Index (Fuzzy & Edge-NGram match)
    OS-->>Search: Search Hits Payload
    Search-->>User: HTTP 200 OK
```

### 16. Logout
```mermaid
sequenceDiagram
    actor User as Client
    participant Auth as Go Auth Module
    participant Redis as Redis Session Cache

    User->>Auth: POST /api/v1/auth/logout
    Note over Auth: Extract Session Token from Context
    Auth->>Redis: DEL session:{user_id}:{token_id}
    Auth-->>User: HTTP 200 OK (Clear cookie headers)
```

---

## 89. Runtime Architecture

### Purpose
To detail the execution states of NIBLAN, including dependency lifecycles, startup sequences, failure recovery, and graceful shutdown procedures.

### Explanation
Enterprise systems require predictable execution pipelines. This chapter documents how containers boot, verify resource availability (databases, queues), listen to requests, and shut down cleanly.

### Application Startup Flow
```mermaid
flowchart TD
    Boot[Start Main Binary] --> Config[Load Config Maps / Env Variables]
    Config --> DBConnect{Connect Postgres Database}
    DBConnect -->|Success| RedisConnect{Connect Redis Cluster}
    RedisConnect -->|Success| SearchConnect{Connect OpenSearch}
    SearchConnect -->|Success| RunHTTP[Start HTTP Router & WebSocket Server]
    RunHTTP --> HealthCheck[Register K8s Health Check Handlers]
```

### Graceful Shutdown Sequence
When receiving a termination signal (`SIGTERM` or `SIGINT`), the system handles shutdown as follows:
1.  **Stop Ingress:** Ingress controllers mark the pod as unhealthy to prevent routing new traffic.
2.  **Complete Inflight Requests:** Allow active HTTP handlers a 15-second grace window to finish active requests.
3.  **WebSocket Handshake:** Terminate WebSocket pipelines cleanly by sending close control frames to all active client connections.
4.  **Close Backend Clients:** Close PostgreSQL connection pools, Redis clients, and OpenSearch connections to release system resources.

---

## 90. Cross-Cutting Concerns

### Purpose
To document the implementation strategy for features that span across all domain modules.

### Explanation
Certain mechanisms—like logging, validation, error mapping, and authentication check pools—apply globally. We manage these features via unified middleware inside our shared folder structures (`internal/shared/...`).

### Cross-Cutting Architecture
```mermaid
flowchart TD
    Request[HTTP Request] --> RateLimit[Rate Limiting Middleware]
    RateLimit --> AuthMiddleware[JWT Token Validation]
    AuthMiddleware --> LogMiddleware[OpenTelemetry & structured logs correlation]
    LogMiddleware --> Validation[Struct Payload Validation]
    Validation --> ServiceCall[Target Business Domain Logic]
```

### Concerns Detail
*   **Authentication & Authorization:** Handled via Go authentication middleware on route groups, validating JWT headers against Redis session revocation maps.
*   **Structured Logging & Tracing:** Done via `zerolog` and OpenTelemetry spans. A single transaction propagates `correlation_id` values down to background jobs.
*   **Validation:** Struct properties are validated via standard library validator engines before handlers map inputs to DTO models.
*   **Localization (i18n):** Headers (such as `Accept-Language`) drive client output localizations dynamically.

---

## 91. Module Contracts

### Purpose
To define the formal programmatic interfaces, owned databases, dependencies, and SLA targets for all NIBLAN domain modules.

### Summary Contracts Matrix
| Module | Core Responsibility | Databases Owned | Inbound Events | Outbound Events | Performance Latency Targets |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Auth** | Session verification | PostgreSQL (`identity.*`) | None | `user.login` | p99 < 15ms |
| **Users** | Profile settings | PostgreSQL (`user.*`) | `auth.registered` | `user.updated` | p99 < 20ms |
| **Books** | Text parser pipeline | S3 Bucket, Postgres (`content.*`)| None | `content.chapter_completed` | p99 < 50ms (read) |
| **Rooms** | WebSocket sessions | Redis Cache | None | `room.joined` | p99 < 10ms (WS relay)|
| **AI** | Semantic RAG outputs| Qdrant Database | `content.chapter_completed` | `summary.generated` | p99 < 800ms (1st token)|
| **Forest** | Knowledge Score processing | Postgres (`game.*`), Redis | `content.chapter_read` | `knowledge_forest.milestone_reached` | p99 < 30ms |
| **Payments**| Stripe subscriptions | Postgres (`payment.*`) | None | `payment.succeeded` | p99 < 100ms |
| **Notifs** | Push transmissions | None | `knowledge_forest.milestone_reached`, `payment.failed`| None | p99 < 50ms |

---

## 92. Architecture Decision Matrix

### Purpose
To centralize tracking of all Architectural Decision Records (ADRs) along with their owners, review cadences, impact knowledge milestones, and associated risks.

### Decision Log Matrix
| ADR ID | status | Owner | Decision Date | Review Date | Tech Impact Level | Key Operational Risk |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **ADR-001** | Approved | Chief Architect | 2026-06-27 | 2026-12-27 | High (Language standard) | Development resource scaling |
| **ADR-002** | Approved | Lead Database Eng | 2026-06-27 | 2026-12-27 | Critical (Storage engine) | Horizontal write bottlenecks |
| **ADR-003** | Approved | Frontend Lead | 2026-06-27 | 2026-12-27 | Medium (SEO & UI layer) | Node.js host scaling cost |
| **ADR-004** | Approved | Infrastructure Lead| 2026-06-27 | 2026-12-27 | High (State & cache) | Memory cost under high scale |
| **ADR-005** | Approved | Search Engineer | 2026-06-27 | 2026-12-27 | Medium (Search cluster) | JVM heap management complexity|
| **ADR-008** | Approved | Chief Architect | 2026-06-27 | 2026-12-27 | Critical (Architecture structure)| Domain boundary degradation |

---

## 93. Quality Gates

### Purpose
To define the requirements that code must pass during the CI/CD pipeline executions to qualify for a production environment release.

### Quality Gates Matrix
| Pipeline Stage | Validation Gate Check | Gate Metric Threshold Target | Failure Action |
| :--- | :--- | :--- | :--- |
| **Static Scan** | Go Code Linter (`golangci-lint`) | Zero errors allowed | Halt PR build pipeline |
| **Testing Gate** | Go Unit Test Suite | Coverage > 80% on changed logic | Block merge access |
| **Vulnerability**| Container Audit (`Trivy`) | Zero Critical/High CVEs allowed | Halt pipeline build |
| **Performance** | Load test checks (`k6`) | HTTP Latency p95 < 200ms at 1000 RPS | Alert performance team |
| **Architecture** | Import boundary checks (`go-arch-lint`)| Zero circular package calls | Block merge access |
| **Security** | Dependency Scan (`Snyk`) | Zero high-risk dependencies | Block merge access |

---

## 94. Architecture Evolution Roadmap

### Purpose
To plan the evolution of the NIBLAN platform from Modular Monolith to Microservices.

### Roadmap Timeline
```mermaid
gantt
    title NIBLAN Architectural Transition Roadmap
    dateFormat  YYYY-MM
    section Version 1.0 (Modular Monolith)
    Enforce Bounded Contexts           :active, 2026-06, 2026-12
    Establish Read Replicas            :2026-08, 2026-12
    section Version 1.5 (Hybrid Scaling)
    Separate Databases Logically      :2027-01, 2027-06
    Introduce CQRS Patterns            :2027-03, 2027-09
    section Version 2.0 (Microservices)
    Extract AI & Knowledge Forest Modules :2027-10, 2028-03
    Deploy Service Mesh (Istio)        :2028-01, 2028-06
```

### Architectural Triggers
*   **Database Read Replicas:** Deploy replica instances once database read IOPS exceed 75% of primary master engine limits.
*   **Transition to Kafka:** Move from Redis Streams to Apache Kafka when daily message throughput targets exceed 50 million integration event deliveries.
*   **Service Separation:** Extract a monolith module (e.g., AI Module) into a microservice when that module requires isolated scale constraints or independent release cadences.

---

## 95. Engineering Review Checklist

### Purpose
To establish the checklist of required verification reviews prior to freezing the NIBLAN System Architecture Document (v1.0).

### Review Checklist Table
| Audit Area | Checklist Verification Task | Lead Inspector | Verification Date | status |
| :--- | :--- | :--- | :--- | :--- |
| **Architecture** | Bounded contexts mapped, domain boundaries reviewed. | Chief Architect | 2026-06-27 | Passed |
| **Security** | Threat modeling completed, encryption scopes validated. | Security Director | 2026-06-26 | Passed |
| **Performance** | Latency budgets verified, caching mechanisms reviewed. | Platform Architect | 2026-06-27 | Passed |
| **Deployments** | Docker image size targets and Helm charts approved. | DevOps Lead | 2026-06-25 | Passed |
| **Database** | Index layouts and table structures reviewed. | Principal DBA | 2026-06-26 | Passed |
| **AI Workloads** | Model fallback routes and prompt versions verified. | AI Architect | 2026-06-27 | Passed |

