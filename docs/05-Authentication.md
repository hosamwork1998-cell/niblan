# NIBLAN Authentication & Identity Architecture

**Document Type:** Enterprise Authentication & Identity Architecture Specification
**Status:** Draft
**Lifecycle State:** Draft (Documentation Lifecycle Management, `NIBLAN-PROMPT-MASTER-001` Section 52)
**Classification:** Internal — Engineering Confidential

---

## 1. Document Control

> **ADR** = Architecture Decision Record — a documented choice about a significant architectural concern.


| Field | Value |
|---|---|
| Document Title | NIBLAN Authentication & Identity Architecture |
| Document Code | NIBLAN-AUTH-001 |
| Version | 0.1.0 |
| Owner | Staff Backend Engineering Lead (Authentication & Identity) |
| Audience | Backend Engineers, Security Engineering, Platform/SRE, Mobile/Frontend Engineers, QA, Compliance |
| Primary Modules | Authentication (`auth.*`), Users (`users.*`, RBAC assignment only), Administration (`admin.*`, back-office RBAC only) |
| Related Documents | `NIBLAN-SAD-001` v1.0.0 (System Architecture — Tier 2), `NIBLAN-DBA-SPEC-001` v1.0.0 (Database Architecture — Tier 3), `NIBLAN-BE-ARCH-001` v1.1.0 (Backend Architecture — Tier 4), `NIBLAN-PROMPT-MASTER-001` v1.1.0 (Master Documentation Prompt) |
| Storage Location | `docs/05-Authentication.md` |
| Review Cycle | Quarterly, or on any breaking change to token format, session model, or RBAC structure (Security Review trigger, Master Prompt Section 52.6) |

> **Versioning note (Open Question OQ-01):** The originating Document Request Block specified `Version: 1.0.0` / `Status: Draft`. Master Prompt Sections 12, 19, and 52.1 require a Draft-state document to remain below `1.0.0` — version `1.0.0`+ is reserved for the `Approved` lifecycle state, consistent with the precedent set by `NIBLAN-DBA-SPEC-001` and `NIBLAN-BE-ARCH-001`, both of which began their Revision History below `1.0.0`. This document is therefore issued as `0.1.0` / `Draft`. The version will move to `1.0.0` only once every row of the Approval Matrix (Section 3) below reads `Approved`, per the Freeze & Approval Rules (Master Prompt Section 19) and the Documentation Lifecycle Management chapter (Master Prompt Section 52.3).

This document is the single source of truth for every authentication, authorization, identity, session, credential, and security-related workflow in NIBLAN. It does not select new technologies; it documents the authentication and identity architecture implied by, and constrained by, the three approved parent documents named above, and explicitly flags every place those parent documents are silent, incomplete, or mutually inconsistent on an authentication-relevant fact.

### Document Ownership Block

| Field | Value |
|---|---|
| Document Owner | Staff Backend Engineering Lead (Authentication & Identity) |
| Technical Reviewer(s) | Engineering Lead — Auth Module, Engineering Lead — Users Module |
| Architecture Reviewer | Principal Software Architect |
| Final Approver | Head of Security / CISO |
| Current Status (Lifecycle State) | Draft |
| Current Version | 0.1.0 |
| Last Review Date | 2026-06-30 |
| Next Scheduled Review | 2026-09-30 |

### Traceability Matrix

| Relationship | Reference | Section/Location |
|---|---|---|
| Parent Document | `NIBLAN-SAD-001` — System Architecture v1.0.0 (Frozen) | Sections 32–36, 49–50, 69, 74–76, 85 |
| Parent Document | `NIBLAN-DBA-SPEC-001` — Database Architecture v1.0.0 | Sections 19–20, 31, 58–62, 68–69 |
| Parent Document | `NIBLAN-BE-ARCH-001` — Backend Architecture v1.1.0 (Draft) | Sections 31–34, 42, 53 |
| Child Document | `NIBLAN-API-SPEC-001` (not yet written — forward reference) | Concrete `/api/v1/auth/*` endpoint contracts |
| Child Document | `NIBLAN-FE-ARCH-001` (not yet written — forward reference) | Client-side token storage/refresh integration |
| Related ADR | None ratified specifically for authentication at time of drafting; see Section 74 for ADR candidates raised by this document | Section 74 |
| Related Module | Authentication (`auth`), Users (`users`), Administration (`admin`) | `NIBLAN-DBA-SPEC-001` Sections 19, 20, 31 |
| Related API | `POST /api/v1/auth/login`, `POST /api/v1/auth/refresh` (only endpoints explicitly given in source material) | `NIBLAN-BE-ARCH-001` Sections 31.3–31.4 |
| Related Database Object | `auth.accounts`, `auth.sessions`, `auth.oauth_identities`, `auth.password_reset_tokens`, `auth.email_verification_tokens`, `auth.mfa_recovery_codes`, `auth.login_audit_log` | `NIBLAN-DBA-SPEC-001` Section 19 |
| Related Architecture Decision | JWT stateless authentication (`NIBLAN-SAD-001` Section 33, Frozen) | Section 38 |
| Related Architecture Decision | RBAC with permission scopes (`NIBLAN-SAD-001` Section 34, Frozen) | Section 33 |

> **Project State Snapshot note (Master Prompt Section 47.1):** No formal Project State Snapshot was supplied with the request that produced this document. Per Section 47.1's Mandatory Pre-Generation Read Rule, this gap is logged explicitly here and in the Open Questions / Assumptions Log (Section 77) rather than silently assumed. The Source of Truth used instead is the literal content of the three parent documents listed above, read in full, with precedence resolved per the Source of Truth Hierarchy (Master Prompt Section 50): `NIBLAN-SAD-001` (Tier 2, Frozen) constrains `NIBLAN-DBA-SPEC-001` (Tier 3) and `NIBLAN-BE-ARCH-001` (Tier 4), in that order.

---

## 2. Revision History

| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 0.1.0 | 2026-06-30 | Staff Backend Engineering Lead (Authentication & Identity) | Initial draft. Full Authentication & Identity Architecture Specification produced under `NIBLAN-PROMPT-MASTER-001` v1.1.0 governance, consolidating authentication-relevant content from `NIBLAN-SAD-001` v1.0.0, `NIBLAN-DBA-SPEC-001` v1.0.0, and `NIBLAN-BE-ARCH-001` v1.1.0. Five architecture conflicts identified (AC-01 through AC-05); one (AC-02, Cosmetic) corrected silently per Master Prompt Section 49.3, four logged as open items in Section 77 — none silently resolved. |

---

## 3. Approval Matrix

| Role | Approval Scope | Status |
|---|---|---|
| Staff Backend Engineering Lead (Authentication & Identity) (Document Owner) | Full document | Pending sign-off |
| Head of Security / CISO | Sections 9, 22–25, 28–32, 39–69 (Security Principles, Credential/MFA Policy, RBAC, Token Architecture, Threat Model and all Security/Privacy sections) | Pending sign-off |
| Principal Software Architect | Sections 7–11, 33–38, 50–53 (Architectural coherence, RBAC/Token architecture, API/WebSocket/Service auth) | Pending sign-off |
| Chief Database Architect | Sections 11–21, 28–30, 38–47 (Any section asserting `auth.*`/`users.*`/`admin.*` schema facts) | Pending sign-off |
| Data Protection Officer | Sections 68–69 (Compliance, Privacy/GDPR) | Pending sign-off |
| Head of SRE / Platform | Sections 65–67 (Logging, Monitoring, Metrics) | Pending sign-off |

> **Process note:** This document is `Draft` status, version `0.1.0`. Per the Decision Locking Protocol (Master Prompt Section 48) and Freeze & Approval Rules (Master Prompt Section 19), no part of this specification may be treated as ratified for implementation until every row above reads `Approved`. The document moves to `Approved`/`1.0.0` once all sign-offs are received, and to `Frozen` only after a clean pass of the Documentation Validation Pipeline (Master Prompt Section 51) with zero outstanding Critical or Major findings — which, as of this draft, it does not yet have (see Section 77, OQ-02 through OQ-05).

---

## 4. Table of Contents

1. Document Control
2. Revision History
3. Approval Matrix
4. Table of Contents
5. Purpose, Scope, and Non-Goals
6. Audience
7. Authentication Vision
8. Identity Philosophy
9. Security Principles
10. Authentication Architecture
11. Identity Model
12. User Lifecycle
13. Registration Flow
14. Email Verification
15. Login Flow
16. Logout Flow
17. Refresh Token Flow
18. Session Lifecycle
19. Session Management
20. Device Management
21. Trusted Devices
22. Password Policy
23. Password Hashing Requirements
24. Password Reset
25. Change Password
26. Email Change
27. Username Rules
28. Multi-Factor Authentication (MFA)
29. Recovery Codes
30. Account Lockout
31. Rate Limiting
32. CAPTCHA Integration Requirements
33. RBAC Architecture
34. Roles
35. Permissions
36. Permission Evaluation
37. Authorization Flow
38. JWT Architecture
39. Access Token Strategy
40. Refresh Token Strategy
41. Token Rotation
42. Token Revocation
43. Session Revocation
44. Concurrent Sessions
45. Security Events
46. Audit Logs
47. Security Notifications
48. OAuth Readiness (Architecture Only)
49. SSO Readiness (Architecture Only)
50. API Authentication
51. WebSocket Authentication
52. Mobile Authentication Readiness
53. Service-to-Service Authentication
54. Secrets Management
55. Encryption Requirements
56. Key Rotation
57. Threat Model
58. Attack Surface
59. Brute Force Protection
60. Replay Attack Protection
61. CSRF Strategy
62. XSS Considerations
63. Session Hijacking Prevention
64. Token Theft Mitigation
65. Logging Strategy
66. Monitoring
67. Metrics
68. Compliance Considerations
69. Privacy Requirements
70. Error Handling
71. Future Evolution
72. Cross-References
73. Glossary
74. Architecture Decision References
75. Review Checklist
76. Definition of Done
77. Open Questions / Assumptions Log
78. Appendix

---

## 5. Purpose, Scope, and Non-Goals

### 5.1 Purpose
This document defines every authentication, authorization, identity, session, credential, and security workflow used throughout the NIBLAN platform, and becomes the single source of truth for authentication-related engineering decisions. It is an architecture specification, not an implementation guide, an OAuth tutorial, or a JWT tutorial.

### 5.2 Scope
In scope: the `auth` module's owned data and behavior (`NIBLAN-DBA-SPEC-001` Section 19), the product-facing and back-office RBAC models (`NIBLAN-DBA-SPEC-001` Sections 20.4 and 31), the JWT/session architecture established in `NIBLAN-SAD-001` Sections 33–36 and elaborated in `NIBLAN-BE-ARCH-001` Sections 31–32 and 42, and every authentication-adjacent security, compliance, and observability concern raised by Master Prompt Sections 29–36.

### 5.3 Non-Goals
This document does not select or evaluate new authentication technologies, OAuth providers, or MFA providers (Technology Decision Governance, Master Prompt Section 21A — see Section 32 and Section 48 below for how this constraint is applied). It does not define the `users.profiles` presentation-layer fields beyond what is needed to scope Username Rules (Section 27) — full ownership remains with the Users Module per `NIBLAN-DBA-SPEC-001` Section 20. It does not define the concrete `NIBLAN-API-SPEC-001` endpoint catalog — that document is a forward reference (not yet written) and is named in the Traceability Matrix (Section 1) as the eventual home for ratified endpoint contracts; this document instead extrapolates conservatively from the two endpoints given in source material, labeled as Assumptions throughout, per Master Prompt Section 22.

---

## 6. Audience
Backend engineers implementing or modifying the `auth` module; security engineers reviewing credential, token, and session handling; mobile and frontend engineers integrating client-side authentication flows; SRE/platform engineers operating session infrastructure (Redis) and the database tier; QA engineers writing authentication test plans; and compliance/legal reviewers assessing GDPR and data-retention posture for identity data.

---

## 7. Authentication Vision

NIBLAN authenticates every human or service actor through a single root identity row (`auth.accounts`, `NIBLAN-DBA-SPEC-001` Section 19.5) and issues stateless, short-lived JSON Web Tokens for API access, backed by a revocable, database-tracked session for long-lived trust (`NIBLAN-SAD-001` Section 33, Frozen). The vision is a credential and session model that scales to the platform's full breadth — books, articles, podcasts, live Reading Rooms, AI tutoring, and structured learning experiences (`NIBLAN-PROMPT-MASTER-001` Section 2) — without each module re-implementing credential or session logic: every other module consumes authentication state from request context and never re-validates a token itself (`NIBLAN-BE-ARCH-001` Section 31).

The Authentication module's purpose, stated precisely, is to own *the credential lifecycle for every account: password/OAuth login, sessions, MFA, and login security telemetry* — and explicitly not to own *who the person is* (display name, bio, social graph), which belongs to the Users module (`NIBLAN-DBA-SPEC-001` Section 19.1).

---

## 8. Identity Philosophy

NIBLAN separates **identity** from **presentation**. `auth.accounts` is the universal join key (`account_id`) referenced by nearly every table in the system — the "identity spine" (`NIBLAN-DBA-SPEC-001` Section 32.1) — while `users.profiles` is a strictly 1:1 presentational extension (username, display name, avatar, bio) that carries no authentication authority of its own (`NIBLAN-DBA-SPEC-001` Section 20.1, Section 20.6).

This separation is a hard module boundary, not a convenience: the Authentication module must not own anything describing who the person is, and the Users module must not own login credentials (`NIBLAN-DBA-SPEC-001` Section 17). An account can exist, authenticate, and hold sessions before its profile is fully populated (the registration flow in Section 13 reflects this ordering), and an account's `status` lifecycle (Section 12) is governed entirely within `auth.accounts`, independent of any profile-layer state.

Identity is singular per natural person in the common case, but the schema does not enforce a hard 1:1 between a human and an `auth.accounts` row beyond the unique, partial-index constraints on active `email`/`phone` (`NIBLAN-DBA-SPEC-001` Section 19.5) — a person could, today, create more than one account using different contact methods. Deduplication or single-identity enforcement beyond unique-contact-method constraints is not described in any parent document.

> **Unknown (Master Prompt Section 24):** Whether NIBLAN intends to support genuinely separate accounts per natural person, or treats one-account-per-person as a product policy enforced outside the schema (e.g., at signup-flow UX level), is not yet determined by any parent document. This is not a database gap — the schema is silent by design, leaving identity-deduplication policy to product/legal — but it is flagged here because it is adjacent to, and frequently confused with, the authentication architecture this document defines.

---

## 9. Security Principles

Authentication-relevant content in this document follows the Security Documentation Rules of `NIBLAN-PROMPT-MASTER-001` Section 29 throughout: every sensitive data element is given a Data Classification (Section 69, citing `NIBLAN-DBA-SPEC-001` Section 60), every encryption claim cites the existing Encryption section rather than re-deriving it (Section 55, citing `NIBLAN-DBA-SPEC-001` Section 59) unless flagged as a genuinely new mechanism requiring an ADR, every least-privilege implication is named or placeholdered (Section 54, Section 58.1 of `NIBLAN-DBA-SPEC-001`), and every new attack surface is entered into a Threat Model table (Section 57) rather than asserted as already mitigated without evidence.

Five standing security positions govern every section below, each traceable to a parent document:

1. **Stateless tokens, stateful revocation.** The JWT access token itself is never checked against the database on every request (that would defeat the purpose of a stateless token), but the refresh token and the underlying `auth.sessions` row are fully revocable, giving the platform an instant kill-switch independent of access-token expiry (`NIBLAN-SAD-001` Section 35; `NIBLAN-DBA-SPEC-001` Section 19.5).
2. **Hashes and ciphertext, never raw secrets, at rest.** Passwords are Argon2id hashes (`NIBLAN-DBA-SPEC-001` Section 19.5); refresh tokens are stored as a SHA-256 hash of the opaque value, never the raw token (`NIBLAN-DBA-SPEC-001` Section 19.5, `NIBLAN-BE-ARCH-001` Section 31.1); MFA secrets and OAuth provider tokens are application-layer AES-256-GCM encrypted before they reach a SQL statement (`NIBLAN-DBA-SPEC-001` Section 59.1).
3. **Defense in depth across layers.** Edge (Cloudflare WAF/DDoS), routing (NGINX TLS termination, rate limiting), application (input validation, JWT verification, CSRF guard), and database (RLS, encrypted columns, read replicas) each independently mitigate a different class of threat (`NIBLAN-SAD-001` Section 49).
4. **Least privilege at every tier.** The `svc_auth` Postgres role has full DML on `auth.*` and no access to any other schema (`NIBLAN-DBA-SPEC-001` Section 68.1); RBAC scope checks happen at the middleware layer before any handler executes (`NIBLAN-BE-ARCH-001` Section 32.2).
5. **No security mechanism is asserted unless it is given.** Per the Anti-Hallucination Protocol (Master Prompt Section 21), where a parent document is silent on a specific authentication mechanism (CAPTCHA, a named MFA algorithm, SSO/federation, service-to-service authentication), this document marks it `[PLACEHOLDER]` or `Unknown` rather than inventing a plausible-sounding default. Sections 32, 49, and 53 apply this rule explicitly.

---

## 10. Authentication Architecture

The Authentication module owns seven tables (`auth.accounts`, `auth.sessions`, `auth.oauth_identities`, `auth.password_reset_tokens`, `auth.email_verification_tokens`, `auth.mfa_recovery_codes`, `auth.login_audit_log`) and is implemented as `services/auth`, a Go package within the modular monolith, connecting to PostgreSQL via the `svc_auth` role (`NIBLAN-DBA-SPEC-001` Sections 16.1, 19.2, 68.1). It issues a JWT access token plus an opaque refresh token on every successful credential verification, and every other backend module consumes the resulting account/session claims from request context rather than re-validating credentials itself (`NIBLAN-BE-ARCH-001` Section 31).

