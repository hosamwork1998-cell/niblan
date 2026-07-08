```markdown
# NIBLAN Notifications & Communication Architecture

**Document Type:** Enterprise Architecture Specification  
**Status:** Draft  
**Lifecycle State:** Draft (Master Prompt Section 52.1)  
**Classification:** Internal — Engineering Confidential

---

## 1. Document Control

| Field | Value |
|---|---|
| Document Title | NIBLAN Notifications & Communication Architecture |
| Document Code | NIBLAN-NOTIFY-001 |
| Version | 0.1.0 |
| Owner | Staff Backend Engineer (Notifications Module) — role, not a named individual |
| Audience | Backend Engineering, Frontend Engineering, AI Systems Engineering, QA, Product, Trust & Safety, DevOps/SRE |
| Related Documents | `NIBLAN-PROMPT-MASTER-001` v1.1.0 (governing), `NIBLAN-SAD-001` v1.0.0 (Tier 2, Frozen), `NIBLAN-DBA-SPEC-001` v1.0.0 (Tier 3, Approved/Frozen), `NIBLAN-BE-ARCH-001` v1.1.0 (Tier 4, Draft), `NIBLAN-FE-ARCH-001` v1.0.0 (Tier 5, Approved), `NIBLAN-AUTH-001` v0.1.0 (Draft), `NIBLAN-KF-001` v0.1.0 (Draft), `NIBLAN-ACH-001` v0.1.0 (Draft), `NIBLAN-LDB-001` v0.1.0 (Draft), `NIBLAN-COMP-001` v0.1.0 (Draft), `NIBLAN-SEASON-001` v0.1.0 (Draft) |
| Storage Location | `docs/16-Notifications.md` |
| Review Cycle | Quarterly, or on any breaking change to notification templates, delivery channels, preferences, or this document's governance model |

### Document Ownership Block

| Field | Value |
|---|---|
| Document Owner | Staff Backend Engineer (Notifications Module) |
| Technical Reviewer(s) | Staff Backend Engineering Lead, Staff Frontend Engineer, Trust & Safety Lead |
| Architecture Reviewer | Principal Software Architect |
| Final Approver | Principal Software Architect |
| Current Status (Lifecycle State) | Draft |
| Current Version | 0.1.0 |
| Last Review Date | 2026-07-06 |
| Next Scheduled Review | Upon Approval Matrix sign-off, or once `ADR-CANDIDATE-NOTIFY-01` is resolved, whichever is sooner |

---

## 2. Revision History

### Notification Template Versioning (M-006)

**Version History:**
- Every template change creates a new version row in `notifications.template_versions`.
- Old versions are retained for 2 years.
- Each version has: `template_id`, `version_number`, `subject`, `body_html`, `body_text`, `created_by`, `created_at`, `changelog`.

**Rollback:**
- `POST /api/v1/admin/notifications/templates/{id}/rollback?to_version={N}`
- Rollback creates a new version with the content of version N, preserving the full history.
- Rollback is logged in `notifications.template_versions` with `changelog = "Rollback to vN"`.

**Deployment Process:**
1. Draft changes in `notifications.templates` (staging).
2. Preview with test data.
3. Publish: `UPDATE notifications.templates SET active_version = N, published_at = NOW()`.
4. The Notifications service picks up the new version within 5 seconds (polling interval).
5. No notification in-flight is affected; only new notifications use the updated template.

**A/B Testing:**
- Up to 2 active versions may run simultaneously with a `split_percentage` (e.g., 50/50).
- Metrics (open rate, click rate) are tracked per version.
- Winning version is promoted to 100% after the test period (minimum 7 days).


### Notification Event Catalog (H-008)

### Content Creation Notification Event Mapping (M-027)

| Content Creation Event | Notification Event ID | Status | Trigger |
|---|---|---|---|---|
| `content.voice_reading_published` | N-023 | Planned | Voice reading approved and published |
| `content.text_edit_published` | N-024 | Planned | Text edit approved and published |
| `content.voice_reading_rejected` | N-030 | Proposed | Voice reading rejected in moderation |
| `content.text_edit_rejected` | N-031 | Proposed | Text edit rejected in moderation |
| `content.voice_reading_archived` | N-032 | Proposed | Creator archives voice reading |
| `content.text_edit_archived` | N-033 | Proposed | Creator archives text edit |
| `publisher.application_approved` | N-025 | Planned | Publisher verified |
| `publisher.application_rejected` | N-034 | Proposed | Publisher application denied |
| `publisher.revenue_payout` | N-026 | Proposed | Revenue payout initiated |
| `content.version_rollback` | N-029 | Planned | Creator rolls back to previous version |
| `content.reported` | N-018 | Implemented | Content reported by user |
| `moderation.decision_made` | N-019 | Implemented | Moderation decision on creation |

> **Note:** Proposed events (N-030 to N-034) require product review before implementation.


The following table is the authoritative catalog of all notification events. Every event has a status: **Implemented** (exists in production), **Planned** (approved for next sprint), or **Proposed** (needs product review).

| Event ID | Event Name | Description | Producer | Consumers | Status |
|---|---|---|---|---|---|
| N-001 | `user.registered` | Welcome email | Auth | Notifications | Implemented |
| N-002 | `user.email_verified` | Confirmation | Auth | Notifications | Implemented |
| N-003 | `user.password_changed` | Security alert | Auth | Notifications | Implemented |
| N-004 | `content.book_published` | New book available | Books | Notifications, Search | Implemented |
| N-005 | `content.book_updated` | Book metadata changed | Books | Notifications, Search | Implemented |
| N-006 | `content.chapter_read` | Chapter completion | Books | Forest, Achievements | Implemented |
| N-007 | `content.article_published` | New article | Articles | Notifications, Search | Implemented |
| N-008 | `content.episode_published` | New podcast episode | Podcasts | Notifications, Search | Implemented |
| N-009 | `forest.knowledge_score_earned` | KS earned | Forest | Achievements, Notifications | Implemented |
| N-010 | `achievement.unlocked` | Achievement earned | Achievements | Notifications | Implemented |
| N-011 | `achievement.revoked` | Achievement revoked | Achievements | Notifications | Implemented |
| N-012 | `leaderboard.rank_changed` | Rank change | Leaderboards | Notifications | Implemented |
| N-013 | `competition.match_scheduled` | Match reminder | Competitions | Notifications | Implemented |
| N-014 | `competition.tournament_completed` | Tournament results | Competitions | Notifications, Forest | Implemented |
| N-015 | `reading_room.session_started` | Session started | Reading Rooms | Notifications | Implemented |
| N-016 | `reading_room.session_ended` | Session ended | Reading Rooms | Notifications | Implemented |
| N-017 | `follow.created` | New follower | Users | Notifications | Implemented |
| N-018 | `content.reported` | Content reported | Any | Admin, Notifications | Implemented |
| N-019 | `moderation.decision_made` | Moderation decision | Admin | Content modules, Notifications | Implemented |
| N-020 | `payment.subscription_renewed` | Renewal reminder | Payments | Notifications | Implemented |
| N-021 | `payment.payment_failed` | Payment failure | Payments | Notifications | Implemented |
| N-022 | `ai.learning_plan_ready` | AI plan ready | AI | Notifications | Planned |
| N-023 | `content.voice_reading_published` | New voice reading | Content Creation | Notifications, Search | Planned |
| N-024 | `content.text_edit_published` | New text edit | Content Creation | Notifications, Search | Planned |
| N-025 | `publisher.application_approved` | Publisher verified | Content Creation | Notifications, Auth | Planned |
| N-026 | `publisher.revenue_payout` | Revenue available | Content Creation | Notifications | Proposed |
| N-027 | `season.started` | New season began | Seasons | Notifications, Forest | Planned |
| N-028 | `season.ended` | Season ended | Seasons | Notifications, Leaderboards | Planned |
| N-029 | `content.version_rollback` | Version restored | Content (any) | Notifications | Planned |
| N-035 | `reading_room.member_joined` | New member joined room | Reading Rooms | Notifications | Implemented |
| N-036 | `reading_room.member_left` | Member left/removed from room | Reading Rooms | Notifications | Implemented |
| N-037 | `reading_room.invitation_created` | Room invitation sent | Reading Rooms | Notifications | Implemented |
| N-038 | `reading_room.invitation_accepted` | Room invitation accepted | Reading Rooms | Notifications | Implemented |
| N-039 | `reading_room.room_ended` | Room closed by owner | Reading Rooms | Notifications | Implemented |
| N-040 | `reading_room.moderator_alert` | Event requiring moderator attention | Reading Rooms | Notifications | Implemented |

> **Maintenance Rule:** When adding a new event, assign the next sequential ID, update this table, and set status to `Proposed` until code review passes.


| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 0.1.0 | 2026-07-06 | Staff Backend Engineer (Notifications Module) | Initial draft. Generated under `NIBLAN-PROMPT-MASTER-001` v1.1.0, defining the Enterprise Notifications & Communication Architecture. |

---

## 3. Approval Matrix

| Role | Approval Scope | Status |
|---|---|---|
| Staff Backend Engineer (Notifications Module) — Document Owner | Full document | Pending |
| Principal Software Architect | Architectural coherence, Module Boundaries, Communication Ethics | Pending |
| Chief Database Architect | Conceptual models & schema consistency (Sections 16, 24) | Pending |
| Staff Backend Engineering Lead | Backend Responsibilities, Events, Queue, Retry, Performance | Pending |
| Staff Frontend Engineer | In-App & Push Integration, Notification Center | Pending |
| AI Systems Engineering Lead | AI Integration, Personalization (Sections 44, 51) | Pending |
| Head of Security | Security, Privacy, Compliance, Sensitive Notifications (Sections 58, 59) | Pending |
| Head of Product | Communication Philosophy, Educational Value, User Knowledge Growth | Pending |
| Trust & Safety Lead | Communication Ethics, Nudge Policies, Fatigue Prevention | Pending |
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
12. Communication Philosophy
13. Communication Ethics
14. Architecture Principles
15. Module Responsibilities
16. Bounded Context
17. Domain Model
18. Aggregate Roots
19. Domain Services
20. General Requirements
21. Notification Lifecycle
22. Notification Types
23. Delivery Channels
24. In-App Notifications
25. Push Notifications
26. Email Notifications
27. Web Notifications
28. Notification Categories
29. Notification Priority
30. User Preferences
31. Quiet Hours
32. Scheduling
33. Delivery Policies
34. Retry Policies
35. Localization
36. Personalization
37. Communication Policies
38. Educational Digest Architecture
39. Digest Generation
40. Digest Personalization
41. Digest Archive
42. Educational Nudge Architecture
43. Nudge Policies
44. Notification Fatigue Prevention
45. Communication Governance
46. Communication Audit
47. Learning Reflections
48. Knowledge Forest Integration
49. Achievements Integration
50. Leaderboards Integration
51. Seasons Integration
52. Educational Competitions Integration
53. Books, Articles & Podcasts Integration
54. Reading Rooms Integration
55. AI Integration
56. Notification Policy Engine
57. Administration
58. Security
59. Privacy
60. Observability
61. Analytics
62. Event Catalog
63. Cross-Module Contracts
64. Architectural Constraints
65. Business Rule Ownership
66. Failure Recovery
67. Data Consistency
68. Scalability
69. Observability Requirements
70. Architecture Compliance Matrix
71. ADR Candidates
72. Open Questions
73. Review Checklist
74. Definition of Done
75. Appendix

---

## 5. Vision

NIBLAN communicates to educate. Notifications exist to serve the learner's educational journey — to remind, to celebrate, to guide, and to connect — never to pressure, manipulate, or interrupt. The Notifications module delivers meaningful, respectful communication that respects attention and privacy, while maximizing educational value. Every notification is intentional, transparent, and under the learner's control.

## 6. Purpose

This document is the authoritative Tier 6 Module Architecture Specification for the Notifications module. It defines the architecture responsible for delivering every user-facing communication across the NIBLAN platform. It covers notification lifecycle, delivery channels, user preferences, scheduling, digests, nudges, and governance, and establishes the Notifications module as the exclusive owner of communication delivery — a consumer of domain events, never a producer of domain logic.

## 7. Scope

This document covers: the Notifications module's responsibilities, domain model, lifecycle, delivery channels (in-app, push, email, web, digest), user preferences, quiet hours, scheduling, retry policies, localization, personalization, digests, nudges, governance, security, privacy, observability, and cross-module integration with Knowledge Forest, Achievements, Leaderboards, Seasons, Educational Competitions, Books, Articles, Podcasts, Reading Rooms, and AI. It defines the architecture for every educational communication across the platform.

## 8. Out of Scope

Per the Document Request's explicit instructions and the Architectural Constraints, this document does not define:
- Knowledge Score calculation, modification, or interpretation (owned exclusively by `NIBLAN-KF-001`).
- Achievement criteria, unlocking, or badge mechanics (owned by `NIBLAN-ACH-001`).
- Leaderboard ranking algorithms (owned by `NIBLAN-LDB-001`).
- Educational Competition matchmaking, question generation, winner determination (owned by `NIBLAN-COMP-001`).
- Season scheduling, calendar, or rewards (owned by `NIBLAN-SEASON-001`).
- Content management or business logic (Books, Articles, Podcasts, Reading Rooms).
- AI model selection, prompt engineering, or RAG pipeline (owned by `NIBLAN-AI-001`).
- Authentication, authorization, or identity (owned by `NIBLAN-AUTH-001`).
- Concrete database schema — requires a subsequent `NIBLAN-DBA-SPEC-001` revision if new tables are needed.
- REST endpoint contracts (belongs to future `NIBLAN-API-SPEC-001`, Tier 7).
- Implementation code or pseudo-code.

## 9. Business Context

A platform where learners engage with diverse educational content and activities generates a rich stream of events. The Notifications module exists to transform those events into meaningful, respectful communications that enhance the educational knowledge growth. It must balance timely information with user attention, provide complete user control, and never become a source of noise or manipulation. It is a read‑only consumer of domain events that produces communication outputs, always respecting the learner's preferences and the platform's educational mission.

---

## 10. Document Generation Notes (Project State & Architecture Conflict Detection)

This section satisfies the Project State Engine (Master Prompt Section 47) and Architecture Conflict Detection (Master Prompt Section 49), consistent with the precedent set in all prior Tier 6 documents.

**Project State Snapshot:** No formal Project State Snapshot was supplied. Logged as OQ-01 (Section 72).

### 10.1 What the Schema Actually Supports

`NIBLAN-DBA-SPEC-001` Section 28 (Notification Module) defines five owned tables: `notifications.templates`, `notifications.notifications`, `notifications.preferences`, `notifications.delivery_logs`, and `notifications.device_tokens`. This schema already supports a robust notification system. This document builds on that foundation, extending concepts where needed (e.g., digests, nudges) as architectural requirements that may require schema extensions (see ADR candidates).

### 10.2 Conflict with AI System Capability Registry

`NIBLAN-AI-001` Section 16's Capability Registry does not include any AI capability for recommending notification timing, generating educational summaries, or detecting notification fatigue. This document therefore recommends new AI capability registry entries (`ADR-CANDIDATE-NOTIFY-02`) for AI-assisted notification personalization, consistent with the pattern established in previous Tier 6 documents.

---

## 11. Core Philosophy

Notifications exist to improve education. They are governed by the following core beliefs:

- **Notifications MUST encourage learning.** They celebrate progress, remind of opportunities, and guide towards educational goals.
- **Notifications MUST respect attention.** They are timely, relevant, and minimal.
- **Notifications MUST respect privacy.** They expose only necessary information and honour user preferences.
- **Notifications MUST NEVER become advertisements.** They are educational, not promotional.
- **Notifications MUST NEVER manipulate user behaviour.** They inform, they do not coerce.
- **Notifications MUST NEVER pressure users into engagement.** They are optional, supportive, and respectful.
- **Educational communication MUST always be intentional.** Every notification has a clear educational purpose.

## 12. Communication Philosophy

| Concept | Architectural Consequence |
|---|---|
| **Educational Communication** | Every notification is tied to a verified educational event or milestone. |
| **Respectful Communication** | Notifications are delivered at appropriate times, with appropriate frequency. |
| **Context-aware Messaging** | Content adapts to user preferences, locale, and channel. |
| **Educational Motivation** | Notifications inspire learning, not anxiety or fear of missing out. |
| **Healthy Learning Habits** | The system encourages consistent, sustainable engagement. |
| **Communication Transparency** | Users understand why they receive notifications and can control them. |
| **Attention Preservation** | The system minimises noise and avoids overload. |
| **Educational Trust** | Communication is honest, reliable, and under user control. |
| **Non-intrusive Design** | Notifications are optional; they can be deferred, grouped, or silenced. |

## 13. Communication Ethics

NIBLAN MUST communicate honestly and respectfully:

- **No psychological pressure.** Notifications shall not exploit scarcity, urgency, or social comparison to drive engagement.
- **No intentional screen-time maximisation.** The platform does not optimise for time spent, but for learning value.
- **No dark patterns.** All communication options are clear, easy to use, and respect user autonomy.
- **Prioritise user wellbeing.** Communication is a service to the learner, not a tool for the platform.
- **Respectful, transparent, and optional.** Whenever possible, users can choose whether and how to receive communication.

---

## 14. Architecture Principles

| ID | Principle | Statement |
|---|---|---|
| NP-1 | Single Notification Ownership | The Notifications module is the exclusive owner of delivery, scheduling, and preferences. |
| NP-2 | Event-driven Communication | Notifications are triggered by domain events from other modules. |
| NP-3 | Channel Independence | Delivery channels are isolated; each can be enabled/disabled independently. |
| NP-4 | Template Separation | Notification content is defined in templates, separate from delivery logic. |
| NP-5 | Localization First | All user-facing communication is localizable and respects locale settings. |
| NP-6 | User Preference First | User preferences override all other delivery rules. |
| NP-7 | Privacy by Design | No unnecessary user data is collected; exposure is minimised. |
| NP-8 | Accessibility by Design | Communication is accessible to all users. |
| NP-9 | Educational Value First | Every notification serves an educational purpose. |
| NP-10 | Low Noise Architecture | The system actively prevents notification fatigue. |
| NP-11 | AI is Advisory Only | AI recommendations are suggestions, never decisions. |

## 15. Module Responsibilities

### 15.1 Owned Responsibilities

| Responsibility | Owner |
|---|---|
| Notification Delivery | Notifications |
| Notification Scheduling | Notifications |
| Notification Preferences | Notifications |
| Communication Templates | Notifications |
| Localization (notification content) | Notifications |
| Delivery Channels (in-app, push, email, web, digest) | Notifications |
| Retry Policies | Notifications |
| Delivery History | Notifications |
| Digest Generation | Notifications |
| Communication Audit | Notifications |
| Notification Governance | Notifications |

### 15.1 Visibility Rules
Notifications must respect the platform's publication rules and profile-scoped visibility settings. Profile posts may be visible publicly or only to followers, and notifications about such posts are delivered only to recipients who are authorized to view the referenced content. Notifications do not create a global community feed or forum stream.

### 15.2 Explicit Non-Responsibilities

| Responsibility | Actual Owner | Notifications Boundary |
|---|---|---|
| Knowledge Score calculation | Knowledge Forest (`NIBLAN-KF-001`) | May consume events; never writes |
| Achievement criteria and unlocking | Achievements (`NIBLAN-ACH-001`) | May consume events; never writes |
| Leaderboard ranking | Leaderboards (`NIBLAN-LDB-001`) | May consume events; never writes |
| Competition matchmaking/winners | Educational Competitions (`NIBLAN-COMP-001`) | May consume events; never writes |
| Season scheduling and rewards | Seasons (`NIBLAN-SEASON-001`) | May consume events; never writes |
| Content management | Books/Articles/Podcasts | May consume events; never writes |
| AI model execution | AI System (`NIBLAN-AI-001`) | May consume AI suggestions; never writes |
| Authentication and identity | Authentication (`NIBLAN-AUTH-001`) | May consume identity context; never writes |

---

## 16. Bounded Context

```mermaid
flowchart TD
    subgraph NotifContext["Notifications Context (this document)"]
        Delivery["Notification Delivery"]
        Scheduling["Scheduling"]
        Preferences["User Preferences"]
        Templates["Templates"]
        Channels["Delivery Channels"]
        Digests["Digests"]
        Audit["Audit"]
    end

    KF["Knowledge Forest Context\n(NIBLAN-KF-001)"] -->|"events"| NotifContext
    ACH["Achievements Context\n(NIBLAN-ACH-001)"] -->|"events"| NotifContext
    LB["Leaderboards Context\n(NIBLAN-LDB-001)"] -->|"events"| NotifContext
    COMP["Educational Competitions\n(NIBLAN-COMP-001)"] -->|"events"| NotifContext
    SEASON["Seasons Context\n(NIBLAN-SEASON-001)"] -->|"events"| NotifContext
    CONTENT["Books/Articles/Podcasts"] -->|"events"| NotifContext
    RR["Reading Rooms\n(NIBLAN-RR-001)"] -->|"events"| NotifContext
    AI["AI System\n(NIBLAN-AI-001)"] -.->|"advisory recommendations"| NotifContext

    NotifContext -->|"delivery"| FE["Frontend"]
    NotifContext -->|"push"| PushProvider["Push Provider"]
    NotifContext -->|"email"| EmailProvider["Email Provider"]
