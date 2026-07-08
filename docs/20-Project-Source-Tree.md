# NIBLAN Project Source Tree & Implementation Blueprint

**Document Type:** Implementation Blueprint & Source Tree  
**Version:** 2.0.0  
**Status:** Frozen  
**Classification:** Internal — Engineering Confidential

---

## 1. Document Control

| Field | Value |
|---|---|
| Document Title | NIBLAN Project Source Tree & Implementation Blueprint |
| Document Code | NIBLAN-PROJECT-001 |
| Version | 2.0.0 |
| Owner | Principal Software Architect |
| Audience | All Engineering Teams, DevOps, QA, Product |
| Related Documents | All 19 preceding architecture documents |
| Storage Location | `docs/20-Project-Source-Tree.md` |

---

## 2. Revision History

### Publisher Profile vs User Profile (M-001)

**Canonical Rule:** `users.profiles` is the single source of truth for all user display information (name, avatar, bio, language). `creator_profiles` (or `publisher_profiles`) **only extends** `users.profiles` with creator-specific fields — it never duplicates base profile data.

| Table | Owned By | Fields |
|---|---|---|
| `users.profiles` | Users module | `display_name`, `avatar_url`, `bio`, `language`, `timezone` |
| `creator_profiles` | Content Creation module | `creator_bio`, `verified_since`, `total_creations`, `follower_count`, `revenue_total` |

**Data Flow:** `creator_profiles.account_id` → FK → `users.profiles.account_id`. On read, the API joins `users.profiles` + `creator_profiles` to return a unified view. On write, base profile fields are routed to `users.ProfileService`; creator fields are routed to `creator.CreatorProfileService`.

**No Duplicate Storage:** `creator_profiles` MUST NOT store `display_name`, `avatar_url`, or `bio`. If a user updates their profile, the change is reflected in all contexts immediately via `users.profiles`.


| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 1.0.0 | 2026-07-06 | Principal Software Architect | Initial blueprint |
| 2.0.0 | 2026-07-06 | Principal Software Architect | Complete production audit. Expanded all modules with enterprise-grade structure. Added missing business modules (Posts, Publisher Profiles, Content Visibility, etc.). Added full frontend architecture with layers. Expanded AI Service with agents, memory, providers. Added complete infrastructure, testing, design system, and dev experience. Added Platform Seasons vs Content Waves separation. |

---

## 3. Document Generation Notes

This document synthesizes every approved module specification (Tiers 2–6) into a complete, implementation-ready source tree and roadmap. It defines *where* every component lives, *what* it is responsible for, and *when* it should be built.

**Audit Summary:** This document represents a complete architectural audit of NIBLAN's codebase. Every capability, feature, workflow, module, subsystem, architecture decision, and business rule from Documents 00–19 has a corresponding place in the source tree. No architectural capability is missing. The blueprint is detailed enough that developers can begin implementing files immediately with almost no architectural decisions left to make.

No code is generated here. This is a blueprint for code.

---

## 4. Implementation Philosophy

- **Capability-First:** Modules are organized by business capability, not by technology layer.
- **Clear Boundaries:** No module accesses another module's database tables directly.
- **Event-Driven:** Cross-module communication flows through `shared.outbox_events` and domain events.
- **Testable:** Every layer is interface-driven and mockable.
- **Scalable:** The tree reflects the modular monolith structure, with clear paths for future extraction.
- **Production-Ready:** Every module includes handlers, DTOs, repositories, workers, consumers, and events.

---

## 5. Project Tree: Backend (Go)

### 5.1 Root Directory

```text
NIBLAN/
├── apps/
│   ├── backend/                     # Go modular monolith
│   │   ├── cmd/                     # Entry points
│   │   │   ├── api/                 # REST & WebSocket server
│   │   │   │   └── main.go
│   │   │   ├── worker/              # Background job worker
│   │   │   │   └── main.go
│   │   │   ├── migrate/             # Database migration runner
│   │   │   │   └── main.go
│   │   │   ├── seeder/              # Data seed runner (dev only)
│   │   │   │   └── main.go
│   │   │   └── tools/               # CLI tools
│   │   │       └── main.go
│   │   ├── internal/                # Private application code
│   │   │   ├── bootstrap/           # Dependency injection wiring
│   │   │   │   ├── api.go
│   │   │   │   ├── worker.go
│   │   │   │   ├── migrate.go
│   │   │   │   └── test.go
│   │   │   ├── config/              # Configuration loading
│   │   │   │   ├── config.go
│   │   │   │   ├── loader.go
│   │   │   │   └── profiles/        # Environment profiles
│   │   │   │       ├── development.yaml
│   │   │   │       ├── staging.yaml
│   │   │   │       └── production.yaml
│   │   │   ├── modules/             # Domain modules
│   │   │   │   ├── auth/            # Authentication & Identity
│   │   │   │   ├── users/           # User Profiles & Social Graph
│   │   │   │   ├── posts/           # User Profile Posts (NEW)
│   │   │   │   ├── creator_profiles/# Publisher Profiles (NEW)
│   │   │   │   ├── creator_tools/   # Publishing Dashboard & Tools (NEW)
│   │   │   │   ├── content_visibility/ # Content Privacy & Visibility (NEW)
│   │   │   │   ├── content_permissions/ # Content Permissions (NEW)
│   │   │   │   ├── books/           # Books Catalog & Reading
│   │   │   │   ├── articles/        # Articles & Comments
│   │   │   │   ├── podcasts/        # Podcasts & Transcripts
│   │   │   │   ├── reading_rooms/   # Live Collaborative Spaces
│   │   │   │   ├── media/           # Media Upload & Management (NEW)
│   │   │   │   ├── uploads/         # File Uploads (NEW)
│   │   │   │   ├── drafts/          # Draft Management (NEW)
│   │   │   │   ├── publishing/      # Publishing Pipeline (NEW)
│   │   │   │   ├── ai/              # AI System (Go client layer)
│   │   │   │   ├── forest/          # Knowledge Forest, Knowledge Score
│   │   │   │   ├── achievements/    # Achievements (standalone)
│   │   │   │   ├── leaderboards/    # Leaderboards (standalone)
│   │   │   │   ├── tournaments/     # Educational Competitions
│   │   │   │   ├── seasons/         # Platform Seasons (NEW)
│   │   │   │   ├── content_waves/ # Content Waves (NEW - distinct)
│   │   │   │   ├── calendar/        # Content Calendar (NEW)
│   │   │   │   ├── taxonomy/        # Knowledge Categories/Taxonomy (NEW)
│   │   │   │   ├── localization/    # Localization & Translations (NEW)
│   │   │   │   ├── search/          # Search & Discovery Orchestration
│   │   │   │   ├── recommendation/  # Recommendation Engine (NEW)
│   │   │   │   ├── discovery/       # Discovery & Exploration (NEW)
│   │   │   │   ├── notifications/   # Notifications & Communication
│   │   │   │   ├── payments/        # Payments & Subscriptions
│   │   │   │   ├── analytics/       # Analytics & Reporting (NEW)
│   │   │   │   ├── reporting/       # Reporting (NEW)
│   │   │   │   ├── badges/          # Badges System (NEW)
│   │   │   │   ├── gamification/    # Anti-Gamification (NEW)
│   │   │   │   ├── moderation/      # Moderation (NEW)
│   │   │   │   └── admin/           # Administration & System
│   │   │   └── shared/              # Shared kernel
│   │   │       ├── middleware/      # HTTP middleware
│   │   │       ├── errors/          # Error handling
│   │   │       ├── events/          # Event system & Outbox
│   │   │       ├── database/        # Database connections
│   │   │       ├── cache/           # Redis client
│   │   │       ├── logger/          # Structured logging
│   │   │       ├── tracing/         # OpenTelemetry
│   │   │       ├── metrics/         # Prometheus metrics
│   │   │       ├── health/          # Health checks
│   │   │       ├── pagination/      # Pagination utilities
│   │   │       ├── validation/      # Request validation
│   │   │       ├── response/        # API response envelope
│   │   │       ├── feature_flags/   # Feature flag system (NEW)
│   │   │       ├── circuit_breaker/ # Circuit breaker (NEW)
│   │   │       ├── retry/           # Retry policies (NEW)
│   │   │       ├── idempotency/     # Idempotency keys (NEW)
│   │   │       ├── scheduler/       # Distributed scheduler (NEW)
│   │   │       ├── clock/           # Time abstractions (NEW)
│   │   │       ├── audit/           # Audit logging (NEW)
│   │   │       ├── encryption/      # Encryption utilities (NEW)
│   │   │       ├── secrets/         # Secrets management (NEW)
│   │   │       ├── localization/    # Localization (NEW)
│   │   │       ├── permissions/     # Permission engine (NEW)
│   │   │       ├── storage/         # Storage abstraction (NEW)
│   │   │       ├── upload/          # File upload utilities (NEW)
│   │   │       ├── images/          # Image processing (NEW)
│   │   │       ├── email/           # Email templates (NEW)
│   │   │       ├── queue/           # Background queue (NEW)
│   │   │       ├── lock/            # Distributed locks (NEW)
│   │   │       └── testing/         # Test utilities (NEW)
│   │   ├── pkg/                     # Public libraries
│   │   │   ├── api/                 # API client libraries
│   │   │   └── models/              # Shared models
│   │   ├── migrations/              # SQL migration files
│   │   │   ├── auth/
│   │   │   ├── users/
│   │   │   ├── posts/
│   │   │   ├── books/
│   │   │   ├── articles/
│   │   │   ├── podcasts/
│   │   │   ├── reading_rooms/
│   │   │   ├── ai/
│   │   │   ├── forest/
│   │   │   ├── achievements/
│   │   │   ├── leaderboards/
│   │   │   ├── tournaments/
│   │   │   ├── seasons/
│   │   │   ├── content_waves/
│   │   │   ├── search/
│   │   │   ├── notifications/
│   │   │   ├── payments/
│   │   │   ├── analytics/
│   │   │   ├── moderation/
│   │   │   └── admin/
│   │   ├── scripts/                # Build & deployment scripts
│   │   ├── Dockerfile
│   │   ├── Dockerfile.dev
│   │   ├── go.mod
│   │   ├── go.sum
│   │   └── Makefile
│   ├── frontend/                    # Next.js web application
│   │   └── (detailed in Section 6)
│   └── ai-service/                  # Python FastAPI AI service
│       └── (detailed in Section 7)
├── infrastructure/                  # Kubernetes, Terraform, etc.
│   ├── kubernetes/                  # K8s manifests
│   │   ├── base/
│   │   │   ├── namespace.yaml
│   │   │   ├── ingress.yaml
│   │   │   ├── secrets.yaml
│   │   │   ├── configmap.yaml
│   │   │   ├── backend/
│   │   │   │   ├── deployment.yaml
│   │   │   │   ├── service.yaml
│   │   │   │   ├── hpa.yaml
│   │   │   │   └── pdb.yaml
│   │   │   ├── frontend/
│   │   │   │   ├── deployment.yaml
│   │   │   │   ├── service.yaml
│   │   │   │   └── hpa.yaml
│   │   │   ├── ai-service/
│   │   │   │   ├── deployment.yaml
│   │   │   │   ├── service.yaml
│   │   │   │   └── hpa.yaml
│   │   │   ├── postgres/
│   │   │   │   ├── statefulset.yaml
│   │   │   │   └── service.yaml
│   │   │   ├── redis/
│   │   │   │   ├── deployment.yaml
│   │   │   │   └── service.yaml
│   │   │   ├── opensearch/
│   │   │   │   ├── statefulset.yaml
│   │   │   │   └── service.yaml
│   │   │   ├── monitoring/
│   │   │   │   ├── prometheus.yaml
│   │   │   │   ├── grafana.yaml
│   │   │   │   └── opentelemetry.yaml
│   │   │   └── cert-manager/
│   │   │       ├── issuer.yaml
│   │   │       └── certificate.yaml
│   │   ├── overlays/
│   │   │   ├── dev/
│   │   │   │   ├── kustomization.yaml
│   │   │   │   ├── patches.yaml
│   │   │   │   └── replicas.yaml
│   │   │   ├── staging/
│   │   │   │   ├── kustomization.yaml
│   │   │   │   ├── patches.yaml
│   │   │   │   └── replicas.yaml
│   │   │   └── production/
│   │   │       ├── kustomization.yaml
│   │   │       ├── patches.yaml
│   │   │       └── replicas.yaml
│   │   └── helm/                    # Helm charts
│   │       ├── backend/
│   │       ├── frontend/
│   │       └── ai-service/
│   ├── terraform/                   # Infrastructure as Code
│   │   ├── modules/
│   │   │   ├── networking/
│   │   │   ├── database/
│   │   │   ├── redis/
│   │   │   ├── opensearch/
│   │   │   ├── kubernetes/
│   │   │   └── monitoring/
│   │   ├── environments/
│   │   │   ├── dev/
│   │   │   ├── staging/
│   │   │   └── production/
│   │   └── variables.tf
│   ├── docker/                     # Docker configurations
│   │   ├── docker-compose.yaml
│   │   ├── docker-compose.dev.yaml
│   │   └── docker-compose.test.yaml
│   └── scripts/                    # Infrastructure scripts
│       ├── deploy.sh
│       ├── backup.sh
│       ├── restore.sh
│       └── healthcheck.sh
├── configs/                        # Configuration files
│   ├── development/
│   │   ├── backend.yaml
│   │   ├── frontend.yaml
│   │   └── ai-service.yaml
│   ├── staging/
│   │   ├── backend.yaml
│   │   ├── frontend.yaml
│   │   └── ai-service.yaml
│   ├── production/
│   │   ├── backend.yaml
│   │   ├── frontend.yaml
│   │   └── ai-service.yaml
│   ├── .env.example
│   ├── feature_flags.yaml
│   └── secrets.yaml.example
├── tests/                          # Testing infrastructure
│   ├── unit/
│   │   ├── backend/
│   │   └── frontend/
│   ├── integration/
│   │   ├── backend/
│   │   └── frontend/
│   ├── e2e/
│   │   ├── specs/
│   │   └── fixtures/
│   ├── load/
│   │   ├── scripts/
│   │   └── reports/
│   ├── performance/
│   │   ├── scripts/
│   │   └── reports/
│   ├── contract/
│   │   ├── backend/
│   │   └── frontend/
│   ├── mocks/                      # Mock implementations
│   │   ├── backend/
│   │   └── frontend/
│   ├── factories/                  # Test factories
│   └── fixtures/                   # Test fixtures
├── docs/                           # Documentation
│   ├── architecture/               # Architecture docs (Documents 00-20)
│   ├── api/                        # API documentation
│   ├── guides/                     # Developer guides
│   ├── deployment/                 # Deployment guides
│   ├── operations/                 # Operations guides
│   └── runbooks/                   # Incident runbooks
├── scripts/                        # Development scripts
│   ├── setup/
│   │   ├── dev-environment.sh
│   │   └── pre-commit.sh
│   ├── codegen/
│   │   ├── generate-handlers.sh
│   │   ├── generate-mocks.sh
│   │   └── generate-types.sh
│   ├── lint/
│   │   ├── golangci-lint.sh
│   │   ├── eslint.sh
│   │   └── prettier.sh
│   └── tools/
│       ├── seed-database.sh
│       ├── reset-database.sh
│       └── run-migrations.sh
├── .github/                        # GitHub Actions
│   ├── workflows/
│   │   ├── ci.yaml
│   │   ├── cd.yaml
│   │   ├── security.yaml
│   │   ├── performance.yaml
│   │   └── docs.yaml
│   ├── CODEOWNERS
│   ├── dependabot.yaml
│   └── PULL_REQUEST_TEMPLATE.md
├── .golangci.yaml
├── .eslintrc.js
├── .prettierrc
├── .gitignore
├── .gitattributes
├── taskfile.yaml
├── Makefile
└── README.md
```

---

## 6. Detailed Backend Module Tree

### 6.1 `internal/modules/auth/`

**Purpose:** Credential lifecycle, sessions, MFA, and login security.

```text
modules/auth/
├── domain/
│   ├── account.go                   # Account aggregate root
│   ├── session.go                   # Session entity
│   ├── oauth_identity.go            # OAuth identity value object
│   ├── mfa.go                       # MFA value objects
│   ├── errors.go                    # Auth-specific domain errors
│   └── events.go                    # Domain events (user.registered, etc.)
├── application/
│   ├── service.go                   # AuthService interface
│   ├── service_impl.go              # AuthService implementation
│   ├── commands.go                  # Command DTOs (Login, Register, etc.)
│   ├── queries.go                   # Query DTOs (GetSession, etc.)
│   ├── repositories.go              # Repository interfaces
│   ├── token_service.go             # JWT token generation/validation
│   ├── session_service.go           # Session management
│   ├── mfa_service.go               # MFA verification
│   ├── oauth_service.go             # OAuth provider integration
│   ├── password_service.go          # Password hashing/verification
│   ├── rate_limit_service.go        # Login rate limiting
│   └── lockout_service.go           # Account lockout management
├── infrastructure/
│   ├── repository/
│   │   ├── account_repo.go          # PostgreSQL implementation
│   │   ├── session_repo.go          # PostgreSQL + Redis implementation
│   │   └── oauth_repo.go            # OAuth identity repository
│   ├── cache/
│   │   ├── session_cache.go         # Redis session cache
│   │   └── token_cache.go           # Token blacklist cache
│   ├── hasher/
│   │   └── argon2id.go              # Password hashing
│   ├── jwt/
│   │   ├── signer.go                # JWT signing
│   │   └── verifier.go              # JWT verification
│   ├── oauth/
│   │   ├── google.go                # Google OAuth client
│   │   ├── apple.go                 # Apple OAuth client
│   │   ├── facebook.go              # Facebook OAuth client
│   │   └── x.go                     # X/Twitter OAuth client
│   ├── mfa/
│   │   ├── totp.go                  # TOTP implementation
│   │   └── recovery.go              # Recovery codes
│   └── rate/
│       ├── limiter.go               # Rate limiting
│       └── lockout.go               # Account lockout
├── interfaces/
│   ├── handler/
│   │   ├── auth_handler.go          # HTTP handlers
│   │   ├── oauth_handler.go         # OAuth handlers
│   │   ├── mfa_handler.go           # MFA handlers
│   │   ├── session_handler.go       # Session management handlers
│   │   └── password_handler.go      # Password reset handlers
│   ├── dto/
│   │   ├── login_request.go
│   │   ├── login_response.go
│   │   ├── refresh_token_request.go
│   │   ├── register_request.go
│   │   ├── verify_email_request.go
│   │   ├── password_reset_request.go
│   │   ├── mfa_challenge_request.go
│   │   └── mfa_verify_request.go
│   ├── validators/
│   │   ├── login_validator.go
│   │   ├── register_validator.go
│   │   └── password_validator.go
│   └── routes.go                    # Route registration
├── consumers/
│   ├── account_suspended_consumer.go # Consumes account.suspended event
│   └── subscription_consumer.go      # Consumes subscription.activated
└── workers/
    ├── session_cleanup_worker.go    # Session expiry sweep
    ├── token_cleanup_worker.go      # Token cleanup
    └── audit_worker.go              # Audit log processing
```

---

### 6.2 `internal/modules/users/`

**Purpose:** Profiles, social graph, preferences, device tokens.

```text
modules/users/
├── domain/
│   ├── profile.go                   # Profile aggregate root
│   ├── follow.go                    # Follow entity
│   ├── block.go                     # Block entity
│   ├── device.go                    # Device entity
│   ├── preference.go                # User preferences value object
│   ├── role.go                      # Role entity (capability badges)
│   ├── account_role.go              # Account-role assignment
│   ├── errors.go                    # User-specific errors
│   └── events.go                    # Domain events
├── application/
│   ├── service.go                   # UserService interface
│   ├── service_impl.go              # UserService implementation
│   ├── profile_service.go           # Profile management
│   ├── social_service.go            # Follows/Blocks
│   ├── preference_service.go        # Preferences management
│   ├── device_service.go            # Device management
│   ├── role_service.go              # Role/capability management
│   ├── commands.go                  # Command DTOs
│   ├── queries.go                   # Query DTOs
│   └── repositories.go              # Repository interfaces
├── infrastructure/
│   ├── repository/
│   │   ├── profile_repo.go          # PostgreSQL implementation
│   │   ├── follow_repo.go
│   │   ├── block_repo.go
│   │   ├── device_repo.go
│   │   ├── preference_repo.go
│   │   └── role_repo.go
│   ├── cache/
│   │   ├── profile_cache.go         # Redis profile cache
│   │   └── social_cache.go          # Social graph cache
│   └── search/
│       └── profile_index.go         # Profile search indexing
├── interfaces/
│   ├── handler/
│   │   ├── profile_handler.go
│   │   ├── social_handler.go
│   │   ├── preference_handler.go
│   │   └── device_handler.go
│   ├── dto/
│   │   ├── profile_request.go
│   │   ├── profile_response.go
│   │   ├── follow_request.go
│   │   ├── preference_request.go
│   │   └── device_request.go
│   ├── validators/
│   │   ├── profile_validator.go
│   │   └── username_validator.go
│   └── routes.go
├── consumers/
│   ├── user_registered_consumer.go  # Consumes user.registered
│   └── account_suspended_consumer.go # Consumes account.suspended
└── workers/
    ├── device_cleanup_worker.go    # Clean stale devices
    └── profile_sync_worker.go      # Sync profile changes to search
```

---

### 6.3 `internal/modules/posts/`

**Purpose:** User profile posts (personal feed only — no global feed). Posts appear ONLY on the owner's profile. Creators may restrict profile posts to Followers Only.

