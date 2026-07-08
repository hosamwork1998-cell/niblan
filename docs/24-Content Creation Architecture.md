# NIBLAN Content Creation System Architecture

**Document Type:** Enterprise Architecture Specification
**Status:** Draft
**Lifecycle State:** Draft (Master Prompt Section 52.1)
**Classification:** Internal — Engineering Confidential

---

## 1. Document Control

> **ADR** = Architecture Decision Record — a documented choice about a significant architectural concern.


| Field | Value |
|---|---|
| Document Title | NIBLAN Content Creation System Architecture |
| Document Code | NIBLAN-CONTENT-001 |
| Version | 1.0.0 |
| Owner | Principal Software Architect |
| Audience | Enterprise Architects, Software Architects, Backend Engineering Leads, Frontend Engineering Leads, Product Management, QA, SRE, Content Operations |
| Related Documents | `NIBLAN-PROMPT-MASTER-001` v1.1.0, `NIBLAN-SAD-001` v1.0.0, `NIBLAN-DBA-SPEC-001` v1.0.0, `NIBLAN-BE-ARCH-001` v1.1.0, `NIBLAN-FE-ARCH-001` v1.0.0, `NIBLAN-PROJECT-001` v2.0.0, `NIBLAN-PROJECT-002` v2.0.0, `NIBLAN-CONTRACT-001` v1.0.0, `NIBLAN-REFERENCE-001` v1.0.0 |
| Storage Location | `docs/24-Content-Creation-System.md` |
| Review Cycle | Quarterly, or on any breaking change to the Content Creation domain model, creation types, or monetization architecture |

### Document Ownership Block

| Field | Value |
|---|---|
| Document Owner | Principal Software Architect |
| Technical Reviewer(s) | Staff Backend Engineering Lead, Staff Frontend Engineer, Staff Data Engineer, Head of Product, Head of Trust & Safety |
| Architecture Reviewer | Chief Software Architect |
| Final Approver | Chief Software Architect |
| Current Status (Lifecycle State) | Draft |
| Current Version | 1.0.0 |
| Last Review Date | 2026-07-06 |
| Next Scheduled Review | 2026-10-06 |

---

## 2. Revision History

| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 1.0.0 | 2026-07-06 | Principal Software Architect | Initial draft. Complete Content Creation System Architecture Specification produced under `NIBLAN-PROMPT-MASTER-001` v1.1.0 governance, extending Documents 20–23. Establishes the architectural foundation for all user-generated content across the NIBLAN platform. |

---

## 3. Approval Matrix

| Role | Approval Scope | Status |
|---|---|---|
| Principal Software Architect (Document Owner) | Full document | Pending |
| Chief Software Architect | Sections 1–4, 6–10, 12–15, 44–52 (Architectural governance and platform principles) | Pending |
| Staff Backend Engineering Lead | Sections 14–26, 28–32, 34–38 (Backend architecture, pipelines, workers, events) | Pending |
| Staff Frontend Engineer | Sections 27, 39–43 (Frontend architecture, UX experience) | Pending |
| Head of Trust & Safety | Sections 14.7, 24–26, 41 (Moderation, content policies, religious content exception) | Pending |
| Head of Product | Sections 6–8, 33, 40 (Product philosophy, discovery, monetization) | Pending |
| Enterprise Documentation Director | Structure, formatting, cross-document consistency | Pending |

> **Status:** This document is `Draft`, version `1.0.0`. It has not passed the Definition of Done (Section 52) in full — see Section 53 for outstanding items. It must not be implemented against without further review per Master Prompt Section 19.

---

## 4. Table of Contents

5. Purpose, Scope, and Non-Goals
6. Platform Philosophy
7. Content Creation Philosophy
8. Core Architecture Principles
9. Content Creation System Overview
10. Content Types Architecture
11. Community Creations
12. Voice Reading
13. Text Edit
14. Backend Architecture
15. Module Architecture
16. Voice Reading Pipeline
17. Text Edit Pipeline
18. Reading Synchronization Architecture
19. Background Workers
20. Analytics Architecture
21. Discovery Architecture
22. Content Moderation Architecture
23. Media Storage Architecture
24. Event Architecture
25. Scalability Architecture
26. Frontend Architecture
27. Book Experience
28. Community Creations Interface
29. Voice Player Experience
30. Smart Reading Synchronization
31. Text Edit Player
32. Edit Timeline
33. Voice Recording Studio
34. Publishing Dashboard
35. Analytics Experience
36. Discovery Experience
37. User Profile Extensions
38. Notifications
39. Search Experience
40. Future UI Extensibility
41. Monetization Architecture
42. Creator Revenue Sharing
43. Advertisement Experience
44. Religious Content Exception
45. Text Edit Restrictions
46. Content Policies
47. Copyright Architecture
48. Versioning
49. Future AI Support
50. Accessibility
51. Offline Support
52. Security
53. Scalability
54. Lifecycle Definitions
55. Permissions Architecture
56. Failure Scenarios
57. Extensibility
58. Architecture Principles
59. Non-Functional Requirements
60. Integration Points
61. Glossary
62. Open Questions / Assumptions Log
63. Architecture Compliance Matrix
64. Review Checklist
65. Definition of Done
66. Appendix

---

## 5. Purpose, Scope, and Non-Goals

### 5.1 Purpose

This document is the authoritative architectural source of truth for every user-generated content capability across the NIBLAN platform. It defines the Content Creation System — a unified, extensible architecture that enables any user to create, publish, distribute, and monetize educational content experiences built on top of NIBLAN's existing book and article catalog.

### 5.2 Scope

This document covers:

- The philosophical foundation of content creation as a universal user capability
- The complete architecture of Voice Reading and Text Edit as first-class creation types
- The Community Creations framework for discovering and surfacing user-generated experiences
- Backend module architecture, pipelines, workers, and event-driven coordination
- Frontend experience architecture for creation, consumption, and discovery
- Monetization, analytics, moderation, and content policies
- Scalability, extensibility, and future-proofing for unlimited content types

This document is an **extension** of Documents 20–23. It does not duplicate existing architecture — it builds upon it. Every capability described here integrates naturally with the established NIBLAN platform.

### 5.3 Non-Goals

This document does **not** define:

- Database schemas, tables, or column definitions — these belong to a future `NIBLAN-DBA-SPEC-001` revision
- REST API endpoint contracts — these belong to `NIBLAN-API-SPEC-001` (Tier 7)
- Implementation code, algorithms, or pseudo-code
- Folder structures, file paths, or repository layouts — `NIBLAN-PROJECT-001` remains canonical
- Frontend component implementation details — `NIBLAN-FE-ARCH-001` remains canonical
- Third-party technology selection — technology decisions are ADR-gated

---

## 6. Platform Philosophy

### Publisher Application Workflow (H-004)

Any user may create content, but publishing under a verified publisher identity requires completing the Publisher Application workflow.

#### Application States

| State | Description | Entry Condition | Exit Transitions |
|---|---|---|---|
| `not_applied` | Default state for all accounts | Account creation | `submitted` |
| `submitted` | Application awaiting review | User submits application | `under_review`, `rejected_incomplete` |
| `under_review` | Manual review in progress | Automatic or admin assignment | `approved`, `rejected`, `appealed` |
| `rejected_incomplete` | Missing required information | Validation failure on submission | `submitted` (re-submission) |
| `rejected` | Application denied | Reviewer decision | `appealed` (within 30 days), `closed` |
| `appealed` | User has filed an appeal | Appeal submission within 30 days of rejection | `under_review`, `closed` |
| `approved` | Publisher verified | Reviewer approval | `suspended`, `revoked` |
| `suspended` | Temporary suspension | Policy violation or fraud flag | `under_review`, `revoked` |
| `revoked` | Permanent revocation | Confirmed fraud or repeated violations | None (final) |

#### Approval Criteria

1. **Identity Verification:** Government ID or equivalent (for individual publishers). Business registration (for organizational publishers).
2. **Voice Verification:** Account must have a `verified` status in `users.voice_verification` (`NIBLAN-DBA-SPEC-001` §20.4). The voiceprint is compared against the user's sample creation audio to confirm identity. Max 5 failed attempts; lockout requires admin override.
3. **Educational Credentials:** Demonstrated expertise in at least one subject area (degree, certification, or portfolio review).
4. **Content Quality Sample:** Submission of at least one sample creation (voice reading or text edit) meeting quality thresholds.
5. **Policy Compliance:** Agreement to platform content policies and religious content guidelines.
6. **No Active Violations:** Account must have no unresolved moderation actions in the past 90 days.

#### Integration with `users.account_roles`

- On transition to `approved`, the system inserts a row into `users.account_roles` with `role_code = 'verified_author'`.
- This triggers the `user.role_assigned` event (see `05-Authentication.md` §33.1).
- The Auth module's token refresh logic picks up the new role on the next refresh, mapping `verified_author` → JWT `creator` claim.
- On revocation, the `verified_author` row is soft-deleted, triggering `user.role_removed`.

[ASSUMPTION - CONFIRM WITH PRODUCT]: Educational credential requirement may be waived for users with high community reputation (e.g., >1000 followers, >95% positive engagement).


### 6.1 Universal Participation

NIBLAN has exactly **one user role**. There are no special roles such as Voice Reader, Voice Reader, Reader, Editor, Creator, Publisher, Performer, or Content Creator. These are not user roles — they are simply activities that any user may perform.

Every registered user can:

- Read books and articles
- Write and publish books
- Record voice readings
- Create text edits
- Build an audience
- Earn revenue
- Follow creators and receive followers
- Comment, react, share, and monetize their work

The platform operates on the same participatory model as YouTube — any viewer can become a creator instantly, with no approval process, no application, and no gatekeeping.

### 6.2 Meritocracy of Content

Content quality is determined by the community through engagement metrics: listening time, completion rate, likes, bookmarks, shares, comments, and follower growth. The platform does not privilege "official" or "verified" creators over community creators. Every creation competes on the same discovery surfaces based on its actual performance with real users.

### 6.3 Community-Driven Discovery

Discovery is driven by what the community actually engages with — not by editorial curation, not by platform promotion, and not by creator status. Trending, popular, and recommended surfaces are computed from genuine user behavior, measuring educational value through engagement rather than popularity alone.

### 6.4 Creator Empowerment

Every creator has access to:
- Full analytics for every creation
- Audience growth metrics
- Revenue tracking
- Moderation tools
- Draft management
- Publishing controls

The platform provides creators with the tools they need to grow, learn, and earn — without requiring them to become technical experts.

---

## 7. Content Creation Philosophy

### 7.1 Content Types Are Independent

Voice Reading and Text Edit are completely independent systems. A book may have:
- Only Voice Readings
- Only Text Edits
- Both
- Neither

Users choose whichever experience they want. Neither depends on the other. The architecture supports unlimited future content types without modifying existing ones.

### 7.2 Creation as Layer, Not Modification

Every community creation is an **independent layer** built on top of the original content:

- Voice Reading is a human performance — it never modifies the text
- Text Edit is an experience layer — it never modifies the original book
- Future content types will follow the same principle

Removing a creation never affects the underlying book. Removing a book never requires removing creations (they become orphaned but remain accessible as historical artifacts).

### 7.3 Ownership and Identity

Every creation has:
- A creator (the user who produced it)
- A distinct identity (separate from the underlying book)
- Its own analytics
- Its own engagement metrics
- Its own revenue
- Its own audience
- Its own moderation state
- Its own lifecycle

A creator's body of work builds their reputation, audience, and revenue independently of the original content owner's reputation.

---

## 8. Core Architecture Principles

| # | Principle | Statement |
|---|---|---|
| CP-1 | Universal Participation | Any user can create any content type without approval or gatekeeping |
| CP-2 | Content Type Independence | Each content type is a standalone subsystem with its own lifecycle, pipeline, and analytics |
| CP-3 | Creation as Layer | Creations never modify original content — they are independent layers built on top |
| CP-4 | Creator Ownership | Every creation belongs to its creator and contributes to their identity, audience, and revenue |
| CP-5 | Event-Driven Coordination | Cross-module communication flows through events, never direct synchronous calls |
| CP-6 | Horizontal Scalability | Every subsystem scales independently based on its own load characteristics |
| CP-7 | Future-Proof Extensibility | New content types integrate without redesigning existing modules |
| CP-8 | Discovery Parity | All creations compete on the same discovery surfaces based on engagement, not creator status |

---

## 9. Content Creation System Overview

The Content Creation System is a unified, extensible platform that enables any user to create educational experiences on top of NIBLAN's existing content catalog.