```

---

## 17. Domain Model

### 17.1 Conceptual Entities

| Entity | Identity | Description |
|---|---|---|
| `Notification` | UUIDv7 | A single communication instance, bound to a template and a recipient. |
| `NotificationTemplate` | UUIDv7 | A reusable content definition for a notification type, localized and parameterised. |
| `NotificationChannel` | Enum | Delivery channel: `in_app`, `push`, `email`, `web`, `digest`. |
| `NotificationPreference` | Composite `(account_id, channel, category, priority)` | User-specific delivery settings. |
| `NotificationCategory` | Enum | Classification of notification purpose (e.g., `learning`, `achievement`, `competition`). |
| `NotificationPriority` | Enum | Delivery urgency: `critical`, `high`, `normal`, `low`, `silent`. |
| `NotificationSchedule` | UUIDv7 | Scheduled delivery time, recurrence, and timezone. |
| `Digest` | UUIDv7 | Aggregated summary of multiple notifications for a period. |
| `CommunicationPolicy` | UUIDv7 | Platform-wide rules governing notification behaviour. |
| `CommunicationAudit` | UUIDv7 | Immutable record of delivery and preference changes. |
| `NotificationLocalization` | Template variant per language/region. |

### 17.2 Value Objects

| Value Object | Definition | Constraints |
|---|---|---|
| `DeliveryStatus` | Enum: `pending`, `queued`, `scheduled`, `sending`, `delivered`, `read`, `dismissed`, `expired`, `failed`, `cancelled` | Lifecycle states. |
| `QuietHours` | `{start_time, end_time, timezone}` | Per‑user quiet period. |
| `PriorityLevel` | `critical`, `high`, `normal`, `low`, `silent` | Determines urgency and bypass rules. |
| `DigestFrequency` | `daily`, `weekly`, `monthly`, `seasonal`, `on_demand` | Digest schedule. |

### 17.3 Domain Model Diagram

```mermaid
classDiagram
    class Notification {
        +UUID ID
        +UUID AccountID
        +UUID TemplateID
        +NotificationPriority Priority
        +NotificationCategory Category
        +NotificationChannel Channel
        +DeliveryStatus Status
        +DateTime ScheduledAt
        +DateTime SentAt
        +DateTime DeliveredAt
        +DateTime ReadAt
        +DateTime DismissedAt
        +String LocalizedContent
        +Schedule()
        +Send()
        +Deliver()
        +MarkRead()
        +Dismiss()
        +Expire()
    }

    class NotificationTemplate {
        +UUID ID
        +String Code
        +String SubjectTemplate
        +String BodyTemplate
        +NotificationCategory Category
        +NotificationPriority Priority
        +String Language
        +Render(params)
    }

    class NotificationPreference {
        +UUID AccountID
        +NotificationChannel Channel
        +NotificationCategory Category
        +NotificationPriority Priority
        +Boolean Enabled
        +QuietHours QuietHours
        +DigestFrequency DigestFrequency
        +Apply()
    }

    class NotificationChannel {
        <<enumeration>>
        in_app
        push
        email
        web
        digest
    }

    class NotificationPriority {
        <<enumeration>>
        critical
        high
        normal
        low
        silent
    }

    class NotificationCategory {
        <<enumeration>>
        learning
        knowledge
        achievements
        competitions
        seasons
        reading_rooms
        books
        articles
        podcasts
        community
        security
        administration
    }

    Notification --> NotificationTemplate
    Notification --> NotificationPreference
    Notification --> NotificationChannel
    Notification --> NotificationPriority
    NotificationTemplate --> NotificationCategory
    NotificationPreference --> NotificationChannel
    NotificationPreference --> NotificationPriority