```text
modules/posts/
├── domain/
│   ├── post.go                      # Post aggregate root
│   ├── post_visibility.go           # Visibility (public/followers-only)
│   ├── post_media.go                # Media attachments
│   ├── post_comment.go              # Comments on posts
│   ├── post_like.go                 # Likes on posts
│   ├── errors.go                    # Post-specific errors
│   └── events.go                    # Domain events (post.created, etc.)
├── application/
│   ├── service.go                   # PostService interface
│   ├── service_impl.go              # PostService implementation
│   ├── post_service.go              # Post CRUD
│   ├── visibility_service.go        # Visibility management
│   ├── comment_service.go           # Comments on posts
│   ├── like_service.go              # Likes on posts
│   ├── feed_service.go              # Profile feed generation
│   ├── commands.go                  # Command DTOs
│   ├── queries.go                   # Query DTOs
│   └── repositories.go              # Repository interfaces
├── infrastructure/
│   ├── repository/
│   │   ├── post_repo.go
│   │   ├── comment_repo.go
│   │   ├── like_repo.go
│   │   └── media_repo.go
│   ├── cache/
│   │   └── feed_cache.go            # Profile feed cache
│   └── search/
│       └── post_index.go            # Post search indexing (profile-scoped)
├── interfaces/
│   ├── handler/
│   │   ├── post_handler.go
│   │   ├── comment_handler.go
│   │   ├── like_handler.go
│   │   └── feed_handler.go          # Profile feed endpoint
│   ├── dto/
│   │   ├── post_request.go
│   │   ├── post_response.go
│   │   ├── comment_request.go
│   │   └── feed_response.go
│   ├── validators/
│   │   ├── post_validator.go
│   │   └── comment_validator.go
│   └── routes.go
├── consumers/
│   ├── user_registered_consumer.go  # Create initial profile feed
│   └── account_suspended_consumer.go # Hide posts on suspension
└── workers/
    ├── post_visibility_worker.go   # Update post visibility
    └── post_cleanup_worker.go      # Clean deleted posts
```

---

### 6.4 `internal/modules/creator_profiles/`

**Purpose:** Creator profiles — extended profile for content creators with analytics and tools.

```text
modules/creator_profiles/
├── domain/
│   ├── publisher_profile.go           # Creator profile aggregate root
│   ├── publisher_analytics.go         # Creator analytics value object
│   ├── creator_tier.go              # Creator tier/status
│   ├── errors.go                    # Creator-specific errors
│   └── events.go                    # Domain events
├── application/
│   ├── service.go                   # CreatorProfileService interface
│   ├── service_impl.go              # Implementation
│   ├── analytics_service.go         # Creator analytics
│   ├── tier_service.go              # Creator tier management
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── creator_profile_repo.go
│   │   └── creator_analytics_repo.go
│   └── cache/
│       └── creator_cache.go
├── interfaces/
│   ├── handler/
│   │   ├── creator_handler.go
│   │   └── analytics_handler.go
│   ├── dto/
│   │   ├── creator_request.go
│   │   ├── creator_response.go
│   │   └── analytics_response.go
│   └── routes.go
└── workers/
    └── creator_analytics_worker.go # Update creator analytics
```

---

### 6.5 `internal/modules/content_visibility/`

**Purpose:** Content privacy and visibility settings.

```text
modules/content_visibility/
├── domain/
│   ├── visibility.go                # Visibility aggregate root
│   ├── visibility_scope.go          # Scope (public/followers-only/private)
│   ├── errors.go
│   └── events.go
├── application/
│   ├── service.go                   # VisibilityService interface
│   ├── service_impl.go
│   ├── visibility_resolver.go       # Resolve visibility for requests
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   └── visibility_repo.go
│   └── cache/
│       └── visibility_cache.go
├── interfaces/
│   ├── handler/
│   │   └── visibility_handler.go
│   ├── dto/
│   │   ├── visibility_request.go
│   │   └── visibility_response.go
│   └── routes.go
└── consumers/
    └── content_visibility_consumer.go
```

---

### 6.6 `internal/modules/content_permissions/`

**Purpose:** Content permissions and access control.

```text
modules/content_permissions/
├── domain/
│   ├── permission.go                # Permission aggregate root
│   ├── permission_scope.go          # Scope definitions
│   ├── errors.go
│   └── events.go
├── application/
│   ├── service.go                   # PermissionService interface
│   ├── service_impl.go
│   ├── permission_evaluator.go      # Evaluate permissions
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   └── permission_repo.go
│   └── cache/
│       └── permission_cache.go
├── interfaces/
│   ├── handler/
│   │   └── permission_handler.go
│   ├── dto/
│   │   ├── permission_request.go
│   │   └── permission_response.go
│   └── routes.go
└── consumers/
    └── permission_audit_consumer.go
```

---

### 6.7 `internal/modules/followers/` — Consolidated into `users.SocialService` (C-003)

**Architecture Resolution (C-003):** The `followers/` module previously documented in this section duplicates the follow graph already owned by `users.SocialService` (see `users/follow.go` and `users/social_graph.go` in `NIBLAN-PROJECT-001` §6.2). The platform-wide follow graph is a single `users.*` schema concern (`users.follows`, `users.follower_counts`, `NIBLAN-DBA-SPEC-001` §20.4). No separate `modules/followers/` bounded context exists.

**Canonical implementation:** `docs/20-Project-Source-Tree.md` §6.2 `users.SocialService` and `users/follow.go`.

---

### 6.8 `internal/modules/books/`

**Purpose:** Book catalog, reading progress, annotations, reviews, favorites, collections.

```text
modules/books/
├── domain/
│   ├── book.go                      # Book aggregate root
│   ├── chapter.go                   # Chapter entity
│   ├── author.go                    # Author entity
│   ├── publisher.go                 # Publisher entity (NEW)
│   ├── edition.go                   # Edition entity (NEW)
│   ├── series.go                    # Series/Collection entity (NEW)
│   ├── book_file.go                 # Book file entity
│   ├── reading_progress.go          # ReadingProgress aggregate root
│   ├── reading_session.go           # Reading session entity (NEW)
│   ├── bookmark.go                  # Bookmark entity
│   ├── highlight.go                 # Highlight entity
│   ├── note.go                      # Note entity
│   ├── review.go                    # Review entity
│   ├── favorite.go                  # Favorite entity (renamed from like)
│   ├── collection.go                # User collection entity (NEW)
│   ├── reading_list.go              # Reading list entity (NEW)
│   ├── reading_history.go           # Reading history entity (NEW)
│   ├── errors.go                    # Book-specific errors
│   └── events.go                    # Domain events
├── application/
│   ├── service.go                   # BookService interface
│   ├── service_impl.go              # BookService implementation
│   ├── catalog_service.go           # Catalog management
│   ├── reading_service.go           # Reading progress
│   ├── reading_session_service.go   # Reading sessions (NEW)
│   ├── annotation_service.go        # Annotations
│   ├── review_service.go            # Reviews
│   ├── favorite_service.go          # Favorites (NEW)
│   ├── collection_service.go        # Collections (NEW)
│   ├── reading_list_service.go      # Reading lists (NEW)
│   ├── history_service.go           # Reading history (NEW)
│   ├── import_service.go            # Book imports (NEW)
│   ├── export_service.go            # Book exports (NEW)
│   ├── permission_service.go        # Permissions (NEW)
│   ├── moderation_service.go        # Moderation (NEW)
│   ├── analytics_service.go         # Analytics (NEW)
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── book_repo.go
│   │   ├── chapter_repo.go
│   │   ├── author_repo.go
│   │   ├── publisher_repo.go        # (NEW)
│   │   ├── edition_repo.go          # (NEW)
│   │   ├── series_repo.go           # (NEW)
│   │   ├── reading_progress_repo.go
│   │   ├── reading_session_repo.go  # (NEW)
│   │   ├── annotation_repo.go
│   │   ├── review_repo.go
│   │   ├── favorite_repo.go         # (NEW)
│   │   ├── collection_repo.go       # (NEW)
│   │   ├── reading_list_repo.go     # (NEW)
│   │   └── history_repo.go          # (NEW)
│   ├── cache/
│   │   ├── book_cache.go            # Redis cache for book metadata
│   │   ├── reading_cache.go         # Reading progress cache
│   │   └── catalog_cache.go         # Catalog cache
│   ├── parser/
│   │   ├── epub_parser.go           # EPUB ingestion
│   │   ├── pdf_parser.go            # PDF ingestion
│   │   └── mobi_parser.go           # MOBI ingestion
│   ├── storage/
│   │   └── book_storage.go          # Book file storage
│   └── search/
│       └── book_index.go            # Book search indexing
├── interfaces/
│   ├── handler/
│   │   ├── book_handler.go
│   │   ├── catalog_handler.go       # (NEW)
│   │   ├── reading_handler.go
│   │   ├── reading_session_handler.go # (NEW)
│   │   ├── annotation_handler.go
│   │   ├── review_handler.go
│   │   ├── favorite_handler.go      # (NEW)
│   │   ├── collection_handler.go    # (NEW)
│   │   ├── reading_list_handler.go  # (NEW)
│   │   ├── import_handler.go        # (NEW)
│   │   └── history_handler.go       # (NEW)
│   ├── dto/
│   │   ├── book_request.go
│   │   ├── book_response.go
│   │   ├── reading_progress_request.go
│   │   ├── reading_session_request.go # (NEW)
│   │   ├── highlight_request.go
│   │   ├── review_request.go
│   │   ├── favorite_request.go      # (NEW)
│   │   ├── collection_request.go    # (NEW)
│   │   └── history_response.go      # (NEW)
│   ├── validators/
│   │   ├── book_validator.go
│   │   └── reading_validator.go
│   └── routes.go
├── consumers/
│   ├── content_visibility_consumer.go # Visibility changes
│   └── permission_consumer.go        # Permission changes
└── workers/
    ├── book_parser_worker.go        # Consumes upload-complete webhook
    ├── trending_books_worker.go     # Updates mv_trending_books
    ├── reading_analytics_worker.go  # Reading analytics
    ├── reading_session_worker.go    # Session processing
    └── history_compaction_worker.go # History compaction
```

---

### 6.9 `internal/modules/articles/`

**Purpose:** Articles, comments, tags, categories, versioning, citations.

```text
modules/articles/
├── domain/
│   ├── article.go                   # Article aggregate root
│   ├── article_version.go           # Article version entity (NEW)
│   ├── comment.go                   # Comment entity
│   ├── tag.go                       # Tag entity
│   ├── category.go                  # Category entity
│   ├── citation.go                  # Citation entity (NEW)
│   ├── reference.go                 # Reference entity (NEW)
│   ├── publication.go               # Publication entity (NEW)
│   ├── errors.go
│   └── events.go                    # article.published, article.updated
├── application/
│   ├── service.go                   # ArticleService interface
│   ├── service_impl.go
│   ├── article_service.go           # Article CRUD
│   ├── version_service.go           # Version management (NEW)
│   ├── comment_service.go           # Comments
│   ├── tag_service.go               # Tags
│   ├── citation_service.go          # Citations (NEW)
│   ├── publication_service.go       # Publication management (NEW)
│   ├── moderation_service.go        # Moderation (NEW)
│   ├── analytics_service.go         # Analytics (NEW)
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── article_repo.go
│   │   ├── version_repo.go          # (NEW)
│   │   ├── comment_repo.go
│   │   ├── tag_repo.go
│   │   ├── category_repo.go
│   │   ├── citation_repo.go         # (NEW)
│   │   ├── reference_repo.go        # (NEW)
│   │   └── publication_repo.go      # (NEW)
│   ├── cache/
│   │   ├── article_cache.go
│   │   └── tag_cache.go
│   └── search/
│       └── article_index.go
├── interfaces/
│   ├── handler/
│   │   ├── article_handler.go
│   │   ├── version_handler.go       # (NEW)
│   │   ├── comment_handler.go
│   │   ├── tag_handler.go
│   │   ├── citation_handler.go      # (NEW)
│   │   └── publication_handler.go   # (NEW)
│   ├── dto/
│   │   ├── article_request.go
│   │   ├── article_response.go
│   │   ├── version_response.go      # (NEW)
│   │   ├── comment_request.go
│   │   ├── citation_request.go      # (NEW)
│   │   └── publication_request.go   # (NEW)
│   ├── validators/
│   └── routes.go
├── consumers/
│   └── content_visibility_consumer.go
└── workers/
    ├── article_index_worker.go
    ├── citation_index_worker.go     # (NEW)
    └── article_analytics_worker.go  # (NEW)
```

---

### 6.10 `internal/modules/podcasts/`

**Purpose:** Podcast shows, episodes, transcripts, listening progress, chapters, speakers.

```text
modules/podcasts/
├── domain/
│   ├── podcast.go                   # Podcast aggregate root
│   ├── series.go                    # Series entity (NEW)
│   ├── season.go                    # Season entity (NEW)
│   ├── episode.go                   # Episode entity
│   ├── episode_relationship.go      # Episode relationships (NEW)
│   ├── transcript.go                # Transcript entity
│   ├── transcript_segment.go        # Transcript segment entity
│   ├── chapter.go                   # Chapter entity (NEW)
│   ├── speaker.go                   # Speaker entity (NEW)
│   ├── episode_speaker.go           # Episode-speaker relationship (NEW)
│   ├── listening_progress.go        # Listening progress aggregate root
│   ├── playback_session.go          # Playback session (NEW)
│   ├── bookmark.go                  # Bookmark entity
│   ├── timestamp_note.go            # Timestamp note (NEW)
│   ├── favorite.go                  # Favorite entity
│   ├── playlist.go                  # Playlist entity (NEW)
│   ├── playlist_item.go             # Playlist item (NEW)
│   ├── listening_history.go         # Listening history (NEW)
│   ├── errors.go
│   └── events.go
├── application/
│   ├── service.go                   # PodcastService interface
│   ├── service_impl.go
│   ├── podcast_service.go           # Podcast CRUD
│   ├── series_service.go            # Series management (NEW)
│   ├── episode_service.go           # Episode management
│   ├── transcript_service.go        # Transcript management
│   ├── chapter_service.go           # Chapter management (NEW)
│   ├── speaker_service.go           # Speaker management (NEW)
│   ├── listening_service.go         # Listening progress
│   ├── playback_service.go          # Playback sessions (NEW)
│   ├── bookmark_service.go          # Bookmarks
│   ├── note_service.go              # Timestamp notes (NEW)
│   ├── favorite_service.go          # Favorites
│   ├── playlist_service.go          # Playlists (NEW)
│   ├── history_service.go           # Listening history (NEW)
│   ├── streaming_service.go         # Streaming URL generation
│   ├── offline_service.go           # Offline downloads (NEW)
│   ├── moderation_service.go        # Moderation (NEW)
│   ├── analytics_service.go         # Analytics (NEW)
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── podcast_repo.go
│   │   ├── series_repo.go           # (NEW)
│   │   ├── season_repo.go           # (NEW)
│   │   ├── episode_repo.go
│   │   ├── transcript_repo.go
│   │   ├── transcript_segment_repo.go
│   │   ├── chapter_repo.go          # (NEW)
│   │   ├── speaker_repo.go          # (NEW)
│   │   ├── episode_speaker_repo.go  # (NEW)
│   │   ├── listening_progress_repo.go
│   │   ├── playback_session_repo.go # (NEW)
│   │   ├── bookmark_repo.go
│   │   ├── note_repo.go             # (NEW)
│   │   ├── favorite_repo.go
│   │   ├── playlist_repo.go         # (NEW)
│   │   ├── playlist_item_repo.go    # (NEW)
│   │   └── history_repo.go          # (NEW)
│   ├── cache/
│   │   ├── podcast_cache.go
│   │   ├── episode_cache.go
│   │   └── listening_cache.go
│   ├── storage/
│   │   ├── audio_storage.go         # S3 presigned URLs
│   │   └── offline_storage.go       # Offline downloads (NEW)
│   ├── streaming/
│   │   ├── hls.go                   # HLS streaming (NEW)
│   │   └── dash.go                  # DASH streaming (NEW)
│   ├── processor/
│   │   ├── audio_processor.go       # Audio transcoding
│   │   ├── waveform_generator.go    # Waveform generation (NEW)
│   │   └── transcript_generator.go  # AI transcript generation (NEW)
│   └── search/
│       └── podcast_index.go
├── interfaces/
│   ├── handler/
│   │   ├── podcast_handler.go
│   │   ├── series_handler.go        # (NEW)
│   │   ├── episode_handler.go
│   │   ├── transcript_handler.go
│   │   ├── chapter_handler.go       # (NEW)
│   │   ├── playback_handler.go
│   │   ├── bookmark_handler.go
│   │   ├── note_handler.go          # (NEW)
│   │   ├── favorite_handler.go
│   │   ├── playlist_handler.go      # (NEW)
│   │   ├── history_handler.go       # (NEW)
│   │   ├── streaming_handler.go
│   │   └── offline_handler.go       # (NEW)
│   ├── dto/
│   │   ├── podcast_request.go
│   │   ├── podcast_response.go
│   │   ├── episode_request.go
│   │   ├── episode_response.go
│   │   ├── listening_progress_request.go
│   │   ├── bookmark_request.go
│   │   ├── note_request.go          # (NEW)
│   │   ├── playlist_request.go      # (NEW)
│   │   └── history_response.go      # (NEW)
│   ├── validators/
│   └── routes.go
├── consumers/
│   └── content_visibility_consumer.go
└── workers/
    ├── audio_processing_worker.go   # Transcoding, duration extraction
    ├── transcript_index_worker.go   # Index transcripts in OpenSearch
    ├── waveform_generator_worker.go # (NEW)
    ├── listening_analytics_worker.go # (NEW)
    └── offline_download_worker.go   # (NEW)
```

---

### 6.11 `internal/modules/reading_rooms/`

**Purpose:** Live collaborative spaces, membership, chat, presence, voice/video.

```text
modules/reading_rooms/
├── domain/
│   ├── room.go                      # Room aggregate root
│   ├── member.go                    # Member entity
│   ├── message.go                   # Message entity
│   ├── session.go                   # Session entity
│   ├── invitation.go                # Invitation entity
│   ├── presence.go                  # Presence value object
│   ├── voice_session.go             # Voice session (NEW)
│   ├── video_session.go             # Video session (NEW)
│   ├── shared_highlight.go          # Shared highlight (NEW)
│   ├── collaborative_note.go        # Collaborative note (NEW)
│   ├── poll.go                      # Poll entity (NEW)
│   ├── poll_response.go             # Poll response (NEW)
│   ├── announcement.go              # Announcement entity (NEW)
│   ├── moderation.go                # Moderation (NEW)
│   ├── errors.go
│   └── events.go                    # room.member_joined, etc.
├── application/
│   ├── service.go                   # RoomService interface
│   ├── service_impl.go
│   ├── room_service.go              # Room CRUD
│   ├── membership_service.go        # Membership management
│   ├── chat_service.go              # Chat messaging
│   ├── session_service.go           # Session management
│   ├── invitation_service.go        # Invitations
│   ├── presence_service.go          # Presence management
│   ├── voice_service.go             # Voice sessions (NEW)
│   ├── video_service.go             # Video sessions (NEW)
│   ├── collaboration_service.go     # Collaborative features (NEW)
│   ├── poll_service.go              # Polls (NEW)
│   ├── announcement_service.go      # Announcements (NEW)
│   ├── moderation_service.go        # Moderation (NEW)
│   ├── analytics_service.go         # Analytics (NEW)
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── room_repo.go
│   │   ├── member_repo.go
│   │   ├── message_repo.go
│   │   ├── session_repo.go
│   │   ├── invitation_repo.go
│   │   ├── presence_repo.go          # Redis-only
│   │   ├── voice_session_repo.go    # (NEW)
│   │   ├── video_session_repo.go    # (NEW)
│   │   ├── poll_repo.go             # (NEW)
│   │   ├── poll_response_repo.go    # (NEW)
│   │   └── announcement_repo.go     # (NEW)
│   ├── pubsub/
│   │   └── room_pubsub.go           # Redis Pub/Sub for real-time
│   ├── presence/
│   │   └── presence_manager.go      # Redis-based presence state
│   ├── voice/
│   │   ├── webrtc.go                # WebRTC integration (NEW)
│   │   └── rtc_provider.go          # RTC provider abstraction (NEW)
│   ├── video/
│   │   └── video_provider.go        # Video provider abstraction (NEW)
│   └── moderation/
│       └── moderation_queue.go      # Moderation queue (NEW)
├── interfaces/
│   ├── handler/
│   │   ├── room_handler.go          # REST endpoints
│   │   ├── ws_handler.go            # WebSocket handler
│   │   ├── voice_handler.go         # Voice endpoints (NEW)
│   │   ├── video_handler.go         # Video endpoints (NEW)
│   │   ├── collaboration_handler.go # (NEW)
│   │   ├── poll_handler.go          # (NEW)
│   │   └── moderation_handler.go    # (NEW)
│   ├── dto/
│   │   ├── room_request.go
│   │   ├── room_response.go
│   │   ├── message_request.go
│   │   ├── invitation_request.go
│   │   ├── poll_request.go          # (NEW)
│   │   └── voice_request.go         # (NEW)
│   ├── validators/
│   └── routes.go
├── consumers/
│   ├── book_consumer.go             # Consumes book updates
│   └── user_consumer.go             # Consumes user events
└── workers/
    ├── presence_cleanup_worker.go   # Clean stale presence data
    ├── session_cleanup_worker.go    # Clean ended sessions
    ├── moderation_queue_worker.go   # Process moderation queue (NEW)
    └── analytics_worker.go          # Room analytics (NEW)
```

---

### 6.12 `internal/modules/ai/`

**Purpose:** AI System — Go client layer, proxies to Python AI service.

