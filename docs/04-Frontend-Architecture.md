# NIBLAN Frontend Engineering Architecture

**Document Type:** Enterprise Frontend Engineering Architecture Specification
**Status:** Draft
**Classification:** Internal — Confidential

---

## 1. Document Control

> **ADR** = Architecture Decision Record — a documented choice about a significant architectural concern.


| Field | Value |
|---|---|
| Document Title | NIBLAN Frontend Engineering Architecture |
| Document Code | NIBLAN-FE-ARCH-001 |
| Version | 1.0.0 |
| Owner | Staff Frontend Engineer (role) |
| Audience | Frontend Engineering (all knowledge milestones, team of 50+), Principal Software Architect, QA Engineering, Platform/SRE, Security Reviewers, Backend Engineering Leads |
| Related Documents | NIBLAN-SAD-001 (System Architecture, v1.0.0, Approved/Frozen), NIBLAN-DBA-SPEC-001 (Database Architecture, v1.0.0, Approved for Implementation) |
| Storage Location | `docs/04-Frontend-Architecture.md` |
| Review Cycle | Quarterly, or immediately on any breaking change to routing, authentication, or API contract assumptions |

### Document Ownership Block

| Field | Value |
|---|---|
| Document Owner | Staff Frontend Engineer (role) |
| Technical Reviewer(s) | Frontend Engineering Leads (per feature area) |
| Architecture Reviewer | Principal Software Architect |
| Final Approver | Chief Software Architect |
| Current Status (Lifecycle State) | Draft |
| Current Version | 1.0.0 |
| Last Review Date | 2026-06-30 |
| Next Scheduled Review | On Approval Matrix sign-off, or 2026-09-30, whichever is sooner |

> **Note on Version/Status:** This document is requested at version `1.0.0` with `Status: Draft`. Under this prompt's own Versioning Rules (Section 12) and Freeze & Approval Rules (Section 19) of `NIBLAN-PROMPT-MASTER-001`, a version `≥ 1.0.0` is normally treated as Approved/Frozen, while a `Draft` document is conventionally versioned below `1.0.0`. This document carries open Placeholders and ADR-Required items (Section 46) and is therefore **not** authoritative for implementation in its current state regardless of its version label. The Approval Matrix below records every required sign-off as Pending; this document does not enter the Frozen state until those sign-offs land and every Blocking/Major item in Section 46 is resolved. This discrepancy is logged as Open Question OQ-01 (Section 46).

### Purpose

This sub-section exists to establish ownership, classification, and governance for the document itself, mirroring the precedent set in `NIBLAN-SAD-001` Section 1 and `NIBLAN-DBA-SPEC-001` Section 1.

---

## 2. Revision History

| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 0.1.0 | 2026-06-30 | Staff Frontend Engineer (role) | Initial draft generated from `NIBLAN-SAD-001` v1.0.0 and `NIBLAN-DBA-SPEC-001` v1.0.0 per `NIBLAN-PROMPT-MASTER-001` v1.1.0 |
| 1.0.0 | 2026-06-30 | Staff Frontend Engineer (role) | Version set to `1.0.0` per explicit Document Request instruction; document remains functionally in Draft state (see Document Control note above) pending Approval Matrix sign-off and resolution of Open Questions (Section 46) |

---

## 3. Approval Matrix

| Role | Approval Scope | Status |
|---|---|---|
| Staff Frontend Engineer (Document Owner) | Full document | Pending |
| Principal Software Architect | Architectural coherence with `NIBLAN-SAD-001`; Sections 7–13, 40 | Pending |
| Chief Database Architect | Sections 20, 21, 24, 25 (data/API alignment with `NIBLAN-DBA-SPEC-001`) | Pending |
| Head of Security | Sections 21, 22, 23, 35 (authentication, authorization, session, security guidelines) | Pending |
| Frontend Engineering Leads (per feature area) | Sections 10–39 as applied to their respective feature areas | Pending |
| QA / Release Auditor | Section 38 (Testing Strategy), Section 45 (Definition of Done) | Pending |

> A frozen document may still contain Open Questions if those items are explicitly approved as acceptable known-gaps at sign-off time (`NIBLAN-PROMPT-MASTER-001` Section 19). This document is not yet at that stage — every entry above is Pending.

---

## 4. Table of Contents

1. Document Control
2. Revision History
3. Approval Matrix
4. Table of Contents
5. Purpose, Scope & Non-Goals
6. Audience
7. Frontend Vision & Philosophy
8. Engineering & Architecture Principles
9. Technology Stack
10. Project & Folder Structure
11. App Router Architecture & Routing Strategy
12. Rendering Strategy
13. Layout Architecture
14. Component Architecture & UI Composition
15. Design System Architecture, Design Tokens & Styling Standards
16. Theme Management
17. Responsive Design
18. Accessibility
19. Internationalization & Localization
20. API Layer
21. Authentication Integration
22. Authorization
23. Session Management
24. State Management Requirements
25. Data Fetching & Client Cache Requirements
26. Forms Architecture & Validation Requirements
27. Error Handling
28. Loading States, Empty States & Skeleton Screens
29. Optimistic UI Guidelines
30. WebSocket Integration
31. File Upload Architecture
32. Image Optimization
33. Metadata Strategy & SEO Strategy
34. Performance Strategy, Code Splitting & Lazy Loading
35. Security Guidelines
36. Environment Configuration
37. Logging, Monitoring & Analytics Hooks
38. Testing Strategy
39. Naming Standards & Code Style Standards
40. Future Evolution
41. Cross-References
42. Glossary
43. Architecture Decision References
44. Review Checklist
45. Definition of Done
46. Open Questions / Assumptions Log
47. Appendix

---

## 5. Purpose, Scope & Non-Goals

### Purpose

This document is the authoritative engineering reference for every frontend engineer building or maintaining the NIBLAN Next.js web application. It defines project structure, rendering and routing strategy, component architecture, state and data-fetching requirements, the API/authentication integration contract, and the quality, performance, security, and testing standards the frontend must satisfy. A frontend engineer should be able to implement a new feature end-to-end against this document without requiring further architectural clarification, except where a section is explicitly marked as a Placeholder or ADR-Required (Section 46).

### Scope

This document covers the NIBLAN web client built on Next.js (App Router), TypeScript, React, and Tailwind CSS, as named in the Document Request's Approved Technologies list and confirmed by `NIBLAN-SAD-001` ADR-003. It covers how that client communicates with the Go modular-monolith backend over REST and WebSocket, how it authenticates against the JWT-based scheme defined in `NIBLAN-SAD-001` Section 33, and how it is structured, styled, tested, and shipped.

### Non-Goals

This document does not define: the Go backend's internal service architecture (reserved for a future `NIBLAN-BE-ARCH-001`, Tier 4 — not yet written, see Section 46, OQ-02); concrete REST endpoint paths beyond the URL convention already established in `NIBLAN-SAD-001` Section 32 (reserved for a future `NIBLAN-API-SPEC-001`, Tier 7); the native mobile client (`NIBLAN-SAD-001` Section 2 lists Next.js + React as the web frontend; a native/React Native mobile client is referenced only in the C4 Container Diagram, `NIBLAN-SAD-001` Section 27, and is out of scope here); or final visual design artifacts (wireframes, high-fidelity mockups) — this document defines the *engineering* architecture that any approved visual design is implemented against.

---

## 6. Audience

This document is written for: frontend engineers (new hires through staff-level) implementing NIBLAN features; the Principal Software Architect verifying cross-document architectural coherence; QA engineers designing test strategy against Section 38; Security reviewers verifying Sections 21–23 and 35; and backend engineering leads who need to understand what contract shape the frontend expects from their modules (Section 20).

---
## 7. Frontend Vision & Philosophy

### Vision

The NIBLAN frontend exists to deliver a global, multilingual reading and learning knowledge growth — books, articles, podcasts, live Reading Rooms, AI tutoring, and Knowledge Forest-driven progress — with instant page loads, strong SEO discoverability for public content, and real-time responsiveness for profile-based interactions and AI features. User-generated profile posts remain profile-scoped; they may be public or follower-only, and there is no global homepage feed or forum for such posts. Per `NIBLAN-SAD-001` Section 19, Next.js was selected specifically because NIBLAN's catalog content (books, articles, author profiles) must be crawlable and indexable, while its interactive surfaces (Reading Rooms, AI chat) require rich client-side interactivity. The frontend architecture is built around that duality rather than treating the application as a single rendering mode.

### Philosophy

1. **Server-first by default.** Every route starts as a React Server Component; client-side interactivity is opted into deliberately, not assumed (Section 12).
2. **The backend is the source of truth.** The frontend never re-derives business rules, status enums, or validation logic already defined by the Go backend and the canonical schema in `NIBLAN-DBA-SPEC-001` — it consumes and displays that state (Architecture Philosophy, `NIBLAN-SAD-001` Section 23; Master Prompt Section 3).
3. **Consistency over local optimization.** Component, folder, and naming conventions are followed even where a locally "better" pattern is tempting, matching Engineering Principle 3 of `NIBLAN-PROMPT-MASTER-001` Section 4.
4. **Explicit data-flow boundaries.** Server state (API data) and client state (UI-only state) are never conflated in the same store or hook (Section 24).
5. **Accessibility and internationalization are architectural concerns, not late additions** — RTL layout support is required from the outset because `shared.languages.is_rtl` (`NIBLAN-DBA-SPEC-001` Section 18.3) is a real, data-driven property of the platform's supported languages (Section 19).

---

## 8. Engineering & Architecture Principles

These principles extend the platform-wide Architectural Principles of `NIBLAN-SAD-001` Section 23 and the Engineering Principles of `NIBLAN-PROMPT-MASTER-001` Section 4, applied specifically to the frontend layer.

| Principle | Application to Frontend |
|---|---|
| Modular Monolith over premature microservices | The frontend is a single Next.js application; feature areas are isolated by folder/module boundary (Section 10), not by separate deployable frontends, unless a future ADR approves micro-frontend extraction. |
| Domain-Driven Design governs boundaries | Frontend feature folders mirror backend module boundaries (`auth`, `users`, `books`, `articles`, `podcasts`, `reading_rooms`, `ai`, `forest`/`knowledge score`/`achievements`/`leaderboards`, `tournaments`, `notifications`, `payments`, `search`, `admin`) as owned in `NIBLAN-DBA-SPEC-001` Sections 19–31. |
| REST is default; WebSocket is the exception | The frontend's data layer treats REST as the default transport (Section 20) and WebSocket as reserved for genuinely real-time surfaces: Reading Rooms presence/chat and live notifications (Section 30), consistent with `NIBLAN-SAD-001` Section 36. |
| The database is the system of record | The frontend never treats client-side cache (Section 25) as authoritative; a cache miss or stale-cache UI state always falls back to a server round trip. |
| Correctness over completeness | A feature ships with an explicit loading/error/empty state (Sections 27–28) before it ships with polish; an untested edge case is documented as an Open Question, not silently dropped. |
| Explicitness over implication | Every API call's auth requirement, every form's validation rule, and every WebSocket event's payload shape is documented at the point of use, not left to be inferred from backend behavior. |
| Traceability | Every UI component that displays domain data names the backend module and table(s) it reads, per Section 39 of `NIBLAN-PROMPT-MASTER-001` (see the module mapping in Section 10 below). |

---

## 9. Technology Stack

The following technologies are **approved** for the NIBLAN frontend, per the Document Request's Approved Technologies list and cross-referenced against `NIBLAN-SAD-001`'s Technology Decision Matrix (Section 16) and ADR catalog (Section 69):