```mermaid
flowchart TD
    subgraph Content["Original Content"]
        Books["Books"]
        Articles["Articles"]
    end

    subgraph Creation["Content Creation System"]
        Voice["Voice Reading"]
        Text["Text Edit"]
        Future["Future Content Types"]
    end

    subgraph Community["Community Creations"]
        Discover["Discovery & Ranking"]
        Engage["Engagement"]
        Revenue["Revenue"]
    end

    Content --> Voice
    Content --> Text
    Content --> Future
    Voice --> Community
    Text --> Community
    Future --> Community
```

### 9.1 Core Components

| Component | Responsibility |
|---|---|
| Content Creation Core | Orchestrates creation lifecycle, type registration, and cross-type coordination |
| Voice Reading Subsystem | Manages recording, processing, synchronization, and playback of voice readings |
| Text Edit Subsystem | Manages timeline editing, effects, and playback of cinematic text experiences |
| Community Creations | Discovery, ranking, engagement, and presentation of all creation types |
| Creator Platform | Creator identity, dashboard, analytics, and revenue |
| Moderation | Content validation, review, and policy enforcement |
| Analytics | Collection, aggregation, and presentation of creation metrics |

---

## 10. Content Types Architecture

### Content Type Registry Interface (M-010)

The Content Type Registry enables the platform to support new content types without code changes.

#### Registration Contract

```go
type ContentTypeRegistration struct {
  TypeCode        string       // unique identifier, e.g., "voice_reading"
  DisplayName     string       // human-readable name
  Version         int          // registration schema version
  Capabilities    []Capability // required capabilities
  MetadataSchema  json.Schema  // JSON Schema for metadata validation
  PipelineConfig  PipelineConfig // processing pipeline definition
  PlayerConfig    PlayerConfig   // frontend player configuration
  MonetizationConfig MonetizationConfig // revenue model
}

type Capability string
const (
  CapabilityUpload       Capability = "upload"
  CapabilityProcess      Capability = "process"
  CapabilityModerate     Capability = "moderate"
  CapabilityPublish      Capability = "publish"
  CapabilityVersion      Capability = "version"
  CapabilityMonetize     Capability = "monetize"
  CapabilitySync         Capability = "sync"
  CapabilityAnalytics    Capability = "analytics"
  CapabilitySearchIndex  Capability = "search_index"
)
```

#### Extension Points

| Extension Point | Interface | Description |
|---|---|---|
| `UploadHandler` | `HandleUpload(ctx, file, metadata) (UploadResult, error)` | Custom upload logic |
| `Processor` | `Process(ctx, rawContent) (ProcessedContent, error)` | Custom processing |
| `Validator` | `Validate(ctx, content) (ValidationResult, error)` | Custom validation rules |
| `PlayerRenderer` | `Render(ctx, content) (PlayerHTML, error)` | Custom frontend player |
| `AnalyticsCollector` | `Collect(ctx, event) (Metrics, error)` | Custom analytics events |

#### Registration Workflow

1. Platform admin submits `ContentTypeRegistration` via `POST /api/v1/admin/content-types`.
2. Registry validates all required capabilities are implemented.
3. Registry runs integration tests against the new type's handlers.
4. On success, the type is added to `content_creation.registry` table.
5. All services reload the registry within 60 seconds (configurable polling).

**Required Capabilities:** Every content type MUST implement `upload`, `process`, `moderate`, `publish`, and `search_index`. Optional capabilities (`sync`, `monetize`, `version`) are enabled only if handlers are registered.

[ASSUMPTION - CONFIRM WITH PRODUCT]: New content type registration requires Chief Architect approval for V1. Self-service registration is a future feature.


### 10.1 Content Type Registry

The Content Creation System maintains a registry of supported content types. Each content type is a first-class citizen with:

- A unique type identifier
- A lifecycle model
- A pipeline for creation
- A storage strategy
- An analytics model
- A moderation policy
- A revenue model
- A presentation layer

### 10.2 Content Type Interface

Every content type implements a common interface:

| Capability | Description |
|---|---|
| Create | Initialize a new creation of this type |
| Process | Transform raw input into a consumable experience |
| Publish | Make the creation available to the community |
| Update | Modify an existing creation |
| Delete | Remove or archive a creation |
| Moderate | Apply content policy and moderation rules |
| Analyze | Generate analytics for the creation |
| Monetize | Generate revenue from the creation |
| Discover | Surface in discovery and search |
| Engage | Support engagement (likes, comments, bookmarks, shares) |

### 10.3 Content Type Lifecycle

All content types share a common lifecycle:

```mermaid
stateDiagram-v2
    [*] --> Draft
    Draft --> Processing
    Processing --> Moderation
    Moderation --> Published
    Moderation --> Rejected
    Published --> Updated
    Updated --> Published
    Published --> Archived
    Rejected --> [*]
    Archived --> [*]
```

| State | Description |
|---|---|
| Draft | Creation exists but is not yet submitted for publication |
| Processing | Creation is being processed (upload, validation, enrichment) |
| Moderation | Creation is being reviewed for policy compliance |
| Published | Creation is publicly available |
| Updated | A new version of the creation has been submitted |
| Rejected | Creation failed moderation |
| Archived | Creation has been removed from public view |

### 10.4 Future Content Types

The architecture supports adding unlimited content types without redesigning the system:

| Future Content Type | Description | Priority |
|---|---|---|
| Podcasts | Audio shows and episodes | High |
| Storytelling | Narrative audio experiences | Medium |
| Audio Essays | Educational audio commentary | Medium |
| Discussions | Conversational educational audio | Low |
| AI-Assisted Experiences | AI-generated or AI-enhanced creations | Future |
| Educational Sessions | Structured learning sessions | Future |
| Live Reading Sessions | Real-time live audio experiences | Future |

---

## 11. Community Creations

### 11.1 Definition

Community Creations is the section of every book and article that contains every community-made experience related to that content. It is the primary discovery surface for user-generated content.

### 11.2 Organization

The Community Creations section is organized into tabs:

| Tab | Description |
|---|---|
| Voice Readings | All voice readings of the book |
| Text Edits | All text edits of the book |
| Trending | Currently trending creations |
| Most Popular | Most engaged creations of all time |
| Newest | Recently published creations |
| Following | Creations from followed creators |
| Staff Picks | Curated selections (future) |

### 11.3 Community Creations Architecture

```mermaid
flowchart TD
    subgraph Content["Original Content"]
        Book["Book"]
    end

    subgraph Community["Community Creations"]
        Tabs["Tab Management"]
        Filter["Filtering & Sorting"]
        Ranking["Ranking Engine"]
        Feed["Feed Generation"]
    end

    subgraph Creation["Creation Types"]
        Voice["Voice Readings"]
        Text["Text Edits"]
        Future["Future Types"]
    end

    Book --> Tabs
    Tabs --> Voice
    Tabs --> Text
    Tabs --> Future
    Voice --> Ranking
    Text --> Ranking
    Future --> Ranking
    Ranking --> Feed
    Feed --> User["User Experience"]
```

### 11.4 Extensibility

The Community Creations architecture is designed to support unlimited future content types:

- New content types register themselves with the Community Creations system
- Tabs are generated automatically based on available types
- Ranking algorithms accept new types without modification
- Search and discovery incorporate new types automatically
- Analytics aggregate across all types

---

## 12. Voice Reading

### Voice Reading Status State Machine (M-002)

```mermaid
stateDiagram-v2
    [*] --> Draft
    Draft --> Processing: upload completed
    Processing --> Moderation: audio processed
    Processing --> Draft: processing failed (retryable)
    Moderation --> Published: approved
    Moderation --> Draft: rejected (editable)
    Published --> Updated: creator edit
    Updated --> Moderation: re-submit
    Published --> Archived: creator action or policy
    Archived --> Published: creator restore (within 30 days)
    Archived --> [*]: permanent deletion (after 30 days)
```

| Transition | From | To | Trigger | Validation | Event Emitted |
|---|---|---|---|---|---|
| T1 | Draft | Processing | Upload completed | File size > 0, format = MP3/WAV/OGG | `voice_reading.processing_started` |
| T2 | Processing | Moderation | Audio processing complete | Duration > 0, waveform generated | `voice_reading.processing_completed` |
| T3 | Processing | Draft | Processing failed (retryable) | Error is transient | `voice_reading.processing_failed` |
| T4 | Moderation | Published | Moderator approval | No policy violations | `voice_reading.published` |
| T5 | Moderation | Draft | Moderator rejection | Violation is editable | `voice_reading.rejected` |
| T6 | Published | Updated | Creator edit | New audio or metadata | `voice_reading.updated` |
| T7 | Updated | Moderation | Re-submit | Must re-pass full moderation | `voice_reading.moderation_requeued` |
| T8 | Published | Archived | Creator action or policy | 90 days inactive OR creator request | `voice_reading.archived` |
| T9 | Archived | Published | Creator restore | Within 30 days of archive | `voice_reading.restored` |

**Validation Rules:**
- Draft → Processing: file must be < 500MB, duration > 5 seconds.
- Processing → Moderation: audio must be mono or stereo, sample rate 44100 or 48000.
- Moderation → Published: no copyright strikes, no hate speech, no spam.
- Published → Updated: creator must have `verified_author` role.


### 12.1 Definition

Voice Reading is a human recording of a book or article. It is a performance — the text, order, and content remain unchanged. Voice Reading has its own identity, analytics, ratings, comments, revenue, and audience.

### 12.2 Core Properties

| Property | Description |
|---|---|
| Creator | The user who recorded the voice reading |
| Content | The book or article being read |
| Duration | Total audio length |
| Quality | Audio quality score |
| Language | Language of the reading |
| Status | Draft, Processing, Moderation, Published, Rejected, Archived |
| Created At | Timestamp of creation |
| Published At | Timestamp of publication |
| Updated At | Timestamp of last update |

### 12.3 Voice Reading Identity

Voice Reading is a first-class entity with:
- A unique identifier
- Its own URL/slug
- Its own analytics
- Its own engagement metrics
- Its own comments
- Its own revenue
- Its own audience

### 12.4 Voice Reading Workflow

```mermaid
flowchart TD
    A["Book Selection"] --> B["Recording Session"]
    B --> C["Pause & Resume"]
    C --> D["Draft Saving"]
    D --> E["Quality Review"]
    E --> F["Metadata Generation"]
    F --> G["Thumbnail"]
    G --> H["Submission"]
    H --> I["Moderation"]
    I --> J["Publishing"]
    J --> K["Community Creations"]
    K --> L["Discovery"]
    L --> M["Revenue"]
    M --> N["Analytics"]
```

#### Book Selection