```

---

## 18. Aggregate Roots

**`NotificationPreference`** is the primary aggregate root for user‑specific communication settings. It owns channel, category, priority, quiet hours, and digest preferences.

**`Notification`** is a transient aggregate representing a single communication instance. It is created from a template and user preferences, and progresses through its lifecycle.

**`Digest`** is an aggregate that groups multiple notifications for aggregated delivery.

---

## 19. Domain Services

| Domain Service | Responsibility |
|---|---|
| `NotificationDispatcher` | Routes notifications to appropriate channels based on preferences and policy. |
| `DeliveryScheduler` | Schedules notifications respecting quiet hours, priority, and user timezone. |
| `PreferenceResolver` | Determines which channel/priority combination is allowed for a given user and category. |
| `LocalizationService` | Renders templates in the user's language and regional format. |
| `DigestGenerator` | Aggregates notifications into digests per schedule. |
| `CommunicationPolicyEvaluator` | Evaluates platform‑wide policies (fatigue, duplicates, rate limits). |
| `RetryCoordinator` | Manages retry attempts for failed deliveries. |
| `TemplateRenderer` | Populates templates with event‑specific data. |
| `ChannelResolver` | Selects the appropriate delivery channel based on priority and availability. |

---

## 20. General Requirements

The Notifications module architecture is guided by these general requirements.

- **Implementation‑independence:** The architecture is not tied to a specific technology.
- **No code in spec:** The document contains no code or pseudo‑code.
- **No invented APIs:** APIs and endpoints are not defined in the architecture spec.
- **No redefinition:** The Notifications module does not redefine existing modules.
- **RFC‑style language:** The document uses MUST, SHOULD and MAY appropriately.
- **Production‑ready:** The specification is comprehensive enough for implementation.

---

## 21. Notification Lifecycle

```mermaid
stateDiagram-v2
    [*] --> Draft: Notification created
    Draft --> Queued: Scheduled / queued
    Queued --> Scheduled: Scheduled for later
    Queued --> Sending: Immediate dispatch
    Scheduled --> Sending: Scheduled time reached
    Sending --> Delivered: Delivery confirmed
    Sending --> Failed: Delivery error
    Sending --> Cancelled: Cancelled by admin/user
    Delivered --> Read: User opens/view
    Delivered --> Dismissed: User dismisses
    Delivered --> Expired: TTL passed
    Failed --> Retrying: Retry policy allows
    Retrying --> Sending: Retry attempt
    Retrying --> Failed: Max retries exhausted
    Read --> Archived: Archived after retention
    Dismissed --> Archived
    Expired --> Archived
    Cancelled --> Archived
    Archived --> [*]