```text
modules/ai/
├── domain/
│   ├── conversation.go              # Conversation aggregate root
│   ├── message.go                   # Message entity
│   ├── assistant.go                 # Assistant entity
│   ├── embedding.go                 # Embedding value object
│   ├── generated_content.go         # Generated content entity
│   ├── usage_log.go                 # Usage log entity
│   ├── feedback.go                  # Feedback entity
│   ├── tool_invocation.go           # Tool invocation (NEW)
│   ├── memory.go                    # Memory (NEW)
│   ├── prompt.go                    # Prompt (NEW)
│   ├── errors.go
│   └── events.go                    # ai.message_exchanged
├── application/
│   ├── service.go                   # AIService interface
│   ├── service_impl.go
│   ├── conversation_service.go      # Conversation management
│   ├── message_service.go           # Message handling
│   ├── assistant_service.go         # Assistant management
│   ├── embedding_service.go         # Embedding management
│   ├── generated_service.go         # Generated content caching
│   ├── usage_service.go             # Usage tracking
│   ├── quota_service.go             # Per-plan quota enforcement
│   ├── feedback_service.go          # Feedback handling
│   ├── memory_service.go            # Memory management (NEW)
│   ├── prompt_service.go            # Prompt management (NEW)
│   ├── tool_service.go              # Tool invocation (NEW)
│   ├── moderation_service.go        # Moderation (NEW)
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── conversation_repo.go
│   │   ├── message_repo.go
│   │   ├── assistant_repo.go
│   │   ├── embedding_repo.go
│   │   ├── generated_repo.go
│   │   ├── usage_repo.go
│   │   ├── feedback_repo.go
│   │   ├── memory_repo.go           # (NEW)
│   │   └── prompt_repo.go           # (NEW)
│   ├── client/
│   │   ├── ai_client.go             # HTTP client for Python FastAPI
│   │   ├── streaming_client.go      # SSE streaming client
│   │   └── websocket_client.go      # WebSocket client (NEW)
│   ├── cache/
│   │   ├── generated_cache.go       # ai.generated_content cache
│   │   └── embedding_cache.go       # Embedding cache (NEW)
│   ├── memory/
│   │   ├── short_term.go            # Short-term memory (NEW)
│   │   └── long_term.go             # Long-term memory (NEW)
│   └── moderation/
│       └── safety_filter.go         # Safety filtering (NEW)
├── interfaces/
│   ├── handler/
│   │   ├── conversation_handler.go
│   │   ├── assistant_handler.go
│   │   ├── chat_handler.go
│   │   ├── summary_handler.go
│   │   ├── quiz_handler.go
│   │   ├── embedding_handler.go
│   │   └── moderation_handler.go    # (NEW)
│   ├── dto/
│   │   ├── conversation_request.go
│   │   ├── conversation_response.go
│   │   ├── chat_request.go
│   │   ├── summary_request.go
│   │   ├── quiz_request.go
│   │   └── moderation_request.go    # (NEW)
│   ├── validators/
│   └── routes.go
├── consumers/
│   ├── content_embedding_consumer.go # Consumes content.published for embedding
│   ├── content_update_consumer.go   # Consumes content.updated (NEW)
│   └── moderation_consumer.go       # Consumes moderation events (NEW)
└── workers/
    ├── embedding_worker.go          # Process embeddings
    ├── memory_worker.go             # Memory management (NEW)
    ├── prompt_worker.go             # Prompt management (NEW)
    └── usage_compaction_worker.go   # Usage log compaction
```

---

### 6.13 `internal/modules/forest/`

**Purpose:** Knowledge Forest, Knowledge Score, Achievements (consumed by achievements module), Leaderboards (consumed by leaderboards module). **Physical co-location of schemas is a deployment detail; bounded contexts remain distinct.**

```text
modules/forest/
├── domain/
│   ├── knowledge_score.go           # Knowledge Score aggregate root
│   ├── knowledge_category.go        # Knowledge Category entity (forest.nodes)
│   ├── knowledge_tree.go            # Knowledge Tree entity (forest.trees)
│   ├── node_progress.go             # Node Progress entity
│   ├── milestone.go                 # Milestone entity
│   ├── ledger.go                    # Ledger entry (knowledge_forest.ledger)
│   ├── knowledge_projection.go      # Projection cache
│   ├── errors.go                    # Forest-specific errors
│   └── events.go                    # knowledge_forest.milestone_reached
├── application/
│   ├── score_service.go             # Knowledge Score management
│   ├── forest_service.go            # Forest visualization data
│   ├── category_service.go          # Category/taxonomy management
│   ├── tree_service.go              # Tree growth management
│   ├── ledger_service.go            # Ledger operations
│   ├── projection_service.go        # Projection updates
│   ├── decay_service.go             # Knowledge Decay (NEW)
│   ├── validation_service.go        # Knowledge Validation (NEW)
│   ├── analytics_service.go         # Analytics (NEW)
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── score_repo.go
│   │   ├── category_repo.go
│   │   ├── tree_repo.go
│   │   ├── node_progress_repo.go
│   │   ├── ledger_repo.go
│   │   ├── projection_repo.go
│   │   └── milestone_repo.go
│   ├── cache/
│   │   ├── score_cache.go
│   │   └── forest_cache.go
│   └── search/
│       └── forest_index.go
├── interfaces/
│   ├── handler/
│   │   ├── forest_handler.go
│   │   ├── score_handler.go
│   │   ├── category_handler.go
│   │   └── analytics_handler.go      # (NEW)
│   ├── dto/
│   │   ├── forest_response.go
│   │   ├── score_response.go
│   │   ├── category_request.go
│   │   └── analytics_response.go     # (NEW)
│   ├── validators/
│   └── routes.go
├── consumers/
│   ├── content_consumers.go         # content.chapter_read → award Knowledge Score
│   ├── competition_consumer.go      # competition.tournament_completed
│   ├── ai_consumer.go               # ai.message_exchanged
│   ├── reading_rooms_consumer.go    # reading_rooms.session_participated
│   └── achievement_consumer.go      # achievement.unlocked (for KS award)
└── workers/
    ├── score_award_worker.go        # Process score awards
    ├── forest_growth_worker.go      # Update forest growth
    ├── decay_evaluation_worker.go   # Knowledge Decay evaluation (NEW)
    ├── validation_worker.go         # Knowledge Validation (NEW)
    └── projection_refresh_worker.go # Refresh projections
```

---

### 6.14 `internal/modules/achievements/`

**Purpose:** Achievements — recognition-only, never grants Knowledge Score.

```text
modules/achievements/
├── domain/
│   ├── achievement.go               # Achievement aggregate root
│   ├── account_achievement.go       # Account achievement entity
│   ├── achievement_criteria.go      # Criteria value object
│   ├── badge.go                     # Badge presentation (NEW)
│   ├── category.go                  # Achievement category (NEW)
│   ├── tier.go                      # Achievement tier (NEW)
│   ├── errors.go
│   └── events.go                    # achievement.unlocked
├── application/
│   ├── service.go                   # AchievementService interface
│   ├── service_impl.go
│   ├── achievement_service.go       # Achievement CRUD
│   ├── evaluation_service.go        # Evaluation logic
│   ├── unlock_service.go            # Unlock management
│   ├── criteria_evaluator.go        # Criteria evaluation
│   ├── badge_service.go             # Badge management (NEW)
│   ├── collection_service.go        # Collection management (NEW)
│   ├── visibility_service.go        # Visibility management (NEW)
│   ├── revocation_service.go        # Revocation (NEW)
│   ├── analytics_service.go         # Analytics (NEW)
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── achievement_repo.go
│   │   ├── account_achievement_repo.go
│   │   ├── badge_repo.go            # (NEW)
│   │   ├── category_repo.go         # (NEW)
│   │   └── tier_repo.go             # (NEW)
│   ├── cache/
│   │   ├── achievement_cache.go
│   │   └── unlock_cache.go
│   └── search/
│       └── achievement_index.go
├── interfaces/
│   ├── handler/
│   │   ├── achievement_handler.go
│   │   ├── unlock_handler.go
│   │   ├── badge_handler.go         # (NEW)
│   │   ├── collection_handler.go    # (NEW)
│   │   └── revocation_handler.go    # (NEW)
│   ├── dto/
│   │   ├── achievement_request.go
│   │   ├── achievement_response.go
│   │   ├── unlock_request.go
│   │   ├── badge_response.go        # (NEW)
│   │   └── revocation_request.go    # (NEW)
│   ├── validators/
│   └── routes.go
├── consumers/
│   ├── content_consumers.go         # content.chapter_read → evaluate achievements
│   ├── competition_consumer.go      # competition.tournament_completed
│   ├── ai_consumer.go               # ai.message_exchanged
│   ├── reading_rooms_consumer.go    # reading_rooms.session_participated
│   └── season_consumer.go           # season.completed
└── workers/
    ├── evaluation_worker.go         # Evaluate achievements
    ├── unlock_worker.go             # Process unlocks
    ├── revocation_worker.go         # Process revocations (NEW)
    └── notification_worker.go       # Achievement notifications
```

---

### 6.15 `internal/modules/leaderboards/`

**Purpose:** Leaderboards — derived from Knowledge Score, never calculates its own metric.

```text
modules/leaderboards/
├── domain/
│   ├── leaderboard.go               # Leaderboard aggregate root
│   ├── entry.go                     # Leaderboard entry entity
│   ├── scope.go                     # Scope value object
│   ├── period.go                    # Period value object
│   ├── ranking.go                   # Ranking value object
│   ├── tie_breaker.go               # Tie-breaking (NEW)
│   ├── errors.go
│   └── events.go                    # leaderboard.ranking_updated
├── application/
│   ├── service.go                   # LeaderboardService interface
│   ├── service_impl.go
│   ├── ranking_service.go           # Ranking calculation
│   ├── snapshot_service.go          # Snapshot generation
│   ├── query_service.go             # Leaderboard queries
│   ├── visibility_service.go        # Visibility control (NEW)
│   ├── tie_breaker_service.go       # Tie-breaking (NEW)
│   ├── historical_service.go        # Historical leaderboards (NEW)
│   ├── analytics_service.go         # Analytics (NEW)
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── leaderboard_repo.go
│   │   ├── entry_repo.go
│   │   └── historical_entry_repo.go # (NEW)
│   ├── cache/
│   │   └── leaderboard_cache.go     # Redis ZSET for real-time rankings
│   └── search/
│       └── leaderboard_index.go
├── interfaces/
│   ├── handler/
│   │   ├── leaderboard_handler.go
│   │   ├── ranking_handler.go
│   │   ├── historical_handler.go    # (NEW)
│   │   └── visibility_handler.go    # (NEW)
│   ├── dto/
│   │   ├── leaderboard_request.go
│   │   ├── leaderboard_response.go
│   │   ├── ranking_response.go
│   │   └── historical_response.go   # (NEW)
│   ├── validators/
│   └── routes.go
├── consumers/
│   ├── forest_consumer.go           # Consumes Knowledge Score updates
│   └── competition_consumer.go      # competition.tournament_completed
└── workers/
    ├── snapshot_worker.go           # Daily leaderboard snapshot
    ├── ranking_worker.go            # Ranking updates
    └── historical_compaction_worker.go # Historical compaction (NEW)
```

---

### 6.16 `internal/modules/tournaments/`

**Purpose:** Educational Competitions — structured knowledge demonstration.

```text
modules/tournaments/
├── domain/
│   ├── tournament.go                # Tournament aggregate root
│   ├── round.go                     # Round entity
│   ├── match.go                     # Match entity
│   ├── participant.go               # Participant entity
│   ├── result.go                    # Result entity
│   ├── bracket.go                   # Bracket value object (NEW)
│   ├── division.go                  # Division entity (NEW)
│   ├── title.go                     # Title entity (NEW)
│   ├── question_bank.go             # Question bank reference (NEW)
│   ├── match_question.go            # Match question (NEW)
│   ├── match_answer.go              # Match answer (NEW)
│   ├── appeal.go                    # Appeal entity (NEW)
│   ├── review.go                    # Review entity (NEW)
│   ├── spectator.go                 # Spectator mode (NEW)
│   ├── errors.go
│   └── events.go                    # competition.tournament_completed
├── application/
│   ├── service.go                   # TournamentService interface
│   ├── service_impl.go
│   ├── tournament_service.go        # Tournament CRUD
│   ├── bracket_service.go           # Bracket generation
│   ├── matchmaking_service.go       # Matchmaking
│   ├── match_service.go             # Match management
│   ├── result_service.go            # Results
│   ├── participant_service.go       # Participant management
│   ├── division_service.go          # Division management (NEW)
│   ├── title_service.go             # Title management (NEW)
│   ├── question_service.go          # Question management (NEW)
│   ├── appeal_service.go            # Appeals (NEW)
│   ├── review_service.go            # Match review (NEW)
│   ├── spectator_service.go         # Spectator mode (NEW)
│   ├── moderation_service.go        # Moderation (NEW)
│   ├── analytics_service.go         # Analytics (NEW)
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── tournament_repo.go
│   │   ├── round_repo.go
│   │   ├── match_repo.go
│   │   ├── participant_repo.go
│   │   ├── result_repo.go
│   │   ├── division_repo.go         # (NEW)
│   │   ├── title_repo.go            # (NEW)
│   │   ├── question_repo.go         # (NEW)
│   │   ├── answer_repo.go           # (NEW)
│   │   ├── appeal_repo.go           # (NEW)
│   │   └── review_repo.go           # (NEW)
│   ├── cache/
│   │   ├── tournament_cache.go
│   │   ├── bracket_cache.go
│   │   └── matchmaking_cache.go
│   ├── matchmaking/
│   │   ├── elo.go                   # ELO-based matching (NEW)
│   │   └── glicko.go                # Glicko-based matching (NEW)
│   └── search/
│       └── tournament_index.go
├── interfaces/
│   ├── handler/
│   │   ├── tournament_handler.go
│   │   ├── match_handler.go
│   │   ├── bracket_handler.go
│   │   ├── title_handler.go         # (NEW)
│   │   ├── appeal_handler.go        # (NEW)
│   │   └── spectator_handler.go     # (NEW)
│   ├── dto/
│   │   ├── tournament_request.go
│   │   ├── tournament_response.go
│   │   ├── match_request.go
│   │   ├── title_request.go         # (NEW)
│   │   ├── appeal_request.go        # (NEW)
│   │   └── spectator_request.go     # (NEW)
│   ├── validators/
│   └── routes.go
├── consumers/
│   ├── season_consumer.go           # Season phase changes
│   └── question_bank_consumer.go    # Question bank updates (NEW)
└── workers/
    ├── tournament_reset_worker.go   # Daily tournament state transitions
    ├── matchmaking_worker.go        # Process matchmaking
    ├── bracket_generation_worker.go # Generate brackets
    ├── appeal_review_worker.go      # Appeal reviews (NEW)
    └── result_publishing_worker.go  # Publish results (NEW)
```

---

### 6.17 `internal/modules/seasons/`

**Purpose:** Platform Seasons — temporal educational orchestration.

```text
modules/seasons/
├── domain/
│   ├── season.go                    # Season aggregate root
│   ├── manifest.go                  # Season manifest entity
│   ├── calendar.go                  # Educational calendar entity
│   ├── continuity.go                # Learning continuity aggregate root
│   ├── freeze_token.go              # Freeze token entity
│   ├── reward.go                    # Season reward entity (NEW)
│   ├── title.go                     # Season title entity (NEW)
│   ├── phase.go                     # Calendar phase value object
│   ├── status.go                    # Season status value object
│   ├── errors.go
│   └── events.go                    # season.activated, season.completed
├── application/
│   ├── service.go                   # SeasonService interface
│   ├── service_impl.go
│   ├── season_service.go            # Season management
│   ├── manifest_service.go          # Manifest management
│   ├── calendar_service.go          # Calendar orchestration
│   ├── continuity_service.go        # Learning continuity
│   ├── freeze_service.go            # Freeze token management
│   ├── reward_service.go            # Reward management (NEW)
│   ├── title_service.go             # Title management (NEW)
│   ├── phase_transition_service.go  # Phase transitions (NEW)
│   ├── archive_service.go           # Season archive (NEW)
│   ├── analytics_service.go         # Analytics (NEW)
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── season_repo.go
│   │   ├── manifest_repo.go
│   │   ├── calendar_repo.go
│   │   ├── continuity_repo.go
│   │   ├── freeze_token_repo.go
│   │   ├── reward_repo.go           # (NEW)
│   │   └── title_repo.go            # (NEW)
│   ├── cache/
│   │   ├── season_cache.go
│   │   └── continuity_cache.go
│   └── scheduler/
│       └── phase_scheduler.go       # Phase transition scheduling (NEW)
├── interfaces/
│   ├── handler/
│   │   ├── season_handler.go
│   │   ├── continuity_handler.go
│   │   ├── freeze_handler.go
│   │   ├── reward_handler.go        # (NEW)
│   │   ├── title_handler.go         # (NEW)
│   │   └── archive_handler.go       # (NEW)
│   ├── dto/
│   │   ├── season_request.go
│   │   ├── season_response.go
│   │   ├── continuity_request.go
│   │   ├── freeze_request.go
│   │   ├── reward_response.go       # (NEW)
│   │   └── archive_response.go      # (NEW)
│   ├── validators/
│   └── routes.go
├── consumers/
│   ├── activity_consumer.go         # Consumes content events → advance continuity
│   ├── competition_consumer.go      # Competition events
│   └── content_consumer.go          # Content events
└── workers/
    ├── calendar_transition_worker.go # Phase transitions
    ├── freeze_expiry_worker.go      # Expire unused tokens
    ├── continuity_evaluation_worker.go # Continuity evaluation
    ├── season_archive_worker.go     # Season archiving (NEW)
    └── reward_distribution_worker.go # Reward distribution (NEW)
```

---

### 6.18 `internal/modules/content_waves/`

**Purpose:** Content Waves — classification of creative works for discovery. **Distinct from Platform Seasons.**

```text
modules/content_waves/
├── domain/
│   ├── content_season.go            # Content Season aggregate root
│   ├── content_season_item.go       # Content season item (NEW)
│   ├── content_season_theme.go      # Theme (NEW)
│   ├── content_season_campaign.go   # Campaign (NEW)
│   ├── errors.go
│   └── events.go                    # content_season.created, etc.
├── application/
│   ├── service.go                   # ContentSeasonService interface
│   ├── service_impl.go
│   ├── season_service.go            # Content season CRUD
│   ├── item_service.go              # Item management (NEW)
│   ├── theme_service.go             # Theme management (NEW)
│   ├── campaign_service.go          # Campaign management (NEW)
│   ├── discovery_service.go         # Discovery integration (NEW)
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── season_repo.go
│   │   ├── item_repo.go             # (NEW)
│   │   ├── theme_repo.go            # (NEW)
│   │   └── campaign_repo.go         # (NEW)
│   └── cache/
│       └── season_cache.go
├── interfaces/
│   ├── handler/
│   │   ├── season_handler.go
│   │   ├── item_handler.go          # (NEW)
│   │   ├── theme_handler.go         # (NEW)
│   │   └── campaign_handler.go      # (NEW)
│   ├── dto/
│   │   ├── season_request.go
│   │   ├── season_response.go
│   │   ├── item_request.go          # (NEW)
│   │   └── campaign_request.go      # (NEW)
│   ├── validators/
│   └── routes.go
├── consumers/
│   ├── content_consumer.go          # Content published events
│   └── discovery_consumer.go        # Discovery events
└── workers/
    ├── season_item_index_worker.go  # Index season items
    └── campaign_worker.go           # Campaign processing (NEW)
```

---

### 6.19 `internal/modules/search/`

**Purpose:** Search & Discovery Orchestration — Ranking, Recommendations, Trending, Personalization.

```text
modules/search/
├── domain/
│   ├── index.go                     # Search index aggregate root
│   ├── query.go                     # Search query value object
│   ├── result.go                    # Search result value object
│   ├── facet.go                     # Search facet (NEW)
│   ├── suggestion.go                # Search suggestion (NEW)
│   ├── autocomplete.go              # Autocomplete (NEW)
│   ├── saved_search.go              # Saved search (NEW)
│   ├── recent_search.go             # Recent search (NEW)
│   ├── trending_topic.go            # Trending topic (NEW)
│   ├── discovery_feed.go            # Discovery feed (NEW)
│   ├── recommendation.go            # Recommendation (NEW)
│   ├── filter.go                    # Search filter (NEW)
│   ├── sort.go                      # Sort option (NEW)
│   ├── errors.go
│   └── events.go                    # search.query_submitted, etc.
├── application/
│   ├── service.go                   # SearchService interface
│   ├── service_impl.go
│   ├── index_service.go             # Index management
│   ├── query_service.go             # Query execution
│   ├── ranking_service.go           # Ranking (NEW)
│   ├── recommendation_service.go    # Recommendations (NEW)
│   ├── trending_service.go          # Trending topics (NEW)
│   ├── personalization_service.go   # Personalization (NEW)
│   ├── suggestion_service.go        # Suggestions (NEW)
│   ├── autocomplete_service.go      # Autocomplete (NEW)
│   ├── facet_service.go             # Facets (NEW)
│   ├── filter_service.go            # Filters (NEW)
│   ├── discovery_service.go         # Discovery (NEW)
│   ├── saved_search_service.go      # Saved searches (NEW)
│   ├── analytics_service.go         # Analytics (NEW)
│   ├── boosting_service.go          # Query boosting (NEW)
│   ├── semantic_service.go          # Semantic search (NEW)
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── client/
│   │   ├── opensearch_client.go
│   │   ├── search_client.go
│   │   └── index_manager.go          # Index management (NEW)
│   ├── repository/
│   │   ├── index_job_repo.go
│   │   ├── saved_search_repo.go      # (NEW)
│   │   ├── recent_search_repo.go     # (NEW)
│   │   ├── trending_repo.go          # (NEW)
│   │   └── query_log_repo.go
│   ├── cache/
│   │   ├── search_cache.go
│   │   ├── result_cache.go
│   │   └── trending_cache.go         # (NEW)
│   ├── ranking/
│   │   ├── ranker.go                 # Ranking logic (NEW)
│   │   ├── personalizer.go           # Personalization (NEW)
│   │   └── booster.go                # Query boosting (NEW)
│   └── semantic/
│       └── semantic_search.go        # Semantic search (NEW)
├── interfaces/
│   ├── handler/
│   │   ├── search_handler.go
│   │   ├── discovery_handler.go
│   │   ├── trending_handler.go       # (NEW)
│   │   ├── suggestion_handler.go     # (NEW)
│   │   ├── autocomplete_handler.go   # (NEW)
│   │   ├── facet_handler.go          # (NEW)
│   │   ├── saved_search_handler.go   # (NEW)
│   │   └── recommendation_handler.go # (NEW)
│   ├── dto/
│   │   ├── search_request.go
│   │   ├── search_response.go
│   │   ├── discovery_response.go
│   │   ├── trending_request.go       # (NEW)
│   │   ├── suggestion_response.go    # (NEW)
│   │   ├── autocomplete_response.go  # (NEW)
│   │   ├── facet_response.go         # (NEW)
│   │   └── saved_search_request.go   # (NEW)
│   ├── validators/
│   └── routes.go
├── consumers/
│   ├── content_index_consumer.go    # Consumes content.published → index jobs
│   ├── content_update_consumer.go   # Consumes content.updated
│   └── forest_consumer.go           # Consumes Knowledge Score updates (NEW)
└── workers/
    ├── indexing_worker.go           # Process search.index_jobs → OpenSearch
    ├── reindex_worker.go            # Full reindex
    ├── trending_worker.go           # Update trending topics (NEW)
    ├── recommendation_worker.go     # Generate recommendations (NEW)
    ├── analytics_worker.go          # Search analytics (NEW)
    ├── query_log_worker.go          # Query log processing (NEW)
    └── personalization_worker.go    # Personalization updates (NEW)
```