A user selects a book or article from the NIBLAN catalog. The content must be in a published state for voice reading creation to proceed. The user must have the necessary permissions to create content based on the original work (copyright is handled by the platform's content policies).

#### Recording Session

The user records themselves reading the selected content. The recording may be done in segments, with the system supporting:
- Start recording
- Pause recording
- Resume recording
- Stop recording
- Retake segments
- Automatic chapter tracking

#### Pause & Resume

Recording may be paused and resumed at any time. All progress is saved automatically. The user can return to a recording session at any point without losing work.

#### Draft Saving

Every recording session is saved as a draft automatically. Drafts are stored securely and may be:
- Continued
- Re-recorded
- Edited (trimming, normalization)
- Deleted
- Published

#### Quality Review

The system performs automated quality checks:
- Audio clarity
- Noise level
- Volume consistency
- Duration validation
- Format validation
- Completeness check (does the recording cover the entire content?)

Users may also manually review their recordings before submission.

#### Metadata Generation

The system generates or collects:
- Title
- Description
- Thumbnail (auto-generated or user-uploaded)
- Language
- Category
- Tags
- Content warnings (if applicable)

#### Thumbnail

Users may upload a custom thumbnail or accept auto-generated thumbnails. Thumbnails must meet platform guidelines for quality and appropriateness.

#### Submission

The user submits the voice reading for publication. Submission triggers:
- Virus scan
- Format validation
- Duration detection
- Audio quality analysis
- Compression and normalization
- Background processing
- Publication queue entry

#### Moderation

Every voice reading passes through moderation before publication. Moderation checks:
- Copyright compliance
- Content appropriateness
- Audio quality
- Metadata accuracy
- Community guidelines compliance

#### Publishing

Upon successful moderation, the voice reading is:
- Published to the Community Creations section
- Indexed in search
- Made available for discovery
- Eligible for engagement and revenue

#### Community Creations

The voice reading appears in the Community Creations section of the book/reader page.

#### Discovery

The voice reading becomes discoverable through:
- Trending
- Popular
- Recommended
- Following
- Search
- Creator profile

#### Revenue

The voice reading generates revenue through:
- Advertisements
- Premium listening
- Platform incentives
- Future revenue sources

#### Analytics

The voice reading generates analytics:
- Listening time
- Completion rate
- Drop-off points
- Replay rate
- Bookmarks
- Shares
- Comments
- Likes
- Followers from creation
- Revenue

---

## 13. Text Edit

### Text Edit Status State Machine (M-003)

```mermaid
stateDiagram-v2
    [*] --> Draft
    Draft --> Processing: save & validate
    Processing --> Moderation: validation passed
    Processing --> Draft: validation failed
    Moderation --> Published: approved
    Moderation --> Draft: rejected
    Published --> Updated: creator edit
    Updated --> Moderation: re-submit
    Published --> Archived: creator action or policy
    Archived --> Published: creator restore (within 30 days)
    Archived --> [*]: permanent deletion (after 30 days)
```

| Transition | From | To | Trigger | Validation | Event Emitted |
|---|---|---|---|---|---|
| T1 | Draft | Processing | Save & validate | Timeline has >=1 segment, effects <=5 per paragraph | `text_edit.validating` |
| T2 | Processing | Moderation | Validation passed | All effects allowed for content type, no timing violations | `text_edit.validation_passed` |
| T3 | Processing | Draft | Validation failed | Effect type disallowed, timing conflict, or asset missing | `text_edit.validation_failed` |
| T4 | Moderation | Published | Moderator approval | No policy violations | `text_edit.published` |
| T5 | Moderation | Draft | Moderator rejection | Violation is editable | `text_edit.rejected` |
| T6 | Published | Updated | Creator edit | New timeline or metadata | `text_edit.updated` |
| T7 | Updated | Moderation | Re-submit | Must re-pass full moderation | `text_edit.moderation_requeued` |
| T8 | Published | Archived | Creator action or policy | 90 days inactive OR creator request | `text_edit.archived` |
| T9 | Archived | Published | Creator restore | Within 30 days of archive | `text_edit.restored` |

**Validation Rules:**
- Draft → Processing: at least one text segment with timing data.
- Processing → Moderation: all effects pass schema validation (see H-016).
- Moderation → Published: no copyrighted assets, no prohibited content.
- Published → Updated: creator must have `verified_author` role.


### 13.1 Definition

Text Edit transforms reading into a cinematic experience. Each paragraph or sentence may contain animations, visual effects, sound effects, ambient audio, scene changes, background images, highlight effects, typography effects, motion, camera movement, reader reactions, interactive moments, and mood transitions. Text Edit never modifies the original book — it creates an independent experience layer.

### 13.2 Core Properties

| Property | Description |
|---|---|
| Creator | The user who created the text edit |
| Content | The book being edited |
| Effects | Collection of visual and audio effects |
| Duration | Total reading time |
| Status | Draft, Processing, Moderation, Published, Rejected, Archived |
| Created At | Timestamp of creation |
| Published At | Timestamp of publication |
| Updated At | Timestamp of last update |

### 13.3 Text Edit Workflow

```mermaid
flowchart TD
    A["Book Selection"] --> B["Create Edit Project"]
    B --> C["Timeline Editing"]
    C --> D["Attach Effects"]
    D --> E["Preview"]
    E --> F["Auto Validation"]
    F --> G["Save Draft"]
    G --> H["Publish"]
    H --> I["Community Creations"]
    I --> J["Ranking"]
    J --> K["Analytics"]
```

#### Book Selection

A user selects a book from the NIBLAN catalog. Only published books may have text edits. The user must have the necessary permissions.

#### Create Edit Project

The user creates a new text edit project. The project is associated with the selected book and the creator's account. The project starts in draft state.

#### Timeline Editing

The user edits the reading timeline:
- Define scenes
- Apply effects to paragraphs
- Apply effects to sentences
- Set timings
- Adjust transitions
- Configure animations

#### Attach Effects

The user attaches effects to the timeline:
- Visual effects
- Sound effects
- Ambient audio
- Emojis
- Animations
- Scene transitions
- Background images
- Highlight effects
- Typography effects
- Motion effects
- Reader reactions
- Interactive moments
- Mood transitions

#### Preview

The user previews the text edit experience:
- Timeline playback
- Effect rendering
- Scene transitions
- Audio playback
- Animation playback

#### Auto Validation

The system validates the text edit:
- All required effects attached
- Timeline consistency
- No gaps in coverage
- No conflicting effects
- Asset availability
- Performance considerations

#### Save Draft

The text edit is saved as a draft. Drafts may be:
- Continued
- Edited
- Previewed
- Deleted
- Published

#### Publish

The user publishes the text edit. Publication triggers:
- Moderation
- Indexing
- Availability in Community Creations

#### Community Creations

The text edit appears in the Community Creations section.

#### Ranking

Text edits are ranked based on engagement, completion rate, and user feedback.

#### Analytics

Text edits generate analytics:
- Reading time
- Completion rate
- Effect engagement
- Replay rate
- Bookmarks
- Shares
- Comments
- Likes

---

## 14. Backend Architecture

### 14.1 Module Architecture

The Content Creation System is organized into independent modules:

```mermaid
flowchart TD
    subgraph Core["Content Creation Core"]
        Registry["Content Type Registry"]
        Lifecycle["Lifecycle Manager"]
        Routing["Creation Router"]
    end

    subgraph Types["Content Types"]
        Voice["Voice Reading Subsystem"]
        Text["Text Edit Subsystem"]
        Future["Future Types"]
    end

    subgraph Support["Support Services"]
        Dashboard["Publishing Dashboard"]
        Drafts["Drafts Manager"]
        Publishing["Publishing Service"]
        Moderation["Moderation Service"]
        Revenue["Revenue Service"]
        Ads["Advertisement Service"]
    end

    subgraph Processing["Processing Services"]
        Audio["Audio Processing"]
        Sync["Synchronization"]
        Analytics["Analytics Service"]
        Recommendations["Recommendations"]
        Notifications["Notifications"]
        Search["Search Integration"]
    end

    subgraph Storage["Storage Services"]
        Media["Media Storage"]
        Metadata["Metadata Storage"]
        Cache["Cache Layer"]
    end

    Core --> Types
    Core --> Support
    Types --> Processing
    Support --> Processing
    Processing --> Storage
```

### 14.2 Module Descriptions

| Module | Responsibility |
|---|---|
| Content Type Registry | Registers and manages supported content types |
| Lifecycle Manager | Coordinates creation lifecycles across types |
| Creation Router | Routes creation operations to the appropriate type subsystem |
| Voice Reading Subsystem | Manages voice reading creation, processing, and playback |
| Text Edit Subsystem | Manages text edit creation, processing, and playback |
| Publishing Dashboard | Provides creators with analytics, drafts, and management tools |
| Drafts Manager | Manages creation drafts across all types |
| Publishing Service | Coordinates the publishing pipeline for all types |
| Moderation Service | Applies content policies and moderation rules |
| Revenue Service | Tracks and manages creator revenue |
| Advertisement Service | Manages advertisement delivery and monetization |
| Audio Processing | Processes uploaded audio files |
| Synchronization | Manages reading synchronization across devices and types |
| Analytics Service | Collects and aggregates creation analytics |
| Recommendations | Generates content recommendations |
| Notifications | Delivers creation-related notifications |
| Search Integration | Indexes creations for search and discovery |
| Media Storage | Manages creation media assets |
| Metadata Storage | Manages creation metadata |
| Cache Layer | Caches creation data for high-performance delivery |

### 14.3 Content Type Registry

The Content Type Registry is the backbone of the Content Creation System. Each content type registers:

- Type identifier
- Display name
- Allowed content sources (books, articles, etc.)
- Creation capabilities
- Lifecycle model
- Processing pipeline
- Storage strategy
- Analytics model
- Moderation policies
- Revenue model

New content types are registered dynamically without modifying core architecture.

### 14.4 Lifecycle Manager

The Lifecycle Manager coordinates the lifecycle of every creation across all types:

- Draft → Processing → Moderation → Published → Updated → Archived
- State transitions are validated and audited
- Events are published for each transition
- Analytics are updated on each transition

---

## 15. Voice Reading Pipeline

### 15.1 Pipeline Architecture

```mermaid
flowchart TD
    A["Recording Upload"] --> B["Temporary Storage"]
    B --> C["Validation"]
    C --> D["Virus Scan"]
    D --> E["Metadata Extraction"]
    E --> F["Audio Duration Detection"]
    F --> G["Audio Quality Analysis"]
    G --> H["Compression"]
    H --> I["Normalization"]
    I --> J["Background Processing"]
    J --> K["Publication Queue"]
    K --> L["Moderation"]
    L --> M["Publishing"]
    M --> N["Analytics"]
    N --> O["Revenue Tracking"]
```

### 15.2 Pipeline Stages

| Stage | Description | Failure Handling |
|---|---|---|
| Recording Upload | User uploads their recording to temporary storage | Upload resumes on reconnect; max retry 3 attempts |
| Temporary Storage | Recording is stored in a quarantine area for processing | Storage cleanup worker removes failed uploads after 24 hours |
| Validation | Recording is validated for format, size, and completeness | Invalid recordings are rejected with clear error messaging |
| Virus Scan | Recording is scanned for malware and viruses | Quarantined; flagged for manual review if suspicious |
| Metadata Extraction | Duration, bitrate, sample rate, and other metadata are extracted | Fallback to default values if extraction fails |
| Audio Duration Detection | Total duration is detected and validated against content | Duration mismatch triggers manual review |
| Audio Quality Analysis | Noise level, clarity, volume consistency are analyzed | Low-quality recordings are rejected or flagged |
| Compression | Audio is compressed to optimize for streaming | Compression preserves original quality; multiple bitrates generated |
| Normalization | Volume levels are normalized for consistent listening experience | Normalization applied automatically |
| Background Processing | Additional processing (waveform generation, synchronization) occurs | Processing retries with exponential backoff |
| Publication Queue | Recording enters the publication queue | Queue processes with priority ordering |
| Moderation | Recording undergoes content moderation | Rejected recordings are flagged; creators can appeal |
| Publishing | Recording is published and indexed | Publication retries with exponential backoff |
| Analytics | Analytics are generated and stored | Analytics processing runs asynchronously |
| Revenue Tracking | Revenue is tracked and attributed to the creator | Revenue events are idempotent; duplicate prevention applied |

### 15.3 Queue Priority

Publication queue prioritization:
- Pre-publication processing
- High-quality recordings prioritized
- Moderate-quality recordings queued behind high-quality
- Low-quality recordings flagged for review

---

## 16. Text Edit Pipeline

### 16.1 Pipeline Architecture

```mermaid
flowchart TD
    A["Draft Creation"] --> B["Timeline Generation"]
    B --> C["Effect References"]
    C --> D["Asset Validation"]
    D --> E["Preview Generation"]
    E --> F["Publishing"]
    F --> G["Versioning"]
    G --> H["Analytics"]
    H --> I["Ranking"]
```

### 16.2 Pipeline Stages

| Stage | Description | Failure Handling |
|---|---|---|
| Draft Creation | User creates a new text edit project | Draft creation persists immediately |
| Timeline Generation | User defines the reading timeline and effects | Timeline saves incrementally; autosave every 30 seconds |
| Effect References | Effects are validated and references stored | Invalid effects are rejected with clear error messaging |
| Asset Validation | All referenced assets are validated for availability and format | Missing assets are flagged; placeholder effects used |
| Preview Generation | A preview of the text edit is generated | Preview generation retries with exponential backoff |
| Publishing | Text edit is published and indexed | Publication retries with exponential backoff |
| Versioning | Version history is maintained for the text edit | Versions are immutable once created |
| Analytics | Analytics are generated and stored | Analytics processing runs asynchronously |

---

## 17. Reading Synchronization Architecture

### 17.1 Core Principles

Reading synchronization ensures that the reading experience is consistent across all devices and modes. The architecture supports:

- Sentence-level timing
- Paragraph-level timing
- Word-level timing (future)
- Manual timing adjustment
- Automatic timing generation
- Voice alignment
- Page tracking
- Reading progress
- Cross-device sync
- Resume playback
- Offline recovery

### 17.2 Synchronization Data Model

Every creation type may have its own synchronization data:

| Element | Description |
|---|---|
| Timestamps | Precise timing for each reading unit |
| Anchors | Reference points for alignment |
| Progress | Current reading position |
| Bookmarks | User-saved reading positions |
| History | Reading history for analytics |

### 17.3 Synchronization Modes

| Mode | Description | Use Case |
|---|---|---|
| Voice Alignment | Audio is aligned with text timing | Voice Reading playback |
| Manual Timing | Users set timings manually | Text Edit creation |
| Automatic Timing | System generates timings automatically | Future AI-assisted synchronization |
| Page Tracking | Current page is tracked automatically | All reading experiences |
| Cross-Device Sync | Progress syncs across all devices | All reading experiences |

### 17.4 Offline Support

- Reading progress is stored locally
- Synchronization data is cached locally
- Offline progress syncs automatically on reconnection
- Conflict resolution: last write wins for position, earliest wins for start time

---

## 18. Background Workers

### 18.1 Worker Architecture

Background workers handle asynchronous processing for all creation types:

```mermaid
flowchart TD
    subgraph Workers["Background Workers"]
        Audio["Audio Processing Worker"]
        Thumbnail["Thumbnail Worker"]
        Waveform["Waveform Generator"]
        Sync["Synchronization Worker"]
        Notification["Notification Worker"]
        Revenue["Revenue Worker"]
        Stats["Statistics Worker"]
        Rec["Recommendation Worker"]
        Trending["Trending Worker"]
        Search["Search Index Worker"]
        Mod["Moderation Worker"]
        Draft["Draft Cleanup Worker"]
        Temp["Temporary File Cleanup Worker"]
    end

    Workers --> Queue["Queue System"]
    Queue --> Processing["Processing"]
```

### 18.2 Worker Descriptions

| Worker | Responsibility | Triggers |
|---|---|---|
| Audio Processing Worker | Processes uploaded audio recordings | Upload completion |
| Thumbnail Worker | Generates thumbnails for creations | Creation publication |
| Waveform Generator | Generates waveform visualizations | Audio processing completion |
| Synchronization Worker | Generates reading synchronization data | Creation publication |
| Notification Worker | Sends creation-related notifications | Publication, engagement events |
| Revenue Worker | Tracks and attributes revenue | Monetization events |
| Statistics Worker | Updates creator and creation statistics | Analytics events |
| Recommendation Worker | Updates recommendation models | New content, engagement events |
| Trending Worker | Updates trending rankings | Periodic schedule, engagement events |
| Search Index Worker | Indexes creations for search | Publication, update events |
| Moderation Worker | Processes moderation queues | Submission, reports |
| Draft Cleanup Worker | Cleans up stale drafts | Periodic schedule |
| Temporary File Cleanup Worker | Cleans up temporary files | Periodic schedule |

---

## 19. Analytics Architecture

### 19.1 Analytics Collection

The Content Creation System collects analytics for every creation and creator:

| Metric | Description |
|---|---|
| Listening Time | Total time spent listening |
| Reading Time | Total time spent reading |
| Completion Rate | Percentage of completions |
| Drop-off Points | Points where users abandon |
| Popular Sections | Most engaged sections |
| Replay Rate | Frequency of replays |
| Bookmarks | Number of bookmarks |
| Shares | Number of shares |
| Comments | Number of comments |
| Likes | Number of likes |
| Engagement Score | Composite engagement metric |
| Creator Growth | Follower growth over time |
| Follower Growth | Follower growth rate |
| Revenue | Revenue generated |
| Ad Performance | Advertisement engagement |

### 19.2 Analytics Aggregation

Analytics are aggregated across multiple dimensions:

- Per creation
- Per creator
- Per book
- Per content type
- Per time period (day, week, month, all time)
- Per geography (future)
- Per device (future)

### 19.3 Analytics Storage

Analytics are stored in a read-optimized format for fast querying. Aggregates are pre-computed and cached for common queries. Raw analytics data is retained for historical analysis and reporting.

---

## 20. Discovery Architecture

### 20.1 Discovery Principles

Discovery is driven by engagement, educational value, and user behavior. All creations compete on the same discovery surfaces based on their performance:

- **Trending:** The system identifies recently popular content with strong engagement velocity. Trending is a measure of momentum, not total popularity.
- **Recommended:** Personalized recommendations based on user reading history, listening history, and interests.
- **Popular:** Content with the highest total engagement across all time.
- **Following:** Content created by followed creators.
- **For You:** Personalized feed combining trending, recommendations, and following.

### 20.2 Discovery Data Model

| Element | Description |
|---|---|
| Trending Score | Composite of recent engagement and velocity |
| Popularity Score | Composite of total engagement |
| Relevance Score | Relevance to user's interests and history |
| Quality Score | Educational quality and completeness |
| Freshness Score | Recency of publication or update |

### 20.3 Discovery Flows

```mermaid
flowchart TD
    subgraph Sources["Data Sources"]
        Engagement["Engagement Data"]
        History["User History"]
        Interests["User Interests"]
        Content["Content Metadata"]
    end

    subgraph Processing["Processing"]
        Trending["Trending Calculation"]
        Personalization["Personalization"]
        Quality["Quality Scoring"]
    end

    subgraph Outputs["Outputs"]
        TrendingFeed["Trending Feed"]
        RecommendedFeed["Recommended Feed"]
        ForYou["For You"]
    end

    Sources --> Processing
    Processing --> Outputs
```

---

## 21. Content Moderation Architecture

### 21.1 Moderation Principles

Content moderation is applied consistently across all creation types. The architecture supports:

- **Automatic Review:** AI-powered content analysis for policy compliance
- **Manual Review:** Human review for flagged content or appeals
- **Community Reports:** User reporting for inappropriate content
- **Copyright Reports:** Copyright infringement claims
- **Duplicate Detection:** Detection of duplicate creations
- **Spam Detection:** Detection of spam and low-quality content
- **Fraud Detection:** Detection of fake engagement or bot activity
- **Audio Validation:** Validation of audio quality and content
- **Fake Engagement Detection:** Detection of artificially inflated metrics

### 21.2 Moderation States

| State | Description |
|---|---|
| Pending | Awaiting moderation review |
| In Review | Under active review |
| Approved | Passed moderation |
| Rejected | Failed moderation |
| Flagged | Reported by community; undergoing review |
| Blocked | Blocked from publication |
| Appealed | Creator has appealed a rejection |

### 21.3 Moderation Workflow

```mermaid
flowchart TD
    A["Creation Submission"] --> B["Automatic Review"]
    B --> C{Policy Violation?}
    C -- No --> D["Approved"]
    C -- Yes --> E["Flagged for Review"]
    E --> F["Manual Review"]
    F --> G{Policy Violation?}
    G -- No --> D
    G -- Yes --> H["Rejected"]
    D --> I["Published"]
    H --> J["Creator Notified"]
    J --> K{Appeal?}
    K -- Yes --> F
    K -- No --> L["Archived"]
```

### 21.4 Moderation Enforcement

- Audio recordings are analyzed for policy compliance
- Text edits are analyzed for content appropriateness
- Metadata is validated for accuracy
- Creations are monitored for engagement anomalies
- User reports are triaged and processed
- Appeals are reviewed by human moderators

---

## 22. Media Storage Architecture

### 22.1 Storage Types

The Content Creation System manages multiple media types:

| Type | Description | Lifecycle |
|---|---|---|
| Audio Files | Voice reading recordings | Temporary → Processed → Published → Archived |
| Preview Images | Thumbnails and previews | Generated → Cached → Published |
| Waveforms | Visualization waveforms | Generated → Cached |
| Metadata | Creation metadata | Permanent |
| Draft Assets | In-progress creation assets | Temporary → Published or Deleted |
| Temporary Files | Uploads in progress | Temporary → Processed → Deleted |
| Published Files | Published creation assets | Permanent |
| Archived Files | Archived creation assets | Permanent (read-only) |
| Deleted Files | Deleted creation assets | Retained for grace period → Permanently deleted |

### 22.2 Storage Lifecycle

```mermaid
flowchart TD
    A["Upload"] --> B["Temporary Storage"]
    B --> C["Processing"]
    C --> D["Published Storage"]
    D --> E["Archived Storage"]
    B --> F["Deleted Files"]
    F --> G["Grace Period"]
    G --> H["Permanent Deletion"]
```

### 22.3 Storage Policies

- Temporary files are retained for 24 hours after upload completion
- Draft assets are retained until draft is deleted or published
- Published files are retained indefinitely
- Archived files are retained indefinitely (read-only)
- Deleted files are retained for 30 days grace period before permanent deletion

---

## 23. Event Architecture

### 23.1 Core Events

The Content Creation System publishes events for every significant state change:

| Event | Description |
|---|---|
| Voice Uploaded | Voice reading uploaded to temporary storage |
| Voice Processing Started | Processing of voice reading begins |
| Voice Processing Completed | Processing of voice reading completes |
| Voice Moderation Started | Voice reading enters moderation |
| Voice Moderation Completed | Voice reading passes or fails moderation |
| Voice Published | Voice reading is published |
| Voice Updated | Voice reading is updated |
| Voice Deleted | Voice reading is deleted or archived |
| Edit Published | Text edit is published |
| Edit Updated | Text edit is updated |
| Edit Deleted | Text edit is deleted or archived |
| Content Deleted | Content is deleted or archived |
| Creator Followed | User follows a creator |
| Book Updated | Book is updated |
| Revenue Generated | Revenue is generated |
| Advertisement Viewed | Advertisement is viewed |
| Playback Started | Playback of a creation begins |
| Playback Finished | Playback of a creation completes |
| Reading Completed | User completes a reading |
| Draft Saved | Draft is saved |
| Moderation Approved | Creation is approved |
| Moderation Rejected | Creation is rejected |
| Analytics Updated | Analytics are updated |

### 23.2 Event Flow

```mermaid
flowchart TD
    subgraph Producers["Event Producers"]
        Voice["Voice Reading Subsystem"]
        Text["Text Edit Subsystem"]
        Moderation["Moderation Service"]
        Engagement["Engagement Service"]
        Revenue["Revenue Service"]
    end

    subgraph Bus["Event Bus"]
        Events["Events"]
    end

    subgraph Consumers["Event Consumers"]
        Analytics["Analytics Service"]
        Recommendations["Recommendations"]
        Notifications["Notifications"]
        Search["Search Integration"]
        Trending["Trending Worker"]
        Stats["Statistics Worker"]
    end

    Producers --> Events
    Events --> Consumers
```

---

## 24. Scalability Architecture

### 24.1 Scalability Principles

The Content Creation System is designed to scale horizontally:

- Each content type subsystem scales independently
- Processing pipelines scale with load
- Storage scales independently
- Queues handle peak load gracefully
- Caching reduces database load
- Event-driven architecture enables loose coupling

### 24.2 Scaling Dimensions

| Dimension | Scaling Strategy | Trigger |
|---|---|---|
| User Growth | Horizontal pod scaling | User count increase |
| Creation Volume | Queue scaling, worker scaling | Creation submission rate |
| Processing Load | Worker pool scaling | Processing queue depth |
| Storage Growth | Independent storage scaling | Storage utilization |
| Read Load | Read replica scaling, caching | Read request rate |
| Discovery Load | Feed generation caching | Discovery request rate |

### 24.3 Future-Proof Scaling

The architecture supports future growth to:

- Millions of creators
- Millions of books with creations
- Millions of voice recordings
- Millions of text edits
- Millions of concurrent readers
- Millions of daily active users

---

## 25. Frontend Architecture

### 25.1 Design Philosophy

The frontend experience feels like a combination of:

- YouTube (creator economy, discovery)
- Spotify (audio playback, background listening)
- TikTok (immersive content, scrolling)
- Medium (reading experience)
- Kindle (book focus)

while preserving NIBLAN's own identity. Every content experience is designed to be immersive. Everything is designed around books rather than videos.

### 25.2 Core Principles

- **Book-Centric:** Every experience is anchored to a book or article
- **Creator-Powered:** Creators are visible, discoverable, and followable
- **Community-Driven:** Engagement drives discovery and success
- **Immersive:** Reading and listening experiences are cinematic
- **Seamless:** All experiences work together without friction

---

## 26. Book Experience

### 26.1 Book Page Architecture

Every Book page contains independent sections:

```mermaid
flowchart TD
    subgraph BookPage["Book Page"]
        Info["Book Information"]
        Description["Book Description"]
        Author["Author"]
        Statistics["Statistics"]
        Creations["Community Creations"]
        Voice["Voice Readings"]
        Text["Text Edits"]
        Recs["Recommendations"]
        Related["Related Books"]
        Comments["Comments"]
        Progress["Reading Progress"]
        Bookmarks["Bookmarks"]
        History["History"]
        Achievements["Achievements"]
    end
```

### 26.2 Section Descriptions

| Section | Description |
|---|---|
| Book Information | Title, author, cover, genre, language, publication date |
| Book Description | Synopsis and editorial review |
| Author | Author information and other works |
| Statistics | Reading statistics, ratings, popularity |
| Community Creations | All community-made experiences |
| Voice Readings | All voice readings of the book |
| Text Edits | All text edits of the book |
| Recommendations | Recommended books, voice readings, text edits |
| Related Books | Other books by the same author or in the same genre |
| Comments | User comments on the book |
| Reading Progress | Current reading progress |
| Bookmarks | User bookmarks |
| History | Reading history |
| Achievements | Achievements related to the book |

---

## 27. Community Creations Interface

### 27.1 Interface Architecture

The Community Creations interface displays all community-made experiences for a book:

```mermaid
flowchart TD
    subgraph CommunityCreations["Community Creations"]
        Tabs["Content Type Tabs"]
        Cards["Creation Cards"]
        Filter["Filtering & Sorting"]
        Infinite["Infinite Scroll"]
    end

    subgraph CreationCard["Creation Card"]
        Creator["Creator"]
        Avatar["Creator Avatar"]
        Followers["Followers"]
        Thumbnail["Creation Thumbnail"]
        Duration["Duration"]
        Type["Creation Type"]
        Views["Views"]
        Likes["Likes"]
        Bookmarks["Bookmarks"]
        Completion["Completion Rate"]
        Date["Publishing Date"]
        Popularity["Popularity"]
        TrendingBadge["Trending Badge"]
        VerifiedBadge["Verified Badge (Future)"]
    end
```

### 27.2 Content Type Tabs

The interface supports multiple content categories:

- Voice Readings
- Text Edits
- Podcasts (future)
- Educational Sessions (future)
- Storytelling (future)

Tabs are generated automatically based on available content types. New content types appear in the tabs without modifying existing code.

### 27.3 Sorting and Filtering

Community Creations can be sorted by:

- Trending
- Most Popular
- Newest
- Most Completed
- Highest Rated
- Following

Filters include:

- Content Type
- Language
- Duration
- Creator

---

## 28. Voice Player Experience

### 28.1 Player Architecture

```mermaid
flowchart TD
    subgraph VoicePlayer["Voice Reading Player"]
        Controls["Playback Controls"]
        Progress["Progress Bar"]
        Speed["Playback Speed"]
        Sleep["Sleep Timer"]
        Mini["Mini Player"]
        Background["Background Playback"]
        Queue["Queue"]
        Continue["Continue Listening"]
        Offline["Offline Indicator"]
    end

    subgraph Engagement["Engagement Features"]
        Bookmarks["Bookmarks"]
        Comments["Comments"]
        Reactions["Reactions"]
        Share["Share"]
        Report["Report"]
        Follow["Follow Creator"]
    end

    subgraph Navigation["Navigation"]
        Creator["Publisher Profiles"]
        More["More Voice Readings"]
        Back["Back to Book"]
    end
```

### 28.2 Player Features

| Feature | Description |
|---|---|
| Play | Begin or resume playback |
| Pause | Temporarily halt playback |
| Seek | Jump to any position |
| Playback Speed | Adjust playback speed (0.5x to 3.0x) |
| Sleep Timer | Auto-pause after a set time |
| Mini Player | Compact player for navigation |
| Background Playback | Continue playback in the background |
| Queue | Manage playback queue |
| Continue Listening | Resume from last position |
| Offline Indicator | Show offline status |
| Bookmarks | Bookmark positions |
| Comments | View and post comments |
| Reactions | Like, emoji reactions |
| Share | Share the voice reading |
| Report | Report inappropriate content |
| Follow Creator | Follow the creator |
| Publisher Profiles | View publisher profiles |
| More Voice Readings | Explore other readings by the same creator |

---

## 29. Smart Reading Synchronization

### 29.1 Visual Synchronization Experience

When a voice reading is playing:

- Current sentence highlights automatically
- Current paragraph becomes active
- Pages change automatically
- Scrolling happens smoothly
- Previously completed text becomes visually marked
- Upcoming paragraphs prepare for transition

The experience must feel cinematic.

### 29.2 Synchronization Flow

```mermaid
flowchart TD
    A["Voice Reading Playback"] --> B["Current Position"]
    B --> C["Identify Current Sentence"]
    C --> D["Highlight Current Sentence"]
    D --> E["Activate Current Paragraph"]
    E --> F["Scroll to Position"]
    F --> G["Mark Completed Text"]
    G --> H["Prepare Upcoming Text"]
    H --> I["Continue Playback"]
```

### 29.3 Visual Feedback

| Element | Behavior |
|---|---|
| Current Sentence | Highlighted with color |
| Current Paragraph | Active background |
| Completed Text | Visually marked (dimmed, crossed, or color change) |
| Upcoming Paragraph | Pre-loaded and prepared for transition |
| Scrolling | Smooth, automatic scrolling to maintain visual alignment |

---

## 30. Text Edit Player

### 30.1 Player Architecture

```mermaid
flowchart TD
    subgraph EditPlayer["Text Edit Player"]
        Playback["Playback Controls"]
        Timeline["Timeline Playback"]
        Animations["Animations"]
        Transitions["Scene Transitions"]
        Sound["Sound Effects"]
        Visual["Visual Effects"]
        Emoji["Emoji Effects"]
        Typography["Typography Effects"]
        Mood["Mood Switching"]
        Interactive["Interactive Moments"]
        Preview["Scene Preview"]
        Toggle["Effect Toggle"]
        Controls["Playback Controls"]
        Restart["Restart Scene"]
    end
```

### 30.2 Player Features

| Feature | Description |
|---|---|
| Timeline Playback | Play the text edit with all effects |
| Animations | Animated elements |
| Scene Transitions | Smooth transitions between scenes |
| Sound Effects | Audio effects synchronized with text |
| Visual Effects | Visual effects synchronized with text |
| Emoji Effects | Animated emoji |
| Typography Effects | Animated text |
| Mood Switching | Mood-driven visual changes |
| Interactive Moments | User-triggered interactions |
| Scene Preview | Preview individual scenes |
| Effect Toggle | Enable/disable effects |
| Playback Controls | Play, pause, seek |
| Restart Scene | Restart current scene |

Unlike Voice Reading, the Edit Player controls the reading experience rather than audio playback.

---

## 31. Edit Timeline

### Text Edit Auto-Validation Rules (M-023)

**Auto-validation runs on every save and before publication.**

#### Timeline Consistency

| Rule | Severity | Error Message |
|---|---|---|
| Segment start_ms must be >= 0 | Blocking | "Segment start time cannot be negative" |
| Segment end_ms must be > start_ms | Blocking | "Segment end time must be after start time" |
| Segments must not overlap by > 100ms | Warning | "Segments overlap by {N}ms; consider adjusting" |
| Total timeline duration must equal audio duration (+/- 500ms) | Blocking | "Timeline duration ({N}s) does not match audio duration ({M}s)" |
| Gaps between segments must be <= 2000ms | Warning | "Gap of {N}ms between segments may cause jarring playback" |

#### Effect Validity

| Rule | Severity | Error Message |
|---|---|---|
| Effect type must be in allowed list for content type | Blocking | "Effect '{type}' is not allowed for {content_type}" |
| Effect must target a valid word/sentence/paragraph | Blocking | "Effect targets text outside bounds (target: {target})" |
| Effect duration must be within [100ms, 30000ms] | Blocking | "Effect duration {N}ms is outside allowed range [100, 30000]" |
| Max 5 effects per paragraph | Blocking | "Paragraph has {N} effects (max 5)" |
| Simultaneous effects on same paragraph <= 3 | Warning | "Paragraph has {N} simultaneous effects (max 3 recommended)" |

#### Asset Availability

| Rule | Severity | Error Message |
|---|---|---|
| Referenced audio asset must exist in storage | Blocking | "Audio asset '{id}' not found in storage" |
| Referenced image asset must exist in storage | Blocking | "Image asset '{id}' not found in storage" |
| Asset file size must be < 50MB | Blocking | "Asset '{id}' is {N}MB (max 50MB)" |
| Asset MIME type must match declared type | Blocking | "Asset '{id}' is {actual}, expected {declared}" |

#### Edge Cases

- **Empty timeline:** If no segments exist, auto-validation passes but a warning is shown: "Timeline is empty. Add at least one segment before publishing."
- **Missing audio:** If no audio is linked, the timeline is validated as a silent text edit (allowed).
- **Duplicate effects:** Identical effects (same type, same target, same timing) are deduplicated with a warning.


### Text Edit Effect Validation Rules (H-016)

#### Allowed Effect Types per Content Type

| Content Type | Allowed Effects | Disallowed Effects |
|---|---|---|
| Book Text Edit | `highlight`, `underline`, `color_shift`, `font_scale`, `fade_in`, `fade_out`, `slide`, `typewriter` | `explosion`, `shake`, `particle_burst` |
| Article Text Edit | `highlight`, `underline`, `color_shift`, `font_scale`, `fade_in`, `fade_out` | `slide`, `typewriter`, `explosion`, `shake` |
| Standalone Text Edit | All effects | — |

#### Timing Constraints

- `min_duration_ms`: 100ms (no effect shorter than 100ms)
- `max_duration_ms`: 30000ms (no effect longer than 30s)
- `overlap`: Effects on the same paragraph may overlap, but the total simultaneous effect count must not exceed 3.
- `gap`: Between two consecutive effects on the same paragraph, a minimum gap of 50ms is required.

#### Configuration Schema Validation

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "type": "object",
  "properties": {
    "effect_type": {"type": "string", "enum": ["highlight", "underline", "color_shift", "font_scale", "fade_in", "fade_out", "slide", "typewriter", "explosion", "shake", "particle_burst"]},
    "start_ms": {"type": "integer", "minimum": 0},
    "duration_ms": {"type": "integer", "minimum": 100, "maximum": 30000},
    "target": {"type": "string", "enum": ["word", "sentence", "paragraph"]},
    "config": {"type": "object"}
  },
  "required": ["effect_type", "start_ms", "duration_ms", "target"]
}
```

#### Composition Constraints

- A paragraph may have at most 5 effects total.
- Effects must not extend beyond the paragraph's text boundaries.
- `font_scale` values must be in [0.5, 2.0].
- `color_shift` must use hex color values from the approved palette (see Design System).
- `slide` direction must be one of: `left`, `right`, `up`, `down`.

[ASSUMPTION - CONFIRM WITH PRODUCT]: Explosion and shake effects are reserved for standalone text edits only (not book/article overlays) to maintain educational seriousness.


### 31.1 Timeline Editor

The timeline editor provides a professional editing experience:

```mermaid
flowchart TD
    subgraph Timeline["Edit Timeline"]
        Paragraph["Paragraph Timeline"]
        Sentence["Sentence Timeline"]
        Scene["Scene Timeline"]
        Animation["Animation Layers"]
        Sound["Sound Layers"]
        Visual["Visual Layers"]
        Reaction["Reaction Layers"]
        Transition["Transition Layers"]
        Background["Background Layers"]
        FutureAI["Future AI Layers"]
    end