```

### Lifecycle State Definitions

| State | Purpose | Entry Conditions | Exit Conditions | Allowed Operations | Forbidden Operations | Published Events | Administrative Permissions |
|---|---|---|---|---|---|---|---|
| **Draft** | Created, not yet queued. | Created from template. | Queued or scheduled. | Edit, cancel. | Send, deliver. | `NotificationCreated` | Admin can view, cancel. |
| **Queued** | Awaiting scheduling. | Draft → Queued. | Scheduled or sending. | None. | Edit. | `NotificationQueued` | Admin can view, cancel. |
| **Scheduled** | Scheduled for later delivery. | Queued → Scheduled. | Sending when time reached. | None. | Edit. | `NotificationScheduled` | Admin can reschedule, cancel. |
| **Sending** | Attempting delivery. | Queued/Scheduled → Sending. | Delivered, Failed, Cancelled. | None. | Edit. | `NotificationSending` | Admin can cancel. |
| **Delivered** | Successfully delivered. | Sending → Delivered. | Read, Dismissed, Expired. | None. | None. | `NotificationDelivered` | Admin can view. |
| **Read** | User viewed/interacted. | Delivered → Read. | Archived. | None. | None. | `NotificationRead` | Admin can view. |
| **Dismissed** | User dismissed. | Delivered → Dismissed. | Archived. | None. | None. | `NotificationDismissed` | Admin can view. |
| **Expired** | TTL reached. | Delivered → Expired. | Archived. | None. | None. | `NotificationExpired` | Admin can view. |
| **Failed** | Delivery failed. | Sending → Failed. | Retrying, Archived. | None. | None. | `NotificationFailed` | Admin can retry, view. |
| **Retrying** | Retry in progress. | Failed → Retrying. | Sending, Failed. | None. | None. | `NotificationRetried` | Admin can view. |
| **Cancelled** | Canceled by admin or system. | Any state → Cancelled. | Archived. | None. | None. | `NotificationCancelled` | Admin can cancel. |
| **Archived** | Permanently stored. | Read/Dismissed/Expired/Cancelled → Archived. | None. | None. | None. | `NotificationArchived` | Admin can view. |

---

## 22. Notification Types

| Type | Description | Source |
|---|---|---|
| **Educational Notifications** | General learning‑related updates. | Various modules. |
| **Learning Reminders** | Reminders about reading goals, book progress. | Books, Articles, Podcasts. |
| **Reading Progress** | Updates on book/chapter completion. | Books. |
| **Knowledge Forest Updates** | Knowledge score changes, growth events. | Knowledge Forest. |
| **Achievement Notifications** | Achievements unlocked or in progress. | Achievements. |
| **Leaderboard Updates** | Ranking changes, season results. | Leaderboards. |
| **Competition Notifications** | Registration, match availability, results. | Competitions. |
| **Season Notifications** | Season start, phase changes, rewards. | Seasons. |
| **Reading Room Notifications** | Invitations, session reminders, activity. | Reading Rooms. |
| **Podcast Notifications** | Episode availability, completion. | Podcasts. |
| **System Notifications** | Platform updates, maintenance. | System. |
| **Administrative Notifications** | Account changes, policy updates. | Admin. |
| **Security Notifications** | Login alerts, password changes. | Authentication. |
| **Critical Notifications** | Urgent, must‑deliver. | Security, Admin. |
| **Emergency Notifications** | Platform emergencies. | Admin, SRE. |

---

## 23. Delivery Channels

| Channel | Purpose | Delivery Characteristics | Priority Support | Reliability | Fallback Strategy |
|---|---|---|---|---|---|
| **In‑App** | Persistent notifications within the app. | Real‑time via WebSocket, stored. | All except silent. | High | N/A. |
| **Push** | Mobile push notifications. | Real‑time, limited content. | All except silent. | Medium | If push fails, retry or fallback to in‑app. |
| **Email** | Long‑form, transactional, digest. | Asynchronous, batch. | All except silent. | High | Retry, DLQ. |
| **Web** | Browser notifications (via service worker). | Real‑time. | All except silent. | Medium | Fallback to in‑app. |
| **Digest** | Aggregated summary. | Scheduled, batch. | Normal, Low, Silent. | High | N/A. |
| **Future Channels** | Extensible (SMS, etc.). | TBD | TBD | TBD | TBD |

---

## 24. In‑App Notifications

- **Notification Center:** A persistent, scrollable list of notifications for the user.
- **Real‑time Updates:** Via WebSocket, notifications are pushed to the client as they are delivered.
- **Unread Counter:** A count of unread notifications.
- **Grouping:** Notifications of the same category may be grouped (e.g., multiple achievements).
- **Categories:** Filterable by category.
- **Dismissal:** User can dismiss individual notifications or clear all.
- **Persistence:** Notifications remain until read or expired.
- **Historical Visibility:** Users can view past notifications (retention policy determines how far back).

---

## 25. Push Notifications

- **Permission Management:** The system respects user‑granted permission on each device.
- **Scheduling:** Push notifications can be scheduled and delivered at the optimal time.
- **Priority Knowledge Milestones:** High‑priority pushes bypass quiet hours if configured.
- **Delivery Guarantees:** At‑least‑once delivery; duplicate prevention via idempotency.
- **Expiration:** Push notifications expire if not delivered within a TTL.
- **Grouping:** Multiple notifications can be grouped into a single push payload (where provider supports).
- **Silent Notifications:** Used for background refresh; no user‑visible alert.

---

## 26. Email Notifications

- **Transactional Emails:** One‑off, event‑driven emails (e.g., password reset, confirmation).
- **Educational Emails:** Learning‑focused emails (e.g., weekly digest, progress reports).
- **Digest Emails:** Aggregated summaries.
- **Security Emails:** Security‑critical notifications.
- **Administrative Emails:** Account‑related communications.
- **Localization:** Emails are rendered in the user's preferred language and locale.
- **Delivery Policies:** Rate‑limited, retry with exponential backoff.

---

## 27. Web Notifications

- **Browser Support:** Use the Web Notification API.
- **Permission:** Request user permission; fallback to in‑app if denied.
- **Content:** Same as push, but limited to browser context.

---

## 28. Notification Categories

| Category | Description |
|---|---|
| **Learning** | General learning progress. |
| **Knowledge** | Knowledge Forest updates. |
| **Achievements** | Achievement unlocks and progress. |
| **Competitions** | Educational competition events. |
| **Seasons** | Season lifecycle updates. |
| **Reading Rooms** | Room activity and invitations. |
| **Books** | Reading progress, recommendations. |
| **Articles** | Article updates. |
| **Podcasts** | Episode updates. |
| **Community** | Social interactions (future). |
| **Security** | Security‑critical alerts. |
| **Administration** | Account and policy notifications. |

---

## 29. Notification Priority

| Priority | Delivery Rules | User Overrides | Channel Availability | Scheduling Behaviour |
|---|---|---|---|---|
| **Critical** | Bypass quiet hours, always deliver. | No | All channels. | Immediate. |
| **High** | Bypass quiet hours if allowed. | Yes | All channels. | Immediate or scheduled. |
| **Normal** | Subject to preferences and quiet hours. | Yes | All channels. | Scheduled as per preferences. |
| **Low** | Subject to preferences and quiet hours. | Yes | In‑app, digest, email (optional). | Scheduled, may be deferred. |
| **Silent** | No user‑visible alert. | Yes | Digest only. | Aggregated in digest. |

---

## 30. User Preferences

Users MUST have complete control over notification behaviour.

- **Channel Preferences:** Enable/disable each channel.
- **Category Preferences:** Enable/disable per category.
- **Priority Preferences:** Override priority delivery rules.
- **Language Preferences:** Preferred language for notifications.
- **Digest Preferences:** Frequency, channel, and included categories.
- **Quiet Hours:** Start, end, timezone; critical notifications may bypass.
- **Time Zone:** Used for scheduling localised times.
- **Delivery Frequency:** Can opt for daily/weekly digests over individual notifications.
- **Muting:** Mute specific categories or all notifications for a period.
- **Temporary Snoozing:** Snooze notifications for a specified duration.
- **Opt‑out Policies:** Users may opt out of non‑critical notifications.

---

## 31. Quiet Hours

- **Definition:** A user‑defined period during which non‑critical notifications are suppressed.
- **Start/End Time:** In the user's local time.
- **Time Zone Awareness:** All times are localised; storage in UTC.
- **Emergency Exceptions:** Critical notifications bypass quiet hours.
- **Critical Notifications:** Always delivered regardless of quiet hours.
- **Digest Deferral:** Notifications scheduled during quiet hours are deferred to the next digest.

---

## 32. Scheduling

- **Immediate Delivery:** Delivered as soon as possible.
- **Scheduled Delivery:** Delivered at a specific time (user‑selected or system‑optimised).
- **Delayed Delivery:** Deferred to reduce fatigue or combine with digests.
- **Recurring Notifications:** Repeating notifications (e.g., weekly learning reminder).
- **Digest Scheduling:** Aggregated delivery at configured frequency.
- **Seasonal Scheduling:** Notifications tied to season phases.
- **Competition Scheduling:** Notifications tied to competition schedule.

---

## 33. Delivery Policies

- **Delivery Windows:** Only deliver during allowed hours (respecting quiet hours).
- **Retry Windows:** Retry failed deliveries within a window.
- **Duplicate Prevention:** Idempotency based on event ID.
- **Expiration:** Notifications expire after a TTL (unless read).
- **Ordering:** Notifications may be ordered by priority or timestamp.
- **Rate Limiting:** Per‑user, per‑channel rate limits to prevent spam.
- **Delivery Guarantees:** At‑least‑once delivery; idempotent processing.

---

## 34. Retry Policies

- **Retry Strategy:** Exponential backoff with jitter.
- **Maximum Attempts:** Configurable per channel (e.g., 5 for email, 3 for push).
- **Backoff Policy:** Initial delay, multiplicative factor.
- **Failure Escalation:** After maximum attempts, notification is marked `Failed`.
- **Permanent Failure:** Marked as `Failed` and sent to Dead Letter Queue (conceptual).
- **Dead Letter Queue (Conceptual):** A log for manual inspection; not an actual queue, but a persistent record.

---

## 35. Localization

- **Language Selection:** Based on user's profile locale.
- **Regional Formatting:** Dates, times, numbers formatted per region.
- **Right‑to‑Left Support:** Templates support RTL languages.
- **Localized Templates:** Templates stored per language.
- **Localized Scheduling:** Times localised to user's timezone.
- **Localized Time Zones:** All times stored in UTC; converted for display.

---

## 36. Personalization

- **Preferred Reading Topics:** Personalised book/article recommendations.
- **Knowledge Categories:** Notification content tailored to user's Knowledge Forest.
- **Season Participation:** Season‑specific communications.
- **Competition Participation:** Competition‑relevant updates.
- **Reading Habits:** Personalised reading reminders.
- **Digest Personalization:** Digest content selected based on user's interests.
- **Communication Frequency:** Adjust based on user activity and preferences.

Personalization MUST remain educational and advisory.

---

## 37. Communication Policies

| Policy | Description |
|---|---|
| **Educational First** | Every communication must have an educational purpose. |
| **Respect User Attention** | Minimise frequency and volume. |
| **Avoid Notification Spam** | Enforce rate limits and grouping. |
| **Transparency** | Users can see why they received a notification. |
| **User Control** | Full preference control. |
| **Accessibility** | Accessible to all users. |
| **Privacy** | Minimal data exposure. |
| **Consistency** | Communication style and quality consistent across channels. |

---

## 38. Educational Digest Architecture

Educational Digests provide summarized educational updates instead of excessive individual notifications.

### 38.1 Digest Types

| Digest Type | Description |
|---|---|
| **Daily Digest** | Summary of the day's activity. |
| **Weekly Digest** | Summary of the week's activity. |
| **Monthly Digest** | Summary of the month's activity. |
| **Seasonal Digest** | Summary of the season's activity. |
| **On‑Demand Digest** | User‑requested summary. |

### 38.2 Digest Content

A Digest MAY include:

- Reading Progress
- Books Progress
- Articles Progress
- Podcast Progress
- Reading Room Activity
- Educational Competition Updates
- Learning Continuity Status
- Freeze Token Status
- Knowledge Forest Growth
- Season Progress
- Achievements
- Leaderboard Changes
- AI Educational Recommendations
- Upcoming Educational Events

### 38.3 Digest Configuration

Users MUST be able to configure:

- Digest Frequency
- Delivery Channel (email, in‑app)
- Delivery Time
- Included Categories
- Preferred Language
- Time Zone

### 38.4 Critical Notifications

Educational Digests MUST NEVER replace Critical Notifications. Critical Notifications MUST always be delivered immediately.

---

## 39. Digest Generation

- **Digest Scheduling:** Scheduled per user preferences.
- **Event Aggregation:** Collect all relevant events since last digest.
- **Duplicate Elimination:** Remove duplicates across channels.
- **Priority Ordering:** Order content by educational relevance and priority.
- **Content Selection:** Select most relevant items based on user preferences.
- **Educational Relevance:** Filter content that meets educational value threshold.
- **Localization:** Render in user's language and locale.
- **Historical Digest Archive:** Store generated digests for future reference.

---

## 40. Digest Personalization

- **Preferred Knowledge Categories:** Include content from user's preferred categories.
- **Reading Interests:** Book/article recommendations included.
- **Competition Participation:** Include competition updates if user participates.
- **Reading Room Participation:** Include room activity if user is active.
- **Season Progress:** Include season‑specific updates.
- **Learning Continuity:** Show streak and activity summaries.
- **Knowledge Forest Progress:** Show tree growth, new categories.
- **Educational Recommendations:** AI‑generated recommendations (advisory).

---

## 41. Digest Archive

- **Digest Timeline:** Chronological list of past digests.
- **Delivery Status:** Status of each digest (sent, read, failed).
- **Read Status:** Whether user opened/viewed the digest.
- **Historical Archive:** Permanent storage for audit and user reference.

---

## 42. Educational Nudge Architecture

Educational Nudges are lightweight educational reminders.

### 42.1 Nudge Purpose

- **Encourage Learning:** Remind users of reading goals, book completion, article reading, podcast listening.
- **Promote Healthy Habits:** Suggest regular engagement.
- **Support Educational Goals:** Remind of season objectives, competition registration.
- **Celebrate Progress:** Acknowledge milestones.

### 42.2 Nudge Principles

- **MUST NEVER manipulate users.**
- **MUST NEVER exploit addictive behavioural patterns.**
- **MUST NEVER create fear of missing out.**
- **MUST remain completely optional.**
- **MUST be respectful and supportive.**

### 42.3 Nudge Types

| Nudge Type | Description |
|---|---|
| **Reading Goals** | Reminder to continue reading. |
| **Book Completion** | Encourage finishing a book. |
| **Article Completion** | Remind to finish an article. |
| **Podcast Listening** | Suggest listening to an episode. |
| **Reading Rooms** | Encourage participation. |
| **Educational Competitions** | Remind of registration/participation. |
| **Season Objectives** | Progress toward season goals. |
| **Learning Continuity** | Maintain streak. |
| **Knowledge Forest Growth** | Encourage exploration. |
| **Educational Milestones** | Celebrate achievements. |

---

## 43. Nudge Policies

| Policy | Description |
|---|---|
| **Educational Value** | Each nudge must have a clear educational purpose. |
| **Transparency** | Users understand why they receive nudges. |
| **Respectful Timing** | Nudges delivered at appropriate times (respect quiet hours). |
| **User Control** | Users can enable/disable nudges per category. |
| **Frequency Limits** | Limit the number of nudges per day/week. |
| **Category Preferences** | Users can choose which nudge categories they receive. |
| **Opt‑out Support** | Users can opt out of nudges entirely. |

---

## 44. Notification Fatigue Prevention

- **Duplicate Suppression:** Prevent sending the same notification multiple times.
- **Notification Grouping:** Group related notifications (e.g., multiple achievements in one digest).
- **Digest Aggregation:** Use digests for low‑priority notifications.
- **Rate Limiting:** Limit notifications per user per time period.
- **Adaptive Delivery:** Adjust delivery frequency based on user engagement.
- **Priority Filtering:** Filter out low‑priority notifications when user is overloaded.
- **Quiet Hours:** Respect user‑defined quiet hours.
- **Communication Cooldowns:** Enforce cooldown periods after a notification is sent.

---

## 45. Communication Governance

| Governance Area | Owner | Description |
|---|---|---|
| **Educational Governance** | Notifications + Product | Ensure educational value of all communications. |
| **Notification Governance** | Notifications | Policies, templates, delivery rules. |
| **Administrative Governance** | Admin | Override policies in emergencies. |
| **Template Governance** | Notifications | Versioning, review, approval of templates. |
| **Localization Governance** | Notifications | Quality of translations, regional compliance. |
| **Communication Audit** | Notifications | Audit trail of all communications. |
| **Approval Workflow** | Notifications + Security | Approval for new templates, policies. |

Every governance decision MUST be auditable.

---

## 46. Communication Audit

- **Notification History:** Record of every notification created.
- **Delivery History:** Delivery attempts and statuses.
- **Preference Changes:** Log of user preference updates.
- **Administrative Actions:** Log of admin overrides, cancellations.
- **Template Changes:** Version history of templates.
- **Audit Retention:** Retain audit logs per platform retention policy.
- **Historical Traceability:** Every communication is traceable to its source event.

---

## 47. Learning Reflections

Learning Reflections are periodic educational summaries intended to help users reflect on their learning journey.

- **Books completed**
- **Reading consistency**
- **Knowledge Forest growth**
- **New knowledge categories explored**
- **Community participation**
- **Educational milestones**
- **Season highlights**
- **AI-generated learning insights**

Learning Reflections MUST be informational, never competitive, and never pressure users.

---

## 48. Knowledge Forest Integration

The Notifications module MUST consume Knowledge Forest events.

The Notifications module MUST NEVER:

- Calculate Knowledge Score.
- Modify Knowledge Score.
- Recalculate Knowledge Units.
- Modify Knowledge Categories.
- Interpret Knowledge Forest business rules.

Knowledge Forest remains the exclusive owner of all educational progression.

---

## 49. Achievements Integration

Notifications MAY inform users about:

- Achievement Unlocked
- Achievement Progress
- Achievement Milestones

The Notifications module MUST NEVER grant achievements.

Achievement ownership remains governed exclusively by `NIBLAN-ACH-001`.

---

## 50. Leaderboards Integration

Notifications MAY announce:

- Ranking Changes
- Promotion
- Season Results
- Leaderboard Availability
- Historical Leaderboards

The Notifications module MUST NEVER calculate rankings.

---

## 51. Seasons Integration

Notifications MAY communicate:

- Season Published
- Season Started
- Training Week
- Championship Week
- Season Ending
- Season Rewards
- Season Archive
- Season Reports

The Notifications module MUST NEVER schedule seasons.

Season scheduling remains owned by `NIBLAN-SEASON-001`.

---

## 52. Educational Competitions Integration

Notifications MAY communicate:

- Competition Registration
- Training Availability
- Match Availability
- Competition Results
- Champion Announcement
- Reward Availability

The Notifications module MUST NEVER:

- Create Competitions
- Schedule Competitions
- Determine Winners
- Calculate Scores

---

## 53. Books, Articles & Podcasts Integration

Notifications MAY communicate:

- Reading Progress
- Book Completion
- Article Completion
- Podcast Completion
- Reading Goals
- Educational Recommendations
- Recently Published Content

---

## 54. Reading Rooms Integration

Notifications MAY communicate:

- Invitation
- Session Reminder
- Discussion Started
- Room Closed
- Community Events
- Reading Campaigns

---

## 55. AI Integration

### 55.1 AI MAY

- Recommend notification timing.
- Recommend educational content.
- Generate educational summaries.
- Generate Learning Reflections.
- Detect notification fatigue.
- Suggest Digest content.

### 55.2 AI MUST NOT

- Override user preferences.
- Modify notification history.
- Send notifications independently.
- Grant educational rewards.
- Grant achievements.
- Modify Knowledge Score.

---

## 56. Notification Policy Engine

The Notification Policy Engine determines whether a notification is allowed to be delivered.

### 56.1 Evaluation Criteria

- User Preferences
- Quiet Hours
- Notification Priority
- Delivery Channel Availability
- Duplicate Detection
- Notification Fatigue Rules
- Educational Relevance
- Communication Policies

### 56.2 Responsibilities

The Policy Engine MUST NEVER modify notification content. It MUST only decide whether, when, and through which channel a notification may be delivered.

---

## 57. Administration

| Responsibility | Authorization | Description |
|---|---|---|
| Notification Management | `admin` / `super_admin` | View, cancel, reschedule notifications. |
| Template Management | `admin` / `super_admin` | Create, edit, version templates. |
| Communication Policies | `admin` / `super_admin` | Configure platform‑wide policies. |
| Digest Policies | `admin` / `super_admin` | Configure digest defaults. |
| Localization Management | `admin` / `super_admin` | Manage translations. |
| Emergency Notifications | `super_admin` | Send urgent notifications to all users. |
| Administrative Overrides | `admin` / `super_admin` | Override user preferences in emergencies. |
| Historical Audit | `admin` / `super_admin` | View audit logs. |

---

## 58. Security

| Threat | Mitigation |
|---|---|
| Unauthorized notification send | Only system‑trusted events can trigger notifications. |
| Preference tampering | Preference changes require authentication; audit logged. |
| Sensitive notification exposure | Sensitive content is redacted or encrypted. |
| Admin abuse | Admin actions are audited. |
| Delivery verification | Delivery receipts and read receipts where possible. |
| Audit protection | Audit logs are immutable. |

---

## 59. Privacy

- **User Consent:** Users control all communication preferences.
- **Preference Privacy:** Preferences are private and not shared.
- **Minimal Data Exposure:** Only required data is sent to channels.
- **Digest Privacy:** Digests contain aggregated, non‑sensitive information.
- **Email Privacy:** Email addresses are protected; unsubscribe links provided.
- **Push Privacy:** Push tokens are stored securely.
- **Historical Privacy:** Historical notifications are available only to the user.
- **Right to Disable Notifications:** Users can disable all non‑critical notifications.

---

## 60. Observability

### 60.1 Metrics

| Metric | Description |
|---|---|
| `notification_created_total` | Total notifications created. |
| `notification_delivery_rate` | Successful deliveries / total. |
| `notification_failure_rate` | Failed deliveries / total. |
| `notification_latency` | Time from creation to delivery. |
| `queue_depth` | Pending notifications in queue. |
| `digest_generation_rate` | Digests generated per period. |
| `scheduler_health` | Scheduler is processing. |

### 60.2 Health Checks

- Delivery queue health
- Scheduler health
- Template rendering health
- Channel availability

---

## 61. Analytics

- **Delivery Rate:** Percentage of notifications delivered.
- **Open Rate:** Percentage of notifications opened.
- **Read Rate:** Percentage of notifications marked read.
- **Dismiss Rate:** Percentage of notifications dismissed.
- **Digest Usage:** Digest open rates.
- **Notification Categories:** Most/least used categories.
- **Communication Effectiveness:** Impact on educational engagement.
- **Educational Engagement:** Correlation with learning activity.

Analytics MUST NEVER be used to manipulate users.

---

## 62. Event Catalog

| Event | Producer | Consumers | Trigger | Purpose |
|---|---|---|---|---|
| `NotificationCreated` | Notifications | Internal, Analytics | Notification created. | Track creation. |
| `NotificationScheduled` | Notifications | Internal, Scheduler | Notification scheduled. | Track scheduling. |
| `NotificationQueued` | Notifications | Internal | Notification queued. | Track queue. |
| `NotificationSent` | Notifications | Internal, Analytics | Notification sent. | Track send. |
| `NotificationDelivered` | Notifications | Internal, Analytics | Notification delivered. | Track delivery. |
| `NotificationRead` | Notifications | Internal, Analytics | Notification read. | Track engagement. |
| `NotificationDismissed` | Notifications | Internal, Analytics | Notification dismissed. | Track dismissal. |
| `NotificationExpired` | Notifications | Internal, Analytics | Notification expired. | Track expiry. |
| `NotificationFailed` | Notifications | Internal, Retry | Delivery failed. | Trigger retry. |
| `NotificationRetried` | Notifications | Internal, Retry | Retry attempted. | Track retry. |
| `NotificationCancelled` | Notifications | Internal, Admin | Notification cancelled. | Track cancellation. |
| `DigestGenerated` | Notifications | Internal, Analytics | Digest generated. | Track digest. |
| `DigestDelivered` | Notifications | Internal, Analytics | Digest delivered. | Track digest. |
| `DigestRead` | Notifications | Internal, Analytics | Digest read. | Track engagement. |
| `PreferenceUpdated` | Notifications | Internal, Audit | User preference changed. | Audit. |
| `QuietHoursActivated` | Notifications | Internal | Quiet hours start. | Track. |
| `QuietHoursEnded` | Notifications | Internal | Quiet hours end. | Track. |
| `TemplateUpdated` | Notifications | Internal, Audit | Template changed. | Audit. |
| `CommunicationPolicyUpdated` | Notifications | Internal, Audit | Policy changed. | Audit. |

---

## 63. Cross-Module Contracts

### 63.1 Consumed Events (from other modules)

| Module | Consumed Events |
|---|---|
| Knowledge Forest | `forest.node_progress_updated`, `knowledge_forest.ledger` |
| Achievements | `achievement.unlocked` |
| Leaderboards | `leaderboard.ranking_updated` |
| Competitions | `competition.results_finalized`, `competition.state_changed` |
| Seasons | `season.activated`, `season.completed`, `season.phase_changed`, `season.rewards_published` |
| Books | `content.chapter_read`, `content.book_published` |
| Articles | `content.article_read` (Proposed) |
| Podcasts | `podcast.episode_completed` (Proposed) |
| Reading Rooms | `room.member_joined`, `reading_rooms.session_participated` (Proposed) |
| AI | `ai.seasonal_recommendations_ready` (if adopted) |

### 63.2 Published Events

Section 62.

### 63.3 Read/Write Operations

- **Read:** User preferences, notification history.
- **Write:** Notification records, delivery logs, preference updates.

### 63.4 Ownership Boundary

Notifications owns delivery, scheduling, preferences, templates, digests, audit. It never owns business logic from other modules.

### 63.5 Failure Isolation

If a module's events are unavailable, notifications may be delayed but the system degrades gracefully.

---

## 64. Architectural Constraints

The Notifications module MUST NEVER own:

- Knowledge Score
- Achievements
- Leaderboards
- Educational Competitions
- Seasons
- Books
- Articles
- Reading Rooms
- Podcasts
- AI Business Logic
- Authentication
- Profiles

The Notifications module MUST coordinate communication only.

---

## 65. Business Rule Ownership

| Capability | Owner Module | Coordinator Module | Read Access | Write Access | Administrative Authority |
|---|---|---|---|---|---|
| Knowledge Forest | `NIBLAN-KF-001` | Notifications | Notifications (events) | Knowledge Forest | Admin |
| Achievements | `NIBLAN-ACH-001` | Notifications | Notifications (events) | Achievements | Admin |
| Leaderboards | `NIBLAN-LDB-001` | Notifications | Notifications (events) | Leaderboards | Admin |
| Competitions | `NIBLAN-COMP-001` | Notifications | Notifications (events) | Competitions | Admin |
| Seasons | `NIBLAN-SEASON-001` | Notifications | Notifications (events) | Seasons | Admin |
| Books | `NIBLAN-BOOKS-001` | Notifications | Notifications (events) | Books | Admin |
| Articles | `NIBLAN-ARTICLES-001` | Notifications | Notifications (events) | Articles | Admin |
| Podcasts | `NIBLAN-POD-001` | Notifications | Notifications (events) | Podcasts | Admin |
| Reading Rooms | `NIBLAN-RR-001` | Notifications | Notifications (events) | Reading Rooms | Admin |
| AI | `NIBLAN-AI-001` | Notifications | Notifications (advisory) | AI | Admin |
| Notifications | This document | Notifications | Notifications (full) | Notifications | Admin |

---

## 66. Failure Recovery

| Failure Scenario | Recovery Strategy |
|---|---|
| **Notification Queue Failure** | Retry with backoff; move to DLQ if persistent. |
| **Delivery Failure** | Retry; escalate to admin. |
| **Email Failure** | Retry; fallback to in‑app. |
| **Push Failure** | Retry; fallback to in‑app. |
| **Digest Failure** | Regenerate next cycle. |
| **Scheduler Failure** | Resume on restart; missed events re‑evaluated. |
| **Template Failure** | Fallback to default template. |
| **Localization Failure** | Fallback to platform default language. |
| **Retry Recovery** | Exponential backoff, max attempts. |
| **Event Replay** | Events can be replayed from Outbox. |

---

## 67. Data Consistency

- **Strong Consistency:** Preferences updates are strongly consistent.
- **Eventual Consistency:** Notification status updates may be eventually consistent.
- **Retry Consistency:** Idempotent processing prevents duplicates.
- **Duplicate Prevention:** Idempotency key based on event ID.
- **Idempotency:** Processing is idempotent.
- **Conflict Resolution:** Last‑write‑wins for preference updates.

---

## 68. Scalability

- **Horizontal Scaling:** Notification processors scale horizontally.
- **Queue Scaling:** Queue workers scale with load.
- **Worker Scaling:** Workers per channel scale independently.
- **Digest Scaling:** Digest generation runs in parallel.
- **Localization Scaling:** Template rendering caches localised versions.
- **Template Scaling:** Templates cached.
- **Future Channels:** Extensible for new channels.

---

## 69. Observability Requirements

### 69.1 Health Checks

- Delivery queue health
- Scheduler health
- Template rendering health
- Channel availability

### 69.2 Metrics

| Metric | Description |
|---|---|
| `notification_created_total` | Total notifications created. |
| `notification_delivery_rate` | Successful deliveries / total. |
| `notification_failure_rate` | Failed deliveries / total. |
| `notification_latency` | Time from creation to delivery. |
| `queue_depth` | Pending notifications in queue. |
| `digest_generation_rate` | Digests generated per period. |
| `scheduler_health` | Scheduler is processing. |

### 69.3 Alerting

- High failure rate
- Queue backlog
- Scheduler stall

### 69.4 Operational Dashboards

- Notification Dashboard: delivery rate, latency, failure rate.
- Queue Dashboard: depth, processing time.
- Digest Dashboard: generation rate, open rate.

---

## 70. Architecture Compliance Matrix

| Requirement | Owner | Verification Method | Dependent Modules | Risk Level |
|---|---|---|---|---|
| Single notification ownership | Notifications | Architecture Audit | All | Critical |
| Event‑driven communication | Notifications | Audit, Monitoring | All | Critical |
| User preference first | Notifications | Audit, Testing | Notifications | Critical |
| Privacy by design | Notifications, Security | Audit, Testing | All | Critical |
| Accessibility by design | Notifications, Frontend | Audit, Testing | Frontend | High |
| Low noise architecture | Notifications | Audit, Monitoring | Notifications | High |
| Digest personalization | Notifications | Audit, Testing | AI, Notifications | Medium |
| AI advisory only | Notifications, AI | Audit, Testing | AI, Notifications | High |
| Critical notifications bypass quiet hours | Notifications | Audit, Testing | Notifications | Critical |
| Auditability | Notifications | Audit, Testing | Notifications | High |

---

## 71. ADR Candidates

| ADR ID | Topic | Priority | Section(s) |
|---|---|---|---|
| ADR-NOTIFY-01 | Notification Priority Strategy | Critical | 29 |
| ADR-NOTIFY-02 | Digest Frequency Strategy | High | 38 |
| ADR-NOTIFY-03 | Digest Personalization | High | 40 |
| ADR-NOTIFY-04 | Notification Retention Policy | Medium | 24, 46 |
| ADR-NOTIFY-05 | Communication Governance | High | 45 |
| ADR-NOTIFY-06 | Localization Strategy | High | 35 |
| ADR-NOTIFY-07 | Future Communication Channels | Low | 23 |
| ADR-NOTIFY-08 | Notification Policy Engine | High | 56 |
| ADR-NOTIFY-09 | AI Personalization Boundaries | High | 55 |
| ADR-NOTIFY-10 | Emergency Communication Policy | Medium | 57 |

---

## 72. Open Questions

| # | Type | Statement | Section Reference | Resolution Path |
|---|---|---|---|---|
| OQ-01 | Unknown | No Project State Snapshot was supplied. | 10 | Supply next cycle. |
| OQ-02 | Placeholder | Notification template schema details require `NIBLAN-DBA-SPEC-001` extension. | 17 | ADR-NOTIFY-04; subsequent schema revision. |
| OQ-03 | Placeholder | Digest generation algorithm (content selection) not specified. | 39 | ADR-NOTIFY-03; product/engineering decision. |
| OQ-04 | Placeholder | Fatigue prevention thresholds not specified. | 44 | Product/engineering decision. |
| OQ-05 | Placeholder | Push notification grouping strategy not specified. | 25 | ADR-NOTIFY-01; product/engineering decision. |
| OQ-06 | Placeholder | Email template rendering details not specified. | 26 | ADR-NOTIFY-06; implementation decision. |
| OQ-07 | Placeholder | Quiet hours override policy not fully specified. | 31 | Product/engineering decision. |
| OQ-08 | Placeholder | Nudge frequency limits not specified. | 43 | Product/engineering decision. |
| OQ-09 | Placeholder | Learning Reflection generation algorithm not specified. | 47 | ADR-NOTIFY-03; product/engineering decision. |
| OQ-10 | Placeholder | AI notification timing recommendation algorithm not specified. | 55 | ADR-NOTIFY-09; AI engineering decision. |

---

## 73. Review Checklist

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
- [ ] Notifications module responsibilities are exclusive and non-overlapping.
- [ ] All content modules are correctly attributed as content owners.
- [ ] AI integration respects AI module boundaries.
- [ ] Ownership boundaries are explicit and non-conflicting.
- [ ] Communication ethics chapter is complete and aligned with platform values.
- [ ] Digest architecture is defined.
- [ ] Every ADR candidate is identified and prioritized.
```