---

### 6.20 `internal/modules/notifications/`

**Purpose:** Notifications & Communication — delivery, preferences, digests.

```text
modules/notifications/
├── domain/
│   ├── notification.go              # Notification aggregate root
│   ├── preference.go                # Notification preference aggregate root
│   ├── digest.go                    # Digest aggregate root
│   ├── template.go                  # Template entity
│   ├── delivery.go                  # Delivery status entity
│   ├── nudge.go                     # Nudge entity (NEW)
│   ├── rule.go                      # Notification rule (NEW)
│   ├── policy.go                    # Communication policy (NEW)
│   ├── category.go                  # Category value object (NEW)
│   ├── priority.go                  # Priority value object (NEW)
│   ├── quiet_hours.go               # Quiet hours value object (NEW)
│   ├── schedule.go                  # Schedule value object (NEW)
│   ├── localization.go              # Localization value object (NEW)
│   ├── errors.go
│   └── events.go                    # notification.created, etc.
├── application/
│   ├── service.go                   # NotificationService interface
│   ├── service_impl.go
│   ├── notification_service.go      # Notification CRUD
│   ├── delivery_service.go          # Delivery orchestration
│   ├── preference_service.go        # Preference management
│   ├── digest_service.go            # Digest generation
│   ├── template_service.go          # Template management
│   ├── nudge_service.go             # Nudge generation (NEW)
│   ├── rule_service.go              # Rule evaluation (NEW)
│   ├── policy_service.go            # Policy enforcement (NEW)
│   ├── scheduler_service.go         # Scheduling (NEW)
│   ├── localization_service.go      # Localization (NEW)
│   ├── fatigue_service.go           # Fatigue prevention (NEW)
│   ├── analytics_service.go         # Analytics (NEW)
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── notification_repo.go
│   │   ├── preference_repo.go
│   │   ├── digest_repo.go
│   │   ├── template_repo.go
│   │   ├── delivery_log_repo.go
│   │   ├── nudge_repo.go            # (NEW)
│   │   ├── rule_repo.go             # (NEW)
│   │   └── policy_repo.go           # (NEW)
│   ├── channels/
│   │   ├── inapp_channel.go         # WebSocket delivery
│   │   ├── push_channel.go          # FCM
│   │   ├── email_channel.go         # SendGrid
│   │   ├── web_channel.go           # Browser notifications
│   │   ├── sms_channel.go           # SMS (NEW)
│   │   └── digest_channel.go        # Digest delivery (NEW)
│   ├── templates/
│   │   ├── engine.go                # Template engine
│   │   ├── renderer.go              # Template renderer
│   │   └── localizer.go             # Localization (NEW)
│   ├── queue/
│   │   ├── delivery_queue.go        # Delivery queue
│   │   ├── retry_queue.go           # Retry queue (NEW)
│   │   └── dead_letter_queue.go     # Dead letter queue (NEW)
│   ├── scheduler/
│   │   └── notification_scheduler.go # Notification scheduling (NEW)
│   └── fatigue/
│       └── fatigue_detector.go      # Fatigue detection (NEW)
├── interfaces/
│   ├── handler/
│   │   ├── notification_handler.go
│   │   ├── preference_handler.go
│   │   ├── digest_handler.go
│   │   ├── nudge_handler.go         # (NEW)
│   │   └── delivery_handler.go      # (NEW)
│   ├── dto/
│   │   ├── notification_request.go
│   │   ├── notification_response.go
│   │   ├── preference_request.go
│   │   ├── digest_response.go
│   │   ├── nudge_request.go         # (NEW)
│   │   └── delivery_request.go      # (NEW)
│   ├── validators/
│   └── routes.go
├── consumers/
│   └── event_consumer.go            # Consumes all event types → create notifications
└── workers/
    ├── delivery_worker.go           # Process delivery queue
    ├── retry_worker.go              # Retry failed deliveries (NEW)
    ├── digest_worker.go             # Generate digests
    ├── nudge_worker.go              # Generate nudges (NEW)
    ├── fatigue_worker.go            # Detect fatigue (NEW)
    ├── template_worker.go           # Template updates (NEW)
    └── analytics_worker.go          # Notification analytics (NEW)
```

---

### 6.21 `internal/modules/payments/`

**Purpose:** Payments, subscriptions, plans, invoices, transactions.

```text
modules/payments/
├── domain/
│   ├── subscription.go              # Subscription aggregate root
│   ├── plan.go                      # Plan entity
│   ├── invoice.go                   # Invoice entity
│   ├── transaction.go               # Transaction entity
│   ├── refund.go                    # Refund entity
│   ├── promo_code.go                # Promo code entity
│   ├── promo_redemption.go          # Promo redemption entity
│   ├── customer.go                  # Customer entity
│   ├── payment_method.go            # Payment method entity
│   ├── errors.go
│   └── events.go                    # subscription.activated, etc.
├── application/
│   ├── service.go                   # PaymentService interface
│   ├── service_impl.go
│   ├── subscription_service.go      # Subscription management
│   ├── invoice_service.go           # Invoicing
│   ├── transaction_service.go       # Transaction processing
│   ├── refund_service.go            # Refunds
│   ├── promo_service.go             # Promo codes
│   ├── customer_service.go          # Customer management
│   ├── webhook_service.go           # Webhook processing
│   ├── entitlement_service.go       # Entitlement management
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── subscription_repo.go
│   │   ├── plan_repo.go
│   │   ├── invoice_repo.go
│   │   ├── transaction_repo.go
│   │   ├── refund_repo.go
│   │   ├── promo_repo.go
│   │   ├── customer_repo.go
│   │   └── payment_method_repo.go
│   ├── client/
│   │   └── stripe_client.go         # Stripe SDK wrapper
│   ├── webhook/
│   │   └── webhook_handler.go       # Webhook processing
│   └── cache/
│       └── entitlement_cache.go     # Entitlement cache
├── interfaces/
│   ├── handler/
│   │   ├── payment_handler.go
│   │   ├── subscription_handler.go
│   │   ├── invoice_handler.go
│   │   └── webhook_handler.go       # Stripe webhook receiver
│   ├── dto/
│   │   ├── subscription_request.go
│   │   ├── subscription_response.go
│   │   ├── invoice_response.go
│   │   └── webhook_request.go
│   ├── validators/
│   └── routes.go
├── consumers/
│   ├── account_consumer.go          # Consumes account events
│   └── user_consumer.go             # Consumes user events
└── workers/
    ├── subscription_renewal_worker.go
    ├── invoice_generation_worker.go
    ├── payment_reconciliation_worker.go
    └── promo_expiry_worker.go
```

---

### 6.22 `internal/modules/analytics/`

**Purpose:** Analytics & Reporting — platform-wide analytics, dashboards, reports.

```text
modules/analytics/
├── domain/
│   ├── metric.go                    # Metric aggregate root
│   ├── kpi.go                       # KPI entity
│   ├── report.go                    # Report entity
│   ├── dashboard.go                 # Dashboard entity
│   ├── trend.go                     # Trend value object
│   ├── insight.go                   # Insight value object
│   ├── reflection.go                # Reflection value object
│   ├── snapshot.go                  # Snapshot entity
│   ├── query.go                     # Analytics query value object
│   ├── errors.go
│   └── events.go                    # analytics.report_generated
├── application/
│   ├── service.go                   # AnalyticsService interface
│   ├── service_impl.go
│   ├── metric_service.go            # Metric management
│   ├── kpi_service.go               # KPI calculation
│   ├── report_service.go            # Report generation
│   ├── dashboard_service.go         # Dashboard management
│   ├── trend_service.go             # Trend analysis
│   ├── insight_service.go           # Insight generation
│   ├── reflection_service.go        # Reflection generation
│   ├── snapshot_service.go          # Snapshot management
│   ├── query_service.go             # Analytics queries
│   ├── export_service.go            # Data export (NEW)
│   ├── visualization_service.go     # Visualization data (NEW)
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── metric_repo.go
│   │   ├── kpi_repo.go
│   │   ├── report_repo.go
│   │   ├── dashboard_repo.go
│   │   ├── trend_repo.go
│   │   ├── insight_repo.go
│   │   ├── reflection_repo.go
│   │   └── snapshot_repo.go
│   ├── processor/
│   │   ├── metric_processor.go      # Metric calculation
│   │   ├── kpi_processor.go         # KPI calculation
│   │   ├── trend_processor.go       # Trend analysis
│   │   ├── insight_processor.go     # Insight generation
│   │   └── reflection_processor.go  # Reflection generation
│   ├── exporter/
│   │   ├── pdf_exporter.go
│   │   ├── csv_exporter.go
│   │   └── json_exporter.go
│   └── cache/
│       └── analytics_cache.go
├── interfaces/
│   ├── handler/
│   │   ├── analytics_handler.go
│   │   ├── report_handler.go
│   │   ├── dashboard_handler.go
│   │   ├── insight_handler.go
│   │   └── export_handler.go        # (NEW)
│   ├── dto/
│   │   ├── metric_request.go
│   │   ├── metric_response.go
│   │   ├── report_request.go
│   │   ├── report_response.go
│   │   ├── dashboard_response.go
│   │   ├── insight_response.go
│   │   └── export_request.go        # (NEW)
│   ├── validators/
│   └── routes.go
├── consumers/
│   ├── event_consumer.go            # Consumes all events → analytics
│   ├── content_consumer.go
│   ├── forest_consumer.go
│   ├── competition_consumer.go
│   └── season_consumer.go
└── workers/
    ├── metric_worker.go             # Process metrics
    ├── kpi_worker.go                # Process KPIs
    ├── trend_worker.go              # Process trends
    ├── insight_worker.go            # Process insights
    ├── reflection_worker.go         # Process reflections
    ├── report_worker.go             # Generate reports
    ├── snapshot_worker.go           # Generate snapshots
    └── export_worker.go             # Process exports (NEW)
```

---

### 6.23 `internal/modules/moderator/`

**Purpose:** Moderation — reports, queues, content review, safety.

```text
modules/moderator/
├── domain/
│   ├── report.go                    # Report aggregate root
│   ├── moderation_queue.go          # Moderation queue entity
│   ├── moderation_decision.go       # Decision entity
│   ├── review.go                    # Review entity
│   ├── ban.go                       # Ban entity (NEW)
│   ├── mute.go                      # Mute entity (NEW)
│   ├── appeal.go                    # Appeal entity (NEW)
│   ├── flag.go                      # Flag entity (NEW)
│   ├── rule.go                      # Moderation rule (NEW)
│   ├── policy.go                    # Moderation policy (NEW)
│   ├── errors.go
│   └── events.go                    # moderation.report_created, etc.
├── application/
│   ├── service.go                   # ModerationService interface
│   ├── service_impl.go
│   ├── report_service.go            # Report management
│   ├── queue_service.go             # Queue management
│   ├── decision_service.go          # Decision processing
│   ├── review_service.go            # Review management
│   ├── ban_service.go               # Ban management (NEW)
│   ├── mute_service.go              # Mute management (NEW)
│   ├── appeal_service.go            # Appeals (NEW)
│   ├── rule_service.go              # Rule management (NEW)
│   ├── policy_service.go            # Policy management (NEW)
│   ├── automation_service.go        # Auto-moderation (NEW)
│   ├── safety_service.go            # Safety center (NEW)
│   ├── analytics_service.go         # Analytics (NEW)
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── report_repo.go
│   │   ├── queue_repo.go
│   │   ├── decision_repo.go
│   │   ├── review_repo.go
│   │   ├── ban_repo.go              # (NEW)
│   │   ├── mute_repo.go             # (NEW)
│   │   ├── appeal_repo.go           # (NEW)
│   │   ├── rule_repo.go             # (NEW)
│   │   └── policy_repo.go           # (NEW)
│   ├── automation/
│   │   ├── rule_engine.go           # Auto-moderation rules (NEW)
│   │   └── classifier.go            # Content classification (NEW)
│   ├── safety/
│   │   └── safety_center.go         # Safety center (NEW)
│   └── cache/
│       └── moderation_cache.go
├── interfaces/
│   ├── handler/
│   │   ├── report_handler.go
│   │   ├── queue_handler.go
│   │   ├── decision_handler.go
│   │   ├── ban_handler.go           # (NEW)
│   │   ├── appeal_handler.go        # (NEW)
│   │   └── safety_handler.go        # (NEW)
│   ├── dto/
│   │   ├── report_request.go
│   │   ├── report_response.go
│   │   ├── queue_request.go
│   │   ├── decision_request.go
│   │   ├── ban_request.go           # (NEW)
│   │   ├── appeal_request.go        # (NEW)
│   │   └── safety_response.go       # (NEW)
│   ├── validators/
│   └── routes.go
├── consumers/
│   ├── content_consumer.go          # Content events
│   ├── post_consumer.go             # Post events
│   ├── comment_consumer.go          # Comment events
│   └── user_consumer.go             # User events
└── workers/
    ├── queue_processor_worker.go    # Process moderation queue
    ├── automation_worker.go         # Auto-moderation (NEW)
    ├── appeal_review_worker.go      # Appeal reviews (NEW)
    └── safety_worker.go             # Safety monitoring (NEW)
```

---

### 6.24 `internal/modules/admin/`

**Purpose:** Administration, system management, configuration.

```text
modules/admin/
├── domain/
│   ├── role.go                      # Admin role entity
│   ├── permission.go                # Admin permission entity
│   ├── admin_account.go             # Admin account entity
│   ├── audit_log.go                 # Audit log entity
│   ├── feature_flag.go              # Feature flag entity
│   ├── system_setting.go            # System setting entity
│   ├── config_profile.go            # Configuration profile (NEW)
│   ├── deployment.go                # Deployment record (NEW)
│   ├── incident.go                  # Incident record (NEW)
│   ├── errors.go
│   └── events.go                    # admin.audit_log_created
├── application/
│   ├── service.go                   # AdminService interface
│   ├── service_impl.go
│   ├── role_service.go              # Role management
│   ├── permission_service.go        # Permission management
│   ├── admin_service.go             # Admin user management
│   ├── audit_service.go             # Audit logging
│   ├── feature_flag_service.go      # Feature flag management
│   ├── settings_service.go          # System settings
│   ├── config_service.go            # Configuration management (NEW)
│   ├── deployment_service.go        # Deployment management (NEW)
│   ├── incident_service.go          # Incident management (NEW)
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── role_repo.go
│   │   ├── permission_repo.go
│   │   ├── admin_account_repo.go
│   │   ├── audit_log_repo.go
│   │   ├── feature_flag_repo.go
│   │   ├── settings_repo.go
│   │   ├── config_repo.go           # (NEW)
│   │   ├── deployment_repo.go       # (NEW)
│   │   └── incident_repo.go         # (NEW)
│   ├── audit/
│   │   └── audit_logger.go          # Audit logging
│   └── cache/
│       └── flag_cache.go            # Feature flag cache
├── interfaces/
│   ├── handler/
│   │   ├── admin_handler.go
│   │   ├── role_handler.go
│   │   ├── audit_handler.go
│   │   ├── flags_handler.go
│   │   ├── settings_handler.go
│   │   ├── config_handler.go        # (NEW)
│   │   ├── deployment_handler.go    # (NEW)
│   │   └── incident_handler.go      # (NEW)
│   ├── dto/
│   │   ├── admin_request.go
│   │   ├── admin_response.go
│   │   ├── role_request.go
│   │   ├── flag_request.go
│   │   ├── settings_request.go
│   │   ├── config_request.go        # (NEW)
│   │   └── incident_request.go      # (NEW)
│   ├── validators/
│   └── routes.go
├── consumers/
│   └── audit_consumer.go            # Consumes audit events
└── workers/
    ├── audit_log_worker.go          # Process audit logs
    ├── flag_sync_worker.go          # Sync feature flags
    └── config_reload_worker.go      # Reload configurations (NEW)
```

---

### 6.25 `internal/modules/taxonomy/`

**Purpose:** Knowledge Categories/Taxonomy — centralized category management.

```text
modules/taxonomy/
├── domain/
│   ├── category.go                  # Category aggregate root
│   ├── term.go                      # Term entity
│   ├── taxonomy.go                  # Taxonomy value object
│   ├── relationship.go              # Relationship value object
│   ├── hierarchy.go                 # Hierarchy value object
│   ├── errors.go
│   └── events.go
├── application/
│   ├── service.go                   # TaxonomyService interface
│   ├── service_impl.go
│   ├── category_service.go          # Category management
│   ├── term_service.go              # Term management
│   ├── hierarchy_service.go         # Hierarchy management
│   ├── relationship_service.go      # Relationship management
│   ├── import_service.go            # Taxonomy import
│   ├── export_service.go            # Taxonomy export
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── category_repo.go
│   │   ├── term_repo.go
│   │   ├── relationship_repo.go
│   │   └── hierarchy_repo.go
│   └── cache/
│       └── taxonomy_cache.go
├── interfaces/
│   ├── handler/
│   │   ├── taxonomy_handler.go
│   │   ├── category_handler.go
│   │   ├── term_handler.go
│   │   └── hierarchy_handler.go
│   ├── dto/
│   │   ├── category_request.go
│   │   ├── category_response.go
│   │   ├── term_request.go
│   │   └── hierarchy_response.go
│   ├── validators/
│   └── routes.go
├── consumers/
│   ├── content_consumer.go
│   └── forest_consumer.go
└── workers/
    ├── taxonomy_index_worker.go
    └── category_sync_worker.go
```

---

### 6.26 `internal/modules/localization/`

**Purpose:** Localization & Translation — multi-language content support.

```text
modules/localization/
├── domain/
│   ├── locale.go                    # Locale entity
│   ├── translation.go               # Translation entity
│   ├── language.go                  # Language entity
│   ├── localization_string.go       # Localization string entity
│   ├── errors.go
│   └── events.go
├── application/
│   ├── service.go                   # LocalizationService interface
│   ├── service_impl.go
│   ├── locale_service.go            # Locale management
│   ├── translation_service.go       # Translation management
│   ├── language_service.go          # Language management
│   ├── string_service.go            # Localization strings
│   ├── import_service.go            # Import translations
│   ├── export_service.go            # Export translations
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── locale_repo.go
│   │   ├── translation_repo.go
│   │   ├── language_repo.go
│   │   └── string_repo.go
│   └── cache/
│       └── localization_cache.go
├── interfaces/
│   ├── handler/
│   │   ├── localization_handler.go
│   │   ├── translation_handler.go
│   │   └── language_handler.go
│   ├── dto/
│   │   ├── locale_request.go
│   │   ├── locale_response.go
│   │   └── translation_request.go
│   ├── validators/
│   └── routes.go
├── consumers/
│   └── content_consumer.go          # Consume content for localization
└── workers/
    ├── translation_worker.go        # Process translations
    └── sync_worker.go               # Sync localization data
```

---

### 6.27 `internal/modules/media/`

**Purpose:** Media management — images, videos, audio, documents.

```text
modules/media/
├── domain/
│   ├── media.go                     # Media aggregate root
│   ├── image.go                     # Image entity
│   ├── video.go                     # Video entity
│   ├── audio.go                     # Audio entity
│   ├── document.go                  # Document entity
│   ├── media_collection.go          # Media collection entity
│   ├── errors.go
│   └── events.go
├── application/
│   ├── service.go                   # MediaService interface
│   ├── service_impl.go
│   ├── upload_service.go            # Upload management
│   ├── image_service.go             # Image processing
│   ├── video_service.go             # Video processing
│   ├── audio_service.go             # Audio processing
│   ├── document_service.go          # Document processing
│   ├── collection_service.go        # Collection management
│   ├── transformation_service.go    # Media transformation
│   ├── validation_service.go        # Media validation
│   ├── moderation_service.go        # Media moderation
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── media_repo.go
│   │   ├── image_repo.go
│   │   ├── video_repo.go
│   │   ├── audio_repo.go
│   │   ├── document_repo.go
│   │   └── collection_repo.go
│   ├── storage/
│   │   ├── s3_storage.go            # S3 storage
│   │   ├── local_storage.go         # Local storage (dev)
│   │   └── presigned_url.go         # Presigned URL generation
│   ├── processor/
│   │   ├── image_processor.go       # Image processing
│   │   ├── video_processor.go       # Video processing
│   │   ├── audio_processor.go       # Audio processing
│   │   └── document_processor.go    # Document processing
│   ├── transcoder/
│   │   ├── image_transcoder.go      # Image transcoding
│   │   ├── video_transcoder.go      # Video transcoding
│   │   └── audio_transcoder.go      # Audio transcoding
│   └── cache/
│       └── media_cache.go
├── interfaces/
│   ├── handler/
│   │   ├── media_handler.go
│   │   ├── upload_handler.go
│   │   ├── image_handler.go
│   │   ├── video_handler.go
│   │   ├── audio_handler.go
│   │   └── document_handler.go
│   ├── dto/
│   │   ├── upload_request.go
│   │   ├── upload_response.go
│   │   ├── media_response.go
│   │   └── transformation_request.go
│   ├── validators/
│   └── routes.go
├── consumers/
│   ├── content_consumer.go          # Consume content for media
│   └── post_consumer.go             # Consume posts for media
└── workers/
    ├── media_processor_worker.go    # Process media
    ├── image_processor_worker.go    # Process images
    ├── video_processor_worker.go    # Process videos
    ├── audio_processor_worker.go    # Process audio
    ├── transcoding_worker.go        # Transcode media
    └── moderation_worker.go         # Moderate media
```