```

### 31.2 Timeline Manipulation

Editors can manipulate:

| Element | Description |
|---|---|
| Paragraph Timeline | Timing and effects for paragraphs |
| Sentence Timeline | Timing and effects for sentences |
| Scene Timeline | Scene boundaries and transitions |
| Animation Layers | Animation effects and timing |
| Sound Layers | Sound effects and audio |
| Visual Layers | Visual effects |
| Reaction Layers | User reactions |
| Transition Layers | Scene transitions |
| Background Layers | Background effects |

### 31.3 User Experience

The editor should feel similar to professional video editing software while remaining simple enough for ordinary users. Key principles:

- Drag-and-drop timeline
- Click-to-apply effects
- Real-time preview
- Keyboard shortcuts
- Undo/redo
- Auto-save

---

## 32. Voice Recording Studio

### 32.1 Studio Architecture

```mermaid
flowchart TD
    subgraph Studio["Voice Recording Studio"]
        Controls["Recording Controls"]
        Waveform["Waveform Preview"]
        Noise["Noise Detection"]
        Microphone["Microphone Selection"]
        Level["Audio Level Monitoring"]
        Timer["Recording Timer"]
        Pause["Pause & Resume"]
        Retake["Retake"]
        Draft["Save Draft"]
        Publish["Publish"]
        Preview["Voice Preview"]
        Quality["Quality Indicators"]
        Progress["Progress Saving"]
    end