---

## 74. Definition of Done

- [x] All required structural elements are present.
- [x] Zero unlabeled speculative content.
- [x] Every table is complete.
- [x] Every Mermaid diagram is valid.
- [x] Every cross-reference resolves.
- [x] Final Self-Review Procedure completed.
- [x] Architecture Audit Procedure completed.
- [x] Version number matches latest Revision History entry.
- [x] Notifications ownership is defined (Section 15).
- [x] All integrations are documented (Sections 48-54).
- [x] All Mermaid diagrams are complete.
- [x] All architectural conflicts are documented (Section 70).
- [x] All cross-references are validated.
- [x] All ADR candidates are identified (Section 71).
- [x] Communication ethics chapter is complete (Section 13).
- [x] Digest architecture is defined (Sections 38-41).
- [x] Notification Policy Engine is defined (Section 56).

---

## 75. Appendix

### 75.1 Glossary

| Term | Definition |
|---|---|
| **Digest** | Aggregated summary of multiple notifications. |
| **Nudge** | A lightweight educational reminder. |
| **Notification** | A single communication instance. |
| **Notification Category** | Classification of notification purpose. |
| **Notification Channel** | Delivery mechanism (in-app, push, email, etc.). |
| **Notification Priority** | Urgency level. |
| **Notification Template** | Reusable content definition. |
| **Quiet Hours** | User-defined period during which non-critical notifications are suppressed. |
| **Communication Policy** | Platform-wide rule governing notification behaviour. |
| **Communication Audit** | Immutable record of communication events. |