---

### 6.28 `internal/modules/uploads/`

**Purpose:** File uploads — presigned URLs, chunked uploads, validation.

```text
modules/uploads/
├── domain/
│   ├── upload.go                    # Upload aggregate root
│   ├── chunk.go                     # Chunk entity
│   ├── session.go                   # Upload session entity
│   ├── validation.go                # Validation value object
│   ├── errors.go
│   └── events.go
├── application/
│   ├── service.go                   # UploadService interface
│   ├── service_impl.go
│   ├── upload_service.go            # Upload management
│   ├── chunk_service.go             # Chunk management
│   ├── session_service.go           # Session management
│   ├── validation_service.go        # Validation
│   ├── presigned_service.go         # Presigned URL generation
│   ├── resume_service.go            # Resume uploads
│   ├── commands.go
│   ├── queries.go
│   └── repositories.go
├── infrastructure/
│   ├── repository/
│   │   ├── upload_repo.go
│   │   ├── chunk_repo.go
│   │   └── session_repo.go
│   ├── storage/
│   │   ├── s3_storage.go            # S3 storage
│   │   └── local_storage.go         # Local storage (dev)
│   └── cache/
│       └── upload_cache.go
├── interfaces/
│   ├── handler/
│   │   ├── upload_handler.go
│   │   ├── chunk_handler.go
│   │   ├── resume_handler.go
│   │   └── presigned_handler.go
│   ├── dto/
│   │   ├── upload_request.go
│   │   ├── upload_response.go
│   │   ├── chunk_request.go
│   │   └── resume_request.go
│   ├── validators/
│   └── routes.go
├── consumers/
│   └── upload_complete_consumer.go  # Consume upload completion
└── workers/
    ├── upload_cleanup_worker.go     # Clean stale uploads
    └── virus_scan_worker.go         # Virus scan
```

---

## 7. Project Tree: Frontend (Next.js/React)

### 7.1 Frontend Architecture Layers

```text
apps/frontend/
├── src/
│   ├── app/                         # Next.js App Router
│   │   ├── [locale]/                # i18n routing segment
│   │   │   ├── (marketing)/         # Public, SEO-indexed routes
│   │   │   │   ├── page.tsx         # Homepage
│   │   │   │   ├── books/
│   │   │   │   │   └── page.tsx     # Public book catalog
│   │   │   │   ├── articles/
│   │   │   │   │   └── page.tsx
│   │   │   │   ├── podcasts/
│   │   │   │   │   └── page.tsx
│   │   │   │   ├── explore/         # Explore page (NEW)
│   │   │   │   │   └── page.tsx
│   │   │   │   ├── discover/        # Discovery page (NEW)
│   │   │   │   │   └── page.tsx
│   │   │   │   ├── seasonal/        # Seasonal content (NEW)
│   │   │   │   │   └── page.tsx
│   │   │   │   └── about/
│   │   │   │       └── page.tsx
│   │   │   ├── (app)/               # Authenticated app shell
│   │   │   │   ├── (dashboard)/     # Dashboard route group
│   │   │   │   │   └── page.tsx
│   │   │   │   ├── books/
│   │   │   │   │   ├── [id]/
│   │   │   │   │   │   └── page.tsx # Book reader
│   │   │   │   │   ├── my-books/
│   │   │   │   │   │   └── page.tsx # My books
│   │   │   │   │   ├── favorites/
│   │   │   │   │   │   └── page.tsx # Favorites
│   │   │   │   │   └── collections/
│   │   │   │   │       └── page.tsx # Collections
│   │   │   │   ├── articles/
│   │   │   │   │   ├── [id]/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   ├── my-articles/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   └── bookmarks/
│   │   │   │   │       └── page.tsx
│   │   │   │   ├── podcasts/
│   │   │   │   │   ├── [id]/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   ├── my-podcasts/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   ├── playlists/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   └── downloads/
│   │   │   │   │       └── page.tsx # Offline downloads
│   │   │   │   ├── reading-rooms/
│   │   │   │   │   ├── [id]/
│   │   │   │   │   │   └── page.tsx # Reading Room
│   │   │   │   │   └── page.tsx
│   │   │   │   ├── ai/
│   │   │   │   │   ├── page.tsx     # AI Companion
│   │   │   │   │   └── [conversationId]/
│   │   │   │   │       └── page.tsx
│   │   │   │   ├── forest/
│   │   │   │   │   ├── page.tsx     # Knowledge Forest
│   │   │   │   │   ├── map/         # Forest map
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   └── categories/
│   │   │   │   │       └── page.tsx # Knowledge categories
│   │   │   │   ├── tournaments/
│   │   │   │   │   ├── [id]/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   ├── create/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   └── page.tsx
│   │   │   │   ├── leaderboards/
│   │   │   │   │   ├── page.tsx
│   │   │   │   │   └── [scope]/
│   │   │   │   │       └── page.tsx
│   │   │   │   ├── achievements/
│   │   │   │   │   ├── page.tsx
│   │   │   │   │   └── [id]/
│   │   │   │   │       └── page.tsx
│   │   │   │   ├── seasons/
│   │   │   │   │   ├── page.tsx     # Current season
│   │   │   │   │   ├── [id]/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   └── history/
│   │   │   │   │       └── page.tsx # Season history
│   │   │   │   ├── posts/           # User posts (profile feed)
│   │   │   │   │   ├── page.tsx     # My posts
│   │   │   │   │   └── [id]/
│   │   │   │   │       └── page.tsx
│   │   │   │   ├── creator/         # Creator dashboard
│   │   │   │   │   ├── page.tsx     # Dashboard
│   │   │   │   │   ├── analytics/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   ├── content/
│   │   │   │   │   │   └── page.tsx # Content management
│   │   │   │   │   ├── publishing/
│   │   │   │   │   │   └── page.tsx # Publishing tools
│   │   │   │   │   ├── drafts/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   ├── media/
│   │   │   │   │   │   └── page.tsx # Media library
│   │   │   │   │   └── followers/
│   │   │   │   │       └── page.tsx # Follower management
│   │   │   │   ├── notifications/   # Notification center
│   │   │   │   │   ├── page.tsx
│   │   │   │   │   └── settings/
│   │   │   │   │       └── page.tsx
│   │   │   │   ├── profile/
│   │   │   │   │   ├── [id]/
│   │   │   │   │   │   └── page.tsx # Public profile
│   │   │   │   │   ├── page.tsx     # My profile
│   │   │   │   │   └── edit/
│   │   │   │   │       └── page.tsx
│   │   │   │   ├── search/          # Search page
│   │   │   │   │   ├── page.tsx
│   │   │   │   │   └── saved/
│   │   │   │   │       └── page.tsx # Saved searches
│   │   │   │   ├── settings/
│   │   │   │   │   ├── page.tsx     # General settings
│   │   │   │   │   ├── notifications/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   ├── security/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   ├── privacy/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   └── subscription/
│   │   │   │   │       └── page.tsx
│   │   │   │   ├── admin/           # Admin portal
│   │   │   │   │   ├── page.tsx     # Admin dashboard
│   │   │   │   │   ├── moderation/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   ├── users/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   ├── content/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   ├── settings/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   ├── analytics/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   └── system/
│   │   │   │   │       └── page.tsx
│   │   │   │   └── moderation/      # Moderation center (NEW)
│   │   │   │       ├── page.tsx
│   │   │   │       ├── reports/
│   │   │   │       │   └── page.tsx
│   │   │   │       ├── queue/
│   │   │   │       │   └── page.tsx
│   │   │   │       └── safety/
│   │   │   │           └── page.tsx
│   │   │   └── auth/                # Authentication routes
│   │   │       ├── login/
│   │   │       │   └── page.tsx
│   │   │       ├── register/
│   │   │       │   └── page.tsx
│   │   │       ├── verify-email/
│   │   │       │   └── page.tsx
│   │   │       ├── reset-password/
│   │   │       │   └── page.tsx
│   │   │       └── oauth/
│   │   │           └── [provider]/
│   │   │               └── callback/
│   │   │                   └── page.tsx
│   │   └── api/                    # Next.js Route Handlers (BFF)
│   │       ├── auth/               # Authentication proxy
│   │       ├── upload/             # Upload proxy
│   │       ├── media/              # Media proxy
│   │       └── [...path]/
│   │           └── route.ts        # Generic API proxy
│   ├── components/                 # Component library
│   │   ├── ui/                     # Design system primitives
│   │   │   ├── Button/
│   │   │   │   ├── Button.tsx
│   │   │   │   ├── Button.stories.tsx
│   │   │   │   ├── Button.test.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Input/
│   │   │   │   ├── Input.tsx
│   │   │   │   ├── Input.stories.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Card/
│   │   │   │   ├── Card.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Dialog/
│   │   │   │   ├── Dialog.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Badge/
│   │   │   │   ├── Badge.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Progress/
│   │   │   │   ├── Progress.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Skeleton/
│   │   │   │   ├── Skeleton.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Toast/
│   │   │   │   ├── Toast.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Dropdown/
│   │   │   │   ├── Dropdown.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Modal/
│   │   │   │   ├── Modal.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Tabs/
│   │   │   │   ├── Tabs.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Table/
│   │   │   │   ├── Table.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Form/
│   │   │   │   ├── Form.tsx
│   │   │   │   ├── FormField.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Spinner/
│   │   │   │   ├── Spinner.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Avatar/
│   │   │   │   ├── Avatar.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Tooltip/
│   │   │   │   ├── Tooltip.tsx
│   │   │   │   └── index.ts
│   │   │   └── Theme/
│   │   │       ├── ThemeProvider.tsx
│   │   │       ├── useTheme.ts
│   │   │       └── index.ts
│   │   ├── layout/                 # Layout components
│   │   │   ├── Header/
│   │   │   │   ├── Header.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Footer/
│   │   │   │   ├── Footer.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Sidebar/
│   │   │   │   ├── Sidebar.tsx
│   │   │   │   ├── SidebarNav.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Navigation/
│   │   │   │   ├── Navigation.tsx
│   │   │   │   ├── MobileNav.tsx
│   │   │   │   └── index.ts
│   │   │   ├── AppShell/
│   │   │   │   ├── AppShell.tsx
│   │   │   │   └── index.ts
│   │   │   └── ErrorBoundary/
│   │   │       ├── ErrorBoundary.tsx
│   │   │       └── index.ts
│   │   ├── auth/                   # Authentication components
│   │   │   ├── LoginForm/
│   │   │   │   ├── LoginForm.tsx
│   │   │   │   └── index.ts
│   │   │   ├── RegisterForm/
│   │   │   │   ├── RegisterForm.tsx
│   │   │   │   └── index.ts
│   │   │   ├── VerifyEmail/
│   │   │   │   ├── VerifyEmail.tsx
│   │   │   │   └── index.ts
│   │   │   ├── ResetPassword/
│   │   │   │   ├── ResetPassword.tsx
│   │   │   │   └── index.ts
│   │   │   ├── MFAChallenge/
│   │   │   │   ├── MFAChallenge.tsx
│   │   │   │   └── index.ts
│   │   │   ├── OAuthButton/
│   │   │   │   ├── OAuthButton.tsx
│   │   │   │   └── index.ts
│   │   │   └── AuthGuard/
│   │   │       ├── AuthGuard.tsx
│   │   │       └── index.ts
│   │   ├── books/                  # Feature-scoped: Books
│   │   │   ├── BookCard/
│   │   │   │   ├── BookCard.tsx
│   │   │   │   └── index.ts
│   │   │   ├── BookDetail/
│   │   │   │   ├── BookDetail.tsx
│   │   │   │   └── index.ts
│   │   │   ├── ReadingProgress/
│   │   │   │   ├── ReadingProgress.tsx
│   │   │   │   └── index.ts
│   │   │   ├── AnnotationToolbar/
│   │   │   │   ├── AnnotationToolbar.tsx
│   │   │   │   └── index.ts
│   │   │   ├── HighlightList/
│   │   │   │   ├── HighlightList.tsx
│   │   │   │   └── index.ts
│   │   │   ├── ReviewForm/
│   │   │   │   ├── ReviewForm.tsx
│   │   │   │   └── index.ts
│   │   │   ├── FavoriteButton/
│   │   │   │   ├── FavoriteButton.tsx
│   │   │   │   └── index.ts
│   │   │   ├── CollectionList/
│   │   │   │   ├── CollectionList.tsx
│   │   │   │   └── index.ts
│   │   │   ├── ReadingSession/
│   │   │   │   ├── ReadingSession.tsx
│   │   │   │   └── index.ts
│   │   │   ├── BookReader/
│   │   │   │   ├── BookReader.tsx
│   │   │   │   ├── ReaderControls.tsx
│   │   │   │   └── index.ts
│   │   │   └── Catalog/
│   │   │       ├── Catalog.tsx
│   │   │       ├── CatalogFilters.tsx
│   │   │       └── index.ts
│   │   ├── articles/               # Feature-scoped: Articles
│   │   │   ├── ArticleCard/
│   │   │   │   ├── ArticleCard.tsx
│   │   │   │   └── index.ts
│   │   │   ├── ArticleDetail/
│   │   │   │   ├── ArticleDetail.tsx
│   │   │   │   └── index.ts
│   │   │   ├── CommentThread/
│   │   │   │   ├── CommentThread.tsx
│   │   │   │   ├── CommentItem.tsx
│   │   │   │   └── index.ts
│   │   │   ├── TagBrowser/
│   │   │   │   ├── TagBrowser.tsx
│   │   │   │   └── index.ts
│   │   │   ├── BookmarkButton/
│   │   │   │   ├── BookmarkButton.tsx
│   │   │   │   └── index.ts
│   │   │   └── Citation/
│   │   │       ├── Citation.tsx
│   │   │       └── index.ts
│   │   ├── podcasts/               # Feature-scoped: Podcasts
│   │   │   ├── Player/
│   │   │   │   ├── Player.tsx
│   │   │   │   ├── PlayerControls.tsx
│   │   │   │   └── index.ts
│   │   │   ├── EpisodeList/
│   │   │   │   ├── EpisodeList.tsx
│   │   │   │   ├── EpisodeItem.tsx
│   │   │   │   └── index.ts
│   │   │   ├── TranscriptViewer/
│   │   │   │   ├── TranscriptViewer.tsx
│   │   │   │   ├── TranscriptSegment.tsx
│   │   │   │   └── index.ts
│   │   │   ├── ListeningProgress/
│   │   │   │   ├── ListeningProgress.tsx
│   │   │   │   └── index.ts
│   │   │   ├── BookmarkButton/
│   │   │   │   ├── BookmarkButton.tsx
│   │   │   │   └── index.ts
│   │   │   ├── NoteForm/
│   │   │   │   ├── NoteForm.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Playlist/
│   │   │   │   ├── Playlist.tsx
│   │   │   │   └── index.ts
│   │   │   ├── SpeedControl/
│   │   │   │   ├── SpeedControl.tsx
│   │   │   │   └── index.ts
│   │   │   └── OfflineToggle/
│   │   │       ├── OfflineToggle.tsx
│   │   │       └── index.ts
│   │   ├── reading-rooms/          # Feature-scoped: Reading Rooms
│   │   │   ├── RoomCard/
│   │   │   │   ├── RoomCard.tsx
│   │   │   │   └── index.ts
│   │   │   ├── RoomDetail/
│   │   │   │   ├── RoomDetail.tsx
│   │   │   │   └── index.ts
│   │   │   ├── ChatPanel/
│   │   │   │   ├── ChatPanel.tsx
│   │   │   │   ├── ChatMessage.tsx
│   │   │   │   ├── ChatInput.tsx
│   │   │   │   └── index.ts
│   │   │   ├── PresenceList/
│   │   │   │   ├── PresenceList.tsx
│   │   │   │   ├── PresenceItem.tsx
│   │   │   │   └── index.ts
│   │   │   ├── SessionScheduler/
│   │   │   │   ├── SessionScheduler.tsx
│   │   │   │   └── index.ts
│   │   │   ├── InvitationForm/
│   │   │   │   ├── InvitationForm.tsx
│   │   │   │   └── index.ts
│   │   │   ├── VoiceControls/
│   │   │   │   ├── VoiceControls.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Poll/
│   │   │   │   ├── Poll.tsx
│   │   │   │   └── index.ts
│   │   │   └── Announcement/
│   │   │       ├── Announcement.tsx
│   │   │       └── index.ts
│   │   ├── ai/                     # Feature-scoped: AI
│   │   │   ├── ChatInterface/
│   │   │   │   ├── ChatInterface.tsx
│   │   │   │   ├── MessageBubble.tsx
│   │   │   │   ├── ChatInput.tsx
│   │   │   │   └── index.ts
│   │   │   ├── ConversationList/
│   │   │   │   ├── ConversationList.tsx
│   │   │   │   ├── ConversationItem.tsx
│   │   │   │   └── index.ts
│   │   │   ├── SummaryPanel/
│   │   │   │   ├── SummaryPanel.tsx
│   │   │   │   └── index.ts
│   │   │   ├── QuizGenerator/
│   │   │   │   ├── QuizGenerator.tsx
│   │   │   │   ├── QuizQuestion.tsx
│   │   │   │   └── index.ts
│   │   │   ├── FlashcardGenerator/
│   │   │   │   ├── FlashcardGenerator.tsx
│   │   │   │   ├── Flashcard.tsx
│   │   │   │   └── index.ts
│   │   │   ├── SourceAttribution/
│   │   │   │   ├── SourceAttribution.tsx
│   │   │   │   └── index.ts
│   │   │   └── FeedbackButton/
│   │   │       ├── FeedbackButton.tsx
│   │   │       └── index.ts
│   │   ├── forest/                 # Feature-scoped: Knowledge Forest
│   │   │   ├── ForestMap/
│   │   │   │   ├── ForestMap.tsx
│   │   │   │   ├── TreeNode.tsx
│   │   │   │   └── index.ts
│   │   │   ├── ScoreSummary/
│   │   │   │   ├── ScoreSummary.tsx
│   │   │   │   └── index.ts
│   │   │   ├── CategoryView/
│   │   │   │   ├── CategoryView.tsx
│   │   │   │   └── index.ts
│   │   │   ├── GrowthTimeline/
│   │   │   │   ├── GrowthTimeline.tsx
│   │   │   │   └── index.ts
│   │   │   ├── AchievementBadge/
│   │   │   │   ├── AchievementBadge.tsx
│   │   │   │   └── index.ts
│   │   │   └── Leaderboard/
│   │   │       ├── Leaderboard.tsx
│   │   │       ├── LeaderboardEntry.tsx
│   │   │       └── index.ts
│   │   ├── tournaments/            # Feature-scoped: Competitions
│   │   │   ├── BracketView/
│   │   │   │   ├── BracketView.tsx
│   │   │   │   ├── MatchCard.tsx
│   │   │   │   └── index.ts
│   │   │   ├── MatchDetail/
│   │   │   │   ├── MatchDetail.tsx
│   │   │   │   └── index.ts
│   │   │   ├── LeaderboardDisplay/
│   │   │   │   ├── LeaderboardDisplay.tsx
│   │   │   │   └── index.ts
│   │   │   ├── RegistrationForm/
│   │   │   │   ├── RegistrationForm.tsx
│   │   │   │   └── index.ts
│   │   │   ├── AppealForm/
│   │   │   │   ├── AppealForm.tsx
│   │   │   │   └── index.ts
│   │   │   ├── SpectatorView/
│   │   │   │   ├── SpectatorView.tsx
│   │   │   │   └── index.ts
│   │   │   └── TitleDisplay/
│   │   │       ├── TitleDisplay.tsx
│   │   │       └── index.ts
│   │   ├── seasons/                # Feature-scoped: Seasons
│   │   │   ├── SeasonProgress/
│   │   │   │   ├── SeasonProgress.tsx
│   │   │   │   └── index.ts
│   │   │   ├── ContinuityDisplay/
│   │   │   │   ├── ContinuityDisplay.tsx
│   │   │   │   └── index.ts
│   │   │   ├── FreezeToken/
│   │   │   │   ├── FreezeToken.tsx
│   │   │   │   └── index.ts
│   │   │   ├── SeasonRewards/
│   │   │   │   ├── SeasonRewards.tsx
│   │   │   │   └── index.ts
│   │   │   └── SeasonHistory/
│   │   │       ├── SeasonHistory.tsx
│   │   │       └── index.ts
│   │   ├── posts/                  # Feature-scoped: Posts
│   │   │   ├── PostList/
│   │   │   │   ├── PostList.tsx
│   │   │   │   └── index.ts
│   │   │   ├── PostItem/
│   │   │   │   ├── PostItem.tsx
│   │   │   │   └── index.ts
│   │   │   ├── PostForm/
│   │   │   │   ├── PostForm.tsx
│   │   │   │   └── index.ts
│   │   │   ├── CommentList/
│   │   │   │   ├── CommentList.tsx
│   │   │   │   └── index.ts
│   │   │   └── VisibilityControl/
│   │   │       ├── VisibilityControl.tsx
│   │   │       └── index.ts
│   │   ├── creator/                # Feature-scoped: Creator
│   │   │   ├── Dashboard/
│   │   │   │   ├── CreatorDashboard.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Analytics/
│   │   │   │   ├── CreatorAnalytics.tsx
│   │   │   │   └── index.ts
│   │   │   ├── ContentManager/
│   │   │   │   ├── ContentManager.tsx
│   │   │   │   ├── ContentItem.tsx
│   │   │   │   └── index.ts
│   │   │   ├── PublishingTools/
│   │   │   │   ├── PublishingTools.tsx
│   │   │   │   └── index.ts
│   │   │   ├── DraftList/
│   │   │   │   ├── DraftList.tsx
│   │   │   │   └── index.ts
│   │   │   ├── MediaLibrary/
│   │   │   │   ├── MediaLibrary.tsx
│   │   │   │   └── index.ts
│   │   │   └── FollowerManagement/
│   │   │       ├── FollowerManagement.tsx
│   │   │       └── index.ts
│   │   ├── profile/                # Feature-scoped: Profile
│   │   │   ├── ProfileHeader/
│   │   │   │   ├── ProfileHeader.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Timeline/
│   │   │   │   ├── Timeline.tsx
│   │   │   │   ├── TimelineEvent.tsx
│   │   │   │   └── index.ts
│   │   │   ├── ContributionStats/
│   │   │   │   ├── ContributionStats.tsx
│   │   │   │   └── index.ts
│   │   │   ├── EditProfile/
│   │   │   │   ├── EditProfile.tsx
│   │   │   │   └── index.ts
│   │   │   └── FollowButton/
│   │   │       ├── FollowButton.tsx
│   │   │       └── index.ts
│   │   ├── notifications/          # Feature-scoped: Notifications
│   │   │   ├── NotificationCenter/
│   │   │   │   ├── NotificationCenter.tsx
│   │   │   │   ├── NotificationItem.tsx
│   │   │   │   └── index.ts
│   │   │   ├── NotificationSettings/
│   │   │   │   ├── NotificationSettings.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Digest/
│   │   │   │   ├── Digest.tsx
│   │   │   │   └── index.ts
│   │   │   └── Toast/
│   │   │       ├── Toast.tsx
│   │   │       └── index.ts
│   │   ├── search/                 # Feature-scoped: Search
│   │   │   ├── SearchBar/
│   │   │   │   ├── SearchBar.tsx
│   │   │   │   └── index.ts
│   │   │   ├── SearchResults/
│   │   │   │   ├── SearchResults.tsx
│   │   │   │   ├── ResultItem.tsx
│   │   │   │   └── index.ts
│   │   │   ├── SearchFilters/
│   │   │   │   ├── SearchFilters.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Autocomplete/
│   │   │   │   ├── Autocomplete.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Facets/
│   │   │   │   ├── Facets.tsx
│   │   │   │   └── index.ts
│   │   │   ├── SavedSearches/
│   │   │   │   ├── SavedSearches.tsx
│   │   │   │   └── index.ts
│   │   │   └── RecentSearches/
│   │   │       ├── RecentSearches.tsx
│   │   │       └── index.ts
│   │   ├── settings/               # Feature-scoped: Settings
│   │   │   ├── GeneralSettings/
│   │   │   │   ├── GeneralSettings.tsx
│   │   │   │   └── index.ts
│   │   │   ├── NotificationSettings/
│   │   │   │   ├── NotificationSettings.tsx
│   │   │   │   └── index.ts
│   │   │   ├── SecuritySettings/
│   │   │   │   ├── SecuritySettings.tsx
│   │   │   │   └── index.ts
│   │   │   ├── PrivacySettings/
│   │   │   │   ├── PrivacySettings.tsx
│   │   │   │   └── index.ts
│   │   │   ├── SubscriptionSettings/
│   │   │   │   ├── SubscriptionSettings.tsx
│   │   │   │   └── index.ts
│   │   │   └── AppearanceSettings/
│   │   │       ├── AppearanceSettings.tsx
│   │   │       └── index.ts
│   │   ├── admin/                  # Feature-scoped: Admin
│   │   │   ├── Dashboard/
│   │   │   │   ├── AdminDashboard.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Moderation/
│   │   │   │   ├── ModerationQueue.tsx
│   │   │   │   ├── ReportItem.tsx
│   │   │   │   └── index.ts
│   │   │   ├── UserManagement/
│   │   │   │   ├── UserManagement.tsx
│   │   │   │   ├── UserRow.tsx
│   │   │   │   └── index.ts
│   │   │   ├── ContentManagement/
│   │   │   │   ├── ContentManagement.tsx
│   │   │   │   └── index.ts
│   │   │   ├── FeatureFlags/
│   │   │   │   ├── FeatureFlags.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Analytics/
│   │   │   │   ├── AdminAnalytics.tsx
│   │   │   │   └── index.ts
│   │   │   ├── SystemSettings/
│   │   │   │   ├── SystemSettings.tsx
│   │   │   │   └── index.ts
│   │   │   └── AuditLog/
│   │   │       ├── AuditLog.tsx
│   │   │       └── index.ts
│   │   ├── shared/                 # Shared components
│   │   │   ├── EmptyState/
│   │   │   │   ├── EmptyState.tsx
│   │   │   │   └── index.ts
│   │   │   ├── LoadingSkeleton/
│   │   │   │   ├── LoadingSkeleton.tsx
│   │   │   │   └── index.ts
│   │   │   ├── ErrorBoundary/
│   │   │   │   ├── ErrorBoundary.tsx
│   │   │   │   └── index.ts
│   │   │   ├── InfiniteScroll/
│   │   │   │   ├── InfiniteScroll.tsx
│   │   │   │   └── index.ts
│   │   │   ├── Pagination/
│   │   │   │   ├── Pagination.tsx
│   │   │   │   └── index.ts
│   │   │   ├── ConfirmationDialog/
│   │   │   │   ├── ConfirmationDialog.tsx
│   │   │   │   └── index.ts
│   │   │   └── CountdownTimer/
│   │   │       ├── CountdownTimer.tsx
│   │   │       └── index.ts
│   │   └── index.ts
│   ├── hooks/                      # Custom React hooks
│   │   ├── auth/
│   │   │   ├── useAuth.ts
│   │   │   ├── useSession.ts
│   │   │   ├── usePermissions.ts
│   │   │   └── useMFA.ts
│   │   ├── api/
│   │   │   ├── useApi.ts
│   │   │   ├── useMutation.ts
│   │   │   ├── useQuery.ts
│   │   │   └── useInfiniteQuery.ts
│   │   ├── websocket/
│   │   │   ├── useWebSocket.ts
│   │   │   └── usePresence.ts
│   │   ├── data/
│   │   │   ├── useBooks.ts
│   │   │   ├── useArticles.ts
│   │   │   ├── usePodcasts.ts
│   │   │   ├── useReadingRooms.ts
│   │   │   ├── useForest.ts
│   │   │   ├── useTournaments.ts
│   │   │   ├── useSeasons.ts
│   │   │   ├── useSearch.ts
│   │   │   └── useNotifications.ts
│   │   ├── ui/
│   │   │   ├── useTheme.ts
│   │   │   ├── useMediaQuery.ts
│   │   │   ├── useScroll.ts
│   │   │   ├── useClickOutside.ts
│   │   │   └── useDebounce.ts
│   │   ├── form/
│   │   │   ├── useForm.ts
│   │   │   ├── useField.ts
│   │   │   └── useValidation.ts
│   │   └── index.ts
│   ├── services/                   # API services
│   │   ├── api-client.ts
│   │   ├── api-types.ts
│   │   ├── auth.service.ts
│   │   ├── users.service.ts
│   │   ├── posts.service.ts
│   │   ├── books.service.ts
│   │   ├── articles.service.ts
│   │   ├── podcasts.service.ts
│   │   ├── reading-rooms.service.ts
│   │   ├── ai.service.ts
│   │   ├── forest.service.ts
│   │   ├── achievements.service.ts
│   │   ├── leaderboards.service.ts
│   │   ├── tournaments.service.ts
│   │   ├── seasons.service.ts
│   │   ├── content-seasons.service.ts
│   │   ├── search.service.ts
│   │   ├── notifications.service.ts
│   │   ├── payments.service.ts
│   │   ├── analytics.service.ts
│   │   ├── moderation.service.ts
│   │   ├── admin.service.ts
│   │   ├── media.service.ts
│   │   ├── upload.service.ts
│   │   ├── creator.service.ts
│   │   ├── websocket-client.ts
│   │   ├── interceptor.ts
│   │   └── index.ts
│   ├── store/                      # State management (Zustand)
│   │   ├── auth-store.ts
│   │   ├── user-store.ts
│   │   ├── notification-store.ts
│   │   ├── reading-store.ts
│   │   ├── player-store.ts
│   │   ├── ui-store.ts
│   │   ├── search-store.ts
│   │   ├── forest-store.ts
│   │   ├── tournament-store.ts
│   │   ├── season-store.ts
│   │   └── index.ts
│   ├── lib/                        # Libraries & utilities
│   │   ├── i18n/
│   │   │   ├── config.ts
│   │   │   ├── locale.ts
│   │   │   ├── translations/
│   │   │   │   ├── en.json
│   │   │   │   ├── ar.json
│   │   │   │   └── index.ts
│   │   │   └── index.ts
│   │   ├── validation/
│   │   │   ├── schemas.ts
│   │   │   ├── validators.ts
│   │   │   └── index.ts
│   │   ├── utils/
│   │   │   ├── date-formatter.ts
│   │   │   ├── text-truncate.ts
│   │   │   ├── slugify.ts
│   │   │   ├── error-handler.ts
│   │   │   ├── logger.ts
│   │   │   ├── performance.ts
│   │   │   └── index.ts
│   │   ├── constants/
│   │   │   ├── routes.ts
│   │   │   ├── api.ts
│   │   │   ├── config.ts
│   │   │   └── index.ts
│   │   └── providers/
│   │       ├── ThemeProvider.tsx
│   │       ├── QueryProvider.tsx
│   │       ├── WebSocketProvider.tsx
│   │       ├── AuthProvider.tsx
│   │       └── index.ts
│   ├── types/                      # TypeScript types
│   │   ├── auth.ts
│   │   ├── user.ts
│   │   ├── post.ts
│   │   ├── book.ts
│   │   ├── article.ts
│   │   ├── podcast.ts
│   │   ├── reading-room.ts
│   │   ├── forest.ts
│   │   ├── achievement.ts
│   │   ├── leaderboard.ts
│   │   ├── tournament.ts
│   │   ├── season.ts
│   │   ├── content-season.ts
│   │   ├── search.ts
│   │   ├── notification.ts
│   │   ├── payment.ts
│   │   ├── analytics.ts
│   │   ├── media.ts
│   │   ├── api.ts
│   │   ├── common.ts
│   │   └── index.ts
│   ├── middleware.ts               # Next.js Middleware
│   ├── middleware/
│   │   ├── auth.ts
│   │   ├── locale.ts
│   │   ├── redirect.ts
│   │   └── index.ts
│   ├── styles/                     # Global styles
│   │   ├── globals.css
│   │   ├── theme.css
│   │   ├── tailwind.css
│   │   └── fonts.css
│   └── config/                     # Configuration
│       ├── app.config.ts
│       ├── env.config.ts
│       ├── feature-flags.ts
│       └── index.ts
├── public/                         # Static assets
│   ├── fonts/
│   ├── images/
│   ├── icons/
│   ├── favicon.ico
│   └── robots.txt
├── tests/                          # Frontend tests
│   ├── unit/
│   ├── integration/
│   ├── e2e/
│   ├── fixtures/
│   ├── mocks/
│   ├── setup.ts
│   └── jest.config.ts
├── Dockerfile
├── Dockerfile.dev
├── next.config.js
├── tailwind.config.js
├── postcss.config.js
├── tsconfig.json
├── package.json
├── yarn.lock
├── .eslintrc.js
├── .prettierrc
└── .env.example
```