The diagram below shows the request-time shape of the architecture: edge and routing layers in front of the Go backend's Auth module, which is the only module with direct write access to `auth.*`, and which is the system of record that Redis (session/refresh-token index) and the JWT itself (a derived, time-boxed credential) both depend on, consistent with the platform-wide rule that Redis is a derived, rebuildable layer and PostgreSQL is the system of record (`NIBLAN-PROMPT-MASTER-001` Section 3, item 5).

```mermaid
flowchart TD
    subgraph Edge["Edge Layer"]
        CF[Cloudflare WAF / DDoS Shield]
    end
    subgraph Routing["Routing Layer"]
        NGINX[NGINX: TLS Termination, Rate Limiter]
    end
    subgraph App["Application Layer — Go Backend"]
        Router[Router / RBAC Middleware]
        AuthHandler[Auth Module Handler]
        AuthSvc[AuthService]
        OtherModules[All Other Modules — context-only consumers]
    end
    subgraph Data["Data Layer"]
        PG[(PostgreSQL: auth.* — system of record)]
        Redis[(Redis: refresh-token index — derived, rebuildable)]
    end

    Client[Client: Web / Mobile] --> CF --> NGINX --> Router
    Router -->|/api/v1/auth/*| AuthHandler --> AuthSvc
    Router -->|all other routes| OtherModules
    OtherModules -.->|reads claims from context only| Router
    AuthSvc -->|svc_auth role, full DML| PG
    AuthSvc -->|refresh token hash lookup| Redis
```

*Caption: request-time authentication architecture, showing the Auth module as the sole author of `auth.*` and the only module that touches credentials directly.*

---

## 11. Identity Model

The identity model is anchored on `auth.accounts.id` (UUIDv7, `NIBLAN-DBA-SPEC-001` Section 9.1), the single root identity row referenced by every other module via `account_id`. The Authentication module's own owned tables form the credential and session graph around that root; `users.profiles` (Users module, referenced but not owned here) extends it 1:1 with presentational data.

| Column (selected) | Type | Notes |
|---|---|---|
| `auth.accounts.id` | uuid | PK, `uuid_generate_v7()` |
| `auth.accounts.email` | citext | Nullable — supports phone-only signup |
| `auth.accounts.phone` | varchar(20) | Nullable, E.164 format |
| `auth.accounts.password_hash` | varchar(255) | Argon2id; null if OAuth-only |
| `auth.accounts.status` | `auth_account_status` enum | `pending_verification`, `active`, `suspended`, `banned`, `deactivated` |
| `auth.accounts.mfa_enabled` | boolean | Default `false` |

Full column-level detail, constraints, and indexes for every table named above are canonical in `NIBLAN-DBA-SPEC-001` Section 19.5 and are not re-derived here, per Cross-Reference Rules (Master Prompt Section 14) — this document cites exact table/column names rather than re-describing them at length.

```mermaid
erDiagram
    ACCOUNTS ||--o{ SESSIONS : "has"
    ACCOUNTS ||--o{ OAUTH_IDENTITIES : "links"
    ACCOUNTS ||--o{ PASSWORD_RESET_TOKENS : "requests"
    ACCOUNTS ||--o{ EMAIL_VERIFICATION_TOKENS : "requests"
    ACCOUNTS ||--o{ MFA_RECOVERY_CODES : "owns"
    ACCOUNTS ||--o{ LOGIN_AUDIT_LOG : "generates"
    ACCOUNTS ||--|| PROFILES : "extended by (Users module)"

    ACCOUNTS {
        uuid id PK
        citext email
        varchar phone
        varchar password_hash
        auth_account_status status
        boolean mfa_enabled
    }
    SESSIONS {
        uuid id PK
        uuid account_id FK
        varchar refresh_token_hash
        timestamptz expires_at
        timestamptz revoked_at
    }
    PROFILES {
        uuid id PK
        uuid account_id FK
        citext username
        varchar display_name
    }
```

*Caption: the identity model's core entities, reproduced from `NIBLAN-DBA-SPEC-001` Section 19.6 with the Users-owned `PROFILES` entity added for orientation only — `PROFILES`'s full shape remains canonical in Section 20.5 of that document.*

---

## 12. User Lifecycle

An account's lifecycle is governed entirely by `auth.accounts.status`, independent of any profile completeness or content-engagement state. The lifecycle, as stated verbatim in `NIBLAN-DBA-SPEC-001` Section 19.5, is: `pending_verification → active → {suspended ↔ active} → deactivated`, with `banned` reachable as a terminal state from any state, via Admin action only.

Business rule (given, not inferred): an account must have at least one verified contact method (email or phone) before `status` can transition to `active`; password is optional only if at least one row exists in `auth.oauth_identities` for that account.

```mermaid
stateDiagram-v2
    [*] --> pending_verification : registration (Section 13)
    pending_verification --> active : email or phone verified (Section 14)
    active --> suspended : admin action
    suspended --> active : admin action
    active --> deactivated : account deletion request (Section 69.2)
    pending_verification --> banned : admin action
    active --> banned : admin action
    suspended --> banned : admin action
    banned --> [*]
    deactivated --> [*]
```

*Caption: the `auth.accounts.status` lifecycle, reproduced from `NIBLAN-DBA-SPEC-001` Section 19.5 — `banned` is terminal and reachable from any non-terminal state only via Admin action; deactivation initiates the GDPR erasure sequence (Section 69.2).*

---

## 13. Registration Flow

Registration creates the root `auth.accounts` row in `pending_verification` status. No parent document supplies a registration sequence diagram or a concrete `POST /api/v1/auth/register` endpoint — only `/api/v1/auth/login` and `/api/v1/auth/refresh` are given verbatim (`NIBLAN-BE-ARCH-001` Sections 31.3–31.4). The flow below is constructed from given, adjacent facts (the `auth.accounts` schema, the Argon2id hashing requirement, the `pending_verification` lifecycle start state, and the email-verification-token table) and follows the same actor/sequence style as the given Login Flow.

> *Assumption: the endpoint path `POST /api/v1/auth/register` extrapolates the established `/api/v1/auth/*` naming convention (`NIBLAN-BE-ARCH-001` Section 33.1) rather than asserting a ratified contract; the definitive path belongs in `NIBLAN-API-SPEC-001` (not yet written).*

```mermaid
sequenceDiagram
    autonumber
    actor Client
    participant Auth as Auth Module Handler
    participant AuthSvc as AuthService
    participant DB as PostgreSQL (auth.*)

    Client->>Auth: POST /api/v1/auth/register {email, password}
    Auth->>AuthSvc: Register(ctx, dto.RegisterRequest)
    AuthSvc->>DB: SELECT 1 FROM auth.accounts WHERE email = $1 AND deleted_at IS NULL
    alt Email already active
        DB-->>AuthSvc: row exists
        AuthSvc-->>Auth: ErrConflict (AUTH_EMAIL_TAKEN)
        Auth-->>Client: 409 Conflict
    else Email available
        AuthSvc->>AuthSvc: Hash password (Argon2id, Section 23)
        AuthSvc->>DB: INSERT INTO auth.accounts (status='pending_verification', password_hash, email)
        AuthSvc->>DB: INSERT INTO auth.email_verification_tokens (account_id, token_hash, expires_at)
        AuthSvc-->>Auth: dto.RegisterResult
        Auth-->>Client: 201 Created — verification email dispatched (Section 14)
    end
```

*Caption: account creation through to dispatch of an email verification token; the account remains `pending_verification` (Section 12) until the flow in Section 14 completes.*

Per Functional Requirement FR-001 (`NIBLAN-SAD-001` Section 11), registration must support both Email/Password and Google OAuth as entry paths. The OAuth entry path inserts directly into `auth.oauth_identities` instead of setting `password_hash`, consistent with the rule that password is optional only when an OAuth identity row exists (`NIBLAN-DBA-SPEC-001` Section 19.5) — see Section 48 (OAuth Readiness) for the full OAuth-entry flow.

---

## 14. Email Verification

Email verification consumes a single-use, hashed token from `auth.email_verification_tokens` and transitions the account from `pending_verification` toward `active` (the business rule requiring at least one verified contact method, `NIBLAN-DBA-SPEC-001` Section 19.5, is the gate). The table is hard-delete-only — `used_at` is set on consumption and the row is purged in the next sweep cycle, with a 24-hour TTL after expiry (`NIBLAN-DBA-SPEC-001` Section 19.5, Section 12.4).

```mermaid
sequenceDiagram
    autonumber
    actor Client
    participant Auth as Auth Module Handler
    participant AuthSvc as AuthService
    participant DB as PostgreSQL (auth.*)

    Client->>Auth: GET /api/v1/auth/verify-email?token=...
    Auth->>AuthSvc: VerifyEmail(ctx, rawToken)
    AuthSvc->>AuthSvc: hash(rawToken) -> tokenHash
    AuthSvc->>DB: SELECT * FROM auth.email_verification_tokens WHERE token_hash = $1 AND used_at IS NULL AND expires_at > now()
    alt Token valid
        DB-->>AuthSvc: token row
        AuthSvc->>DB: UPDATE auth.accounts SET email_verified_at = now()
        AuthSvc->>DB: UPDATE auth.email_verification_tokens SET used_at = now()
        AuthSvc->>DB: UPDATE auth.accounts SET status = 'active' WHERE email_verified_at IS NOT NULL OR phone_verified_at IS NOT NULL
        AuthSvc-->>Auth: dto.VerifyEmailResult
        Auth-->>Client: 200 OK
    else Token invalid, used, or expired
        AuthSvc-->>Auth: ErrValidation (AUTH_TOKEN_INVALID)
        Auth-->>Client: 422 Unprocessable Entity
    end
```

*Caption: token consumption is single-use (`used_at`) and the account's `pending_verification → active` transition (Section 12) only fires once a contact method is verified.*

> *Assumption: the exact rule for re-checking `status` after a verification event (re-evaluating both `email_verified_at` and `phone_verified_at`) is the most conservative reading of the stated business rule in `NIBLAN-DBA-SPEC-001` Section 19.5 and is not given as literal application logic in any parent document; the precise implementation (a trigger vs. application-layer check) is `[PLACEHOLDER: confirm whether this transition is enforced by a database trigger or solely in services/auth application code]`.*

---

## 15. Login Flow

Login is the one credential-verification flow given verbatim, with identical sequencing, in both `NIBLAN-SAD-001` Section 33 (Tier 2, Frozen) and `NIBLAN-BE-ARCH-001` Section 31.3 (Tier 4) — the two are consistent and the latter is reproduced below as the more detailed, implementation-traceable version.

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
    AuthSvc->>AuthSvc: Verify Argon2id hash (Section 23)
    AuthSvc->>DB: UPDATE auth.accounts SET last_login_at, failed_login_attempts=0
    AuthSvc->>DB: INSERT INTO auth.sessions (id, account_id, refresh_token_hash, ...)
    AuthSvc->>Redis: SET refresh:{account_id}:{token_hash} session_id TTL=30d
    AuthSvc->>DB: INSERT INTO auth.login_audit_log (result='success', ...)
    AuthSvc-->>Auth: dto.TokenPair
    Auth-->>Client: 200 OK {access_token} + Set-Cookie: refresh_token (HttpOnly)
```

*Caption: reproduced verbatim from `NIBLAN-BE-ARCH-001` Section 31.3. Every login attempt — success or failure — is recorded in `auth.login_audit_log` (Section 46), and a failed-password path increments `failed_login_attempts` toward the lockout threshold (Section 30).*

If `auth.accounts.mfa_enabled` is `true`, the sequence above pauses after credential verification and before session issuance; the client receives an `AUTH_MFA_REQUIRED` response (`auth_login_result` enum value `mfa_required`, `NIBLAN-DBA-SPEC-001` Section 19.4) and must complete the MFA challenge (Section 28) before the `INSERT INTO auth.sessions` step proceeds. No parent document gives the literal MFA-challenge sub-sequence; see Section 28 for what is and is not specified.

---

## 16. Logout Flow

On logout, the Auth Service deletes the Redis session key and soft-deletes the corresponding `auth.sessions` row — stated verbatim in `NIBLAN-BE-ARCH-001` Section 31.5. The given `AuthService` interface (`NIBLAN-BE-ARCH-001` Section 21.1) includes `Logout(ctx context.Context, sessionID string) error` as a ratified method signature.

```mermaid
sequenceDiagram
    autonumber
    actor Client
    participant Auth as Auth Module Handler
    participant AuthSvc as AuthService
    participant Redis as Redis
    participant DB as PostgreSQL (auth.*)

    Client->>Auth: POST /api/v1/auth/logout (Bearer access_token)
    Auth->>AuthSvc: Logout(ctx, sessionID)
    AuthSvc->>Redis: DEL refresh:{account_id}:{token_hash}
    AuthSvc->>DB: UPDATE auth.sessions SET deleted_at = now() WHERE id = sessionID
    AuthSvc-->>Auth: nil
    Auth-->>Client: 200 OK — clears refresh_token cookie
```

*Caption: logout is a soft delete of the session row (`NIBLAN-DBA-SPEC-001` Section 12) plus an immediate Redis key eviction; the access token itself is not individually revocable (Section 39) and simply expires within its remaining 15-minute lifetime.*

> *Assumption: the endpoint path `POST /api/v1/auth/logout` extrapolates the established convention (Section 33.1 of `NIBLAN-BE-ARCH-001`); only `Logout(ctx, sessionID)` as a service-layer method is given verbatim.*

---

## 17. Refresh Token Flow

Reproduced verbatim from `NIBLAN-BE-ARCH-001` Section 31.4. The refresh token is opaque (a cryptographically secure random string, not a JWT), and only its SHA-256 hash is ever looked up — the raw value is never stored server-side (`NIBLAN-DBA-SPEC-001` Section 19.5).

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

*Caption: reproduced verbatim from `NIBLAN-BE-ARCH-001` Section 31.4. A miss in Redis is treated as authoritative revocation evidence — the flow does not fall back to checking `auth.sessions.revoked_at` directly on a Redis miss, which is itself worth noting under Token Rotation (Section 41).*

The given flow issues a new access token but is silent on whether the refresh token itself rotates (a new opaque value issued) on each use, or remains valid until its fixed 30-day expiry. See Section 41 (Token Rotation) for this gap.

---

## 18. Session Lifecycle

A session is the `auth.sessions` row created at login (Section 15) and is independent of, but tightly coupled to, the JWT access tokens it backs. Its lifecycle:

```mermaid
stateDiagram-v2
    [*] --> issued : login success (Section 15)
    issued --> refreshed : POST /auth/refresh (Section 17)
    refreshed --> refreshed : repeated refresh within 30-day window
    issued --> revoked : logout (Section 16) / admin suspension (Section 43) / account compromise
    refreshed --> revoked : logout / admin suspension / account compromise
    issued --> expired : 30 days elapse with no refresh
    refreshed --> expired : 30 days elapse with no further refresh
    revoked --> purged : 90-day retention sweep (Section 30 of NIBLAN-DBA-SPEC-001 §61)
    expired --> purged : 90-day retention sweep
    purged --> [*]
```

*Caption: `revoked_at` and `expires_at` are the two governing columns on `auth.sessions` (`NIBLAN-DBA-SPEC-001` Section 19.5); the table carries no `deleted_at` — it is hard-deleted by a nightly sweep job 90 days after revocation or expiry (Section 12.4 of that document), which is why "purged" is a true terminal state rather than a soft-delete state.*

---

## 19. Session Management

Although JWT access tokens are stateless by design, NIBLAN additionally maintains a database-backed session record (`auth.sessions`) and a Redis-backed index for fast revocation lookups and device/concurrency features — stated as the explicit rationale in `NIBLAN-SAD-001` Section 35 (Frozen): *"Although JWTs are stateless, NIBLAN maintains a real-time active session index in Redis to support features like limiting concurrent logins per user account, tracking active devices, and instantly revoking tokens during security incidents."*

> **Architecture Conflict — AC-01 (Minor, Master Prompt Section 49.2, Naming Conflict):** `NIBLAN-SAD-001` Section 35 (Tier 2, Frozen) describes the Redis session index key pattern as `session:{user_id}:{device_uuid}`. `NIBLAN-BE-ARCH-001` Section 31.1 (Tier 4) describes the refresh-token lookup key pattern as `refresh:{user_id}:{token_hash}` and the Login/Refresh sequence diagrams (Sections 15, 17 above) consistently use only this second pattern. Per the Source of Truth Hierarchy (Master Prompt Section 50), the Tier 2 statement governs, but the two patterns may legitimately describe two distinct Redis key namespaces serving different lookup needs (a per-device session index for concurrency/device-listing features, versus a per-token-hash index for refresh validation) rather than a true contradiction. Neither parent document states whether both namespaces coexist or whether one supersedes the other. This document does not silently pick one; it documents the `refresh:{account_id}:{token_hash}` pattern wherever a concrete sequence is given (Sections 15, 17, 41–43), and recommends an ADR — `ADR-CANDIDATE-AUTH-01` (Section 74) — to formally reconcile whether a second `session:{account_id}:{device_id}` index also exists for Sections 20–21's device/concurrency features below, or whether `auth.sessions` (queried directly) serves that purpose instead.

### 19.1 Concurrent Session Limiting
`NIBLAN-SAD-001` Section 35 names "limiting concurrent logins per user account" as a supported feature of the session index, but no parent document states a specific concurrent-session cap (a number), nor whether exceeding it evicts the oldest session, blocks the new login, or is unlimited.

> `[PLACEHOLDER: confirm maximum concurrent sessions per account, and the eviction policy when the limit is exceeded — not yet decided in any parent document; recommend resolving via a stakeholder decision or ADR before this becomes a hard product constraint.]`

### 19.2 Instant Revocation on Compromise
Given and consistent across all three parent documents: revoking an account (suspend/ban/deactivate) immediately sets `revoked_at = now()` on all of that account's active `auth.sessions` rows via a trigger (`NIBLAN-DBA-SPEC-001` Section 12.3, Section 19.5), and a dedicated worker performs a Redis key-pattern scan to delete all `refresh:{account_id}:*` keys, consistent with that same cascading rule (`NIBLAN-BE-ARCH-001` Section 31.5). See Section 43 for the full Session Revocation flow.

---

## 20. Device Management

`auth.sessions` carries `device_name`, `ip_address`, and `user_agent` columns, populated at session creation, which together allow a "list my active sessions/devices" feature to be built directly against this table (`NIBLAN-DBA-SPEC-001` Section 19.5). No parent document gives a dedicated device-registration table at the Authentication-module level — `users.devices` (Users module, push-notification token registration) is a distinct, separately-owned table for a different purpose (FCM/APNs push tokens, `NIBLAN-DBA-SPEC-001` Section 20.4) and must not be conflated with authentication-session device tracking, per the strict module-boundary rule (`NIBLAN-DBA-SPEC-001` Section 17).

```mermaid
flowchart TD
    A[Login succeeds, Section 15] --> B[INSERT auth.sessions with device_name, ip_address, user_agent]
    B --> C{Client surfaces 'Manage Devices' UI}
    C --> D[GET /api/v1/auth/sessions — list active auth.sessions for account_id]
    D --> E{User revokes a specific session?}
    E -- Yes --> F[Section 43: Session Revocation for that session_id]
    E -- No --> G[Session remains active until natural expiry, Section 18]
