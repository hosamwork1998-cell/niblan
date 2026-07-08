# NIBLAN Backend Engineering Architecture Specification

---

## 1. Document Control

| Field | Value |
|---|---|
| Document Title | NIBLAN Backend Engineering Architecture Specification |
| Document Code | NIBLAN-BE-ARCH-001 |
| Version | 1.1.0 |
| Status | Draft |
| Lifecycle State | Draft (Documentation Lifecycle Management, Section 52 of Master Prompt) |
| Owner | Principal Software Architect / Staff Backend Engineering Lead |
| Audience | Backend Engineers, Software Architects, Platform Engineers, DevOps Engineers, QA Engineers, SRE Engineers, Technical Leads |
| Related Documents | NIBLAN-SAD-001 v1.0.0 (System Architecture — Tier 2 source of truth), NIBLAN-DBA-SPEC-001 v1.0.0 (Database Architecture — Tier 3 source of truth), NIBLAN-PROMPT-MASTER-001 v1.1.0 (Master Documentation Prompt) |
| Storage Location | `docs/architecture/backend/03-Backend-Architecture.md` |
| Review Cycle | Quarterly, or on any breaking change to module structure, Go package layout, or API contract pattern |
| Classification | Internal — Engineering Confidential |

### Document Ownership Block

| Field | Value |
|---|---|
| Document Owner | Principal Software Architect |
| Technical Reviewer(s) | Staff Backend Engineering Lead, Engineering Leads (per module) |
| Architecture Reviewer | Chief Software Architect |
| Final Approver | VP of Engineering |
| Current Status (Lifecycle State) | Draft |
| Current Version | 1.1.0 |
| Last Review Date | 2026-06-30 |
| Next Scheduled Review | 2026-09-30 |

### Traceability Matrix

| Relationship | Reference | Section/Location |
|---|---|---|
| Parent Document | NIBLAN-SAD-001 — System Architecture v1.0.0 | All sections |
| Parent Document | NIBLAN-DBA-SPEC-001 — Database Architecture v1.0.0 | All sections |
| Child Document | NIBLAN-API-SPEC-001 (not yet written — forward reference) | API contracts |
| Child Document | NIBLAN-FE-ARCH-001 (not yet written — forward reference) | Frontend integration |
| Related ADR | None ratified at time of drafting | See Open Questions log |
| Related Module | All modules: auth, users, books, articles, podcasts, reading_rooms, ai, forest, tournaments, notifications, payments, search, admin | Sections 17–21 |
| Related Database Object | All schemas in NIBLAN-DBA-SPEC-001 Section 16.1 | Section 15 |
| Related Architecture Decision | Modular Monolith (NIBLAN-SAD-001 Section 5) | Section 8 |
| Related Architecture Decision | DDD bounded contexts (NIBLAN-SAD-001 Section 24–25) | Section 16 |
| Related Architecture Decision | Outbox Pattern (NIBLAN-DBA-SPEC-001 Section 16.3) | Section 34 |

---

## 2. Revision History

| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 1.0.0 | 2026-06-30 | Principal Software Architect | Initial draft — full backend engineering specification produced under NIBLAN-PROMPT-MASTER-001 v1.1.0 governance |
| 1.1.0 | 2026-06-30 | Principal Software Architect | Non-destructive enrichment: appended Section 68 (C4 Architecture Diagrams), Section 69 (Sequence Diagrams for Core Backend Flows), Section 70 (Package Dependency Matrix), and Section 71 (Explicit Layer Dependency Rules). No existing section content (Sections 1–67) modified, renamed, or renumbered. |

---

## 3. Approval Matrix

| Role | Approval Scope | Status |
|---|---|---|
| Principal Software Architect (Document Owner) | Full document | Pending sign-off |
| Chief Software Architect | Sections 6–22 (Architecture and Design Principles) | Pending sign-off |
| VP of Engineering | Sections 1–4, 52–58 (Governance, Standards, Review) | Pending sign-off |
| Head of Security / CISO | Sections 29–30 (Authentication, Authorization), Section 50 (Security) | Pending sign-off |
| Head of SRE / Platform | Sections 42–48 (Observability, Health Checks, Caching, Transactions, Concurrency, Performance) | Pending sign-off |
| Head of QA | Section 51 (Testing Strategy) | Pending sign-off |
| Engineering Leads (per module) | Sections 15–21 (Module structure and boundaries) as applied to their respective modules | Pending sign-off |

> **Process note:** This document is `Draft` status. No module's backend structure may be treated as ratified for implementation until the corresponding row in this matrix is marked *Approved*. Per the Decision Locking Protocol (Master Prompt Section 48), the document moves to `Approved` status once all sign-offs are received, and to `Frozen` once the Freeze criteria (Master Prompt Section 19) are satisfied.

---

## 4. Table of Contents

1. Document Control
2. Revision History
3. Approval Matrix
4. Table of Contents
5. Purpose, Scope, and Non-Goals
6. Audience
7. Backend Vision
8. Backend Philosophy
9. Engineering Principles
10. Architecture Principles
11. Technology Stack
12. Backend Responsibilities
13. Backend Design Goals
14. Project Structure
15. Folder Structure
16. Package Structure
17. Modular Monolith Organization
18. Module Boundaries
19. Shared Kernel
20. Domain Layer
21. Application Layer
22. Infrastructure Layer
23. Interface Layer
24. Dependency Injection
25. Repository Pattern
26. Service Layer
27. Controllers
28. DTO Strategy
29. Validation
30. Middleware
31. Authentication Integration
32. Authorization
33. API Standards
34. Error Handling
35. Response Standards
36. Event-Driven Architecture
37. Event Bus
38. Domain Events
39. Integration Events
40. Background Workers
41. Scheduler
42. WebSocket Architecture
43. Configuration Management
44. Environment Configuration
45. Logging
46. Distributed Tracing
47. Metrics
48. Health Checks
49. Caching
50. Transaction Management
51. Concurrency
52. Performance
53. Security
54. Testing Strategy
55. Code Organization
56. Coding Standards
57. Package Naming
58. Dependency Rules
59. Engineering Best Practices
60. Review Checklist
61. Definition of Done
62. Future Evolution
63. Cross-References
64. Glossary
65. Architecture Decision References
66. Open Questions / Assumptions Log
67. Appendices
68. C4 Architecture Diagrams
69. Sequence Diagrams for Core Backend Flows
70. Package Dependency Matrix
71. Explicit Layer Dependency Rules

---

## 5. Purpose, Scope, and Non-Goals

### 5.1 Purpose

This document is the single source of truth for all backend engineering decisions for the NIBLAN platform. It defines the structure, patterns, principles, and standards that govern the Go modular monolith backend service. Any backend engineering decision that contradicts this specification — or any specification higher in the Source of Truth Hierarchy (Master Prompt Section 50) — requires a formal Architecture Decision Record (ADR) before implementation proceeds.

This document is authoritative at Tier 4 of the Source of Truth Hierarchy. It is constrained by, and must remain consistent with, the NIBLAN System Architecture Specification (NIBLAN-SAD-001, Tier 2) and the NIBLAN Database Architecture Specification (NIBLAN-DBA-SPEC-001, Tier 3). It constrains the Frontend Architecture (Tier 5), all Module Specifications (Tier 6), the API Reference (Tier 7), and Deployment Documentation (Tier 8).

### 5.2 Scope

This specification covers:

- Backend philosophy and architectural approach
- Go project structure, folder layout, and package organization
- Domain-Driven Design (DDD) and Clean Architecture implementation
- Dependency injection, Repository Pattern, Service Layer, and Controller Layer patterns
- Data Transfer Object (DTO) strategy and input validation
- Middleware architecture and cross-cutting concerns
- Authentication token handling and authorization enforcement
- REST API and WebSocket standards
- Error handling and response normalization
- Event-driven architecture, the Outbox Pattern, and background workers
- Scheduled job management
- Configuration management and environment strategy
- Structured logging, distributed tracing, and metrics
- Health checks and observability
- Caching strategy (Redis integration)
- Transaction management and concurrency control
- Performance standards and security requirements
- Testing strategy across all layers
- Coding standards, naming conventions, and engineering best practices
- Code review standards and Definition of Done

### 5.3 Non-Goals

This specification does not cover:

- Database schema definitions (authoritative in NIBLAN-DBA-SPEC-001)
- Frontend architecture (to be defined in a separate Frontend Architecture document)
- The Python FastAPI AI microservice (referenced in NIBLAN-SAD-001 Section 37 as a separate runtime adjacent to the Go backend; its internal architecture is outside this document's scope)
- Infrastructure provisioning, Kubernetes manifests, or Helm chart configurations (deferred to the Deployment documentation)
- Business logic specific to individual modules (deferred to Module Specifications, Tier 6)
- Concrete API endpoint contracts (deferred to the API Reference, Tier 7)
- Payment provider (Stripe) integration specifics (deferred to the Payments Module Specification)

---

## 6. Audience

This document is written for engineers who will implement, operate, and extend the NIBLAN Go backend without requiring further oral clarification from the original authors. All claims are either sourced from an approved upstream document, labeled as an Assumption, labeled as a Placeholder, or labeled Unknown.

| Audience | Sections Most Relevant |
|---|---|
| Backend Engineers (Go) | 8–27, 29–35, 40–45, 50–56 |
| Software Architects | 7–19, 36–39, 58, 62 |
| Platform / DevOps Engineers | 43–44, 47–48, 52, 53, 62 |
| QA Engineers | 29, 34–35, 51, 60–61 |
| SRE Engineers | 43–48, 52, 53 |
| Technical Leads | All sections |

---

## 7. Backend Vision

NIBLAN's Go backend is the operational core of a global, AI-powered knowledge platform. It must be reliable enough for financial transactions, low-latency enough for real-time reading companions, scalable enough to serve tens of millions of active learners, and maintainable enough for a team of 50+ engineers to ship features weekly without stepping on each other.

The backend is intentionally designed as a **Modular Monolith** for Version 1. Each module is a strictly isolated bounded context that communicates with other modules exclusively through documented interfaces — either the Outbox Pattern for asynchronous side effects or narrow synchronous service interfaces for essential dependencies — never through cross-module database joins in application code. This structure allows NIBLAN to deliver with the operational simplicity of a single deployable unit while preserving the domain isolation that makes eventual extraction of modules into independent services tractable (NIBLAN-SAD-001 Section 65).

The vision is not to build a monolith that tolerates entropy. It is to build a monolith that enforces the discipline of a distributed system, within the bounds of a single process and a single deployment artifact.

---

## 8. Backend Philosophy

The NIBLAN backend is governed by six foundational philosophical positions. These are not preferences — they are architectural constraints.

**1. Modules are sovereign over their own data.** No module accesses another module's tables directly in application code. Cross-module reads that cannot be served from the module's own schema go through a sanctioned path: the Outbox Pattern (NIBLAN-DBA-SPEC-001 Section 16.3), a narrow synchronous service interface, or an Admin read-only view (NIBLAN-DBA-SPEC-001 Section 58.3). Any code path that bypasses this rule is a code-review blocker, not a style concern.

**2. The domain layer contains no infrastructure.** Business logic — invariants, state transitions, calculations — lives in domain entities and value objects in Go. It imports nothing from the HTTP layer, the database layer, or the cache layer. This constraint is mechanical, not aspirational: the dependency graph of every domain package must have zero imports of infrastructure packages.

**3. Interfaces are the boundary.** Every cross-layer dependency in the backend points inward through an interface. Handlers depend on service interfaces, not service structs. Services depend on repository interfaces, not repository structs. This makes every layer independently testable and makes dependency injection — the wiring of concrete implementations to declared interfaces — the sole mechanism for assembling the application.

**4. Errors are values.** Go returns errors explicitly. NIBLAN does not use panics for control flow. Every error is either handled, wrapped with context using `fmt.Errorf("operation description: %w", err)`, and propagated, or mapped at the boundary to a domain error type (Section 34) that produces a deterministic HTTP response. Unhandled errors are not hidden — they surface as 500 Internal Server Error with a logged trace.

**5. Concurrency is structured.** Goroutines launched without lifecycle management are a memory leak and an operational hazard. Every goroutine in the NIBLAN backend is either bounded by a worker pool with explicit shutdown, tied to an HTTP request context that cancels on disconnect, or supervised by the background worker framework (Section 40). Bare `go func()` calls without context propagation and error handling are a code-review blocker.

**6. The system of record is PostgreSQL.** Redis holds ephemeral, rebuildable data. OpenSearch holds a derived index, always rebuildable from PostgreSQL. No data that cannot be reconstructed from PostgreSQL is allowed to live only in Redis or OpenSearch. This is a constraint inherited from NIBLAN-DBA-SPEC-001 Section 5, Principle P1, and is non-negotiable without an ADR.

---

## 9. Engineering Principles

These principles govern day-to-day engineering decisions across all backend modules.

| # | Principle | Practical Implication |
|---|---|---|
| E1 | Correctness over completeness | A service that handles half the cases correctly is safer to ship than one that handles all cases with invented assumptions filling the gaps |
| E2 | Explicitness over implication | State error paths, default values, and edge cases in code and in documentation — never leave behavior implicit for the reader to infer |
| E3 | Consistency over local optimization | Code that matches NIBLAN conventions is preferred over locally "clever" code that requires explaining; deviations from convention require an ADR or a documented rationale in the PR |
| E4 | Traceability | Every non-trivial design decision in code is traceable to this document, a module spec, an ADR, or a concrete business requirement — not to "seemed right at the time" |
| E5 | Reversibility | Prefer decisions that are cheap to undo: feature flags over long-lived divergent branches, additive API changes over breaking ones, soft deletes over hard deletes |
| E6 | Audience respect | Code is written for the engineer who reads it six months later, not for the engineer who writes it now |
| E7 | Interface segregation | Declare the narrowest interface required for a given dependency — a service that uses three methods of a repository should declare an interface with exactly three methods, not one that re-exports the entire repository |
| E8 | Fail loudly at startup | Configuration errors, missing dependencies, and invalid environment variables must cause the application to exit with a clear, human-readable error message on startup, not to silently degrade at runtime |

---

## 10. Architecture Principles

These positions govern architectural decisions and cannot be overridden without an ADR.

| # | Principle | Source | Constraint |
|---|---|---|---|
| A1 | Modular Monolith for V1 | NIBLAN-SAD-001 Section 5 | No module may be extracted to a separate network service without an explicit ADR authorizing the extraction |
| A2 | DDD governs module boundaries | NIBLAN-SAD-001 Sections 24–25 | Each module corresponds to exactly one bounded context; cross-context communication follows sanctioned paths only |
| A3 | Event-Driven for cross-module side effects | NIBLAN-SAD-001 Section 31, NIBLAN-DBA-SPEC-001 Section 16.3 | Any write that triggers a downstream side effect in another module goes through `shared.outbox_events`, not a direct cross-module function call |
| A4 | REST is the default API style | NIBLAN-SAD-001 Section 32 | WebSocket is used exclusively for real-time features (Reading Rooms live chat/presence, live notifications); all other API surfaces are REST |
| A5 | PostgreSQL is the system of record | NIBLAN-DBA-SPEC-001 Section 5, Principle P1 | Redis and OpenSearch are derived, rebuildable layers |
| A6 | Clean Architecture layer rule | NIBLAN-SAD-001 Section 28 | Dependencies point inward only: Interface → Application → Domain; Infrastructure → Domain; never outward |
| A7 | Schema-per-module database isolation | NIBLAN-DBA-SPEC-001 Section 16.1 | Each module's Go code connects with a Postgres role scoped to its own schema(s); cross-schema joins in application code are a code-review blocker |
| A8 | Outbox Pattern for reliable event delivery | NIBLAN-DBA-SPEC-001 Section 16.3 | Any write that must reliably trigger a downstream event writes to `shared.outbox_events` in the same transaction |

---

## 11. Technology Stack

The following is the authoritative, frozen technology stack for the NIBLAN Go backend. No additional core technology, library, or infrastructure component may be introduced into production backend code without an ADR explicitly approving it (Master Prompt Section 5).

| Layer | Technology | Version / Notes |
|---|---|---|
| Backend language | Go | [PLACEHOLDER: pin to exact version in `go.mod` — not yet confirmed at time of writing] |
| HTTP router | [PLACEHOLDER: confirm library — candidates include `net/http` stdlib, Gin, Chi; not yet ADR'd] | — |
| Database driver | `pgx` (PostgreSQL) | Per NIBLAN-DBA-SPEC-001 Section 68.3's requirement for parameterized queries |
| Connection pooling | `pgxpool` (application-side), PgBouncer (infrastructure-side) | Per NIBLAN-DBA-SPEC-001 Section 50.2 |
| Redis client | [PLACEHOLDER: confirm library — `go-redis/redis` or `redigo`; not yet ADR'd] | — |
| Structured logging | `zerolog` | Per NIBLAN-SAD-001 Section 45 (named explicitly) |
| Observability | OpenTelemetry (OTel) Go SDK | Per NIBLAN-SAD-001 Section 47 |
| Metrics | Prometheus client (`promhttp`) | Per NIBLAN-SAD-001 Section 46 |
| Dependency injection | [PLACEHOLDER: confirm DI wire framework — Wire (Google), Fx (Uber), or manual wiring; not yet ADR'd] | — |
| Task queue / event relay | Redis Streams + consumer groups | Per NIBLAN-SAD-001 Section 42 |
| Scheduler / distributed lock | `redsync` (Redis distributed mutex) | Per NIBLAN-SAD-001 Section 43 (named explicitly) |
| Containerization | Docker (multi-stage builds) | Per NIBLAN-SAD-001 Section 61 |
| Orchestration | Kubernetes | Per NIBLAN-SAD-001 Section 22 |
| Object Storage | S3-compatible Object Storage | Per NIBLAN-DBA-SPEC-001 Section 5; specific provider is [PLACEHOLDER: pending ADR on infrastructure provider — AWS S3, GCS, or self-hosted MinIO not yet decided] |
| Migration tooling | [PLACEHOLDER: confirm migration tool — `golang-migrate` referenced in NIBLAN-DBA-SPEC-001 Section 70; confirm this is the project choice via ADR] | Per NIBLAN-DBA-SPEC-001 Section 45 naming format |

> *Assumption: `zerolog` and `redsync` are adopted as named in NIBLAN-SAD-001 Sections 43 and 45. Libraries for the HTTP router, Redis client, and DI framework are explicitly marked as Placeholders because NIBLAN-SAD-001 references only the pattern (not the library), and the Master Prompt Section 5 prohibits asserting specific library choices not in the approved Technology Stack without an ADR.*

---

## 12. Backend Responsibilities

The Go backend is responsible for the following concerns. Items not listed are either the responsibility of the Python FastAPI AI service (NIBLAN-SAD-001 Section 37), the frontend (Next.js), or infrastructure.

| Responsibility | Description |
|---|---|
| REST API serving | HTTP request handling, routing, input validation, response serialization |
| WebSocket management | Connection lifecycle, heartbeat, Redis Pub/Sub fan-out for Reading Rooms and live notifications |
| Authentication enforcement | JWT access token validation on every protected route |
| Authorization enforcement | RBAC scope checking per endpoint |
| Business logic execution | Domain entity state transitions, invariant enforcement, use-case orchestration |
| Persistence management | All reads and writes to PostgreSQL via the Repository Pattern |
| Cache population and invalidation | All interactions with Redis (read-through cache, write-through buffer, pub/sub, sorted sets) |
| Outbox relay (background) | Polling `shared.outbox_events`, publishing events to the message broker, marking events processed |
| Background job execution | Processing queued tasks (book parsing, email delivery, GDPR erasure, search re-indexing triggers) |
| Scheduled jobs | Cron-driven recurring operations (daily tournament reset, leaderboard snapshots, stale-session cleanup) |
| Presigned URL generation | Signing Object Storage upload/download URLs for client-side direct uploads |
| Search index orchestration | Writing `search.index_jobs` rows; the actual indexing into OpenSearch is performed by a background worker consuming those jobs |
| Metrics emission | Exposing a `/metrics` endpoint consumed by Prometheus |
| Health reporting | Exposing `/health/live` and `/health/ready` endpoints consumed by Kubernetes probes |

The Python FastAPI AI service is responsible for: LLM prompt construction and completion, vector embedding generation, Qdrant vector store queries, and RAG pipeline execution. The Go backend communicates with the AI service via an internal HTTP interface (NIBLAN-SAD-001 Section 37). The exact request/response shape of that interface is [PLACEHOLDER: to be defined in the AI Module Specification].

---

## 13. Backend Design Goals

| Goal | Measurable Target | Source |
|---|---|---|
| API read-path latency | p50 < 50ms, p99 < 200ms | NIBLAN-SAD-001 Section 51 |
| API write-path latency | p50 < 100ms, p99 < 300ms | NIBLAN-SAD-001 Section 51 |
| WebSocket connection capacity | 50,000 active sockets per backend pod | NIBLAN-SAD-001 Section 36 |
| System uptime | 99.9% availability | NIBLAN-SAD-001 Section 51 |
| Maximum concurrent users | 100,000 active users | NIBLAN-SAD-001 Section 51 |
| Startup time | Application must reach `ready` within 30 seconds from container start | *Assumption: derived from Kubernetes Readiness probe timeout conventions; not explicitly stated in source documents; recommend confirming via ADR or SRE input.* |
| Test coverage | >80% unit test coverage on all business logic packages | NIBLAN-SAD-001 Section 63 |
| Zero known SQL injection vectors | Parameterized queries enforced by CI lint | NIBLAN-DBA-SPEC-001 Section 68.3 |

---

## 14. Project Structure

The NIBLAN repository is a monorepo. The Go backend lives at `apps/backend/`. This location is the canonical path established in NIBLAN-SAD-001 Section 57 and is referenced by all CI/CD pipelines, Docker builds, and Kubernetes manifests.

The backend binary is structured with multiple entry points to support different runtime modes. The same codebase compiles into three executables, determined by which `cmd/` subdirectory is built:

| Entry Point | Purpose | Command |
|---|---|---|
| `cmd/api/main.go` | HTTP REST and WebSocket server — the primary runtime | `go run ./cmd/api` |
| `cmd/worker/main.go` | Background job worker — processes task queues and Outbox relay | `go run ./cmd/worker` |
| `cmd/migrate/main.go` | Database migration runner — applies pending schema migrations | `go run ./cmd/migrate` |

All three entry points share the same `internal/` packages. The selection of which packages to wire is determined by the entry point's `main.go` through the dependency injection bootstrap (Section 24). This avoids code duplication while keeping startup profiles separate: the API server does not start background worker goroutine pools, and the worker process does not bind to an HTTP port.

---

## 15. Folder Structure

The following is the authoritative folder structure for the NIBLAN Go backend. It extends and details the canonical structure established in NIBLAN-SAD-001 Section 57, incorporating the module-to-schema mapping defined in NIBLAN-DBA-SPEC-001 Section 16.1.

```
apps/backend/
├── cmd/
│   ├── api/
│   │   └── main.go                   # REST + WebSocket server entry point
│   ├── worker/
│   │   └── main.go                   # Background worker entry point
│   └── migrate/
│       └── main.go                   # Migration runner entry point
├── internal/
│   ├── bootstrap/
│   │   ├── api.go                    # API server wiring (DI container assembly)
│   │   ├── worker.go                 # Worker wiring (DI container assembly)
│   │   └── migrate.go                # Migration runner wiring
│   ├── config/
│   │   ├── config.go                 # Config struct definition
│   │   └── loader.go                 # Environment variable loading and validation
│   ├── modules/
│   │   ├── auth/                     # Authentication module (schema: auth.*)
│   │   │   ├── domain/
│   │   │   │   ├── account.go        # Account aggregate root
│   │   │   │   ├── session.go        # Session entity
│   │   │   │   └── errors.go         # Auth-scoped domain errors
│   │   │   ├── application/
│   │   │   │   ├── service.go        # AuthService interface
│   │   │   │   └── service_impl.go   # AuthService implementation
│   │   │   ├── infrastructure/
│   │   │   │   └── repository/
│   │   │   │       ├── account_repo.go
│   │   │   │       └── session_repo.go
│   │   │   ├── interfaces/
│   │   │   │   ├── handler.go        # HTTP handlers
│   │   │   │   └── dto/
│   │   │   │       ├── login_request.go
│   │   │   │       └── login_response.go
│   │   │   └── routes.go             # Route registration for auth module
│   │   ├── users/                    # Users module (schema: users.*)
│   │   │   ├── domain/
│   │   │   ├── application/
│   │   │   ├── infrastructure/
│   │   │   │   └── repository/
│   │   │   ├── interfaces/
│   │   │   │   ├── handler.go
│   │   │   │   └── dto/
│   │   │   └── routes.go
│   │   ├── books/                    # Books module (schema: books.*)
│   │   │   ├── domain/
│   │   │   ├── application/
│   │   │   ├── infrastructure/
│   │   │   │   └── repository/
│   │   │   ├── interfaces/
│   │   │   │   ├── handler.go
│   │   │   │   └── dto/
│   │   │   └── routes.go
│   │   ├── articles/                 # Articles module (schema: articles.*)
│   │   ├── podcasts/                 # Podcasts module (schema: podcasts.*)
│   │   ├── reading_rooms/            # Reading Rooms module (schema: reading_rooms.*)
│   │   │   ├── domain/
│   │   │   ├── application/
│   │   │   ├── infrastructure/
│   │   │   │   └── repository/
│   │   │   ├── interfaces/
│   │   │   │   ├── handler.go        # REST handlers
│   │   │   │   ├── ws_handler.go     # WebSocket handler
│   │   │   │   └── dto/
│   │   │   └── routes.go
│   │   ├── ai/                       # AI module (schema: ai.*)
│   │   ├── forest/                   # Knowledge Forest module (schemas: forest.*, knowledge score.*, achievements.*, leaderboards.*)
│   │   ├── tournaments/              # Tournaments module (schema: tournaments.*)
│   │   ├── notifications/            # Notifications module (schema: notifications.*)
│   │   ├── payments/                 # Payments module (schema: payments.*)
│   │   ├── search/                   # Search module (schema: search.*)
│   │   └── admin/                    # Administration module (schema: admin.*)
│   └── shared/
│       ├── middleware/
│       │   ├── auth.go               # JWT validation middleware
│       │   ├── rbac.go               # RBAC enforcement middleware
│       │   ├── cors.go               # CORS policy middleware
│       │   ├── rate_limit.go         # Rate limiting middleware
│       │   ├── request_id.go         # Correlation ID injection
│       │   └── logger.go             # Request logging middleware
│       ├── errors/
│       │   ├── domain_error.go       # DomainError type and ErrorCode constants
│       │   └── http_mapper.go        # Maps DomainError to HTTP status codes
│       ├── events/
│       │   ├── event.go              # Event, EventPublisher, EventConsumer interfaces
│       │   └── outbox_publisher.go   # OutboxPublisher implementation (writes to shared.outbox_events)
│       ├── database/
│       │   ├── postgres.go           # pgxpool setup and connection lifecycle
│       │   └── transaction.go        # TransactionManager interface and implementation
│       ├── cache/
│       │   └── redis.go              # Redis client setup and connection lifecycle
│       ├── logger/
│       │   ├── logger.go             # zerolog wrapper, structured logger interface
│       │   └── redaction.go          # PII-safe log field redaction (sensitive:"true" fields)
│       ├── tracing/
│       │   └── otel.go               # OpenTelemetry tracer setup and span utilities
│       ├── metrics/
│       │   └── prometheus.go         # Prometheus registry and standard metrics
│       ├── health/
│       │   └── handler.go            # /health/live and /health/ready handlers
│       ├── pagination/
│       │   └── pagination.go         # Cursor/offset pagination utilities
│       ├── validation/
│       │   └── validator.go          # Request validation (library: [PLACEHOLDER])
│       └── response/
│           └── response.go           # Standardized API response envelope
├── migrations/
│   ├── V{epoch_ms}__auth__create_accounts_table.sql
│   └── ...                           # Per NIBLAN-DBA-SPEC-001 Section 45 naming convention
├── Dockerfile                        # Multi-stage production Docker build
├── .dockerignore
├── go.mod
├── go.sum
└── Makefile                          # Developer task automation
```

> **Convention:** Every module under `internal/modules/` follows the same four-layer structure: `domain/`, `application/`, `infrastructure/`, `interfaces/`. This structure is enforced at code review and may be enforced by CI tooling in the future.

> *Assumption: The `forest/` module owns all four schemas (`forest.*`, `knowledge score.*`, `achievements.*`, `leaderboards.*`) as documented in NIBLAN-DBA-SPEC-001 Section 16.1 (mapped to `services/forest` in the DB spec's nomenclature; mapped to `modules/forest/` here).*

---

## 16. Package Structure

### 16.1 Go Package Naming

Go package names follow the conventions established in NIBLAN-SAD-001 Section 56:

- Singular, lowercase, short, no underscores: `auth`, `user`, `book`, `payment`
- Package names match the directory name exactly
- No `_module`, `_service`, or `_handler` suffixes in package names — the directory path conveys the layer context

### 16.2 Layer Packages Per Module

Each module declares four layer packages. The following table describes each layer's responsibilities and import rules.

| Layer Package | Responsibilities | May Import | Must NOT Import |
|---|---|---|---|
| `domain` | Entities, Value Objects, Aggregate Roots, domain errors, domain events | Standard library only, other domain packages where a legitimate cross-domain value type is needed (rare, must be documented) | `application`, `infrastructure`, `interfaces`, any HTTP/DB/cache package |
| `application` | Service interfaces (declared as Go interfaces), service implementations, use-case orchestration, transaction boundaries | `domain` (same module), `shared/events`, `shared/database` (for `TransactionManager`) | `interfaces`, any HTTP package, any direct DB driver import |
| `infrastructure` | Repository implementations, cache adapters, external HTTP client adapters | `domain` (same module), `shared/database`, `shared/cache` | `application`, `interfaces` |
| `interfaces` | HTTP handlers, WebSocket handlers, DTO structs, route registration | `application` (service interfaces only, never implementation structs), `shared/errors`, `shared/response`, `shared/middleware` | `domain` directly (domain types may appear in DTOs only if they carry no behavior — value objects as data types; never importing domain service functions), `infrastructure` |

> **Critical rule:** `interfaces` packages import `application` interfaces, never `application` or `infrastructure` implementation structs. This is the mechanical enforcement of Dependency Inversion (Principle A6, Section 10). The concrete implementation struct is wired in `bootstrap/` via the dependency injection framework — never in `interfaces/`.

### 16.3 Shared Packages

Shared packages under `internal/shared/` are owned by no specific module. They provide cross-cutting infrastructure that all modules consume.

| Package | Purpose | Key Types |
|---|---|---|
| `shared/middleware` | HTTP middleware chain | `AuthMiddleware`, `RBACMiddleware`, `CORSMiddleware`, `RateLimitMiddleware`, `RequestIDMiddleware` |
| `shared/errors` | Domain error model | `DomainError`, `ErrorCode` constants |
| `shared/events` | Event abstractions and Outbox publisher | `Event`, `EventPublisher` interface, `OutboxPublisher` |
| `shared/database` | PostgreSQL pool | `DB` struct wrapping `pgxpool.Pool`, `TransactionManager` interface |
| `shared/cache` | Redis client | `Cache` struct wrapping the Redis client |
| `shared/logger` | Structured logging | `Logger` interface, `ZerologLogger` implementation |
| `shared/tracing` | Distributed tracing | OTel tracer, span utilities, `TraceID` extraction |
| `shared/metrics` | Prometheus metrics | Standard HTTP/DB/cache metrics, `MetricsRegistry` |
| `shared/health` | Health check handlers | `LiveHandler`, `ReadyHandler` |
| `shared/pagination` | Pagination utilities | `PageRequest`, `PageResponse`, cursor encoding/decoding |
| `shared/validation` | Request validation | `Validate` function wrapping the chosen validation library |
| `shared/response` | Response serialization | `APIResponse`, `ErrorResponse`, `MetaBlock` |

---

## 17. Modular Monolith Organization

The NIBLAN backend compiles into a single Go binary. Internal module isolation is enforced entirely through Go's package system and code-review discipline, not through network boundaries. This section describes how that isolation is maintained structurally.

The following diagram shows the overall organization of the modular monolith, depicting how each module relates to its schema, its layer packages, and the shared kernel.

```mermaid
flowchart TD
    subgraph Entry["Entry Points (cmd/)"]
        API[cmd/api/main.go]
        WORKER[cmd/worker/main.go]
        MIGRATE[cmd/migrate/main.go]
    end

    subgraph Bootstrap["Bootstrap (internal/bootstrap/)"]
        BAPI[api.go — DI wiring for API server]
        BWRK[worker.go — DI wiring for workers]
    end

    subgraph Shared["Shared Kernel (internal/shared/)"]
        MID[middleware]
        ERR[errors]
        EVT[events]
        DB[database]
        CACHE[cache]
        LOG[logger]
        TRACE[tracing]
        MET[metrics]
        RESP[response]
    end

    subgraph Modules["Domain Modules (internal/modules/)"]
        direction LR
        AUTH[auth]
        USERS[users]
        BOOKS[books]
        ART[articles]
        POD[podcasts]
        RR[reading_rooms]
        AI[ai]
        FOREST[forest]
        TOUR[tournaments]
        NOTIF[notifications]
        PAY[payments]
        SRCH[search]
        ADM[admin]
    end

    subgraph Infra["Infrastructure (external services)"]
        PG[(PostgreSQL)]
        RDS[(Redis)]
        OS[(OpenSearch)]
        S3[(Object Storage)]
    end

    API --> BAPI
    WORKER --> BWRK
    BAPI --> Modules
    BAPI --> Shared
    BWRK --> Modules
    BWRK --> Shared
    Modules --> DB
    Modules --> CACHE
    Modules --> EVT
    DB --> PG
    CACHE --> RDS
    SRCH --> OS
    BOOKS --> S3
```

### 17.1 Cross-Module Communication Rules

The following table defines every permitted path for one module to interact with another, and the rationale for each path's scope.

| Path | Mechanism | When Used | Example |
|---|---|---|---|
| Asynchronous side effect | `shared/events` → Outbox Pattern → `shared.outbox_events` table | When Module A's write triggers behavior in Module B, and delay is acceptable | Content module writes `content.chapter_read` event; Forest module worker consumes it to award Knowledge Score |
| Synchronous dependency (narrow) | Module A's `application` layer imports Module B's `application` service interface (not implementation) | When Module A needs a real-time answer from Module B and cannot tolerate event lag | Auth module validates a session; the calling module needs the account status synchronously |
| Admin cross-module read | Module A reads a view in the `admin` schema exposed specifically for admin tooling | Admin-only reporting and moderation workflows | Admin module reads `books.*` via a scoped security_barrier view |
| Shared reference data | Any module reads `shared.*` tables (files, languages, currencies, countries) | Any module needing reference data not module-owned | Books module reads `shared.files` for cover metadata |

Direct cross-module imports of `domain` packages from another module are prohibited. A module requiring a piece of data from another module's domain must receive it through one of the four sanctioned paths above.

---

## 18. Module Boundaries

Module ownership rules are inherited directly from NIBLAN-DBA-SPEC-001 Section 17. The following table is the authoritative listing for the backend layer, cross-referencing the database schema ownership.

| Go Module (`internal/modules/<name>`) | Owned Schemas | Owns Data About | Must NOT Own |
|---|---|---|---|
| `auth` | `auth.*` | Credentials, sessions, MFA, OAuth identities | User profile information (display name, bio) — that is `users` |
| `users` | `users.*` | Profiles, social graph, preferences, device tokens | Login credentials |
| `books` | `books.*` | Book catalog, chapters, reading progress, bookmarks, highlights, notes | Cross-content discovery ranking (`search`), payment entitlement (`payments`) |
| `articles` | `articles.*` | Article content, comments | — |
| `podcasts` | `podcasts.*` | Shows, episodes, play progress | — |
| `reading_rooms` | `reading_rooms.*` | Live session state, membership, room chat | Long-term chat analytics (data warehouse, out of scope) |
| `ai` | `ai.*` | Assistant config, conversation transcripts, embeddings, usage/cost | Which features are AI-gated (that is `payments`) |
| `forest` | `forest.*`, `knowledge score.*`, `achievements.*`, `leaderboards.*` | Knowledge Forest state: Knowledge Forest, Knowledge Score ledger, achievements, leaderboard rankings | Source activity events themselves (received via Outbox, never by direct cross-schema join) |
| `tournaments` | `tournaments.*` | Competitive structure, brackets, match results | Knowledge Score awarding mechanics (delegates to `forest` via Outbox event) |
| `notifications` | `notifications.*` | Delivery state, templates, device tokens, preferences | The business reason a notification fires (producers publish Outbox events; `notifications` only consumes) |
| `payments` | `payments.*` | Billing, subscriptions, invoices, transactions, payment methods | Tax/accounting ledger of record (synced externally) |
| `search` | `search.*` | Index job orchestration, query analytics | Source-of-truth content (always PostgreSQL; OpenSearch is rebuildable) |
| `admin` | `admin.*` | RBAC roles/permissions, moderation queue, feature flags, system settings | Per-module business data (reads other schemas via scoped views, not direct table access) |

---

## 19. Shared Kernel

The Shared Kernel (`internal/shared/`) contains cross-cutting concerns that are not owned by any single module. All modules may import shared packages. Shared packages must not import any module package — that direction is a layering violation.

The Shared Kernel is not a "utilities dumping ground." The test for inclusion in `internal/shared/` is: does this code serve a concern that every module needs, where placing it in any one module would artificially make that module a dependency of all others? If yes, it belongs in shared. If it is specific to one or two modules, it belongs in those modules.

### 19.1 Shared Kernel Contents

The components of the Shared Kernel are enumerated in Section 16.3. Key design points:

- `shared/events` defines the `EventPublisher` interface and the `OutboxPublisher` implementation. Module `application` layers depend on the `EventPublisher` interface — the concrete `OutboxPublisher` is wired in `bootstrap/`. This keeps the module's business logic decoupled from the physical Outbox implementation.
- `shared/database` provides the `TransactionManager` interface that `application` layers use to demarcate transactions. The implementation wraps `pgxpool`. Module repositories receive a `*pgxpool.Conn` (or a transaction-wrapped equivalent) via the `TransactionManager` — they never manage their own connections directly.
- `shared/errors` defines the `DomainError` type and `ErrorCode` constants. Every module's `domain/errors.go` declares module-specific error codes as typed constants using the shared `ErrorCode` type and `DomainError` constructor. The `shared/errors/http_mapper.go` maps these codes to HTTP status codes at the interface boundary.

---

## 20. Domain Layer

The domain layer is the innermost ring of Clean Architecture. It contains pure Go code describing the business domain: what things are, what invariants they enforce, and what events they raise.

### 20.1 Aggregates and Entities

Each module's `domain/` package declares one or more **Aggregates**. An Aggregate is a cluster of related entities and value objects that are always treated as a single consistency unit. Every Aggregate has an **Aggregate Root** — the only entity through which external code may access or mutate the aggregate.

The following diagram illustrates the Books module's domain layer:

```mermaid
classDiagram
    class Book {
        +UUID ID
        +string Title
        +string Slug
        +string LanguageID
        +BookStatus Status
        +time.Time PublishedAt
        +Publish() error
        +Unpublish() error
        +RaiseDomainEvent(event DomainEvent)
    }
    class Chapter {
        +UUID ID
        +UUID BookID
        +int OrderIndex
        +string Title
        +string Body
    }
    class ReadingProgress {
        +UUID ID
        +UUID AccountID
        +UUID BookID
        +numeric PercentageComplete
        +int LastChapterIndex
        +UpdateProgress(chapterIndex int, percentage float64) error
    }
    class BookStatus {
        <<enumeration>>
        Draft
        InReview
        Published
        Unpublished
        Archived
    }

    Book "1" *-- "many" Chapter : owns
    Book --> BookStatus
    ReadingProgress ..> Book : references
```

### 20.2 Domain Rules

- Aggregate Roots are Go structs with exported fields and exported methods that enforce invariants.
- State transitions that have business significance (e.g., `Book.Publish()`, `Account.Suspend()`) are methods on the Aggregate Root, not bare field assignments.
- Methods that enforce an invariant return a `DomainError` when the invariant is violated.
- Aggregates raise domain events (Section 38) by appending to an internal `domainEvents []DomainEvent` slice. The Application Service collects and publishes these events after the successful commit of a transaction.

### 20.3 Value Objects

Value Objects are immutable, identity-less types defined by their attributes. They carry validation at construction time.

```go
// internal/modules/payments/domain/money.go
package domain

import "errors"

// Money represents an amount in minor currency units with an ISO 4217 currency code.
// Per NIBLAN-DBA-SPEC-001 Section 15, money is always stored as integer minor units.
type Money struct {
    amount   int64
    currency string // ISO 4217, e.g. "USD"
}

func NewMoney(amount int64, currency string) (Money, error) {
    if len(currency) != 3 {
        return Money{}, errors.New("currency must be a 3-character ISO 4217 code")
    }
    if amount < 0 {
        return Money{}, errors.New("amount must not be negative")
    }
    return Money{amount: amount, currency: currency}, nil
}

func (m Money) Amount() int64   { return m.amount }
func (m Money) Currency() string { return m.currency }
```

### 20.4 Domain Errors

Each module's `domain/errors.go` declares the error codes specific to that module, using the shared `DomainError` constructor:

```go
// internal/modules/auth/domain/errors.go
package domain

import "github.com/niblan/backend/internal/shared/errors"

const (
    ErrInvalidCredentials errors.ErrorCode = "AUTH_INVALID_CREDENTIALS"
    ErrAccountLocked      errors.ErrorCode = "AUTH_ACCOUNT_LOCKED"
    ErrSessionExpired     errors.ErrorCode = "AUTH_SESSION_EXPIRED"
    ErrMFARequired        errors.ErrorCode = "AUTH_MFA_REQUIRED"
)
```

---

## 21. Application Layer

The Application Layer orchestrates domain objects and transactions to fulfill use cases. It contains no business rules — it delegates all invariant enforcement to the domain layer. It is the layer that defines service interfaces consumed by the Interface Layer.

### 21.1 Service Interface Pattern

Every module declares its service contract as a Go interface in `application/service.go`. The implementation is in `application/service_impl.go`. This separation means the Interface Layer depends on the interface type, not the implementation struct.

```go
// internal/modules/auth/application/service.go
package application

import (
    "context"
    "github.com/niblan/backend/internal/modules/auth/domain"
    "github.com/niblan/backend/internal/modules/auth/interfaces/dto"
)

// AuthService defines the contract for authentication use cases.
// The Interface Layer depends on this interface; the concrete implementation
// is wired via DI in internal/bootstrap/.
type AuthService interface {
    Login(ctx context.Context, req dto.LoginRequest) (dto.TokenPair, error)
    RefreshToken(ctx context.Context, refreshToken string) (dto.TokenPair, error)
    Logout(ctx context.Context, sessionID string) error
    GetSession(ctx context.Context, sessionID string) (*domain.Session, error)
}
```

### 21.2 Transaction Boundary Rule

Application Services demarcate transaction boundaries. Each use case that must be atomic wraps its operations in a `TransactionManager.WithTx()` call. The transaction scope corresponds exactly to one business invariant — never spans multiple unrelated invariants in a single transaction.

Per NIBLAN-DBA-SPEC-001 Section 52.1, a database transaction wraps exactly one business invariant. Multi-module outcomes are composed via the Outbox Pattern (Section 39), not via multi-step transactions.

```go
// internal/modules/books/application/service_impl.go (illustrative excerpt)
package application

import (
    "context"
    "github.com/niblan/backend/internal/modules/books/domain"
    "github.com/niblan/backend/internal/shared/database"
    "github.com/niblan/backend/internal/shared/events"
)

type bookServiceImpl struct {
    bookRepo    BookRepository
    txManager   database.TransactionManager
    outbox      events.EventPublisher
}

func (s *bookServiceImpl) PublishBook(ctx context.Context, bookID string) error {
    return s.txManager.WithTx(ctx, func(ctx context.Context) error {
        book, err := s.bookRepo.FindByID(ctx, bookID)
        if err != nil {
            return err
        }
        if err := book.Publish(); err != nil { // Domain invariant checked here
            return err
        }
        if err := s.bookRepo.Save(ctx, book); err != nil {
            return err
        }
        // Publish domain events collected by the aggregate root
        for _, evt := range book.PullDomainEvents() {
            if err := s.outbox.Publish(ctx, evt); err != nil {
                return err
            }
        }
        return nil
    })
}
```

### 21.3 Repository Interfaces

Application services depend on repository interfaces declared in `application/repositories.go`. These interfaces are satisfied by the concrete repository implementations in `infrastructure/repository/`.

```go
// internal/modules/books/application/repositories.go
package application

import (
    "context"
    "github.com/niblan/backend/internal/modules/books/domain"
)

type BookRepository interface {
    FindByID(ctx context.Context, id string) (*domain.Book, error)
    FindBySlug(ctx context.Context, slug string) (*domain.Book, error)
    Save(ctx context.Context, book *domain.Book) error
    Delete(ctx context.Context, id string) error
}

type ReadingProgressRepository interface {
    FindByAccountAndBook(ctx context.Context, accountID, bookID string) (*domain.ReadingProgress, error)
    Upsert(ctx context.Context, progress *domain.ReadingProgress) error
}
```

---

## 22. Infrastructure Layer

The Infrastructure Layer implements the repository interfaces declared in the Application Layer. Concrete implementations connect to PostgreSQL via `pgx`, to Redis via the chosen Redis client, and to Object Storage via the S3-compatible SDK.

### 22.1 Repository Implementation Pattern

Every repository implementation receives its dependencies (database connection pool, logger, tracer) through constructor injection.

```go
// internal/modules/books/infrastructure/repository/book_repo.go
package repository

import (
    "context"
    "github.com/jackc/pgx/v5/pgxpool"
    "github.com/niblan/backend/internal/modules/books/domain"
    "github.com/niblan/backend/internal/shared/logger"
)

type PostgresBookRepository struct {
    db  *pgxpool.Pool
    log logger.Logger
}

func NewPostgresBookRepository(db *pgxpool.Pool, log logger.Logger) *PostgresBookRepository {
    return &PostgresBookRepository{db: db, log: log}
}

func (r *PostgresBookRepository) FindByID(ctx context.Context, id string) (*domain.Book, error) {
    const query = `
        SELECT id, title, slug, language_id, status, published_at, created_at, updated_at
        FROM books.books
        WHERE id = $1 AND deleted_at IS NULL
    `
    // Row scanning and domain mapping omitted for brevity;
    // must use parameterized queries exclusively (NIBLAN-DBA-SPEC-001 Section 68.3)
    _ = query
    return nil, nil // Implementation placeholder
}
```

### 22.2 Read/Write Connection Routing

Repository methods that can tolerate replica lag (content browsing, leaderboard reads) are annotated to route to a read replica. This routing is handled by the connection proxy layer (PgBouncer + read/write splitting proxy, per NIBLAN-DBA-SPEC-001 Section 49.2). Repository methods signal read-replica eligibility via a context key set by the calling application service.

Methods that must observe their own preceding write — AI conversation reads immediately after sending a message (NIBLAN-DBA-SPEC-001 Section 49.2) — always receive a primary-directed connection context.

### 22.3 Cache Adapter Pattern

Modules that cache entity lookups in Redis implement a cache adapter in their `infrastructure/` package. The adapter wraps the Redis client and is composed into the application service alongside the database repository.

The cache adapter is not a repository — it does not implement the `BookRepository` interface. It is a separate dependency of the Application Service, used to implement the cache-aside pattern: the service checks the cache, falls back to the repository on a miss, and populates the cache.

---

## 23. Interface Layer

The Interface Layer is the HTTP boundary of the NIBLAN backend. It receives external HTTP requests, maps them to application service calls, and serializes responses. It contains no business logic.

### 23.1 Handler Structure

Each module's handler file declares a single struct that holds its application service dependencies:

```go
// internal/modules/books/interfaces/handler.go
package interfaces

import (
    "net/http"
    "github.com/niblan/backend/internal/modules/books/application"
    "github.com/niblan/backend/internal/shared/errors"
    "github.com/niblan/backend/internal/shared/response"
)

type BookHandler struct {
    service application.BookService
}

func NewBookHandler(service application.BookService) *BookHandler {
    return &BookHandler{service: service}
}

func (h *BookHandler) GetBook(w http.ResponseWriter, r *http.Request) {
    // 1. Extract path/query parameters
    // 2. Validate input (Section 29)
    // 3. Call application service
    // 4. Map domain error to HTTP status (Section 34)
    // 5. Serialize and write response (Section 35)
}
```

### 23.2 Route Registration

Each module registers its routes in a `routes.go` file. Route registration receives the router instance and the module's handler:

```go
// internal/modules/books/routes.go
package books

import (
    "github.com/niblan/backend/internal/modules/books/interfaces"
    "github.com/niblan/backend/internal/shared/middleware"
)

// RegisterRoutes wires the books module's HTTP routes.
// The router type is parameterized by [PLACEHOLDER: confirm HTTP router library].
func RegisterRoutes(router Router, handler *interfaces.BookHandler, authMW middleware.AuthMiddleware) {
    books := router.Group("/api/v1/books")
    books.Use(authMW.Require())
    books.GET("/:id", handler.GetBook)
    books.GET("/:id/chapters", handler.ListChapters)
    books.POST("/:id/highlights", handler.CreateHighlight)
}
```

---

## 24. Dependency Injection

NIBLAN uses constructor-based dependency injection. All wiring is concentrated in `internal/bootstrap/`. No module instantiates its own dependencies — all concrete types are constructed and composed by the bootstrap layer.

### 24.1 DI Philosophy

The DI framework used in NIBLAN is [PLACEHOLDER: confirm — Wire (Google), Fx (Uber), or manual wiring via a top-level `wire.go` file; not yet ADR'd]. Regardless of which framework is chosen, the DI contract is:

- Every constructor function accepts only interfaces, never concrete implementation structs (except for infrastructure-layer constructors, which may accept `*pgxpool.Pool` and similar concrete infrastructure types).
- The bootstrap layer is the only place in the codebase where concrete implementation types are referenced directly.
- The DI graph is assembled once at startup; no runtime DI lookups or service-locator patterns are used.

### 24.2 DI Flow Diagram

```mermaid
flowchart TD
    subgraph Bootstrap["internal/bootstrap/api.go"]
        CONFIG[Load Config]
        DB_POOL[New pgxpool.Pool]
        REDIS_CLIENT[New Redis Client]
        LOGGER[New zerolog Logger]
        TRACER[New OTel Tracer]

        BOOK_REPO[New PostgresBookRepository]
        BOOK_SVC[New bookServiceImpl]
        BOOK_HANDLER[New BookHandler]

        ROUTER[New HTTP Router]
        REGISTER[RegisterRoutes]
    end

    CONFIG --> DB_POOL
    CONFIG --> REDIS_CLIENT
    CONFIG --> LOGGER
    CONFIG --> TRACER

    DB_POOL --> BOOK_REPO
    LOGGER --> BOOK_REPO

    BOOK_REPO --> BOOK_SVC
    REDIS_CLIENT --> BOOK_SVC
    LOGGER --> BOOK_SVC

    BOOK_SVC --> BOOK_HANDLER
    BOOK_HANDLER --> REGISTER
    ROUTER --> REGISTER
```

### 24.3 Interface Binding Convention

Application service interfaces are declared in each module's `application/service.go`. The concrete implementation struct in `application/service_impl.go` must satisfy that interface. The bootstrap layer binds them:

```go
// internal/bootstrap/api.go (illustrative excerpt)
package bootstrap

var bookService application.BookService = application.NewBookServiceImpl(
    repository.NewPostgresBookRepository(db, log),
    cache.NewBookCache(redisClient, log),
    outbox.NewOutboxPublisher(db, log),
    database.NewTransactionManager(db),
    log,
)
var bookHandler = interfaces.NewBookHandler(bookService)
```

---

## 25. Repository Pattern

The Repository Pattern abstracts all data persistence behind interfaces declared in the Application Layer. Handlers and Services never hold a database connection directly — they always use a repository interface.

### 25.1 Repository Responsibilities

| Responsibility | Belongs To Repository | Does NOT Belong To Repository |
|---|---|---|
| SQL query execution | Yes | — |
| Row scanning and domain type mapping | Yes | — |
| Soft-delete filtering (`WHERE deleted_at IS NULL`) | Yes — automatically applied on every query unless explicitly overridden | — |
| Business invariant enforcement | No | Application Layer / Domain Layer |
| Transaction demarcation | No | Application Layer (TransactionManager) |
| Cache population | No | Application Layer / Cache Adapter |
| Pagination logic | Partial — executes the paginated SQL; cursor construction is in `shared/pagination` | — |

### 25.2 Soft Delete Convention

Per NIBLAN-DBA-SPEC-001 Section 12.1, every repository query that retrieves active records automatically appends `WHERE deleted_at IS NULL`. This is a repository-layer convention, never a caller responsibility. Queries that intentionally include soft-deleted rows (admin tooling, GDPR export) must explicitly use a separate repository method named with an `IncludingDeleted` suffix.

### 25.3 Repository Flow

```mermaid
sequenceDiagram
    participant SVC as Application Service
    participant TXM as TransactionManager
    participant REPO as Repository
    participant DB as PostgreSQL

    SVC->>TXM: WithTx(ctx, func)
    TXM->>DB: BEGIN
    TXM-->>SVC: ctx with tx conn
    SVC->>REPO: FindByID(ctx, id)
    REPO->>DB: SELECT ... WHERE id=$1 AND deleted_at IS NULL
    DB-->>REPO: row
    REPO-->>SVC: *domain.Book
    SVC->>SVC: book.Publish() — domain invariant check
    SVC->>REPO: Save(ctx, book)
    REPO->>DB: UPDATE books.books SET ...
    DB-->>REPO: OK
    SVC->>REPO: outbox.Publish(ctx, event)
    REPO->>DB: INSERT INTO shared.outbox_events
    DB-->>REPO: OK
    TXM->>DB: COMMIT
```

---

## 26. Service Layer

The Service Layer (Application Services, Section 21) orchestrates domain objects to execute use cases. This section details operational conventions beyond the structural rules already described.

### 26.1 Service Method Conventions

- Every service method accepts `context.Context` as its first argument. Context propagates request-scoped values: correlation ID, trace span, authenticated account ID, transaction connection.
- Service methods never sleep, never block indefinitely, and respect context cancellation. Long-running operations use a timeout derived from the request context.
- Service methods return `(result, error)`. On error, the result is always the zero value of its type — never a partially-filled struct alongside an error.
- Service methods log at the `Debug` level on entry and exit for diagnostic purposes. They log at `Error` level only when they return a non-nil error that is not a known domain error (domain errors are expected; infrastructure errors are exceptional).

### 26.2 Context Values

Authenticated account context and correlation IDs are propagated through `context.Context` using typed, unexported context key types. Extracting these values is done through accessor functions in `shared/middleware`:

```go
// internal/shared/middleware/auth.go
package middleware

import "context"

type contextKey string

const accountIDKey contextKey = "account_id"
const correlationIDKey contextKey = "correlation_id"

func AccountIDFromContext(ctx context.Context) (string, bool) {
    id, ok := ctx.Value(accountIDKey).(string)
    return id, ok
}
```

---

## 27. Controllers

In NIBLAN's terminology, "Controller" and "Handler" are used interchangeably to refer to the HTTP handler functions in the `interfaces/` layer. This section documents handler conventions.

### 27.1 Handler Conventions

- Each handler function performs five steps, in order: (1) parse input, (2) validate input, (3) call the application service, (4) map errors to HTTP responses, (5) write the response.
- Handlers must not contain business logic. A handler that makes decisions based on domain state (other than converting an error to a status code) is a layering violation.
- Handlers extract the authenticated account ID from context using `middleware.AccountIDFromContext()`. They never re-validate the JWT — that is the middleware's responsibility.
- All handler functions have the same signature: `func(w http.ResponseWriter, r *http.Request)`. No handler leaks the router framework's request type into the handler signature directly — adapters wrap framework-specific types where needed.

### 27.2 API Request Flow Diagram

```mermaid
sequenceDiagram
    autonumber
    actor Client as Client (Browser/Mobile)
    participant NGINX as NGINX Ingress
    participant MW as Middleware Chain
    participant H as HTTP Handler
    participant SVC as Application Service
    participant REPO as Repository
    participant DB as PostgreSQL
    participant CACHE as Redis

    Client->>NGINX: HTTP Request + JWT
    NGINX->>MW: Forward (SSL terminated)
    MW->>MW: RequestID middleware — inject correlation_id
    MW->>MW: Logger middleware — log request
    MW->>MW: Auth middleware — validate JWT, set account_id in ctx
    MW->>MW: RBAC middleware — verify scope
    MW->>H: Handler called
    H->>H: Parse + validate input DTO
    H->>SVC: Call use-case method(ctx, ...)
    SVC->>CACHE: Check cache (read-aside)
    alt Cache Hit
        CACHE-->>SVC: Cached result
    else Cache Miss
        SVC->>REPO: Repository query
        REPO->>DB: Parameterized SQL
        DB-->>REPO: Rows
        REPO-->>SVC: Domain entity
        SVC->>CACHE: Populate cache
    end
    SVC-->>H: Result or DomainError
    H->>H: Map DomainError → HTTP status
    H-->>Client: JSON response (Section 35)
```

---

## 28. DTO Strategy

Data Transfer Objects (DTOs) are the only types that cross the interface boundary. They decouple the wire format from the domain model.

### 28.1 DTO Placement

DTOs are declared in each module's `interfaces/dto/` package. They are plain Go structs with JSON struct tags and, where applicable, validation struct tags.

### 28.2 DTO Rules

- Request DTOs carry only the fields the client submits. They never embed domain entity types.
- Response DTOs carry only the fields the client should receive. Sensitive fields (password hashes, internal IDs that should not be exposed) are never included in response DTOs.
- Domain entities are mapped to DTOs at the handler boundary — never stored in DTOs, never returned from Application Services. Application Services return domain types; Handlers map domain types to DTOs.
- Money fields in response DTOs are serialized as an object: `{"amount": 1999, "currency": "USD"}` — never as a float, per NIBLAN-DBA-SPEC-001 Section 15.

### 28.3 DTO Example

```go
// internal/modules/auth/interfaces/dto/login.go
package dto

// LoginRequest is the DTO for POST /api/v1/auth/login.
type LoginRequest struct {
    Email    string `json:"email"    validate:"required,email"`
    Password string `json:"password" validate:"required,min=8"`
}

// TokenPair is the DTO returned on successful authentication.
// The refresh token is set as an HttpOnly cookie; it does not appear in this struct.
type TokenPair struct {
    AccessToken string `json:"access_token"`
    ExpiresAt   int64  `json:"expires_at"` // Unix timestamp
    TokenType   string `json:"token_type"`  // Always "Bearer"
}
```

---

## 29. Validation

Input validation is applied at the interface boundary — in the handler, before any application service call. The domain layer additionally enforces invariants, but the handler's validation catches malformed input before it reaches domain logic.

### 29.1 Validation Strategy

| Validation Type | Location | Responsibility |
|---|---|---|
| Structural / type / format | `interfaces/` handler, using the validation library | `validate:"required,email"`, `validate:"min=1,max=255"`, UUID format |
| Business invariant | `domain/` entity method | e.g., `book.Publish()` returns `ErrBookAlreadyPublished` if status is already `published` |
| Cross-field constraint | `interfaces/` handler (for wire-level constraints) or `domain/` (for business-level constraints) | e.g., `end_time` must be after `start_time` |
| Authorization constraint | `shared/middleware/rbac.go` | e.g., the requesting account must own the resource |

### 29.2 Validation Library

[PLACEHOLDER: confirm validation library — `github.com/go-playground/validator/v10` is a common Go choice; not yet ADR'd. The library must support struct tag validation, custom validators, and internationalized error messages.]

### 29.3 Validation Failure Response

Validation failures return HTTP 422 Unprocessable Entity with the standard error envelope (Section 35) and a `details` field enumerating each field-level error:

```json
{
  "status": "error",
  "error": {
    "code": "ERR_VALIDATION",
    "message": "Request validation failed.",
    "details": {
      "email": "must be a valid email address",
      "password": "must be at least 8 characters"
    }
  },
  "meta": {
    "request_id": "req-018f-2c4a-...",
    "timestamp": 1751299200
  }
}
```

---

## 30. Middleware

Middleware is applied at the router level as a composable chain. All middleware lives in `internal/shared/middleware/`. No module declares its own middleware — module-specific behavior (e.g., "this endpoint requires Creator role") is expressed through RBAC middleware configuration, not a new middleware file.

### 30.1 Middleware Chain

The following diagram shows the middleware execution order for a standard authenticated API request.

```mermaid
flowchart LR
    REQ[HTTP Request] --> RID[RequestID\nMiddleware]
    RID --> LOG[Logger\nMiddleware]
    LOG --> CORS[CORS\nMiddleware]
    CORS --> RATELIM[Rate Limit\nMiddleware]
    RATELIM --> AUTH[Auth\nMiddleware]
    AUTH --> RBAC[RBAC\nMiddleware]
    RBAC --> HANDLER[Handler]
    HANDLER --> RESP[HTTP Response]
```

### 30.2 Middleware Descriptions

| Middleware | Responsibility | Notes |
|---|---|---|
| `RequestID` | Generates a UUIDv7 correlation ID; injects it into request context and response header `X-Request-ID` | Applied to every request, authenticated or not |
| `Logger` | Logs incoming request method, path, and correlation ID at `Info` level; logs response status and duration after handler returns | Must not log query parameters containing PII (Section 45.3) |
| `CORS` | Sets `Access-Control-Allow-*` headers per the configured allowed-origins list | Allowed origins are injected from config, not hardcoded |
| `Rate Limit` | Enforces per-IP and per-account request limits using Redis sliding-window counters | Returns HTTP 429 with `Retry-After` header on violation |
| `Auth` | Validates the JWT access token from the `Authorization: Bearer <token>` header (or `HttpOnly` cookie for browser clients); sets `account_id` and `session_id` in context; returns 401 on absence or invalid token | Does not perform scope/role checks — that is RBAC |
| `RBAC` | Reads the required permission scope from route metadata; verifies the authenticated account's claims contain that scope; returns 403 on insufficient permission | Configured per route in `routes.go`, not hardcoded in middleware |

---

## 31. Authentication Integration

Authentication is the responsibility of the `auth` module. All other modules consume authentication state from context — they never re-validate tokens.

### 31.1 Token Architecture

Per NIBLAN-SAD-001 Section 33:

| Token | Lifetime | Format | Storage |
|---|---|---|---|
| Access Token | 15 minutes | JWT, signed RS256 with private key | `Authorization: Bearer` header or `HttpOnly` cookie |
| Refresh Token | 30 days | Cryptographically secure random string (opaque) | HttpOnly cookie; hash stored in Redis at `refresh:{user_id}:{token_hash}` |

The Refresh Token value stored in Redis is the **hash** of the token, not the raw value. Per NIBLAN-DBA-SPEC-001 Section 19.5 and the threat model (Section 69 of the DB spec), raw refresh tokens are never stored in the database or cache — only their hash.

### 31.2 JWT Claims Structure

JWT access tokens carry the following claims:

| Claim | Type | Value |
|---|---|---|
| `sub` | string | `account_id` (UUIDv7) — references `auth.accounts.id` |
| `session_id` | string | `session_id` (UUIDv7) — references `auth.sessions.id` |
| `role` | string | Primary role (`reader`, `creator`, `admin`, `super_admin`) |
| `scopes` | string[] | Permission scope array (e.g., `["read:content","write:highlights"]`) |
| `email_verified` | bool | Whether `auth.accounts.email_verified_at` is non-null |
| `iat` | number | Issued-at Unix timestamp |
| `exp` | number | Expiry Unix timestamp (`iat + 900` for 15-minute tokens) |

### 31.3 Authentication Flow

```mermaid
sequenceDiagram
    autonumber
    actor Client
    participant Auth as Auth Module Handler
    participant AuthSvc as AuthService
    participant DB as PostgreSQL (auth.*)
    participant Redis as Redis

    Client->>Auth: POST /api/v1/auth/login {email, password}
    Auth->>AuthSvc: Login(ctx, dto.LoginRequest)
    AuthSvc->>DB: SELECT * FROM auth.accounts WHERE email = $1 AND deleted_at IS NULL
    DB-->>AuthSvc: account row
    AuthSvc->>AuthSvc: Verify Argon2id hash (NIBLAN-SAD-001 §33)
    AuthSvc->>DB: UPDATE auth.accounts SET last_login_at, failed_login_attempts=0
    AuthSvc->>DB: INSERT INTO auth.sessions (id, account_id, refresh_token_hash, ...)
    AuthSvc->>Redis: SET refresh:{account_id}:{token_hash} session_id TTL=30d
    AuthSvc->>DB: INSERT INTO auth.login_audit_log (result='success', ...)
    AuthSvc-->>Auth: dto.TokenPair
    Auth-->>Client: 200 OK {access_token} + Set-Cookie: refresh_token (HttpOnly)
```

### 31.4 Token Refresh Flow

```mermaid
sequenceDiagram
    actor Client
    participant Auth as Auth Module Handler
    participant AuthSvc as AuthService
    participant Redis as Redis
    participant DB as PostgreSQL

    Client->>Auth: POST /api/v1/auth/refresh (HttpOnly cookie: refresh_token)
    Auth->>AuthSvc: RefreshToken(ctx, rawRefreshToken)
    AuthSvc->>AuthSvc: hash(rawRefreshToken) → tokenHash
    AuthSvc->>Redis: GET refresh:{account_id}:{tokenHash}
    alt Token found in Redis
        Redis-->>AuthSvc: session_id
        AuthSvc->>DB: SELECT * FROM auth.sessions WHERE id = session_id AND deleted_at IS NULL
        DB-->>AuthSvc: session
        AuthSvc->>AuthSvc: Issue new JWT AccessToken
        AuthSvc-->>Auth: dto.TokenPair
        Auth-->>Client: 200 OK {new access_token}
    else Token not found (expired or revoked)
        AuthSvc-->>Auth: ErrSessionExpired
        Auth-->>Client: 401 Unauthorized
    end
```

### 31.5 Session Revocation

On logout, the Auth Service deletes the Redis session key and soft-deletes the `auth.sessions` row. On account suspension (admin action), the Auth Service publishes an `account.suspended` Outbox event; a dedicated worker performs a Redis key-pattern scan and deletes all `refresh:{account_id}:*` keys, consistent with NIBLAN-DBA-SPEC-001 Section 12.3's cascading soft-delete rule for sessions.

---

## 32. Authorization

Authorization is enforced at the router middleware layer via RBAC scope checking. This section describes the authorization model.

### 32.1 RBAC Model

Per NIBLAN-SAD-001 Section 34, NIBLAN uses Role-Based Access Control with permission scopes. The role-to-scope mapping is:

| Role | Scopes |
|---|---|
| `reader` | `read:content`, `write:highlights`, `join:rooms` |
| `creator` | `read:content`, `write:own_content`, `view:analytics` |
| `admin` | `read:all`, `write:all`, `moderate:chat`, `view:reports` |
| `super_admin` | All scopes |

### 32.2 Authorization Flow

```mermaid
flowchart TD
    A[Authenticated Request arrives at RBAC Middleware] --> B[Extract account claims from context]
    B --> C[Read required scope from route metadata]
    C --> D{Claims contain required scope?}
    D -- Yes --> E[Call handler]
    D -- No --> F[Return HTTP 403 Forbidden]
```

### 32.3 Resource Ownership Authorization

For resources that are user-owned (e.g., a user's reading progress, their own content), ownership is verified within the Application Service, not at the middleware layer. The service fetches the resource and compares `resource.AccountID` with `accountIDFromContext(ctx)`. If they do not match and the calling account does not hold an admin scope, the service returns `ErrForbidden`.

This two-level approach (middleware for role/scope, service for ownership) is the NIBLAN convention. Middleware does not load domain entities — that would couple the middleware chain to each module's database schema.

---

## 33. API Standards

### 33.1 URL Conventions

Per NIBLAN-SAD-001 Section 32:

- All public API endpoints are prefixed with `/api/v1/`.
- Resource names are plural nouns in lowercase kebab-case: `/books`, `/reading-rooms`, `/user-profiles`.
- Hierarchical sub-resources use path nesting: `GET /api/v1/books/{id}/chapters`.
- Query parameter names are `snake_case`: `?page_size=20&cursor=...`.

### 33.2 HTTP Method Semantics

| Operation | HTTP Method | Notes |
|---|---|---|
| Retrieve a resource | GET | Idempotent, cacheable |
| Create a resource | POST | Non-idempotent unless an idempotency key is supplied |
| Replace a resource | PUT | Full replacement; idempotent |
| Partial update | PATCH | Partial update; idempotent on repeated identical calls |
| Delete a resource | DELETE | Soft delete unless the endpoint is explicitly documented as hard-delete |

### 33.3 Pagination

All list endpoints that return unbounded result sets use cursor-based pagination. Offset pagination is available only for Admin list endpoints where jumping to a specific page is a product requirement.

Cursor pagination response shape:

```json
{
  "status": "success",
  "data": { "items": [ /* ... */ ] },
  "meta": {
    "request_id": "req-018f-...",
    "timestamp": 1751299200,
    "pagination": {
      "next_cursor": "eyJpZCI6IjAxOGYtLi4ifQ==",
      "has_more": true,
      "page_size": 20
    }
  }
}
```

### 33.4 Idempotency

Mutating endpoints that can plausibly be retried (payment operations, subscription creation, content upload initiation) accept an `Idempotency-Key` header. The backend records the response for the first request under that key in Redis with a 24-hour TTL. Subsequent requests with the same key return the cached response without re-executing the operation. This mirrors the database-level idempotency constraint for `payments.transactions` described in NIBLAN-DBA-SPEC-001 Section 29.4.

### 33.5 API Versioning

API versioning uses URL-path versioning (`/api/v1/`, `/api/v2/`). Header-based versioning is not used. A new major version of the API is created only when a breaking change cannot be expressed in a backward-compatible manner. The previous major version is maintained for a minimum of [PLACEHOLDER: confirm deprecation window — 6 months assumed; not yet ADR'd].

---

## 34. Error Handling

### 34.1 Error Philosophy

Go errors are values. NIBLAN never uses `panic` for expected error conditions. Every error returned from a repository, service, or infrastructure call is either handled, wrapped with context, or mapped to a domain error at the module boundary.

### 34.2 DomainError Type

```go
// internal/shared/errors/domain_error.go
package errors

import "fmt"

// ErrorCode is a typed string constant uniquely identifying an error category.
type ErrorCode string

// DomainError is the canonical error type propagated from the domain and application
// layers to the interface layer. It carries a machine-readable code, a human-readable
// message, and an optional underlying error for logging purposes.
type DomainError struct {
    Code    ErrorCode
    Message string
    Err     error // The wrapped underlying error, for logging only — never exposed to API clients
}

func (e *DomainError) Error() string {
    if e.Err != nil {
        return fmt.Sprintf("[%s] %s: %v", e.Code, e.Message, e.Err)
    }
    return fmt.Sprintf("[%s] %s", e.Code, e.Message)
}

func (e *DomainError) Unwrap() error { return e.Err }

// Standard error codes shared across all modules
const (
    ErrNotFound       ErrorCode = "ERR_NOT_FOUND"
    ErrUnauthorized   ErrorCode = "ERR_UNAUTHORIZED"
    ErrForbidden      ErrorCode = "ERR_FORBIDDEN"
    ErrValidation     ErrorCode = "ERR_VALIDATION"
    ErrConflict       ErrorCode = "ERR_CONFLICT"
    ErrInternal       ErrorCode = "ERR_INTERNAL"
    ErrRateLimited    ErrorCode = "ERR_RATE_LIMITED"
    ErrServiceUnavail ErrorCode = "ERR_SERVICE_UNAVAILABLE"
)
```

### 34.3 Error Code to HTTP Status Mapping

```go
// internal/shared/errors/http_mapper.go
package errors

import "net/http"

var codeToHTTPStatus = map[ErrorCode]int{
    ErrNotFound:       http.StatusNotFound,
    ErrUnauthorized:   http.StatusUnauthorized,
    ErrForbidden:      http.StatusForbidden,
    ErrValidation:     http.StatusUnprocessableEntity,
    ErrConflict:       http.StatusConflict,
    ErrInternal:       http.StatusInternalServerError,
    ErrRateLimited:    http.StatusTooManyRequests,
    ErrServiceUnavail: http.StatusServiceUnavailable,
}

// HTTPStatusFor returns the HTTP status code for a given ErrorCode.
// Returns 500 for any unknown code, to fail safely.
func HTTPStatusFor(code ErrorCode) int {
    if status, ok := codeToHTTPStatus[code]; ok {
        return status
    }
    return http.StatusInternalServerError
}
```

### 34.4 Error Handling Flow

```mermaid
flowchart TD
    A[Handler calls Service] --> B{Service returns error?}
    B -- No --> C[Map result to DTO, write 2xx response]
    B -- Yes --> D{Is it a DomainError?}
    D -- Yes --> E[Look up HTTP status via HTTPStatusFor]
    E --> F[Write error response envelope]
    D -- No --> G[Wrap as ErrInternal DomainError]
    G --> H[Log full error with stack trace at Error level]
    H --> F
    F --> I[Return response to client]
```

### 34.5 Infrastructure Error Wrapping

Infrastructure errors (database errors, Redis errors, HTTP client errors) must never surface raw to the interface layer. Repository implementations wrap infrastructure errors with domain context:

```go
func (r *PostgresBookRepository) FindByID(ctx context.Context, id string) (*domain.Book, error) {
    // ...
    if err != nil {
        if isNotFound(err) {
            return nil, &sharedErrors.DomainError{
                Code:    sharedErrors.ErrNotFound,
                Message: "Book not found.",
                Err:     err,
            }
        }
        return nil, &sharedErrors.DomainError{
            Code:    sharedErrors.ErrInternal,
            Message: "Failed to retrieve book.",
            Err:     err,
        }
    }
    // ...
}
```

---

## 35. Response Standards

### 35.1 Response Envelope

All API responses use a consistent JSON envelope. This structure is defined in `shared/response/response.go` and is the only shape any handler may write.

**Success response:**

```json
{
  "status": "success",
  "data": { /* resource or null for 204 */ },
  "meta": {
    "request_id": "018f2c4a-7b3e-7000-8a1e-3f2d9c8b1a44",
    "timestamp": 1751299200
  }
}
```

**Error response:**

```json
{
  "status": "error",
  "error": {
    "code": "ERR_NOT_FOUND",
    "message": "The requested book was not found.",
    "details": {}
  },
  "meta": {
    "request_id": "018f2c4a-7b3e-7000-8a1e-3f2d9c8b1a44",
    "timestamp": 1751299200
  }
}
```

### 35.2 HTTP Status Code Conventions

| HTTP Status | When Used |
|---|---|
| 200 OK | Successful GET, PUT, PATCH |
| 201 Created | Successful POST that creates a resource |
| 204 No Content | Successful DELETE or logout |
| 400 Bad Request | Syntactically malformed request body |
| 401 Unauthorized | Missing or invalid authentication token |
| 403 Forbidden | Authenticated but lacking required permission |
| 404 Not Found | Resource does not exist or is soft-deleted |
| 409 Conflict | Unique constraint violation or optimistic lock mismatch |
| 422 Unprocessable Entity | Semantically invalid input (validation failure) |
| 429 Too Many Requests | Rate limit exceeded |
| 500 Internal Server Error | Unexpected infrastructure failure |
| 503 Service Unavailable | A critical dependency (database, Redis) is unreachable |

### 35.3 Null vs. Absent Fields

Response DTOs never include fields whose values are unknown or not applicable for a given context. Absent optional fields are omitted using `json:",omitempty"`. A field present in the response with a `null` value indicates the field is known and explicitly null — it is not ambiguous.

---

## 36. Event-Driven Architecture

Cross-module side effects in NIBLAN are modeled as events, not direct synchronous calls. This section defines the architecture of that event system.

### 36.1 Event Flow Overview

```mermaid
flowchart TD
    subgraph Module A ["Content Module (author)"]
        SVC_A[Application Service]
        REPO_A[Repository]
        OUTBOX_W[OutboxPublisher]
    end
    subgraph DB ["PostgreSQL"]
        BIZ_TABLE[books.reading_progress]
        OUTBOX[shared.outbox_events]
    end
    subgraph Relay ["Outbox Relay Worker"]
        RELAY[Relay Process\nSELECT FOR UPDATE SKIP LOCKED]
        BROKER[(Redis Streams)]
    end
    subgraph Module B ["Forest Module (consumer)"]
        CONSUMER[Consumer Group Worker]
        SVC_B[Application Service]
        REPO_B[Repository]
    end

    SVC_A --> REPO_A
    SVC_A --> OUTBOX_W
    REPO_A --> BIZ_TABLE
    OUTBOX_W --> OUTBOX
    Note1["Single transaction:\nbusiness write + outbox insert"] -.-> BIZ_TABLE
    Note1 -.-> OUTBOX

    RELAY --> OUTBOX
    RELAY --> BROKER
    BROKER --> CONSUMER
    CONSUMER --> SVC_B
    SVC_B --> REPO_B
```

### 36.2 Event Guarantees

| Guarantee | Mechanism | Notes |
|---|---|---|
| At-least-once delivery | Outbox relay retries unacknowledged events until confirmed published or exhausted | Per NIBLAN-DBA-SPEC-001 Section 16.3 |
| No duplicate processing | Consumer groups on Redis Streams give each message to exactly one consumer instance | Consumers must be idempotent: re-processing an already-applied event must produce the same result as processing it once |
| Event ordering per aggregate | Events from the same aggregate are published in insertion order from the Outbox | The Outbox table is insert-ordered; SKIP LOCKED relay preserves order per aggregate_id when sorted by available_at |
| Dead Letter Queue | Events that fail beyond their retry limit (configurable per event type) are moved to the DLQ stream for manual inspection | Per NIBLAN-SAD-001 Section 42 |

---

## 37. Event Bus

### 37.1 Event Bus Architecture

NIBLAN's internal event bus is Redis Streams. Each event type maps to a named stream. The Outbox relay process is the sole publisher to Redis Streams — no application service publishes directly to a stream. This keeps the event-delivery mechanism behind the `EventPublisher` interface and allows the relay infrastructure to be changed without modifying module code.

### 37.2 Stream Naming Convention

Stream names follow the pattern `niblan:<module>:<event_type>`, e.g.:
- `niblan:content:content.chapter_read`
- `niblan:knowledge forest:knowledge_forest.milestone_reached`
- `niblan:payments:subscription.activated`

### 37.3 Consumer Group Convention

Each consuming module declares one consumer group per stream it subscribes to. Consumer group names follow the pattern `<consuming_module>-group`, e.g., `forest-group` subscribing to `niblan:content:content.chapter_read`.

---

## 38. Domain Events

Domain Events describe something that happened within a module's own bounded context. They are raised by Aggregate Roots and published via the Outbox within the same transaction as the state change.

### 38.1 Domain Event Type

```go
// internal/shared/events/event.go
package events

import "time"

// DomainEvent is raised by an Aggregate Root when a significant state change occurs.
type DomainEvent struct {
    ID            string    `json:"id"`             // UUIDv7
    AggregateType string    `json:"aggregate_type"` // e.g., "book", "account"
    AggregateID   string    `json:"aggregate_id"`   // UUIDv7 of the root entity
    EventType     string    `json:"event_type"`     // e.g., "content.chapter_read", "content.book_published"
    Payload       []byte    `json:"payload"`        // JSON-encoded payload
    OccurredAt    time.Time `json:"occurred_at"`
}

// EventPublisher is the interface used by Application Services to publish domain events.
// The OutboxPublisher implementation writes to shared.outbox_events.
type EventPublisher interface {
    Publish(ctx context.Context, event DomainEvent) error
}
```

### 38.2 Event Catalog (Initial Set)

The following events are defined in the initial system scope. This list is authoritative for the backend and constrains Module Specifications (Tier 6). New events require a PR that updates this catalog.

| Event Type | Publisher Module | Primary Consumers | Payload Shape | Guarantee |
|---|---|---|---|---|
| `user.registered` | `auth` | `notifications`, `users` | `{account_id, email, registered_at}` | At-least-once |
| `user.email_verified` | `auth` | `notifications` | `{account_id, email_verified_at}` | At-least-once |
| `content.chapter_read` | `books` | `forest`, `search` | `{account_id, book_id, chapter_index, duration_seconds}` | At-least-once |
| `content.book_published` | `books` | `search`, `notifications` | `{book_id, title, author_account_id, language_id}` | At-least-once |
| `content.book_updated` | `books` | `search` | `{book_id}` | At-least-once |
| `article.published` | `articles` | `search`, `notifications` | `{article_id, title, author_account_id}` | At-least-once |
| `podcast.episode.published` | `podcasts` | `search`, `notifications` | `{episode_id, show_id}` | At-least-once |
| `knowledge_forest.milestone_reached` | `forest` | `notifications` | `{account_id, node_id, knowledge_score_delta, new_total_knowledge_score, evidence_source_type}` | At-least-once |
| `achievement.unlocked` | `forest` | `notifications` | `{account_id, achievement_id}` | At-least-once |
| `competition.tournament_completed` | `tournaments` | `forest`, `notifications` | `{tournament_id, winner_account_id}` | At-least-once |
| `subscription.activated` | `payments` | `auth`, `notifications` | `{account_id, plan_id, expires_at}` | Exactly-once (idempotency key on webhook) |
| `subscription.cancelled` | `payments` | `auth`, `notifications` | `{account_id, subscription_id, cancelled_at}` | Exactly-once |
| `account.suspended` | `auth` (admin action) | All modules (session revocation) | `{account_id, suspended_at}` | At-least-once |

> *Assumption: Payload shapes above are derived from the minimum fields needed to satisfy downstream module requirements, as inferable from the database schema (NIBLAN-DBA-SPEC-001). Exact payload JSON schemas are deferred to Module Specifications (Tier 6), which must cross-reference this catalog and must not contradict the `aggregate_type`, `event_type`, or payload field names listed here.*

---

## 39. Integration Events

Integration Events are distinguished from Domain Events in that they originate from or are consumed by systems external to the Go modular monolith (the Python FastAPI AI service, the future Notifications delivery service for FCM/SendGrid, webhook callbacks from the payment provider).

### 39.1 Inbound Integration Events

| Source | Event | Handling |
|---|---|---|
| Payment provider webhook | `payment_intent.succeeded`, `subscription.updated`, etc. | Received by the `payments` module's webhook handler; idempotency checked via `payments.transactions` unique constraint; translated to internal `subscription.activated` or similar Outbox event |
| Object Storage upload-complete webhook | File uploaded event | Received by a dedicated handler; inserts an `index_job` row into `search.index_jobs` and triggers background book-parsing |
| Python AI service | AI response completion | HTTP response to the Go service's outbound call — not an event; the Go service's AI module handler awaits the synchronous (or streaming) response |

### 39.2 Outbound Integration Events

| Destination | Mechanism | Notes |
|---|---|---|
| Python AI service | Synchronous HTTP (internal Kubernetes network) | Go AI module sends a request; Python AI service responds with completion or streams via SSE |
| FCM (Firebase push notifications) | Notifications worker outbound HTTP | Invoked by the Notifications module background worker, not directly from API handlers |
| SendGrid / SMTP | Notifications worker outbound HTTP | Same as above |

---

## 40. Background Workers

Background workers process asynchronous tasks that cannot be handled synchronously in an API request. They run in the `cmd/worker` binary, sharing all `internal/` packages with the API server but wired with a different set of active components (no HTTP listener; goroutine pools instead).

### 40.1 Worker Architecture

```mermaid
flowchart TD
    subgraph Worker["cmd/worker/main.go"]
        WM[Worker Manager\nsupervises all worker pools]
        OBR[Outbox Relay Worker\n— poll shared.outbox_events\n— publish to Redis Streams]
        KSW[Forest/Knowledge Score Worker\n— consume niblan:content:content.chapter_read\n— award Knowledge Score via forest service]
        NOTW[Notifications Worker\n— consume notification events\n— deliver via FCM/SendGrid/WebSocket]
        SRCW[Search Index Worker\n— consume search.index_jobs\n— push to OpenSearch]
        BKPW[Book Parser Worker\n— consume upload-complete events\n— parse EPUB/PDF, write chapters]
        GDPRW[GDPR Erasure Worker\n— consume account deletion events\n— execute erasure cascades]
        SCH[Scheduler\n— cron-driven tasks]
    end

    WM --> OBR
    WM --> KSW
    WM --> NOTW
    WM --> SRCW
    WM --> BKPW
    WM --> GDPRW
    WM --> SCH
```

### 40.2 Worker Lifecycle

Every worker pool implements a `Start(ctx context.Context) error` and `Stop() error` interface. The Worker Manager starts all registered workers on process start and calls `Stop()` on each in reverse order during graceful shutdown (SIGTERM received). Workers have a configurable drain timeout (default: 30 seconds) during which in-flight tasks are allowed to complete.

### 40.3 Background Worker Flow

```mermaid
sequenceDiagram
    participant WM as Worker Manager
    participant W as Worker Pool
    participant Q as Redis Streams
    participant SVC as Application Service
    participant DB as PostgreSQL

    WM->>W: Start(ctx)
    loop Until ctx cancelled
        W->>Q: XREADGROUP consumer-group consumer-id BLOCK 1000ms STREAMS niblan:...
        Q-->>W: Message batch
        W->>W: Spawn goroutine per message (bounded pool)
        W->>SVC: Process message via service call
        SVC->>DB: Write result
        W->>Q: XACK (acknowledge message)
    end
    WM->>W: Stop() (on SIGTERM)
    W->>W: Drain in-flight goroutines (max 30s)
```

### 40.4 Error Handling in Workers

Workers retry transient failures (database unavailable, Redis unavailable) with exponential backoff. Permanent failures (domain validation failure, resource not found) are not retried — the message is acknowledged and the failure is logged and emitted as a metric. Messages that exceed the configured `max_retry_attempts` are moved to the Dead Letter Queue stream (`niblan:dlq:<event_type>`).

---

## 41. Scheduler

The Scheduler runs cron-triggered jobs that do not process event queues but instead initiate periodic batch operations.

### 41.1 Distributed Lock Safety

Because the `cmd/worker` binary may run as multiple instances in Kubernetes, scheduled jobs must not execute concurrently across instances. NIBLAN uses `redsync` (Redis distributed mutex, per NIBLAN-SAD-001 Section 43) to acquire an exclusive lock before executing any scheduled job. A job that cannot acquire the lock within its configured timeout skips execution and logs a warning.

### 41.2 Scheduler Flow

```mermaid
flowchart TD
    A[Scheduler tick — cron expression matches] --> B[Acquire Redis distributed lock via redsync]
    B --> C{Lock acquired?}
    C -- No (another pod holds it) --> D[Log SKIP, metrics.increment job_skipped_total]
    C -- Yes --> E[Execute scheduled job]
    E --> F{Job succeeded?}
    F -- Yes --> G[Release lock, metrics.increment job_success_total]
    F -- No --> H[Log ERROR, metrics.increment job_failure_total, release lock]
```

### 41.3 Scheduled Job Catalog

| Job | Schedule (UTC) | Description | Owning Module |
|---|---|---|---|
| `leaderboard_snapshot` | Daily at 00:05 | Snapshot daily/weekly/monthly leaderboard positions for historical records | `forest` |
| `tournament_reset` | Daily at 00:10 | Transition completed tournaments, emit winner events | `tournaments` |
| `session_cleanup` | Daily at 03:00 | Hard-delete `auth.sessions` rows older than 90 days (NIBLAN-DBA-SPEC-001 §61) | `auth` |
| `outbox_dlq_review` | Daily at 06:00 | Alert if DLQ depth exceeds threshold; emit metrics | `shared` |
| `gdpr_purge` | Daily at 02:00 | Hard-delete rows whose soft-delete + 30-day grace window has elapsed (NIBLAN-DBA-SPEC-001 §62.2) | `admin` |
| `search_index_backfill` | Weekly Sunday at 04:00 | Full re-index of all published content into OpenSearch (recovery job) | `search` |
| `trending_books_refresh` | Hourly | Refresh `books.mv_trending_books` materialized view (NIBLAN-DBA-SPEC-001 §50.3) | `books` |

---

## 42. WebSocket Architecture

WebSocket connections are used exclusively for real-time features: Reading Room live chat and presence, and live push notifications for authenticated accounts. All other API communication uses REST.

### 42.1 WebSocket Connection Lifecycle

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

    Client->>WS: WebSocket message frame (chat message)
    WS->>DB: INSERT INTO reading_rooms.messages
    WS->>Redis: PUBLISH niblan:room:{room_id} message_json
    Redis-->>Hub: Broadcast to all subscribed pods
    Hub-->>Client: WebSocket message frame (all subscribers on this pod)
```

### 42.2 Horizontal Scaling

Because multiple backend pods may each hold WebSocket connections, inter-pod message fan-out uses Redis Pub/Sub. When Pod 1 receives a message from Client A, it publishes to the Redis channel for that room. All pods subscribed to that channel (including Pod 1 itself) receive the message and forward it to their locally-connected clients.

Per NIBLAN-SAD-001 Section 36, each backend pod caps WebSocket connections at 50,000 active sockets, governed by memory thresholds and OS `ulimit` settings.

### 42.3 WebSocket Message Frame Schema

WebSocket messages are JSON-framed:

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

Message `type` values for Reading Rooms: `chat_message`, `member_joined`, `member_left`, `presence_update`, `room_ended`.
Message `type` values for notifications: `notification`.

[PLACEHOLDER: confirm complete WebSocket message type catalog in the Reading Rooms Module Specification and the Notifications Module Specification.]

### 42.4 WebSocket Communication Diagram

```mermaid
flowchart TD
    CA[Client A — Pod 1] -->|Connected| P1[Backend Pod 1]
    CB[Client B — Pod 2] -->|Connected| P2[Backend Pod 2]
    CC[Client C — Pod 1] -->|Connected| P1
    P1 -->|PUBLISH| RC[(Redis Pub/Sub\nniblan:room:room_id)]
    P2 -->|SUBSCRIBE| RC
    RC -.->|Message| P2
    P2 -.->|Forward frame| CB
    P1 -.->|Forward frame| CC
```

---

## 43. Configuration Management

### 43.1 Configuration Philosophy

All configuration is injected from the environment — no configuration file is checked into source control that contains environment-specific values. A single `Config` struct in `internal/config/config.go` is the canonical representation of all configuration. The loader validates all required fields at startup; a missing required variable causes the process to exit with a clear error message before serving any traffic (Engineering Principle E8, Section 9).

### 43.2 Config Struct

```go
// internal/config/config.go
package config

// Config holds all runtime configuration for the NIBLAN backend.
// All fields are loaded from environment variables (Section 44).
// Sensitive fields are tagged sensitive:"true" and are redacted from logs (Section 45.3).
type Config struct {
    App      AppConfig
    Database DatabaseConfig
    Redis    RedisConfig
    Auth     AuthConfig
    Storage  StorageConfig
    Tracing  TracingConfig
    Metrics  MetricsConfig
}

type AppConfig struct {
    Env          string // "local" | "development" | "staging" | "production"
    Port         int    // Default: 8080
    WorkerCount  int    // Background worker pool size
}

type DatabaseConfig struct {
    PrimaryURL  string `sensitive:"true"` // Primary read/write connection
    ReplicaURL  string `sensitive:"true"` // Read-only replica connection
    MaxConns    int
    MinConns    int
}

type RedisConfig struct {
    URL         string `sensitive:"true"`
    MaxRetries  int
}

type AuthConfig struct {
    JWTPrivateKey  string `sensitive:"true"` // RS256 private key PEM
    JWTPublicKey   string `sensitive:"true"` // RS256 public key PEM
    AccessTokenTTL int    // Seconds; default 900 (15 minutes)
    RefreshTokenTTL int   // Seconds; default 2592000 (30 days)
}

type StorageConfig struct {
    Endpoint       string
    Bucket         string
    AccessKey      string `sensitive:"true"`
    SecretKey      string `sensitive:"true"`
    PresignTTL     int    // Seconds; default 3600
}

type TracingConfig struct {
    Enabled     bool
    Endpoint    string // OTLP endpoint URL
    ServiceName string // "niblan-backend" | "niblan-worker"
}

type MetricsConfig struct {
    Enabled bool
    Port    int // Default: 9090
}
```

### 43.3 Configuration Loading Flow

```mermaid
flowchart TD
    A[Process starts] --> B[internal/config/loader.go: LoadConfig]
    B --> C[Read environment variables]
    C --> D[Validate all required fields present]
    D --> E{Validation OK?}
    E -- No --> F[Log CONFIG_ERROR: missing required variable DATABASE_PRIMARY_URL]
    F --> G[os.Exit(1)]
    E -- Yes --> H[Return Config struct]
    H --> I[Bootstrap proceeds with Config]
```

---

## 44. Environment Configuration

Per NIBLAN-SAD-001 Section 62, NIBLAN operates in four environments.

| Environment | Purpose | Database Content | `APP_ENV` Value |
|---|---|---|---|
| `local` | Individual developer testing | Seeded mock datasets | `local` |
| `development` | CI pipeline merge verification | Anonymized mock data | `development` |
| `staging` | Pre-production QA | Cloned production data (anonymized) | `staging` |
| `production` | Live user traffic | Production database | `production` |

### 44.1 Environment Variable Catalog

| Variable | Required | Sensitive | Notes |
|---|---|---|---|
| `APP_ENV` | Yes | No | One of `local`, `development`, `staging`, `production` |
| `APP_PORT` | No | No | Default: 8080 |
| `DATABASE_PRIMARY_URL` | Yes | Yes | pgx connection string for primary |
| `DATABASE_REPLICA_URL` | No | Yes | pgx connection string for read replica; falls back to primary if absent (local/dev) |
| `DATABASE_MAX_CONNS` | No | No | Default: 20 |
| `REDIS_URL` | Yes | Yes | Redis connection URL |
| `JWT_PRIVATE_KEY` | Yes | Yes | RS256 private key PEM (base64-encoded) |
| `JWT_PUBLIC_KEY` | Yes | Yes | RS256 public key PEM (base64-encoded) |
| `STORAGE_ENDPOINT` | Yes | No | S3-compatible endpoint URL |
| `STORAGE_BUCKET` | Yes | No | Primary object storage bucket name |
| `STORAGE_ACCESS_KEY` | Yes | Yes | Object storage access key |
| `STORAGE_SECRET_KEY` | Yes | Yes | Object storage secret key |
| `OTEL_ENDPOINT` | No | No | OpenTelemetry collector endpoint; tracing disabled if absent |
| `METRICS_PORT` | No | No | Prometheus metrics port; default 9090 |

Secrets are never stored in application config files or committed to source control. They are injected at runtime from the secrets manager per NIBLAN-DBA-SPEC-001 Section 68.2.

---

## 45. Logging

### 45.1 Logging Philosophy

All structured logging uses `zerolog` (NIBLAN-SAD-001 Section 45). Logs are written to `stdout` in JSON format and collected by OpenTelemetry agents. No application writes directly to files or syslog.

### 45.2 Log Knowledge Milestones

| Level | When Used |
|---|---|
| `Trace` | Granular per-statement debugging; disabled in all environments except local debugging sessions |
| `Debug` | Service entry/exit with method and aggregate ID; enabled in local and development environments only |
| `Info` | Significant lifecycle events: server started, worker pool started, configuration loaded, request completed |
| `Warn` | Expected but notable conditions: cache miss on a critical path, DLQ message encountered, retry attempt |
| `Error` | Unexpected failures: infrastructure errors, unhandled panics, job failures. Always includes the error message and stack trace |
| `Fatal` | Configuration errors at startup that prevent the process from starting; calls `os.Exit(1)` |

### 45.3 Log Field Conventions

Every log entry includes:

| Field | Type | Description |
|---|---|---|
| `level` | string | Log level |
| `time` | string | ISO 8601 UTC timestamp |
| `correlation_id` | string | Request-scoped UUIDv7 correlation ID, propagated from `X-Request-ID` header |
| `module` | string | Owning module name (e.g., `auth`, `books`) |
| `message` | string | Human-readable description |
| `duration_ms` | float | Duration in milliseconds (for request/operation timing) |

PII and secrets must never appear in log entries. Fields tagged `sensitive:"true"` in the Config struct are redacted at the logger level by `shared/logger/redaction.go`. Query parameters that may contain PII (e.g., email in a search query) are logged with field names only, not values.

Per NIBLAN-DBA-SPEC-001 Section 67, application-level structured logs reference rows by `id` (UUID) only, never by raw PII value.

### 45.4 Log Example

```json
{
  "level": "info",
  "time": "2026-06-30T14:56:00Z",
  "correlation_id": "018f2c4a-7b3e-7000-8a1e-3f2d9c8b1a44",
  "module": "books",
  "message": "Book published successfully",
  "book_id": "018f2c4b-1122-7000-9a2e-4f3d9c8b1a55",
  "account_id": "018f2c4a-7b3e-7000-8a1e-3f2d9c8b1a44",
  "duration_ms": 14.2
}
```

---

## 46. Distributed Tracing

### 46.1 Tracing Architecture

NIBLAN uses OpenTelemetry (OTel) for distributed tracing (NIBLAN-SAD-001 Section 47). All Go service requests are instrumented with OTel spans. Spans propagate via W3C `traceparent` / `tracestate` headers across HTTP hops (backend → AI Python service).

### 46.2 Instrumented Boundaries

| Boundary | Instrumented By | Span Type |
|---|---|---|
| Inbound HTTP request | OTel HTTP server middleware (applied in `shared/middleware`) | Server span |
| Outbound HTTP call (to AI service) | OTel HTTP client instrumentation in the AI module's HTTP client wrapper | Client span |
| Database query | OTel pgx instrumentation | Internal span with `db.statement` (parameterized, no values) |
| Redis operation | OTel Redis client instrumentation | Internal span |
| Background worker task | Manual span created at task start, closed on task completion | Consumer span |

### 46.3 Tracing Pipeline

```mermaid
flowchart TD
    Client[Client App] -->|W3C traceparent header| Ingress[NGINX Ingress]
    Ingress --> GoBackend[Go Backend\nOTel SDK]
    GoBackend --> PythonAI[Python AI Service\nOTel SDK]
    GoBackend --> Postgres[(PostgreSQL\nOTel pgx span)]
    GoBackend --> Redis[(Redis\nOTel span)]
    GoBackend --> Collector[OpenTelemetry Collector]
    PythonAI --> Collector
    Collector --> Tracing[(Tracing Backend\n[PLACEHOLDER: Jaeger, Tempo, or cloud-managed — not yet ADR'd])]
```

---

## 47. Metrics

### 47.1 Metrics Architecture

Metrics are emitted via the Prometheus Go client. The `/metrics` endpoint is served on a separate port (default: 9090) to prevent it from being publicly routable through the API ingress.

### 47.2 Standard Metrics

All of these metrics are registered in `shared/metrics/prometheus.go` and are available across all modules.

| Metric Name | Type | Labels | Description | Alert Condition |
|---|---|---|---|---|
| `http_requests_total` | Counter | `method`, `path`, `status_code` | Total HTTP requests served | N/A |
| `http_request_duration_seconds` | Histogram | `method`, `path` | Request latency distribution | p99 > 500ms sustained over 2 minutes |
| `http_requests_in_flight` | Gauge | — | Currently active request goroutines | N/A |
| `database_query_duration_seconds` | Histogram | `module`, `operation` | DB query latency | p99 > 2× Section 52 target for that operation |
| `database_pool_connections_active` | Gauge | — | Active connections in pgxpool | > 90% of max_conns |
| `redis_operation_duration_seconds` | Histogram | `operation` | Redis command latency | p99 > 20ms |
| `outbox_relay_pending_events` | Gauge | — | Count of unprocessed Outbox rows | > 1000 pending rows older than 5 minutes |
| `background_job_duration_seconds` | Histogram | `job_type` | Worker task processing duration | — |
| `background_job_total` | Counter | `job_type`, `status` (`success`/`failure`/`skipped`) | Worker task outcomes | Failure rate > 5% sustained |
| `websocket_connections_active` | Gauge | — | Currently active WebSocket connections | N/A |
| `go_memstats_alloc_bytes` | Gauge | — | Go heap allocation | > 1.8GB per instance |

---

## 48. Health Checks

### 48.1 Health Endpoint Design

Two health endpoints are served by `shared/health/handler.go`:

| Endpoint | Purpose | Kubernetes Probe |
|---|---|---|
| `GET /health/live` | Confirms the process is running and not deadlocked | Liveness probe |
| `GET /health/ready` | Confirms the process can serve traffic (all critical dependencies reachable) | Readiness probe |

### 48.2 Liveness Check

The liveness check returns `HTTP 200 OK` immediately, confirming the process has not deadlocked. It performs no external calls. A failing liveness check would require Kubernetes to restart the pod.

### 48.3 Readiness Check

The readiness check verifies:

1. PostgreSQL is reachable and responding to a `SELECT 1` ping with latency < 500ms.
2. Redis is reachable and responding to a `PING` with latency < 100ms.
3. The process has completed startup initialization (DI wiring and migrations, if applicable).

A failing readiness check causes Kubernetes to remove the pod from the load-balancer rotation without restarting it, allowing in-flight requests to complete while preventing new traffic from routing to an unhealthy instance.

```json
// GET /health/ready — healthy response
{
  "status": "healthy",
  "checks": {
    "postgres": { "status": "ok", "latency_ms": 2.1 },
    "redis":    { "status": "ok", "latency_ms": 0.8 }
  },
  "timestamp": 1751299200
}
```

---

## 49. Caching

### 49.1 Caching Philosophy

Redis is the NIBLAN caching layer. It is an ephemeral, rebuildable layer — no data that cannot be reconstructed from PostgreSQL is allowed to live only in Redis (NIBLAN-DBA-SPEC-001 Section 5, Principle P1).

### 49.2 Cache Patterns

NIBLAN uses the following cache patterns, each applied in the layer and context described:

| Pattern | Application | TTL Strategy | Invalidation |
|---|---|---|---|
| Cache-aside (read-through) | Book/article metadata by ID, feature flag values, entitlement checks | 5–15 min | Outbox event invalidates on mutation |
| Write-through buffer | `books.reading_progress`, `podcasts.play_progress` — position updates written to Redis first, flushed to Postgres every 30s or on session end | N/A (persistent in Redis until flushed) | Flush and invalidate on session close |
| Hot counter / ZSET | Real-time leaderboard rank, live room member count | Authoritative in Redis between scheduled recomputations | Replaced on scheduled recomputation |
| Session / entitlement boolean | "Is this account subscribed?" — refreshed on `subscription.*` events | 60s hard TTL, event-invalidated sooner | `subscription.activated` / `subscription.cancelled` events |
| Rate limiting | Login attempt counters, API rate limits | Sliding window (seconds to minutes) | Auto-expires |
| Pub/Sub | Reading Room chat fan-out, presence broadcasts | N/A (ephemeral) | N/A |

### 49.3 Cache Key Conventions

All Redis keys follow the pattern `niblan:<module>:<entity>:<identifier>`, e.g.:

| Key Pattern | Example | Cached Data |
|---|---|---|
| `niblan:books:book:{id}` | `niblan:books:book:018f2c4b-...` | Book metadata JSON |
| `niblan:auth:session:{account_id}:{token_hash}` | — | Session ID |
| `niblan:entitlement:{account_id}` | — | Subscription active boolean + plan features |
| `niblan:ratelimit:login:{ip}` | — | Login attempt count |
| `niblan:room:presence:{room_id}` | — | Active member set (Redis HSET) |
| `niblan:leaderboard:global:weekly` | — | Redis sorted set (ZSET) |

### 49.4 Cache Invalidation Flow

```mermaid
flowchart TD
    A[Write committed to PostgreSQL] --> B[OutboxPublisher inserts event into shared.outbox_events]
    B --> C[Outbox Relay publishes event to Redis Stream]
    C --> D[Cache Invalidation Worker consumes event]
    D --> E[DEL niblan:module:entity:id from Redis]
    E --> F[Next read misses cache and re-populates from PostgreSQL]
```

---

## 50. Transaction Management

### 50.1 Transaction Boundary Rule

Transaction scope is defined in the Application Layer. Each transaction wraps exactly one business invariant. Multi-module outcomes are composed via the Outbox Pattern — the business state change and the Outbox event insertion share one transaction; the downstream module's processing occurs in a separate transaction (NIBLAN-DBA-SPEC-001 Section 52.1).

### 50.2 TransactionManager Interface

```go
// internal/shared/database/transaction.go
package database

import "context"

// TransactionManager provides the ability to execute a function within a database transaction.
// Application Services call WithTx to demarcate transaction boundaries.
type TransactionManager interface {
    WithTx(ctx context.Context, fn func(ctx context.Context) error) error
}
```

The concrete implementation acquires a connection from the `pgxpool`, calls `BEGIN`, executes `fn`, and calls `COMMIT` on success or `ROLLBACK` on error. The transaction-wrapped connection is stored in the context and is available to repositories that read from context within the transaction scope.

### 50.3 Isolation Knowledge Milestones

Per NIBLAN-DBA-SPEC-001 Section 53:

| Use Case | Isolation Level |
|---|---|
| Default for all application transactions | `READ COMMITTED` |
| Knowledge Score ledger writes, subscription state transitions, tournament result finalization | `REPEATABLE READ` |
| Financial reconciliation batch jobs | `REPEATABLE READ` |

The `TransactionManager.WithTx` method accepts an optional isolation level parameter. Callers that require `REPEATABLE READ` must explicitly pass this; the default is `READ COMMITTED`.

### 50.4 Transaction Flow Diagram

```mermaid
sequenceDiagram
    participant SVC as Application Service
    participant TXM as TransactionManager
    participant PG as PostgreSQL
    participant OUTBOX as shared.outbox_events

    SVC->>TXM: WithTx(ctx, REPEATABLE_READ, func)
    TXM->>PG: BEGIN ISOLATION LEVEL REPEATABLE READ
    TXM-->>SVC: ctx with tx connection
    SVC->>PG: Application writes (via repositories)
    SVC->>OUTBOX: INSERT outbox event (same connection)
    SVC-->>TXM: func returns nil
    TXM->>PG: COMMIT
    TXM-->>SVC: nil (success)
```

---

## 51. Concurrency

### 51.1 Concurrency Philosophy

Goroutines are cheap but not free. NIBLAN's backend treats every goroutine as a resource that must have an explicit owner, an explicit lifecycle, and an explicit shutdown path. A bare `go func() { ... }()` with no context propagation, no panic recovery, and no completion tracking is a code-review blocker (Backend Philosophy, Section 8, Position 5).

### 51.2 Concurrency Patterns

| Pattern | Where Used | Mechanism |
|---|---|---|
| Request-scoped goroutines | Fan-out reads within a single HTTP request (e.g., loading a book plus its author profile in parallel) | `errgroup.Group` bound to the request `context.Context`; cancels all goroutines if one fails or the client disconnects |
| Bounded worker pools | Background job processing (Section 40) | Fixed-size goroutine pool per worker type, sized via `AppConfig.WorkerCount`; tasks pulled from a channel or Redis Streams consumer loop |
| Distributed mutual exclusion | Scheduled jobs that must run on exactly one pod (Section 41) | `redsync` distributed lock |
| Row-level mutual exclusion | High-contention critical sections (promo code redemption, tournament bracket assignment) | `SELECT ... FOR UPDATE` (NIBLAN-DBA-SPEC-001 Section 57) |
| Optimistic concurrency | Multi-device editing of the same entity (book metadata, article drafts) | `lock_version` column compare-and-swap (NIBLAN-DBA-SPEC-001 Section 56) |

### 51.3 Concurrency Control Decision Tree

This diagram is inherited directly from NIBLAN-DBA-SPEC-001 Section 54 and governs which concurrency mechanism a Go service selects for a given write path.

```mermaid
flowchart TD
    A[Concurrent write to same row/aggregate?] --> B{Conflict frequency?}
    B -- Rare, last-author-wins acceptable --> C[No special handling — standard UPDATE]
    B -- Rare, but silent overwrite unacceptable --> D[Optimistic locking: lock_version column]
    B -- Frequent, short critical section --> E[Pessimistic locking: SELECT FOR UPDATE]
    B -- Frequent, needs serialized ledger semantics --> F[Append-only ledger pattern, e.g. knowledge_forest.ledger]
```

### 51.4 Panic Recovery

Every goroutine spawned outside the main request-handling goroutine (worker pool tasks, scheduled jobs) is wrapped in a `recover()` guard that logs the panic with a full stack trace and converts it to a tracked failure metric, rather than crashing the process. HTTP handlers are wrapped by a top-level recovery middleware that converts a panic into a 500 response with a logged stack trace.

---

## 52. Performance

### 52.1 Performance Targets

Performance targets are inherited from NIBLAN-SAD-001 Section 51 and NIBLAN-DBA-SPEC-001 Section 63. The backend is responsible for meeting the API-level targets; database-level targets are the joint responsibility of backend query design and the database tier.

| Operation | P50 Target | P99 Target | Source |
|---|---|---|---|
| API read paths (general) | < 50ms | < 200ms | NIBLAN-SAD-001 §51 |
| API write paths (general) | < 100ms | < 300ms | NIBLAN-SAD-001 §51 |
| Account lookup (auth middleware) | < 2ms | < 15ms | NIBLAN-DBA-SPEC-001 §63 |
| Reading progress upsert | < 5ms | < 25ms | NIBLAN-DBA-SPEC-001 §63 |
| Book/article point lookup | < 5ms | < 30ms | NIBLAN-DBA-SPEC-001 §63 |
| AI conversation message append | < 10ms | < 50ms | NIBLAN-DBA-SPEC-001 §63 |
| Leaderboard top-100 read (Redis-backed) | < 3ms | < 20ms | NIBLAN-DBA-SPEC-001 §63 |
| Subscription/entitlement check (cached) | < 2ms | < 10ms | NIBLAN-DBA-SPEC-001 §63 |
| Full-text search (OpenSearch) | < 50ms | < 200ms | NIBLAN-DBA-SPEC-001 §63 |
| WebSocket message round-trip (Reading Rooms) | [PLACEHOLDER: not yet measured — target, not an achieved result] | [PLACEHOLDER] | — |

These targets assume the caching and read-replica strategies described in Sections 49 and Section 22.2 are correctly applied. They are not targets for a naive uncached query against the primary database under full production load (consistent with NIBLAN-DBA-SPEC-001 Section 63's qualifying note).

### 52.2 Hot Path Identification

| Hot Path | Risk | Mitigation |
|---|---|---|
| Auth middleware account lookup | Executed on every authenticated request | Entitlement and account-status checks are cached in Redis with event-driven invalidation (Section 49.2) |
| Reading progress upsert | High write frequency from active readers | Write-through buffer pattern (Section 49.2) batches writes to Postgres every 30 seconds |
| Leaderboard reads | Read-heavy, latency-sensitive UI element | Redis sorted sets are authoritative between scheduled recomputations (NIBLAN-SAD-001 §20) |
| Knowledge Score transaction writes | Append-only ledger, very high write volume at scale (projected 2B+ rows, NIBLAN-DBA-SPEC-001 §64.1) | Monthly partitioning from launch (NIBLAN-DBA-SPEC-001 §42), pessimistic locking on the co-committed `knowledge_forest.account_totals` update |

### 52.3 Performance Testing

Load testing uses k6 (named explicitly in NIBLAN-SAD-001 Section 51's Max Concurrent Users measurement strategy). Load tests target the published P50/P99 figures above and are run against staging prior to any release that materially changes a hot-path query or service.

---

## 53. Security

This section addresses the security-relevant content required by the Master Prompt's Security Documentation Rules (Section 29 of the Master Prompt) for every backend concern that touches authentication, authorization, payments, PII, or admin tooling.

### 53.1 Data Classification in Backend Code

Every DTO field and every struct field passed across a module boundary carries an implicit data classification inherited from NIBLAN-DBA-SPEC-001 Section 60. Fields classified `Restricted` or `Confidential` are tagged `sensitive:"true"` in Go structs where they appear outside their owning module's domain layer, triggering the log redaction wrapper (Section 45.3) automatically.

| Classification | Backend Handling Rule |
|---|---|
| Public | No special handling; safe in any DTO, any log |
| Internal | Restricted to authenticated-staff-only endpoints; never in public DTOs |
| Confidential | RLS-protected at the database layer where applicable (NIBLAN-DBA-SPEC-001 §58); `sensitive:"true"` tag in Go structs; never logged |
| Restricted | Application-layer encrypted before reaching SQL (NIBLAN-DBA-SPEC-001 §59.1); `sensitive:"true"` tag mandatory; never appears in any DTO unless explicitly required and masked (e.g., payment method `last4` only) |

### 53.2 Encryption Posture

Encryption follows NIBLAN-DBA-SPEC-001 Section 59 without re-derivation:

- **In transit:** All client-to-API traffic is TLS 1.2+. All service-to-Postgres traffic uses `sslmode=verify-full`. The Go backend never connects with `sslmode=disable`, in any environment, including CI.
- **At rest:** Disk-level encryption is infrastructure-managed. Application-layer field encryption (AES-256-GCM, envelope-encrypted) is applied in the `auth` module's repository layer before any `mfa_secret` or OAuth token value reaches a SQL statement — the encryption/decryption call happens in `infrastructure/repository/`, never in `domain/` (domain logic must not depend on a specific encryption library).

### 53.3 Least Privilege

Each Go service connects to PostgreSQL using a role scoped to its own schema (NIBLAN-DBA-SPEC-001 Section 68.1, Section 16.1). This means the connection string injected via `DATABASE_PRIMARY_URL` differs per module's deployment context if modules are ever split into separate connection pools; in the V1 modular monolith, all modules share a single backend process and a single Postgres role with grants matching the union of all owned schemas, which is itself a deliberate, documented relaxation of pure least-privilege for V1 operational simplicity.

> **Open Question:** Whether the single-process modular monolith should connect with one shared, broadly-scoped role or per-module roles enforced via `SET ROLE` within each request is not yet decided. This has real security implications (a bug in one module's repository could theoretically issue a query against another module's schema if using a single broad role) and is flagged here as a candidate for an ADR.

### 53.4 Threat-Relevant Surfaces

Every new public endpoint, file upload path, or admin capability introduced by a module must be entered into the following Threat Model table, cross-referencing NIBLAN-DBA-SPEC-001 Section 69 for the canonical format.

| Surface | Threat | Mitigation (Backend-Layer) |
|---|---|---|
| `POST /api/v1/auth/login` | Credential stuffing / brute force | Rate limit middleware (Section 30.2), `auth.accounts.failed_login_attempts` lockout |
| `POST /api/v1/storage/upload-url` | Malicious file upload, virus injection | Presigned URL scoped to a single object key; async virus scan post-upload (`shared.files.virus_scan_result`); files remain `quarantined` status until scan clears |
| WebSocket endpoints (Reading Rooms) | Unauthenticated connection, message flooding | JWT validated at upgrade (Section 42.1); per-connection rate limiting on message frames |
| Admin endpoints (`/api/v1/admin/*`) | Privilege escalation, over-broad data exposure | RBAC scope enforcement (Section 32), `admin_readonly` role with no direct table grants (NIBLAN-DBA-SPEC-001 §68.1) |
| Payment webhook endpoint | Webhook forgery/replay | Signature verification at the application layer plus the `payments.transactions` idempotency constraint as a DB-level backstop (NIBLAN-DBA-SPEC-001 §69) |

### 53.5 SQL Injection Protection

All repository code uses `pgx` with `$1`-style parameterized queries exclusively. String-concatenated SQL is a CI lint failure — a static-analysis rule scans for `fmt.Sprintf` flowing into a query string argument (NIBLAN-DBA-SPEC-001 Section 68.3). The only exception is fully static, developer-authored DDL inside `migrations/`, which by construction contains no user input.

### 53.6 Secrets Handling in Code

Database credentials, JWT signing keys, and Object Storage credentials are never hardcoded, never logged, and never present in default values within `internal/config/config.go`. They are injected exclusively via environment variables sourced from the secrets manager at deploy time (Section 44, NIBLAN-DBA-SPEC-001 Section 68.2).

---

## 54. Testing Strategy

### 54.1 Testing Layers

| Layer | Scope | Tooling | Coverage Target |
|---|---|---|---|
| Unit tests | Domain logic, individual service methods with mocked repository interfaces | Go standard `testing` package, table-driven tests (NIBLAN-SAD-001 §55) | >80% on domain and application layers (NIBLAN-SAD-001 §63) |
| Integration tests | Repository implementations against a real ephemeral PostgreSQL instance; Redis cache adapters against a real ephemeral Redis instance | Dockerized test containers in CI | All repository methods exercised at least once |
| Contract tests | API request/response shape stability across versions | [PLACEHOLDER: confirm contract testing tool — not yet ADR'd] | All public endpoints |
| Migration tests | Every migration runs forward and rollback in CI (NIBLAN-DBA-SPEC-001 §45.3, §70) | `golang-migrate` + ephemeral Postgres in CI | 100% of migrations |
| Load tests | Hot-path endpoints against published P50/P99 targets (Section 52) | k6 | All hot paths in Section 52.2 |
| End-to-end tests | Critical user journeys through the full stack | [PLACEHOLDER: Playwright/Cypress are named in NIBLAN-SAD-001 §63 for frontend E2E; backend-specific E2E tooling not yet confirmed] | Critical paths only |

### 54.2 Table-Driven Test Convention

Per NIBLAN-SAD-001 Section 55:

```go
func TestBook_Publish(t *testing.T) {
    tests := []struct {
        name        string
        initial     domain.BookStatus
        expectErr   bool
        expectedErr error
    }{
        {"draft can be published", domain.BookStatusDraft, false, nil},
        {"already published cannot be re-published", domain.BookStatusPublished, true, domain.ErrAlreadyPublished},
        {"archived cannot be published", domain.BookStatusArchived, true, domain.ErrInvalidTransition},
    }
    for _, tt := range tests {
        t.Run(tt.name, func(t *testing.T) {
            book := &domain.Book{Status: tt.initial}
            err := book.Publish()
            if tt.expectErr {
                require.ErrorIs(t, err, tt.expectedErr)
            } else {
                require.NoError(t, err)
                require.Equal(t, domain.BookStatusPublished, book.Status)
            }
        })
    }
}
```

### 54.3 Negative Test Requirements

Per Master Prompt Section 34, every invariant that must reject bad input requires a dedicated negative test. The following invariants are identified from the backend architecture and require explicit negative-path coverage:

| Invariant | Negative Test Required |
|---|---|
| `Money` value object rejects negative amounts | Constructing `Money` with a negative `amount` returns an error |
| `Book.Publish()` rejects publishing an already-published book | Calling `Publish()` twice returns `ErrAlreadyPublished` |
| Idempotency key replay returns the cached response, not a duplicate side effect | Submitting the same `Idempotency-Key` twice produces one database row, not two |
| Optimistic lock mismatch returns 409 | Submitting an `UPDATE` with a stale `lock_version` returns a Conflict error, not a silent overwrite |
| JWT with expired `exp` claim is rejected | Auth middleware rejects an expired token with 401, does not fall through to the handler |
| RBAC middleware rejects insufficient scope | A `reader`-scoped account calling an `admin`-scoped endpoint receives 403, not a partial response |

### 54.4 Mocking Convention

Application Service unit tests mock the repository interfaces declared in `application/repositories.go`. Mocks are generated [PLACEHOLDER: confirm mock generation tool — `mockery`, `gomock`, or hand-written; not yet ADR'd] and live in a `mocks/` subpackage alongside the interface they mock, never inline in the test file for interfaces used across multiple test files.

---

## 55. Code Organization

Code organization rules beyond the folder structure (Section 15) and package structure (Section 16) already described.

### 55.1 File-Level Organization

- One primary type per file where the type is non-trivial (an Aggregate Root, a Service implementation). Small, closely related types (a handful of DTOs for one endpoint) may share a file.
- Test files (`_test.go`) live alongside the file they test, in the same package, per Go convention.
- Generated code (mocks, protobuf if ever introduced) lives in a clearly marked subdirectory or carries a `// Code generated by ... DO NOT EDIT.` header.

### 55.2 Import Grouping

Go imports are grouped in three blocks, separated by a blank line, and within each block sorted alphabetically (enforced by `goimports`):

```go
import (
    "context"
    "fmt"

    "github.com/jackc/pgx/v5"
    "github.com/rs/zerolog"

    "github.com/niblan/backend/internal/modules/books/domain"
    "github.com/niblan/backend/internal/shared/errors"
)
```

---

## 56. Coding Standards

### 56.1 Go Style Rules

Inherited from NIBLAN-SAD-001 Section 55 and extended:

- **Interface Segregation:** Functions accept interfaces, return concrete structs.
- **Explicit Error Checks:** Every error is checked. Errors are wrapped with `fmt.Errorf("operation: %w", err)` to preserve the error chain for `errors.Is`/`errors.As`.
- **No naked returns** in functions longer than a few lines — named returns are permitted only in short functions where they improve readability (e.g., deferred error wrapping).
- **No global mutable state** outside of process-lifetime singletons explicitly wired in `bootstrap/` (the DB pool, the Redis client, the logger).
- **Context is always the first parameter** of any function that performs I/O, and is never stored in a struct field — it is passed explicitly down the call chain.
- **Linting:** `golangci-lint` runs in CI on every pull request (NIBLAN-SAD-001 Section 64). A failing lint check blocks merge.

### 56.2 Comment Standards

- Exported types, functions, and interfaces carry a Go doc comment beginning with the identifier name, per Go convention (`// Book represents...`).
- Comments explain *why*, not *what* — the code itself should make the *what* clear through naming.
- `TODO` comments are not used as a substitute for tracked work; any `TODO` must reference a ticket ID (`// TODO(NIBLAN-1234): ...`).

---

## 57. Package Naming

Package naming rules are detailed in Section 16.1. The following table summarizes the full naming convention surface for backend code, extending NIBLAN-SAD-001 Section 56 with backend-specific detail.

| Artifact | Convention | Correct Example | Incorrect Example |
|---|---|---|---|
| Go package | Singular, lowercase, no underscore | `auth`, `book` | `Auth`, `book_module` |
| Go struct (exported) | PascalCase, descriptive noun | `ReadingProgress` | `readingProgress` |
| Go interface | PascalCase, often ending in `-er` or descriptive noun matching its concrete implementation's role | `BookRepository`, `EventPublisher` | `IBookRepository` (no Hungarian-style `I` prefix) |
| Go function (exported) | PascalCase, verb-first | `PublishBook`, `FindByID` | `book_publish` |
| Go function (unexported) | camelCase | `validateEmail` | `ValidateEmail` (would be exported) |
| Go constant | PascalCase for exported, grouped in `const` blocks | `ErrNotFound` | `ERR_NOT_FOUND` (not idiomatic Go) |
| Environment variable | UPPERCASE, snake_case | `DATABASE_PRIMARY_URL` | `DbPrimaryUrl` |
| Redis key | `niblan:<module>:<entity>:<id>` | `niblan:books:book:018f...` | `book-018f...` |
| Event type | `<entity>.<past_tense_verb>` | `content.chapter_read`, `content.book_published` | `BookPublishedEvent` |
| REST endpoint | kebab-case, plural nouns | `/api/v1/reading-rooms` | `/api/v1/readingRoom` |

---

## 58. Dependency Rules

This section consolidates the dependency-direction rules stated throughout the document into a single authoritative reference.

### 58.1 Layer Dependency Rule

```mermaid
flowchart TD
    INTERFACES[Interface Layer\nHandlers, DTOs] --> APPLICATION[Application Layer\nServices]
    APPLICATION --> DOMAIN[Domain Layer\nEntities, Value Objects]
    INFRASTRUCTURE[Infrastructure Layer\nRepositories, Cache Adapters] --> DOMAIN
    APPLICATION -.->|depends on interfaces only| INFRASTRUCTURE_IFACE[Infrastructure Interfaces\ndeclared in Application]
    INFRASTRUCTURE -.->|implements| INFRASTRUCTURE_IFACE
```

Dependencies point inward. The Domain Layer has zero outward dependencies. The Application Layer depends only on the Domain Layer and on interfaces it declares itself (satisfied by Infrastructure at runtime via DI). The Infrastructure Layer depends on the Domain Layer (to construct domain types from database rows) but never on the Application or Interface layers. The Interface Layer depends on the Application Layer's interfaces only.

### 58.2 Module Dependency Rule

No module's `domain/`, `application/`, or `infrastructure/` package imports another module's `domain/`, `application/`, or `infrastructure/` package directly. The only sanctioned cross-module Go-level import is one module's `application` package importing another module's `application` service **interface** (not implementation) for a documented synchronous dependency (Section 17.1).

### 58.3 Shared Kernel Dependency Rule

`internal/shared/` packages depend only on the Go standard library and approved third-party libraries (Section 11). They never import any `internal/modules/*` package. This prevents the Shared Kernel from becoming a hidden dependency magnet that re-introduces coupling between modules.

### 58.4 Dependency Violation Detection

[PLACEHOLDER: a static-analysis tool to mechanically enforce the rules in 58.1–58.3 is not yet selected — candidates include `go-arch-lint` or a custom linter; recommend an ADR formalizing this as part of the CI/CD pipeline (NIBLAN-SAD-001 Section 64).]

---

## 59. Engineering Best Practices

| Practice | Rationale |
|---|---|
| Never allow cross-module database imports | Inherited from NIBLAN-SAD-001 Section 5 — prevents the modular monolith degrading into a "spaghetti monolith" |
| Design all REST and WebSocket interfaces to be stateless | Enables horizontal auto-scaling without sticky sessions, per NIBLAN-SAD-001 Section 5 |
| Run heavy/blocking processing in dedicated workers, never inline in request handlers | Prevents resource contention from impacting API response times (NIBLAN-SAD-001 Section 5 risk mitigation) |
| Prefer additive database migrations over destructive ones | Per NIBLAN-DBA-SPEC-001 Principle P8 — old columns are deprecated, not dropped, for at least one release cycle |
| Accept interfaces, return concrete structs | Standard Go idiom; maximizes testability and minimizes coupling |
| Write the test before or alongside the implementation for any new domain invariant | Catches incorrect invariant logic before it reaches code review |
| Use feature flags to decouple deployment from release | Per NIBLAN-SAD-001 Section 60 — allows progressive rollout independent of the deploy pipeline |
| Treat every external call (DB, Redis, AI service) as fallible and design the calling code's behavior on failure explicitly | Aligns with Engineering Principle E8 (fail loudly) and Reliability Documentation Rules |

---

## 60. Review Checklist

Every pull request touching backend code is reviewed against this checklist before merge, in addition to the canonical baseline checklist required by the Master Prompt Section 17.

```
- [ ] Document Control block complete and accurate (this document)
- [ ] Revision History reflects every substantive change (this document)
- [ ] Approval Matrix lists every required sign-off role (this document)
- [ ] No fabricated APIs, tables, modules, libraries, or naming conventions
- [ ] Every Assumption, Placeholder, and Open Question explicitly labeled and consolidated
- [ ] Terminology matches the project Glossary and sibling documents
- [ ] Every Mermaid diagram matches the prose/tables it illustrates
- [ ] Cross-references point to specific sections, not whole documents
- [ ] Security-relevant content reviewed against Master Prompt Section 29
- [ ] Document follows Markdown, table, and naming standards
```

### 60.1 Backend-Specific Checklist Items (per Master Prompt Section 38)

```
- [ ] No code imports across module boundaries outside the four sanctioned paths (Section 17.1)
- [ ] Domain layer has zero infrastructure imports (Section 8, Position 2; Section 58.1)
- [ ] Every new public endpoint is entered into the Threat Model table (Section 53.4)
- [ ] Every new Outbox event is entered into the Event Catalog (Section 38.2)
- [ ] Every database write that should trigger a cross-module side effect uses the Outbox Pattern, not a direct call
- [ ] Every new background goroutine has explicit lifecycle management and panic recovery (Section 51.4)
- [ ] Every mutating endpoint that could plausibly be retried documents its idempotency behavior (Section 33.4)
- [ ] No raw SQL string concatenation; all queries are parameterized (Section 53.5)
- [ ] No secrets, raw PII, or `sensitive:"true"`-tagged values appear in log statements (Section 45.3)
- [ ] Every new table or column reference uses the exact name from NIBLAN-DBA-SPEC-001 — no informal paraphrasing
- [ ] Unit test coverage for new domain logic meets the 80% target (Section 13, Section 54.1)
- [ ] A negative test exists for every new invariant that must reject bad input (Section 54.3)
```

---

## 61. Definition of Done

A backend feature, module, or this document itself is **Done** only when all of the following hold, per Master Prompt Section 18:

```
- [ ] All structural elements of this document's required sections are present (or explicitly waived per a narrowed scope agreement)
- [ ] Zero unlabeled speculative content — every non-sourced claim is an explicit Assumption or Placeholder (Section 66)
- [ ] Every table is complete — no "...", no "etc." inside a data dictionary or catalog row
- [ ] Every Mermaid diagram renders valid syntax for its declared diagram type
- [ ] Every cross-reference resolves to a real, named section in a real, named document, or is flagged as forward-referencing a not-yet-written document (e.g., the API Reference, Tier 7)
- [ ] The Final Self-Review Procedure (Master Prompt Section 44) has been run and findings resolved or logged as Open Questions
- [ ] The Architecture Audit Procedure (Master Prompt Section 45) has been run, since this document touches system structure
- [ ] Version number and Revision History are mutually consistent
```

This document currently does **not** fully satisfy the Definition of Done for `Approved` status: it carries multiple Placeholders (Section 66) pending ADRs on the HTTP router, Redis client library, DI framework, validation library, and several other library-level decisions. It is correctly labeled `Draft` per Master Prompt Section 18's rule that a document failing any DoD item is a draft.

---

## 62. Future Evolution

Per NIBLAN-SAD-001 Section 65, the Modular Monolith is the V1 architecture, with an explicit, planned future path toward microservices extraction. This section describes that path as it applies to the backend structure defined in this document. These are **planned, not yet implemented** capabilities, per Master Prompt Section 25/26.

### 62.1 Microservices Extraction Roadmap (Planned)

The folder structure defined in Section 15 — one module per `internal/modules/<name>/` directory, with strict dependency rules (Section 58) — is deliberately designed so that extracting any single module into an independently deployable service is primarily an infrastructure and wiring change, not a domain-logic rewrite, **provided** the module boundary rules in Section 18 have been followed without exception up to the point of extraction.

```mermaid
flowchart TD
    Monolith[Current: Go Modular Monolith] --> IdentifyBoundaries[Identify clean bounded contexts\nwith zero cross-module DB joins]
    IdentifyBoundaries --> IsolateSchema[Confirm schema-per-module isolation\nNIBLAN-DBA-SPEC-001 §16.1 — already satisfied]
    IsolateSchema --> StranglerFig[Apply Strangler Fig Pattern:\nextract one module at a time]
    StranglerFig --> ServiceA[Trigger Condition:\nXP/Forest write volume threatens\nthe shared cluster — NIBLAN-DBA-SPEC-001 §73]
    StranglerFig --> ServiceB[Trigger Condition:\nAI module scaling needs diverge\nsignificantly from REST API scaling needs]
    ServiceA --> InterServiceComm{Inter-Service Communication}
    ServiceB --> InterServiceComm
    InterServiceComm -->|Sync| gRPC[gRPC interfaces — not yet ADR'd]
    InterServiceComm -->|Async| EventBroker["Event Broker upgrade\nfrom Redis Streams — candidate: Kafka\n(NIBLAN-SAD-001 §65)"]
```

This roadmap is described at the level of direction and trigger condition only, per Master Prompt Section 25. A fully-specified extraction design for any specific module belongs in its own future ADR, not asserted here as already decided.

### 62.2 Non-Goals for V1

The following are explicitly out of scope for the current backend architecture and are not to be built ahead of an approved trigger condition:

- Service mesh infrastructure (Istio, Linkerd) — not needed until actual service extraction occurs.
- Multi-region active-active write topology — NIBLAN-DBA-SPEC-001 Section 9.1 notes multi-region write paths as "planned for Phase 2 of Section 50," not current scope.
- gRPC internal service contracts — REST/HTTP is used for the current Go-to-Python AI service boundary; gRPC is a candidate only if/when true service extraction occurs.

---

## 63. Cross-References

| Reference | Target Document | Target Section |
|---|---|---|
| System Architecture (overall structure, module list, architectural style) | NIBLAN-SAD-001 v1.0.0 | Sections 5, 23–43, 49, 51, 55–65 |
| Database Architecture (all schema, persistence facts) | NIBLAN-DBA-SPEC-001 v1.0.0 | Sections 5–75 |
| Outbox Pattern | NIBLAN-DBA-SPEC-001 v1.0.0 | Section 16.3 |
| Module Boundaries | NIBLAN-DBA-SPEC-001 v1.0.0 | Section 17 |
| Module-to-Go-Package Mapping | NIBLAN-DBA-SPEC-001 v1.0.0 | Section 16.2, Appendix E (75.5) |
| Enum Catalog | NIBLAN-DBA-SPEC-001 v1.0.0 | Appendix C (75.3) |
| Data Classification | NIBLAN-DBA-SPEC-001 v1.0.0 | Section 60 |
| Threat Model | NIBLAN-DBA-SPEC-001 v1.0.0 | Section 69 |
| Performance Targets | NIBLAN-DBA-SPEC-001 v1.0.0 | Section 63 |
| Caching Strategy (database-layer perspective) | NIBLAN-DBA-SPEC-001 v1.0.0 | Section 51 |
| Transaction Boundary Rule | NIBLAN-DBA-SPEC-001 v1.0.0 | Section 52.1 |
| Concurrency Control Decision Tree | NIBLAN-DBA-SPEC-001 v1.0.0 | Section 54 |
| API Reference (concrete endpoint contracts) | NIBLAN-API-SPEC-001 (forward reference — not yet written) | — |
| Frontend Architecture | NIBLAN-FE-ARCH-001 (forward reference — not yet written) | — |
| AI Module Specification (Python service contract) | Forward reference — not yet written | — |
| Master Documentation Prompt (governance) | NIBLAN-PROMPT-MASTER-001 v1.1.0 | All sections |

---

## 64. Glossary

| Term | Definition |
|---|---|
| Aggregate | A cluster of domain objects (Entities and Value Objects) treated as a single consistency unit, accessed only through its Aggregate Root |
| Aggregate Root | The primary entity of an Aggregate through which all external interactions are routed to guarantee invariants |
| Bounded Context | A DDD concept describing the boundary within which a domain model and its ubiquitous language apply consistently |
| Clean Architecture | The layered architecture pattern (Domain, Application, Infrastructure, Interfaces) enforcing inward-pointing dependencies |
| DTO (Data Transfer Object) | A struct used exclusively to carry data across the interface boundary, decoupled from domain entity types |
| Domain Event | An event raised by an Aggregate Root describing something that happened within its own bounded context |
| DomainError | NIBLAN's canonical error type, carrying a machine-readable `ErrorCode` and human-readable message |
| Idempotency Key | A client-supplied header value used to safely retry a mutating request without duplicating its side effect |
| Integration Event | An event originating from or consumed by a system external to the Go modular monolith |
| Modular Monolith | A single deployable application internally partitioned into strictly isolated, domain-aligned modules |
| Outbox Pattern | Writing a domain event to a database table in the same transaction as the business state change it describes, for reliable at-least-once delivery |
| Repository | An interface abstracting persistence operations for an Aggregate, implemented in the Infrastructure Layer |
| RLS (Row Level Security) | PostgreSQL's per-row access control mechanism, used selectively per NIBLAN-DBA-SPEC-001 Section 58 |
| Service Interface | A Go interface declared in the Application Layer describing a module's use cases, implemented by a concrete service struct |
| TransactionManager | The shared abstraction Application Services use to demarcate database transaction boundaries |
| Value Object | An immutable, identity-less domain type defined entirely by its attributes |

> Acronyms are spelled out on first use within this document per Master Prompt Section 28; this glossary is included for ≥3 domain-specific terms per Master Prompt Section 7, item 9.

---

## 65. Architecture Decision References

No ADRs have been formally ratified at the time this document was drafted. The following candidate ADRs are recommended based on Placeholders identified throughout this document (Master Prompt Section 16).

| Candidate ADR | Topic | Referenced In |
|---|---|---|
| ADR-CANDIDATE-001 | Go HTTP router selection (stdlib `net/http`, Gin, Chi, or other) | Section 11, Section 23.2 |
| ADR-CANDIDATE-002 | Redis client library selection | Section 11 |
| ADR-CANDIDATE-003 | Dependency injection framework selection (Wire, Fx, or manual wiring) | Section 11, Section 24.1 |
| ADR-CANDIDATE-004 | Request validation library selection | Section 11, Section 29.2 |
| ADR-CANDIDATE-005 | Object Storage provider selection (AWS S3, GCS, self-hosted MinIO) | Section 11 |
| ADR-CANDIDATE-006 | Mock generation tooling for unit tests | Section 54.4 |
| ADR-CANDIDATE-007 | Distributed tracing backend selection (Jaeger, Tempo, or managed) | Section 46.3 |
| ADR-CANDIDATE-008 | Single shared Postgres role vs. per-module roles within the monolith process | Section 53.3 |
| ADR-CANDIDATE-009 | Static dependency-direction linting tool adoption | Section 58.4 |
| ADR-CANDIDATE-010 | API deprecation window length for major version sunsetting | Section 33.5 |
| ADR-CANDIDATE-011 | Contract testing tool for API stability verification | Section 54.1 |

Each candidate ADR should be drafted using the template in Master Prompt Appendix A.4 and brought through the Decision Locking Protocol (Master Prompt Section 48) before the corresponding Placeholder in this document can be resolved and this document can advance toward `Approved` status.

---

## 66. Open Questions / Assumptions Log

This is the consolidated list of every Assumption, Placeholder, and Open Question used throughout this document, per Master Prompt Section 7, item 13.

| # | Type | Statement | Section Reference | Resolution Path |
|---|---|---|---|---|
| 1 | Unknown (Project State) | No formal Project State Snapshot (Master Prompt Section 47.2) was supplied for this generation. This document was produced using the two supplied source documents (NIBLAN-SAD-001, NIBLAN-DBA-SPEC-001) and the Master Prompt itself as the available approved/frozen context. | Document-wide | Supply a Project State Snapshot on the next generation cycle for this document |
| 2 | Placeholder | Exact pinned Go version is not confirmed | Section 11 | Confirm against `go.mod` once repository exists |
| 3 | Placeholder | HTTP router library not selected | Section 11, 23.2 | ADR-CANDIDATE-001 |
| 4 | Placeholder | Redis client library not selected | Section 11 | ADR-CANDIDATE-002 |
| 5 | Placeholder | Dependency injection framework not selected | Section 11, 24.1 | ADR-CANDIDATE-003 |
| 6 | Placeholder | Object Storage provider not named | Section 11 | ADR-CANDIDATE-005 (inherited from NIBLAN-DBA-SPEC-001 §5's own Placeholder) |
| 7 | Placeholder | Migration tooling not formally confirmed for the backend's own usage, though `golang-migrate` is referenced in NIBLAN-DBA-SPEC-001 Section 70 | Section 11 | Confirm via ADR whether the DB spec's testing-context reference constitutes the project's tooling decision |
| 8 | Placeholder | Validation library not selected | Section 29.2 | ADR-CANDIDATE-004 |
| 9 | Placeholder | API deprecation window length (assumed 6 months) | Section 33.5 | ADR-CANDIDATE-010 |
| 10 | Assumption | Startup readiness target of 30 seconds, derived from typical Kubernetes Readiness probe conventions, not explicitly stated in source documents | Section 13 | Confirm with SRE or via ADR |
| 11 | Placeholder | Complete WebSocket message type catalog beyond the illustrative set listed | Section 42.3 | To be completed in the Reading Rooms and Notifications Module Specifications (Tier 6) |
| 12 | Assumption | Exact Outbox event payload JSON Schemas (beyond the field names listed in the Event Catalog) are not yet defined at the byte-for-byte schema level | Section 38.2 | To be completed in respective Module Specifications, must not contradict field names listed here |
| 13 | Placeholder | AI module's internal HTTP request/response contract with the Python FastAPI service | Section 12, Section 39.2 | To be defined in the AI Module Specification |
| 14 | Placeholder | Tracing backend (Jaeger, Tempo, managed) not selected | Section 46.3 | ADR-CANDIDATE-007 |
| 15 | Placeholder | Mock generation tooling for unit tests not selected | Section 54.4 | ADR-CANDIDATE-006 |
| 16 | Placeholder | End-to-end testing tooling for backend-specific E2E scenarios not confirmed | Section 54.1 | To be confirmed; Playwright/Cypress are confirmed only for frontend E2E per NIBLAN-SAD-001 §63 |
| 17 | Placeholder | Static dependency-direction linting tool not selected | Section 58.4 | ADR-CANDIDATE-009 |
| 18 | Open Question (ADR-Needed) | Single shared Postgres role vs. per-module roles within the V1 monolith process | Section 53.3 | ADR-CANDIDATE-008 |
| 19 | Open Question (ADR-Needed) | Contract testing tool for API stability verification | Section 54.1 | ADR-CANDIDATE-011 |
| 20 | Placeholder | WebSocket round-trip latency target — not yet measured | Section 52.1 | Establish baseline via load testing once the Reading Rooms module reaches a testable state |

---

## 67. Appendices

### Appendix A — Module-to-Schema-to-Package Quick Reference

This table consolidates, for fast lookup, the module name used throughout this document, its owned database schema(s) per NIBLAN-DBA-SPEC-001, and its Go package path.

| Backend Module | Owned Schema(s) | Go Package Path |
|---|---|---|
| `auth` | `auth.*` | `internal/modules/auth/` |
| `users` | `users.*` | `internal/modules/users/` |
| `books` | `books.*` | `internal/modules/books/` |
| `articles` | `articles.*` | `internal/modules/articles/` |
| `podcasts` | `podcasts.*` | `internal/modules/podcasts/` |
| `reading_rooms` | `reading_rooms.*` | `internal/modules/reading_rooms/` |
| `ai` | `ai.*` | `internal/modules/ai/` |
| `forest` | `forest.*`, `knowledge score.*`, `achievements.*`, `leaderboards.*` | `internal/modules/forest/` |
| `tournaments` | `tournaments.*` | `internal/modules/tournaments/` |
| `notifications` | `notifications.*` | `internal/modules/notifications/` |
| `payments` | `payments.*` | `internal/modules/payments/` |
| `search` | `search.*` | `internal/modules/search/` |
| `admin` | `admin.*` | `internal/modules/admin/` |
| (Shared Kernel) | `shared.*` | `internal/shared/` |

### Appendix B — Backend Package Dependency Diagram

This diagram illustrates the permitted dependency directions among Go packages at the module level, consolidating the rules from Sections 16.2, 17.1, and 58.

```mermaid
flowchart TD
    subgraph M1["modules/books"]
        B_I[interfaces] --> B_A[application]
        B_A --> B_D[domain]
        B_INFRA[infrastructure] --> B_D
    end
    subgraph M2["modules/forest"]
        F_I[interfaces] --> F_A[application]
        F_A --> F_D[domain]
        F_INFRA[infrastructure] --> F_D
    end
    subgraph SHARED["shared kernel"]
        S_EVENTS[events]
        S_DB[database]
        S_ERR[errors]
        S_LOG[logger]
    end

    B_A -.->|EventPublisher interface| S_EVENTS
    F_A -.->|EventPublisher interface| S_EVENTS
    B_A -.->|TransactionManager interface| S_DB
    F_A -.->|TransactionManager interface| S_DB
    B_INFRA --> S_DB
    F_INFRA --> S_DB
    B_A --> S_ERR
    F_A --> S_ERR

    S_EVENTS -.->|Outbox row written by books,\nconsumed asynchronously by forest worker\n— no direct Go import between modules| F_A
```

> Note: The dotted arrow from `S_EVENTS` to `F_A` represents the *data flow* via the Outbox table and Redis Streams, not a Go import — there is no compile-time dependency from the `forest` module to the `books` module. This is the mechanical enforcement of Module Boundary isolation (Section 18) at the package-dependency level.

### Appendix C — Deployment Interaction Diagram

This diagram shows how the backend's three compiled binaries (Section 14) interact with infrastructure components at deployment time, extending NIBLAN-SAD-001 Section 61's Kubernetes Deployment Lifecycle with backend-specific detail.

```mermaid
flowchart TD
    subgraph K8s["Kubernetes Cluster"]
        subgraph APIPods["API Deployment (cmd/api)"]
            API1[API Pod 1]
            API2[API Pod 2]
            APIN[API Pod N]
        end
        subgraph WorkerPods["Worker Deployment (cmd/worker)"]
            W1[Worker Pod 1]
            W2[Worker Pod 2]
        end
        MigrateJob["Migration Job (cmd/migrate)\nRuns as a Kubernetes Job\npre-deployment, not a long-running Deployment"]
        Ingress[NGINX Ingress]
        HPA[Horizontal Pod Autoscaler\ntarget CPU 70%]
    end

    subgraph Managed["Managed Infrastructure"]
        PGPrimary[(PostgreSQL Primary)]
        PGReplica[(PostgreSQL Read Replica)]
        PgBouncer[PgBouncer]
        Redis[(Redis Cluster)]
        OpenSearch[(OpenSearch Cluster)]
        S3[(S3-Compatible Object Storage)]
    end

    Ingress --> APIPods
    HPA -.->|scales| APIPods
    MigrateJob -->|runs before rollout| PGPrimary

    APIPods --> PgBouncer
    WorkerPods --> PgBouncer
    PgBouncer --> PGPrimary
    PgBouncer --> PGReplica

    APIPods --> Redis
    WorkerPods --> Redis
    WorkerPods --> OpenSearch
    APIPods --> S3
```

### Appendix D — Document Validation Summary

The following self-verification was performed against this document prior to presentation, per Master Prompt Sections 43–45.

| Check | Result |
|---|---|
| Section numbering matches Table of Contents | Verified — 67 numbered sections, no gaps or duplicates |
| Every Mermaid block declares a valid diagram type | Verified — `flowchart`, `sequenceDiagram`, `classDiagram`, `graph` types used per Master Prompt Section 9's canonical mapping |
| Every table has a consistent column count per row | Verified |
| No unresolved `{{template}}` syntax remains | Verified — all template placeholders converted to either concrete content or `[PLACEHOLDER: ...]` per Master Prompt Section 23 |
| Revision History's latest version matches Document Control's Version field | Verified — both state `1.0.0` |
| Entity/field names in diagrams match surrounding prose | Verified — table names (`books.books`, `shared.outbox_events`), event names (`content.chapter_read`, `knowledge_forest.milestone_reached`), and module names match NIBLAN-DBA-SPEC-001 and NIBLAN-SAD-001 verbatim throughout |
| Architecture Conflict Detection (pre-generation) | No Blocking or Major conflicts identified against NIBLAN-SAD-001 v1.0.0 (Frozen) or NIBLAN-DBA-SPEC-001 v1.0.0 (Approved) |
| Architecture Audit Procedure (post-draft) | Consistent with Modular Monolith / DDD / Event-Driven / REST-default positions (NIBLAN-SAD-001 Section 3 equivalent material across Sections 5, 23–31); no schema facts asserted beyond NIBLAN-DBA-SPEC-001; no module describes data owned by a different module (Section 18 cross-checked against NIBLAN-DBA-SPEC-001 Section 17); no new core technology introduced outside Section 11's stack without a Placeholder/ADR flag |

---

## 68. C4 Architecture Diagrams

> **Addendum scope note:** This section is appended under Revision 1.1.0 (Section 2). It does not modify, renumber, or supersede any content in Sections 1–67; it elaborates on material already established in Sections 17 (Modular Monolith Organization), 26–27 (Service Layer, Controllers), and Appendix C (Deployment Interaction Diagram) using the C4 model's four standard abstraction knowledge milestones (Context, Container, Component, Code), as referenced in NIBLAN-SAD-001 Section 86 ("C4 Model – Deep Dive").

### 68.1 Level 1 — System Context Diagram

This diagram shows the NIBLAN backend's position relative to its users and the external systems it depends on, consistent with NIBLAN-SAD-001 Section 27's High-Level Architecture.

```mermaid
flowchart TD
    Learner[("Learner\n(Reader Persona)")]
    Creator[("Creator\n(Publisher Persona)")]
    Admin[("Administrator\n(Platform Op)")]

    NIBLAN["NIBLAN Platform\n(Go Modular Monolith Backend\n+ Next.js Frontend + Python AI Service)"]

    OpenAI["LLM Provider\n(OpenAI API / Local LLM)"]
    Payment["Payment Provider\n(Stripe — per NIBLAN-SAD-001 §16)"]
    Push["Push Notification Providers\n(FCM, SendGrid)"]
    S3Ext["S3-Compatible Object Storage"]

    Learner -->|Reads, joins Reading Rooms,\nasks AI Companion| NIBLAN
    Creator -->|Uploads content,\nviews analytics| NIBLAN
    Admin -->|Moderates, configures\nfeature flags| NIBLAN

    NIBLAN -->|RAG queries, completions| OpenAI
    NIBLAN -->|Subscriptions, charges| Payment
    NIBLAN -->|Push/email delivery| Push
    NIBLAN -->|Book files, audio, images| S3Ext
```

> *Cross-reference: External actors and their concerns are detailed in NIBLAN-SAD-001 Section 14 (Stakeholders) and Section 15 (Personas); this diagram does not re-derive those personas, only positions them relative to the backend system boundary.*

### 68.2 Level 2 — Container Diagram

This diagram decomposes the NIBLAN Platform system context into its constituent deployable containers, consistent with NIBLAN-SAD-001 Section 27 (High-Level Architecture) and this document's Section 14 (Project Structure).

```mermaid
flowchart TD
    Client["Web / Mobile Client\n(Next.js, iOS, Android)"]

    subgraph Platform["NIBLAN Platform"]
        Ingress["NGINX Ingress\n(TLS termination, routing)"]
        APIContainer["Go API Container\n(cmd/api)\nREST + WebSocket"]
        WorkerContainer["Go Worker Container\n(cmd/worker)\nBackground jobs, Outbox relay, Scheduler"]
        AIContainer["Python FastAPI AI Service\n(RAG pipeline, embeddings)"]
    end

    PG[("PostgreSQL\nSystem of Record")]
    Redis[("Redis\nCache, Sessions, Pub/Sub, Streams")]
    OS[("OpenSearch\nDerived Search Index")]
    Qdrant[("Qdrant Vector DB\n(AI service only)")]
    S3[("S3-Compatible\nObject Storage")]

    Client -->|HTTPS / WSS| Ingress
    Ingress --> APIContainer
    APIContainer -->|Internal HTTP| AIContainer
    APIContainer --> PG
    APIContainer --> Redis
    APIContainer --> S3
    WorkerContainer --> PG
    WorkerContainer --> Redis
    WorkerContainer --> OS
    AIContainer --> Qdrant
```

> *Note: The Python FastAPI AI Service container is referenced per NIBLAN-SAD-001 Section 37 as a system the Go backend integrates with; its internal architecture remains explicitly out of scope for this document (Section 5.3, Non-Goals).*

### 68.3 Level 3 — Component Diagram (Go API Container)

This diagram decomposes the Go API Container into its internal components, applying the C4 model's third level to the layered structure already defined in Sections 16 (Package Structure) and 58 (Dependency Rules). The `books` module is used as the representative example; every module in Section 18's Module Boundaries table follows the identical internal component shape.

```mermaid
flowchart TD
    subgraph APIContainer["Go API Container (cmd/api)"]
        direction TB
        MWChain["Middleware Chain\n(Section 30)"]

        subgraph BooksModule["books module"]
            BHandler["BookHandler\n(interfaces)"]
            BService["BookService\n(application)"]
            BRepo["PostgresBookRepository\n(infrastructure)"]
            BCache["BookCacheAdapter\n(infrastructure)"]
            BDomain["Book Aggregate\n(domain)"]
        end

        subgraph SharedKernel["Shared Kernel components"]
            TxMgr["TransactionManager"]
            Outbox["OutboxPublisher"]
            ErrMapper["DomainError → HTTP Mapper"]
        end
    end

    MWChain --> BHandler
    BHandler --> BService
    BService --> BDomain
    BService --> BRepo
    BService --> BCache
    BService --> TxMgr
    BService --> Outbox
    BHandler --> ErrMapper
    BRepo --> BDomain
```

### 68.4 Level 4 — Code Diagram (Illustrative)

The C4 model's fourth level (Code) is illustrated, not exhaustively diagrammed, per Master Prompt Section 9's diagram legibility constraint (no more than ~12–15 nodes). The `classDiagram` already published in Section 20.1 (Domain Layer — Books module Aggregates and Entities) **is** this document's Level 4 artifact for the Books module's domain layer; it is not duplicated here. This section instead cross-references it explicitly to complete the C4 hierarchy:

| C4 Level | Diagram | Location |
|---|---|---|
| Level 1 — System Context | System Context Diagram | Section 68.1 |
| Level 2 — Container | Container Diagram | Section 68.2 |
| Level 3 — Component | Component Diagram (Go API Container, `books` module) | Section 68.3 |
| Level 4 — Code | Domain class structure (`Book`, `Chapter`, `ReadingProgress`, `BookStatus`) | Section 20.1 (existing, unmodified) |

> Per Master Prompt Section 27 (Diagram Consistency Rules), this table does not introduce a new diagram at Level 4 — it cross-references the existing, unmodified Section 20.1 diagram rather than risk a drifted duplicate.

---

## 69. Sequence Diagrams for Core Backend Flows

> **Addendum scope note:** The flows below are new sequence diagrams covering core backend operations not already diagrammed at this level of detail elsewhere in the document. Flows already covered by an existing diagram (Authentication Flow — Section 31.3; Token Refresh — Section 31.4; API Request Flow — Section 27.2; Repository Flow — Section 25.3; Background Worker Flow — Section 40.3; WebSocket Connection Lifecycle — Section 42.1; Transaction Flow — Section 50.4) are referenced, not redrawn, to avoid Diagram Consistency violations (Master Prompt Section 27) from maintaining two divergent diagrams of the same flow.

### 69.1 Flow Coverage Index

| Core Flow | New Diagram (this section) | Existing Diagram (unmodified) |
|---|---|---|
| Login / Token Issuance | — | Section 31.3 |
| Token Refresh | — | Section 31.4 |
| Generic API Request Lifecycle | — | Section 27.2 |
| Repository Read/Write | — | Section 25.3 |
| Outbox Relay → Event Consumption | — | Section 36.1 (flowchart form) |
| Background Worker Task Loop | — | Section 40.3 |
| WebSocket Connect/Message | — | Section 42.1 |
| Transaction Commit | — | Section 50.4 |
| **Book Publish (cross-cutting use case)** | Section 69.2 | — |
| **Reading Progress Upsert (write-through cache)** | Section 69.3 | — |
| **Cross-Module Knowledge Score Award via Outbox (end-to-end)** | Section 69.4 | — |
| **Subscription Webhook Idempotent Processing** | Section 69.5 | — |
| **GDPR Account Erasure Cascade** | Section 69.6 | — |
| **Search Index Job Lifecycle** | Section 69.7 | — |

### 69.2 Sequence: Book Publish (Cross-Layer Use Case)

This diagram traces a single use case end-to-end through every Clean Architecture layer (Section 58.1), illustrating the Repository Pattern (Section 25), Transaction Management (Section 50), and Domain Event publication (Section 38) acting together — composing patterns each already documented individually but not previously shown as one continuous request lifecycle.

```mermaid
sequenceDiagram
    autonumber
    actor Creator
    participant H as BookHandler\n(interfaces)
    participant S as BookService\n(application)
    participant TXM as TransactionManager
    participant REPO as PostgresBookRepository\n(infrastructure)
    participant D as Book Aggregate\n(domain)
    participant OUTBOX as OutboxPublisher
    participant DB as PostgreSQL

    Creator->>H: POST /api/v1/books/{id}/publish
    H->>H: Validate request, extract account_id from context
    H->>S: PublishBook(ctx, bookID)
    S->>TXM: WithTx(ctx, READ_COMMITTED, fn)
    TXM->>DB: BEGIN
    TXM-->>S: ctx with tx connection
    S->>REPO: FindByID(ctx, bookID)
    REPO->>DB: SELECT ... FROM books.books WHERE id=$1 AND deleted_at IS NULL
    DB-->>REPO: row
    REPO-->>S: *domain.Book
    S->>D: book.Publish()
    D->>D: Check status != published (invariant)
    D->>D: Set status = published, raise BookPublished domain event
    D-->>S: nil (success) or DomainError
    S->>REPO: Save(ctx, book)
    REPO->>DB: UPDATE books.books SET status='published', published_at=now()
    S->>D: book.PullDomainEvents()
    D-->>S: [BookPublished event]
    S->>OUTBOX: Publish(ctx, event)
    OUTBOX->>DB: INSERT INTO shared.outbox_events (same connection)
    S-->>TXM: fn returns nil
    TXM->>DB: COMMIT
    TXM-->>S: nil
    S-->>H: nil
    H-->>Creator: 200 OK {book DTO}
```

### 69.3 Sequence: Reading Progress Upsert (Write-Through Cache Pattern)

This diagram details the write-through buffer cache pattern referenced in Section 49.2's Cache Patterns table, showing the concrete request flow for the platform's highest-write-frequency hot path (Section 52.2).

```mermaid
sequenceDiagram
    autonumber
    actor Learner
    participant H as ReadingProgressHandler
    participant S as ReadingProgressService
    participant CACHE as Redis
    participant FLUSH as Periodic Flush Goroutine\n(30s interval)
    participant REPO as ReadingProgressRepository
    participant DB as PostgreSQL

    Learner->>H: PATCH /api/v1/books/{id}/progress {chapter_index, percentage}
    H->>S: UpdateProgress(ctx, accountID, bookID, chapterIndex, percentage)
    S->>S: Validate percentage in [0,100], chapterIndex >= 0
    S->>CACHE: HSET niblan:books:progress:{account_id}:{book_id} chapter_index percentage
    CACHE-->>S: OK
    S-->>H: nil (success — fast path, no DB round-trip)
    H-->>Learner: 204 No Content

    Note over FLUSH,DB: Asynchronous, decoupled from the request above
    loop Every 30 seconds
        FLUSH->>CACHE: SCAN niblan:books:progress:* (dirty keys)
        CACHE-->>FLUSH: Batch of pending progress updates
        FLUSH->>REPO: Upsert(ctx, progress) — batched
        REPO->>DB: INSERT ... ON CONFLICT (account_id, book_id) DO UPDATE
        DB-->>REPO: OK
        FLUSH->>CACHE: Mark keys flushed
    end
```

> *Cross-reference: This flow is also triggered on session end (WebSocket disconnect or explicit "leave reading session" call), not shown here for diagram legibility per Master Prompt Section 9's node-count constraint; the session-end trigger is documented in prose at Section 49.2.*

### 69.4 Sequence: Cross-Module Knowledge Score Award via Outbox (End-to-End)

This diagram traces a domain event from publication in the `books` module through to consumption and Knowledge Score award in the `forest` module, making the abstract Event Flow Diagram (Section 36.1) concrete with the specific `content.chapter_read` → Knowledge Score-award path already catalogued in Section 38.2's Event Catalog.

```mermaid
sequenceDiagram
    autonumber
    participant BSvc as books.ApplicationService
    participant DB as PostgreSQL\n(shared.outbox_events)
    participant Relay as Outbox Relay Worker
    participant Stream as Redis Streams\n(niblan:content:content.chapter_read)
    participant FWorker as forest-group Consumer\n(Worker Process)
    participant FSvc as forest.ApplicationService
    participant KSTable as PostgreSQL\n(knowledge_forest.ledger, knowledge_forest.knowledge_projection)

    BSvc->>DB: INSERT outbox_events (event_type='content.chapter_read', payload={...})
    Note over BSvc,DB: Same transaction as the chapter-read business write (Section 50.1)
    Relay->>DB: SELECT ... FOR UPDATE SKIP LOCKED WHERE status='pending'
    DB-->>Relay: pending event row
    Relay->>Stream: XADD niblan:content:content.chapter_read payload
    Relay->>DB: UPDATE outbox_events SET status='published'
    Stream-->>FWorker: XREADGROUP forest-group (consumer pulls message)
    FWorker->>FSvc: AwardKnowledgeScoreForChapterRead(ctx, accountID, bookID, chapterIndex)
    FSvc->>KSTable: BEGIN (REPEATABLE READ, per Section 50.3)
    FSvc->>KSTable: SELECT ... FOR UPDATE (knowledge_projection row)
    FSvc->>KSTable: INSERT INTO knowledge_forest.ledger (amount, source_type='book_progress')
    FSvc->>KSTable: UPDATE knowledge_forest.knowledge_projection SET total_knowledge_score = total_knowledge_score + 25
    FSvc->>KSTable: COMMIT
    FWorker->>Stream: XACK (acknowledge message)
```

> *Cross-reference: Isolation level rationale (REPEATABLE READ for Knowledge Score writes) is per Section 50.3 and NIBLAN-DBA-SPEC-001 Section 53. Pessimistic locking on `knowledge_forest.account_totals` is per Section 51.2 and NIBLAN-DBA-SPEC-001 Section 57.1. No new invariant is introduced; this diagram only makes the existing documented rules visible as one continuous flow.*

### 69.5 Sequence: Subscription Webhook Idempotent Processing

This diagram details the inbound integration event handling referenced in Section 39.1's table, showing how idempotency (Section 33.4) and the database-level idempotency constraint (NIBLAN-DBA-SPEC-001 Section 29.4, cited in this document's Section 53.4 Threat-Relevant Surfaces table) combine to make webhook retries safe.

```mermaid
sequenceDiagram
    autonumber
    participant Stripe as Payment Provider\n(Webhook Sender)
    participant H as PaymentsWebhookHandler
    participant S as PaymentsService
    participant DB as PostgreSQL\n(payments.transactions)
    participant OUTBOX as OutboxPublisher

    Stripe->>H: POST /api/v1/payments/webhook {event, signature}
    H->>H: Verify webhook signature (application layer)
    alt Signature invalid
        H-->>Stripe: 400 Bad Request
    else Signature valid
        H->>S: ProcessWebhook(ctx, webhookEvent)
        S->>DB: INSERT INTO payments.transactions (idempotency_key=event.id) ON CONFLICT DO NOTHING
        alt Row inserted (first delivery)
            DB-->>S: 1 row affected
            S->>S: Apply business state change (subscription activated)
            S->>OUTBOX: Publish(subscription.activated)
            S-->>H: nil
            H-->>Stripe: 200 OK
        else Row already existed (duplicate delivery)
            DB-->>S: 0 rows affected (ON CONFLICT)
            S-->>H: nil (no-op, already processed)
            H-->>Stripe: 200 OK
        end
    end
```

### 69.6 Sequence: GDPR Account Erasure Cascade

This diagram makes the multi-stage erasure process referenced in NIBLAN-DBA-SPEC-001 Section 62.2 concrete at the Go service level, cross-referencing the `gdpr_purge` scheduled job already catalogued in Section 41.3.

```mermaid
sequenceDiagram
    autonumber
    actor Admin as Account Owner / Admin
    participant H as AccountHandler
    participant AuthSvc as auth.ApplicationService
    participant DB as PostgreSQL
    participant OUTBOX as OutboxPublisher
    participant GDPRWorker as GDPR Erasure Worker\n(scheduled, Section 41.3)

    Admin->>H: DELETE /api/v1/auth/account
    H->>AuthSvc: RequestDeletion(ctx, accountID)
    AuthSvc->>DB: UPDATE auth.accounts SET status='deactivated'
    AuthSvc->>DB: Revoke all sessions (Section 12.3 cascade)
    AuthSvc->>OUTBOX: Publish(account.deletion_requested)
    AuthSvc-->>H: nil
    H-->>Admin: 202 Accepted

    Note over GDPRWorker,DB: 30-day grace window elapses (NIBLAN-DBA-SPEC-001 §61, §62.2)

    GDPRWorker->>DB: Scheduled job: gdpr_purge (daily 02:00 UTC, Section 41.3)
    GDPRWorker->>DB: SELECT accounts past grace window
    loop Per affected module
        GDPRWorker->>DB: Fully erasable tables: hard delete\n(users.profiles, ai.conversations, notifications.*)
        GDPRWorker->>DB: Anonymize-only tables: replace account_id with sentinel\n(shared.comments, reading_rooms.messages)
        GDPRWorker->>DB: Retained-under-legal-basis tables: unlink, do not delete\n(payments.transactions per §61)
    end
    GDPRWorker->>DB: INSERT INTO shared.audit_log (action='erasure_completed')
```

### 69.7 Sequence: Search Index Job Lifecycle

This diagram traces the `search.index_jobs` orchestration referenced in Section 40.1 and Section 12 (Backend Responsibilities), making explicit how the `search` module's stated responsibility — "Index job orchestration" — translates into a concrete worker flow without the `search` module ever owning source-of-truth content (per Section 18's Module Boundaries table).

```mermaid
sequenceDiagram
    autonumber
    participant BooksSvc as books.ApplicationService
    participant DB as PostgreSQL\n(search.index_jobs)
    participant SearchWorker as Search Index Worker\n(Section 40.1)
    participant OS as OpenSearch

    BooksSvc->>DB: content.book_published event consumed (via Outbox, Section 38.2)
    Note over BooksSvc,DB: search module consumer inserts a job row,\nnot a direct OpenSearch write
    BooksSvc->>DB: INSERT INTO search.index_jobs (entity_type='book', entity_id, status='pending')
    SearchWorker->>DB: SELECT ... FOR UPDATE SKIP LOCKED WHERE status='pending'
    DB-->>SearchWorker: pending job row
    SearchWorker->>DB: SELECT book data FROM books.books (read-only, cross-module read via sanctioned path)
    DB-->>SearchWorker: book row
    SearchWorker->>OS: Index document into NIBLAN_books_v1
    alt Index succeeds
        OS-->>SearchWorker: 200 OK
        SearchWorker->>DB: UPDATE search.index_jobs SET status='completed'
    else Index fails
        OS-->>SearchWorker: Error
        SearchWorker->>DB: UPDATE search.index_jobs SET status='failed', attempts+=1
    end
```

---

## 70. Package Dependency Matrix

> **Addendum scope note:** This section formalizes, as a matrix, the dependency rules already stated in prose and partial-diagram form across Sections 16.2 (Layer Packages Per Module), 17.1 (Cross-Module Communication Rules), and 58 (Dependency Rules), and extends Appendix B's two-module illustrative diagram to all thirteen modules plus the Shared Kernel. No new dependency rule is introduced here — this section is a derived, cross-checked summary of existing rules, consistent with Master Prompt Section 27's principle that diagrams/matrices illustrate rather than introduce new normative content.

### 70.1 Intra-Module Layer Dependency Matrix

This matrix is the formal restatement of Section 16.2's "May Import" / "Must NOT Import" columns, in matrix form for fast lookup. An "X" indicates the row layer is permitted to import the column layer; a blank cell indicates the import is prohibited.

| Importing Layer ↓ / Imported Layer → | `domain` | `application` | `infrastructure` | `interfaces` | `shared/*` |
|---|---|---|---|---|---|
| `domain` | — | | | | (stdlib only) |
| `application` | X | — | (interfaces only, via DI) | | X |
| `infrastructure` | X | | — | | X |
| `interfaces` | (DTO value types only) | X (interfaces only) | | — | X |
| `shared/*` | | | | | — |

> Per Section 16.2: `application` may declare repository interfaces that `infrastructure` implements, but `application` never imports the `infrastructure` package directly — the binding happens at `bootstrap/` via Dependency Injection (Section 24). This is represented above as "(interfaces only, via DI)" rather than a plain X, to avoid implying a direct Go import exists.

### 70.2 Inter-Module Dependency Matrix

This matrix formalizes Section 17.1's Cross-Module Communication Rules across all thirteen modules. Cell values indicate the **sanctioned path**, per Section 17.1's four-path taxonomy, or blank if no documented dependency exists between that pair of modules at the time of this revision.

| Module ↓ depends on → | auth | users | books | articles | podcasts | reading_rooms | ai | forest | tournaments | notifications | payments | search | admin |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `auth` | — | | | | | | | | | | | | |
| `users` | Sync (narrow) | — | | | | | | | | | | | |
| `books` | Sync (narrow) | Sync (narrow) | — | | | | | | | | Async (Outbox out) | | |
| `articles` | Sync (narrow) | Sync (narrow) | | — | | | | | | | | | |
| `podcasts` | Sync (narrow) | Sync (narrow) | | | — | | | | | | | | |
| `reading_rooms` | Sync (narrow) | Sync (narrow) | Async (Outbox in) | | | — | | | | | | | |
| `ai` | Sync (narrow) | Sync (narrow) | Sync (narrow) | | | | — | | | | | | |
| `forest` | | Sync (narrow) | Async (Outbox in) | Async (Outbox in) | Async (Outbox in) | Async (Outbox in) | Async (Outbox in) | — | Async (Outbox in) | | | | |
| `tournaments` | | Sync (narrow) | | | | | | Async (Outbox out) | — | | | | |
| `notifications` | Async (Outbox in) | | Async (Outbox in) | Async (Outbox in) | Async (Outbox in) | | | Async (Outbox in) | Async (Outbox in) | — | Async (Outbox in) | | |
| `payments` | Sync (narrow) | | | | | | | | | | — | | |
| `search` | | | Read (sanctioned) | Read (sanctioned) | Read (sanctioned) | | | | | | | — | |
| `admin` | Read-view | Read-view | Read-view | Read-view | Read-view | Read-view | Read-view | Read-view | Read-view | Read-view | Read-view | Read-view | — |

**Legend (per Section 17.1's four sanctioned paths):**

| Symbol | Path | Meaning |
|---|---|---|
| `Sync (narrow)` | Narrow synchronous dependency | Calling module's `application` layer imports the dependency module's `application` service **interface** only |
| `Async (Outbox out)` | Asynchronous side effect, publisher direction | This module publishes an event another module consumes |
| `Async (Outbox in)` | Asynchronous side effect, consumer direction | This module consumes an event another module publishes |
| `Read (sanctioned)` | Shared reference / cross-module read | A documented, narrow read path that is not a full synchronous service dependency (e.g., `search` reading content metadata to build an index job) |
| `Read-view` | Admin cross-module read | Read-only access via a `security_barrier` view exposed specifically for Admin tooling (NIBLAN-DBA-SPEC-001 Section 58.3, this document's Section 17.1) |
| *(blank)* | No documented dependency | Absence of a cell entry means no sanctioned dependency between this module pair is currently documented; introducing one requires updating this matrix and, where applicable, the Event Catalog (Section 38.2) |

> **Validation note:** Every `Sync (narrow)` cell above is traceable to a concrete need already described in this document or NIBLAN-DBA-SPEC-001 — e.g., `books` → `auth` reflects that content endpoints need authenticated account context (Section 26.2); `ai` → `books`/`users`/`auth` reflects the AI Reading Companion's need for account and content context to construct RAG prompts (NIBLAN-SAD-001 Section 37). Every `Async (Outbox in)` cell for `forest` is traceable to NIBLAN-DBA-SPEC-001 Section 17's explicit statement that Knowledge Forest "owns knowledge forest state derived from activity across all content modules," received "via outbox events, not direct cross-schema joins." Cells with no documented justification in either source document are intentionally left blank rather than filled in by inference, per the Anti-Hallucination Protocol (Master Prompt Section 21) — a blank cell is not an oversight, it is the absence of an approved dependency.

### 70.3 Dependency Matrix Diagram (Module-Level, Consolidated)

This diagram renders Section 70.2's matrix visually for the modules with the highest fan-in/fan-out (per Master Prompt Section 9's 12–15 node legibility limit, this is a focused view, not the full 13×13 matrix rendered as a graph — the matrix in 70.2 remains the complete, authoritative reference).

```mermaid
flowchart TD
    AUTH[auth]
    USERS[users]
    BOOKS[books]
    READING[reading_rooms]
    AI[ai]
    FOREST[forest]
    TOUR[tournaments]
    NOTIF[notifications]
    PAY[payments]
    SEARCH[search]
    ADMIN[admin]

    BOOKS -.->|Sync narrow| AUTH
    BOOKS -.->|Sync narrow| USERS
    READING -.->|Sync narrow| AUTH
    AI -.->|Sync narrow| AUTH
    AI -.->|Sync narrow| BOOKS
    TOUR -.->|Sync narrow| USERS
    PAY -.->|Sync narrow| AUTH

    BOOKS -->|Outbox: content.chapter_read| FOREST
    READING -->|Outbox events| FOREST
    TOUR -->|Outbox: competition.tournament_completed| FOREST
    BOOKS -->|Outbox: content.book_published| NOTIF
    PAY -->|Outbox: subscription.activated| NOTIF
    PAY -->|Outbox: subscription.activated| AUTH
    BOOKS -->|Read: content metadata| SEARCH

    ADMIN -.->|Read-view| BOOKS
    ADMIN -.->|Read-view| PAY
    ADMIN -.->|Read-view| AUTH
```

> Dotted arrows denote synchronous narrow dependencies (compile-time Go interface import, Section 17.1); solid arrows denote asynchronous Outbox-based data flow (no compile-time Go import, Appendix B's existing note applies identically here).

---

## 71. Explicit Layer Dependency Rules

> **Addendum scope note:** This section consolidates and makes machine-checkable the layer dependency rules already stated in Sections 8 (Backend Philosophy, Positions 2–3), 16.2, 20 (Domain Layer), 21 (Application Layer), 22 (Infrastructure Layer), 23 (Interface Layer), and 58.1–58.3. No new rule is introduced; this section restates existing rules as explicit, numbered, individually-testable constraints to support static-analysis tooling (Section 58.4) and code review (Section 60.1).

### 71.1 Rule Catalog

| Rule ID | Rule | Source Section(s) | Enforcement |
|---|---|---|---|
| LDR-01 | `domain` packages import only the Go standard library, or another module's `domain` package where a documented shared value type is required | Section 8 (Position 2), Section 16.2 | Code review; candidate for static lint (Section 58.4) |
| LDR-02 | `domain` packages contain zero imports of `application`, `infrastructure`, `interfaces`, or any `net/http`-adjacent package | Section 8 (Position 2) | Code review; candidate for static lint |
| LDR-03 | `application` packages import their own module's `domain` package directly | Section 16.2 | Code review |
| LDR-04 | `application` packages import `shared/events` and `shared/database` interfaces only (`EventPublisher`, `TransactionManager`), never a concrete Redis/Postgres driver type | Section 19.1, Section 16.2 | Code review |
| LDR-05 | `application` packages declare their own repository interfaces; they never import `infrastructure` packages directly, including their own module's `infrastructure` package | Section 16.2, Section 21.3 | Code review; the binding occurs exclusively in `bootstrap/` (Section 24) |
| LDR-06 | `application` packages may import another module's `application` **interface** type only when the dependency is listed as `Sync (narrow)` in the Inter-Module Dependency Matrix (Section 70.2) | Section 17.1, Section 58.2 | Code review against Section 70.2's matrix; any new synchronous dependency requires updating Section 70.2 |
| LDR-07 | `infrastructure` packages import their own module's `domain` package (to construct/hydrate domain types from rows) | Section 16.2, Section 22.1 | Code review |
| LDR-08 | `infrastructure` packages never import `application` or `interfaces` packages, in any module | Section 16.2, Section 58.1 | Code review; candidate for static lint |
| LDR-09 | `interfaces` packages import their own module's `application` **interface** type, never the `application` implementation struct or the `infrastructure` package | Section 16.2, Section 23.1, Section 27.1 | Code review; candidate for static lint |
| LDR-10 | `interfaces` packages may reference `domain` value object types (e.g., `Money`) inside DTOs only where the value object carries no behavior beyond construction validation; `interfaces` never calls a `domain` service method or Aggregate Root mutator directly | Section 16.2, Section 28.2 | Code review |
| LDR-11 | `shared/*` packages never import any `internal/modules/*` package, in either direction | Section 19, Section 58.3 | Code review; candidate for static lint — violation would constitute a Layering Conflict per Master Prompt Section 49.2 |
| LDR-12 | No module's `domain`, `application`, or `infrastructure` package imports another module's `domain` or `infrastructure` package, under any circumstance | Section 58.2 | Code review; candidate for static lint |
| LDR-13 | `bootstrap/` is the only package permitted to import concrete `application` implementation structs and concrete `infrastructure` implementation structs across the entire codebase | Section 24.1, Section 24.3 | Code review |
| LDR-14 | A cross-module asynchronous relationship (event publish/consume) introduces no compile-time Go import between the two modules' packages — the relationship exists only through the `shared.outbox_events` table and Redis Streams (data-plane coupling, not code-plane coupling) | Section 36.1, Appendix B (Section 67) | Code review; this is the rule that LDR-12 exists to protect against being silently bypassed via a "just this once" direct import |

### 71.2 Layer Dependency Enforcement Flow

This diagram shows how Rule LDR-01 through LDR-14 are intended to be checked once static-analysis tooling is adopted (Section 58.4, ADR-CANDIDATE-009), positioned alongside the existing manual code-review gate that is the current, authoritative enforcement mechanism for these rules.

```mermaid
flowchart TD
    A[Pull Request opened] --> B[CI: golangci-lint, Section 56.1]
    B --> C{Dependency-direction lint tool adopted?\nSection 58.4 — currently a Placeholder}
    C -- Not yet adopted --> D[Manual code review against\nRule Catalog, Section 71.1]
    C -- Adopted, per future ADR-CANDIDATE-009 --> E[Automated check against LDR-01..LDR-14]
    D --> F{All rules satisfied?}
    E --> F
    F -- Yes --> G[Proceed to remaining Review Checklist items, Section 60]
    F -- No --> H[Block merge; cite specific violated Rule ID]
```

### 71.3 Worked Example: Why `forest` Cannot Import `books`

To make Rule LDR-12 concrete, the following illustrates the violation it prevents, using the cross-module relationship already shown in Section 69.4's sequence diagram and Appendix B's dependency diagram.

**Prohibited (hypothetical, not present in the codebase):**

```go
// internal/modules/forest/application/service_impl.go
// VIOLATION of LDR-12 — illustrative only, not actual NIBLAN code
import "github.com/niblan/backend/internal/modules/books/domain"

func (s *forestServiceImpl) HandleChapterRead(book *bookdomain.Book) { /* ... */ }
```

This is prohibited because it creates a compile-time dependency from `forest` on `books`, which is precisely the coupling the Outbox Pattern (Section 38, NIBLAN-DBA-SPEC-001 Section 16.3) exists to eliminate — `books` could never be extracted as an independent service (Section 62.1's Future Evolution roadmap) while `forest` holds a direct Go import on its internal domain types.

**Correct (per LDR-14, matching Section 69.4):**

```go
// internal/modules/forest/application/service.go
// CORRECT — forest depends only on its own domain types and the shared event payload
func (s *forestServiceImpl) AwardKnowledgeScoreForChapterRead(ctx context.Context, payload events.ChapterReadPayload) error {
    // payload is a shared/events DTO, decoded from the Outbox event —
    // not a books.domain.Book type. No import of internal/modules/books exists anywhere
    // in the forest module.
}
```

---

---

*End of NIBLAN Backend Engineering Architecture Specification v1.1.0 (Draft).*

*This document is Tier 4 in the Source of Truth Hierarchy (Master Prompt Section 50), constrained by NIBLAN-SAD-001 (Tier 2) and NIBLAN-DBA-SPEC-001 (Tier 3), and itself constrains the Frontend Architecture (Tier 5), Module Specifications (Tier 6), API Reference (Tier 7), and Deployment Documentation (Tier 8) yet to be written. Sections 68–71 were appended under Revision 1.1.0 (Section 2) as a non-destructive enrichment; Sections 1–67 are unmodified from Revision 1.0.0.*