| Layer | Technology | Approval Source |
|---|---|---|
| Framework | Next.js (App Router) | `NIBLAN-SAD-001` ADR-003, Section 19 |
| Language | TypeScript | `NIBLAN-SAD-001` ADR-003 ("Next.js with TypeScript and App Router") |
| UI Library | React | Implied by Next.js selection, `NIBLAN-SAD-001` Section 16 |
| Styling | Tailwind CSS | `NIBLAN-SAD-001` Section 80 (RTL logical-property usage) |
| API Communication | REST | `NIBLAN-SAD-001` Section 32 |
| Realtime | WebSocket | `NIBLAN-SAD-001` Section 36 |
| Authentication | JWT (RS256 access token + opaque refresh token) | `NIBLAN-SAD-001` Section 33 |

### Technology Governance Conflict — State Management & UI Component Libraries

`NIBLAN-SAD-001` Section 57 (Folder Structure) names a `store/` directory described as "State management configurations (Zustand)" and names `components/` as containing "Shadcn/UI components." Section 78 (Feature Flags) additionally references a "Zustand/Backend Flag Cache" in its flow diagram. **Neither Zustand nor Shadcn/UI appears in the ADR Summary Matrix** (`NIBLAN-SAD-001` Section 69, ADR-001 through ADR-009), and neither is on this document's Document Request's Approved Technologies list, which explicitly classifies state management libraries and UI component libraries as requiring a separate Technology Decision per the Master Prompt's Technology Decision Governance (Section 21A).

Per `NIBLAN-PROMPT-MASTER-001` Section 49 (Architecture Conflict Detection), this is classified as a **Major** Technology Conflict: it reflects an informal, non-ADR'd mention inside a Frozen document (`NIBLAN-SAD-001`, Architecture State: Frozen). Per Section 49.4, this conflict is surfaced rather than silently resolved in either direction:

- This document does **not** assert Zustand or Shadcn/UI as adopted technology.
- This document does **not** contradict `NIBLAN-SAD-001` by asserting a different library either.
- Every section below that would otherwise need to name a state management or UI component library instead states the capability/requirement and renders the specific library choice as `[PLACEHOLDER: state management library — ADR Required]` or `[PLACEHOLDER: UI component library — ADR Required]` respectively.
- **Recommended action:** create `NIBLAN-ADR-010: Frontend State Management Library` and `NIBLAN-ADR-011: Frontend UI Component Library`, each explicitly evaluating Zustand and Shadcn/UI (already in informal use per `NIBLAN-SAD-001`) against alternatives, and formally amend `NIBLAN-SAD-001` Section 69's ADR Summary Matrix once decided. This is logged as OQ-03 and OQ-04 in Section 46.

No other technology beyond the table above and this flagged exception is introduced anywhere in this document without an equivalent Placeholder/ADR-Required marker.

---

## 10. Project & Folder Structure

### Repository Position

The frontend application lives at `apps/frontend/` within the NIBLAN monorepo, per the Repository Directory Tree already ratified in `NIBLAN-SAD-001` Section 57. This document extends, rather than replaces, that tree with the internal `src/` layout a frontend engineer needs day to day.

```mermaid
flowchart TD
    Root["NIBLAN/ monorepo root"] --> Apps["apps/"]
    Apps --> FE["frontend/  this document's scope"]
    Apps --> BE["backend/  Go modular monolith"]
    Apps --> AI["ai-service/  Python FastAPI"]
    FE --> Src["src/"]
    FE --> Dockerfile["Dockerfile"]
    Src --> App["app/  App Router routes"]
    Src --> Components["components/  UI elements"]
    Src --> Hooks["hooks/  custom React hooks"]
    Src --> Services["services/  API query services"]
    Src --> Store["store/  state mgmt config"]
```

*Caption: the top two knowledge milestones (`apps/frontend/src/{app,components,hooks,services,store}`) reproduce `NIBLAN-SAD-001` Section 57's repository tree; this document does not rename or restructure that tree.*

### Internal `src/` Layout

`NIBLAN-SAD-001` Section 57 names `app/`, `components/`, `hooks/`, `services/`, and `store/` as top-level `src/` folders but does not specify their internal organization — that is genuinely Unknown at the System Architecture tier and is this document's responsibility to define (Master Prompt Section 39, Section 24). The following structure is **proposed** by this document, organized around the module boundaries already established in `NIBLAN-DBA-SPEC-001` Sections 19–31 and `NIBLAN-SAD-001` Section 26:

```text
apps/frontend/
  src/
    app/
      [locale]/                     # i18n routing segment (Section 19)
        (marketing)/                # Public, SEO-indexed routes (route group)
        (app)/                      # Authenticated app shell (route group)
          books/
          articles/
          podcasts/
          reading-rooms/
          ai/
          forest/                   # Knowledge Forest / Knowledge Score / Achievements / Leaderboards
          tournaments/
          settings/
        auth/                       # Login, register, password reset
        api/                        # Next.js Route Handlers (BFF-style proxy, Section 20)
        layout.tsx
        error.tsx
        not-found.tsx
        loading.tsx
    components/
      ui/                           # Design-system primitives (Section 15)
      books/                        # Feature-scoped components, one folder per backend module
      articles/
      podcasts/
      reading-rooms/
      ai/
      forest/
      tournaments/
      auth/
      layout/                       # Shell, nav, header, footer (Section 13)
    hooks/
      use-auth.ts
      use-session.ts
      <feature>/                    # Feature-scoped hooks
    services/
      api-client.ts                 # Shared REST client (Section 20)
      <module>-service.ts           # One file per backend module (Section 20)
      websocket-client.ts           # Shared WebSocket client (Section 30)
    store/
      [PLACEHOLDER: store composition — pending NIBLAN-ADR-010]
    lib/
      i18n/                         # Locale resolution, RTL helpers (Section 19)
      validation/                   # Shared validation schemas (Section 26)
      utils/
    types/
      <module>.ts                   # One file per backend module, mirrors DB spec data dictionaries
  public/
  Dockerfile
```

> **Assumption:** the `[locale]/` App Router segment and `(marketing)`/`(app)` route groups are this document's proposed implementation of the URL-path locale routing already decided in `NIBLAN-SAD-001` Section 80 (`/ar/books/123`, `/en/books/123`) — the route-group split itself (public vs. authenticated) is a conservative, standard Next.js App Router pattern, not a fact taken from any source document, and is flagged here per Section 22 of the Master Prompt.

### Folder-to-Module Mapping

Every feature folder under `components/`, `app/(app)/`, and `services/` corresponds to exactly one backend module's owned data, per the Module Documentation Rules (`NIBLAN-PROMPT-MASTER-001` Section 39, third bullet). The mapping is:

| Frontend Folder | Backend Module (Go Package) | Owned Tables (`NIBLAN-DBA-SPEC-001`) |
|---|---|---|
| `auth/` | `services/auth` | `auth.accounts`, `auth.sessions`, `auth.oauth_identities` |
| `books/` | `services/books` | `books.books`, `books.chapters`, `books.reading_progress`, `books.bookmarks`/`highlights`/`notes` |
| `articles/` | `services/articles` | `articles.articles`, `shared.comments` |
| `podcasts/` | `services/podcasts` | `podcasts.shows`, `podcasts.episodes`, `podcasts.play_progress` |
| `reading-rooms/` | `services/reading_rooms` | `reading_rooms.rooms`, `reading_rooms.members`, `reading_rooms.messages`, `reading_rooms.sessions` |
| `ai/` | `services/ai` | `ai.conversations`, `ai.messages`, `ai.generated_content` |
| `forest/` | `services/forest` | `forest.trees`/`nodes`, `knowledge_forest.ledger`, `achievements.*`, `leaderboards.*` |
| `tournaments/` | `services/tournaments` | `tournaments.tournaments`/`matches`/`participants`/`results` |
| `settings/` (notification + payment preferences) | `services/notifications`, `services/payments` | `notifications.preferences`, `payments.subscriptions` |