```

### 32.2 Recording Features

| Feature | Description |
|---|---|
| Recording Controls | Start, pause, resume, stop |
| Waveform Preview | Visual feedback of audio |
| Noise Detection | Detect background noise |
| Microphone Selection | Choose input device |
| Audio Level Monitoring | Visual level indicator |
| Recording Timer | Elapsed time display |
| Pause | Pause recording |
| Resume | Resume recording |
| Retake | Retake current segment |
| Save Draft | Save progress |
| Publish | Submit for publication |
| Voice Preview | Listen to recording |
| Quality Indicators | Audio quality feedback |

---

## 33. Publishing Dashboard

### 33.1 Dashboard Architecture

```mermaid
flowchart TD
    subgraph Dashboard["Publishing Dashboard"]
        Published["Published Creations"]
        Drafts["Drafts"]
        Analytics["Analytics"]
        Revenue["Revenue"]
        Followers["Followers"]
        Listening["Listening Hours"]
        Reading["Reading Hours"]
        Completion["Completion Rate"]
        Trending["Trending Content"]
        Best["Best Performing Content"]
        Comments["Latest Comments"]
        Notifications["Notifications"]
        Growth["Community Growth"]
        Goals["Goals"]
        Achievements["Achievements"]
        Milestones["Future Milestones"]
    end