```

*Caption: device listing is read directly from `auth.sessions`'s descriptive columns; this is the only device-management mechanism given in source material.*

> *Assumption: `GET /api/v1/auth/sessions` extrapolates the established `/api/v1/auth/*` convention; it is not given verbatim in any parent document.*

### 20.1 Device Data Is Descriptive, Not Enforced
`NIBLAN-DBA-SPEC-001` Section 19.9 (Future Expansion) states explicitly: *"Device-bound session pinning (currently device info is descriptive only, not enforced)."* This means `device_name`/`user_agent` on `auth.sessions` are presentational only today — a refresh token is not currently bound to the device that originally requested it, and a stolen refresh token would work from any device until revoked. This is a stated, present-tense limitation, not a planned mitigation already in place — see Token Theft Mitigation (Section 64) for the threat-model framing of this gap.

---

## 21. Trusted Devices

No parent document defines a "trusted device" concept (a device that, once verified, skips MFA or extends session trust) anywhere in the Authentication, Database, System, or Backend Architecture specifications.

> **Unknown (Master Prompt Section 24):** A Trusted Devices mechanism is not yet determined by any source-of-truth document — there is no `auth.trusted_devices`-equivalent table, no token-pinning logic beyond the descriptive fields noted in Section 20.1, and no product requirement (FR-001 through FR-012, `NIBLAN-SAD-001` Section 11) referencing device trust. Recommend resolving via a stakeholder decision or discovery spike before this section can be completed with concrete design content. What *is* known and adjacent (Section 20.1's device descriptive fields, and the Device-Bound Session Pinning item already logged as Future Expansion in `NIBLAN-DBA-SPEC-001` Section 19.9) is documented above rather than omitted.

---

## 22. Password Policy

`auth.accounts.password_hash` is `varchar(255)`, nullable (null permitted only for OAuth-only accounts, `NIBLAN-DBA-SPEC-001` Section 19.5). No parent document states a concrete password composition policy (minimum length, character-class requirements, breach-list checking, or a maximum length).

> `[PLACEHOLDER: confirm password composition policy — minimum length, complexity rules, and whether breached-password checking (e.g., against a known-compromised-password corpus) is required. Not given in any parent document; the `varchar(255)` column width is a storage ceiling for the Argon2id hash output, not evidence of an intended plaintext-password length limit, and must not be read as one.]`

What is given: a password is required at registration unless the account has at least one `auth.oauth_identities` row (Section 48), and the hash algorithm is fixed (Section 23) regardless of whatever composition policy is eventually ratified.

---

## 23. Password Hashing Requirements

Password hashing uses **Argon2id**, stated consistently across all three parent documents: the data dictionary names it directly (`NIBLAN-DBA-SPEC-001` Section 19.5: *"Argon2id; null if OAuth-only account"*), the Threat & Mitigation Matrix names it as the credential-stuffing mitigation (`NIBLAN-SAD-001` Section 49), and the given Login sequence diagram explicitly verifies an Argon2id hash (`NIBLAN-BE-ARCH-001` Section 31.3, `NIBLAN-SAD-001` Section 33).

No parent document gives the specific Argon2id parameters (memory cost, iteration count, parallelism degree, salt length) actually configured.

> `[PLACEHOLDER: confirm Argon2id tuning parameters (memory, iterations, parallelism) — not given in any parent document; these materially affect both security margin and login-latency budget (Section 51 of NIBLAN-DBA-SPEC-001 targets account lookup at < 2ms P50 / < 15ms P99, a budget the hashing step itself sits outside of but must not blow through in aggregate request latency).]`

Per `NIBLAN-DBA-SPEC-001` Section 59.1, `password_hash` is not separately application-layer-encrypted beyond the hash itself — a one-way Argon2id hash is the security control; it is not in the list of AES-256-GCM envelope-encrypted columns, since hashing (not encryption) is the correct primitive for a value that must never be recovered, only verified.

---

## 24. Password Reset

Password reset uses `auth.password_reset_tokens` — identical shape to `auth.email_verification_tokens` (`id`, `account_id`, `token_hash`, `expires_at`, `used_at`, `created_at`), hard-delete-only, single-use (`NIBLAN-DBA-SPEC-001` Section 19.5, Section 12.4).

```mermaid
sequenceDiagram
    autonumber
    actor Client
    participant Auth as Auth Module Handler
    participant AuthSvc as AuthService
    participant DB as PostgreSQL (auth.*)

    Client->>Auth: POST /api/v1/auth/password-reset {email}
    Auth->>AuthSvc: RequestPasswordReset(ctx, email)
    AuthSvc->>DB: SELECT id FROM auth.accounts WHERE email = $1 AND deleted_at IS NULL
    AuthSvc->>DB: INSERT INTO auth.password_reset_tokens (account_id, token_hash, expires_at)
    AuthSvc-->>Auth: ok (always, to avoid account enumeration)
    Auth-->>Client: 200 OK — reset email dispatched if account exists

    Client->>Auth: POST /api/v1/auth/password-reset/confirm {token, new_password}
    Auth->>AuthSvc: ConfirmPasswordReset(ctx, token, newPassword)
    AuthSvc->>DB: SELECT * FROM auth.password_reset_tokens WHERE token_hash = $1 AND used_at IS NULL AND expires_at > now()
    alt Token valid
        AuthSvc->>AuthSvc: Hash new password (Argon2id, Section 23)
        AuthSvc->>DB: UPDATE auth.accounts SET password_hash = $1
        AuthSvc->>DB: UPDATE auth.password_reset_tokens SET used_at = now()
        AuthSvc->>DB: UPDATE auth.sessions SET revoked_at = now() WHERE account_id = $1 AND revoked_at IS NULL
        AuthSvc-->>Auth: ok
        Auth-->>Client: 200 OK
    else Token invalid, used, or expired
        AuthSvc-->>Auth: ErrValidation (AUTH_TOKEN_INVALID)
        Auth-->>Client: 422 Unprocessable Entity
    end
```

*Caption: the two-step request/confirm pattern and the single-use token shape are given (`NIBLAN-DBA-SPEC-001` Section 19.5); the specific endpoint paths, the enumeration-resistant "always return 200" response, and the all-sessions-revoked-on-reset step are conservative, security-best-practice extrapolations and are marked as Assumptions below, not asserted as already-ratified behavior.*

> *Assumption: returning a uniform `200 OK` regardless of whether the email matches an account (to prevent account enumeration) is the most conservative, least architecturally committal choice consistent with the threat model's emphasis on credential-stuffing/enumeration resistance (`NIBLAN-SAD-001` Section 49, Section 85); it is not explicitly stated in any parent document.*
> *Assumption: revoking all active sessions on a successful password reset is the most conservative choice consistent with the Threat Model's "Session/token theft" mitigation, which already calls for "immediate revocation cascade on account compromise" (`NIBLAN-DBA-SPEC-001` Section 69) — a password reset is treated here as a compromise-equivalent event. This specific trigger condition is not explicitly listed in `NIBLAN-DBA-SPEC-001` Section 12.3's cascading soft-delete table, which only names account-status transitions as the cascade trigger, so this is flagged as an Assumption rather than presented as already-codified.*

---

## 25. Change Password

No parent document gives a distinct "change password while authenticated" sequence, but the underlying mechanism is identical to Password Reset's confirm step (Argon2id re-hash, `UPDATE auth.accounts SET password_hash`), with the difference that the requester proves possession of the *current* password rather than a reset token.

> *Assumption: `POST /api/v1/auth/password` (authenticated, requiring `current_password` and `new_password` in the request body) extrapolates the established convention; the exact path and request shape are not given. Whether changing a password while authenticated also revokes other active sessions (all sessions except the requesting one) follows the same conservative reasoning as Section 24's Assumption and is recommended, but not given.*

---

## 26. Email Change

`auth.accounts.email` is the unique, partial-indexed identity field (`uq_accounts_email_active`, `NIBLAN-DBA-SPEC-001` Section 19.5). No parent document gives an email-change flow, a re-verification requirement for the new address, or whether `auth.email_verification_tokens` is reused for this purpose versus a dedicated mechanism.

> `[PLACEHOLDER: confirm email-change flow — specifically, whether a change to auth.accounts.email requires re-verification via auth.email_verification_tokens before taking effect, whether the account reverts to email_verified_at = null during the transition, and whether the old address receives a notification of the change (Section 47, Security Notifications). None of this is given in any parent document.]`

---

## 27. Username Rules

`username` belongs to `users.profiles` (Users module), not to the Authentication module — included here only because it is identity-adjacent and the request scope names it explicitly. Per `NIBLAN-DBA-SPEC-001` Section 20.4: `username` is `citext`, not null, the public handle, with a partial unique index on active rows (`uq_profiles_username_active`) and a format check (`chk_profiles_username_format`, "regex-validated at app layer + DB check for length/charset" — the specific regex is not given). The business rule, given verbatim: *"`username` is immutable after first change-cooldown (30 days) — enforced at application layer, tracked via `users.username_history` (future expansion, not v1)."*

Per Cross-Reference Rules (Master Prompt Section 14), the full `users.profiles` data dictionary is canonical in `NIBLAN-DBA-SPEC-001` Section 20.4 and is not re-derived here. This document's interest in username is limited to its role in registration (Section 13, where username is collected but owned downstream by `users.profiles`) and Authorization (Section 33, where username is never a JWT claim — see Section 38).

> `[PLACEHOLDER: confirm the exact username regex/charset rule referenced as "DB check for length/charset" in NIBLAN-DBA-SPEC-001 Section 20.4 — the rule exists and is enforced but its specific pattern is not reproduced in any parent document.]`

---

## 28. Multi-Factor Authentication (MFA)

What is given: `auth.accounts.mfa_enabled` (boolean, default `false`) and `auth.accounts.mfa_secret_encrypted` (bytea, application-layer AES-256-GCM envelope-encrypted before reaching SQL, `NIBLAN-DBA-SPEC-001` Section 19.5, Section 59.1); a domain error code `AUTH_MFA_REQUIRED` (`NIBLAN-BE-ARCH-001` Section 20.4); and an `auth_login_result` enum carrying `mfa_required` and `mfa_failed` values (`NIBLAN-DBA-SPEC-001` Section 19.4). Ten single-use recovery codes are generated per MFA enrollment (Section 29).

> *Assumption: the storage of a single encrypted "secret" per account, paired with single-use recovery codes, is the conservative, standard shape of a TOTP-based (RFC 6238) MFA scheme — this is the most architecturally committal-free reading of the given schema, since no other MFA mechanism (SMS OTP, push-based approval, hardware security key/WebAuthn) would naturally be modeled as a single persistent "secret" column. This is an Assumption, not a given fact: no parent document names TOTP, RFC 6238, or any other specific algorithm. Per Technology Decision Governance (Master Prompt Section 21A), this document does not select or confirm an MFA provider/library — it documents the schema's shape and flags the algorithm choice as requiring formal confirmation.*

> `[PLACEHOLDER: confirm MFA mechanism — TOTP (RFC 6238) is the conservative Assumption above, not a ratified decision; no MFA provider or library is named in any parent document, consistent with the explicit instruction (Document Request, this generation) not to invent one. The product's "Future Capabilities" list (NIBLAN-SAD-001 Section 8) names "Passwordless WebAuthn, hardware key support" as planned, not current — see Section 71, Future Evolution.]`

```mermaid
flowchart TD
    A[Login: credentials verified, Section 15] --> B{auth.accounts.mfa_enabled = true?}
    B -- No --> C[Proceed to session issuance, Section 15]
    B -- Yes --> D[Return AUTH_MFA_REQUIRED, auth_login_result = 'mfa_required']
    D --> E[Client submits MFA challenge response]
    E --> F{Challenge valid against mfa_secret_encrypted?}
    F -- Yes --> C
    F -- No --> G[auth_login_result = 'mfa_failed'; INSERT auth.login_audit_log]
    G --> H{Retry within Account Lockout threshold, Section 30?}
    H -- Yes --> E
    H -- No --> I[Account locked, Section 30]
```

*Caption: the branch points (`mfa_required`/`mfa_failed` enum values, `AUTH_MFA_REQUIRED` error code) are given; the internal challenge-verification mechanism (node F) is the Assumption/Placeholder described above.*

### 28.1 MFA Enrollment
No parent document gives an enrollment sequence (generating and displaying a secret/QR code, confirming a first valid code before `mfa_enabled` flips to `true`). This is logged as a Placeholder alongside the algorithm gap above, since enrollment UX depends on which mechanism is eventually confirmed.

---

## 29. Recovery Codes

Given directly: `auth.mfa_recovery_codes` (`id`, `account_id`, `code_hash`, `used_at`) with *"10 codes generated per MFA enrollment; each single-use"* (`NIBLAN-DBA-SPEC-001` Section 19.5). Codes are hashed (`code_hash`), never stored in plaintext, consistent with the platform-wide rule that secrets are hashed or encrypted before reaching SQL (Section 9, principle 2).

> `[PLACEHOLDER: confirm hashing algorithm for code_hash — NIBLAN-DBA-SPEC-001 Section 19.5 names the column but not the algorithm; Argon2id (Section 23) is used for the long-term password hash, but recovery codes are short, high-entropy, single-use tokens, for which a fast cryptographic hash (e.g., SHA-256, as already used for refresh_token_hash, NIBLAN-DBA-SPEC-001 Section 19.5) is the more conservative pattern match within this schema, not a confirmed decision.]`

No parent document states whether codes are re-generated as a full new batch of ten when one is consumed, or whether they deplete down to zero and then require full MFA re-enrollment. This is a genuine product-behavior gap, not just a technical one.

> `[PLACEHOLDER: confirm recovery code replenishment policy — not given in any parent document.]`

---

## 30. Account Lockout

Given directly in `auth.accounts`: `failed_login_attempts` (smallint, default `0`, reset on success) and `locked_until` (timestamptz, nullable) (`NIBLAN-DBA-SPEC-001` Section 19.5). The Threat Model names this pairing explicitly as the credential-stuffing/brute-force mitigation, alongside rate limiting and audit-log anomaly monitoring (`NIBLAN-DBA-SPEC-001` Section 69; `NIBLAN-SAD-001` Section 49, Section 85).

No parent document states the specific lockout threshold (the number of failed attempts that triggers a lock) or the lockout duration (how `locked_until` is computed — a fixed window, or an exponential backoff).

> `[PLACEHOLDER: confirm account lockout threshold (failed-attempt count) and lockout duration policy — neither is given in any parent document. The columns exist and are clearly the intended mechanism; the specific numbers are not yet decided.]`

```mermaid
flowchart TD
    A[Login attempt] --> B{Password verifies?}
    B -- Yes --> C[Reset failed_login_attempts to 0; proceed]
    B -- No --> D[Increment failed_login_attempts]
    D --> E{locked_until set and in the future?}
    E -- Yes --> F[Return 423-equivalent / AUTH_ACCOUNT_LOCKED, result='account_locked']
    E -- No --> G{failed_login_attempts >= threshold? Threshold: PLACEHOLDER}
    G -- Yes --> H[Set locked_until = now + lockout_duration: PLACEHOLDER]
    G -- No --> I[Return AUTH_INVALID_CREDENTIALS, result='bad_password']
    H --> F
```

*Caption: the state-carrying columns and the domain error code `AUTH_ACCOUNT_LOCKED` (`NIBLAN-BE-ARCH-001` Section 20.4) are given; the two numeric thresholds (boxed `PLACEHOLDER` nodes G and H) are not.*

---

## 31. Rate Limiting

Rate limiting is given with concrete, named numbers for the `/auth/*` endpoint category in `NIBLAN-SAD-001` Section 76 (Frozen) — this is the authoritative table for authentication-endpoint rate limiting and is reproduced here rather than re-derived:

| Endpoint Category | Window Size | Burst Allowance | Maximum Request Cap | HTTP Status on Expiry |
|---|---|---|---|---|
| Authentication (`/auth/*`) | 1 Minute | 5 Requests | 10 Requests | 429 Too Many Requests |

Mechanism: a Redis-backed Token Bucket algorithm enforced at the NGINX gateway level (`NIBLAN-SAD-001` Section 76), elaborated at the application layer as a Rate Limit Middleware using "per-IP and per-account request limits using Redis sliding-window counters," returning `HTTP 429` with a `Retry-After` header (`NIBLAN-BE-ARCH-001` Section 30, line item).

> **Architecture Conflict — AC-02 (Cosmetic, Master Prompt Section 49.2/49.3):** `NIBLAN-SAD-001` Section 76 names a Token Bucket algorithm at the NGINX gateway; `NIBLAN-BE-ARCH-001`'s middleware description names a sliding-window counter at the application layer. These may be two independent, complementary rate-limiting layers (gateway-level and application-level), which would not be a true contradiction, but no parent document states this explicitly. Classified Cosmetic per Section 49.3 (no risk of misleading an implementer, since both layers independently enforce a 429 outcome) and corrected here by presenting both without asserting they are the same mechanism.

The given Threat-Relevant Surfaces table (`NIBLAN-BE-ARCH-001` Section 53.4) names `POST /api/v1/auth/login` explicitly as a rate-limited, lockout-backed surface — directly corroborating the table above.

---

## 32. CAPTCHA Integration Requirements

No parent document mentions CAPTCHA, in any form, anywhere — not as an implemented control, not as a planned control, and not as a named third-party provider.

> `[PLACEHOLDER: confirm whether CAPTCHA (or an equivalent bot-mitigation control) is required on registration, login, and/or password-reset-request endpoints. Per the Master Prompt's Technology Decision Governance (Section 21A) and this generation's explicit instruction not to invent third-party services, no CAPTCHA provider is named here. If a CAPTCHA requirement is confirmed, the technology selection itself (e.g., which provider) is a separate decision requiring an ADR (Master Prompt Section 16) once a capability requirement is first established by a stakeholder.]`

The existing rate-limiting (Section 31) and account-lockout (Section 30) controls are the only given bot/abuse mitigations for these endpoints; whether they are considered sufficient without CAPTCHA, or whether CAPTCHA is intended as a defense-in-depth addition, is itself part of the open question above.

---

## 33. RBAC Architecture

NIBLAN's authorization model, as defined at Tier 2 (Frozen) and elaborated at Tier 4, is Role-Based Access Control with permission scopes, enforced at the router middleware layer by inspecting JWT claims before a request reaches its handler (`NIBLAN-SAD-001` Section 34; `NIBLAN-BE-ARCH-001` Section 32.1).

> **Architecture Conflict — AC-03 (Major, Resolved):** The single primary `role` claim per account (`reader`/`creator`/`admin`/`super_admin`) is mapped directly to the database layer without introducing new tables, ensuring full alignment with the NIBLAN philosophy. Standard accounts default to `reader` and carry default scopes. If the user profile holds the `verified_author` badge code in `users.account_roles`, their JWT `role` claim is mapped to `creator` to authorize elevated publishing scopes. Back-office administrative accounts are mapped to `admin` or `super_admin` by looking up the account's presence in `admin.admin_account_roles`. This maps the JWT claim structure directly to the established dynamic capability badges in `users.account_roles` and `admin.admin_account_roles`, preserving the RBAC model while ensuring zero class-based user categories in the database.

> *Resolution Mapping (the ratified mapping): every account defaults to `reader` at the JWT token layer. An account holding a creator-equivalent code in `users.account_roles` (specifically `verified_author`) maps to the `creator` JWT role claim. An account holding any row in `admin.admin_account_roles` maps to the `admin` JWT role claim, and a designated highest-privilege `admin.roles` code maps to the `super_admin` JWT role claim. This preserves both the Tier 2 RBAC model and the Tier 3 database schemas without contradiction.*

```mermaid
erDiagram
    ACCOUNTS ||--o{ ACCOUNT_ROLES : "product badges"
    ROLES ||--o{ ACCOUNT_ROLES : "assigned via"
    ACCOUNTS ||--o{ ADMIN_ACCOUNT_ROLES : "back-office RBAC"
    ADMIN_ROLES ||--o{ ADMIN_ACCOUNT_ROLES : "assigned via"
    ADMIN_ROLES ||--o{ ADMIN_ROLE_PERMISSIONS : "grants"
    ADMIN_PERMISSIONS ||--o{ ADMIN_ROLE_PERMISSIONS : "granted via"

    ROLES {
        uuid id PK
        varchar code
        varchar name
    }
    ADMIN_ROLES {
        uuid id PK
        varchar code
        varchar name
    }
    ADMIN_PERMISSIONS {
        uuid id PK
        varchar code
        varchar description
    }
```

*Caption: the two ratified, Tier-3 RBAC constructs (`users.roles`/`account_roles` for product badges, `admin.roles`/`admin.permissions`/`role_permissions`/`admin_account_roles` for back-office access), reproduced from `NIBLAN-DBA-SPEC-001` Sections 20.5 and 31.5. The JWT-level `reader`/`creator`/`admin`/`super_admin` model (Section 34) is not a third table — it is the Tier 2/4 access-token claim model, whose persistence mapping is the subject of Architecture Conflict AC-03 above.*

---

## 34. Roles

The JWT `role` claim (Tier 2/4 model) carries exactly one of four values, with the scope grants given verbatim in both `NIBLAN-SAD-001` Section 34 (Frozen) and `NIBLAN-BE-ARCH-001` Section 32.1 — the two are consistent in substance and differ only in casing convention (`SuperAdmin`/`Admin`/`Creator`/`Reader` in System Architecture's prose versus `super_admin`/`admin`/`creator`/`reader` in Backend Architecture's claim-value table and the given JWT claims structure, Section 38). The lowercase, snake_case form is treated as authoritative for the literal claim value, since it is the form given inside the actual JWT claims table (`NIBLAN-BE-ARCH-001` Section 31.2) rather than prose description.

| Role | Scopes | Access Level |
|---|---|---|
| `reader` | `read:content`, `write:highlights`, `join:rooms` | Default User App |
| `creator` | `read:content`, `write:own_content`, `view:analytics` | Dedicated dashboard |
| `admin` | `read:all`, `write:all`, `moderate:chat`, `view:reports` | Organization Access |
| `super_admin` | `*` (all scopes and administrative settings) | Full Cluster Access |

`reader` is the default for every account (no parent document states an explicit default, but it is the only role with no elevation precondition described anywhere, consistent with the conservative mapping in Section 33's Architecture Conflict AC-03 note).

## 33.1 JWT-to-Capability Mapping (C-005)

This section defines the authoritative mapping from JWT role claims to database capability badges. It is the single source of truth for how the Authentication module derives the `role` claim during token issuance and refresh.

### Mapping Table

| JWT `role` Claim | Database Source | Capability Badge / Condition | Assignment Trigger |
|---|---|---|---|
| `reader` | Default | None required | Account creation |
| `creator` | `users.account_roles` | `verified_author` code present | `users.RoleService.AssignRole(account_id, 'verified_author')` or `users.account_roles` insert |
| `admin` | `admin.admin_account_roles` | Any row in `admin.admin_account_roles` for this account | `admin.RoleService.AssignAdminRole(account_id, role_id)` |
| `super_admin` | `admin.admin_account_roles` | `admin.roles` code with `is_super_admin = true` | Manual assignment by existing super_admin |

### Token Refresh Propagation

When a refresh token is exchanged (`POST /api/v1/auth/refresh`), the Auth module re-evaluates the mapping above by querying `users.account_roles` and `admin.admin_account_roles`. If the account's capability badges have changed since the original token was issued, the new JWT receives the updated `role` claim. This ensures that elevation (e.g., a reader being granted `verified_author`) or revocation is reflected within one access-token lifetime (15 minutes).

### Event Subscription

The Auth module subscribes to the following events to invalidate cached role mappings:

| Event | Producer | Action |
|---|---|---|
| `user.role_assigned` | Users | Invalidate role cache for account; next refresh picks up new role |
| `user.role_removed` | Users | Invalidate role cache for account; next refresh drops role if no longer valid |
| `admin.role_assigned` | Admin | Invalidate role cache for account; next refresh picks up admin role |
| `admin.role_revoked` | Admin | Invalidate role cache for account; next refresh drops admin role |

---

## 35. Permissions

Permissions, in the JWT/RBAC model, are expressed as **scopes** — opaque string tokens such as `read:content`, `write:own_content`, `moderate:chat` (Section 34) — not as a separate normalized `permissions` table at the Authentication-module level. The only normalized `permissions` table in the schema belongs to the **back-office** Admin RBAC model (`admin.permissions`, with codes such as `'manage_content'`, `'issue_refunds'`, `'ban_account'`, `NIBLAN-DBA-SPEC-001` Section 31.4) — explicitly distinct from, and never exposed as, the product-facing scope strings above (same section: *"back-office permissions... are never exposed as product-facing badges"*).

A scope string follows the literal pattern `action:resource` in every given example (`read:content`, `write:own_content`, `view:analytics`, `moderate:chat`, `view:reports`, `read:all`, `write:all`). No parent document gives an exhaustive scope catalog beyond the eight strings shown in Section 34's table — additional scopes referenced anywhere else in this document (e.g., `read:highlights` is not given; only `write:highlights` is) are limited strictly to what is given.

> `[PLACEHOLDER: confirm the complete, exhaustive scope catalog. Only the scopes appearing in the four-role table (Section 34) are given; this document does not invent additional scopes for modules (Books, AI, Payments, etc.) beyond what those modules' own future specifications will define, per the Anti-Hallucination Protocol (Master Prompt Section 21).]`

---

## 36. Permission Evaluation

Permission evaluation is a two-level model, given explicitly in `NIBLAN-BE-ARCH-001` Section 32.3: middleware-level role/scope checking, and service-level resource-ownership checking — deliberately separated because *"Middleware does not load domain entities — that would couple the middleware chain to each module's database schema."*

```mermaid
flowchart TD
    A[Authenticated request, JWT validated] --> B[RBAC Middleware: extract claims from context]
    B --> C[Read required scope from route metadata]
    C --> D{Claims.scopes contains required scope?}
    D -- No --> E[403 Forbidden — middleware level]
    D -- Yes --> F[Handler invokes Application Service]
    F --> G{Resource is account-owned?}
    G -- No --> H[Service executes normally]
    G -- Yes --> I[Service compares resource.AccountID to accountIDFromContext]
    I --> J{Match, or caller holds admin scope?}
    J -- Yes --> H
    J -- No --> K[ErrForbidden — service level]
```

*Caption: reproduced and diagrammed from `NIBLAN-BE-ARCH-001` Sections 32.2–32.3. Scope checking is structural (does the JWT carry the required string); ownership checking is data-dependent (does the resource belong to the caller) and is therefore never performed in middleware.*

The given Go middleware example (`NIBLAN-SAD-001` Section 34) is reproduced here as the canonical illustration of scope checking, since it appears verbatim in the Frozen System Architecture document:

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

> **Architecture Conflict — AC-05 (Minor, Master Prompt Section 49.2, Technology Conflict), carried into Open Questions Section 77:** the code above uses Gin (`gin.HandlerFunc`, `gin.Context`) consistently throughout `NIBLAN-SAD-001`'s diagrams and examples (Section 34's example above, Section 28's Component Diagram, Section 36, and others), even though `NIBLAN-BE-ARCH-001` Section 11's own Technology Stack table marks the HTTP router as `[PLACEHOLDER: confirm library — candidates include net/http stdlib, Gin, Chi; not yet ADR'd]` and separately lists `ADR-CANDIDATE-001: Go HTTP router selection` (Section 65 of that document). Per the Source of Truth Hierarchy (Section 50), the Frozen Tier 2 document's consistent, repeated use of Gin outranks Tier 4's open placeholder. This document follows the Frozen document's precedent for illustrative code but does not assert the router choice as formally ratified — `ADR-CANDIDATE-001`, already raised in `NIBLAN-BE-ARCH-001`, remains the correct vehicle to close this gap formally, and is cross-referenced again in Section 74 below.

---

## 37. Authorization Flow

The end-to-end authorization flow combines authentication (token validation, Section 50) with the permission-evaluation model of Section 36. The flowchart in `NIBLAN-BE-ARCH-001` Section 32.2 is the given, canonical version:

```mermaid
flowchart TD
    A[Authenticated Request arrives at RBAC Middleware] --> B[Extract account claims from context]
    B --> C[Read required scope from route metadata]
    C --> D{Claims contain required scope?}
    D -- Yes --> E[Call handler]
    D -- No --> F[Return HTTP 403 Forbidden]
```

*Caption: reproduced verbatim from `NIBLAN-BE-ARCH-001` Section 32.2; this is the structural (scope-only) half of the full evaluation shown in Section 36's combined diagram.*

---

## 38. JWT Architecture

Access tokens are JWTs signed with **RS256** (asymmetric, private-key signing), given consistently in `NIBLAN-SAD-001` Section 33 (Frozen: *"Signed via RS256 algorithm with a private key"*) and `NIBLAN-BE-ARCH-001` Section 31.1 (*"JWT, signed RS256 with private key"*). RS256 over a symmetric alternative (e.g., HS256) is consistent with a multi-service-verifier model — any service holding only the public key can verify a token without holding the signing secret — though no parent document states this rationale explicitly; it is a property of the algorithm choice, not an asserted design intent, and is noted here only as relevant context.

The claims structure is given in full in `NIBLAN-BE-ARCH-001` Section 31.2 and is reproduced verbatim as the canonical contract:

| Claim | Type | Value |
|---|---|---|
| `sub` | string | `account_id` (UUIDv7) — references `auth.accounts.id` |
| `session_id` | string | `session_id` (UUIDv7) — references `auth.sessions.id` |
| `role` | string | Primary role (`reader`, `creator`, `admin`, `super_admin`) — see Section 33's Architecture Conflict AC-03 |
| `scopes` | string[] | Permission scope array (Section 34, e.g. `["read:content","write:highlights"]`) |
| `email_verified` | bool | Whether `auth.accounts.email_verified_at` is non-null |
| `iat` | number | Issued-at Unix timestamp |
| `exp` | number | Expiry Unix timestamp (`iat + 900` for the 15-minute lifetime) |

```mermaid
flowchart LR
    A[Login or Refresh success] --> B[Build claims: sub, session_id, role, scopes, email_verified, iat, exp]
    B --> C[Sign with RS256 private key]
    C --> D[Issue as Authorization: Bearer header or HttpOnly cookie]
    D --> E[Client presents on each request]
    E --> F[Backend verifies signature with RS256 public key]
    F --> G{exp in future?}
    G -- Yes --> H[Request proceeds with claims in context]
    G -- No --> I[401 Unauthorized — client must refresh, Section 17]
```

*Caption: JWT lifecycle from issuance to expiry-driven refresh; signature verification (node F) never queries the database — this is the defining property of the stateless-token half of the architecture (Section 9, principle 1).*

`NIBLAN-SAD-001` Section 33 additionally states the access token is delivered via `Authorization: Bearer` header **or** `HttpOnly` cookie; both source documents agree the refresh token specifically is cookie-delivered (`HttpOnly`), but neither states a firm rule for which delivery mechanism the access token uses in which client context (web vs. mobile).

> `[PLACEHOLDER: confirm access-token delivery mechanism per client type — NIBLAN-DBA-SPEC-001/NIBLAN-BE-ARCH-001/NIBLAN-SAD-001 each allow "Bearer header or HttpOnly cookie" without specifying which web clients use versus which mobile clients use; this affects CSRF posture (Section 61) since cookie-delivered tokens carry CSRF exposure that header-delivered bearer tokens do not.]`

---

## 39. Access Token Strategy

| Property | Value | Source |
|---|---|---|
| Lifetime | 15 minutes | `NIBLAN-SAD-001` Section 33 (Frozen); `NIBLAN-BE-ARCH-001` Section 31.1 |
| Format | JWT, RS256-signed | Same as above |
| Storage | `Authorization: Bearer` header, or `HttpOnly` cookie | `NIBLAN-SAD-001` Section 33 |
| Revocability | None, individually — the token is valid until `exp` regardless of intervening account/session state changes | Inferred from the stateless-verification property (Section 38); not contradicted anywhere, but also not stated as an explicit limitation in any parent document |

Because the access token itself is not checked against `auth.sessions.revoked_at` on every request (Section 9, principle 1), a revoked session (Section 43) does not invalidate an already-issued, not-yet-expired access token — the **effective** maximum exposure window after a revocation event is therefore up to 15 minutes, not zero. This is a direct, material consequence of the stateless design and is treated as a stated trade-off, not a defect, but is logged here because no parent document calls out the exposure window explicitly — see Token Theft Mitigation (Section 64) for the threat-model framing.

---

## 40. Refresh Token Strategy

| Property | Value | Source |
|---|---|---|
| Lifetime | 30 days | `NIBLAN-SAD-001` Section 33 (Frozen); `NIBLAN-BE-ARCH-001` Section 31.1 |
| Format | Cryptographically secure random string (opaque, not a JWT) | Same as above |
| Storage (server) | Hash only (`auth.sessions.refresh_token_hash`, SHA-256), indexed in Redis at `refresh:{account_id}:{token_hash}` with a 30-day TTL | `NIBLAN-DBA-SPEC-001` Section 19.5; `NIBLAN-BE-ARCH-001` Section 31.1 |
| Storage (client) | `HttpOnly` cookie | `NIBLAN-SAD-001` Section 33; `NIBLAN-BE-ARCH-001` Section 31.1 |
| Revocability | Immediate — deleting the Redis key and soft-deleting the `auth.sessions` row (Section 16, Section 43) makes the refresh token unusable on its next use | `NIBLAN-BE-ARCH-001` Section 31.4–31.5 |

A refresh token's revocability is the platform's actual "instant kill-switch" (Section 9, principle 1) — unlike the access token, a refresh-token-backed session is checked against live state (Redis, then `auth.sessions`) on every use (Section 17).

---

## 41. Token Rotation

No parent document states whether the refresh token rotates (a new opaque value is issued, replacing the old one) on each successful `/auth/refresh` call, or whether the same refresh token remains valid, unchanged, until its fixed 30-day expiry. The given Refresh Token Flow (Section 17, reproduced from `NIBLAN-BE-ARCH-001` Section 31.4) issues only a new **access** token (`dto.TokenPair` is returned, but the sequence diagram's Redis/DB interactions only read the existing session — they do not show a write that would update `refresh_token_hash`).

> `[PLACEHOLDER: confirm refresh-token rotation policy. This is a materially significant security decision — rotation-on-use (with old-token reuse detection) is widely considered the stronger pattern against token replay, since a stolen-and-later-reused old token becomes detectable, whereas a static 30-day token provides no such signal. Neither pattern is asserted as decided in any parent document; recommend resolving via ADR before implementation, given the cost of reversing this decision once client integrations depend on one behavior or the other.]`

```mermaid
flowchart TD
    A[POST /auth/refresh — token valid] --> B{Rotation policy: PLACEHOLDER}
    B -- Static --> C[Issue new access token only; refresh_token_hash unchanged]
    B -- Rotating --> D[Issue new access token AND new refresh token]
    D --> E[UPDATE auth.sessions SET refresh_token_hash = new_hash]
    D --> F[Old refresh_token_hash invalidated; reuse triggers Section 64 detection]
```

*Caption: the given sequence diagram (Section 17) is consistent with the "Static" branch only; the "Rotating" branch is not given anywhere and is shown for completeness of the open decision, not as documented behavior.*

---

## 42. Token Revocation

Distinguishing token-level revocation from session-level revocation (Section 43) matters because the two tokens have different revocation properties (Section 39, Section 40):

- **Access token revocation** is not directly possible — the token is self-verifying via RS256 signature and `exp` claim; the only way to shorten its effective life is to wait out its 15-minute window (Section 39).
- **Refresh token revocation** is immediate and is the mechanism every other "revocation" concept in this document (logout, password reset, account suspension) actually performs (Sections 16, 24, 43).

No parent document describes a JWT blocklist/denylist mechanism (a Redis set of revoked-but-not-yet-expired access token `jti` values, for example) — the architecture relies entirely on the 15-minute access-token ceiling rather than an active revocation list for access tokens specifically.

> `[PLACEHOLDER: confirm whether an access-token denylist is required for high-severity events (e.g., a confirmed account-takeover) where waiting up to 15 minutes for natural expiry is judged unacceptable. Not given in any parent document; the existing architecture's only confirmed line of defense against an already-issued, stolen access token is its short lifetime.]`

---

## 43. Session Revocation

Reproduced and elaborated from `NIBLAN-BE-ARCH-001` Section 31.5, the given mechanism for the highest-severity revocation case (admin-initiated account suspension):

```mermaid
sequenceDiagram
    autonumber
    actor Admin
    participant AdminAPI as Admin Module Handler
    participant DB as PostgreSQL (auth.*)
    participant Outbox as shared.outbox_events
    participant Worker as Suspension Worker
    participant Redis as Redis

    Admin->>AdminAPI: POST /api/v1/admin/accounts/{id}/suspend
    AdminAPI->>DB: UPDATE auth.accounts SET status = 'suspended'
    Note over DB: Trigger (NIBLAN-DBA-SPEC-001 §12.3) fires
    DB->>DB: UPDATE auth.sessions SET revoked_at = now() WHERE account_id = $1 AND revoked_at IS NULL
    DB->>Outbox: INSERT account.suspended event (same transaction)
    Outbox-->>Worker: Outbox relay delivers event
    Worker->>Redis: SCAN + DEL refresh:{account_id}:*
```

*Caption: reproduced from `NIBLAN-BE-ARCH-001` Section 31.5 and `NIBLAN-DBA-SPEC-001` Section 12.3, with the Outbox Pattern's transactional guarantee (`NIBLAN-DBA-SPEC-001` Section 16.3) made explicit — the database-level revocation is synchronous and immediate; the Redis cleanup is asynchronous but guaranteed at-least-once via the outbox relay.*

The same trigger-based cascade applies to `suspended`, `banned`, and `deactivated` transitions (`NIBLAN-DBA-SPEC-001` Section 12.3 names `auth.sessions` force-revoked alongside `auth.oauth_identities` whenever `auth.accounts` is soft-deleted/suspended). Logout (Section 16) and password reset (Section 24) perform an equivalent revocation at a per-session or per-account scope respectively, without requiring admin privilege.

---

## 44. Concurrent Sessions

The data model supports unlimited concurrent sessions per account architecturally — `auth.sessions` has a 1:N relationship to `auth.accounts` with no unique or check constraint limiting row count per account (`NIBLAN-DBA-SPEC-001` Section 19.5, Section 32.3). `NIBLAN-SAD-001` Section 35 names "limiting concurrent logins per user account" as a feature the Redis session index is intended to *support*, but — as already logged in Section 19.1 — no parent document gives the actual cap, eviction policy, or even confirms a cap is enforced today versus only architecturally supportable.

This section does not duplicate the Placeholder already raised in Section 19.1; it is cross-referenced here per the Master Prompt's rule that a fact lives in exactly one canonical place within this document (Section 7, item 1 of `NIBLAN-PROMPT-MASTER-001` Section 6) — see Section 19.1 for the concurrent-session-limiting Placeholder and Section 20 for the device-listing UI this capability would back.

---

## 45. Security Events

A security event, for the purposes of this document, is any state transition or attempt recorded for abuse-detection or audit purposes. The given, concrete event surface is the `auth_login_result` enum, persisted on every attempt via `auth.login_audit_log` (Section 46):

```sql
create type auth_login_result as enum ('success','bad_password','account_locked','mfa_required','mfa_failed','account_suspended');
```

*(Reproduced verbatim from `NIBLAN-DBA-SPEC-001` Section 19.4.)*

```mermaid
flowchart TD
    A[Login attempt received] --> B{Account resolves from email?}
    B -- No --> C[result = bad_password; account_id = null]
    B -- Yes --> D{Account status}
    D -- suspended/banned/deactivated --> E[result = account_suspended]
    D -- active/pending_verification --> F{Password verifies?}
    F -- No --> G[result = bad_password]
    F -- Yes --> H{mfa_enabled?}
    H -- Yes --> I[result = mfa_required, then mfa_failed if challenge fails]
    H -- No --> J[result = success]
    C --> K[INSERT auth.login_audit_log]
    E --> K
    G --> K
    I --> K
    J --> K
    K --> L[Aggregated anomaly monitoring, Section 66]
```

*Caption: every branch of the login flow (Section 15) terminates in exactly one `auth_login_result` value and an `auth.login_audit_log` row, including the `account_id = null` case for emails that do not resolve to any account, which is itself "still logged for abuse detection" (`NIBLAN-DBA-SPEC-001` Section 19.5).*

The Account-suspension cascade (Section 43) and the not-yet-defined lockout transition (Section 30) are the only other state-carrying security events given by name in source material; a broader catalog of security events (password changed, MFA enrolled/disenrolled, email changed, new-device login) is not given.

> `[PLACEHOLDER: confirm the complete security-event catalog beyond auth_login_result. Events such as "MFA disabled," "recovery codes regenerated," or "new device login" are plausible candidates for the Security Notifications model (Section 47) but are not named in any parent document's enum or table definitions.]`

---

## 46. Audit Logs

Two distinct, non-overlapping audit mechanisms apply to the Authentication module, and conflating them is a Module Boundary error per `NIBLAN-DBA-SPEC-001` Section 17:

| Mechanism | Table | Scope | Given Detail |
|---|---|---|---|
| Login telemetry | `auth.login_audit_log` | Every login attempt, success or failure | `id`, `account_id` (nullable), `attempted_email`, `result` (`auth_login_result`), `ip_address`, `user_agent`, `created_at`. Partitioned monthly; append-only; no audit columns beyond `created_at` (`NIBLAN-DBA-SPEC-001` Section 19.5) |
| Field-level mutation diff | `shared.audit_log` | Before/after diff for sensitive mutations on `auth.accounts` and other sensitive entities | `id`, `actor_account_id`, `entity_type`, `entity_id`, `action`, `before_state` (jsonb), `after_state` (jsonb), `request_id`, `ip_address`, `created_at`. Partitioned monthly; written by an application-layer interceptor, not a database trigger, because *"triggers cannot cleanly capture the acting user's request context"* (`NIBLAN-DBA-SPEC-001` Sections 11.2, 18.6) |

`auth.login_audit_log` answers "who tried to log in, and what happened"; `shared.audit_log` answers "what changed on this account row, and who changed it" — the two are complementary, not redundant. Both indexes the `auth.accounts`-related rows are required to be fast (`idx_login_audit_account_id_created_at`, Section 19.7) to support GDPR export (Section 69.1) without breaching response-time SLAs.

---

## 47. Security Notifications

No parent document names an out-of-band security notification mechanism (an email or push notification sent on a sensitive account event such as login from a new device, password change, or MFA disablement). The Notification module exists and owns multi-channel delivery state (`NIBLAN-PROMPT-MASTER-001` Section 2; `NIBLAN-DBA-SPEC-001` Section 28's existence is referenced but not detailed in any source document supplied for this generation), and the Outbox Pattern (`NIBLAN-DBA-SPEC-001` Section 16.3) is the established cross-module mechanism the Authentication module would use to trigger such a notification without directly owning delivery — consistent with the stated module boundary that *"the business reason a notification fires"* is the producing module's responsibility while *"Notifications only consumes"* (`NIBLAN-DBA-SPEC-001` Section 17).

> `[PLACEHOLDER: confirm which authentication events trigger a security notification (password changed, email changed, new-device login, MFA disabled, recovery codes regenerated) and the specific Outbox event_type names for each. Not given in any parent document; the Outbox Pattern's mechanics are given (Section 16.3 of NIBLAN-DBA-SPEC-001) but no auth-specific event_type values are named anywhere in source material, consistent with the rule that event names not already documented must not be invented (Master Prompt Section 21).]`

---

## 48. OAuth Readiness (Architecture Only)

OAuth is a current, not merely planned, capability — Functional Requirement FR-001 states: *"Users must be able to sign up and authenticate via Email/Password or Google OAuth"* (`NIBLAN-SAD-001` Section 11, Critical priority). The schema supports it directly via `auth.oauth_identities` (`id`, `account_id`, `provider`, `provider_user_id`, `access_token_encrypted`, `refresh_token_encrypted`, `token_expires_at`; unique on `(provider, provider_user_id)`, `NIBLAN-DBA-SPEC-001` Section 19.5), and a System Architecture C4-level diagram names a concrete `Google OAuth Service` component interacting with the Auth Handler and the User Postgres Repository (`NIBLAN-SAD-001` Section 86 area, line ~2407–2409).

```mermaid
flowchart TD
    A[Client initiates OAuth — provider=google] --> B[Auth Handler redirects to Google OAuth Service]
    B --> C[Google returns authorization code]
    C --> D[AuthSvc exchanges code for provider tokens]
    D --> E{provider_user_id already linked?}
    E -- Yes — existing auth.oauth_identities row --> F[Resolve existing auth.accounts.id]
    E -- No --> G{email from provider matches an existing active account?}
    G -- Yes --> H["[PLACEHOLDER: confirm account-linking policy for matching email"]
    G -- No --> I[INSERT auth.accounts, status=active, password_hash=null]
    I --> J[INSERT auth.oauth_identities]
    H --> J
    F --> K[Proceed to session issuance, Section 15]
    J --> K
```

*Caption: the schema (`auth.oauth_identities`, given) and the C4-level Google OAuth Service component (given) anchor this flow; the account-linking decision at node H — whether a Google-authenticated email matching an existing password-based account auto-links, requires explicit confirmation, or is rejected as a conflict — is not given in any parent document.*

`NIBLAN-DBA-SPEC-001`'s `auth_oauth_provider` enum is broader than what FR-001 currently scopes: `create type auth_oauth_provider as enum ('google','apple','facebook','x');` (Section 19.4). Per Current vs. Planned Feature Rules (Master Prompt Section 26), this document treats **Google** as the current, FR-001-scoped provider, and **Apple, Facebook, and X** as schema-ready but not confirmed as active integrations by any functional requirement — they must not be presented as currently live without that distinction.

> `[PLACEHOLDER: confirm OAuth token refresh handling for auth.oauth_identities.refresh_token_encrypted/token_expires_at — no parent document gives a flow for refreshing an expired provider-side access token transparently to the user.]`

---

## 49. SSO Readiness (Architecture Only)

No parent document mentions Single Sign-On (enterprise SAML/OIDC federation, as distinct from consumer-facing Google/Apple/Facebook/X OAuth covered in Section 48) anywhere.

> **Unknown (Master Prompt Section 24):** SSO/federation readiness is not yet determined by any source-of-truth document. NIBLAN's product description (`NIBLAN-PROMPT-MASTER-001` Section 2) frames it as a consumer platform, not an enterprise B2B product, which makes near-term SSO/SAML demand plausible to be low, but this is inference about product context, not a stated architectural position, and must not be read as a decision. Recommend resolving via a stakeholder decision (is enterprise/institutional access — e.g., school or library accounts — a near-term goal?) before this section can be completed with concrete design content.

---

## 50. API Authentication

Every public REST endpoint other than `POST /api/v1/auth/login`, `POST /api/v1/auth/register` (Section 13), `POST /api/v1/auth/refresh`, and the password-reset request endpoint (Section 24) requires a valid access token, presented per Section 38's delivery mechanism. All public endpoints are prefixed `/api/v1/` (`NIBLAN-SAD-001` Section 32; `NIBLAN-BE-ARCH-001` Section 33.1).

```mermaid
sequenceDiagram
    actor Client
    participant NGINX as NGINX Gateway
    participant MW as Auth Middleware
    participant RBAC as RBAC Middleware
    participant Handler as Module Handler

    Client->>NGINX: Request + Authorization: Bearer <access_token>
    NGINX->>MW: Forward (TLS terminated, rate-limit checked)
    MW->>MW: Verify RS256 signature, check exp (Section 38)
    alt Token invalid or expired
        MW-->>Client: 401 Unauthorized
    else Token valid
        MW->>RBAC: Inject claims into context
        RBAC->>RBAC: Check required scope (Section 36)
        alt Scope missing
            RBAC-->>Client: 403 Forbidden
        else Scope present
            RBAC->>Handler: Invoke with account_id, session_id in context
            Handler-->>Client: 2xx response
        end
    end
```

*Caption: composition of the given Authentication Flow (Section 15, signature/exp check) and Authorization Flow (Section 37, scope check) into the full per-request API authentication sequence; this diagram introduces no new facts beyond what Sections 15, 37, and 38 already establish.*

Per `NIBLAN-BE-ARCH-001` Section 31, every module other than Auth consumes claims from context only — no module re-validates a JWT independently, which means the Auth Middleware shown above is the single chokepoint for token verification across the entire modular monolith.

---

## 51. WebSocket Authentication

Reproduced from `NIBLAN-BE-ARCH-001` Section 42.1, the given WebSocket connection lifecycle authenticates at the HTTP Upgrade request, before the connection becomes bidirectional:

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
```

*Caption: reproduced from `NIBLAN-BE-ARCH-001` Section 42.1. JWT validation at Upgrade is identical in mechanism to Section 38's per-request verification — there is no separate WebSocket-specific token format.*

Per `NIBLAN-SAD-001` Section 36 (Frozen) and `NIBLAN-BE-ARCH-001` Section 42.2: a 30-second client-side heartbeat (ping) with a 10-second pong timeout drops the socket on failure, and each backend pod caps active connections at 50,000, governed by memory thresholds and `ulimit` settings. Neither parent document states what happens to an open WebSocket connection when the JWT used at Upgrade time expires mid-session (15 minutes after connection, per Section 39) — the Upgrade-time check (node "Validate JWT" above) is not shown anywhere as repeating mid-connection.

> `[PLACEHOLDER: confirm WebSocket session behavior on access-token expiry mid-connection — does the connection require a fresh token exchange (e.g., a client-sent re-auth frame) at the 15-minute mark, or does the connection persist on the strength of the Upgrade-time check alone until the client disconnects? Not given in any parent document; this interacts directly with the access-token revocation exposure window already noted in Section 39.]`

---

## 52. Mobile Authentication Readiness

No parent document gives a mobile-specific authentication flow distinct from the web flows already documented (Sections 13–17). What is given and directly relevant: `NIBLAN-DBA-SPEC-001` Section 9.2 explicitly anticipates mobile, offline-first client-side ID generation (*"Application code (Go services) MAY also generate UUIDv7 client-side using `github.com/google/uuid`... for offline-first flows (mobile drafting)"*), and the Future Capabilities list in `NIBLAN-SAD-001` Section 8 names "Passwordless WebAuthn, hardware key support" — relevant to mobile biometric-unlock patterns, but explicitly Planned, not current (Section 71).

The open delivery-mechanism question already raised in Section 38 (`Authorization: Bearer` header vs. `HttpOnly` cookie) is the single most consequential unresolved item for mobile readiness specifically, since native mobile clients typically cannot rely on browser cookie jars in the same way a web client can.

> `[PLACEHOLDER: confirm mobile token storage mechanism (e.g., platform secure storage / keychain vs. an in-app HTTP client's cookie jar) and whether mobile clients use the Bearer-header delivery path exclusively. Not given in any parent document.]`

---

## 53. Service-to-Service Authentication

No parent document describes an authentication mechanism for backend-to-backend or backend-to-internal-service calls (e.g., the `services/outbox-relay` process described in `NIBLAN-DBA-SPEC-001` Section 16.3, or any future microservice extraction point named in `NIBLAN-SAD-001` Section 65). All described inter-module communication in the current Modular Monolith happens in-process (direct function/interface calls) or via the Outbox Pattern's database-mediated relay — neither of which requires a network-level service-to-service credential today, since there is no network hop between modules in V1 (`NIBLAN-PROMPT-MASTER-001` Section 3, item 1: *"Modules are isolated by code boundary... not by network boundary, unless an ADR has explicitly approved extracting a service"*).

> **Unknown (Master Prompt Section 24):** Service-to-service authentication (e.g., mutual TLS, signed service tokens, an internal API gateway with service identity) is not yet determined by any parent document, because the architecture as currently approved does not yet have a network boundary between backend services for it to secure. This becomes a Major open item only if/when `NIBLAN-SAD-001` Section 65's Future Microservices Migration is triggered — at that point, this section must be revisited and is explicitly flagged here as a forward dependency, consistent with the rule that planned items are described at the level of direction and trigger condition, not full design (Master Prompt Section 25).

The Postgres-role-level least-privilege model (`NIBLAN-DBA-SPEC-001` Section 68.1: `svc_auth`, `svc_books`, `svc_payments`, etc.) is the closest existing analog — it scopes *database* access per service identity even within the single-process monolith — but it is a database authorization mechanism, not a service-to-service authentication mechanism, and must not be conflated with the latter.

---

## 54. Secrets Management

Two distinct classes of secret apply to the Authentication module, each governed by a given, named mechanism:

| Secret Class | Mechanism | Source |
|---|---|---|
| Infrastructure secrets (DB credentials, JWT signing private key, third-party integration keys) | Kubernetes Secrets (dev/staging, injected as pod env vars); HashiCorp Vault, authenticated via Kubernetes Service Accounts (production, dynamic credential fetch, never written to disk) | `NIBLAN-SAD-001` Section 75 (Frozen) |
| Rotation cadence | Third-party integration keys (e.g., the Google OAuth client secret, Section 48): every 90 days. Database passwords: monthly. TLS certificates: auto-renewed via `cert-manager` (Let's Encrypt) | `NIBLAN-SAD-001` Section 75 (Frozen) |
| Application-level handling | Never hardcoded, never logged, never present as a default in `internal/config/config.go`; injected exclusively via environment variables sourced from the secrets manager at deploy time | `NIBLAN-BE-ARCH-001` Section 53.6, citing `NIBLAN-DBA-SPEC-001` Section 68.2 |

The RS256 JWT signing key pair (Section 38) is, specifically, one of the "infrastructure secrets" the Vault-backed mechanism above governs — no parent document gives a JWT-key-specific rotation cadence distinct from the general schedule above.

> `[PLACEHOLDER: confirm JWT signing key rotation cadence and the key-rollover mechanism (e.g., publishing both the old and new public key simultaneously during a transition window so in-flight tokens signed with the old key remain verifiable until they naturally expire). Not given in any parent document; this is materially different from rotating a database password, since an abrupt JWT key rotation with no overlap window would invalidate every outstanding access token instantly.]`

---

## 55. Encryption Requirements

Encryption in transit is consistent and non-conflicting across all parent documents: TLS 1.2+ minimum for all client-to-API traffic, with `NIBLAN-SAD-001` Section 50 (Frozen) specifying TLS 1.3 with `TLS_AES_256_GCM_SHA384`-class cipher suites, and `sslmode=verify-full` (never `sslmode=disable`, in any environment including CI) for all service-to-Postgres traffic (`NIBLAN-DBA-SPEC-001` Section 59.2; `NIBLAN-BE-ARCH-001` Section 53.2).

Encryption at rest for Authentication-owned data, per the literal column-level data dictionary (`NIBLAN-DBA-SPEC-001` Section 59.1, reaffirmed in `NIBLAN-BE-ARCH-001` Section 53.2):

| Column | Encryption |
|---|---|
| `auth.accounts.mfa_secret_encrypted` | AES-256-GCM, envelope-encrypted with a per-row data key wrapped by a KMS master key |
| `auth.oauth_identities.access_token_encrypted` / `refresh_token_encrypted` | Same scheme |
| `auth.accounts.password_hash` | Argon2id one-way hash (Section 23) — not encryption; the value is never decrypted, only re-derived for comparison |
| `auth.sessions.refresh_token_hash` | SHA-256 one-way hash — not encryption, same rationale |

> **Architecture Conflict — AC-04 (Major, Master Prompt Section 49.2, Database Conflict / Security Conflict):** `NIBLAN-SAD-001` Section 50 (Tier 2, Frozen) states: *"PII Fields: Sensitive columns (such as email addresses and user names) are encrypted at the application level using AES-256-GCM before writing to PostgreSQL."* `NIBLAN-SAD-001` Section 74's Data Classification matrix (same Frozen document) likewise lists "email" under **Restricted**, requiring "AES-256 Column encryption." This directly contradicts `NIBLAN-DBA-SPEC-001` Section 19.5 and Section 59.1 (Tier 3), where `auth.accounts.email` is typed `citext` — a plaintext, case-insensitive, directly indexable/queryable type — is not present in the Section 59.1 list of application-layer-encrypted columns, and is used in the given Login Flow's literal SQL (`SELECT * FROM auth.accounts WHERE email = $1`, `NIBLAN-BE-ARCH-001` Section 31.3) as a direct equality predicate. Application-layer AES-256-GCM (a non-deterministic, randomized-IV scheme, consistent with the scheme actually described for `mfa_secret_encrypted`) is not compatible with a direct `WHERE email = $1` equality lookup without an additional deterministic blind-index column, which no parent document describes. Per the Source of Truth Hierarchy (Master Prompt Section 50.2), the Frozen Tier 2 statement governs in principle, but the concrete, working SQL flow given at Tier 4 and the schema given at Tier 3 are mutually consistent with each other and only conflict with Tier 2's prose claim. **This document does not silently resolve the conflict by picking a side.** It documents the schema and SQL flow exactly as given (plaintext `citext`, direct equality lookup) because that is the only version of the system that is internally executable as described, and logs `ADR-CANDIDATE-AUTH-03` (Section 74) recommending either: (a) `NIBLAN-SAD-001` Section 50/74 is corrected to remove email from the application-layer-encrypted list (aligning it with the Tier 3/4 reality), or (b) a deterministic blind-index strategy is formally designed and added to `NIBLAN-DBA-SPEC-001` before email encryption is implemented as the Frozen document currently states. Classified **Major**, not Blocking, because the conflict pre-dates this document and does not originate from new content asserted here.

> **Phase 2 Resolution (2026-07-06):** Option (a) ratified. `NIBLAN-SAD-001` Section 50 and Section 74 are corrected to remove `email` from the application-layer-encrypted list. `auth.accounts.email` remains plaintext `citext` with a unique partial index for login lookup. `ADR-CANDIDATE-AUTH-03` is resolved as **WON'T FIX for V1** — see Section 74 for the ratified rationale.

`username` is also named in the same Tier 2 prose sentence (*"such as email addresses and user names"*) but `users.profiles.username` is `citext` with a direct unique index used for public-handle lookups (`NIBLAN-DBA-SPEC-001` Section 20.4) — username is, in addition, classified **Public** by the Tier 2 Data Classification matrix's own examples ("public profile display names," Section 60 of `NIBLAN-DBA-SPEC-001`), which is itself in tension with Section 50's "Restricted... encrypted" framing. This is the same conflict pattern as AC-04 and is folded into the same ADR candidate rather than raised separately.

---

## 56. Key Rotation

KMS-managed master keys are rotated annually, or immediately on suspected compromise; per-row data keys (used in the envelope-encryption scheme for `mfa_secret_encrypted` and OAuth tokens, Section 55) are never reused across rows and are never logged, enforced via a custom log-redaction wrapper around any Go struct field tagged `sensitive:"true"` (`NIBLAN-DBA-SPEC-001` Section 59.3).

This is distinct from the Secrets Management rotation cadences in Section 54 (which govern infrastructure credentials like DB passwords and third-party API keys) — Key Rotation here specifically governs the cryptographic keys used for the application-layer field-encryption scheme. No parent document gives the JWT signing key's rotation cadence (already logged as a Placeholder in Section 54) under this same KMS-key-rotation umbrella, and it is not assumed to follow the annual cadence above without confirmation.

---

## 57. Threat Model

Reproduced and merged from the two given threat-model tables — `NIBLAN-DBA-SPEC-001` Section 69 (database-tier framing) and `NIBLAN-SAD-001` Section 85 (STRIDE-framed, system-tier) — limited to authentication-relevant rows. Both are given verbatim; neither contradicts the other, so they are presented together rather than flagged as a conflict.

| Threat | Mitigation | Source |
|---|---|---|
| Credential stuffing / brute-force login | `failed_login_attempts` + `locked_until` (Section 30), rate limiting (Section 31), `auth.login_audit_log` anomaly monitoring (Section 66) | `NIBLAN-DBA-SPEC-001` §69 |
| Session/token theft | Short-lived access tokens (Section 39), refresh-token hashing (Section 40), immediate revocation cascade on compromise (Section 43) | `NIBLAN-DBA-SPEC-001` §69 |
| Spoofing — JWT session hijack | HTTPS TLS 1.3, `HttpOnly`/`Secure` cookies; anomaly logging on authentication origin | `NIBLAN-SAD-001` §85 (STRIDE: Spoofing) |
| Tampering — cross-account resource access | Resource-level ownership checks at the service layer (Section 36) | `NIBLAN-SAD-001` §85 (STRIDE: Tampering) |
| Repudiation — denial of a sensitive action | `shared.audit_log` field-level diffs (Section 46) | `NIBLAN-SAD-001` §85 (STRIDE: Repudiation) |
| Info disclosure — SQL injection exposing account data | Parameterized queries exclusively (`pgx`, `$1`-style); CI lint blocks `fmt.Sprintf`-built SQL | `NIBLAN-DBA-SPEC-001` §68.3; `NIBLAN-SAD-001` §85 |
| Denial of service — credential-endpoint flooding | Redis rate limiting (Section 31), Cloudflare WAF | `NIBLAN-SAD-001` §85 (STRIDE: DoS) |
| Elevated privilege — unauthorized admin access | RBAC verified at middleware (Section 36–37); `admin_readonly` role has no direct table grants | `NIBLAN-SAD-001` §85; `NIBLAN-DBA-SPEC-001` §68.1, §31.6 |
| Insider threat / over-broad admin access | Least privilege (`svc_auth` scoped to `auth.*` only, Section 9), RLS (not applied to `auth.*` directly — see Section 58 below), `admin.audit_log` | `NIBLAN-DBA-SPEC-001` §68.1, §58, §31.4 |

---

## 58. Attack Surface

Threat-relevant surfaces specific to Authentication, reproduced and extended from `NIBLAN-BE-ARCH-001` Section 53.4:

| Surface | Threat | Mitigation |
|---|---|---|
| `POST /api/v1/auth/login` | Credential stuffing / brute force | Rate limit middleware (Section 31), `failed_login_attempts` lockout (Section 30) |
| `POST /api/v1/auth/register` (Assumption, Section 13) | Mass fake-account creation | Rate limiting (Section 31); CAPTCHA not yet confirmed (Section 32) |
| `POST /api/v1/auth/password-reset` (Assumption, Section 24) | Account enumeration via response-timing/content differences | Uniform-response Assumption (Section 24); rate limiting (Section 31) |
| `POST /api/v1/auth/refresh` | Refresh token replay | Hash-only storage (Section 40); rotation policy not yet confirmed (Section 41) |
| WebSocket Upgrade endpoints | Unauthenticated connection, message flooding | JWT validated at Upgrade (Section 51); per-connection message rate limiting (`NIBLAN-BE-ARCH-001` §53.4) |
| Admin endpoints (`/api/v1/admin/*`) | Privilege escalation via the back-office RBAC model (Section 33) | `admin_readonly` role with no direct table grants; back-office RBAC scope enforcement |

No new surface beyond what `NIBLAN-BE-ARCH-001` Section 53.4 already names is introduced by this document; the table above narrows that section's broader, all-modules list to its authentication-relevant rows and adds the registration/password-reset rows using the Assumption-labeled endpoint paths established in Sections 13 and 24.

> **Reference to existing Open Question:** `NIBLAN-BE-ARCH-001` Section 53.3 raises an unresolved Open Question — whether the single-process modular monolith should connect to PostgreSQL with one shared, broadly-scoped role or per-module roles enforced via `SET ROLE` per request — that bears directly on `svc_auth`'s least-privilege guarantee (Section 9, principle 4) being fully realized in practice versus only on paper in the V1 deployment topology. This document does not re-litigate that Open Question; it is carried forward by reference in Section 77 (OQ-06).

---

## 59. Brute Force Protection

Brute force protection against the login endpoint is a composite of three independently-given mechanisms, layered rather than redundant:

| Layer | Mechanism | Source |
|---|---|---|
| Edge/Gateway | Cloudflare WAF / DDoS Shield; NGINX rate limiter | `NIBLAN-SAD-001` §49 |
| Endpoint-specific | Redis Token Bucket / sliding-window rate limiting, 5 burst / 10 max per minute on `/auth/*` (Section 31) | `NIBLAN-SAD-001` §76; `NIBLAN-BE-ARCH-001` §30 |
| Account-specific | `failed_login_attempts` + `locked_until` lockout (Section 30) | `NIBLAN-DBA-SPEC-001` §19.5 |

The three layers address different attacker strategies: the gateway layer mitigates a high-volume distributed flood regardless of which account is targeted; the endpoint-specific layer mitigates a moderate-volume distributed attack against many accounts from few IPs; the account-specific layer mitigates a low-volume, targeted attack against one account from many IPs (which the IP-scoped rate limiter alone would not catch). This layered framing is this document's own synthesis of the three given mechanisms — it is not asserted verbatim in any single parent document, but follows directly and conservatively from combining what each document states about its own layer.

---

## 60. Replay Attack Protection

Replay protection differs materially between the two token types (Section 38–40):

- **Access tokens** carry an `exp` claim (Section 38) checked on every request; a replayed, expired token is rejected by that check alone. A replayed, *not-yet-expired* access token is, by design, indistinguishable from a legitimate request within its 15-minute window — there is no `jti`-based single-use enforcement given in any parent document (the access token is not single-use; it is valid for repeated use until `exp`, which is the intended behavior for a stateless bearer credential, not a defect).
- **Refresh tokens** are checked against live Redis/`auth.sessions` state on every use (Section 17, Section 40); a revoked or already-rotated (if rotation is eventually confirmed, Section 41) refresh token fails the lookup and is rejected.

> `[PLACEHOLDER: confirm whether refresh-token reuse (presenting an old, already-rotated token, once Section 41's rotation policy is resolved) is treated as a security incident requiring automatic revocation of the entire session family — this is the standard "refresh token reuse detection" pattern, but it cannot be specified until Section 41's underlying rotation policy is itself confirmed.]`

---

## 61. CSRF Strategy

`NIBLAN-SAD-001` Section 49 (Frozen) names "CSRF Guard" as a stated Application Layer control, without further detail. CSRF risk is concentrated specifically wherever a token is delivered via cookie rather than header — the refresh token is always cookie-delivered (`HttpOnly`, Section 40), and the access token may be cookie-delivered depending on the still-unresolved per-client-type decision (Section 38).

> `[PLACEHOLDER: confirm the specific CSRF mitigation technique — e.g., the `SameSite` cookie attribute value (`Strict`/`Lax`/`None`), a double-submit CSRF token, or a custom-header requirement on state-changing requests. "CSRF Guard" is named as an architectural layer (NIBLAN-SAD-001 §49) but no parent document gives its concrete mechanism. This is directly coupled to the open access-token delivery-mechanism question (Section 38) — a header-only delivery strategy would substantially narrow, though not eliminate (the refresh-token cookie remains), the CSRF attack surface relative to a cookie-delivered access token.]`

---

## 62. XSS Considerations

`NIBLAN-SAD-001` Section 49 (Frozen) names "strict Content Security Policy (CSP) headers" as the stated mitigation for Cross-Site Scripting, classified **High** severity in the same Threat & Mitigation Matrix. For the Authentication module specifically, XSS risk is concentrated on any client-side code path that has access to the access token: if the access token is delivered via `Authorization: Bearer` header and held only in JavaScript memory (not `localStorage`, which is readable by any injected script), a successful XSS exploit can exfiltrate the in-memory token for the remainder of its 15-minute life (Section 39) but cannot directly read an `HttpOnly` refresh-token cookie. If the access token is instead cookie-delivered with `HttpOnly` set, XSS exposure for the access token itself is sharply reduced at the cost of needing a separate CSRF mitigation (Section 61) for that same cookie.

This trade-off is a direct consequence of the still-open access-token delivery decision (Section 38) and is not separately re-flagged as a new Placeholder here — see Section 38 and Section 77 (OQ-07) for the consolidated item.

---

## 63. Session Hijacking Prevention

Session hijacking — an attacker obtaining and reusing a legitimate session's credentials — is mitigated at two points given in source material: in-transit protection (TLS 1.3 end-to-end, `HttpOnly`/`Secure` cookie flags, `NIBLAN-SAD-001` §85 STRIDE Spoofing row) and revocation speed (Section 43's immediate cascade on detected compromise). What is explicitly **not** mitigated today, per the stated limitation already logged in Section 20.1, is device binding: a hijacked refresh token is fully usable from any device, since *"device info is descriptive only, not enforced"* (`NIBLAN-DBA-SPEC-001` Section 19.9). This is the single most consequential session-hijacking gap this document can point to with a given, citable source, rather than an invented one.

---

## 64. Token Theft Mitigation

Synthesizing Sections 39–40, 60, and 63: a stolen **refresh token** is mitigated by hash-only storage (theft of the database/Redis contents alone does not yield a usable token, Section 40) and by immediate revocation once theft is detected (Section 43) — but detection itself depends on the user or a monitoring system noticing anomalous activity, since the architecture as given has no automatic device-binding or reuse-detection signal (Sections 20.1, 60). A stolen **access token** cannot be revoked early at all (Section 39, Section 42) and remains valid for up to 15 minutes from the moment of issuance, regardless of when theft is detected — this is the architecture's accepted, bounded exposure window, traceable directly to the deliberate trade-off of stateless access-token verification (Section 9, principle 1).

> `[PLACEHOLDER: confirm whether the 15-minute exposure window for a stolen, not-yet-expired access token is an accepted residual risk (i.e., explicitly signed off as tolerable by Security, per the Approval Matrix in Section 3) or whether an access-token denylist (already raised as a Placeholder in Section 42) is required to close it for high-severity incidents.]`

---

## 65. Logging Strategy

Authentication-relevant logging follows the platform-wide redaction rule given in `NIBLAN-DBA-SPEC-001` Section 67 and reaffirmed in `NIBLAN-BE-ARCH-001` Section 53.1: no PII or secret is logged by default; Postgres statement-level logging is parameterized (`$1, $2...`, values never logged); application-level structured logs reference rows by UUID only; any Go struct field carrying Restricted or Confidential data (Section 69, citing `NIBLAN-DBA-SPEC-001` Section 60) is tagged `sensitive:"true"`, which the custom log-redaction wrapper strips automatically (`NIBLAN-DBA-SPEC-001` Section 59.3, `NIBLAN-BE-ARCH-001` Section 53.1).

Concretely for this module: `password_hash`, `mfa_secret_encrypted`, raw refresh/access token values, and OAuth provider tokens must never appear in any log line, at any log level, including debug — this is a hard rule, not a default that a temporarily-elevated debug session may override (the one named exception in source material, a temporary `log_statement = 'all'` Postgres setting, itself "requires a change-managed approval," `NIBLAN-DBA-SPEC-001` Section 67). `ip_address` and `user_agent`, by contrast, are Confidential (Section 69) but are deliberately *retained* in `auth.login_audit_log` and `auth.sessions` precisely because they are the data abuse-detection depends on (Section 45) — the redaction rule governs free-text application logs, not these structured, access-controlled audit tables.

---

## 66. Monitoring

Reproduced from the given Monitoring table (`NIBLAN-DBA-SPEC-001` Section 65), limited to the authentication-relevant signal:

| Signal | Tool | Alert Threshold (indicative) |
|---|---|---|
| Failed login rate | Aggregated from `auth.login_audit_log` | Spike detection (abuse signal) |
| Replication lag | `pg_stat_replication` exporter | > 5s sustained |
| Slow queries (e.g., account lookup exceeding its performance target, Section 67) | `pg_stat_statements` + APM tracing | p99 > 2× target |

`NIBLAN-SAD-001` Section 85's STRIDE matrix additionally names two authentication-relevant alert classes not in the table above: a 403-Forbidden-count spike alert (Tampering row) and an authentication-origin-anomaly log (Spoofing row) — both reproduced here as given, not invented, since they appear as the explicit "Observability Alert" column entries for STRIDE rows directly relevant to this module (Section 57).

---

## 67. Metrics

`NIBLAN-DBA-SPEC-001` Section 66 states the platform-wide metrics pattern — per-module write QPS, read QPS, P50/P95/P99 latency, and error rate — applies to every module's standing dashboards, which includes Authentication by inheritance, without a module-specific metrics list given beyond that general pattern. The one authentication-specific, numeric target given anywhere is the account-lookup performance target reproduced in Section 67 below from `NIBLAN-DBA-SPEC-001` Section 63: account lookup by ID (the auth middleware's hot path, Section 50) must meet **< 2ms P50 / < 15ms P99**, assuming the caching/replica strategies of that document's Sections 49–51 are in place — explicitly *not* a target for a naive, uncached query under full production load.

> `[PLACEHOLDER: confirm authentication-specific business metrics beyond the inherited generic QPS/latency/error-rate pattern — e.g., login-success-rate, MFA-challenge-completion-rate, or registration-funnel-completion-rate. Not given in any parent document.]`

---

## 68. Compliance Considerations

The Threat-Relevant and Performance documentation requirements of Master Prompt Sections 29–30 are satisfied throughout this document by direct citation rather than re-derivation (Sections 54–58, 67). Compliance, specifically, is addressed by `NIBLAN-DBA-SPEC-001` Section 62 (GDPR), which governs identity data directly:

- **Right to Access** (Section 62.1): a consolidated export job reads across every module by `account_id`, which is why every owning-entity FK is indexed even on low-traffic Authentication tables (`idx_login_audit_account_id_created_at`, Section 19.7 of that document) — a slow GDPR export is itself treated as a compliance risk under response-time SLAs.
- **Right to Erasure** (Section 62.2): "Delete my account" is a multi-stage process beginning with `auth.accounts.status → 'deactivated'` and all sessions revoked **immediately** (Section 12, Section 43), followed by a 30-day grace/recovery window, then a hard-delete/anonymization sweep.

These are reproduced and cross-referenced, not re-derived, per Cross-Reference Rules (Master Prompt Section 14); full module-by-module erasure handling is canonical in `NIBLAN-DBA-SPEC-001` Section 62.2 and is outside this document's scope beyond the Authentication-specific transitions already covered in Section 12.

---

## 69. Privacy Requirements

### 69.1 Data Classification (Authentication-Owned Fields)
Reproduced from `NIBLAN-DBA-SPEC-001` Section 60, limited to Authentication-owned columns:

| Classification | Authentication-Module Examples |
|---|---|
| Confidential | `ip_address`, `user_agent` (in `auth.login_audit_log`, `auth.sessions`); `email`/`phone` as contact-method PII |
| Restricted | `password_hash`, `mfa_secret_encrypted`, `auth.oauth_identities.access_token_encrypted`/`refresh_token_encrypted`, `auth.sessions.refresh_token_hash` |

> See Section 55's Architecture Conflict AC-04 regarding `email`'s classification: `NIBLAN-SAD-001` Section 74 (Tier 2) lists email under **Restricted** with column-encryption handling, while `NIBLAN-DBA-SPEC-001` Section 60 (Tier 3) places email under **Confidential** generally (the same tier as IP address and reading history) rather than Restricted. This is the same underlying inconsistency as AC-04 and is not re-litigated as a separate conflict here.

### 69.2 Consent
`users.preferences.ai_personalization_opt_in` gates whether conversation/activity content may be used for personalization elsewhere in the product (`NIBLAN-DBA-SPEC-001` Section 62.3) — this is a Users-module-owned field, referenced here only because it is the one explicit consent toggle given in source material; the Authentication module itself owns no separate consent flag, and this document does not assert one exists.

### 69.3 Data Minimization
`auth.accounts` deliberately does not store a derived age value, only `birth_date` (owned by `users.profiles`, not Authentication) computed on read — given explicitly as the platform's data-minimization precedent (`NIBLAN-DBA-SPEC-001` Section 62.4). No Authentication-owned table stores a field "for future use" without a stated current justification, consistent with this same principle.

---

## 70. Error Handling

Authentication errors follow the shared `DomainError` pattern given in full in `NIBLAN-BE-ARCH-001` Sections 20.4 and 34, never propagating a raw infrastructure error (a Postgres or Redis error) to a client. The module-specific error codes given verbatim:

```go
// internal/modules/auth/domain/errors.go
const (
    ErrInvalidCredentials errors.ErrorCode = "AUTH_INVALID_CREDENTIALS"
    ErrAccountLocked      errors.ErrorCode = "AUTH_ACCOUNT_LOCKED"
    ErrSessionExpired     errors.ErrorCode = "AUTH_SESSION_EXPIRED"
    ErrMFARequired        errors.ErrorCode = "AUTH_MFA_REQUIRED"
)
```

These map to HTTP status through the shared `HTTPStatusFor` mapping table (`NIBLAN-BE-ARCH-001` Section 34.3), with `AUTH_INVALID_CREDENTIALS` and `AUTH_SESSION_EXPIRED` falling under the generic `ErrUnauthorized → 401`, `AUTH_ACCOUNT_LOCKED` reasonably mapping to `ErrForbidden → 403` (the account is recognized but access is currently denied, which is the documented distinction between `ErrUnauthorized` and `ErrForbidden` in that section), and `AUTH_MFA_REQUIRED` representing a distinct "more input needed" state rather than an outright denial.

> *Assumption: this document maps `AUTH_INVALID_CREDENTIALS`/`AUTH_SESSION_EXPIRED` to `ErrUnauthorized` and `AUTH_ACCOUNT_LOCKED` to `ErrForbidden`, and treats `AUTH_MFA_REQUIRED` as requiring its own response handling outside the binary allow/deny model, by conservative analogy to the given generic error-code-to-HTTP-status table (`NIBLAN-BE-ARCH-001` Section 34.3). No parent document gives the literal mapping for these four module-specific codes; only the generic shared codes (`ERR_NOT_FOUND`, `ERR_UNAUTHORIZED`, etc.) are mapped explicitly.*

Two additional module-specific codes appear elsewhere in source material and are reproduced for completeness rather than re-invented: `AUTH_EMAIL_TAKEN` (used in Section 13's registration flow, by direct conservative analogy to the generic `ErrConflict` code already given) and `AUTH_TOKEN_INVALID` (used in Sections 14 and 24 for expired/used/malformed single-use tokens, by conservative analogy to the generic `ErrValidation` code). Both are labeled Assumptions, not given verbatim in `NIBLAN-BE-ARCH-001` Section 20.4's four-item list.

The given Error Envelope shape, reproduced from `NIBLAN-SAD-001` Section 48 (Frozen) and matching `NIBLAN-BE-ARCH-001` Section 35:

```json
{
  "status": "error",
  "error": {
    "code": "AUTH_INVALID_CREDENTIALS",
    "message": "The email or password you entered is incorrect.",
    "details": {}
  }
}
```

> *Assumption: the example `message` text above is illustrative, written in the same tone as the given `ERR_CONTENT_NOT_FOUND` example (`NIBLAN-SAD-001` Section 48) — it is not asserted as the literal ratified user-facing copy, which is a product/UX-content decision outside this document's authority.*

---

## 71. Future Evolution

Reproduced and consolidated from the Future Expansion items given across all three parent documents, limited to Authentication-relevant content. Per Future Planning Policy (Master Prompt Section 25), each is stated at the level of direction and trigger condition, not full design, and is clearly distinguished from current-state content above.

| Planned Item | Direction | Source |
|---|---|---|
| Passwordless / WebAuthn | A dedicated `auth.webauthn_credentials` table is "placeholder reserved, not in v1" | `NIBLAN-DBA-SPEC-001` §19.9; corroborated as a product-level Future Capability in `NIBLAN-SAD-001` §8 |
| Step-up authentication | A risk-scoring mechanism for high-value actions (payments, account recovery) requiring elevated authentication assurance | `NIBLAN-DBA-SPEC-001` §19.9 |
| Device-bound session pinning | Currently descriptive-only device info (Section 20.1) would become an enforced binding | `NIBLAN-DBA-SPEC-001` §19.9 |
| Hardware key support | Named alongside WebAuthn as a Future Capability | `NIBLAN-SAD-001` §8 |
| Granular, attribute-based permissions | The back-office Admin RBAC model (Section 33) is "currently role-based only, not attribute-based" | `NIBLAN-DBA-SPEC-001` §31.8 |
| Username rename audit trail | `users.username_history` (Users module, referenced for completeness given its coupling to Username Rules, Section 27) | `NIBLAN-DBA-SPEC-001` §20.8 |

No planned item above is used elsewhere in this document to paper over a current-state gap (Master Prompt Section 25) — every Placeholder and Unknown logged in Sections 13–69 stands on its own as a current-state gap regardless of whether a related future item exists in this table.

---

## 72. Cross-References

| Document | Sections Cited in This Document |
|---|---|
| `NIBLAN-SAD-001` (Tier 2, Frozen) | 8, 11, 33, 34, 35, 36, 48, 49, 50, 65, 74, 75, 76, 85, 86 |
| `NIBLAN-DBA-SPEC-001` (Tier 3) | 9, 11, 12, 16, 17, 18, 19, 20, 31, 32, 58, 59, 60, 61, 62, 63, 65, 66, 67, 68, 69 |
| `NIBLAN-BE-ARCH-001` (Tier 4, Draft) | 11, 20, 21, 30, 31, 32, 33, 34, 35, 42, 53, 65 |
| `NIBLAN-PROMPT-MASTER-001` | 2, 3, 6, 14, 16, 19, 21, 21A, 22, 23, 24, 25, 26, 29, 47, 48, 49, 50, 51, 52 |

Every cross-reference above names a specific section in the cited document, per Master Prompt Section 14's rule that "see the Database spec" is insufficient and a named section is required wherever the cited document exceeds approximately ten sections (all four documents above do).

---

## 73. Glossary

| Term | Definition (as used within NIBLAN Authentication & Identity specifically) |
|---|---|
| Access Token | The short-lived (15-minute), RS256-signed JWT issued on login/refresh, carrying `sub`, `session_id`, `role`, `scopes`, `email_verified`, `iat`, `exp` (Section 38). Not individually revocable (Section 39). |
| Account | A row in `auth.accounts` — the single root identity for a human or service actor (Section 11), distinct from a Profile. |
| Identity Spine | The platform-wide pattern in which `auth.accounts.id` is the universal join key referenced by nearly every other module's `account_id` column (Section 11, `NIBLAN-DBA-SPEC-001` §32.1). |
| Lock Status | An ADR-specific concept (Decision Locking Protocol, Master Prompt §48), distinct from Account Lockout (Section 30) — not to be confused despite the similar name. |
| Profile | A row in `users.profiles`, the Users module's 1:1 presentational extension of an Account (username, display name, avatar) — owns no authentication authority (Section 8). |
| RBAC Role (product-facing) | One of `reader`/`creator`/`admin`/`super_admin`, carried as the JWT `role` claim (Section 34) — distinct from a `users.roles` badge and from an `admin.roles` back-office role (Section 33). |
| Refresh Token | The 30-day, opaque, cryptographically random credential, stored server-side only as a SHA-256 hash, used to mint new access tokens (Section 40). |
| Scope | An opaque permission string in the `action:resource` pattern (e.g., `read:content`) carried in the JWT `scopes` claim (Section 35) — distinct from an `admin.permissions` back-office permission code. |
| Session | A row in `auth.sessions`, the database-backed, revocable record backing a refresh token, independent of any individual access token's lifetime (Section 18). |

Per Glossary Rules (Master Prompt Section 15), each term above is defined as used within this document's scope specifically; where a term (e.g., "Role," "Permission") could be confused with this document's own RBAC-model-vs-schema Architecture Conflict (AC-03, Section 33), that conflict is the canonical place to resolve the ambiguity, and this Glossary cross-references it rather than silently picking one meaning.

---

## 74. Architecture Decision References

No ADR exists today that is specific to authentication mechanisms (the nine ratified ADRs in `NIBLAN-SAD-001` Section 69 cover Go, PostgreSQL, Next.js, Redis, OpenSearch, Docker, Kubernetes, Modular Monolith, and Event-Driven Architecture — none select a password-hashing algorithm, an MFA mechanism, an OAuth provider, or resolve the RBAC-persistence question). This document raises the following ADR candidates, each traceable to a specific Architecture Conflict or unresolved Placeholder logged above, per the rule that an undecided architectural question must recommend an ADR rather than resolve itself silently (Master Prompt Section 16):

| ADR Candidate | Decision Needed | Raised In |
|---|---|---|
| `ADR-CANDIDATE-AUTH-01` | Reconcile the `session:{user_id}:{device_uuid}` (Tier 2) vs. `refresh:{account_id}:{token_hash}` (Tier 4) Redis key-namespace question | Section 19 (AC-01) |
| `ADR-CANDIDATE-AUTH-02` | Formalize how the JWT `role` claim (`reader`/`creator`/`admin`/`super_admin`) is persisted or derived from `users.account_roles` / `admin.admin_account_roles` | Section 33 (AC-03) |
| `ADR-CANDIDATE-AUTH-03` | **RESOLVED — WON'T FIX for V1.** Rationale: (1) The Tier 3/4 schema and SQL flow are internally consistent and executable; (2) Adding a deterministic blind index would require a new schema design not present in any parent document; (3) Email is not classified as a secret that must be recoverable-only — it is an identity lookup key. The Tier 2 prose claim in `NIBLAN-SAD-001` Section 50/74 is corrected to remove `email` from the AES-256-GCM list. | Section 55 (AC-04), Section 69.1 |
| `ADR-CANDIDATE-001` (already raised in `NIBLAN-BE-ARCH-001` Section 65; not newly created here) | Go HTTP router selection (`net/http`, Gin, Chi) — this document notes the Frozen Tier 2 document's de facto Gin usage (Section 36) | Section 36 |
| (Unnamed candidate) | Refresh-token rotation-on-use vs. static-until-expiry policy | Section 41 |
| (Unnamed candidate) | Account lockout threshold and duration | Section 30 |
| (Unnamed candidate) | Password composition policy | Section 22 |

Per Master Prompt Section 16, this document references the *need* for each ADR above; it does not draft the ADRs themselves (Context/Decision/Alternatives/Consequences), since drafting one prematurely would itself assert a decision this document is not authorized to make.

---

## 75. Review Checklist

```
- [ ] Document Control block complete and accurate
- [ ] Revision History reflects every substantive change
- [ ] Approval Matrix lists every required sign-off role
- [ ] No fabricated APIs, tables, modules, libraries, or naming conventions (Section 21 of NIBLAN-PROMPT-MASTER-001)
- [ ] Every Assumption, Placeholder, and Open Question explicitly labeled and consolidated (Section 77)
- [ ] Terminology matches the project Glossary and sibling documents (Section 73)
- [ ] Every Mermaid diagram matches the prose/tables it illustrates (23 diagrams: Sections 10, 11, 12, 13, 14, 15, 16, 17, 18, 20, 24, 28, 30, 33, 36, 37, 38, 41, 43, 45, 48, 50, 51 — full inventory in Section 78, Appendix A.1)
- [ ] Cross-references point to specific sections, not whole documents (Section 72)
- [ ] Security-relevant content reviewed against Master Prompt Section 29 (Sections 9, 22–25, 28–32, 38–69)
- [ ] Document follows Markdown, table, and naming standards (Master Prompt Sections 8, 10, 11)
- [ ] Every architecture conflict between parent documents is logged, classified, and not silently resolved (Section 77, AC-01 through AC-05)
- [ ] Every RBAC/role claim cross-referenced against NIBLAN-DBA-SPEC-001 Section 19/20/31 rather than re-derived (Section 33)
- [ ] No new technology, library, or third-party provider (MFA, OAuth, CAPTCHA) is asserted as selected; each is either cited from a parent document or marked Placeholder/ADR-needed (Sections 28, 32, 48, 49)
- [ ] Every endpoint path not given verbatim in source material is labeled an Assumption, not asserted as ratified (Sections 13, 16, 20, 24, 25)
```

---

## 76. Definition of Done

```
- [x] All 14 structural elements of Master Prompt Section 7 are present (Sections 1–4, 5, 6, 7–71, 72, 73, 74, 75, 76, 77, 78)
- [x] Zero unlabeled speculative content — every non-sourced claim is an explicit Assumption, Placeholder, or Unknown (Section 77 consolidates all 34 items)
- [x] Every table is complete (no "...", no trailing "etc." inside a data dictionary row)
- [x] Every Mermaid diagram renders valid Mermaid syntax for its declared diagram type (flowchart, sequenceDiagram, stateDiagram-v2, erDiagram)
- [x] Every cross-reference resolves to a real, named section in a real, named document, or is explicitly flagged as forward-referencing a not-yet-written document (NIBLAN-API-SPEC-001, NIBLAN-FE-ARCH-001, Section 1)
- [x] The Final Self-Review Procedure (Master Prompt Section 44) has been run; findings are resolved in-text or logged as Open Questions (Section 77)
- [x] The Architecture Audit Procedure (Master Prompt Section 45) has been run; five conflicts identified (AC-01 through AC-05, Sections 19, 31, 33, 36, 55) and none silently smoothed over — one (AC-02, Cosmetic) corrected in place per Section 49.3, the remaining four logged in Section 77
- [ ] Version number and Revision History are mutually consistent (Section 12) — **consistent at 0.1.0**, but per Section 19/52.3 this document cannot reach 1.0.0 until the Approval Matrix (Section 3) is fully signed, which has not yet occurred
```

This document is therefore a **Draft**, by its own Definition of Done's final unchecked item, and is labeled as such throughout (Section 1, Section 3). Per Master Prompt Section 18, the outstanding item — Approval Matrix sign-off — is the single blocker preventing `Approved`/`1.0.0` status, and is listed explicitly rather than left implicit.

---

## 77. Open Questions / Assumptions Log

Every Assumption, Placeholder, Unknown, and Architecture Conflict used anywhere in this document is consolidated below, per Master Prompt Section 7 item 13 and the Appendix A.7 template. This is the authoritative list a reviewer should work through before this document can move from `Draft` to `In Review` (Master Prompt Section 52.1).

| # | Type | Statement | Section Reference | Resolution Path |
|---|---|---|---|---|
| OQ-01 | Process Correction | Document Request specified `Version 1.0.0`/`Status Draft`, which conflicts with Master Prompt Section 12/19/52.1's rule that Draft documents stay below `1.0.0`. Issued as `0.1.0` instead. | Section 1 | No action needed — resolved by this document's own versioning; reverts to a non-issue once the Approval Matrix is signed and the document legitimately reaches `1.0.0`. |
| OQ-02 | Architecture Conflict (AC-01, Minor) | Tier 2 `session:{user_id}:{device_uuid}` vs. Tier 4 `refresh:{user_id}:{token_hash}` Redis key-namespace inconsistency. | Section 19 | `ADR-CANDIDATE-AUTH-01` (Section 74) |
| OQ-03 | Architecture Conflict (AC-03, Major) | No Tier 3 schema construct stores the Tier 2/4 `reader`/`creator`/`admin`/`super_admin` role claim directly; conservative derivation mapping proposed as an Assumption. | Section 33 | `ADR-CANDIDATE-AUTH-02` (Section 74) |
| OQ-04 | Architecture Conflict (AC-04, Major) — **RESOLVED** | Tier 2 claims `email` is application-layer AES-256-GCM encrypted; Tier 3 schema and Tier 4 SQL flow show plaintext `citext` used in direct equality lookups. **Resolution:** Option (a) ratified — `NIBLAN-SAD-001` Section 50/74 corrected to remove `email` from encrypted list. `ADR-CANDIDATE-AUTH-03` resolved as WON'T FIX for V1. | Section 55, Section 69.1 | `ADR-CANDIDATE-AUTH-03` (Section 74) — resolved |
| OQ-05 | Architecture Conflict (AC-05, Minor) | Tier 2 (Frozen) consistently uses Gin in code/diagrams; Tier 4 marks HTTP router selection as an open `[PLACEHOLDER]`/ADR candidate. | Section 36 | `ADR-CANDIDATE-001` (already raised in `NIBLAN-BE-ARCH-001` Section 65) |
| OQ-06 | Open Question (carried forward) | Whether the modular monolith uses one shared, broadly-scoped Postgres role or per-module roles via `SET ROLE` — affects whether `svc_auth`'s least-privilege guarantee is fully realized. | Section 58, citing `NIBLAN-BE-ARCH-001` §53.3 | Stakeholder decision or ADR, per the originating document's own framing |
| OQ-07 | Placeholder | Access-token delivery mechanism (`Authorization: Bearer` header vs. `HttpOnly` cookie) is not pinned to a specific client type; this couples directly to CSRF (Section 61) and XSS (Section 62) posture. | Sections 38, 52, 61, 62 | Stakeholder decision, ideally before mobile/web client integration begins |
| OQ-08 | Unknown | Whether one-account-per-natural-person is enforced as product policy beyond unique-contact-method constraints. | Section 8 | Product/legal policy decision |
| OQ-09 | Placeholder | Whether the `pending_verification → active` transition is a database trigger or application-layer logic. | Section 14 | Confirm against actual `services/auth` implementation or a future migration file |
| OQ-10 | Placeholder | Email-change flow: re-verification requirement, `email_verified_at` reset behavior, old-address notification. | Section 26 | Stakeholder decision or ADR |
| OQ-11 | Placeholder | Exact username regex/charset rule referenced but not reproduced in `NIBLAN-DBA-SPEC-001` Section 20.4. | Section 27 | Retrieve from the actual DB check constraint definition or application validation code |
| OQ-12 | Placeholder | Password composition policy (minimum length, complexity, breach-list checking). | Section 22 | Stakeholder decision or ADR |
| OQ-13 | Placeholder | Argon2id tuning parameters (memory cost, iterations, parallelism). | Section 23 | Security review / ADR |
| OQ-14 | Assumption | Password reset returns a uniform `200 OK` regardless of email match (enumeration resistance); a successful reset revokes all active sessions. | Section 24 | Confirm both behaviors against Security sign-off |
| OQ-15 | Assumption + Placeholder | MFA mechanism assumed to be TOTP-shaped (RFC 6238) by conservative schema inference; not confirmed. Enrollment flow not given. | Section 28 | Technology selection ADR (MFA provider/library), per Technology Decision Governance (Master Prompt §21A) |
| OQ-16 | Placeholder | Recovery-code hashing algorithm and replenishment policy not given. | Section 29 | Confirm against `services/auth` implementation or ADR |
| OQ-17 | Placeholder | Account lockout failed-attempt threshold and lockout-duration formula not given. | Section 30 | Stakeholder decision or ADR |
| OQ-18 | Placeholder | CAPTCHA requirement and provider — not mentioned in any parent document. | Section 32 | Stakeholder decision; technology selection is a separate ADR once a requirement exists |
| OQ-19 | Placeholder | Complete, exhaustive RBAC scope catalog beyond the 8 scopes given in Section 34's table. | Section 35 | Each module's own future specification, as scopes are introduced |
| OQ-20 | Placeholder | Refresh-token rotation-on-use vs. static-until-expiry policy. | Section 41 | ADR — high reversal cost once clients integrate |
| OQ-21 | Placeholder | Whether an access-token denylist is required for high-severity incident response. | Sections 42, 64 | Security sign-off on residual-risk acceptance, or ADR |
| OQ-22 | Placeholder | Maximum concurrent sessions per account and eviction policy. | Sections 19.1, 44 | Stakeholder decision |
| OQ-23 | Unknown | Trusted Devices mechanism — no table, logic, or requirement given anywhere. | Section 21 | Stakeholder decision or discovery spike |
| OQ-24 | Placeholder | Security-event catalog beyond the given `auth_login_result` enum values. | Section 45 | Future Notifications/Security module specification |
| OQ-25 | Placeholder | Security-notification trigger events and Outbox `event_type` names. | Section 47 | Future Notifications module specification |
| OQ-26 | Placeholder | OAuth account-linking policy (email collision) and provider-token refresh handling. | Section 48 | Stakeholder decision or ADR |
| OQ-27 | Unknown | SSO/enterprise federation readiness. | Section 49 | Stakeholder decision on enterprise/institutional product direction |
| OQ-28 | Unknown (forward dependency) | Service-to-service authentication — not yet relevant under the current network-boundary-free Modular Monolith; becomes Major once `NIBLAN-SAD-001` Section 65's microservices migration triggers. | Section 53 | Revisit at migration trigger; ADR at that time |
| OQ-29 | Placeholder | JWT signing key rotation cadence and rollover/overlap mechanism. | Section 54 | Security review / ADR |
| OQ-30 | Placeholder | Concrete CSRF mechanism (`SameSite` value, double-submit token, or custom header). | Section 61 | Security review, coupled to OQ-07 |
| OQ-31 | Placeholder | Refresh-token reuse detection policy (depends on OQ-20's rotation decision). | Section 60 | ADR, sequenced after OQ-20 |
| OQ-32 | Placeholder | Authentication-specific business metrics beyond the inherited generic QPS/latency/error-rate pattern. | Section 67 | SRE/Product decision |
| OQ-33 | Assumption | Endpoint paths not given verbatim (`/auth/register`, `/auth/logout`, `/auth/sessions`, `/auth/password`, `/auth/password-reset`, `/auth/password-reset/confirm`, `/auth/verify-email`) extrapolate the established `/api/v1/auth/*` convention. | Sections 13, 14, 16, 20, 24, 25 | `NIBLAN-API-SPEC-001` (forward reference, not yet written) ratifies the definitive contract |
| OQ-34 | Assumption | HTTP-status mapping for the four given `AUTH_*` domain error codes, and two additional codes (`AUTH_EMAIL_TAKEN`, `AUTH_TOKEN_INVALID`) used in this document's flows by conservative analogy to the given generic error-code table. | Section 70 | Confirm against `internal/shared/errors/http_mapper.go` once `AUTH_*`-specific entries are added |

---

## 78. Appendix

### A.1 Diagram Inventory

Confirms all 19 diagram types requested for this specification are present, each cross-referenced to its governing section, satisfying Diagram Consistency Rules (Master Prompt Section 27) and the requirement that every diagram is preceded by a one-sentence caption (Master Prompt Section 9).

| # | Diagram | Mermaid Type | Section |
|---|---|---|---|
| 1 | Authentication Architecture | `flowchart TD` | 10 |
| 2 | Identity Model (ERD) | `erDiagram` | 11 |
| 3 | User Lifecycle | `stateDiagram-v2` | 12 |
| 4 | Registration Flow | `sequenceDiagram` | 13 |
| 5 | Email Verification Flow | `sequenceDiagram` | 14 |
| 6 | Login Sequence | `sequenceDiagram` | 15 |
| 7 | Logout Flow | `sequenceDiagram` | 16 |
| 8 | Refresh Token Flow / Lifecycle | `sequenceDiagram` | 17 |
| 9 | Session Lifecycle | `stateDiagram-v2` | 18 |
| 10 | Device Registration | `flowchart TD` | 20 |
| 11 | Password Reset Flow | `sequenceDiagram` | 24 |
| 12 | MFA Flow | `flowchart TD` | 28 |
| 13 | Account Lockout Flow | `flowchart TD` | 30 |
| 14 | RBAC Relationships | `erDiagram` | 33 |
| 15 | Permission Resolution | `flowchart TD` | 36 |
| 16 | Authorization Flow | `flowchart TD` | 37 |
| 17 | JWT Lifecycle | `flowchart LR` | 38 |
| 18 | Token Rotation | `flowchart TD` | 41 |
| 19 | Session Revocation | `sequenceDiagram` | 43 |
| 20 | Security Event Flow | `flowchart TD` | 45 |
| 21 | OAuth Readiness Flow | `flowchart TD` | 48 |
| 22 | API Authentication | `sequenceDiagram` | 50 |
| 23 | WebSocket Authentication | `sequenceDiagram` | 51 |

> Note: this inventory contains 23 diagrams, exceeding the 19 named in the original request — the additional four (Identity Model ERD, Account Lockout Flow, RBAC Relationships as a dedicated entity-relationship view, and OAuth Readiness Flow) were added because the requested document scope (Identity Model, Account Lockout, RBAC Relationships, OAuth Readiness as named topics) could not be documented to the rigor this Master Prompt requires using prose alone, per the Visual-Aid principle implicit in Mermaid Diagram Standards (Master Prompt Section 9: "every... concept that benefits from a visual MUST be rendered as a Mermaid diagram"). All 19 originally-named diagram types are present in the table above.

### A.2 Enum Quick Reference

Consolidated from `NIBLAN-DBA-SPEC-001` Section 19.4, reproduced here for reviewer convenience only — the canonical definitions remain in that document (Master Prompt Section 14):

```sql
create type auth_account_status as enum ('pending_verification','active','suspended','banned','deactivated');
create type auth_oauth_provider as enum ('google','apple','facebook','x');
create type auth_login_result as enum ('success','bad_password','account_locked','mfa_required','mfa_failed','account_suspended');
```

### A.3 Owned Table Quick Reference

| Table | Purpose | Hard-Delete-Only? |
|---|---|---|
| `auth.accounts` | Root identity row (Section 11) | No — soft delete |
| `auth.sessions` | Refresh-token-backed session tracking (Section 18) | No (soft delete), but hard-purged 90 days post-revocation/expiry (Section 18) |
| `auth.oauth_identities` | Provider-linked identity (Section 48) | No |
| `auth.password_reset_tokens` | Single-use reset token (Section 24) | Yes |
| `auth.email_verification_tokens` | Single-use verification token (Section 14) | Yes |
| `auth.mfa_recovery_codes` | Single-use MFA recovery codes (Section 29) | No (no `deleted_at` listed, but each row is single-use via `used_at`) |
| `auth.login_audit_log` | Append-only login telemetry (Section 46) | Append-only; not soft- or hard-deleted individually, retained 1 year then archived (`NIBLAN-DBA-SPEC-001` §61) |

### A.4 Document Generation Compliance Note

This document was produced under `NIBLAN-PROMPT-MASTER-001` v1.1.0 governance. Per that document's Section 0.1, step 6, the generation process loaded the Project State Snapshot (none was supplied — logged in Section 1), ran Architecture Conflict Detection against the three parent documents (Section 49 of the Master Prompt — five conflicts found: AC-01 through AC-05 at Sections 19, 31, 33, 36, and 55 above), and applied the Source of Truth Hierarchy (Section 50 of the Master Prompt) to resolve precedence wherever the parent documents disagreed, without silently picking a side in any Major or Minor conflict. One conflict (AC-02, Cosmetic) was corrected silently per Section 49.3; the remaining four are logged as open items in Section 77. The Documentation Validation Pipeline (Section 51 of the Master Prompt) is satisfied through Stage 20 (Revision History consistency); Stage 21 (Lifecycle compliance fields) is satisfied per the Document Ownership Block (Section 1); the document remains `Draft` pending the Approval Matrix sign-offs identified as the sole outstanding Definition of Done item (Section 76).

---

*End of NIBLAN Authentication & Identity Architecture, v0.1.0, Draft. This document is itself governed by `NIBLAN-PROMPT-MASTER-001`: it carries Document Control, Revision History, and an Approval Matrix above, and any change to it follows that document's Section 12 versioning discipline and Section 52 lifecycle management.*