A feature component never reads or writes data owned by a module outside its own folder's mapping without going through that module's `services/<module>-service.ts` — cross-module UI composition (e.g., a Books page showing the reader's current Knowledge Score) calls both services independently rather than one feature module reaching into another's internal state.

---

## 11. App Router Architecture & Routing Strategy

### Routing Strategy

NIBLAN uses the Next.js App Router exclusively (no Pages Router routes), per `NIBLAN-SAD-001` ADR-003. Locale is the outermost route segment, matching the URL-path locale strategy already decided in `NIBLAN-SAD-001` Section 80 (`/ar/books/123`, `/en/books/123`). Below the locale segment, two route groups separate public, SEO-indexed content from the authenticated application shell, so each can use a different root layout and a different default rendering strategy (Section 12).

```mermaid
flowchart TD
    Root["/"] --> Locale["/[locale]"]
    Locale --> Marketing["(marketing) route group — public"]
    Locale --> AppShell["(app) route group — authenticated"]
    Locale --> AuthRoutes["/auth — login, register, reset"]
    Marketing --> Home["/  — landing"]
    Marketing --> BookCatalog["/books — public catalog"]
    Marketing --> ArticleCatalog["/articles — public catalog"]
    AppShell --> BooksApp["/books/[id] — reader"]
    AppShell --> RoomsApp["/reading-rooms/[id]"]
    AppShell --> AIApp["/ai"]
    AppShell --> ForestApp["/forest"]
    AppShell --> Settings["/settings"]
```

*Caption: route segments are illustrative of the folder structure in Section 10; exact final path segments for each feature area are confirmed against the future `NIBLAN-API-SPEC-001` resource names (Section 46, OQ-02) rather than invented here.*

### Routing Rules

- Route segment folders use `kebab-case`, matching the REST endpoint naming convention already ratified in `NIBLAN-SAD-001` Section 56 (`/api/v1/user-profiles` pattern) so that frontend route names and backend resource names stay visually aligned.
- Dynamic segments use bracket syntax scoped to the entity's ID (`/books/[bookId]`, `/reading-rooms/[roomId]`), matching the `uuid` primary key type used throughout `NIBLAN-DBA-SPEC-001` Section 9.
- Route groups (`(marketing)`, `(app)`) never appear in the resolved URL — they exist purely to apply different layouts and rendering defaults (Section 12, Section 13).
- Every authenticated route under `(app)` is protected by Next.js Middleware verifying the access token (Section 21) before the route's Server Component tree renders.

### Routing Flow

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant MW as Next.js Middleware
    participant RSC as Server Component
    participant API as Go Backend (api/v1)

    User->>MW: Navigate to /en/books/123
    MW->>MW: Resolve locale segment (en)
    MW->>MW: Check access token cookie (Section 21)
    alt Protected route, no valid token
        MW-->>User: Redirect to /en/auth/login
    else Public route, or valid token
        MW->>RSC: Continue to route render
        RSC->>API: GET /api/v1/books/123 (Section 20)
        API-->>RSC: book payload
        RSC-->>User: Rendered HTML
    end
```

---

## 12. Rendering Strategy

### Server vs. Client Components

Per the Frontend Documentation Rules (`NIBLAN-PROMPT-MASTER-001` Section 39, first bullet), every component explicitly states its rendering mode. The default is a **React Server Component (RSC)**; a component is only marked `"use client"` when it genuinely needs browser APIs, event handlers, or React state/effects.

| Rendering Mode | Used For | Examples |
|---|---|---|
| Server Component (default) | Data fetching, static/SEO content, layout shells | Book detail page shell, article body, catalog listings |
| Client Component (`"use client"`) | Interactivity, browser state, WebSocket connections | Reading Room chat panel, AI chat input, highlight/annotation toolbar, forms (Section 26) |
| Static Generation (SSG/ISR) | Public catalog pages with infrequent change | Book catalog landing pages, author profile pages |
| Server-Side Rendering (SSR, per-request) | Personalized or frequently-changing authenticated content | Reading progress dashboard, AI conversation list, leaderboards |

### Rendering Flow

```mermaid
flowchart TD
    Request["Incoming request"] --> Public{Public route?}
    Public -- Yes, low-change content --> ISR["Static Generation / ISR"]
    Public -- Yes, frequently-changing --> SSR1["SSR per request"]
    Public -- No, authenticated --> AuthCheck["Middleware auth check, Section 11"]
    AuthCheck --> SSR2["SSR per request, personalized data"]
    ISR --> Hydrate["Client hydration"]
    SSR1 --> Hydrate
    SSR2 --> Hydrate
    Hydrate --> ClientIsland["Client Components mount, Section 14"]
```

### Design Decisions

- Catalog and marketing pages (`(marketing)` route group) default to Static Generation with Incremental Static Regeneration, matching `NIBLAN-SAD-001` Section 19's stated SEO rationale for choosing Next.js.
- Authenticated pages (`(app)` route group) default to per-request SSR because their content (reading progress, AI conversations, Knowledge Score/leaderboard standing) is account-specific and must never be cached across users.
- A Server Component never imports a Client Component's hooks; data is passed down as serializable props, following React Server Component composition rules.

---

## 13. Layout Architecture

### Layout Hierarchy

```mermaid
flowchart TD
    RootLayout["app/layout.tsx — html, fonts, theme provider"] --> LocaleLayout["app/[locale]/layout.tsx — locale + RTL direction"]
    LocaleLayout --> MarketingLayout["(marketing)/layout.tsx — public header/footer"]
    LocaleLayout --> AppLayout["(app)/layout.tsx — authenticated shell, nav"]
    LocaleLayout --> AuthLayout["auth/layout.tsx — minimal centered shell"]
    AppLayout --> FeatureLayout["app/(app)/books/layout.tsx — feature-local nav, optional"]
    FeatureLayout --> Page["page.tsx"]
```

*Caption: layout segment names and nesting mirror the route tree in Section 11; every named layout file maps to a real App Router file convention (`layout.tsx`).*

### Layout Responsibilities

| Layout | Responsibility |
|---|---|
| Root layout | `<html>`/`<body>` shell, font loading, global theme provider (Section 16) |
| Locale layout | Sets `dir="rtl"`/`dir="ltr"` per `shared.languages.is_rtl` (`NIBLAN-DBA-SPEC-001` Section 18.3), loads locale-specific translations (Section 19) |
| Marketing layout | Public header/footer/nav, no auth dependency |
| App layout | Authenticated shell: primary navigation, account menu, notification bell (Section 30), renders only after Middleware auth check (Section 11) succeeds |
| Auth layout | Minimal centered shell for login/register/reset flows |

A feature-local layout is added only when a feature area has its own persistent sub-navigation (e.g., a Settings section with a sidebar); it is never used merely to share a single component, which belongs in `components/layout/` instead (Section 10).

---

## 14. Component Architecture & UI Composition

### Component Categories

| Category | Location | Rule |
|---|---|---|
| Design-system primitives | `components/ui/` | Unstyled-logic-plus-Tailwind primitives (button, input, dialog, etc.); see Section 15 for the open UI-library question |
| Layout components | `components/layout/` | Shell, nav, header, footer — used by layouts (Section 13), not by feature pages directly |
| Feature components | `components/<module>/` | Own a single backend module's UI surface (Section 10's mapping); may compose `ui/` primitives and `layout/` components |
| Page-level composition | `app/**/page.tsx` | Composes feature components; contains no business logic of its own |

### UI Composition Diagram

```mermaid
flowchart TD
    Page["page.tsx (Server Component)"] --> FeatureA["BookDetailHeader (Server)"]
    Page --> FeatureB["ReadingProgressBar (Server)"]
    Page --> FeatureC["AnnotationToolbar (Client)"]
    FeatureA --> UI1["ui/Badge"]
    FeatureB --> UI2["ui/ProgressBar"]
    FeatureC --> UI3["ui/Button"]
    FeatureC --> Hook1["hooks/books/use-highlight"]
    Hook1 --> Service1["services/books-service"]
```

*Caption: a representative composition for a book detail page; entity/component names match the folder structure of Section 10.*

### Composition Rules

- A feature component never directly imports another feature module's component (e.g., a `books/` component does not import from `forest/`); cross-module UI composition happens at the page level, which may compose components from multiple feature folders.
- Client Components are kept as small and as low in the tree as possible ("leaf" client islands) so that the majority of the page remains a Server Component, consistent with the rendering strategy in Section 12.
- Every component file is named in PascalCase matching its export, per the Frontend Components naming rule already ratified in `NIBLAN-SAD-001` Section 56 (`ReadingRoomCard.tsx`, not `readingroomcard.tsx`).

---

## 15. Design System Architecture, Design Tokens & Styling Standards

### Styling Approach

All styling uses Tailwind CSS utility classes, per the Document Request's Approved Technologies list and `NIBLAN-SAD-001` Section 80's confirmation that Tailwind is already in use for RTL-aware layout. No CSS-in-JS library, no separate component library's pre-built styling system, and no global hand-written CSS file beyond Tailwind's base layer is introduced without an ADR, per the Technology Governance Conflict noted in Section 9.

### Design Tokens

Design tokens (color palette, spacing scale, typography scale, border radii, shadow scale) are **Unknown** at the source-of-truth tier available to this document — no prior NIBLAN document defines a ratified visual design token set. Per the Unknown Information Policy (`NIBLAN-PROMPT-MASTER-001` Section 24), this document states the requirement rather than inventing specific token values:

- Tokens are defined as Tailwind CSS theme extensions in a single `tailwind.config.ts`, never duplicated as inline magic values across components.
- Tokens use semantic naming (`color-surface`, `color-on-surface`, `spacing-section`) over raw value naming (`gray-100`), so a future visual rebrand changes the token definition once rather than every call site.
- `[PLACEHOLDER: confirm the actual token values — color palette, type scale, spacing scale — pending visual design sign-off, not yet supplied to this document]`.

### Component Library Architecture

```mermaid
flowchart TD
    Tokens["Design Tokens (tailwind.config.ts)"] --> Primitives["ui/ primitives — Button, Input, Dialog, Badge"]
    Primitives --> Composed["Composed ui/ patterns — Card, FormField, EmptyState"]
    Composed --> Feature["Feature components, Section 14"]
```

*Caption: regardless of whether `ui/` primitives are hand-built or sourced from an approved component library (Section 9's open question), every primitive consumes tokens from `tailwind.config.ts` rather than hard-coded values.*

### Styling Standards

- Utility classes are applied directly in JSX; no `@apply` blocks are used to recreate component-level CSS classes, keeping all styling co-located with markup.
- Logical (flow-relative) Tailwind utilities (`ms-`, `me-`, `ps-`, `pe-`, `start-`, `end-`) are used instead of physical-direction utilities (`ml-`, `mr-`, `left-`, `right-`) everywhere layout direction matters, matching the RTL strategy already decided in `NIBLAN-SAD-001` Section 80.
- Responsive utility prefixes (`sm:`, `md:`, `lg:`, `xl:`) follow Tailwind's default breakpoint scale unless and until a custom breakpoint scale is ratified (Section 17).

---

## 16. Theme Management

### Theme Requirements

A light/dark theme switch is a common product requirement, but no prior NIBLAN document confirms whether NIBLAN ships a user-toggleable theme — this is genuinely Unknown (Master Prompt Section 24), not assumed. This document defines the *mechanism* a theme would use if approved, without asserting that dark mode is a current, implemented feature (Master Prompt Section 26).

```mermaid
flowchart TD
    Root["Root layout"] --> Provider["Theme Provider (Client Component)"]
    Provider --> CookiePref["Read theme cookie / prefers-color-scheme"]
    CookiePref --> Apply["Apply data-theme attribute on html element"]
    Apply --> Tailwind["Tailwind dark: variant resolves per data-theme"]
```

### Theme Flow

- Theme preference, if implemented, is resolved server-side from a cookie before first paint (to avoid a flash of incorrect theme), falling back to the `prefers-color-scheme` media query on first visit.
- Theme state is UI-only client state (Section 24) — it is never persisted through the backend API or any `auth.*`/`users.*` table unless a future product decision adds a `users.preferences` field for it (cross-reference `NIBLAN-DBA-SPEC-001` Section 20.4, which does not currently list a theme-preference column).
- `[PLACEHOLDER: confirm whether dark mode/theming is an approved V1 product requirement — not established in NIBLAN-SAD-001 or NIBLAN-DBA-SPEC-001]`.

---

## 17. Responsive Design

### Breakpoint Strategy

NIBLAN's frontend is mobile-first, consistent with `NIBLAN-SAD-001` Section 19's stated goal of fast mobile load times over slower cellular networks. Tailwind's default breakpoint scale (`sm`, `md`, `lg`, `xl`, `2xl`) is used as the baseline; a custom scale is a Placeholder pending design confirmation, not asserted here.

### Responsive Rendering Flow

```mermaid
---
id: c742c65b-e871-454d-a607-87baaef14bbb
---
flowchart TD
    Request["Page request"] --> BaseStyles["Base (mobile) Tailwind classes apply by default"]
    BaseStyles --> Viewport{Viewport width}
    Viewport -- "< 768px" --> Mobile["Single-column layout, bottom-nav pattern"]
    Viewport -- "768–1024px" --> Tablet["Two-column where applicable"]
    Viewport -- "> 1024px" --> Desktop["Full multi-column layout, persistent side nav"]
```

### Design Decisions

- Every feature component is authored mobile-first: base (unprefixed) Tailwind classes define the smallest-viewport layout, with `md:`/`lg:` overrides layering on larger-viewport behavior.
- Real-time surfaces (Reading Rooms, Section 30) degrade their layout (e.g., collapsing a side chat panel into a bottom sheet) rather than disabling functionality on small viewports.
- Touch target sizing and tap-area spacing follow WCAG 2.1 AA guidance (Section 18) on all interactive components, regardless of viewport.

---

## 18. Accessibility

### Requirements

Per the Frontend Documentation Rules (`NIBLAN-PROMPT-MASTER-001` Section 39, fourth bullet), accessibility is addressed only to the extent an actual project decision is known. No prior NIBLAN document states a specific WCAG conformance target. This document recommends, as the conservative industry-standard baseline for a consumer platform of NIBLAN's scale, **WCAG 2.1 Level AA**, and flags this as an Assumption rather than an already-ratified target.

> **Assumption:** NIBLAN targets WCAG 2.1 Level AA conformance. This is the conservative, widely-adopted baseline for consumer web platforms and is not contradicted by any source document, but it has not been explicitly ratified by a stakeholder or ADR.

### Baseline Requirements

- All interactive elements are keyboard-operable and expose a visible focus state; this applies equally to Client Component interactivity (Reading Room chat, AI chat input) and to any future approved UI component library (Section 9).
- All non-decorative images use descriptive `alt` text; book covers and author photos sourced from `shared.files` (`NIBLAN-DBA-SPEC-001` Section 18.2) use the entity's title/name as the default `alt` text when no editorial alt text is supplied.
- Semantic HTML elements and ARIA landmarks are used for layout regions (`<nav>`, `<main>`, `<aside>`) rather than generic `<div>` soup, particularly in the App layout shell (Section 13).
- Color is never the sole means of conveying status (e.g., a `payments_subscription_status` of `past_due` is shown with both color and an icon/text label, not color alone).
- Live regions (`aria-live`) are used for WebSocket-delivered content that updates without a page navigation (Reading Room chat messages, real-time notifications, Section 30) so screen reader users are notified of new content.

---

## 19. Internationalization & Localization

### Data-Layer Foundation

The presentation-layer i18n mechanism builds directly on facts already established in `NIBLAN-DBA-SPEC-001` and `NIBLAN-SAD-001`:

- `shared.languages` (`NIBLAN-DBA-SPEC-001` Section 18.3) is the canonical list of supported languages, including an `is_rtl` boolean — the frontend's supported-locale list and RTL handling are driven from this table's contents (via the backend), not hard-coded in the frontend independent of it.
- Structural/UI-adjacent strings (category names, achievement names, enum display labels) are translated via the polymorphic `shared.translations` table (`NIBLAN-DBA-SPEC-001` Section 13.2); the frontend never ships its own separate translation source for content that already has a translation row.
- Long-form content (book chapters, article bodies) is **not** auto-translated — each language edition is a distinct database row linked by `translation_group_id` (`NIBLAN-DBA-SPEC-001` Section 13.3); the frontend's language switcher for a book/article navigates to the sibling-language row's URL rather than attempting client-side translation.
- `NIBLAN-SAD-001` Section 80 already establishes URL path-based locale routing (`/ar/books/123`) and Tailwind logical-property RTL handling — this document's routing strategy (Section 11) and styling standards (Section 15) implement those decisions directly.

### UI String Translation

The mechanism for translating the frontend's *own* UI chrome (button labels, navigation, form labels, error messages — as opposed to user-facing content data) is distinct from the `shared.translations` data-layer mechanism above and is genuinely Unknown at the source-of-truth tier:

`[PLACEHOLDER: confirm UI-chrome translation mechanism — a Next.js i18n routing library or framework-native solution is required and has not been named in any approved document; this requires NIBLAN-ADR-012]`.

### Localization Flow

```mermaid
---
id: f6a93e4e-e078-4ee1-bec3-1a51f9969035
---
sequenceDiagram
    autonumber
    actor User
    participant MW as Middleware
    participant RSC as Server Component
    participant API as Go Backend

    User->>MW: Request /ar/books/123
    MW->>MW: Parse locale segment (ar)
    MW->>RSC: Render with locale=ar
    RSC->>API: GET /api/v1/books/123?lang=ar (Assumption: query param)
    API-->>RSC: Book row (language_id=ar) or translation_group sibling
    RSC->>RSC: Resolve shared.languages.is_rtl for "ar"
    RSC-->>User: HTML with dir="rtl", localized content
```

> **Assumption:** the exact mechanism by which the frontend requests a specific language variant of a book/article (illustrated above as a `?lang=ar` query parameter) is a conservative, REST-conventional placeholder — the real parameter name and shape belong to the not-yet-written `NIBLAN-API-SPEC-001` (Section 46, OQ-02).

### Timezone & Locale Formatting

Per `NIBLAN-DBA-SPEC-001` Section 14, all timestamps are stored and transmitted in UTC; "display formatting is entirely a frontend/API-response concern." The frontend therefore owns: converting UTC timestamps to the user's local time using the IANA timezone stored at `users.profiles.timezone`, and formatting numbers/currency/dates per the resolved locale using the browser's `Intl` APIs (no additional library required beyond what ships with the JavaScript runtime).

---

## 20. API Layer

### Communication Contract

The frontend communicates with the Go backend over REST, per `NIBLAN-SAD-001` Section 32. All requests target the versioned API prefix `/api/v1/` using kebab-case plural resource nouns and hierarchical sub-resource paths, exactly as ratified in `NIBLAN-SAD-001` Section 32 (`GET /api/v1/books/{id}/chapters`, `POST /api/v1/books/{id}/highlights`). The response envelope — `{ "status": "success", "data": {...}, "meta": {...} }` on success and `{ "status": "error", "error": { "code", "message", "details" } }` on failure — is consumed exactly as documented in `NIBLAN-SAD-001` Sections 32 and 48; the frontend's API client does not invent a different envelope shape.

### API Client Architecture

```mermaid
flowchart TD
    Component["Server or Client Component"] --> Service["services/<module>-service.ts"]
    Service --> Client["services/api-client.ts (shared)"]
    Client --> Auth["Attach Authorization header, Section 21"]
    Auth --> Fetch["fetch() to /api/v1/..."]
    Fetch --> Envelope{Response envelope}
    Envelope -- status: success --> Unwrap["Return data.* typed payload"]
    Envelope -- status: error --> ErrorHandler["Map error.code to UI handling, Section 27"]
```

### API Communication Flow

```mermaid
sequenceDiagram
    autonumber
    participant Comp as Frontend Component
    participant Svc as Module Service
    participant Client as Shared API Client
    participant API as Go Backend /api/v1

    Comp->>Svc: getBook(bookId)
    Svc->>Client: GET /api/v1/books/{bookId}
    Client->>Client: Attach Authorization: Bearer <access_token>
    Client->>API: HTTP GET
    API-->>Client: 200 OK, success envelope
    Client-->>Svc: typed Book payload
    Svc-->>Comp: Book
```

### Module-to-Service Mapping

Each `services/<module>-service.ts` file wraps exactly one backend module, matching the Go Package mapping already established in `NIBLAN-DBA-SPEC-001` Appendix E (Section 75.5):

| Service File | Backend Go Module | Notes |
|---|---|---|
| `auth-service.ts` | `services/auth` | Login, register, refresh, logout (Section 21) |
| `users-service.ts` | `services/users` | Profile, preferences, social graph |
| `books-service.ts` | `services/books` | Catalog, chapters, reading progress, annotations |
| `articles-service.ts` | `services/articles` | Articles, comments |
| `podcasts-service.ts` | `services/podcasts` | Shows, episodes, play progress |
| `reading-rooms-service.ts` | `services/reading_rooms` | Room metadata, membership (chat/presence via WebSocket, Section 30) |
| `ai-service.ts` | `services/ai` | Conversations, messages, generated content |
| `forest-service.ts` | `services/forest` | Trees/nodes, Knowledge Score, achievements, leaderboards |
| `tournaments-service.ts` | `services/tournaments` | Tournaments, matches, participants, results |
| `notifications-service.ts` | `services/notifications` | Preferences, in-app notification list |
| `payments-service.ts` | `services/payments` | Subscription, plan, invoice display |

### Endpoint Path Status

`NIBLAN-SAD-001` Section 32 establishes the URL *convention* but does not enumerate the concrete endpoint catalog for every module above (e.g., the exact path for fetching a reading room's member list). Per the Anti-Hallucination Protocol (`NIBLAN-PROMPT-MASTER-001` Section 21), this document does not invent those specific paths. Each `services/<module>-service.ts` file's exact endpoint set is `[PLACEHOLDER: confirm concrete endpoint catalog per module — pending NIBLAN-API-SPEC-001, Tier 7]`, logged as OQ-02 in Section 46.

### Rate Limiting & Versioning Awareness

The API client respects the rate-limit and versioning conventions already ratified in `NIBLAN-SAD-001`:

- A `429 Too Many Requests` response (Sections 76's limits, e.g. 10 requests/minute on `/auth/*`, 30 on `/ai/*`) is surfaced to the UI as a distinct, user-readable "please slow down" state (Section 27), not a generic error.
- The client never hard-codes a path outside `/api/v1/`; a future `/api/v2/` migration (`NIBLAN-SAD-001` Section 77) is handled by changing the shared API client's base path in one place, not per call site.
- A response carrying a `Sunset` header (Section 77's deprecation policy) is logged via the observability hook (Section 37) so deprecated-endpoint usage is visible before the 12-month sunset window closes.

---

## 21. Authentication Integration

### Token Architecture (as defined by the backend)

Per `NIBLAN-SAD-001` Section 33, NIBLAN issues a short-lived JWT **Access Token** (15-minute lifetime, RS256-signed, containing User ID/Email/Role/Permission-scope claims) and a long-lived opaque **Refresh Token** (30-day lifetime, stored server-side in Redis for instant revocation). The frontend treats both as opaque values it stores and forwards — it never re-implements token verification or signature checking client-side; that is exclusively a backend concern.

### Token Storage

`NIBLAN-SAD-001` Section 33's Authentication Flow Diagram shows the access token returned "+ JWT Access Token (Cookie)," indicating cookie-based delivery for the access token. The refresh token's client-side storage mechanism is not explicitly stated in that diagram beyond being issued alongside it.

> **Assumption:** the access token is stored in an `HttpOnly`, `Secure`, `SameSite=Strict` cookie (consistent with `NIBLAN-SAD-001`'s "JWT Access Token (Cookie)" notation and standard XSS-mitigation practice for token storage), and the refresh token is stored the same way rather than in `localStorage`, to avoid exposing either token to client-side JavaScript. This is the most conservative reading consistent with the source diagram and is not contradicted by it, but the refresh token's exact storage mechanism is not explicitly stated in `NIBLAN-SAD-001` and is logged as OQ-05 in Section 46.

### Authentication Flow

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant FE as Frontend (auth-service.ts)
    participant API as Go Auth Module
    participant Redis as Redis Session DB

    User->>FE: Submit login form (Section 26)
    FE->>API: POST /api/v1/auth/login {email, password}
    API->>API: Verify Argon2id hash
    API->>Redis: Store Refresh Token ID (refresh:{user_id})
    API-->>FE: 200 OK + Access Token (HttpOnly cookie) + Refresh Token
    FE->>FE: Update auth state (Section 24), redirect to (app) shell
```

*Caption: entity and step names match `NIBLAN-SAD-001` Section 33's Authentication Flow Diagram exactly; this diagram adds only the frontend-side steps that diagram does not cover.*

### Token Refresh Flow

`NIBLAN-SAD-001` Section 88 names "Refresh Token" as item 3 of its Detailed Sequence Diagrams catalog but the diagram's internal content is not reproduced in the source document excerpt available to this generation. The mechanism below is therefore an Assumption built conservatively on the Token Architecture facts that **are** established (15-minute access token lifetime, Redis-backed refresh token, instant revocation capability):

```mermaid
sequenceDiagram
    autonumber
    participant FE as Frontend (api-client.ts)
    participant API as Go Auth Module
    participant Redis as Redis Session DB

    FE->>API: Request with expired Access Token
    API-->>FE: 401 Unauthorized
    FE->>API: POST /api/v1/auth/refresh (Refresh Token)
    API->>Redis: Validate refresh:{user_id} entry
    alt Refresh Token valid
        API-->>FE: New Access Token (cookie)
        FE->>FE: Retry original request
    else Refresh Token invalid/revoked
        API-->>FE: 401 Unauthorized
        FE->>FE: Clear auth state, redirect to /auth/login
    end
```

> **Assumption:** the refresh endpoint path (`/api/v1/auth/refresh`) follows the established REST convention (Section 20) but is not itself confirmed by a source document; treated as a Placeholder pending `NIBLAN-API-SPEC-001`.

### Frontend Responsibilities

- The shared API client (Section 20) transparently performs the refresh-and-retry flow above on any `401` response, so individual feature services never implement their own refresh logic.
- Logout calls the backend logout endpoint to evict the `session:{user_id}:{device_uuid}` Redis entry (`NIBLAN-SAD-001` Section 35) and clears local auth state — it is never a purely client-side cookie-clear operation, because the refresh token must be server-side revoked.
- OAuth-based login (`auth.oauth_identities`, `NIBLAN-DBA-SPEC-001` Section 19.2; providers `google`/`apple`/`facebook`/`x` per the `auth_oauth_provider` enum, Appendix C) follows the same token-issuance contract once the OAuth callback completes; the OAuth redirect/callback handshake itself is `[PLACEHOLDER: confirm OAuth redirect URI and callback route — pending NIBLAN-ADR or NIBLAN-API-SPEC-001]`.

---

## 22. Authorization

### RBAC Model (as defined by the backend)

Per `NIBLAN-SAD-001` Section 34, authorization is enforced server-side via RBAC middleware reading JWT claims. The roles and their scopes — `SuperAdmin` (`*`), `Admin` (`read:all`, `write:all`, `moderate:chat`, `view:reports`), `Creator` (`read:content`, `write:own_content`, `view:analytics`), `Reader` (`read:content`, `write:highlights`, `join:rooms`) — are the canonical, only roles the frontend recognizes; the frontend never invents an additional role or permission scope not in this table.

### Authorization Flow

```mermaid
flowchart TD
    Render["Component render"] --> ReadClaims["Read role/permissions from session, Section 23"]
    ReadClaims --> Check{Permission required?}
    Check -- No --> ShowAll["Render normally"]
    Check -- Yes --> HasPerm{User has required scope?}
    HasPerm -- Yes --> ShowAll
    HasPerm -- No --> Hide["Hide/disable affected UI element"]
    ShowAll --> APICall["API call (Section 20)"]
    APICall --> ServerCheck["Backend RBAC middleware re-validates, NIBLAN-SAD-001 Section 34"]
```

### Frontend Authorization Rules

- The frontend's role/permission checks are a **UX convenience only** (hiding a "Delete" button a `Reader` cannot use) — they are never the sole enforcement mechanism, because the backend's RBAC middleware is the actual authority (`NIBLAN-SAD-001` Section 34's Go Middleware Authorization Example). A hidden-but-reachable client route still receives a `403 Forbidden` from the backend if attempted.
- Role/permission data is read from the decoded (but not re-verified — verification is backend-only) access token claims surfaced through the session layer (Section 23), never re-fetched via a separate "get my permissions" call unless the backend explicitly exposes one.
- A `403 Forbidden` API response (Section 27) renders a distinct "you don't have permission" state, separate from a `401 Unauthorized` (which triggers the refresh flow, Section 21, or a login redirect).

---

## 23. Session Management

### Session Lifecycle (as defined by the backend)

Per `NIBLAN-SAD-001` Section 35, NIBLAN maintains an active-session index in Redis (`session:{user_id}:{device_uuid}`) alongside the stateless JWT, supporting concurrent-login limits, device tracking, and instant revocation. The frontend's session layer reflects this server-side reality rather than re-implementing session state independently.

### Session Lifecycle Diagram

```mermaid
stateDiagram-v2
    [*] --> Anonymous
    Anonymous --> Authenticating : submit login (Section 21)
    Authenticating --> Authenticated : 200 OK, token issued
    Authenticating --> Anonymous : 401, invalid credentials
    Authenticated --> Refreshing : access token expired
    Refreshing --> Authenticated : refresh succeeds
    Refreshing --> Anonymous : refresh fails/revoked
    Authenticated --> Anonymous : logout, or admin-triggered revocation (NIBLAN-SAD-001 Section 35)
    Anonymous --> [*]
```

### Frontend Session Responsibilities

- A `use-session` hook (Section 10) exposes the current authentication state (`anonymous` / `authenticated` / `refreshing`) and the decoded user claims (Section 22) to both Server Components (via a server-side session read) and Client Components (via a context provider populated from the server-rendered initial state).
- Device identity (`device_uuid` in the session key) is generated once per browser/device and persisted in a non-sensitive, non-HttpOnly cookie (it is not a credential itself) so that "active devices" UI (if implemented) and concurrent-session limits function correctly; the device list/management UI itself is `[PLACEHOLDER: confirm whether an active-devices management screen is an approved V1 feature]`.
- An administrator-triggered suspension (which purges all `session:{user_id}:*` Redis keys per `NIBLAN-SAD-001` Section 35) is surfaced to an affected, currently-connected client via the WebSocket notification channel (Section 30) so the session ends immediately in the UI rather than only on the next API call's `401`.

---

## 24. State Management Requirements

### Server State vs. Client State

Per the Frontend Documentation Rules (`NIBLAN-PROMPT-MASTER-001` Section 39, second bullet), this document distinguishes server state from client state explicitly rather than assuming one library handles both:

| State Type | Definition | Examples |
|---|---|---|
| Server state | Data owned by the backend/database, fetched over the API, subject to caching/revalidation (Section 25) | Book content, reading progress, Knowledge Score totals, subscription status |
| Client (UI) state | State that exists only in the browser session and has no backend persistence | Open/closed state of a modal, current form draft (pre-submission), active tab, theme preference (Section 16) before/unless persisted |

### State Flow (Requirements Only)

```mermaid
flowchart TD
    APIData["API response, Section 20"] --> ServerStateLayer["Server state layer, Section 25"]
    ServerStateLayer --> Component["Component render"]
    UserInteraction["User interaction"] --> ClientStateLayer["Client (UI) state layer"]
    ClientStateLayer --> Component
    Component --> Mutation{Mutating action?}
    Mutation -- Yes --> APICall["API mutation call"]
    APICall --> Revalidate["Revalidate server state, Section 25"]
    Revalidate --> ServerStateLayer
```

### Requirements (Library-Agnostic)

- Server state is never duplicated into a separate, manually-synchronized client state store — it is read through a single server-state layer (Section 25) that owns caching and revalidation, avoiding the two-sources-of-truth bugs that arise from copying API data into ad hoc local state.
- Client (UI) state is scoped as locally as possible (component-local `useState` first); state is lifted to a shared client-state mechanism only when genuinely needed across distant components (e.g., a global "active Reading Room" indicator shown in the persistent nav).
- Per the Technology Governance Conflict in Section 9, the specific client-state library (informally referenced as Zustand in `NIBLAN-SAD-001` Section 57/78) is `[PLACEHOLDER: state management library — ADR Required, NIBLAN-ADR-010]`. This document's requirements above apply regardless of which library is ultimately ratified.

---

## 25. Data Fetching & Client Cache Requirements

### Data Fetching Lifecycle

```mermaid
sequenceDiagram
    autonumber
    participant Comp as Component
    participant Cache as Server-State Cache Layer
    participant API as Go Backend

    Comp->>Cache: Request resource (e.g., book 123)
    alt Cache fresh
        Cache-->>Comp: Cached data, no network call
    else Cache stale or missing
        Cache->>API: GET /api/v1/books/123
        API-->>Cache: Response envelope, Section 20
        Cache->>Cache: Store + mark fresh, set revalidation window
        Cache-->>Comp: Data
    end
```

### Requirements

- Server-fetched data carries a revalidation policy appropriate to its volatility: catalog metadata (book title, author) is long-lived/ISR-cached (Section 12); reading progress, Knowledge Score totals, and notification counts are revalidated on every relevant mutation and on window-focus, never long-cached, because they are personalized and frequently changing.
- A mutating request (`POST`/`PATCH`/`DELETE`) triggers revalidation of every server-state entry it could plausibly affect (e.g., saving a highlight revalidates that book's annotation list) rather than relying on a fixed time-based expiry alone.
- The specific data-fetching/caching library is not named in any approved source document. Next.js's built-in `fetch` caching primitives are available without requiring an additional library per the Approved Technologies list; a richer client-state-aware fetching library (e.g., a query-caching library) is `[PLACEHOLDER: confirm data-fetching library beyond Next.js built-ins — ADR Required if one is adopted]`, logged as OQ-06.
- Cache entries are scoped per-account where the data is personalized — the cache layer never serves one authenticated user's cached server state to another user's session.

---

## 26. Forms Architecture & Validation Requirements

### Forms Architecture

Forms (login/register, highlight/note creation, Reading Room creation, profile settings) are Client Components, since they require interactive input handling and client-side validation feedback before submission (Section 12).

```mermaid
flowchart TD
    FormMount["Form Client Component mounts"] --> UserInput["User input"]
    UserInput --> ClientValidate["Client-side validation"]
    ClientValidate -- Invalid --> InlineError["Inline field error, Section 27"]
    ClientValidate -- Valid --> Submit["Submit to services/<module>-service.ts"]
    Submit --> API["API mutation call, Section 20"]
    API -- 200 --> Success["Success state, optimistic or confirmed, Section 29"]
    API -- 422 validation error --> ServerError["Map error.details to fields, Section 27"]
```

### Validation Requirements

- Client-side validation mirrors, but never replaces, server-side validation — the backend's `ERR_VALIDATION` error code and `details` object (`NIBLAN-SAD-001` Section 48's Error Envelope Schema) is the authoritative source of truth for what is actually invalid; client-side checks exist only to give faster feedback before a round trip.
- Validation rules for a given field (e.g., maximum highlight text length, allowed file types for `shared.files` uploads, Section 31) are derived from the corresponding column's type/constraint facts in `NIBLAN-DBA-SPEC-001` where such a constraint exists (e.g., a `varchar(n)` column implies a max-length rule); a rule not traceable to a documented constraint is not invented.
- The specific form/validation library is not named in any approved source document and is governed by the same Technology Governance Conflict as Section 9/24: `[PLACEHOLDER: form/validation library — ADR Required]`, logged as OQ-07.
- Every mutating form is idempotency-aware where the underlying endpoint requires it (e.g., subscription purchase, mirroring the idempotency precedent at `payments.transactions` in `NIBLAN-DBA-SPEC-001` Section 29.4) — a double-submit (e.g., a double-tapped "Subscribe" button) is guarded client-side (disable-on-submit) in addition to whatever idempotency key the backend contract requires.

---

## 27. Error Handling

### Error Envelope Consumption

Every API error is consumed in the exact shape ratified in `NIBLAN-SAD-001` Section 48: `{ "status": "error", "error": { "code", "message", "details" } }`. The frontend never displays the raw `message` field directly as user-facing copy for all error codes indiscriminately — known codes map to localized, NIBLAN-toned copy; unrecognized codes fall back to a generic "something went wrong" state plus the raw `message` for support/debugging visibility.

### Error Handling Flow

```mermaid
flowchart TD
    APIResponse["API response"] --> StatusCheck{status field}
    StatusCheck -- success --> Render["Render data"]
    StatusCheck -- error --> CodeCheck{error.code}
    CodeCheck -- ERR_UNAUTHORIZED --> Refresh["Trigger refresh flow, Section 21"]
    CodeCheck -- ERR_VALIDATION --> FieldMap["Map error.details to form fields, Section 26"]
    CodeCheck -- ERR_NOT_FOUND --> NotFoundUI["Render not-found state"]
    CodeCheck -- 429 rate limit --> RateLimitUI["Render rate-limit state, Section 20"]
    CodeCheck -- Unrecognized --> Generic["Generic error state + report to monitoring, Section 37"]
```

### Requirements

- Network-level failures (no response at all — offline, DNS, timeout) are distinguished from API-level error envelopes; the former renders a connectivity-specific state ("you appear to be offline"), the latter renders the code-specific states above.
- Server Component data-fetching errors use Next.js's `error.tsx` boundary convention at the appropriate route segment (Section 11), scoped as narrowly as possible so one feature's error does not blank the entire authenticated shell.
- Every error state is logged through the observability hook (Section 37) with the `error.code`, the originating endpoint, and the `meta.request_id` from the envelope (`NIBLAN-SAD-001` Section 32), enabling correlation with backend logs.

---

## 28. Loading States, Empty States & Skeleton Screens

### Loading Lifecycle

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Loading : request initiated, Section 25
    Loading --> Success : data received
    Loading --> Error : error envelope, Section 27
    Success --> Empty : data received but collection is empty
    Success --> Populated : data received, non-empty
    Error --> Idle : retry
    Empty --> [*]
    Populated --> [*]
```

### Requirements

- Every route segment that fetches data defines a co-located `loading.tsx` (Next.js App Router convention, Section 11) rendering a skeleton matching the eventual content's layout shape, not a generic spinner, for catalog/list/detail pages.
- A genuinely empty collection (e.g., a new account's reading list, an `knowledge_forest.ledger` history with zero rows) renders a dedicated empty state with a clear next action (e.g., "Browse the catalog"), distinct from both the loading and error states above.
- Skeleton screens are used for initial page load; subsequent in-place refetches (e.g., revalidating a notification count) use a lighter-weight inline loading indicator rather than re-displaying a full skeleton, to avoid layout-shifting flicker on every revalidation.

---

## 29. Optimistic UI Guidelines

### When Optimistic Updates Apply

Optimistic UI is used only for low-risk, high-frequency, easily-reversible interactions where the backend's eventual response is overwhelmingly likely to match the optimistic assumption:

| Interaction | Optimistic? | Rationale |
|---|---|---|
| Highlight/bookmark a passage | Yes | Low risk, instantly reversible, high frequency |
| Like an article/book | Yes | Low risk, instantly reversible |
| Join a Reading Room | No | Capacity/permission checks happen server-side first (Section 22) |
| Subscription purchase | No | Financial transaction; must wait for confirmed `payments.transactions` state |
| Send a Reading Room chat message | Yes, with pending indicator | Reverted to a visible "failed to send, retry" state if the WebSocket/API call fails |

### Optimistic UI Flow

```mermaid
flowchart TD
    UserAction["User action (e.g., add highlight)"] --> OptimisticRender["Render optimistic state immediately"]
    OptimisticRender --> APICall["Fire API mutation, Section 20"]
    APICall -- Success --> Confirm["Reconcile with server response, Section 25 revalidation"]
    APICall -- Failure --> Rollback["Roll back optimistic state"]
    Rollback --> ErrorToast["Show inline error, Section 27"]
```

### Requirements

- An optimistic update is always reconciled against the actual server response once it arrives (never left as a permanently-assumed local truth), so a concurrent edit from another device is not silently overwritten.
- Financial (`payments.*`) and capacity-gated (`reading_rooms.members`, `tournaments.participants`) mutations are never optimistic, per the table above, because an incorrect optimistic assumption there has real-world consequences beyond a UI flicker.

---

## 30. WebSocket Integration

### Scope

Per the Architecture Philosophy (`NIBLAN-SAD-001` Section 23, Master Prompt Section 3), WebSocket is the exception, not the default, reserved for genuinely real-time features. The two confirmed real-time surfaces are Reading Rooms (live chat/presence, `reading_rooms.messages`/`members`) and live notifications, matching `NIBLAN-SAD-001` Section 36 and Section 44.

### WebSocket Flow

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant FE as Frontend (websocket-client.ts)
    participant Pod as Go Backend Pod
    participant PubSub as Redis Pub/Sub

    User->>FE: Enter Reading Room
    FE->>Pod: Open WebSocket connection (auth token, Section 21)
    Pod->>PubSub: Subscribe room:{room_id} topic
    loop Heartbeat every 30s
        FE->>Pod: Ping
        Pod-->>FE: Pong
    end
    Note over Pod: Another user sends a message
    PubSub-->>Pod: Relay event
    Pod-->>FE: WebSocket frame (chat message)
    FE->>FE: Append to message list, aria-live announce (Section 18)
```

*Caption: connection, heartbeat, and relay steps match `NIBLAN-SAD-001` Section 36's WebSocket Architecture diagram and Design Decisions (30-second client ping, 10-second reply window) exactly.*

### Frontend Requirements

- A WebSocket connection is opened only when a Client Component for a real-time surface mounts (e.g., entering a Reading Room) and is explicitly closed on unmount — connections are never held open globally across the whole authenticated session, to respect the backend's 50,000-connection-per-node cap (`NIBLAN-SAD-001` Section 36).
- The client implements the same 30-second heartbeat contract as the backend (`NIBLAN-SAD-001` Section 36's Design Decisions) and treats a missed heartbeat as a connection-lost state, triggering an automatic reconnect with backoff.
- On reconnect after a transient drop, the client re-fetches the room's current state via REST (Section 20) before resuming WebSocket frame consumption, to avoid silently missing messages sent during the gap.
- Incoming WebSocket payload shapes are not invented; the exact frame schema for chat messages, presence updates, and live notifications is `[PLACEHOLDER: confirm WebSocket frame payload shapes — pending NIBLAN-API-SPEC-001 or a dedicated WebSocket protocol spec]`, logged as OQ-08.

---

## 31. File Upload Architecture

### Upload Flow (as defined by the backend)

Per `NIBLAN-SAD-001` Section 40, file uploads use a presigned-URL pattern: the client requests an upload signature, uploads the binary directly to object storage (bypassing backend bandwidth), and the storage layer fires a completion webhook that queues backend processing. This maps directly onto `shared.files`' `status` enum (`pending`, `ready`, `quarantined`, `failed`; `NIBLAN-DBA-SPEC-001` Section 18.2), which the frontend polls or subscribes to for upload-state UI.

### File Upload Flow

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant FE as Frontend
    participant API as Go Backend
    participant S3 as Object Storage

    User->>FE: Select file (e.g., book cover)
    FE->>API: GET /api/v1/storage/upload-url?file=cover.webp
    API-->>FE: Presigned S3 URL + shared.files row (status: pending)
    FE->>S3: PUT binary directly to presigned URL
    S3-->>FE: 200 OK (upload complete)
    S3->>API: Upload-complete webhook
    API->>API: Queue background virus scan / parse job
    FE->>API: Poll or subscribe for shared.files.status
    API-->>FE: status: ready (or quarantined/failed)
```

*Caption: step sequence and endpoint pattern match `NIBLAN-SAD-001` Section 40's File Upload Pipeline exactly; the `shared.files` status enum is taken verbatim from `NIBLAN-DBA-SPEC-001` Section 18.2.*

### Frontend Requirements

- Upload UI shows distinct states for `pending` (uploading/processing), `ready` (success), `quarantined` (flagged by virus scan — rejected, never displayed or made downloadable), and `failed` (retry affordance shown), matching the `shared_file_status` enum verbatim (Section 28).
- A missing or `quarantined` cover/avatar file renders the documented placeholder-image fallback rather than blocking the parent entity's page (`NIBLAN-DBA-SPEC-001` Section 18.2: "a missing cover shows a placeholder, never blocks the parent row").
- Allowed file types and maximum size per upload context (book file, cover image, avatar) are validated client-side as a fast-feedback layer (Section 26) but are not invented here; concrete limits are `[PLACEHOLDER: confirm per-context file size/type limits — not specified in NIBLAN-SAD-001 or NIBLAN-DBA-SPEC-001]`, logged as OQ-09.

---

## 32. Image Optimization

### Requirements

- All raster images (book covers, author photos, avatars) are rendered through Next.js's built-in image optimization component, which is part of the already-approved Next.js framework and requires no additional library.
- Source images are served from the object-storage-backed `shared.files` records (Section 31); the frontend configures Next.js's remote-image allowlist to the NIBLAN object storage domain(s) only — `[PLACEHOLDER: confirm the production object storage domain — NIBLAN-SAD-001 Section 2 marks the specific S3-compatible provider as an Assumption pending an infrastructure ADR]`.
- Responsive image sizing uses Next.js's `sizes`/`srcset` generation rather than manually authored breakpoint-specific `<img>` tags, aligning with the mobile-first responsive strategy (Section 17).
- Lazy loading is enabled by default for below-the-fold images (catalog grids, article feed thumbnails) and disabled (eager-loaded) for the single largest above-the-fold image on a page, to protect Largest Contentful Paint, consistent with the Performance Targets cross-referenced in Section 34.

---

## 33. Metadata Strategy & SEO Strategy

### Requirements

- Public, catalog-facing routes (the `(marketing)` route group, Section 11) use Next.js's Metadata API to generate per-page `<title>`, `<meta description>`, Open Graph, and canonical-URL tags server-side, directly satisfying the SEO rationale that justified selecting Next.js in `NIBLAN-SAD-001` Section 19.
- Canonical URLs account for the locale routing strategy (Section 19): each locale variant of a book/article page declares `hreflang` alternates pointing to its sibling-language rows (via `translation_group_id`, `NIBLAN-DBA-SPEC-001` Section 13.3), so search engines correctly associate language variants of the same work rather than treating them as duplicate or unrelated content.
- Authenticated (`(app)`) routes are marked `noindex` — personalized, account-specific content (reading progress, AI conversations) is never indexed.
- Structured data (JSON-LD `Book`/`Article` schema) is generated server-side for catalog detail pages from the same data already fetched for rendering (Section 20), not a separate fetch.

---

## 34. Performance Strategy, Code Splitting & Lazy Loading

### Performance Targets

The frontend's user-perceived performance budget is derived from the platform-wide targets already ratified in `NIBLAN-SAD-001` Section 51:

| Metric | Target | Source |
|---|---|---|
| API read-path latency (server-side, informs SSR budget) | p50 < 50ms, p99 < 200ms | `NIBLAN-SAD-001` Section 51 |
| API write-path latency | p50 < 100ms, p99 < 300ms | `NIBLAN-SAD-001` Section 51 |
| AI stream first token | < 800ms | `NIBLAN-SAD-001` Section 51 |
| Frontend-specific Web Vitals (LCP, INP, CLS) | Not yet established by any source document | `[PLACEHOLDER: confirm frontend Web Vitals targets — not present in NIBLAN-SAD-001 or NIBLAN-DBA-SPEC-001]`, logged as OQ-10 |

Per the Performance Documentation Rules (`NIBLAN-PROMPT-MASTER-001` Section 30), the backend-side targets above are cited, not re-measured or re-derived; frontend-specific Web Vitals targets are a genuine gap, not an invented number.

### Code Splitting & Lazy Loading

- Next.js's automatic per-route code splitting (`NIBLAN-SAD-001` Section 19's stated advantage) is the baseline; no manual bundle-splitting configuration is required for route-level boundaries.
- Heavy, infrequently-used Client Components (e.g., a rich annotation/highlight editor, an AI chat interface, a Reading Room voice-session UI) are dynamically imported so their JavaScript is not part of the initial bundle for users who never open those surfaces.
- Real-time/WebSocket client code (Section 30) is loaded only on routes that actually use it, never bundled into the global authenticated-shell layout.

---

## 35. Security Guidelines

### Data Classification Awareness

Per the Security Documentation Rules (`NIBLAN-PROMPT-MASTER-001` Section 29), the frontend's handling of any data must reflect its classification as already established in `NIBLAN-SAD-001` Section 74 and `NIBLAN-DBA-SPEC-001` Section 60:

| Classification | Frontend Handling |
|---|---|
| Public (catalog metadata, display names) | Rendered freely, including in statically-generated/cached pages (Section 12) |
| Internal (system metrics, debug info) | Never rendered in end-user UI; visible only in internal admin tooling, gated by the `Admin`/`SuperAdmin` roles (Section 22) |
| Confidential (subscription status, purchase history, reading history) | Rendered only within an authenticated, per-account context; never included in any statically-cached or cross-account-shared response |
| Restricted (password hashes, session tokens, payment method details, email) | Password hashes and raw payment-method details are never sent to the frontend at all; email is displayed only on the account's own settings page, never in any public-facing UI |

### Frontend-Specific Security Requirements

- **XSS:** the frontend relies on React's default JSX escaping for all user-generated content (Reading Room messages, comments, highlights); raw HTML injection (`dangerouslySetInnerHTML`) is never used for user-generated content, consistent with the Content Security Policy mitigation already named in `NIBLAN-SAD-001` Section 49's Threat & Mitigation Matrix.
- **CSRF:** state-changing requests rely on the `SameSite` cookie attribute (Section 21) plus any CSRF token mechanism the backend requires; the frontend never disables `SameSite` protections to work around a development inconvenience.
- **Token exposure:** the access and refresh tokens (Section 21) are never written to `localStorage`, `sessionStorage`, or any client-readable storage, and are never logged client-side (Section 37), consistent with `HttpOnly` cookie storage.
- **Least privilege in the UI:** the frontend never renders an action a user's role cannot perform as if it were available-then-failing; it is hidden or disabled per Section 22, reducing both confusion and the discoverable attack surface.
- **New attack surface check (per `NIBLAN-PROMPT-MASTER-001` Section 29's threat-relevant-surfaces requirement):** this document introduces no new public endpoint surface of its own (Next.js Route Handlers under `app/api/`, Section 10, act only as a thin proxy/BFF layer to the existing backend — they do not implement independent business logic or independent auth checks beyond what the backend already enforces). Any Route Handler that *would* implement independent logic is `[PLACEHOLDER: flag for Threat Model update, NIBLAN-SAD-001 Section 69, before implementation]`.

---

## 36. Environment Configuration

### Requirements

- Environment-specific configuration (API base URL, object storage domain for image optimization (Section 32), feature-flag service endpoint) is supplied via environment variables at build/deploy time, following the `UPPERCASE_SNAKE_CASE` infrastructure variable naming convention already ratified in `NIBLAN-SAD-001` Section 56.
- No secret (API key, signing key) is ever embedded in a frontend bundle or exposed via a `NEXT_PUBLIC_`-prefixed variable; only genuinely public configuration (API base URL, public feature-flag keys) uses that prefix.
- Environment promotion follows the Environment Specification Matrix already defined for the platform at `NIBLAN-SAD-001` Section 62 (dev/staging/production); the frontend does not define a separate, conflicting environment topology.
- The concrete list of required environment variable names is `[PLACEHOLDER: confirm the frontend's required environment variable set — NIBLAN-SAD-001 Appendix B (Section 68) documents backend variables only]`, logged as OQ-11.

---

## 37. Logging, Monitoring & Analytics Hooks

### Observability Requirements

Per the Observability Documentation Rules (`NIBLAN-PROMPT-MASTER-001` Section 33), this section states what should be logged/measured and what must never be logged, checked against the redaction precedent already established for the platform.

- **Must log:** API error codes and `meta.request_id` (Section 27), WebSocket connection-state transitions (Section 30), Web Vitals measurements (once targets are confirmed, Section 34), and route-level navigation timing.
- **Must NOT log:** access/refresh tokens, password field values (even on validation failure), full email addresses in client-side analytics events (consistent with the Confidential classification in Section 35) — matching the redaction discipline already required of the backend at `NIBLAN-DBA-SPEC-001` Section 67/`NIBLAN-PROMPT-MASTER-001` Section 33.
- **Tracing/correlation:** every frontend-initiated API request propagates or receives a request correlation ID (the `meta.request_id` from `NIBLAN-SAD-001` Section 32's response envelope) so a frontend error report can be correlated with backend logs for the same request.
- **Logging/monitoring/analytics tooling:** no specific provider (error-tracking SaaS, analytics SaaS, RUM tool) is named in any approved source document. `[PLACEHOLDER: confirm logging/monitoring/analytics provider — ADR Required, none of the Document Request's Approved Technologies cover this capability]`, logged as OQ-12.

---

## 38. Testing Strategy

### Testing Layers

Per the Testing Documentation Rules (`NIBLAN-PROMPT-MASTER-001` Section 34) and the testing-pyramid precedent already established for the platform at `NIBLAN-SAD-001` Section 63, the frontend applies the same layered approach:

| Layer | Scope | Notes |
|---|---|---|
| Unit | Pure functions, hooks in isolation (validation helpers, formatting utilities, Section 19's locale formatting) | Highest volume, fastest feedback |
| Component | Individual components rendered in isolation with mocked service calls (Section 20) | Verifies loading/empty/error states (Sections 27–28) render correctly for each input |
| Integration | Page-level composition against a mocked or contract-tested API layer | Verifies routing (Section 11), auth gating (Section 21), and cross-module composition (Section 14) |
| End-to-end | Full browser flows against a real or staging backend | Covers login → feature use → logout critical paths |

### Required Negative Tests

Per `NIBLAN-PROMPT-MASTER-001` Section 34's requirement that invariants needing rejection have dedicated negative tests:

- Expired/invalid access token must trigger the refresh flow (Section 21), never a silent failure.
- A `403 Forbidden` response must render the permission-denied state (Section 22), never the generic error state.
- A double-submitted mutating form (Section 26) must not produce two backend writes.
- An optimistic update (Section 29) that the server rejects must visibly roll back, never leave a false "succeeded" state on screen.

### Testing Tooling

No specific test runner, component-testing library, or end-to-end testing tool is named in any approved source document. `[PLACEHOLDER: confirm frontend testing tooling — not specified in NIBLAN-SAD-001 or NIBLAN-DBA-SPEC-001; existing backend tooling (golangci-lint, Trivy, Snyk, k6 per NIBLAN-SAD-001 Section 93) is Go/infrastructure-specific and does not transfer directly to a frontend test stack]`, logged as OQ-13.

---

## 39. Naming Standards & Code Style Standards

### Naming Standards

This document does not introduce new naming conventions; it applies the conventions already ratified in `NIBLAN-SAD-001` Section 56 to frontend-specific artifacts:

| Artifact | Convention | Example |
|---|---|---|
| Frontend components | PascalCase, self-descriptive, `.tsx` | `ReadingRoomCard.tsx` (ratified verbatim in `NIBLAN-SAD-001` Section 56) |
| Folders (route segments, feature folders) | kebab-case | `reading-rooms/`, `book-detail/` |
| Hooks | camelCase, `use-` prefix file name, `useX` export name | `use-session.ts` exporting `useSession()` |
| Service files | kebab-case, `-service` suffix | `books-service.ts` |
| Types/interfaces | PascalCase, matching the backend entity name where one exists | `type Book`, `type ReadingProgress` (mirroring `books.books`, `books.reading_progress`) |
| Environment variables | UPPERCASE_SNAKE_CASE | `NEXT_PUBLIC_API_BASE_URL` (`NIBLAN-SAD-001` Section 56) |

### Code Style Standards

- TypeScript strict mode is enabled project-wide; no `any` type is introduced without an inline justification comment, since untyped API responses are exactly the kind of silent-drift risk this document's anti-hallucination-adjacent discipline (Section 20) exists to prevent.
- Every typed entity in `types/<module>.ts` (Section 10) mirrors its corresponding `NIBLAN-DBA-SPEC-001` data dictionary field names and nullability exactly (e.g., a `Book` type's `status` field is typed as the literal union matching `books_status`'s enum values — `'draft' | 'in_review' | 'published' | 'unpublished' | 'archived'`, per Appendix C, Section 75.3 of `NIBLAN-DBA-SPEC-001`), so a frontend type and a backend enum can never silently drift apart (Terminology Consistency, `NIBLAN-PROMPT-MASTER-001` Section 28).
- Imports are organized: external packages, then internal aliased imports (`@/components`, `@/services`), then relative imports — exact linter enforcement is `[PLACEHOLDER: confirm linter/formatter configuration — ESLint/Prettier are conventional for this stack but not named in any approved source document]`, logged as OQ-14.

---

## 40. Future Evolution

The following are **planned, not-yet-built** items, carried over from existing platform-level Future Expansion sections (`NIBLAN-PROMPT-MASTER-001` Section 25), stated at the level of direction and trigger condition rather than full design:

- **Micro-frontend extraction:** if a feature module (e.g., AI, per the Architecture Evolution Roadmap's "Extract AI & Knowledge Forest Modules" milestone, `NIBLAN-SAD-001` Section 94) is extracted into an independently deployed backend service, the corresponding frontend feature folder (Section 10) becomes a candidate for independent deployment too — not undertaken until the backend extraction itself is approved and complete.
- **Multi-tenancy UI:** `NIBLAN-SAD-001` Section 79 describes a future B2B SaaS multi-tenancy migration path (`organization_id` tenant identifier, Row-Level Security). If pursued, the frontend would require an organization-switcher and tenant-scoped routing layer not designed here, since V1 is explicitly single-tenant.
- **Native mobile client parity:** the C4 Container Diagram (`NIBLAN-SAD-001` Section 27) names a "Next.js Web / React Native App" client boundary; a React Native client is out of this document's scope (Section 5) and would require its own architecture document sharing this document's API/auth contract (Sections 20–21) but not its rendering strategy (Section 12).
- **Microservices-era API Gateway changes:** as the Architecture Evolution Roadmap (`NIBLAN-SAD-001` Section 94) moves toward CQRS and service extraction, the frontend's API client (Section 20) may need to target multiple backend origins instead of one; this document's single-base-URL assumption (Section 36) is revisited at that trigger point, not redesigned preemptively.

---

## 41. Cross-References

| Reference | Document | Section(s) |
|---|---|---|
| System architecture, technology decisions, ADR catalog | `NIBLAN-SAD-001` | 16, 19, 23, 26, 27, 32–36, 40, 44, 48–51, 56–57, 62, 69, 74, 76–80, 91, 94 |
| Canonical schema, enums, naming, multi-language, retention, GDPR | `NIBLAN-DBA-SPEC-001` | 8, 9, 13–14, 18, 19–31, 60–62, 75 (Appendices C, E) |
| Governing process rules | `NIBLAN-PROMPT-MASTER-001` | 3–4, 7, 12, 16, 19, 21, 21A, 24–26, 28–30, 33–34, 39, 47–52 |
| Not-yet-written, forward-referenced documents | `NIBLAN-BE-ARCH-001` (Tier 4, Backend Architecture — does not yet exist) | n/a |
| Not-yet-written, forward-referenced documents | `NIBLAN-API-SPEC-001` (Tier 7, API Reference — does not yet exist) | n/a |

Per the Cross-Reference Rules (`NIBLAN-PROMPT-MASTER-001` Section 14), every in-body citation throughout Sections 7–40 names a specific section number of the cited document, not the document as a whole; this table summarizes rather than replaces those inline citations.

---

## 42. Glossary

| Term | Definition |
|---|---|
| App Router | The Next.js routing system used exclusively by NIBLAN (no Pages Router), based on the `app/` directory and file conventions (`page.tsx`, `layout.tsx`, `loading.tsx`, `error.tsx`) (Section 11). |
| BFF (Backend-for-Frontend) | The thin proxy role played by Next.js Route Handlers under `app/api/` (Section 10, Section 35) — they forward to the Go backend rather than implementing independent business logic. |
| Client Component | A React component explicitly marked `"use client"`, hydrated and interactive in the browser (Section 12). |
| Optimistic UI | Rendering the assumed result of a mutation before the backend confirms it, with rollback on failure (Section 29). |
| Route Group | A Next.js App Router folder wrapped in parentheses (e.g., `(marketing)`) that affects layout nesting without appearing in the resolved URL (Section 11). |
| RTL (Right-to-Left) | Layout direction required for languages where `shared.languages.is_rtl = true` (`NIBLAN-DBA-SPEC-001` Section 18.3), implemented via Tailwind logical-property utilities (Section 15). |
| RSC (React Server Component) | The default rendering mode for NIBLAN components — rendered on the server, never shipped as client-executable JavaScript unless explicitly composed with a Client Component (Section 12). |
| Server State | Data owned by the backend/database and fetched over the API, as distinct from client-only UI state (Section 24). |

Per `NIBLAN-PROMPT-MASTER-001` Section 15, "Outbox Pattern," "Aggregate," "Soft Delete," and other terms already defined in `NIBLAN-DBA-SPEC-001` Appendix F (Section 75.6) are not redefined here; this document references that glossary rather than restating it.

---

## 43. Architecture Decision References

### Existing ADRs Relied Upon

| ADR | Decision | Relevance to This Document |
|---|---|---|
| `NIBLAN-SAD-001` ADR-003 | Next.js for Frontend Web (TypeScript, App Router) | Foundational — Section 9, Section 11 |
| `NIBLAN-SAD-001` ADR-008 | Modular Monolith (V1 Architecture) | Frontend module-folder boundaries mirror this, Section 8, Section 10 |
| `NIBLAN-SAD-001` ADR-009 | Event-Driven Architecture Pattern | Informs why the frontend never assumes synchronous cross-module consistency (Section 8) |

### Recommended New ADRs

Per the ADR Rules (`NIBLAN-PROMPT-MASTER-001` Section 16), the following undecided-but-load-bearing questions surfaced by this document are recommended as dedicated ADRs rather than resolved here:

| Recommended ADR | Decision Needed | Raised In |
|---|---|---|
| `NIBLAN-ADR-010` | Frontend state management library | Section 9, Section 24 |
| `NIBLAN-ADR-011` | Frontend UI component library | Section 9, Section 15 |
| `NIBLAN-ADR-012` | UI-chrome (presentation-layer) translation mechanism | Section 19 |

---

## 44. Review Checklist

```
- [ ] Document Control block complete and accurate
- [ ] Revision History reflects every substantive change
- [ ] Approval Matrix lists every required sign-off role
- [ ] No fabricated APIs, tables, modules, libraries, or naming conventions (Section 21 of NIBLAN-PROMPT-MASTER-001)
- [ ] Every Assumption, Placeholder, and Open Question explicitly labeled and consolidated (Section 46)
- [ ] Terminology matches the project Glossary and sibling documents (Section 28 of NIBLAN-PROMPT-MASTER-001)
- [ ] Every Mermaid diagram matches the prose/tables it illustrates (Section 27 of NIBLAN-PROMPT-MASTER-001)
- [ ] Cross-references point to specific sections, not whole documents (Section 14 of NIBLAN-PROMPT-MASTER-001)
- [ ] Security-relevant content reviewed against Section 29 of NIBLAN-PROMPT-MASTER-001
- [ ] Document follows Markdown, table, and naming standards (Sections 8, 10, 11 of NIBLAN-PROMPT-MASTER-001)
- [ ] Server vs. Client Component distinction is explicit wherever it affects data flow (Section 12)
- [ ] State management description distinguishes server state from client state without assuming an unapproved library (Section 24)
- [ ] Every UI component is mapped to its owning backend module and table(s) (Section 10)
- [ ] Accessibility and i18n claims are scoped to what NIBLAN-DBA-SPEC-001's data layer actually supports, with presentation-layer gaps flagged rather than assumed (Section 18, Section 19)
- [ ] Every Technology Governance Conflict (Section 9) is resolved via Placeholder/ADR recommendation, not silently picked
```

---

## 45. Definition of Done

```
- [x] All 14 structural elements of Section 7 (NIBLAN-PROMPT-MASTER-001) are present
- [x] Zero unlabeled speculative content — every non-sourced claim is an explicit Assumption or Placeholder (Section 46)
- [x] Every table is complete (no trailing "...", no "etc." used as a substitute for a finished list)
- [x] Every Mermaid diagram renders valid Mermaid syntax for its declared diagram type (flowchart, sequenceDiagram, stateDiagram-v2)
- [x] Every cross-reference resolves to a real, named section in a real, named document, or is explicitly flagged as forward-referencing a not-yet-written document (Section 41)
- [x] The Final Self-Review Procedure (Section 44 of NIBLAN-PROMPT-MASTER-001) has been run; findings are reflected as the Open Questions in Section 46
- [x] The Architecture Audit Procedure (Section 45 of NIBLAN-PROMPT-MASTER-001) has been run; findings include the Technology Governance Conflict (Section 9) and schema-naming inconsistency (Section 46, OQ-22)
- [x] Version number (1.0.0) and Revision History (Section 2) are mutually consistent, with the version/status tension explicitly flagged (Section 1, OQ-02)
```

This document is a **draft** in substance (per the Document Control note, Section 1) notwithstanding its `1.0.0` version label: it carries 22 Open Questions (Section 46), including two Major Technology Conflicts (state management and UI component library) that are not yet resolved by ADR. It does not enter the Frozen state (`NIBLAN-PROMPT-MASTER-001` Section 52.1) until the Approval Matrix (Section 3) is fully signed off and the Blocking/Major items in Section 46 are resolved.

---

## 46. Open Questions / Assumptions Log

| # | Type | Statement | Section Reference | Resolution Path |
|---|---|---|---|---|
| OQ-01 | Unknown | No Project State Snapshot (`NIBLAN-PROMPT-MASTER-001` Section 47.2) was supplied for this generation. | Document Control (Section 1) | Supply a Project State Snapshot on the next regeneration/revision cycle |
| OQ-02 | Assumption | Document Request specified Version `1.0.0` with Status `Draft`, which is in tension with Section 12/19's convention that ≥1.0.0 implies Approved/Frozen. This document is treated as functionally Draft regardless of its version label. | Document Control (Section 1) | Approval Matrix sign-off and Open Question resolution; reviewers confirm final version numbering at that time |
| OQ-03 | ADR-Needed | "Zustand" appears informally in `NIBLAN-SAD-001` Sections 57 and 78 but is not in the ADR Summary Matrix (Section 69). State management library is unconfirmed. | Section 9, Section 24 | Create `NIBLAN-ADR-010` |
| OQ-04 | ADR-Needed | "Shadcn/UI" appears informally in `NIBLAN-SAD-001` Section 57 but is not in the ADR Summary Matrix. UI component library is unconfirmed. | Section 9, Section 15 | Create `NIBLAN-ADR-011` |
| OQ-05 | Unknown | No Backend Architecture (Tier 4) or API Reference (Tier 7) document exists yet; concrete REST endpoint catalog per module beyond the URL convention is undetermined. | Section 5 (Non-Goals), Section 20, Section 21 | Author `NIBLAN-BE-ARCH-001` and `NIBLAN-API-SPEC-001` |
| OQ-06 | Assumption | Refresh token client-side storage mechanism (assumed `HttpOnly` cookie, matching the access token) is not explicitly confirmed by `NIBLAN-SAD-001` Section 33. | Section 21 | Confirm with backend Auth module owner or via `NIBLAN-API-SPEC-001` |
| OQ-07 | Placeholder | OAuth redirect/callback route mechanism is not documented. | Section 21 | Confirm via ADR or `NIBLAN-API-SPEC-001` |
| OQ-08 | Placeholder | Data-fetching/caching library beyond Next.js built-ins is not confirmed. | Section 25 | Create ADR if a dedicated library is adopted |
| OQ-09 | Placeholder | Form/validation library is not confirmed. | Section 26 | Create ADR |
| OQ-10 | Placeholder | WebSocket frame payload shapes (chat, presence, notifications) are not documented. | Section 30 | Author `NIBLAN-API-SPEC-001` or a dedicated WebSocket protocol spec |
| OQ-11 | Placeholder | File upload size/type limits per context (book file, cover, avatar) are not documented. | Section 31 | Confirm with backend Storage/Books module owners |
| OQ-12 | Unknown | Production object storage domain/provider is unconfirmed — inherits `NIBLAN-SAD-001` Section 2's own open Assumption pending an infrastructure ADR. | Section 32 | Resolved once the infrastructure ADR (referenced in `NIBLAN-SAD-001` Section 2) is created |
| OQ-13 | Placeholder | Frontend Web Vitals (LCP/INP/CLS) targets are not established by any source document. | Section 34 | Stakeholder decision or ADR |
| OQ-14 | Placeholder | Frontend's required environment variable list is not documented (`NIBLAN-SAD-001` Appendix B covers backend variables only). | Section 36 | Document during implementation, added to a future revision |
| OQ-15 | Placeholder | Logging/monitoring/analytics provider is not named in any approved source document. | Section 37 | Create ADR |
| OQ-16 | Placeholder | Frontend testing tooling (test runner, component/E2E testing tools) is not confirmed. | Section 38 | Create ADR or confirm via engineering standards document |
| OQ-17 | Placeholder | Linter/formatter configuration is not confirmed. | Section 39 | Confirm during implementation |
| OQ-18 | ADR-Needed | UI-chrome (presentation-layer) translation mechanism, distinct from the data-layer `shared.translations` mechanism, is undetermined. | Section 19 | Create `NIBLAN-ADR-012` |
| OQ-19 | Unknown | Whether dark mode/theming is an approved V1 product requirement is not established by any source document. | Section 16 | Product stakeholder decision |
| OQ-20 | Placeholder | Visual design tokens (color palette, spacing scale, typography scale) are not yet supplied to this document. | Section 15 | Visual design sign-off |
| OQ-21 | Unknown | Whether an active-devices session management screen is an approved V1 feature is not established. | Section 23 | Product stakeholder decision |
| OQ-22 | Minor (Architecture Conflict, Cosmetic per Section 49.3) | `NIBLAN-SAD-001` Section 91's Module Contracts table uses schema-style names (`identity.*`, `content.*`, `game.*`, `payment.*`) inconsistent with `NIBLAN-DBA-SPEC-001`'s canonical schema names (`auth.*`, `books.*`, `forest`/`knowledge score`/`achievements`/`leaderboards.*`, `payments.*`). This document uses the DB spec's canonical names throughout per Section 37 of `NIBLAN-PROMPT-MASTER-001`. | Section 10, Section 41 | Correct `NIBLAN-SAD-001` Section 91 in its next revision |

---

## 47. Appendix

### A. Example Type Definitions (Illustrative Only)

The following illustrates how `types/<module>.ts` (Section 10) mirrors `NIBLAN-DBA-SPEC-001`'s data dictionaries and enum catalog (Section 39 of this document); field sets shown are representative, not an exhaustive reproduction of every column in the source tables.

```typescript
// types/books.ts — mirrors NIBLAN-DBA-SPEC-001 Section 21.4 (books.books) and Appendix C (books_status)

export type BookStatus =
  | "draft"
  | "in_review"
  | "published"
  | "unpublished"
  | "archived";

export interface Book {
  id: string;               // uuid, NIBLAN-DBA-SPEC-001 Section 9 (UUIDv7)
  title: string;
  slug: string;
  languageId: string;       // char(2), FK -> shared.languages.code
  status: BookStatus;
  publishedAt: string | null; // timestamptz, ISO 8601, UTC (Section 19)
  averageRating: string | null;
}
```

### B. Example API Client Error Handling (Illustrative Only)

```typescript
// services/api-client.ts — illustrates the envelope handling described in Section 20 and Section 27

interface ApiSuccessEnvelope<T> {
  status: "success";
  data: T;
  meta: { request_id: string; timestamp: number };
}

interface ApiErrorEnvelope {
  status: "error";
  error: { code: string; message: string; details?: Record<string, unknown> };
}

type ApiEnvelope<T> = ApiSuccessEnvelope<T> | ApiErrorEnvelope;

export async function apiGet<T>(path: string): Promise<T> {
  const res = await fetch(`/api/v1${path}`, { credentials: "include" });
  const body = (await res.json()) as ApiEnvelope<T>;

  if (body.status === "error") {
    // Section 27: code-specific handling lives in the calling service, not here
    throw new ApiError(body.error.code, body.error.message, body.error.details);
  }

  return body.data;
}
```

### C. Traceability Matrix

| Relationship | Reference | Section/Location |
|---|---|---|
| Parent Document | `NIBLAN-SAD-001` (System Architecture, Tier 2) | Sections 16, 19, 23, 26, 32–36, 56–57, 69, 91 |
| Parent Document | `NIBLAN-DBA-SPEC-001` (Database Architecture, Tier 3) | Sections 8–9, 13–14, 18–31, 60–62, 75 |
| Child Document | `NIBLAN-API-SPEC-001` (not yet written, Tier 7) | Forward-referenced throughout (Section 20, 21, 30) |
| Related ADR | `NIBLAN-SAD-001` ADR-003, ADR-008, ADR-009 | Section 9, Section 43 |
| Related ADR (Recommended) | `NIBLAN-ADR-010`, `NIBLAN-ADR-011`, `NIBLAN-ADR-012` | Section 9, Section 15, Section 19, Section 43 |
| Related Module | All backend modules listed in Section 10's mapping table | Section 10, Section 20 |
| Related Database Object | `shared.languages`, `shared.translations`, `shared.files`, all module schemas | Section 19, Section 31, Section 10 |
| Related Architecture Decision | Source of Truth Hierarchy placement: this document is Tier 5 (`NIBLAN-PROMPT-MASTER-001` Section 50.1) | Section 41 |

---

*End of NIBLAN Frontend Engineering Architecture v1.0.0 (Draft — see Document Control, Section 1).*