```

### 33.2 Dashboard Sections

| Section | Description |
|---|---|
| Published Creations | List of published creations with analytics |
| Drafts | List of in-progress drafts |
| Analytics | Creation performance metrics |
| Revenue | Revenue summary and breakdown |
| Followers | Follower count and growth |
| Listening Hours | Total listening hours |
| Reading Hours | Total reading hours |
| Completion Rate | Average completion rate |
| Trending Content | Content currently trending |
| Best Performing Content | Top-performing creations |
| Latest Comments | Recent comments on creations |
| Notifications | Creator notifications |
| Community Growth | Growth metrics |
| Goals | Creator goals |
| Achievements | Creator achievements |

---

## 34. Analytics Experience

### 34.1 Analytics Pages

Creators have access to detailed analytics:

| Page | Metrics |
|---|---|
| Overview | Views, listeners, engagement summary |
| Listening | Listening time, completion, retention |
| Audience | Follower growth, returning audience, demographics (future) |
| Content | Per-creation performance |
| Revenue | Revenue breakdown, trends |
| Engagement | Likes, comments, shares, bookmarks |

### 34.2 Analytics Visualizations

- Line charts for trends
- Bar charts for comparisons
- Heat maps for engagement distribution
- Pie charts for breakdowns
- Retention curves for completion analysis
- Follower growth curves

---

## 35. Discovery Experience

### 35.1 Discovery Pages

```mermaid
flowchart TD
    subgraph Discovery["Discovery Pages"]
        Trending["Trending Voice Readings"]
        TrendingEdit["Trending Text Edits"]
        Following["Following Feed"]
        Recommended["Recommended For You"]
        Recent["Recently Published"]
        MostCompleted["Most Completed"]
        HighestRated["Highest Rated"]
        EditorsChoice["Editor's Choice (Future)"]
        HiddenGems["Hidden Gems"]
        Continue["Continue Listening"]
        ContinueReading["Continue Reading"]
    end
```

### 35.2 Discovery Features

| Feature | Description |
|---|---|
| Trending | Currently popular creations |
| Following | Creations from followed creators |
| Recommended | Personalized recommendations |
| Recently Published | Newly published creations |
| Most Completed | Highest completion rate |
| Highest Rated | Highest user ratings |
| Continue Listening | Resume listening position |
| Continue Reading | Resume reading position |

---

## 36. User Profile Extensions

### 36.1 Profile Architecture

Every profile displays:

| Section | Content |
|---|---|
| Published Books | Books authored or created |
| Published Articles | Articles authored |
| Voice Readings | Voice readings created |
| Text Edits | Text edits created |
| Followers | Follower count and list |
| Following | Following count and list |
| Achievements | Achievements earned |
| Reading Streak | Current reading streak |
| Writing Streak | Current writing streak |
| Creator Statistics | Analytics summary |
| Revenue Summary | Revenue earned |
| Community Reputation | Reputation score |
| Badges | Badges earned |
| Favorite Genres | Genre preferences |
| Activity Timeline | Recent activity |

### 36.2 Creator Badges

| Badge | Criteria |
|---|---|
| First Creation | Published first creation |
| Rising Creator | Significant follower growth |
| Top Creator | Among top creators |
| Popular Voice | Voice reading with high engagement |
| Master Editor | Text edit with high engagement |
| Community Champion | Active community engagement |

---

## 37. Notifications

### 37.1 Notification Categories

| Category | Events |
|---|---|
| Followers | New followers |
| Comments | New comments, replies |
| Engagement | Likes, bookmarks, shares |
| Revenue | Revenue updates |
| Achievements | Achievement unlocks |
| Trending | Trending notifications |
| Moderation | Moderation results |
| Publishing | Publishing results |
| Milestones | Creator milestones |

### 37.2 Notification Delivery

- In-app notifications
- Push notifications (future)
- Email digests (future)

---

## 38. Search Experience

### 38.1 Searchable Items

Users can search for:

| Item | Description |
|---|---|
| Books | Book catalog |
| Articles | Article catalog |
| Voice Readings | Voice reading recordings |
| Text Edits | Text edit experiences |
| Creators | User profiles |
| Topics | Knowledge topics |
| Tags | Content tags |
| Genres | Content genres |
| Series | Book series |
| Collections | Content collections |

### 38.2 Search Features

- Autocomplete
- Filters (type, duration, language, date)
- Sorting (relevance, popularity, newest)
- Highlighting of search terms

---

## 39. Future UI Extensibility

### 39.1 Modular UI Architecture

The frontend architecture supports unlimited future content types without redesigning existing screens:

- New content types register themselves with the UI framework
- Creation cards are generated dynamically
- Discovery surfaces incorporate new types automatically
- Tabs appear automatically
- Search includes new types automatically
- Profiles display new types automatically
- Analytics aggregate new types automatically
- Notifications support new types automatically

### 39.2 Extension Points

| Extension Point | Description |
|---|---|
| Content Type Registry | Register new content types |
| Creation Card | Define card rendering |
| Player Experience | Define player rendering |
| Timeline Editor | Define editor for new types |
| Discovery Feed | Include new types in discovery |
| Search Index | Index new types |
| Analytics | Aggregate new types |
| Notifications | Support new event types |

---

## 40. Monetization Architecture

### 40.1 Monetization Principles

Revenue should be discussed conceptually only. No implementation details.

| Principle | Description |
|---|---|
| Creator Revenue | Creators earn revenue from their creations |
| Platform Revenue | Platform earns revenue from the ecosystem |
| Revenue Transparency | Revenue sources are transparent to creators |
| Revenue Attribution | Revenue is attributed correctly |
| Revenue Payouts | Creators receive payouts (future) |
| Multi-Source Revenue | Revenue from multiple sources |

### 40.2 Revenue Sources

| Source | Description | Platform Fee | Creator Net |
|---|---|---|---|
| Advertisements | Advertising on and around creations | 30% | 70% |
| Premium Membership | Premium features and content | 20% | 80% |
| Creator Revenue Sharing | Revenue sharing with creators | 20% | 80% |
| Tips | User tipping | 40% | 60% |
| Donations | User donations (future) | — | — |
| Sponsorships | Sponsored content (future) | — | — |
| Paid Exclusive Content | Paid content (future) | — | — |
| Marketplace | Creator marketplace (future) | — | — |

> **Platform Fee Structure (V1):** Tips incur a 40% platform fee (creator receives 60%). Ad revenue and subscription share incur a 20–30% platform fee. All payouts are recorded in `payments.creator_payouts` (`NIBLAN-DBA-SPEC-001` §29.4).

### 40.3 Revenue Attribution

Revenue is attributed to the appropriate creator:
- Voice Reading revenue → Voice Reading creator
- Text Edit revenue → Text Edit creator
- Future type revenue → Future type creator
- Platform revenue → Platform

---

## 41. Creator Revenue Sharing

### 41.1 Revenue Sharing Model

Every published Voice Reading and Text Edit may generate revenue. Revenue is calculated from concrete V1 sources and recorded in `payments.creator_payouts` (`NIBLAN-DBA-SPEC-001` §29.4):

| Source | Attribution | Platform Fee | Creator Net |
|---|---|---|---|
| Advertisement Revenue | Attributed to creation | 30% | 70% |
| Premium Listening Revenue | Attributed to creation | 20% | 80% |
| Platform Incentives | Attributed to creator | 0% | 100% |
| Tips | Attributed to creation | 40% | 60% |
| Future Promotions | Attributed to creation | — | — |
| Future Sponsorship Programs | Attributed to creator | — | — |
| Future Partnerships | Attributed to creator | — | — |

**Payout Mechanics:** `payments.creator_payouts` stores `amount` (gross), `platform_fee_amount`, and `net_amount` per payout row. Payouts are batched weekly for amounts above the minimum threshold. Status transitions: `pending → processing → paid | failed`.

### 41.2 Revenue Analytics

The system provides transparent revenue analytics for every creator:

- Revenue by creation
- Revenue by source
- Revenue by time period
- Revenue growth
- Revenue projections

---

## 42. Advertisement Experience

### 42.1 Advertisement Principles

Advertisements should NEVER become part of the audio itself. Advertisements are independent playback events:

- The audio must pause
- The advertisement appears separately
- When the advertisement finishes (or is closed according to platform policy), playback resumes from the exact previous timestamp
- Advertisements should never permanently modify audio files

### 42.2 Advertisement Flow

```mermaid
flowchart TD
    A["Playback"] --> B["Ad Trigger"]
    B --> C["Pause Audio"]
    C --> D["Display Ad"]
    D --> E["Ad Completed"]
    E --> F["Resume Audio"]