---

## 8. Design System Architecture

```text
apps/frontend/src/design-system/
├── tokens/
│   ├── colors/
│   │   ├── index.ts
│   │   ├── semantic.ts
│   │   ├── primitive.ts
│   │   └── contrast.ts
│   ├── typography/
│   │   ├── index.ts
│   │   ├── font-family.ts
│   │   ├── font-size.ts
│   │   ├── font-weight.ts
│   │   └── line-height.ts
│   ├── spacing/
│   │   ├── index.ts
│   │   └── scale.ts
│   ├── borders/
│   │   ├── index.ts
│   │   └── radius.ts
│   ├── shadows/
│   │   ├── index.ts
│   │   └── elevation.ts
│   ├── animation/
│   │   ├── index.ts
│   │   ├── duration.ts
│   │   └── easing.ts
│   ├── breakpoints/
│   │   ├── index.ts
│   │   └── queries.ts
│   └── z-index/
│       ├── index.ts
│       └── layers.ts
├── themes/
│   ├── index.ts
│   ├── light/
│   │   ├── index.ts
│   │   ├── colors.ts
│   │   └── variables.ts
│   ├── dark/
│   │   ├── index.ts
│   │   ├── colors.ts
│   │   └── variables.ts
│   └── system/
│       └── index.ts
├── icons/
│   ├── index.ts
│   ├── custom/
│   │   └── index.ts
│   └── lucide/
│       └── index.ts
├── components/
│   ├── index.ts
│   ├── primitives/
│   │   ├── Box/
│   │   ├── Flex/
│   │   ├── Grid/
│   │   ├── Container/
│   │   └── Text/
│   └── patterns/
│       ├── List/
│       ├── Card/
│       ├── Section/
│       ├── Container/
│       └── Grid/
└── guidelines/
    ├── colors.md
    ├── typography.md
    ├── spacing.md
    ├── components.md
    └── accessibility.md
```

---

## 9. Project Tree: AI Service (Python FastAPI)

```text
apps/ai-service/
├── app/
│   ├── api/
│   │   ├── v1/
│   │   │   ├── endpoints/
│   │   │   │   ├── chat.py
│   │   │   │   ├── summaries.py
│   │   │   │   ├── quizzes.py
│   │   │   │   ├── flashcards.py
│   │   │   │   ├── explanations.py
│   │   │   │   ├── embeddings.py
│   │   │   │   ├── search.py
│   │   │   │   ├── moderation.py
│   │   │   │   └── translations.py
│   │   │   └── __init__.py
│   │   └── __init__.py
│   ├── core/
│   │   ├── config.py
│   │   ├── logging.py
│   │   ├── security.py
│   │   ├── exceptions.py
│   │   ├── middleware.py
│   │   └── dependencies.py
│   ├── models/
│   │   ├── request_models.py
│   │   ├── response_models.py
│   │   ├── internal_models.py
│   │   └── schemas/
│   │       ├── chat.py
│   │       ├── summary.py
│   │       ├── quiz.py
│   │       ├── flashcard.py
│   │       ├── embedding.py
│   │       └── index.py
│   ├── services/
│   │   ├── __init__.py
│   │   ├── gateway.py
│   │   ├── orchestrator.py
│   │   ├── context_builder.py
│   │   ├── rag_pipeline.py
│   │   ├── embedding_service.py
│   │   ├── model_abstraction_layer.py
│   │   ├── moderation.py
│   │   ├── guardrails.py
│   │   ├── memory_service.py
│   │   ├── prompt_service.py
│   │   ├── tool_service.py
│   │   ├── agents/
│   │   │   ├── __init__.py
│   │   │   ├── base_agent.py
│   │   │   ├── reading_assistant.py
│   │   │   ├── quiz_generator.py
│   │   │   ├── summary_generator.py
│   │   │   └── concept_explainer.py
│   │   ├── providers/
│   │   │   ├── __init__.py
│   │   │   ├── base.py
│   │   │   ├── openai_provider.py
│   │   │   ├── anthropic_provider.py
│   │   │   ├── google_provider.py
│   │   │   ├── local_provider.py
│   │   │   ├── fallback_provider.py
│   │   │   └── factory.py
│   │   ├── caching/
│   │   │   ├── __init__.py
│   │   │   ├── cache_manager.py
│   │   │   ├── semantic_cache.py
│   │   │   └── ttl_cache.py
│   │   ├── streaming/
│   │   │   ├── __init__.py
│   │   │   ├── stream_manager.py
│   │   │   └── sse.py
│   │   ├── evaluation/
│   │   │   ├── __init__.py
│   │   │   ├── evaluator.py
│   │   │   ├── metrics.py
│   │   │   └── groundings.py
│   │   ├── telemetry/
│   │   │   ├── __init__.py
│   │   │   ├── metrics.py
│   │   │   ├── tracing.py
│   │   │   └── logging.py
│   │   └── queue/
│   │       ├── __init__.py
│   │       ├── worker.py
│   │       ├── jobs.py
│   │       └── tasks.py
│   ├── utils/
│   │   ├── token_counter.py
│   │   ├── validators.py
│   │   ├── text_utils.py
│   │   ├── json_utils.py
│   │   └── time_utils.py
│   └── __init__.py
├── prompts/
│   ├── summarization/
│   │   ├── v1.yaml
│   │   └── v2.yaml
│   ├── quiz_generation/
│   │   ├── v1.yaml
│   │   └── v2.yaml
│   ├── flashcard_generation/
│   │   ├── v1.yaml
│   │   └── v2.yaml
│   ├── explanation/
│   │   ├── v1.yaml
│   │   └── v2.yaml
│   ├── translation/
│   │   ├── v1.yaml
│   │   └── v2.yaml
│   ├── moderation/
│   │   └── v1.yaml
│   └── index.yaml
├── tests/
│   ├── unit/
│   ├── integration/
│   ├── e2e/
│   ├── fixtures/
│   └── conftest.py
├── scripts/
│   ├── start.sh
│   ├── test.sh
│   └── seed.sh
├── Dockerfile
├── Dockerfile.dev
├── requirements.txt
├── requirements-dev.txt
├── pyproject.toml
├── pytest.ini
├── .env.example
└── README.md
```

---

## 10. Shared Infrastructure (`internal/shared/`)

```text
shared/
├── middleware/
│   ├── auth.go                     # JWT validation
│   ├── rbac.go                     # RBAC enforcement
│   ├── cors.go                     # CORS configuration
│   ├── rate_limit.go               # Rate limiting
│   ├── request_id.go               # Request ID injection
│   ├── logger.go                   # Request logging
│   ├── recovery.go                 # Panic recovery
│   ├── timeout.go                  # Request timeout
│   └── metrics.go                  # Request metrics
├── errors/
│   ├── domain_error.go             # DomainError type
│   ├── http_mapper.go              # HTTP status mapping
│   ├── error_codes.go              # Error code constants
│   └── validation_errors.go        # Validation errors
├── events/
│   ├── event.go                    # Event interfaces
│   ├── event_types.go              # Event type constants
│   ├── outbox_publisher.go         # Outbox publisher
│   ├── outbox_relay.go             # Outbox relay worker
│   ├── consumer.go                 # Event consumer interfaces
│   └── dispatcher.go               # Event dispatcher
├── database/
│   ├── postgres.go                 # pgxpool setup
│   ├── transaction.go              # Transaction manager
│   ├── migrations.go               # Migration runner
│   ├── queries.go                  # Query utilities
│   ├── retry.go                    # Database retry
│   └── errors.go                   # Database errors
├── cache/
│   ├── redis.go                    # Redis client
│   ├── cache.go                    # Cache interfaces
│   ├── cache_aside.go              # Cache-aside pattern
│   ├── write_through.go            # Write-through pattern
│   ├── cache_manager.go            # Cache manager
│   ├── cache_invalidation.go       # Cache invalidation
│   └── metrics.go                  # Cache metrics
├── logger/
│   ├── logger.go                   # Logger interface
│   ├── zerolog.go                  # Zerolog implementation
│   ├── redaction.go                # PII redaction
│   ├── fields.go                   # Log fields
│   └── context.go                  # Context logging
├── tracing/
│   ├── otel.go                     # OpenTelemetry setup
│   ├── spans.go                    # Span utilities
│   ├── context.go                  # Trace context
│   └── attributes.go               # Span attributes
├── metrics/
│   ├── prometheus.go               # Prometheus registry
│   ├── http_metrics.go             # HTTP metrics
│   ├── db_metrics.go               # Database metrics
│   ├── cache_metrics.go            # Cache metrics
│   ├── event_metrics.go            # Event metrics
│   └── custom.go                   # Custom metrics
├── health/
│   ├── handler.go                  # Health check handlers
│   ├── checks.go                   # Health checks
│   └── status.go                   # Health status
├── pagination/
│   ├── pagination.go               # Pagination utilities
│   ├── cursor.go                   # Cursor-based pagination
│   ├── offset.go                   # Offset-based pagination
│   └── response.go                 # Paginated response
├── validation/
│   ├── validator.go                # Validation functions
│   ├── rules.go                    # Validation rules
│   ├── custom.go                   # Custom validators
│   └── errors.go                   # Validation errors
├── response/
│   ├── response.go                 # API response envelope
│   ├── error_response.go           # Error response
│   ├── success_response.go         # Success response
│   └── paginated_response.go       # Paginated response
├── feature_flags/
│   ├── manager.go                  # Feature flag manager
│   ├── flags.go                    # Flag definitions
│   ├── evaluator.go                # Flag evaluation
│   ├── cache.go                    # Flag cache
│   └── default.go                  # Default flags
├── circuit_breaker/
│   ├── circuit_breaker.go          # Circuit breaker
│   ├── states.go                   # Circuit states
│   ├── config.go                   # Configuration
│   └── metrics.go                  # Circuit metrics
├── retry/
│   ├── retry.go                    # Retry utilities
│   ├── backoff.go                  # Backoff strategies
│   ├── retryable.go                # Retryable operations
│   └── config.go                   # Retry configuration
├── idempotency/
│   ├── idempotency.go              # Idempotency keys
│   ├── cache.go                    # Idempotency cache
│   └── key_generator.go            # Key generation
├── scheduler/
│   ├── scheduler.go                # Distributed scheduler
│   ├── jobs.go                     # Job definitions
│   ├── lock.go                     # Distributed lock
│   └── metrics.go                  # Scheduler metrics
├── clock/
│   ├── clock.go                    # Time abstractions
│   ├── system.go                   # System clock
│   └── mock.go                     # Mock clock
├── audit/
│   ├── audit.go                    # Audit logging
│   ├── logger.go                   # Audit logger
│   ├── events.go                   # Audit events
│   └── store.go                    # Audit store
├── encryption/
│   ├── encryption.go               # Encryption utilities
│   ├── aes.go                      # AES encryption
│   ├── key_manager.go              # Key management
│   └── hashing.go                  # Hashing utilities
├── secrets/
│   ├── secrets.go                  # Secrets management
│   ├── vault.go                    # Vault integration
│   ├── kms.go                      # KMS integration
│   └── manager.go                  # Secrets manager
├── localization/
│   ├── localization.go             # Localization utilities
│   ├── i18n.go                     # i18n utilities
│   ├── locale.go                   # Locale management
│   └── translations.go             # Translation utilities
├── permissions/
│   ├── permissions.go              # Permission engine
│   ├── evaluator.go                # Permission evaluator
│   ├── policies.go                 # Permission policies
│   └── cache.go                    # Permission cache
├── storage/
│   ├── storage.go                  # Storage abstraction
│   ├── s3.go                       # S3 implementation
│   ├── local.go                    # Local implementation
│   └── presigned.go                # Presigned URLs
├── upload/
│   ├── upload.go                   # Upload utilities
│   ├── presigned.go                # Presigned uploads
│   ├── chunked.go                  # Chunked uploads
│   └── validation.go               # Upload validation
├── images/
│   ├── image.go                    # Image processing
│   ├── resize.go                   # Image resize
│   ├── crop.go                     # Image crop
│   ├── format.go                   # Image format
│   └── metadata.go                 # Image metadata
├── email/
│   ├── email.go                    # Email utilities
│   ├── templates.go                # Email templates
│   ├── sender.go                   # Email sender
│   └── validation.go               # Email validation
├── queue/
│   ├── queue.go                    # Queue interfaces
│   ├── redis_queue.go              # Redis queue
│   ├── worker.go                   # Queue worker
│   ├── jobs.go                     # Job definitions
│   └── dlq.go                      # Dead letter queue
├── lock/
│   ├── lock.go                     # Distributed lock
│   ├── redis_lock.go               # Redis implementation
│   ├── mutex.go                    # Distributed mutex
│   └── semaphore.go                # Distributed semaphore
└── testing/
    ├── testing.go                  # Test utilities
    ├── mocks.go                    # Mock generators
    ├── fixtures.go                 # Test fixtures
    ├── factories.go                # Test factories
    └── assertions.go               # Custom assertions
```