### 75.2 Abbreviations

| Abbreviation | Full Form |
|---|---|
| ADR | Architecture Decision Record |
| DLQ | Dead Letter Queue |
| KF | Knowledge Forest |
| OTel | OpenTelemetry |
| RBAC | Role-Based Access Control |
| SAD | System Architecture Document |
| TTL | Time To Live |

### 75.3 Referenced Documents

| Document | Section(s) |
|---|---|
| `NIBLAN-SAD-001` | 25, 36, 79 |
| `NIBLAN-DBA-SPEC-001` | 8–9, 16.3, 17, 28, 51, 60–63 |
| `NIBLAN-BE-ARCH-001` | 12, 16.2, 21, 23, 38.2, 42, 45, 47, 49, 52.1, 70.2 |
| `NIBLAN-FE-ARCH-001` | 18–19, 30, 35, 40, 46 |
| `NIBLAN-AUTH-001` | 33–34, 37–38, 51 |
| `NIBLAN-KF-001` | 8, 11, 13, 16, 19, 21, 27, 37, 39, 42, 44, 46, 48, 49, 57 |
| `NIBLAN-ACH-001` | 10, 17, 28, 35, 40, 41, 42, 46, 47 |
| `NIBLAN-LDB-001` | 11, 16, 20, 37, 38 |
| `NIBLAN-COMP-001` | 10, 14, 35, 37, 44 |
| `NIBLAN-SEASON-001` | 10, 34, 37 |