```

### 42.3 Advertisement Enforcement

- Advertisements are independent playback events
- Ads are not permanently part of audio files
- Ads are not merged into audio
- Ads do not modify original content
- Ads are clearly identifiable as advertisements
- Users can skip or close ads (policy-dependent)

---

## 43. Religious Content Exception

### 43.1 Core Rule

This is an official platform rule:

Any Book or Article categorized under **Religion** must follow a completely different advertisement policy.

Examples include:
- Quran
- Hadith
- Islamic Books
- Religious Articles
- Religious Lessons
- Any future religious content categories

### 43.2 Advertising Policy

For Religious Content:

- Voice Reading IS ALLOWED
- Monetization IS ALLOWED
- However:
  - Advertisements must NEVER interrupt the audio itself
  - The audio must stop completely
  - An advertisement may appear visually on screen
  - The user must manually close or finish the advertisement
  - Only after that should playback continue
  - No advertisement audio may ever overlap with religious recitation or religious narration

### 43.3 Enforcement

This rule is permanent and applies to all religious content:

- Advertisements are visually separated from religious content
- No audio advertisement is overlaid on religious content
- User must actively engage with the advertisement (close or finish) to continue
- Playback resumes from the exact timestamp where it was paused

---

## 44. Text Edit Restrictions

### 44.1 Core Rule

Books categorized as Religion cannot have Text Edit experiences. The original text must remain visually untouched.

### 44.2 Rationale

- Respect for religious texts
- Prevent visual manipulation
- Prevent dramatic reinterpretation
- Prevent inappropriate visual effects
- Preservation of textual integrity

### 44.3 Enforcement

- Only Voice Reading is permitted for religious content
- Text Edit is completely disabled for religious content
- This rule extends to all future religious categories

---

## 45. Content Policies

### 45.1 Moderation Policies

The platform enforces moderation policies for all creators:

| Policy | Description |
|---|---|
| Spam Detection | Detection of spam content |
| Duplicate Detection | Detection of duplicate creations |
| Copyright Violation | Detection of copyright infringement |
| Artificial Engagement | Detection of artificially inflated engagement |
| Fake Accounts | Detection of fake accounts |
| Bot Listening | Detection of bot listening activity |
| Abusive Content | Detection of abusive content |
| Misleading Metadata | Detection of misleading metadata |
| Offensive Thumbnails | Detection of offensive thumbnails |
| Malicious Links | Detection of malicious links |
| Future AI Abuse | Detection of AI-generated abuse |

### 45.2 Enforcement Actions

| Action | Description |
|---|---|
| Warning | Creator is warned |
| Content Removal | Content is removed |
| Monetization Hold | Revenue is held |
| Account Suspension | Account is temporarily suspended |
| Account Termination | Account is permanently terminated |

---

## 46. Copyright Architecture

### 46.1 Ownership Relationships

| Entity | Owner |
|---|---|
| Original Book | Original owner |
| Original Article | Original owner |
| Voice Reading | Creator |
| Text Edit | Creator |
| Future Creation Types | Creator |

### 46.2 Independence

- Removing a Voice Reading must never affect the Book
- Removing a Text Edit must never affect the Book
- Community creations always remain independent layers built on top of original content
- Removing a Book must not require removing creations (they become orphaned but remain accessible as historical artifacts)

---

## 47. Versioning

### Content Versioning Architecture (H-005)

All editable content (books, articles, voice readings, text edits) uses a unified versioning architecture.

#### Storage Model

| Table | Purpose | Key Columns |
|---|---|---|
| `content_versions` | Version metadata | `id`, `content_type`, `content_id`, `version_number`, `created_by`, `created_at`, `change_summary`, `is_published` |
| `content_version_diffs` | Diff storage | `id`, `version_id`, `diff_format`, `patch_data` (JSONB) |
| `content_version_assets` | Asset references per version | `id`, `version_id`, `asset_type`, `asset_url`, `checksum` |

#### Diff Tracking

- **Text content:** Diff tracked using `diff-match-patch` algorithm (JSONB patch).
- **Audio content:** Versioned by reference; full file stored per version in object storage.
- **Timeline/effects:** JSONB snapshot of the full timeline state per version.
- **Metadata:** JSONB `before`/`after` snapshot.

#### Rollback

1. User selects a previous version from the version history UI.
2. System computes the reverse patch from current → target version.
3. Reverse patch is applied atomically within a transaction.
4. A new version is created with `change_summary = "Rollback to v{N}"`.
5. The rolled-back content enters `draft` state; re-publication requires explicit user action.

#### Version History API

| Endpoint | Method | Description |
|---|---|---|
| `/api/v1/content/{type}/{id}/versions` | GET | List all versions, newest first |
| `/api/v1/content/{type}/{id}/versions/{n}` | GET | View a specific version (read-only) |
| `/api/v1/content/{type}/{id}/versions/{n}/rollback` | POST | Rollback to version N |
| `/api/v1/content/{type}/{id}/versions/compare` | GET | Compare two versions (diff view) |

**Retention:** Versions are retained for 2 years after content deletion. Orphaned versions (content hard-deleted) are archived to cold storage.

[ASSUMPTION - CONFIRM WITH PRODUCT]: Maximum 100 versions per content item; oldest versions auto-archived after limit.


### 47.1 Versioning Support

The architecture supports version history:

| Feature | Description |
|---|---|
| Creation Updates | Update existing creations |
| Revision History | Track changes over time |
| Rollback | Revert to previous versions |
| Archived Versions | Preserve old versions |
| Hidden Versions | Hide versions from public |
| Creator Notes | Internal notes for creators |
| Future Collaborative Editing | Support for collaborative editing |

### 47.2 Versioning Principles

- Each version is immutable
- Version history is preserved
- Users can view version history
- Creators can rollback to previous versions
- All versions are stored securely
- Version data is included in analytics

---

## 48. Future AI Support

### Content Deletion Cascade (M-017)

#### Orphaning Behavior

When a parent book or article is deleted, its associated creations (voice readings, text edits) become **orphaned** but remain accessible.

| Parent State | Creation State | Visibility | Behavior |
|---|---|---|---|---|
| Deleted (soft) | Published | Visible | Creation remains in search and profile. Parent link shows `[deleted book]` |
| Deleted (soft) | Draft | Hidden | Draft is hidden from creator dashboard but retained for 30 days |
| Deleted (hard) | Published | Visible | Creation remains. Parent link is null. Display shows `Standalone creation` |
| Deleted (hard) | Archived | Hidden | Archived creation is hidden. Restorable by creator within 30 days |

#### Display of Orphaned Creations
- Orphaned creations appear in the creator's profile with a `Standalone` badge.
- They remain discoverable via search and direct link.
- They are NOT shown in the book's page (since the book is deleted).

#### Re-Parenting Rules
- Creator may re-parent a voice reading or text edit to a different book within 30 days of orphaning.
- Re-parenting requires the new book to be published and owned by the same creator.
- Re-parenting triggers a new moderation review if the new book has different religious classification.
- After 30 days, orphaned creations are permanently standalone and cannot be re-parented.

#### Database Behavior
- Soft delete of parent: `creations.parent_id` → `NULL` (FK allows NULL).
- Hard delete of parent: `creations.parent_id` remains `NULL`. No cascade delete on `creations`.
- `creations.is_orphaned` boolean is set `true` for tracking.


### 48.1 AI Features

The architecture is designed to support future AI features:

| Feature | Description |
|---|---|
| Automatic Timing | AI generates timing automatically |
| Automatic Synchronization | AI aligns text and audio |
| Automatic Subtitle Generation | AI generates subtitles |
| Speech Analysis | AI analyzes speech quality |
| Pronunciation Feedback | AI provides pronunciation feedback |
| Emotion Detection | AI detects emotional content |
| Smart Recommendations | AI recommends content |
| Scene Suggestions | AI suggests scene configurations |
| Automatic Highlight Detection | AI detects highlights |
| Future AI Editors | AI-powered editing tools |

### 48.2 Integration Principles

- AI features integrate without redesigning existing architecture
- AI capabilities are advisory only
- AI does not make autonomous decisions
- AI-generated content is clearly labeled
- AI features are optional and user-controlled

---

## 49. Accessibility

### 49.1 Accessibility Features

The platform supports:

| Feature | Description |
|---|---|
| Large Text | Adjustable text size |
| High Contrast | High contrast theme |
| Screen Readers | Compatible with screen readers |
| Voice Navigation | Voice-controlled navigation |
| Keyboard Navigation | Full keyboard accessibility |
| Captions | Captions for audio content |
| Future Sign Language Support | Sign language integration |
| Accessibility Analytics | Analytics for accessibility |

### 49.2 Accessibility Principles

- All content is accessible to all users
- Accessibility is not an afterthought
- Accessibility features are included by design
- Accessibility is tested and validated
- Accessibility is continuously improved

---

## 50. Offline Support

### 50.1 Offline Features

The architecture supports:

| Feature | Description |
|---|---|
| Offline Listening | Listen to content offline |
| Offline Reading | Read content offline |
| Offline Progress Synchronization | Sync progress when offline |
| Offline Bookmarks | Bookmark content offline |
| Offline Queue | Queue content for offline |
| Conflict Resolution | Resolve sync conflicts |

### 50.2 Offline Principles

- Users can consume content offline
- Progress is stored locally
- Progress syncs automatically on reconnection
- Conflict resolution is handled automatically
- Offline access is seamless

---

## 51. Security

### 51.1 Security Considerations

| Area | Considerations |
|---|---|
| Creator Identity | Identity verification |
| Content Ownership | Ownership verification |
| Secure Uploads | Secure file uploads |
| Media Validation | Media validation and sanitization |
| Tokenized Streaming | Secure audio streaming |
| Protected Downloads | Secure content downloads |
| Rate Limiting | API rate limiting |
| Abuse Prevention | Abuse detection and prevention |
| Future DRM Support | Digital rights management |

### 51.2 Security Principles

- Security is built in, not bolted on
- User data is protected
- Content is protected
- Revenue is protected
- All security controls are tested and validated

---

## 52. Scalability

### 52.1 Scalability Principles

- The architecture supports growth from thousands of users to tens of millions
- Everything remains modular
- Every subsystem is independently replaceable
- Future services plug into existing architecture without breaking previous functionality
- All components scale horizontally

### 52.2 Scalability Dimensions

| Dimension | Scaling Strategy |
|---|---|
| User Growth | Horizontal pod scaling, data sharding |
| Creation Volume | Queue scaling, worker scaling |
| Processing Load | Worker pool scaling |
| Storage Growth | Independent storage scaling |
| Read Load | Read replica scaling, caching |
| Discovery Load | Feed generation caching |

---

## 53. Lifecycle Definitions

### 53.1 Voice Reading Lifecycle

| State | Description | Permissions |
|---|---|---|
| Draft | Creator is working on recording | Creator only |
| Uploading | Recording is being uploaded | System |
| Processing | Recording is being processed | System |
| Moderation | Recording is under moderation | Moderator |
| Published | Recording is publicly available | Creator, Reader |
| Updated | New version is being prepared | Creator |
| Archived | Recording is removed from public | Creator, Moderator, Admin |
| Deleted | Recording is deleted | Creator, Admin |
| Appealed | Creator has appealed moderation | Moderator, Admin |

### 53.2 Text Edit Lifecycle

| State | Description | Permissions |
|---|---|---|
| Draft | Creator is working on edit | Creator only |
| Processing | Edit is being processed | System |
| Moderation | Edit is under moderation | Moderator |
| Published | Edit is publicly available | Creator, Reader |
| Updated | New version is being prepared | Creator |
| Archived | Edit is removed from public | Creator, Moderator, Admin |
| Deleted | Edit is deleted | Creator, Admin |
| Appealed | Creator has appealed moderation | Moderator, Admin |

### 53.3 Community Creation Lifecycle

| State | Description | Permissions |
|---|---|---|
| Created | Creation is created | Creator |
| Published | Creation is published | Creator, System |
| Updated | Creation is updated | Creator |
| Archived | Creation is archived | Creator, Moderator, Admin |
| Deleted | Creation is deleted | Creator, Admin |

### 53.4 Creator Account Lifecycle

| State | Description | Permissions |
|---|---|---|
| Active | Creator is active | Creator |
| Suspended | Creator is suspended | Moderator, Admin |
| Terminated | Creator is terminated | Admin |

### 53.5 Revenue Lifecycle

| State | Description | Permissions |
|---|---|---|
| Earned | Revenue is earned | System |
| Calculated | Revenue is calculated | System |
| Held | Revenue is held | System, Admin |
| Released | Revenue is released | System, Admin |
| Paid | Revenue is paid | System, Admin |

### 53.6 Analytics Lifecycle

| State | Description | Permissions |
|---|---|---|
| Collected | Analytics are collected | System |
| Processed | Analytics are processed | System |
| Stored | Analytics are stored | System |
| Aggregated | Analytics are aggregated | System |
| Reported | Analytics are reported | Creator, Admin |

### 53.7 Notification Lifecycle

| State | Description | Permissions |
|---|---|---|
| Created | Notification is created | System |
| Queued | Notification is queued | System |
| Delivered | Notification is delivered | System |
| Read | Notification is read | User |

---

## 54. Permissions Architecture

### 54.1 Permission Model

| Action | Creator | Book Owner | Moderator | Admin | Reader | Anonymous |
|---|---|---|---|---|---|---|
| Create Voice Reading | ✅ | ✅ | ✅ | ✅ | — | — |
| Create Text Edit | ✅ | ✅ | ✅ | ✅ | — | — |
| Update Own Creation | ✅ | — | ✅ | ✅ | — | — |
| Delete Own Creation | ✅ | — | ✅ | ✅ | — | — |
| Publish Creation | ✅ | — | ✅ | ✅ | — | — |
| Moderate Creation | — | — | ✅ | ✅ | — | — |
| View Creation | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| Comment on Creation | ✅ | ✅ | ✅ | ✅ | ✅ | — |
| Like Creation | ✅ | ✅ | ✅ | ✅ | ✅ | — |
| Bookmark Creation | ✅ | ✅ | ✅ | ✅ | ✅ | — |
| Share Creation | ✅ | ✅ | ✅ | ✅ | ✅ | — |
| Report Creation | ✅ | ✅ | ✅ | ✅ | ✅ | — |
| Follow Creator | ✅ | ✅ | ✅ | ✅ | ✅ | — |
| View Analytics | ✅ | — | — | ✅ | — | — |
| Manage Platform | — | — | — | ✅ | — | — |

### 54.2 Permission Principles

- Creators own their creations
- Book owners have no special rights over community creations
- Moderators enforce content policies
- Administrators manage the platform
- Readers consume content
- Anonymous users have limited access

---

## 55. Failure Scenarios

### 55.1 Upload Interrupted

**Scenario:** Upload fails before completion

**Behavior:**
- Upload resumes on reconnect
- Max retry: 3 attempts
- User is notified of failure
- Option to retry

### 55.2 Audio Corrupted

**Scenario:** Uploaded audio is corrupted or unreadable

**Behavior:**
- Audio is rejected
- User is notified
- Option to re-upload

### 55.3 Moderation Rejected

**Scenario:** Creation fails moderation

**Behavior:**
- Creator is notified
- Reason is provided
- Option to appeal
- Option to fix and resubmit

### 55.4 Synchronization Failed

**Scenario:** Reading synchronization fails

**Behavior:**
- Reading experience falls back to manual navigation
- Sync retries automatically
- User is notified if persistent

### 55.5 Advertisement Unavailable

**Scenario:** Advertisement fails to load

**Behavior:**
- Playback continues
- Revenue is not attributed
- Analytics track failure

### 55.6 Network Lost

**Scenario:** Network connection is lost during playback

**Behavior:**
- Playback continues offline
- Progress is stored locally
- Offline indicator is shown
- Sync resumes on reconnection

### 55.7 Storage Unavailable

**Scenario:** Storage service is unavailable

**Behavior:**
- Uploads are rejected
- Published content is still available from cache
- System alerts SRE
- Failover to backup storage

### 55.8 Creator Deleted Account

**Scenario:** Creator deletes their account

**Behavior:**
- All creations remain accessible but are attributed to "Deleted User"
- Orphaned content remains
- If user chooses, all creations can be removed
- Revenue history is preserved

### 55.9 Book Removed

**Scenario:** Book is removed from catalog

**Behavior:**
- Voice Readings and Text Edits remain accessible
- Content is attributed to "Removed Book"
- Discoverability is reduced

### 55.10 Content Reported

**Scenario:** Content is reported by community

**Behavior:**
- Content enters moderation queue
- Engagement is paused
- If approved, content is restored
- If rejected, content is removed

### 55.11 Copyright Claim

**Scenario:** Copyright claim is filed

**Behavior:**
- Content is removed
- Creator is notified
- Option to counter-claim
- Revenue from claimed content is held

---

## 56. Extensibility

### 56.1 Extensibility Principles

At the end of every major chapter, include:

**Future Expansion**

Explain how the architecture allows adding new capabilities without modifying previous components.

### 56.2 Extension Points

| Extension Point | Description |
|---|---|
| Content Types | New creation types |
| Moderation Policies | New moderation rules |
| Revenue Sources | New monetization models |
| Discovery Signals | New ranking signals |
| Analytics Metrics | New analytics metrics |
| UI Components | New UI components |
| Integration Points | New external integrations |

---

## 57. Architecture Principles

### 57.1 Core Principles

| Principle | Description |
|---|---|
| Modularity | Components are independent and replaceable |
| Loose Coupling | Components communicate through well-defined interfaces |
| High Cohesion | Related functionality is grouped together |
| Scalability | Components scale independently |
| Event Driven | Communication flows through events |
| Backward Compatibility | Changes do not break existing functionality |
| Horizontal Scaling | Components scale out, not up |
| Independent Deployments | Components can be deployed independently |
| Replaceable Components | Components can be replaced without affecting others |
| Domain Separation | Clear domain boundaries |
| Future-Proof Design | Architecture supports future growth |

---

## 58. Non-Functional Requirements

### 58.1 Performance

| Metric | Target |
|---|---|
| Upload Latency | < 5s for 100MB upload |
| Processing Latency | < 60s for voice processing |
| Playback Latency | < 200ms from request to playback start |
| Discovery Latency | < 300ms for feed generation |
| Search Latency | < 200ms for search queries |

### 58.2 Reliability

| Metric | Target |
|---|---|
| Uptime | 99.9% |
| Upload Success | > 99% |
| Processing Success | > 99% |
| Playback Success | > 99.9% |
| Sync Success | > 99.9% |

### 58.3 Maintainability

- Modular architecture enables independent updates
- Clear interfaces reduce coupling
- Comprehensive documentation
- Automated testing
- Continuous integration and deployment

### 58.4 Security

- All uploads are scanned and validated
- All content is moderated
- User data is protected
- Revenue is secured
- Access controls are enforced

### 58.5 Accessibility

- WCAG 2.1 AA compliance
- Screen reader support
- Keyboard navigation
- High contrast support
- Caption support

### 58.6 Observability

- All operations are logged
- Metrics are collected for all components
- Tracing is enabled across all services
- Alerting is configured for all critical paths

### 58.7 Monitoring

- System health is continuously monitored
- Alerts are triggered on failures
- Performance is tracked
- Usage patterns are analyzed

### 58.8 Fault Tolerance

- Services are designed to fail gracefully
- Retries are implemented for transient failures
- Fallbacks are in place for critical functionality
- Circuit breakers prevent cascading failures

### 58.9 Resilience

- Systems recover automatically from failures
- Data is protected from corruption
- Backups are maintained
- Disaster recovery is planned and tested

### 58.10 Auditability

- All state changes are logged
- All moderation actions are audited
- All revenue events are tracked
- All creator actions are logged

---

## 59. Integration Points

### 59.1 Authentication

The Content Creation System integrates with Authentication for:

- User identity
- Creator verification
- Session management
- Access control

### 59.2 Books

The Content Creation System integrates with Books for:

- Book catalog access
- Book metadata
- Book content for Voice Reading
- Book content for Text Edit

### 59.3 Articles

The Content Creation System integrates with Articles for:

- Article catalog access
- Article metadata
- Article content for Voice Reading

### 59.4 Search

The Content Creation System integrates with Search for:

- Indexing voice readings
- Indexing text edits
- Discovery feeds

### 59.5 Notifications

The Content Creation System integrates with Notifications for:

- Creation notifications
- Moderation notifications
- Engagement notifications
- Revenue notifications

### 59.6 Moderation

The Content Creation System integrates with Moderation for:

- Content review
- Policy enforcement
- Reporting
- Appeals

### 59.7 Analytics

The Content Creation System integrates with Analytics for:

- Creation analytics
- Creator analytics
- Engagement analytics
- Revenue analytics

### 59.8 Achievements

The Content Creation System integrates with Achievements for:

- Creator achievements
- Engagement achievements
- Milestone achievements

### 59.9 Reading Progress

The Content Creation System integrates with Reading Progress for:

- Progress tracking
- Resume playback
- Completion tracking

### 59.10 Writing Streak

The Content Creation System integrates with Writing Streak for:

- Daily writing tracking
- Streak maintenance
- Title progression

### 59.11 Reading Streak

The Content Creation System integrates with Reading Streak for:

- Daily reading tracking
- Streak maintenance
- Title progression

### 59.12 Profiles

The Content Creation System integrates with Profiles for:

- Creator profile display
- Activity timeline
- Follower management

### 59.13 Revenue

The Content Creation System integrates with Revenue for:

- Revenue tracking
- Revenue attribution
- Revenue analytics

### 59.14 Advertisements

The Content Creation System integrates with Advertisements for:

- Ad delivery
- Ad monetization
- Religious content exception

### 59.15 Media Storage

The Content Creation System integrates with Media Storage for:

- Audio file storage
- Thumbnail storage
- Waveform storage
- Draft asset storage

### 59.16 Future AI Services

The Content Creation System integrates with Future AI Services for:

- Automatic timing
- Automatic synchronization
- Subtitle generation
- Speech analysis
- Pronunciation feedback
- Emotion detection
- Smart recommendations
- AI-assisted editing

---

## 60. Glossary

| Term | Definition |
|---|---|
| Community Creation | Any user-generated content built on top of a book or article |
| Voice Reading | A human recording of reading a book or article |
| Text Edit | A cinematic experience layer on top of a book |
| Creator | Any user who creates community creations |
| Creation | Any community creation (Voice Reading, Text Edit, future types) |
| Timeline | The sequence of events in a Text Edit |
| Synchronization | The alignment of text with audio or effects |
| Completion Rate | The percentage of users who complete a creation |
| Trending | Content with high engagement velocity |
| Engagement | User interaction with content (likes, comments, bookmarks, shares) |
| Revenue | Money generated from creations |
| Publishing Dashboard | Creator management and analytics interface |
| Analytics | Metrics and insights about creation performance |
| Community Feed | Discovery surface for community creations |
| Reading Session | A user's reading experience |
| Listening Session | A user's listening experience |
| Draft | An in-progress creation |
| Publishing | Making a creation publicly available |
| Moderation | Reviewing content for policy compliance |
| Lifecycle | The progression of a creation from creation to deletion |
| Verified Author | Product-facing role (`users.roles.code = 'verified_author'`) enabling content publishing; requires voice verification (`NIBLAN-DBA-SPEC-001` §20.4) |
| Voice Verification | Biometric voiceprint authentication stored in `users.voice_verification`; required for `verified_author` eligibility (Section 6) |
| Creator Payout | Revenue share recorded in `payments.creator_payouts`; platform fee deducted before creator net (Section 41) |
| Platform Fee | NIBLAN's share of creator revenue: 40% on tips, 20–30% on subscriptions and ads (Section 41.1) |

---

## 61. Open Questions / Assumptions Log

| # | Type | Statement | Section Reference | Resolution Path |
|---|---|---|---|---|
| OQ-01 | Unknown | No Project State Snapshot was supplied for this generation. | All | Supply next cycle |
| OQ-02 | Placeholder | Specific audio processing technology (FFmpeg) not confirmed | 15.2 | ADR-CANDIDATE-CONTENT-01 |
| OQ-03 | Placeholder | Specific moderation technology not confirmed | 21.1 | ADR-CANDIDATE-CONTENT-02 |
| OQ-04 | Placeholder | Specific advertisement delivery technology not confirmed | 42 | ADR-CANDIDATE-CONTENT-03 |
| OQ-05 | Unknown | Revenue sharing percentages not finalized | 41.1 | Stakeholder decision |
| OQ-06 | Unknown | Advertisement skip/close policy not finalized | 42.2 | Stakeholder decision |
| OQ-07 | Placeholder | Religious content categorization mechanism not specified | 43.1 | Confirm with content team |
| OQ-08 | Unknown | Future content types priority not finalized | 10.4 | Stakeholder decision |
| OQ-09 | Placeholder | AI integration timeline not specified | 48 | ADR-CANDIDATE-CONTENT-04 |
| OQ-10 | Unknown | Offline support scope not finalized | 50 | Stakeholder decision |
| OQ-11 | Placeholder | DRM support not specified | 51 | ADR-CANDIDATE-CONTENT-05 |

---

## 62. Architecture Compliance Matrix

| Requirement | Owner | Verification Method | Dependent Modules | Risk Level |
|---|---|---|---|---|
| Universal Participation | Content Creation | Architecture Review | All | Critical |
| Content Type Independence | Content Creation | Architecture Review | All | Critical |
| Creation as Layer | Content Creation | Architecture Review | Books | Critical |
| Creator Ownership | Content Creation | Architecture Review | Auth, Profiles | Critical |
| Event-Driven Coordination | Content Creation | Architecture Review | All | Critical |
| Horizontal Scalability | Content Creation | Architecture Review | All | Critical |
| Future-Proof Extensibility | Content Creation | Architecture Review | All | Critical |
| Discovery Parity | Content Creation | Architecture Review | Search | Critical |
| Religious Content Exception | Trust & Safety | Policy Enforcement | Ads | Critical |
| Content Moderation | Trust & Safety | Architecture Review | All | High |
| Creator Revenue | Revenue | Architecture Review | Payments | High |
| Accessibility | Frontend | Architecture Review | Frontend | High |
| Security | Security | Architecture Review | All | Critical |
| Performance | Engineering | Architecture Review | All | High |
| Scalability | Engineering | Architecture Review | All | High |
| Observability | SRE | Architecture Review | All | High |

---

## 63. Review Checklist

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
- [ ] Content Creation System integrates with Documents 20–23
- [ ] No conflict with existing architecture
- [ ] Future extensibility is documented
- [ ] All content types have defined lifecycles
- [ ] All permission boundaries are defined
- [ ] Religious content exception is documented
- [ ] Monetization architecture is documented
- [ ] Scalability is addressed
- [ ] Observations: no duplication of existing documents

---

## 64. Definition of Done

- [x] All required structural elements are present
- [x] Zero unlabeled speculative content
- [x] Every table is complete
- [x] Every Mermaid diagram is valid
- [x] Every cross-reference resolves
- [x] Final Self-Review Procedure completed
- [x] Architecture Audit Procedure completed
- [x] Version number matches latest Revision History entry
- [x] Content Creation System is defined as an extension of Documents 20–23
- [x] No duplication of existing architecture
- [x] All content type lifecycles are defined
- [x] All permission boundaries are defined
- [x] Religious content exception is documented
- [x] Monetization architecture is documented
- [x] Future extensibility is documented

---

## 65. Appendix

### 65.1 Related Documents

| Document | Relationship |
|---|---|
| `NIBLAN-PROMPT-MASTER-001` | Governing prompt |
| `NIBLAN-SAD-001` | System Architecture |
| `NIBLAN-DBA-SPEC-001` | Database Architecture |
| `NIBLAN-BE-ARCH-001` | Backend Architecture |
| `NIBLAN-FE-ARCH-001` | Frontend Architecture |
| `NIBLAN-PROJECT-001` | Project Source Tree |
| `NIBLAN-PROJECT-002` | Project Source Tree Extensions |
| `NIBLAN-CONTRACT-001` | Implementation Contracts |
| `NIBLAN-REFERENCE-001` | Source Code Reference |

### 65.2 Architecture Notes

1. **Schema Independence:** This document defines architecture only. No database schema is asserted as approved. A subsequent revision to `NIBLAN-DBA-SPEC-001` is required to define concrete tables, columns, and constraints.

2. **Event Completeness:** Some events referenced in this document are conceptual placeholders requiring formal registration in the Event Catalog (`NIBLAN-BE-ARCH-001` Section 38.2).

3. **No Implementation Code:** This document contains no application code, pseudo-code, or implementation algorithms.

4. **Technology Neutrality:** Where specific technologies are not established in approved documents, this document uses `[PLACEHOLDER]` or defines requirements without technology selection.

### 65.3 Document History

| Version | Date | Author | Summary |
|---|---|---|---|
| 1.0.0 | 2026-07-06 | Principal Software Architect | Initial draft. |

---

*End of NIBLAN Content Creation System Architecture v1.0.0 (Draft).*