---

## 11. Infrastructure Configuration

### 11.1 Kubernetes Manifests

```text
infrastructure/kubernetes/
├── base/
│   ├── namespace.yaml
│   ├── ingress.yaml
│   ├── secrets.yaml
│   ├── configmap.yaml
│   ├── backend/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   ├── hpa.yaml
│   │   └── pdb.yaml
│   ├── frontend/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── hpa.yaml
│   ├── ai-service/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── hpa.yaml
│   ├── postgres/
│   │   ├── statefulset.yaml
│   │   ├── service.yaml
│   │   ├── backup.yaml
│   │   └── restore.yaml
│   ├── redis/
│   │   ├── deployment.yaml
│   │   └── service.yaml
│   ├── opensearch/
│   │   ├── statefulset.yaml
│   │   └── service.yaml
│   ├── monitoring/
│   │   ├── prometheus.yaml
│   │   ├── grafana.yaml
│   │   └── opentelemetry.yaml
│   └── cert-manager/
│       ├── issuer.yaml
│       └── certificate.yaml
├── overlays/
│   ├── dev/
│   │   ├── kustomization.yaml
│   │   ├── patches.yaml
│   │   └── replicas.yaml
│   ├── staging/
│   │   ├── kustomization.yaml
│   │   ├── patches.yaml
│   │   └── replicas.yaml
│   └── production/
│       ├── kustomization.yaml
│       ├── patches.yaml
│       └── replicas.yaml
└── helm/
    ├── backend/
    │   ├── Chart.yaml
    │   ├── values.yaml
    │   └── templates/
    ├── frontend/
    │   ├── Chart.yaml
    │   ├── values.yaml
    │   └── templates/
    └── ai-service/
        ├── Chart.yaml
        ├── values.yaml
        └── templates/
```

### 11.2 Monitoring & Observability

```text
infrastructure/monitoring/
├── prometheus/
│   ├── prometheus.yml
│   ├── rules/
│   │   ├── alert.rules.yml
│   │   └── recording.rules.yml
│   └── targets/
│       ├── backend.yml
│       ├── frontend.yml
│       └── ai-service.yml
├── grafana/
│   ├── dashboards/
│   │   ├── backend.json
│   │   ├── frontend.json
│   │   ├── ai-service.json
│   │   ├── database.json
│   │   ├── redis.json
│   │   ├── opensearch.json
│   │   └── platform.json
│   ├── datasources/
│   │   ├── prometheus.yml
│   │   └── opensearch.yml
│   └── provisioning/
├── opentelemetry/
│   ├── collector.yml
│   └── agents.yml
└── alerts/
    ├── backend.yml
    ├── database.yml
    └── platform.yml
```

### 11.3 Terraform

```text
infrastructure/terraform/
├── modules/
│   ├── networking/
│   │   ├── vpc.tf
│   │   ├── subnets.tf
│   │   ├── security_groups.tf
│   │   └── outputs.tf
│   ├── database/
│   │   ├── postgres.tf
│   │   ├── backups.tf
│   │   └── outputs.tf
│   ├── redis/
│   │   ├── redis.tf
│   │   └── outputs.tf
│   ├── opensearch/
│   │   ├── opensearch.tf
│   │   └── outputs.tf
│   ├── kubernetes/
│   │   ├── cluster.tf
│   │   ├── node_pools.tf
│   │   └── outputs.tf
│   └── monitoring/
│       ├── prometheus.tf
│       ├── grafana.tf
│       └── outputs.tf
├── environments/
│   ├── dev/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── terraform.tfvars
│   ├── staging/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── terraform.tfvars
│   └── production/
│       ├── main.tf
│       ├── variables.tf
│       └── terraform.tfvars
└── global/
    ├── variables.tf
    └── outputs.tf
```

---

## 12. Testing Infrastructure

```text
tests/
├── unit/
│   ├── backend/
│   │   ├── auth/
│   │   ├── users/
│   │   ├── books/
│   │   ├── articles/
│   │   ├── podcasts/
│   │   ├── reading_rooms/
│   │   ├── ai/
│   │   ├── forest/
│   │   ├── tournaments/
│   │   ├── seasons/
│   │   ├── search/
│   │   ├── notifications/
│   │   ├── payments/
│   │   ├── analytics/
│   │   ├── moderation/
│   │   └── admin/
│   └── frontend/
│       ├── components/
│       ├── hooks/
│       ├── services/
│       ├── store/
│       └── utils/
├── integration/
│   ├── backend/
│   │   ├── api/
│   │   ├── database/
│   │   ├── events/
│   │   └── workflows/
│   └── frontend/
│       ├── api/
│       └── workflows/
├── e2e/
│   ├── specs/
│   │   ├── auth.spec.ts
│   │   ├── reading.spec.ts
│   │   ├── competition.spec.ts
│   │   └── search.spec.ts
│   ├── fixtures/
│   └── playwright.config.ts
├── load/
│   ├── scripts/
│   │   ├── auth.js
│   │   ├── reading.js
│   │   ├── search.js
│   │   └── competitions.js
│   └── reports/
├── performance/
│   ├── scripts/
│   └── reports/
├── contract/
│   ├── backend/
│   └── frontend/
├── mocks/
│   ├── backend/
│   └── frontend/
├── factories/
│   ├── backend/
│   └── frontend/
└── fixtures/
    ├── backend/
    └── frontend/
```

---

## 13. Dependencies & Module Relationships

### 13.1 Backend Module Dependencies

```text
auth → (no domain dependencies)
users → auth
posts → auth, users
creator_profiles → auth, users, posts
content_visibility → auth, users, posts
content_permissions → auth, users, content_visibility
followers → auth, users
books → auth, users, content_visibility, content_permissions
articles → auth, users, books, content_visibility, content_permissions
podcasts → auth, users, books, articles, content_visibility, content_permissions
reading_rooms → auth, users, books, articles, podcasts, content_visibility, content_permissions
media → auth, users, storage
uploads → auth, users, storage, media
drafts → auth, users, books, articles, podcasts
publishing → auth, users, drafts, books, articles, podcasts
ai → auth, users, books, articles, podcasts, reading_rooms
forest → auth, users, books, articles, podcasts, reading_rooms, ai, tournaments
achievements → auth, users, forest
leaderboards → auth, users, forest
tournaments → auth, users, forest, achievements, leaderboards, seasons
seasons → auth, users, books, articles, podcasts, reading_rooms, forest, tournaments, achievements, leaderboards
content_waves → auth, users, books, articles, podcasts, forest, search
calendar → auth, users, seasons
taxonomy → auth, users, books, articles, podcasts, forest
localization → auth, users, books, articles, podcasts
search → auth, users, books, articles, podcasts, reading_rooms, forest, seasons, content_waves, taxonomy
recommendation → auth, users, search, forest
discovery → auth, users, search, forest, recommendation
notifications → auth, users, (all modules via events)
payments → auth, users
analytics → auth, users, (all modules)
reporting → auth, users, analytics
badges → auth, users, achievements
moderation → auth, users, (all modules via reports)
admin → auth, users, (all modules via read-views)
```

### 13.2 Frontend Layer Dependencies

```text
Presentation Layer (app/) → Application Layer (components/)
Application Layer (components/) → Feature Layer (feature components)
Feature Layer → Shared Layer (shared components, hooks, services, store)
Shared Layer → Design System (ui components, tokens, themes)
Services → API Client
Hooks → Services, Store
Store → Services
```

### 13.3 Event Dependencies (Outbox)

```text
auth → user.registered → notifications, users
users → user.profile_updated → notifications, search
posts → post.created → notifications, search
posts → post.updated → notifications, search
posts → post.deleted → notifications, search
posts → post.comment_created → notifications
posts → post.like_created → notifications
followers → follow.created → notifications
followers → follow.removed → notifications
books → content.chapter_read → forest, achievements
books → content.book_published → search, notifications
books → content.book_updated → search
books → content.book_completed → forest, achievements, notifications
books → content.highlight_created → achievements
books → content.review_created → notifications
books → content.bookmark_created → notifications
articles → article.published → search, notifications
articles → article.updated → search
articles → article.comment_created → notifications
articles → article.like_created → notifications
articles → article.bookmark_created → notifications
podcasts → podcast.published → search, notifications
podcasts → podcast.updated → search
podcasts → episode.published → search, notifications
podcasts → episode.updated → search
podcasts → content.episode_listened → forest, achievements
podcasts → content.episode_bookmarked → notifications
reading_rooms → room.created → notifications
reading_rooms → room.updated → notifications
reading_rooms → room.member_joined → forest, notifications
reading_rooms → room.member_left → notifications
reading_rooms → room.session_participated → forest, achievements
reading_rooms → room.message_created → notifications
reading_rooms → room.poll_created → notifications
reading_rooms → room.announcement_created → notifications
ai → ai.conversation_created → notifications
ai → ai.message_exchanged → forest, achievements
ai → ai.session_completed → forest, achievements
forest → knowledge_forest.milestone_reached → notifications
forest → knowledge_forest.category_unlocked → notifications, achievements
achievements → achievement.unlocked → notifications, leaderboards
leaderboards → leaderboard.ranking_updated → notifications
tournaments → competition.tournament_created → notifications
tournaments → competition.tournament_completed → forest, achievements, leaderboards, notifications
tournaments → competition.match_completed → notifications
tournaments → competition.appeal_created → notifications
tournaments → competition.appeal_resolved → notifications
seasons → season.activated → notifications, all modules
seasons → season.completed → notifications, all modules
seasons → season.phase_changed → notifications, all modules
seasons → season.rewards_published → achievements, notifications
seasons → season.titles_granted → notifications
seasons → learning_continuity.updated → notifications
seasons → learning_continuity.reset → notifications
seasons → freeze_token.consumed → notifications
seasons → freeze_token.expired → notifications
content_waves → content_season.created → notifications, search
content_waves → content_season.updated → notifications, search
content_waves → content_season.item_added → notifications
content_waves → content_season.item_removed → notifications
search → search.query_submitted → analytics
search → search.completed → analytics
search → search.result_clicked → analytics, recommendations
search → search.suggestion_selected → analytics
search → search.autocomplete_used → analytics
search → search.saved_search_created → notifications
notifications → notification.created → analytics
notifications → notification.delivered → analytics
notifications → notification.read → analytics
notifications → notification.dismissed → analytics
notifications → notification.digest_generated → analytics
notifications → notification.digest_delivered → analytics
notifications → notification.digest_read → analytics
payments → subscription.activated → auth, notifications
payments → subscription.cancelled → auth, notifications
payments → subscription.updated → notifications
payments → invoice.paid → notifications
payments → invoice.failed → notifications
analytics → analytics.report_generated → notifications
moderation → moderation.report_created → notifications, moderation
moderation → moderation.report_resolved → notifications
moderation → moderation.moderation_action → notifications
admin → admin.feature_flag_updated → all modules
admin → admin.config_updated → all modules
```

---

## 14. Implementation Roadmap

### Phase 0: Infrastructure & Setup (Weeks 1-2)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up monorepo structure | All directories | None |
| 2 | Set up CI/CD pipeline | `.github/workflows/` | None |
| 3 | Set up Kubernetes manifests | `infrastructure/k8s/` | None |
| 4 | Set up Terraform | `infrastructure/terraform/` | None |
| 5 | Set up monitoring stack | `infrastructure/monitoring/` | None |
| 6 | Initialize Go modules | `apps/backend/go.mod` | None |
| 7 | Initialize Next.js project | `apps/frontend/package.json` | None |
| 8 | Initialize Python project | `apps/ai-service/requirements.txt` | None |

### Phase 1: Shared Kernel & Infrastructure (Weeks 3-4)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up PostgreSQL connection | `internal/shared/database/postgres.go` | Phase 0 |
| 2 | Set up Redis client | `internal/shared/cache/redis.go` | Phase 0 |
| 3 | Set up structured logging | `internal/shared/logger/logger.go` | Phase 0 |
| 4 | Set up error handling | `internal/shared/errors/domain_error.go` | Phase 0 |
| 5 | Set up request ID middleware | `internal/shared/middleware/request_id.go` | Phase 0 |
| 6 | Set up CORS middleware | `internal/shared/middleware/cors.go` | Phase 0 |
| 7 | Set up health checks | `internal/shared/health/handler.go` | Phase 0 |
| 8 | Set up OpenTelemetry tracing | `internal/shared/tracing/otel.go` | Phase 0 |
| 9 | Set up Prometheus metrics | `internal/shared/metrics/prometheus.go` | Phase 0 |
| 10 | Set up validation | `internal/shared/validation/validator.go` | Phase 0 |
| 11 | Set up API response envelope | `internal/shared/response/response.go` | Phase 0 |
| 12 | Set up feature flags | `internal/shared/feature_flags/manager.go` | Phase 0 |
| 13 | Set up distributed locks | `internal/shared/lock/redis_lock.go` | Phase 0 |
| 14 | Set up background queue | `internal/shared/queue/redis_queue.go` | Phase 0 |
| 15 | Set up scheduler | `internal/shared/scheduler/scheduler.go` | Phase 0 |

### Phase 2: Authentication & Identity (Weeks 5-6)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up `auth` module domain | `modules/auth/domain/*.go` | Phase 1 |
| 2 | Set up `auth` module application | `modules/auth/application/*.go` | Phase 1 |
| 3 | Set up `auth` module repository | `modules/auth/infrastructure/repository/*.go` | Phase 1 |
| 4 | Set up password hashing | `modules/auth/infrastructure/hasher/argon2id.go` | Phase 1 |
| 5 | Set up JWT token generation | `modules/auth/application/service_impl.go` | Phase 1 |
| 6 | Set up authentication middleware | `internal/shared/middleware/auth.go` | Phase 1 |
| 7 | Set up RBAC middleware | `internal/shared/middleware/rbac.go` | Phase 1 |
| 8 | Set up OAuth integration | `modules/auth/interfaces/handler/oauth_handler.go` | Phase 1 |
| 9 | Set up session management | `modules/auth/application/session_service.go` | Phase 1 |
| 10 | Set up `users` module | `modules/users/` | Phase 1 |
| 11 | Set up `followers` module | `modules/followers/` | Phase 1 |
| 12 | Set up API routes | `modules/auth/interfaces/routes.go` | Phase 1 |

### Phase 3: User Posts & Creator Tools (Weeks 7-8)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up `posts` module | `modules/posts/` | Phase 2 |
| 2 | Set up post visibility | `modules/posts/domain/post_visibility.go` | Phase 2 |
| 3 | Set up post comments | `modules/posts/application/comment_service.go` | Phase 2 |
| 4 | Set up post likes | `modules/posts/application/like_service.go` | Phase 2 |
| 5 | Set up `creator_profiles` module | `modules/creator_profiles/` | Phase 2 |
| 6 | Set up `content_visibility` module | `modules/content_visibility/` | Phase 2 |
| 7 | Set up `content_permissions` module | `modules/content_permissions/` | Phase 2 |
| 8 | Set up post API handlers | `modules/posts/interfaces/handler/` | Phase 2 |

### Phase 4: Books Module (Weeks 9-10)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up `books` module domain | `modules/books/domain/*.go` | Phase 3 |
| 2 | Set up `books` module application | `modules/books/application/*.go` | Phase 3 |
| 3 | Set up `books` module repository | `modules/books/infrastructure/repository/*.go` | Phase 3 |
| 4 | Set up book caching | `modules/books/infrastructure/cache/book_cache.go` | Phase 3 |
| 5 | Set up EPUB parser worker | `modules/books/workers/book_parser_worker.go` | Phase 3 |
| 6 | Set up book API handlers | `modules/books/interfaces/handler/book_handler.go` | Phase 3 |
| 7 | Set up reading progress API | `modules/books/interfaces/handler/reading_handler.go` | Phase 3 |
| 8 | Set up annotation API | `modules/books/interfaces/handler/annotation_handler.go` | Phase 3 |
| 9 | Set up Outbox events | `modules/books/domain/events.go` | Phase 3 |
| 10 | Set up favorites, collections | `modules/books/application/favorite_service.go` | Phase 3 |

### Phase 5: Articles Module (Week 11)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up `articles` module domain | `modules/articles/domain/*.go` | Phase 4 |
| 2 | Set up `articles` module application | `modules/articles/application/*.go` | Phase 4 |
| 3 | Set up `articles` module repository | `modules/articles/infrastructure/repository/*.go` | Phase 4 |
| 4 | Set up article API handlers | `modules/articles/interfaces/handler/article_handler.go` | Phase 4 |
| 5 | Set up comment API | `modules/articles/interfaces/handler/comment_handler.go` | Phase 4 |
| 6 | Set up Outbox events | `modules/articles/domain/events.go` | Phase 4 |
| 7 | Set up citations/references | `modules/articles/application/citation_service.go` | Phase 4 |

### Phase 6: Podcasts Module (Week 12)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up `podcasts` module domain | `modules/podcasts/domain/*.go` | Phase 5 |
| 2 | Set up `podcasts` module application | `modules/podcasts/application/*.go` | Phase 5 |
| 3 | Set up `podcasts` module repository | `modules/podcasts/infrastructure/repository/*.go` | Phase 5 |
| 4 | Set up audio storage | `modules/podcasts/infrastructure/storage/audio_storage.go` | Phase 5 |
| 5 | Set up audio processing worker | `modules/podcasts/workers/audio_processing_worker.go` | Phase 5 |
| 6 | Set up transcript service | `modules/podcasts/application/transcript_service.go` | Phase 5 |
| 7 | Set up API handlers | `modules/podcasts/interfaces/handler/*.go` | Phase 5 |

### Phase 7: Reading Rooms Module (Weeks 13-14)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up `reading_rooms` module domain | `modules/reading_rooms/domain/*.go` | Phase 6 |
| 2 | Set up `reading_rooms` module application | `modules/reading_rooms/application/*.go` | Phase 6 |
| 3 | Set up `reading_rooms` module repository | `modules/reading_rooms/infrastructure/repository/*.go` | Phase 6 |
| 4 | Set up Redis Pub/Sub | `modules/reading_rooms/infrastructure/pubsub/room_pubsub.go` | Phase 6 |
| 5 | Set up presence management | `modules/reading_rooms/infrastructure/presence/presence_manager.go` | Phase 6 |
| 6 | Set up WebSocket handler | `modules/reading_rooms/interfaces/handler/ws_handler.go` | Phase 6 |
| 7 | Set up REST API handlers | `modules/reading_rooms/interfaces/handler/room_handler.go` | Phase 6 |
| 8 | Set up invitation service | `modules/reading_rooms/application/invitation_service.go` | Phase 6 |