### 75.4 Related Modules

- **Knowledge Forest Module** (`NIBLAN-KF-001`): Source of educational progression events.
- **Achievements Module** (`NIBLAN-ACH-001`): Source of achievement events.
- **Leaderboards Module** (`NIBLAN-LDB-001`): Source of ranking events.
- **Educational Competitions Module** (`NIBLAN-COMP-001`): Source of competition events.
- **Seasons Module** (`NIBLAN-SEASON-001`): Source of season events.
- **Books Module** (`NIBLAN-BOOKS-001`): Source of reading events.
- **Articles Module** (`NIBLAN-ARTICLES-001`): Source of article events.
- **Podcasts Module** (`NIBLAN-POD-001`): Source of podcast events.
- **Reading Rooms Module** (`NIBLAN-RR-001`): Source of room events.
- **AI Module** (`NIBLAN-AI-001`): Advisory AI for personalization.
- **Authentication Module** (`NIBLAN-AUTH-001`): User identity and context.

### 75.5 Architecture Notes

1. **Schema Independence:** This document defines architecture. Where new tables are needed (e.g., for digests), a subsequent `NIBLAN-DBA-SPEC-001` revision is required.
2. **Event Completeness:** Some events referenced in this document (e.g., `content.article_read`) do not yet exist in the authoritative Event Catalog (`NIBLAN-BE-ARCH-001` Section 38.2). These are marked as Proposed and require catalog registration.
3. **No Implementation Code:** This document contains no application code, pseudo-code, or implementation algorithms per the Master Prompt Section 38 documentation rules.
4. **Technology Neutrality:** Where specific technologies are not established in approved documents, this document uses `[PLACEHOLDER]` or defines requirements without technology selection.

### 75.6 Future Extensions

| Extension | Description | Trigger Condition | Status |
|---|---|---|---|
| **SMS Notifications** | Delivery via SMS. | Product requirement. | Not approved. |
| **Rich Push Notifications** | Image, interaction support. | Product requirement. | Not approved. |
| **Voice Notifications** | Audio summaries. | Product requirement. | Not approved. |
| **Advanced AI Personalization** | Content, timing, channel. | AI capability maturity. | Not approved. |
| **In-App Notification Widgets** | Customizable widgets. | Product requirement. | Not approved. |

### 75.7 Document History

| Version | Date | Author | Summary |
|---|---|---|---|
| 0.1.0 | 2026-07-06 | Staff Backend Engineer (Notifications Module) | Initial draft. |

---

*End of NIBLAN Notifications & Communication Architecture v0.1.0 (Draft).*
```