### Phase 8: AI System (Weeks 15-17)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up Python FastAPI service | `apps/ai-service/app/` | Phase 0 |
| 2 | Set up AI Gateway | `apps/ai-service/app/services/gateway.py` | Phase 0 |
| 3 | Set up AI Orchestrator | `apps/ai-service/app/services/orchestrator.py` | Phase 0 |
| 4 | Set up RAG pipeline | `apps/ai-service/app/services/rag_pipeline.py` | Phase 4, 5, 6 |
| 5 | Set up embedding service | `apps/ai-service/app/services/embedding_service.py` | Phase 4, 5, 6 |
| 6 | Set up Model Abstraction Layer | `apps/ai-service/app/services/model_abstraction_layer.py` | Phase 0 |
| 7 | Set up Provider Adapters | `apps/ai-service/app/services/providers/*.py` | Phase 0 |
| 8 | Set up agents | `apps/ai-service/app/services/agents/*.py` | Phase 0 |
| 9 | Set up memory service | `apps/ai-service/app/services/memory_service.py` | Phase 0 |
| 10 | Set up `ai` module Go client | `modules/ai/` | Phase 7 |
| 11 | Set up conversation management | `modules/ai/application/conversation_service.go` | Phase 7 |
| 12 | Set up quota enforcement | `modules/ai/application/quota_service.go` | Phase 7 |

### Phase 9: Knowledge Forest (Weeks 18-20)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up `forest` module domain | `modules/forest/domain/*.go` | Phase 8 |
| 2 | Set up Knowledge Score ledger | `modules/forest/domain/knowledge_score.go` | Phase 8 |
| 3 | Set up Knowledge Score service | `modules/forest/application/score_service.go` | Phase 8 |
| 4 | Set up `achievements` module | `modules/achievements/` | Phase 8 |
| 5 | Set up `leaderboards` module | `modules/leaderboards/` | Phase 8 |
| 6 | Set up event consumers | `modules/forest/consumers/*.go` | Phase 8 |
| 7 | Set up Leaderboard snapshot worker | `modules/forest/workers/leaderboard_snapshot_worker.go` | Phase 8 |
| 8 | Set up API handlers | `modules/forest/interfaces/handler/*.go` | Phase 8 |

### Phase 10: Educational Competitions (Weeks 21-22)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up `tournaments` module domain | `modules/tournaments/domain/*.go` | Phase 9 |
| 2 | Set up `tournaments` module application | `modules/tournaments/application/*.go` | Phase 9 |
| 3 | Set up bracket generation | `modules/tournaments/application/bracket_service.go` | Phase 9 |
| 4 | Set up matchmaking service | `modules/tournaments/application/matchmaking_service.go` | Phase 9 |
| 5 | Set up repository | `modules/tournaments/infrastructure/repository/*.go` | Phase 9 |
| 6 | Set up divisions/titles | `modules/tournaments/domain/division.go` | Phase 9 |
| 7 | Set up API handlers | `modules/tournaments/interfaces/handler/*.go` | Phase 9 |

### Phase 11: Seasons & Content Waves (Weeks 23-24)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up `seasons` module domain | `modules/seasons/domain/*.go` | Phase 10 |
| 2 | Set up `seasons` module application | `modules/seasons/application/*.go` | Phase 10 |
| 3 | Set up continuity service | `modules/seasons/application/continuity_service.go` | Phase 10 |
| 4 | Set up freeze token service | `modules/seasons/application/freeze_token_service.go` | Phase 10 |
| 5 | Set up `content_waves` module | `modules/content_waves/` | Phase 10 |
| 6 | Set up calendar transition worker | `modules/seasons/workers/calendar_transition_worker.go` | Phase 10 |
| 7 | Set up API handlers | `modules/seasons/interfaces/handler/*.go` | Phase 10 |

### Phase 12: Search & Discovery (Weeks 25-26)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up `search` module domain | `modules/search/domain/*.go` | Phase 11 |
| 2 | Set up `search` module application | `modules/search/application/*.go` | Phase 11 |
| 3 | Set up OpenSearch client | `modules/search/infrastructure/client/opensearch_client.go` | Phase 11 |
| 4 | Set up indexing service | `modules/search/application/index_service.go` | Phase 11 |
| 5 | Set up query service | `modules/search/application/query_service.go` | Phase 11 |
| 6 | Set up ranking service | `modules/search/application/ranking_service.go` | Phase 11 |
| 7 | Set up recommendation service | `modules/search/application/recommendation_service.go` | Phase 11 |
| 8 | Set up `recommendation` module | `modules/recommendation/` | Phase 11 |
| 9 | Set up `discovery` module | `modules/discovery/` | Phase 11 |
| 10 | Set up API handlers | `modules/search/interfaces/handler/*.go` | Phase 11 |

### Phase 13: Notifications & Communication (Weeks 27-28)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up `notifications` module domain | `modules/notifications/domain/*.go` | Phase 12 |
| 2 | Set up `notifications` module application | `modules/notifications/application/*.go` | Phase 12 |
| 3 | Set up repository | `modules/notifications/infrastructure/repository/*.go` | Phase 12 |
| 4 | Set up delivery channels | `modules/notifications/infrastructure/channels/*.go` | Phase 12 |
| 5 | Set up template engine | `modules/notifications/infrastructure/templates/template_engine.go` | Phase 12 |
| 6 | Set up event consumer | `modules/notifications/consumers/event_consumer.go` | Phase 12 |
| 7 | Set up digest service | `modules/notifications/application/digest_service.go` | Phase 12 |
| 8 | Set up API handlers | `modules/notifications/interfaces/handler/*.go` | Phase 12 |

### Phase 14: Payments & Subscriptions (Weeks 29-30)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up `payments` module domain | `modules/payments/domain/*.go` | Phase 13 |
| 2 | Set up `payments` module application | `modules/payments/application/*.go` | Phase 13 |
| 3 | Set up Stripe client | `modules/payments/infrastructure/client/stripe_client.go` | Phase 13 |
| 4 | Set up repository | `modules/payments/infrastructure/repository/*.go` | Phase 13 |
| 5 | Set up webhook handler | `modules/payments/interfaces/handler/webhook_handler.go` | Phase 13 |
| 6 | Set up subscription service | `modules/payments/application/subscription_service.go` | Phase 13 |
| 7 | Set up API handlers | `modules/payments/interfaces/handler/payment_handler.go` | Phase 13 |

### Phase 15: Analytics, Moderation & Admin (Weeks 31-33)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up `analytics` module | `modules/analytics/` | Phase 14 |
| 2 | Set up `reporting` module | `modules/reporting/` | Phase 14 |
| 3 | Set up `moderation` module | `modules/moderator/` | Phase 14 |
| 4 | Set up `badges` module | `modules/badges/` | Phase 14 |
| 5 | Set up `admin` module | `modules/admin/` | Phase 14 |
| 6 | Set up `taxonomy` module | `modules/taxonomy/` | Phase 14 |
| 7 | Set up `localization` module | `modules/localization/` | Phase 14 |
| 8 | Set up API handlers | `modules/admin/interfaces/handler/*.go` | Phase 14 |

### Phase 16: Media & Uploads (Weeks 34-35)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up `media` module | `modules/media/` | Phase 15 |
| 2 | Set up `uploads` module | `modules/uploads/` | Phase 15 |
| 3 | Set up image processing | `modules/media/infrastructure/processor/image_processor.go` | Phase 15 |
| 4 | Set up video processing | `modules/media/infrastructure/processor/video_processor.go` | Phase 15 |
| 5 | Set up presigned URLs | `modules/uploads/application/presigned_service.go` | Phase 15 |
| 6 | Set up API handlers | `modules/media/interfaces/handler/*.go` | Phase 15 |

### Phase 17: Frontend Foundation (Weeks 36-40)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up routing structure | `apps/frontend/src/app/` | Phase 0 |
| 2 | Set up design system | `apps/frontend/src/design-system/` | Phase 0 |
| 3 | Set up UI components | `apps/frontend/src/components/ui/` | Phase 0 |
| 4 | Set up authentication UI | `apps/frontend/src/components/auth/` | Phase 2 |
| 5 | Set up API services | `apps/frontend/src/services/` | Phase 2 |
| 6 | Set up state management | `apps/frontend/src/store/` | Phase 0 |
| 7 | Set up custom hooks | `apps/frontend/src/hooks/` | Phase 0 |

### Phase 18: Frontend Features (Weeks 41-52)

| Priority | Task | Files Affected | Dependencies |
|---|---|---|---|
| 1 | Set up Books UI | `apps/frontend/src/components/books/` + pages | Phase 17 |
| 2 | Set up Articles UI | `apps/frontend/src/components/articles/` + pages | Phase 17 |
| 3 | Set up Podcasts UI | `apps/frontend/src/components/podcasts/` + pages | Phase 17 |
| 4 | Set up Reading Rooms UI | `apps/frontend/src/components/reading-rooms/` + pages | Phase 17 |
| 5 | Set up AI UI | `apps/frontend/src/components/ai/` + pages | Phase 17 |
| 6 | Set up Knowledge Forest UI | `apps/frontend/src/components/forest/` + pages | Phase 17 |
| 7 | Set up Competitions UI | `apps/frontend/src/components/tournaments/` + pages | Phase 17 |
| 8 | Set up Seasons UI | `apps/frontend/src/components/seasons/` + pages | Phase 17 |
| 9 | Set up Posts UI | `apps/frontend/src/components/posts/` + pages | Phase 17 |
| 10 | Set up Publishing Dashboard | `apps/frontend/src/components/creator/` + pages | Phase 17 |
| 11 | Set up Search UI | `apps/frontend/src/components/search/` + pages | Phase 17 |
| 12 | Set up Notifications UI | `apps/frontend/src/components/notifications/` + pages | Phase 17 |
| 13 | Set up Profile & Settings | `apps/frontend/src/components/profile/` + pages | Phase 17 |
| 14 | Set up Admin Portal | `apps/frontend/src/components/admin/` + pages | Phase 17 |
| 15 | Set up Moderation UI | `apps/frontend/src/components/moderator/` + pages | Phase 17 |

---

## 15. Implementation Checklist

### Phase 0: Infrastructure
- [ ] Set up monorepo
- [ ] Set up CI/CD
- [ ] Set up Kubernetes manifests
- [ ] Set up Terraform
- [ ] Set up monitoring stack
- [ ] Initialize Go modules
- [ ] Initialize Next.js
- [ ] Initialize Python

### Phase 1: Shared Kernel
- [ ] PostgreSQL connection
- [ ] Redis client
- [ ] Structured logging
- [ ] Error handling
- [ ] Middleware (request_id, CORS)
- [ ] Health checks
- [ ] OpenTelemetry tracing
- [ ] Prometheus metrics
- [ ] Validation
- [ ] Response envelope
- [ ] Feature flags
- [ ] Distributed locks
- [ ] Background queue
- [ ] Scheduler

### Phase 2: Authentication
- [ ] Auth domain
- [ ] Auth application
- [ ] Auth repository
- [ ] Password hashing
- [ ] JWT generation
- [ ] Auth middleware
- [ ] RBAC middleware
- [ ] OAuth integration
- [ ] Session management
- [ ] Users module
- [ ] Followers module

### Phase 3: User Posts & Creator Tools
- [ ] Posts module
- [ ] Post visibility
- [ ] Post comments
- [ ] Post likes
- [ ] Creator profiles
- [ ] Content visibility
- [ ] Content permissions
- [ ] Post API handlers

### Phase 4: Books
- [ ] Books domain
- [ ] Books application
- [ ] Books repository
- [ ] Book caching
- [ ] EPUB parser worker
- [ ] Book API
- [ ] Reading progress API
- [ ] Annotation API
- [ ] Outbox events
- [ ] Favorites & Collections

### Phase 5: Articles
- [ ] Articles domain
- [ ] Articles application
- [ ] Articles repository
- [ ] Article API
- [ ] Comment API
- [ ] Outbox events
- [ ] Citations & References

### Phase 6: Podcasts
- [ ] Podcasts domain
- [ ] Podcasts application
- [ ] Podcasts repository
- [ ] Audio storage
- [ ] Audio processing worker
- [ ] Transcript service
- [ ] API handlers

### Phase 7: Reading Rooms
- [ ] Reading Rooms domain
- [ ] Reading Rooms application
- [ ] Reading Rooms repository
- [ ] Redis Pub/Sub
- [ ] Presence management
- [ ] WebSocket handler
- [ ] REST API
- [ ] Invitation service

### Phase 8: AI System
- [ ] Python FastAPI service
- [ ] AI Gateway
- [ ] AI Orchestrator
- [ ] RAG pipeline
- [ ] Embedding service
- [ ] Model Abstraction Layer
- [ ] Provider Adapters
- [ ] Agents
- [ ] Memory service
- [ ] AI module (Go client)
- [ ] Conversation management
- [ ] Quota enforcement

### Phase 9: Knowledge Forest
- [ ] Forest domain
- [ ] Knowledge Score ledger
- [ ] Knowledge Score service
- [ ] Achievements module
- [ ] Leaderboards module
- [ ] Event consumers
- [ ] Leaderboard snapshot worker
- [ ] API handlers

### Phase 10: Educational Competitions
- [ ] Tournaments domain
- [ ] Tournaments application
- [ ] Bracket generation
- [ ] Matchmaking
- [ ] Repository
- [ ] Divisions & Titles
- [ ] API handlers

### Phase 11: Seasons & Content Waves
- [ ] Seasons domain
- [ ] Seasons application
- [ ] Continuity service
- [ ] Freeze token service
- [ ] Content Waves module
- [ ] Calendar transition worker
- [ ] API handlers

### Phase 12: Search & Discovery
- [ ] Search domain
- [ ] Search application
- [ ] OpenSearch client
- [ ] Indexing service
- [ ] Query service
- [ ] Ranking service
- [ ] Recommendation service
- [ ] Recommendation module
- [ ] Discovery module
- [ ] API handlers

### Phase 13: Notifications
- [ ] Notifications domain
- [ ] Notifications application
- [ ] Repository
- [ ] Delivery channels
- [ ] Template engine
- [ ] Event consumer
- [ ] Digest service
- [ ] API handlers

### Phase 14: Payments
- [ ] Payments domain
- [ ] Payments application
- [ ] Stripe client
- [ ] Repository
- [ ] Webhook handler
- [ ] Subscription service
- [ ] API handlers

### Phase 15: Analytics, Moderation & Admin
- [ ] Analytics module
- [ ] Reporting module
- [ ] Moderation module
- [ ] Badges module
- [ ] Admin module
- [ ] Taxonomy module
- [ ] Localization module
- [ ] API handlers

### Phase 16: Media & Uploads
- [ ] Media module
- [ ] Uploads module
- [ ] Image processing
- [ ] Video processing
- [ ] Presigned URLs
- [ ] API handlers

### Phase 17: Frontend Foundation
- [ ] Routing structure
- [ ] Design system
- [ ] UI components
- [ ] Authentication UI
- [ ] API services
- [ ] State management
- [ ] Custom hooks

### Phase 18: Frontend Features
- [ ] Books UI
- [ ] Articles UI
- [ ] Podcasts UI
- [ ] Reading Rooms UI
- [ ] AI UI
- [ ] Knowledge Forest UI
- [ ] Competitions UI
- [ ] Seasons UI
- [ ] Posts UI
- [ ] Publishing Dashboard
- [ ] Search UI
- [ ] Notifications UI
- [ ] Profile & Settings
- [ ] Admin Portal
- [ ] Moderation UI

---

## 16. Missing Capabilities Audit

Before finalizing, verify every architectural capability has a corresponding source file location:

### Backend Modules
- [x] **Authentication** — `modules/auth/`
- [x] **User Profiles** — `modules/users/`
- [x] **User Posts** — `modules/posts/`
- [x] **Publisher Profiles** — `modules/creator_profiles/`
- [x] **Creator Tools** — `modules/creator_tools/`
- [x] **Content Visibility** — `modules/content_visibility/`
- [x] **Content Permissions** — `modules/content_permissions/`
- [x] **Followers** — `modules/followers/`
- [x] **Books** — `modules/books/`
- [x] **Articles** — `modules/articles/`
- [x] **Podcasts** — `modules/podcasts/`
- [x] **Reading Rooms** — `modules/reading_rooms/`
- [x] **Media Management** — `modules/media/`
- [x] **Uploads** — `modules/uploads/`
- [x] **Drafts** — `modules/drafts/`
- [x] **Publishing** — `modules/publishing/`
- [x] **AI System** — `modules/ai/` + `apps/ai-service/`
- [x] **Knowledge Forest** — `modules/forest/`
- [x] **Achievements** — `modules/achievements/`
- [x] **Leaderboards** — `modules/leaderboards/`
- [x] **Educational Competitions** — `modules/tournaments/`
- [x] **Platform Seasons** — `modules/seasons/`
- [x] **Content Waves** — `modules/content_waves/`
- [x] **Calendar** — `modules/calendar/`
- [x] **Taxonomy** — `modules/taxonomy/`
- [x] **Localization** — `modules/localization/`
- [x] **Search & Discovery** — `modules/search/`
- [x] **Recommendation Engine** — `modules/recommendation/`
- [x] **Discovery** — `modules/discovery/`
- [x] **Notifications** — `modules/notifications/`
- [x] **Payments** — `modules/payments/`
- [x] **Analytics** — `modules/analytics/`
- [x] **Reporting** — `modules/reporting/`
- [x] **Badges** — `modules/badges/`
- [x] **Gamification (Anti-)** — `modules/gamification/`
- [x] **Moderation** — `modules/moderator/`
- [x] **Administration** — `modules/admin/`

### Frontend Modules
- [x] **Authentication UI** — `components/auth/`
- [x] **Books UI** — `components/books/`
- [x] **Articles UI** — `components/articles/`
- [x] **Podcasts UI** — `components/podcasts/`
- [x] **Reading Rooms UI** — `components/reading-rooms/`
- [x] **AI UI** — `components/ai/`
- [x] **Knowledge Forest UI** — `components/forest/`
- [x] **Competitions UI** — `components/tournaments/`
- [x] **Seasons UI** — `components/seasons/`
- [x] **Posts UI** — `components/posts/`
- [x] **Publishing Dashboard** — `components/creator/`
- [x] **Search UI** — `components/search/`
- [x] **Notifications UI** — `components/notifications/`
- [x] **Profile UI** — `components/profile/`
- [x] **Settings UI** — `components/settings/`
- [x] **Admin Portal** — `components/admin/`
- [x] **Moderation UI** — `components/moderator/`
- [x] **Design System** — `design-system/`
- [x] **UI Components** — `components/ui/`
- [x] **Layout Components** — `components/layout/`
- [x] **Shared Components** — `components/shared/`
- [x] **Custom Hooks** — `hooks/`
- [x] **API Services** — `services/`
- [x] **State Management** — `store/`
- [x] **TypeScript Types** — `types/`
- [x] **Utils & Libs** — `lib/`

### Infrastructure
- [x] **Kubernetes** — `infrastructure/kubernetes/`
- [x] **Terraform** — `infrastructure/terraform/`
- [x] **Docker** — `infrastructure/docker/`
- [x] **Monitoring** — `infrastructure/monitoring/`
- [x] **Scripts** — `infrastructure/scripts/`
- [x] **Helm Charts** — `infrastructure/kubernetes/helm/`

### Testing
- [x] **Unit Tests** — `tests/unit/`
- [x] **Integration Tests** — `tests/integration/`
- [x] **E2E Tests** — `tests/e2e/`
- [x] **Load Tests** — `tests/load/`
- [x] **Performance Tests** — `tests/performance/`
- [x] **Contract Tests** — `tests/contract/`
- [x] **Mocks** — `tests/mocks/`
- [x] **Factories** — `tests/factories/`
- [x] **Fixtures** — `tests/fixtures/`

### Shared Infrastructure
- [x] **Middleware** — `shared/middleware/`
- [x] **Errors** — `shared/errors/`
- [x] **Events** — `shared/events/`
- [x] **Database** — `shared/database/`
- [x] **Cache** — `shared/cache/`
- [x] **Logger** — `shared/logger/`
- [x] **Tracing** — `shared/tracing/`
- [x] **Metrics** — `shared/metrics/`
- [x] **Health** — `shared/health/`
- [x] **Pagination** — `shared/pagination/`
- [x] **Validation** — `shared/validation/`
- [x] **Response** — `shared/response/`
- [x] **Feature Flags** — `shared/feature_flags/`
- [x] **Circuit Breaker** — `shared/circuit_breaker/`
- [x] **Retry** — `shared/retry/`
- [x] **Idempotency** — `shared/idempotency/`
- [x] **Scheduler** — `shared/scheduler/`
- [x] **Clock** — `shared/clock/`
- [x] **Audit** — `shared/audit/`
- [x] **Encryption** — `shared/encryption/`
- [x] **Secrets** — `shared/secrets/`
- [x] **Localization** — `shared/localization/`
- [x] **Permissions** — `shared/permissions/`
- [x] **Storage** — `shared/storage/`
- [x] **Upload** — `shared/upload/`
- [x] **Images** — `shared/images/`
- [x] **Email** — `shared/email/`
- [x] **Queue** — `shared/queue/`
- [x] **Lock** — `shared/lock/`
- [x] **Testing** — `shared/testing/`

---

## 17. File Status Classification Legend

| Status | Meaning |
|---|---|
| **Infrastructure** | Core platform/infrastructure code (config, database, cache) |
| **Domain** | Pure business logic, aggregates, entities, value objects |
| **Application** | Use cases, service orchestration, DTOs |
| **Infrastructure-Impl** | Repository implementations, external service clients |
| **Interface** | HTTP handlers, WebSocket handlers, route registration |
| **Shared** | Cross-cutting concerns (middleware, errors, events) |
| **Worker** | Background job processors |
| **Consumer** | Outbound event consumers |
| **Skeleton** | Placeholder file awaiting implementation |
| **Generated** | Code generated by tools (mocks, protobuf) |
| **Testing** | Test files, fixtures, mocks |
| **Config** | Configuration files |
| **Static** | Static assets (images, fonts, icons) |
| **Styles** | CSS, SCSS, Tailwind styles |
| **Types** | TypeScript type definitions |

---

**End of Document**

*Document Code: `NIBLAN-PROJECT-001`*
*Version: `2.0.0`*
*Status: `Frozen`*
*Last Updated: `2026-07-06`*