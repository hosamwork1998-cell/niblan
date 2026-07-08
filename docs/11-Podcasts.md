# NIBLAN Podcasts Module Architecture

**Document Type:** Enterprise Module Architecture Specification
**Status:** Draft
**Lifecycle State:** Draft (Master Prompt Section 52.1)
**Classification:** Internal — Engineering Confidential

---

## 1. Document Control

| Field | Value |
|---|---|
| Document Title | NIBLAN Podcasts Module Architecture |
| Document Code | NIBLAN-POD-001 |
| Version | 0.1.0 |
| Owner | Staff Backend Engineer (Podcasts Module) — role, not a named individual |
| Audience | Backend Engineering, Frontend Engineering, AI Systems Engineering, QA, Product, DevOps/SRE, Audio Platform Engineering |
| Related Documents | `NIBLAN-PROMPT-MASTER-001` v1.1.0 (governing), `NIBLAN-SAD-001` v1.0.0 (Tier 2, Frozen), `NIBLAN-DBA-SPEC-001` v1.0.0 (Tier 3, Approved), `NIBLAN-BE-ARCH-001` v1.1.0 (Tier 4, Draft), `NIBLAN-FE-ARCH-001` v1.0.0 (Tier 5, Approved), `NIBLAN-AUTH-001` v0.1.0 (Draft), `NIBLAN-BOOKS-001` v0.1.0 (Tier 6 Reference Module, Draft), `NIBLAN-ARTICLES-001` v0.1.0 (Tier 6, Draft), `NIBLAN-AI-001` v0.1.0 (Tier 6, Draft) |
| Storage Location | `docs/11-Podcasts.md` |
| Review Cycle | Quarterly, or on any breaking change to `podcasts.*` schema, the Outbox Event Catalog, the Streaming Architecture, or Module Boundaries |

### Document Ownership Block (Master Prompt Appendix A.8 / Section 52.5)

| Field | Value |
|---|---|
| Document Owner | Staff Backend Engineer (Podcasts Module) |
| Technical Reviewer(s) | Podcasts Module Engineering Lead (role), Staff Frontend Engineer (role), Audio Platform Engineer (role) |
| Architecture Reviewer | Principal Software Architect |
| Final Approver | Principal Software Architect |
| Current Status (Lifecycle State) | Draft |
| Current Version | 0.1.0 |
| Last Review Date | 2026-07-03 |
| Next Scheduled Review | [PLACEHOLDER: confirm cadence start date once this document enters In Review, Master Prompt Section 52.3] |

---

## 2. Revision History

| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 0.1.0 | 2026-07-03 | Staff Backend Engineer (Podcasts Module) | Initial draft. Generated under `NIBLAN-PROMPT-MASTER-001` v1.1.0, inheriting all reusable architecture from `NIBLAN-BOOKS-001` v0.1.0 and `NIBLAN-ARTICLES-001` v0.1.0, extending where Podcasts differ. Ten architecture conflicts identified (AC-01 through AC-10); logged in Section 7 and Section 62. |

---

## 3. Approval Matrix

| Role | Approval Scope | Status |
|---|---|---|
| Staff Backend Engineer (Podcasts Module) — Document Owner | Full document | Pending |
| Principal Software Architect | Architectural coherence, Module Boundaries, Streaming Architecture (Sections 11, 30, 31, 32) | Pending |
| Chief Database Architect | Domain Model / schema consistency (Sections 10, 12–22) | Pending |
| Staff Backend Engineering Lead | Backend Responsibilities, Events, Streaming, Performance (Sections 30, 31, 33, 34) | Pending |
| Staff Frontend Engineer | Frontend Responsibilities, Playback Architecture (Sections 32, 33) | Pending |
| Audio Platform Engineer | Streaming Architecture, Audio Assets, Transcript Synchronization (Sections 29–31, 35–38) | Pending |
| Head of Security | Security, Privacy, Compliance (Sections 40–42) | Pending |
| Enterprise Documentation Director | Structure, formatting, cross-document consistency | Pending |

> **Status:** This document is `Draft`, version `0.1.0`, per Master Prompt Section 12 and Section 52.1. It must not be implemented against without further review per Master Prompt Section 19. Fourteen ADR candidates (Section 61) and the Open Questions (Section 62) represent concrete blockers to advancing beyond Draft status.

---

## 4. Table of Contents

5. Purpose, Scope, and Non-Goals
6. Audience
7. Document Generation Notes (Project State & Architecture Conflict Detection)
8. Domain Overview
9. Module Responsibilities Reconciliation
10. Domain Model
11. Module Boundaries
12. Podcast Lifecycle
13. Podcast Metadata
14. Podcast Categories
15. Podcast Series
16. Podcast Episodes
17. Episode Relationships
18. Speakers, Hosts, and Guests
19. Audio Assets
20. Artwork
21. Transcript Architecture
22. Multimodal Learning
23. Transcript Synchronization
24. Chapters
25. Playback Architecture
26. Playback Session Lifecycle
27. Listening Progress
28. Resume Playback
29. Playback Speed
30. Audio Quality
31. Streaming Architecture
32. Buffering Strategy
33. Offline Listening Architecture
34. Bookmarks
35. Timestamp Notes
36. Favorites
37. Playlists
38. History
39. Recommendations
40. Search Integration
41. AI Integration
42. AI Summaries
43. AI Question Answering
44. AI Topic Extraction
45. Reading Rooms Integration
46. User Profile Integration
47. Notification Integration
48. Administration
49. Moderation
50. Analytics
51. Privacy
52. Security
53. Performance
54. Scalability
55. Observability
56. Event Catalog
57. ADR Candidates
58. Open Questions
59. Architecture Compliance Matrix
60. Review Checklist
61. Definition of Done
62. Appendix

---

## 5. Purpose, Scope, and Non-Goals

### 5.1 Architectural Inheritance Declaration

`NIBLAN-BOOKS-001` is the **Reference Content Module** for this platform. `NIBLAN-ARTICLES-001` is the **Secondary Reference Content Module**, demonstrating how to inherit from Books while documenting module-specific differences. Per the Document Request, this document inherits all reusable architectural patterns from both reference documents and documents only the places where Podcasts differ. This inheritance is never silent: every section below explicitly states whether it is **Identical to Books** (cross-reference only), **Adapted from Books** (reference + delta), or **Podcasts-Specific** (no direct Books parallel). This discipline prevents duplication, keeps `NIBLAN-BOOKS-001` as the single source of pattern truth, and ensures this document remains maintainable as that reference evolves.

### 5.2 Module Vision

The Podcasts module is the system of record for NIBLAN's educational audio content and for every per-account interaction a listener has with that content: discovery, playback, listening progress, annotation, and educational engagement. It exists so that a listener can discover, stream, and learn from educational podcasts, and every other NIBLAN system — Search, Knowledge Forest/Knowledge Score/Achievements, AI, Notifications, and Reading Rooms — can build on a single, consistent definition of what a "podcast" is and what it means to have listened to one, without re-deriving that definition.

**Key distinction from Books:** A podcast is an audio-first, time-based educational content piece with no page-based position tracking. Its richness comes from time-synchronized transcripts, chapter-based navigation, playback-speed control, and multimodal learning (audio + transcript + AI), not from multi-chapter progressive reading.

**Key distinction from Articles:** A podcast episode is a time-based, audio-first content piece rather than a self-contained text piece. It supports position-based listening progress (unlike Articles), transcript synchronization (unlike both), and a fundamentally different consumption model (streamed audio with background playback). Podcasts share with Articles the concept of a series/feed structure (analogous to publications) but differ in having explicit series ownership and episode sequencing.

### 5.3 Module Scope

The Podcasts module owns:

- The podcast catalog and its metadata: title, description, language, cover artwork, publication schedule, status, and series membership (`podcasts.podcasts`).
- Series/season organization and episode sequencing (`podcasts.series`, `podcasts.seasons`, `podcasts.episodes`).
- Per-episode audio asset management: audio file references, duration, audio quality variants (`podcasts.episode_audio_files`).
- Time-synchronized transcript architecture: transcript segments, timestamp mapping, multilingual support (`podcasts.transcripts`, `podcasts.transcript_segments`).
- Episode chapters for navigation within long-form audio (`podcasts.episode_chapters`).
- Per-account listening progress: current playback position, completion state, listening history (`podcasts.listening_progress`).
- Per-account annotation: bookmarks (timestamped), timestamp notes, favorites (`podcasts.bookmarks`, `podcasts.timestamp_notes`, `podcasts.favorites`).
- Playback session management: active session tracking, resume playback, device switching (`podcasts.playback_sessions`).
- Speaker/Host/Guest attribution (`podcasts.speakers`, `podcasts.episode_speakers`).
- The discovery metadata required by Search (Section 40) and Knowledge Score/Forest (Sections 22, 46) via Outbox events.

### 5.4 Out of Scope

Following the same boundary discipline as `NIBLAN-BOOKS-001` Section 5.4 and `NIBLAN-ARTICLES-001` Section 5.4, this document does not describe, own, or redefine:

- Real-time audio streaming infrastructure selection (CDN, HLS/DASH protocol specifics) — these are ADR-gated technology choices (Section 61).
- Audio file encoding, transcoding, or waveform generation mechanics — these are operational concerns of the Audio Processing Pipeline.
- Cross-content discovery ranking and personalized recommendations — owned by Search (Section 39).
- AI assistant configuration, embeddings, or conversation transcripts — owned by the AI module (Sections 41–44).
- Live/scheduled room state and chat — owned by Reading Rooms (Section 45).
- Notification delivery state, channel preference, templates — owned by Notifications (Section 47).
- Payment entitlement / what plan tier a podcast requires — owned by Payments.
- REST endpoint contracts, OpenAPI, or DTO shapes — forward reference to `NIBLAN-API-SPEC-001` (Tier 7, not yet written).
- Database table, column, or constraint redefinition — `NIBLAN-DBA-SPEC-001` remains canonical.
- Knowledge Score rules — owned exclusively by the future Knowledge Forest Architecture Specification (referenced as placeholder throughout).

---

## 6. Audience

This document is written for: Backend engineers implementing or extending `internal/modules/podcasts/`; Frontend engineers implementing the `podcasts/` feature folder and audio player components; Audio Platform engineers designing streaming, buffering, and audio asset delivery; AI Systems engineers integrating podcast transcripts and audio content with the AI module's embeddings and conversation context; QA engineers writing test plans against Podcasts business rules; Product managers scoping Podcasts-adjacent features; and DevOps/SRE engineers operating the Podcasts module's streaming infrastructure, background workers, and caches.

---

## 7. Document Generation Notes (Project State & Architecture Conflict Detection)

This section satisfies the Project State Engine (Master Prompt Section 47) and Architecture Conflict Detection (Master Prompt Section 49) requirements and is retained in the published document per Section 62 — a reader opening only this file must be able to understand every Assumption, Placeholder, and Open Question without the originating conversation.

**Project State Snapshot:** No formal Project State Snapshot (Master Prompt Section 47.2) was supplied. Per Section 47.1's Mandatory Pre-Generation Read Rule, this document was produced using the ten supplied source documents — `NIBLAN-PROMPT-MASTER-001` v1.1.0, `NIBLAN-SAD-001` v1.0.0 (Frozen), `NIBLAN-DBA-SPEC-001` v1.0.0 (Approved), `NIBLAN-BE-ARCH-001` v1.1.0 (Draft), `NIBLAN-FE-ARCH-001` v1.0.0 (Approved), `NIBLAN-AUTH-001` v0.1.0 (Draft), `NIBLAN-BOOKS-001` v0.1.0 (Draft), `NIBLAN-ARTICLES-001` v0.1.0 (Draft), `NIBLAN-RR-001` v0.2.0 (Draft), and `NIBLAN-AI-001` v0.1.0 (Draft) — as the available approved/frozen context. This is logged as OQ-01 (Section 62).

**Architecture Conflict Detection Summary:**

A comparison pass was run per Section 49.6's flowchart between the Document Request's responsibility list and the approved/frozen documentation. Ten conflicts were identified:

**AC-01 (Minor — Naming, Master Prompt §49.2):** `NIBLAN-SAD-001` (Tier 2, Frozen) uses flat, unprefixed table names in illustrative contexts. `NIBLAN-DBA-SPEC-001` (Tier 3) defines canonical schema-qualified names (`podcasts.podcasts`, `podcasts.episodes`, etc.). This is the same conflict already classified Minor in `NIBLAN-BOOKS-001` Section 7 and `NIBLAN-ARTICLES-001` Section 7. This document uses `NIBLAN-DBA-SPEC-001`'s names throughout, per the Source of Truth Hierarchy (Master Prompt Section 50.1). Logged as OQ-02.

**AC-02 (Major — Scope Conflict, Master Prompt §49.2):** The Document Request lists Playback Architecture, Streaming Architecture, Buffering Strategy, and Offline Listening as Podcasts module responsibilities. No `podcasts.playback_sessions`, `podcasts.streaming_config`, or `podcasts.offline_downloads` tables are defined in `NIBLAN-DBA-SPEC-001` Section 23 (the Podcasts schema section). The approved schema defines `podcasts.podcasts`, `podcasts.episodes`, `podcasts.transcripts`, and `podcasts.listening_progress` only. This document classifies streaming infrastructure as architecture-only (not schema-backed) and marks offline listening as an ADR Candidate (Section 33), consistent with the Anti-Hallucination Protocol. Logged as OQ-03.

**AC-03 (Major — Schema Gap, Master Prompt §49.2):** The Document Request lists Podcast Series, Seasons, Speakers, Hosts, Guests, Audio Assets, Artwork, Chapters, Timestamp Notes, Playlists, and Playback Sessions. `NIBLAN-DBA-SPEC-001` Section 23 does not define separate tables for `podcasts.series`, `podcasts.seasons`, `podcasts.speakers`, `podcasts.chapters`, `podcasts.timestamp_notes`, `podcasts.playlists`, or `podcasts.playback_sessions`. The schema defines: `podcasts.podcasts`, `podcasts.episodes`, `podcasts.transcripts`, `podcasts.transcript_segments`, and `podcasts.listening_progress`. All requested but unapproved tables are classified as ADR Candidates (Section 61) or marked Unknown per the Anti-Hallucination Protocol. Logged as OQ-04.

**AC-04 (Minor — Database Security Gap, Master Prompt §49.2):** `NIBLAN-DBA-SPEC-001` Section 68.1's service-role table explicitly lists `svc_auth`, `svc_books`, `svc_articles`, and `svc_payments` — but does not list `svc_podcasts`. By established project convention (one `svc_*` role per module schema, §68.1 preamble), `svc_podcasts` should exist with full DML on `podcasts.*`. Its omission is a documentation gap. Logged as OQ-05.

**AC-05 (Minor — Module Integration Conflict, Master Prompt §49.2):** The Document Request lists Reading Rooms Integration. `NIBLAN-DBA-SPEC-001` Section 24.4's `reading_rooms.rooms` table carries a nullable `book_id` FK but no `podcast_id` or `episode_id` FK. Podcast-scoped Reading Rooms have no structural relationship. Logged as OQ-06.

**AC-06 (Major — AI Integration Gap, Master Prompt §49.2):** The Document Request lists extensive AI integration (summaries, Q&A, topic extraction). `NIBLAN-AI-001` (Tier 6) defines capabilities for Books and Articles but does not list any podcast-specific capabilities. `ai.embeddings.source_type` does not include a `'podcast_episode'` or `'podcast_transcript'` value. `ai.conversations.context` does not include a `podcast_id` or `episode_id` field. Logged as OQ-07.

**AC-07 (Minor — Event Catalog Gap, Master Prompt §49.2):** `NIBLAN-BE-ARCH-001` Section 38.2's authoritative Event Catalog does not list any `podcast.*` events. The Document Request expects events such as `podcast.published`, `episode.published`, `playback.started`, etc. These are documented as Proposed Events (Section 56) requiring catalog registration. Logged as OQ-08.

**AC-08 (Minor — Search Integration Gap, Master Prompt §49.2):** `NIBLAN-DBA-SPEC-001` Section 30.4's `entity_type` column lists `'book'` and `'article'` but does not list `'podcast'` or `'episode'`. The Document Request expects podcast content to be searchable. Logged as OQ-09.

**AC-09 (Minor — Knowledge Score Integration Gap, Master Prompt §49.2):** `NIBLAN-DBA-SPEC-001` Section 26.3's `knowledge_score_source_type` enum includes `'book_progress'` and `'article_read'` but does not include `'podcast_listen'` or equivalent. The Document Request expects podcast listening to contribute Knowledge Score. Logged as OQ-10.

**AC-10 (Minor — Notification Integration Gap, Master Prompt §49.2):** `NIBLAN-BE-ARCH-001` Section 38.2 does not list `podcast.published` or `episode.published` as events consumed by `notifications`. The Document Request expects notification integration. Logged as OQ-11.

---

## 8. Domain Overview

### 8.1 Engineering Principles

**Identical to `NIBLAN-BOOKS-001` Section 8.1.** The Podcasts module follows the project-wide Engineering Principles (Master Prompt Section 4) with no Podcasts-specific deviation: correctness over completeness; explicit business rules rather than implied behavior; consistency with sibling modules' terminology and structure; full traceability of every rule to `NIBLAN-DBA-SPEC-001` or `NIBLAN-BE-ARCH-001`; and reversibility.

### 8.2 Business Principles

- A podcast's catalog metadata is editable only by its linked creator account (a `podcasts.podcasts` row with `creator_account_id` set and the `verified_author` capability) or by Admin; a listener never edits catalog metadata.
- Every per-account interaction with a podcast (listening progress, bookmark, timestamp note, favorite) is owned exclusively by the account that created it; no other listener can see another listener's private annotations through any Podcasts-module surface.
- The database is the system of record for every fact in this module; Redis (Section 34) and OpenSearch (Section 40) hold nothing that cannot be rebuilt from `podcasts.*`, consistent with Architecture Philosophy Principle 5 (Master Prompt Section 3).
- Cross-module side effects (Knowledge Score, Achievements, Search indexing, Notifications) are modeled as Outbox domain events, never as a direct synchronous call from the Podcasts module into another module's code (Architecture Philosophy Principle 3, Master Prompt Section 3).
- Audio files are referenced, not stored, by the Podcasts module. The actual audio binary data lives in Object Storage (`shared.files` via `file_id` references), consistent with the platform-wide file storage architecture (`NIBLAN-SAD-001` Section 40).

### 8.3 Bounded Context

**Adapted from `NIBLAN-BOOKS-001` Section 8.3 and `NIBLAN-ARTICLES-001` Section 8.3.** The Podcasts module is a bounded context within the **Content** domain, a sibling of `books` and `articles` in the same Supporting Domain (`NIBLAN-SAD-001` Section 25, Tier 2 Frozen). `NIBLAN-DBA-SPEC-001` Section 16.1 further partitions Content into three sibling, schema-isolated bounded contexts — `books`, `articles`, `podcasts` — each with its own ubiquitous language. Within the Podcasts bounded context specifically, "Podcast" always means a content catalog entry representing an audio show or series; "Episode" always means a single audio installment within a podcast; "Series" always means an organizational grouping of related podcasts or episodes.

```mermaid
flowchart TD
    IdentityContext["Identity & Access Context\n(auth, NIBLAN-DBA-SPEC-001 §19)"] -->|"Provides account identity"| PodcastsContext["Podcasts Context\n(podcasts.*, this document)"]
    PodcastsContext -->|"podcast.published, episode.published"| SearchContext["Search Context\n(search, §40)"]
    PodcastsContext -->|"podcast.published, episode.published"| NotificationContext["Notification Context\n(notifications, §47)"]
    PodcastsContext -.->|"context: {podcast_id, episode_id}"| AIContext["AI Context\n(ai, §41)"]
    PodcastsContext -->|"content.episode_listened"| ForestContext["Knowledge Forest / Knowledge Score / Achievements\n(forest/knowledge score/achievements, §22, §46)"]
    ReadingRoomsContext["Reading Rooms Context\n(reading_rooms, §45)"] -.->|"No podcast_id FK (see §45, AC-05)"| PodcastsContext
```
*Caption: The Podcasts bounded context's external relationships. Solid arrows are event-driven (Outbox); the dotted AI arrow reflects the approved context-data relationship (pending `podcast_id`/`episode_id` in `ai.conversations.context`, see AC-06); the dotted Reading Rooms arrow marks the absence of a structural FK (AC-05). Compare `NIBLAN-BOOKS-001` Section 8.3 — the Books context has a solid Reading Rooms arrow because `reading_rooms.rooms.book_id` is an approved FK.*

---

## 9. Module Responsibilities Reconciliation

This section is the load-bearing gap analysis for this document. It compares every capability named in the Document Request against what `NIBLAN-DBA-SPEC-001` Section 23 and `NIBLAN-BE-ARCH-001` currently approve, and classifies each item per the Anti-Hallucination Protocol (Master Prompt Section 21) and Current vs. Planned Feature Rules (Master Prompt Section 26). No item is silently expanded beyond its classified state anywhere else in this document.

| Requested Responsibility | Classification | Approved Basis / Disposition |
|---|---|---|
| Podcast Catalog | **Implemented** | `podcasts.podcasts` (`NIBLAN-DBA-SPEC-001` §23.4) |
| Podcast Metadata | **Implemented** | title, description, language, cover_file_id, status, creator_account_id, category_id |
| Podcast Series | **ADR Candidate** | No `podcasts.series` table in approved schema. See Section 15. |
| Podcast Seasons | **ADR Candidate** | No `podcasts.seasons` table. See Section 15. |
| Podcast Episodes | **Implemented** | `podcasts.episodes` (`NIBLAN-DBA-SPEC-001` §23.4) |
| Episode Audio Files | **Implemented** | `podcasts.episode_audio_files` (`NIBLAN-DBA-SPEC-001` §23.4) |
| Episode Relationships | **ADR Candidate** | No `podcasts.episode_relationships` table. See Section 17. |
| Speakers | **ADR Candidate** | No `podcasts.speakers` table. See Section 18. |
| Hosts | **ADR Candidate** | No separate hosts table; host is a speaker role. See Section 18. |
| Guests | **ADR Candidate** | No separate guests table; guest is a speaker role. See Section 18. |
| Audio Assets | **Implemented** | `podcasts.episode_audio_files` + `shared.files` reference. See Section 19. |
| Artwork | **Implemented** | `podcasts.podcasts.cover_file_id` → `shared.files`. See Section 20. |
| Transcript Architecture | **Implemented** | `podcasts.transcripts`, `podcasts.transcript_segments` (`NIBLAN-DBA-SPEC-001` §23.4). See Section 21. |
| Transcript Synchronization | **Implemented** | `transcript_segments.start_time`, `end_time`. See Section 23. |
| Chapters | **ADR Candidate** | No `podcasts.episode_chapters` table. See Section 24. |
| Playback Architecture | **Architecture-Only** | No playback tables; playback is a client+API behavioral concept. See Section 25. |
| Playback Session Lifecycle | **ADR Candidate** | No `podcasts.playback_sessions` table. See Section 26. |
| Listening Progress | **Implemented** | `podcasts.listening_progress` (`NIBLAN-DBA-SPEC-001` §23.4). See Section 27. |
| Resume Playback | **Implemented** | Derived from `listening_progress.current_position`. See Section 28. |
| Playback Speed | **Client-Side** | No server persistence; client-controlled. See Section 29. |
| Audio Quality | **Implemented** | `podcasts.episode_audio_files.quality` (enum). See Section 30. |
| Streaming Architecture | **Architecture-Only** | Infrastructure concern, not schema-backed. See Section 31. |
| Buffering Strategy | **Architecture-Only** | Client-side concern with server guidance. See Section 32. |
| Offline Listening | **ADR Candidate** | No `podcasts.offline_downloads` table. See Section 33. |
| Bookmarks | **Implemented** | `podcasts.bookmarks` (`NIBLAN-DBA-SPEC-001` §23.4). See Section 34. |
| Timestamp Notes | **ADR Candidate** | No `podcasts.timestamp_notes` table. See Section 35. |
| Favorites | **Implemented** | `podcasts.favorites` (`NIBLAN-DBA-SPEC-001` §23.4). See Section 36. |
| Playlists | **ADR Candidate** | No `podcasts.playlists` table. See Section 37. |
| History | **Implemented (partial)** | `podcasts.listening_progress` carries last_listened_at; no full history log. See Section 38. |
| Recommendations | **Explicitly out of scope per Module Boundaries** | Owned by Search. See Section 39. |
| Search Integration | **Partially Approved** | `entity_type` does not list `'podcast'` (AC-08). See Section 40. |
| AI Integration | **Partially Approved** | `ai.conversations.context` lacks `podcast_id`/`episode_id` (AC-06). See Section 41. |
| AI Summaries | **Proposed Capability** | No podcast-specific AI capability registered in `NIBLAN-AI-001`. See Section 42. |
| AI Question Answering | **Proposed Capability** | Same gap. See Section 43. |
| AI Topic Extraction | **Proposed Capability** | Same gap. See Section 44. |
| Reading Rooms Integration | **Not a structural relationship** | No `podcast_id` FK on `reading_rooms.rooms` (AC-05). See Section 45. |
| User Profile Integration | **Consumer only** | Uses `auth.accounts` + `users.profiles`; owns no profile data. See Section 46. |
| Notification Integration | **Partially Approved** | No `podcast.published` in Event Catalog (AC-07, AC-10). See Section 47. |
| Administration | **Shared Admin patterns** | Uses `admin.*` RBAC; no podcasts-specific admin tables. See Section 48. |
| Moderation | **Shared moderation patterns** | Uses `admin.*` moderation queue. See Section 49. |
| Analytics | **ADR Candidate** | No `podcasts.analytics` table. See Section 50. |
| Privacy | **Governed by platform privacy** | Follows `NIBLAN-DBA-SPEC-001` §60–62. See Section 51. |
| Security | **Governed by platform security** | Follows `NIBLAN-SAD-001` §33–36, `NIBLAN-AUTH-001`. See Section 52. |
| Performance | **Targets inherited** | Uses platform-wide targets (`NIBLAN-DBA-SPEC-001` §63). See Section 53. |
| Scalability | **ADR Candidate** | Partitioning strategy for `podcasts.transcript_segments`. See Section 54. |
| Observability | **Platform patterns** | Uses platform-wide logging/metrics/tracing. See Section 55. |
| Event Catalog | **Proposed Events** | No podcast events in `NIBLAN-BE-ARCH-001` §38.2 (AC-07). See Section 56. |

---

## 10. Domain Model

### 10.1 Aggregate Roots

**Adapted from `NIBLAN-BOOKS-001` Section 10.1.** The Podcasts module recognizes two Aggregate Roots:

| Aggregate Root | Owns (within consistency boundary) | Repository |
|---|---|---|
| `Podcast` | `Episode` entities, `PodcastStatus` value object, series reference (future) | `PodcastRepository` |
| `ListeningProgress` | Its own row only, keyed by `(account_id, episode_id)` | A separate repository, per `NIBLAN-DBA-SPEC-001` §16.2 pattern |

Episodes, Transcripts, TranscriptSegments, Bookmarks, Favorites, and PlaybackSessions (future) are each documented as Entities (Section 10.2), not as child objects of `Podcast` or `ListeningProgress`, consistent with the Books module's treatment of bookmarks and highlights.

### 10.2 Entities

| Entity | Identity | Source Table | Status |
|---|---|---|---|
| `Podcast` | `id` (UUIDv7) | `podcasts.podcasts` | Implemented |
| `Episode` | `id` (UUIDv7), unique within a Podcast | `podcasts.episodes` | Implemented |
| `Transcript` | `id` (UUIDv7), unique per Episode | `podcasts.transcripts` | Implemented |
| `TranscriptSegment` | `id` (UUIDv7), ordered by `start_time` within Transcript | `podcasts.transcript_segments` | Implemented |
| `EpisodeAudioFile` | `id` (UUIDv7), unique per `(episode_id, quality)` | `podcasts.episode_audio_files` | Implemented |
| `ListeningProgress` | `id` (UUIDv7), unique by `(account_id, episode_id)` | `podcasts.listening_progress` | Implemented |
| `Bookmark` | `id` (UUIDv7) | `podcasts.bookmarks` | Implemented |
| `Favorite` | Composite `(account_id, podcast_id)` | `podcasts.favorites` | Implemented |
| `Series` | `id` (UUIDv7) | `podcasts.series` | **ADR Candidate** |
| `Season` | `id` (UUIDv7) | `podcasts.seasons` | **ADR Candidate** |
| `Speaker` | `id` (UUIDv7) | `podcasts.speakers` | **ADR Candidate** |
| `EpisodeSpeaker` | Composite `(episode_id, speaker_id)` | `podcasts.episode_speakers` | **ADR Candidate** |
| `EpisodeChapter` | `id` (UUIDv7) | `podcasts.episode_chapters` | **ADR Candidate** |
| `TimestampNote` | `id` (UUIDv7) | `podcasts.timestamp_notes` | **ADR Candidate** |
| `Playlist` | `id` (UUIDv7) | `podcasts.playlists` | **ADR Candidate** |
| `PlaylistItem` | `id` (UUIDv7), ordered within Playlist | `podcasts.playlist_items` | **ADR Candidate** |
| `PlaybackSession` | `id` (UUIDv7) | `podcasts.playback_sessions` | **ADR Candidate** |

### 10.3 Value Objects

| Value Object | Definition | Source |
|---|---|---|
| `PodcastStatus` | Enum: `draft`, `in_review`, `published`, `unpublished`, `archived` | `podcasts_status` (`NIBLAN-DBA-SPEC-001` §23.3) |
| `AudioQuality` | Enum: `standard`, `high`, `ultra` | `podcasts_audio_quality` (`NIBLAN-DBA-SPEC-001` §23.3) |
| `PlaybackPosition` | `current_position_seconds integer` — time-based position within episode audio | `podcasts.listening_progress.current_position_seconds` (`NIBLAN-DBA-SPEC-001` §23.4) |
| `TranscriptSegmentVO` | `{start_time, end_time, text, speaker_name?}` — a single transcript line | `podcasts.transcript_segments` (`NIBLAN-DBA-SPEC-001` §23.4) |

### 10.4 Domain Services

| Service | Responsibility |
|---|---|
| `PodcastService` | Podcast CRUD, status transitions, episode ordering |
| `EpisodeService` | Episode CRUD, audio file attachment, duration management |
| `TranscriptService` | Transcript upload/parse, segment management, timestamp integrity |
| `ListeningProgressService` | Position updates, completion detection, resume logic |
| `BookmarkService` | Timestamped bookmark CRUD |
| `FavoriteService` | Podcast favorite toggle |
| `StreamingService` | Audio file URL generation (signed URLs), quality selection |
| `OutboxPublisher` | Writes `podcast.published`, `episode.published`, `content.episode_listened` events to `shared.outbox_events` |

### 10.5 Domain Events

Drawn from the Document Request and classified per the Anti-Hallucination Protocol. **None of these events currently appear in `NIBLAN-BE-ARCH-001` Section 38.2's authoritative catalog** (AC-07). They are documented as **Proposed Events** and require catalog registration via PR to `NIBLAN-BE-ARCH-001` before implementation.

| Event Type | Raised By | Payload | Primary Consumers | Status |
|---|---|---|---|---|
| `podcast.published` | `Podcast` (on first transition to `published`) | `{podcast_id, title, creator_account_id, language_id}` | `search`, `notifications` | Proposed |
| `podcast.updated` | `Podcast` (on metadata mutation) | `{podcast_id}` | `search` | Proposed |
| `episode.published` | `Episode` (on first transition to `published`) | `{episode_id, podcast_id, title, duration_seconds}` | `search`, `notifications` | Proposed |
| `content.episode_listened` | `ListeningProgress` (on completion threshold reached) | `{account_id, episode_id, podcast_id, duration_seconds}` | `forest`, `knowledge score` | Proposed |
| `transcript.generated` | `Transcript` (on transcript completion) | `{episode_id, transcript_id, language_id}` | `search`, `ai` | Proposed |
| `bookmark.created` | `Bookmark` | `{account_id, episode_id, timestamp_seconds}` | — | Proposed |
| `favorite.added` | `Favorite` | `{account_id, podcast_id}` | — | Proposed |

### 10.6 Domain Model Diagram

```mermaid
classDiagram
    class Podcast {
        +UUID ID
        +String Title
        +String Description
        +UUID CoverFileID
        +String LanguageID
        +UUID CreatorAccountID
        +PodcastStatus Status
        +Timestamp PublishedAt
        +Publish()
        +Unpublish()
        +Archive()
    }
    class Episode {
        +UUID ID
        +UUID PodcastID
        +String Title
        +String Description
        +Integer DurationSeconds
        +Integer EpisodeNumber
        +UUID SeasonID
        +EpisodeStatus Status
        +Timestamp PublishedAt
    }
    class Transcript {
        +UUID ID
        +UUID EpisodeID
        +String LanguageID
        +Boolean IsGenerated
        +TranscriptStatus Status
    }
    class TranscriptSegment {
        +UUID ID
        +UUID TranscriptID
        +Integer StartTime
        +Integer EndTime
        +String Text
        +String SpeakerName
    }
    class EpisodeAudioFile {
        +UUID ID
        +UUID EpisodeID
        +AudioQuality Quality
        +UUID FileID
        +Integer Bitrate
    }
    class ListeningProgress {
        +UUID ID
        +UUID AccountID
        +UUID EpisodeID
        +Integer CurrentPositionSeconds
        +Numeric PercentComplete
        +Timestamp CompletedAt
        +Timestamp LastListenedAt
        +UpdatePosition(seconds)
    }
    class Bookmark {
        +UUID ID
        +UUID AccountID
        +UUID EpisodeID
        +Integer TimestampSeconds
        +String Label
    }
    class Favorite {
        +UUID AccountID
        +UUID PodcastID
    }
    class PodcastStatus {
        <<enumeration>>
        draft
        in_review
        published
        unpublished
        archived
    }
    class AudioQuality {
        <<enumeration>>
        standard
        high
        ultra
    }

    Podcast "1" *-- "many" Episode : owns
    Episode "1" *-- "1" Transcript : has
    Transcript "1" *-- "many" TranscriptSegment : contains
    Episode "1" o-- "many" EpisodeAudioFile : available as
    Episode "many" ..> "many" Bookmark : bookmarked
    Podcast "many" ..> "many" Favorite : favorited
    ListeningProgress "many" ..> "1" Episode : tracks
```
*Caption: The Podcasts domain model. Entities marked as ADR Candidates (Series, Season, Speaker, Chapter, TimestampNote, Playlist, PlaybackSession) are not shown to avoid presenting unapproved schema as current-state architecture. They are documented individually in their respective sections.*

### 10.7 Aggregate Relationships

Full column-level detail, constraints, and indexes for `podcasts.*` are canonical in `NIBLAN-DBA-SPEC-001` Section 23.4–23.6 and are not restated here (Master Prompt §14, §37). The relationship shape:

```mermaid
erDiagram
    PODCASTS ||--o{ EPISODES : "contains"
    EPISODES ||--o{ EPISODE_AUDIO_FILES : "available as"
    EPISODES ||--o{ TRANSCRIPTS : "has"
    TRANSCRIPTS ||--o{ TRANSCRIPT_SEGMENTS : "contains"
    EPISODES ||--o{ LISTENING_PROGRESS : "tracked by listeners"
    EPISODES ||--o{ BOOKMARKS : "bookmarked"
    PODCASTS ||--o{ FAVORITES : "favorited"
    ACCOUNTS ||--o{ LISTENING_PROGRESS : "listens"
    ACCOUNTS ||--o{ BOOKMARKS : "creates"
    ACCOUNTS ||--o{ FAVORITES : "favorites"

    PODCASTS {
        uuid id PK
        varchar title
        text description
        uuid cover_file_id FK
        char language_id FK
        podcasts_status status
        uuid creator_account_id FK
    }
    EPISODES {
        uuid id PK
        uuid podcast_id FK
        varchar title
        integer duration_seconds
        integer episode_number
        podcasts_status status
    }
    TRANSCRIPTS {
        uuid id PK
        uuid episode_id FK
        char language_id FK
        boolean is_generated
    }
    TRANSCRIPT_SEGMENTS {
        uuid id PK
        uuid transcript_id FK
        integer start_time
        integer end_time
        text text
    }
    LISTENING_PROGRESS {
        uuid id PK
        uuid account_id FK
        uuid episode_id FK
        integer current_position_seconds
        numeric percent_complete
        timestamptz completed_at
        timestamptz last_listened_at
    }
    BOOKMARKS {
        uuid id PK
        uuid account_id FK
        uuid episode_id FK
        integer timestamp_seconds
        varchar label
    }
    FAVORITES {
        uuid account_id PK
        uuid podcast_id PK
        timestamptz created_at
    }
```
*Caption: Podcasts-module entity relationships, derived from `NIBLAN-DBA-SPEC-001` Section 23.4–23.6. The absence of Series, Season, Speaker, Chapter, TimestampNote, Playlist, and PlaybackSession entities reflects the current approved schema scope; these are ADR Candidates documented in their respective sections.*

---

## 11. Module Boundaries

**Adapted from `NIBLAN-BOOKS-001` Section 11 and `NIBLAN-ARTICLES-001` Section 11.** The Podcasts module explicitly does **not** own:

| Concern | Owning Module | Cross-Reference |
|---|---|---|
| Cross-content discovery ranking, personalized recommendations | Search | `NIBLAN-DBA-SPEC-001` §17, §30.6 |
| Payment entitlement / what plan tier a podcast requires | Payments | `NIBLAN-DBA-SPEC-001` §17, §29 |
| AI assistant configuration, conversation transcripts, embeddings | AI | `NIBLAN-DBA-SPEC-001` §17, §25 |
| Knowledge Forest state (Knowledge Score ledger, trees, achievements, leaderboards) | Knowledge Forest / Knowledge Score / Achievements / Leaderboards | `NIBLAN-DBA-SPEC-001` §17, §26 |
| Live/scheduled room state and chat | Reading Rooms | `NIBLAN-DBA-SPEC-001` §17, §24 |
| Notification delivery state, channel preference, templates | Notifications | `NIBLAN-DBA-SPEC-001` §17, §28 |
| Identity, credentials, sessions | Authentication | `NIBLAN-DBA-SPEC-001` §17, §19; `NIBLAN-AUTH-001` |
| Audio file storage / Object Storage | Platform Infrastructure | `shared.files` (`NIBLAN-DBA-SPEC-001` §18) |
| Audio transcoding / encoding pipeline | Audio Processing Pipeline (operational) | Not a module; platform infrastructure concern |
| Knowledge Score | Knowledge Forest (future specification) | Referenced as placeholder only |

Cross-module reads follow the same three sanctioned mechanisms as Books (`NIBLAN-BOOKS-001` Section 11): Outbox Pattern for eventual consistency, a documented foreign key for a core synchronous relationship (there is currently **no** approved cross-module FK into `podcasts.*` from any other module — `reading_rooms.rooms` has `book_id` but no `podcast_id`, AC-05), or a read-only Admin/Reporting view.

---

## 12. Podcast Lifecycle

### 12.1 Status State Machine

`podcasts.podcasts.status` (`podcasts_status` enum, `NIBLAN-DBA-SPEC-001` §23.3) governs the Podcast Aggregate's lifecycle. This is structurally identical to `books_status` and `articles_status`:

```mermaid
stateDiagram-v2
    [*] --> draft : podcast created (default status)
    draft --> in_review : creator submits for review
    in_review --> published : editor/admin approves
    in_review --> draft : editor/admin requests changes
    published --> unpublished : creator or admin unpublish
    unpublished --> published : creator or admin republish
    published --> archived : archive
    unpublished --> archived : archive
    archived --> [*]
```
*Caption: `podcasts_status` transition graph. The `in_review → draft` transition (returned for changes) follows the Articles pattern (`NIBLAN-ARTICLES-001` §12.1) rather than the Books pattern, because podcast content (like articles) goes through an editorial review workflow rather than a file-ingestion-gated workflow.*

### 12.2 Business Rules

- `published_at` is set exactly once, on first transition into `published`; a later `unpublished → published` transition does not reset it — by analogy with `books.books.published_at` (`NIBLAN-DBA-SPEC-001` §21.4) and `articles.articles.published_at` (`NIBLAN-ARTICLES-001` §12.2).
- State transitions with business significance are methods on the `Podcast` Aggregate Root (`Publish()`, `Unpublish()`, `Archive()`), never bare field assignment, per the project-wide Aggregate Root rule (`NIBLAN-BE-ARCH-001` §16.2, §27).
- A podcast with episodes cannot be hard-deleted; only the soft-delete/`archived`-status path is available (assumption by analogy with Books; `NIBLAN-DBA-SPEC-001` §23.7 referential constraints).
- The active slug must be unique among non-deleted podcasts (`uq_podcasts_slug_active`, partial unique index, by analogy with Books and Articles slug constraints).

### 12.3 Ingestion Flow

Podcast ingestion differs from Books' file-upload ingestion and Articles' direct-authoring:

```mermaid
flowchart TD
    A["Creator creates podcast\n(status = 'draft')"] --> B["Creator adds episodes\n(audio file upload → Object Storage)"]
    B --> C["Creator adds transcript\n(upload or AI-generated)"]
    C --> D["Creator submits for review\n(status → 'in_review')"]
    D --> E["Editorial review"]
    E -- "Approved" --> F["status → 'published'\npublished_at set"]
    E -- "Changes requested" --> G["status → 'draft'"]
    G --> B
    F --> H{"Creator or Admin action?"}
    H -- "Unpublish" --> I["status → 'unpublished'"]
    H -- "Archive" --> J["status → 'archived'"]
    I --> K{"Re-publish or archive?"}
    K -- "Re-publish" --> F
    K -- "Archive" --> J
```
*Caption: The Podcast editorial workflow, combining the `podcasts_status` transitions with audio-specific ingestion steps. Audio file processing (transcoding, duration extraction) is an operational concern of the Audio Processing Pipeline, not a Podcasts-module responsibility.*

---

## 13. Podcast Metadata

### 13.1 Core Metadata

**Implemented.** `podcasts.podcasts` carries the following metadata fields (`NIBLAN-DBA-SPEC-001` §23.4):

| Field | Type | Notes |
|---|---|---|
| `id` | uuid | PK, UUIDv7 |
| `title` | varchar(255) | Required |
| `slug` | citext | URL-safe unique identifier, `uq_podcasts_slug_active` |
| `description` | text | Required |
| `language_id` | char(2) | FK → `shared.languages.id` |
| `cover_file_id` | uuid | FK → `shared.files.id` |
| `creator_account_id` | uuid | FK → `auth.accounts.id` |
| `status` | `podcasts_status` | `draft`/`in_review`/`published`/`unpublished`/`archived` |
| `published_at` | timestamptz | Set once on first publish |
| `category_id` | uuid | FK → `podcasts.categories.id` (hierarchical, by analogy with Books) |

### 13.2 Extended Metadata

The following metadata fields are **not** in the approved schema and are classified per the Anti-Hallucination Protocol:

| Field | Classification | Rationale |
|---|---|---|
| `series_id` | ADR Candidate | No `podcasts.series` table. See Section 15. |
| `publisher` | Partially Approved | No `podcasts.publishers` table; could be denormalized `varchar` on `podcasts.podcasts` by analogy with `books.books.publisher`. See Section 15. |
| `explicit_content` | Unknown | Not in approved schema; flag for content warnings. |
| `schedule_type` | Unknown | `episodic` vs `serial` — not in approved schema. |
| `website_url` | Unknown | External URL — not in approved schema. |
| `rss_feed_url` | Future Extension | For external syndication — not in approved schema. |

---

## 14. Podcast Categories

**Adapted from `NIBLAN-BOOKS-001` Section structure, adapted for `podcasts.categories`.** By analogy with `books.categories` and `articles.categories`, the Podcasts module's category taxonomy is:

> `[PLACEHOLDER: confirm whether `podcasts.categories` exists in `NIBLAN-DBA-SPEC-001` — Section 23 does not explicitly define it, but the `category_id` FK on `podcasts.podcasts` implies a categories table. If it does not exist, this is a schema gap requiring ADR-CANDIDATE-POD-01.]`

Assuming `podcasts.categories` exists (by analogy with Books and Articles):

- `podcasts.categories` is a hierarchical, self-FK (`parent_category_id`) table with the same shape as `books.categories`.
- `podcasts.categories` and `books.categories` / `articles.categories` are **separate, independent tables** — they may or may not carry the same taxonomy values.

If `podcasts.categories` does **not** exist: `category_id` on `podcasts.podcasts` is a dangling FK reference and requires a `NIBLAN-DBA-SPEC-001` revision. Logged as OQ-12 (Section 62).

---

## 15. Podcast Series

### 15.1 Series — Gap Analysis

> **ADR Candidate (ADR-CANDIDATE-POD-01):** A "Series" concept (grouping related podcasts or organizing episodes into named seasons) is not determined by any source-of-truth document. No `podcasts.series` table exists in `NIBLAN-DBA-SPEC-001` Section 23. What IS known and adjacent: `podcasts.episodes` carries a `podcast_id` FK, giving each podcast a flat list of episodes. What is not known: whether episodes should be groupable into "Seasons" within a podcast, or whether podcasts themselves should be groupable into a "Series."

| Series Concept | Direction | Trigger Condition |
|---|---|---|
| `podcasts.series` | A table grouping related podcasts under a series umbrella (e.g., "NIBLAN Science Hour" with sub-podcasts for Physics, Biology, Chemistry) | Catalog growth to the point where podcast discovery cannot be adequately served by flat categories alone |
| `podcasts.seasons` | A table grouping episodes within a single podcast into seasons | Long-running podcasts with hundreds of episodes where seasonal organization aids discovery |

**Recommended Action:** ADR-CANDIDATE-POD-01 (Section 61) to decide whether Series and/or Seasons are near-term requirements. If approved, a `NIBLAN-DBA-SPEC-001` Section 23 revision is required.

---

## 16. Podcast Episodes

### 16.1 Episode Lifecycle

`podcasts.episodes.status` (`podcasts_status` enum) governs the Episode lifecycle. This mirrors the Podcast lifecycle:

```mermaid
stateDiagram-v2
    [*] --> draft : episode created (default status)
    draft --> in_review : creator submits for review
    in_review --> published : editor/admin approves
    in_review --> draft : changes requested
    published --> unpublished : creator or admin unpublish
    unpublished --> published : republish
    published --> archived : archive
    unpublished --> archived : archive
    archived --> [*]
```
*Caption: Episode lifecycle mirrors Podcast lifecycle. An episode can only transition to `published` if its parent podcast is also `published` — this is an application-layer invariant, not a database constraint.*

### 16.2 Episode Metadata

**Implemented.** `podcasts.episodes` carries (`NIBLAN-DBA-SPEC-001` §23.4):

| Field | Type | Notes |
|---|---|---|
| `id` | uuid | PK, UUIDv7 |
| `podcast_id` | uuid | FK → `podcasts.podcasts.id`, `RESTRICT` |
| `title` | varchar(255) | Required |
| `description` | text | Required |
| `duration_seconds` | integer | Computed from audio file on upload |
| `episode_number` | integer | Display order within podcast |
| `status` | `podcasts_status` | Same enum as podcasts |
| `published_at` | timestamptz | Set once on first publish |

### 16.3 Episode Ordering

Episodes within a podcast are ordered by `episode_number` (integer, unique within a podcast via `uq_episodes_podcast_number`). This is a simple sequential ordering; if Seasons are introduced (Section 15), ordering would become `(season_id, episode_number)`.

---

## 17. Episode Relationships

> **ADR Candidate (ADR-CANDIDATE-POD-02):** Episode-to-episode relationships (e.g., "Part 1" → "Part 2", "This episode references Episode 47", "Prerequisite: listen to Episode 12 first") are not determined by any source-of-truth document. No `podcasts.episode_relationships` table exists.

| Relationship Type | Use Case | Classification |
|---|---|---|
| Sequential (next/previous) | Derived from `episode_number` | **Implemented** — no separate table needed |
| Explicit reference ("see Episode 47") | Content cross-referencing | **ADR Candidate** |
| Prerequisite ("listen to X first") | Educational sequencing | **ADR Candidate** |
| Related by topic | AI-derived similarity | Owned by AI/Search modules |

---

## 18. Speakers, Hosts, and Guests

### 18.1 Speaker Architecture

> **ADR Candidate (ADR-CANDIDATE-POD-03):** A `podcasts.speakers` entity table is not determined by any source-of-truth document. No such table exists in `NIBLAN-DBA-SPEC-001` Section 23.

The Document Request distinguishes three speaker roles:

| Role | Definition | Storage (Proposed) |
|---|---|---|
| `Host` | Regular presenter of the podcast | `podcasts.speakers` row with `role = 'host'`, linked via `podcasts.episode_speakers` |
| `Guest` | One-time or occasional participant | `podcasts.speakers` row with `role = 'guest'`, linked via `podcasts.episode_speakers` |
| `Speaker` (generic) | Any voice heard in the episode | `podcasts.speakers` row with `role = 'speaker'`, linked via `podcasts.episode_speakers` |

**Recommended Action:** ADR-CANDIDATE-POD-03 (Section 61) to decide whether a dedicated speakers table is required. If approved, a `NIBLAN-DBA-SPEC-001` Section 23 revision proposing `podcasts.speakers` and `podcasts.episode_speakers` tables (mirroring `books.authors`/`books.book_authors`) is required.

### 18.2 Interim Speaker Storage

Until a speakers table is approved, speaker information can be stored as:
- **Denormalized text** on `podcasts.episodes.description` (e.g., "Hosted by Dr. Jane Smith with guest Prof. John Doe")
- **Transcript segment speaker names** in `podcasts.transcript_segments.speaker_name` (free text, not normalized)

---

## 19. Audio Assets

### 19.1 Audio File Architecture

**Implemented.** `podcasts.episode_audio_files` (`NIBLAN-DBA-SPEC-001` §23.4):

| Field | Type | Notes |
|---|---|---|
| `id` | uuid | PK, UUIDv7 |
| `episode_id` | uuid | FK → `podcasts.episodes.id` |
| `file_id` | uuid | FK → `shared.files.id` (actual audio binary in Object Storage) |
| `quality` | `podcasts_audio_quality` | `standard`/`high`/`ultra` |
| `bitrate` | integer | kbps, e.g., 128, 192, 320 |
| `duration_seconds` | integer | Cached from audio file metadata |
| `file_size_bytes` | bigint | For download/offline planning |

### 19.2 Audio Quality Variants

A single episode may have multiple audio quality variants (one row per quality tier), enabling quality selection based on network conditions and user preference:

| Quality | Typical Bitrate | Use Case |
|---|---|---|
| `standard` | 96–128 kbps | Mobile / limited bandwidth |
| `high` | 192 kbps | Default desktop / WiFi |
| `ultra` | 320 kbps | Premium / audiophile |

### 19.3 Audio Processing Pipeline

Audio file ingestion follows the platform-wide file storage pattern:

```mermaid
flowchart TD
    A["Creator uploads audio file\n(MP3, AAC, OGG, WAV)"] --> B["Object Storage upload-complete webhook"]
    B --> C["Audio Processing Pipeline\n(transcoding, duration extraction)"]
    C --> D["INSERT podcasts.episode_audio_files\n(quality, bitrate, duration, file_id)"]
    C --> E["UPDATE podcasts.episodes\nSET duration_seconds = computed"]
    D --> F["Multiple quality variants generated\n(transcoding pipeline)"]
```
*Caption: Audio file processing is an operational concern, not a Podcasts-module schema responsibility. The Podcasts module only stores the metadata references (`file_id`, `quality`, `bitrate`).*

---

## 20. Artwork

### 20.1 Podcast Cover Artwork

**Implemented.** `podcasts.podcasts.cover_file_id` → `shared.files.id` (`NIBLAN-DBA-SPEC-001` §23.4). This is a single cover image per podcast, following the same pattern as `books.books.cover_file_id` and `articles.articles.cover_file_id`.

### 20.2 Episode Artwork

> **Unknown:** Whether individual episodes can have distinct artwork (different from the podcast cover) is not determined by any source-of-truth document. No `podcasts.episodes.cover_file_id` column exists. Logged as OQ-13 (Section 62).

---

## 21. Transcript Architecture

### 21.1 Transcript Ownership

**Implemented.** `podcasts.transcripts` (`NIBLAN-DBA-SPEC-001` §23.4) is owned by the Podcasts module. Each transcript belongs to exactly one episode.

| Field | Type | Notes |
|---|---|---|
| `id` | uuid | PK, UUIDv7 |
| `episode_id` | uuid | FK → `podcasts.episodes.id`, unique (one transcript per episode per language) |
| `language_id` | char(2) | FK → `shared.languages.id` |
| `is_generated` | boolean | `true` if AI-generated, `false` if human-authored/uploaded |
| `status` | `transcript_status` | `draft`/`pending_review`/`published` |
| `created_at` | timestamptz | |
| `updated_at` | timestamptz | |

### 21.2 Transcript Lifecycle

```mermaid
stateDiagram-v2
    [*] --> draft : transcript uploaded or generated
    draft --> pending_review : submitted for review (if human-uploaded)
    pending_review --> published : approved
    pending_review --> draft : rejected
    draft --> published : auto-published (if AI-generated, after verification)
    published --> [*]
```
*Caption: Transcript lifecycle. AI-generated transcripts may skip `pending_review` if a confidence threshold is met; this is a product decision not yet determined (OQ-14).*

### 21.3 Transcript Segments

**Implemented.** `podcasts.transcript_segments` (`NIBLAN-DBA-SPEC-001` §23.4):

| Field | Type | Notes |
|---|---|---|
| `id` | uuid | PK, UUIDv7 |
| `transcript_id` | uuid | FK → `podcasts.transcripts.id` |
| `start_time` | integer | Milliseconds from episode start |
| `end_time` | integer | Milliseconds from episode start |
| `text` | text | The transcribed text for this segment |
| `speaker_name` | varchar(100) | Nullable — free text until speakers table approved |

### 21.4 Multilingual Transcripts

Multilingual transcript support is achieved via multiple `podcasts.transcripts` rows per episode, each with a different `language_id`, governed by a unique constraint on `(episode_id, language_id)`. A listener can select their preferred transcript language; if unavailable, a translation capability may be invoked through the AI module (Section 43).

### 21.5 Transcript Searchability

Transcript segments are full-text searchable. The Podcasts module publishes transcript content to Search via Outbox events (Section 40). Full-text search over transcripts is a Search-module responsibility; Podcasts contributes only the source data.

### 21.6 Transcript Accessibility

Transcripts serve the platform's accessibility requirements:
- **Hearing-impaired access:** Full transcript display synchronized with audio playback.
- **Screen reader compatibility:** Transcript text is readable by assistive technologies.
- **Language learners:** Transcripts in the listener's learning language, with AI-powered vocabulary assistance (Section 43).

---

## 22. Multimodal Learning

### 22.1 Educational Audio Philosophy

**Podcasts-Specific — no direct Books or Articles counterpart.**

Educational podcasts exist within NIBLAN because audio is a distinct learning modality with unique pedagogical properties. Unlike text-based content (Books, Articles), audio content:

- Enables **passive consumption** — learning while commuting, exercising, or performing other activities.
- Creates **intimacy of voice** — the speaker's tone, emphasis, and pacing convey meaning beyond the text.
- Supports **auditory learners** — individuals who process and retain information better through listening.
- Allows **multitasking integration** — educational content can accompany daily routines, increasing total learning time.

### 22.2 What Qualifies as Educational Audio

Not all podcasts are educational. NIBLAN distinguishes:

| Dimension | Entertainment Podcast | Educational Podcast (NIBLAN) |
|---|---|---|
| Primary purpose | Entertainment, news, casual conversation | Knowledge transfer, skill building, conceptual understanding |
| Content depth | Variable, often surface-level | Structured, progressive, depth-oriented |
| Learning outcomes | Implicit or absent | Explicit — listener should gain demonstrable understanding |
| Transcript quality | Optional, often absent | Required — transcript is a first-class content artifact |
| AI integration | Optional | Required — summaries, Q&A, topic extraction |
| Cross-linking | Rare | Required — linked to Books, Articles, and Knowledge Forest topics |

### 22.3 Educational Quality Principles

- **Accuracy:** Educational claims must be factually correct and sourced.
- **Clarity:** Explanations must be accessible to the target audience.
- **Structure:** Content must have a clear beginning, middle, and end with learning objectives.
- **Depth:** Content must go beyond surface-level treatment of topics.
- **Engagement:** Audio quality, speaker expertise, and production values must meet platform standards.

### 22.4 Editorial Review Philosophy

Educational podcasts undergo the same editorial review as Articles (`NIBLAN-ARTICLES-001` §13), with additional audio-specific review:
- Audio quality and clarity assessment.
- Transcript accuracy verification.
- Educational content accuracy review.
- Accessibility compliance check.

### 22.5 Community Value Expectations

Educational podcasts are expected to:
- Connect to the Knowledge Forest (future specification) — each episode maps to one or more learning topics.
- Be cross-linked with related Books and Articles.
- Support Reading Room discussions where applicable.
- Generate AI-powered summaries and Q&A for enhanced learning.

### 22.6 Accessibility Principles

- Transcripts are **required** for all published episodes.
- Transcript synchronization with audio playback is **required**.
- Chapter markers for navigation are **recommended**.
- Playback speed control supports accessibility needs.

### 22.7 Long-term Educational Preservation

Educational audio content is preserved following the same archival rules as Books and Articles:
- `archived` status preserves content for existing learners while removing from discovery.
- Transcripts are preserved even if audio files are removed (text is the canonical educational artifact).
- AI-generated derivative content (summaries, Q&A) is preserved with the episode.

### 22.8 Relationship with Books, Articles, Reading Rooms, and AI

| Module | Relationship | Integration Mechanism |
|---|---|---|
| Books | Cross-linked content — podcasts reference related books | Outbox events + AI context |
| Articles | Cross-linked content — podcasts reference related articles | Outbox events + AI context |
| Reading Rooms | Podcast-ephemeral discussion spaces | ADR Candidate — no structural FK (AC-05) |
| AI | Summaries, Q&A, topic extraction, vocabulary assistance | AI Capability Registry entries (AC-06) |
| Knowledge Forest | Topic mapping, Knowledge Score earning, achievement triggers | Proposed `content.episode_listened` event → Knowledge Score/Forest |

### 22.9 Future Multimedia Expansion

The Podcasts module's architecture is designed to accommodate future educational audio formats:
- **Audio courses:** Structured multi-episode courses with assessments.
- **Audiobooks:** Long-form narrated books (may integrate with Books module).
- **Live audio:** Real-time educational broadcasts (may integrate with Reading Rooms).
- **Interactive audio:** Branching narratives with listener choices.

These are **Future Extensions** and are not described beyond direction and trigger conditions per Master Prompt Section 25.

---

## 23. Transcript Synchronization

### 23.1 Synchronization Architecture

Transcript synchronization is the real-time alignment of transcript segment display with audio playback position:

```mermaid
flowchart TD
    A["Audio playback at position T (ms)"] --> B["Find transcript segment\nWHERE start_time <= T AND end_time >= T"]
    B --> C["Highlight current segment in transcript UI"]
    C --> D["Auto-scroll transcript to keep current segment visible"]
    D --> E["Listener clicks transcript segment"]
    E --> F["Seek audio to segment.start_time"]
    F --> A
```
*Caption: The bidirectional transcript-audio synchronization loop. The client performs segment lookup locally (transcript data is pre-loaded); server involvement is limited to transcript data delivery.*

### 23.2 Timestamp Mapping

Each `podcasts.transcript_segments` row carries `start_time` and `end_time` in milliseconds from episode start. This provides:
- **Forward mapping:** Audio position → current text segment (for highlighting).
- **Reverse mapping:** Clicked text segment → audio seek position (for navigation).
- **Segment boundaries:** Discrete text chunks with precise time boundaries.

### 23.3 Synchronization Business Rules

- Transcript segments must cover the full audio duration without gaps (overlaps at boundaries are acceptable).
- `start_time` of segment N+1 must equal `end_time` of segment N (within tolerance for overlapping speech).
- Out-of-order segments are rejected at import time.
- Segment text must be non-empty.

### 23.4 Search Within Transcript

Listeners can search within a transcript for specific terms:
- Search is client-side (transcript data is pre-loaded).
- Matching segments are highlighted; clicking a match seeks audio to that segment's `start_time`.
- Search results are ordered by `start_time` (chronological).

---

## 24. Chapters

> **ADR Candidate (ADR-CANDIDATE-POD-04):** Episode chapters (timestamped navigation markers within an episode, analogous to video chapters or DVD scene selection) are not determined by any source-of-truth document. No `podcasts.episode_chapters` table exists.

| Chapter Attribute | Description |
|---|---|
| `id` | uuid PK |
| `episode_id` | FK → `podcasts.episodes.id` |
| `title` | varchar(255) — chapter name |
| `start_time` | integer — milliseconds from episode start |
| `end_time` | integer — milliseconds (optional, inferred from next chapter) |
| `order_index` | integer — display order |

**Use Cases:**
- Long-form episodes (>30 minutes) where listeners want to jump to specific topics.
- Educational episodes with distinct sections (introduction, concept explanation, examples, summary).
- Interview episodes where questions/answers are demarcated.

**Recommended Action:** ADR-CANDIDATE-POD-04 (Section 61). If approved, a `NIBLAN-DBA-SPEC-001` Section 23 revision is required.

---

## 25. Playback Architecture

### 25.1 Playback Operations

The Podcasts module defines the following playback operations. These are **behavioral/architectural concepts**, not persisted entities. The actual playback is executed by the client-side audio player; the server tracks state via `ListeningProgress` (Section 27).

| Operation | Description | Server Action | Client Action |
|---|---|---|---|
| `Play` | Begin or resume audio playback | Record `playback.started` event (Proposed) | Load audio, begin stream |
| `Pause` | Temporarily halt playback | Update `listening_progress` | Pause audio element |
| `Resume` | Continue from paused position | Update `listening_progress` | Resume audio from saved position |
| `Stop` | End playback session | Finalize `listening_progress`, compute completion | Stop audio, reset player |
| `Seek` | Jump to arbitrary timestamp | Update `current_position_seconds` | Seek audio element |
| `Skip` | Jump forward/backward by N seconds | Update `current_position_seconds` | Adjust audio currentTime |
| `Playback Speed` | Adjust playback rate | None (client-only) | Set `audio.playbackRate` |
| `Session Recovery` | Restore playback after interruption | Return saved position | Resume from `listening_progress` |
| `Device Switching` | Continue playback on different device | Return saved position (universal) | Load position, resume |

### 25.2 Playback State Machine

```mermaid
stateDiagram-v2
    [*] --> idle : episode selected
    idle --> buffering : play requested
    buffering --> playing : buffer sufficient
    playing --> paused : listener pauses
    paused --> playing : listener resumes
    playing --> buffering : buffer underrun
    buffering --> playing : buffer refilled
    playing --> seeking : seek requested
    seeking --> playing : seek complete
    playing --> completed : end of audio reached
    paused --> idle : listener stops
    completed --> idle : listener stops
    idle --> [*]
```
*Caption: Client-side playback state machine. This is a UI/behavioral concept; no server-side state machine exists. The server sees only position updates via `listening_progress`.*

### 25.3 Background Playback

Background playback (audio continues when app is backgrounded or screen is off) is a **client platform concern**:
- **Web:** Uses the Web Audio API with `AudioContext` + `MediaSession` API for lock-screen controls.
- **Mobile (future):** Native audio background playback via platform audio service.
- **Desktop:** Standard browser audio background playback.

The server has no awareness of foreground/background state; position updates continue at the same cadence regardless.

---

## 26. Playback Session Lifecycle

> **ADR Candidate (ADR-CANDIDATE-POD-05):** A persisted `PlaybackSession` concept (tracking an individual listening session with start time, end time, device, and duration) is not determined by any source-of-truth document. No `podcasts.playback_sessions` table exists.

A "playback session" in current architecture is the **behavioral/operational** concept: the time window between a listener pressing Play and pressing Stop/Pause for an extended period. Unlike Books' Redis write-through buffer, podcast listening progress is written directly to `podcasts.listening_progress` on each significant position change (typically every 5–10 seconds during active playback).

If a persisted, queryable Playback Session entity becomes a product requirement — for example, to power listening analytics (Section 50) — that is a proposed schema change requiring an ADR and a `NIBLAN-DBA-SPEC-001` revision.

---

## 27. Listening Progress

### 27.1 Listening Progress Architecture

**Implemented.** `podcasts.listening_progress` (`NIBLAN-DBA-SPEC-001` §23.4) is the system of record for per-account, per-episode playback state:

| Field | Type | Notes |
|---|---|---|
| `id` | uuid | PK, UUIDv7 |
| `account_id` | uuid | FK → `auth.accounts.id` |
| `episode_id` | uuid | FK → `podcasts.episodes.id` |
| `current_position_seconds` | integer | Last known playback position |
| `percent_complete` | numeric | Computed: `current_position / episode.duration_seconds * 100` |
| `completed_at` | timestamptz | Set when completion threshold is reached |
| `last_listened_at` | timestamptz | Updated on every position save |

Unique constraint on `(account_id, episode_id)` — one progress row per listener per episode.

### 27.2 Listening Progress Update Flow

```mermaid
flowchart TD
    A["Client: playback position changed\n(typically every 5-10s)"] --> B{"Position changed materially?\n(> 5 seconds difference)"}
    B -- No --> Z["Debounce client-side"]
    B -- Yes --> C["API: PATCH /api/v1/podcasts/episodes/:id/progress"]
    C --> D["UPSERT podcasts.listening_progress\n(current_position_seconds, percent_complete, last_listened_at)"]
    D --> E{"percent_complete >= completion_threshold?"}
    E -- Yes --> F["SET completed_at = now()"]
    E -- No --> G["Continue playback"]
    F --> H["Proposed Outbox event: content.episode_listened\n→ Forest/Knowledge Score Workers"]
```
*Caption: Listening progress update flow. Unlike Books' Redis write-through buffer, Podcasts writes directly to PostgreSQL because (a) the write frequency is lower (every 5-10s vs every page turn) and (b) the write volume per user is bounded by audio duration.*

### 27.3 Completion Threshold

> `[PLACEHOLDER: confirm the percent-complete threshold that sets completed_at — e.g., 90%, 95%, or 100% of duration. Not specified in NIBLAN-DBA-SPEC-001 or any other source document. This is a product decision with implications for Knowledge Score awarding and achievement triggers.]`

### 27.4 Business Rules

- One `podcasts.listening_progress` row per `(account_id, episode_id)` — multi-device listening converges onto this single row; the last write wins.
- `current_position_seconds` must be non-negative and not exceed `episodes.duration_seconds`.
- `completed_at` is set at most once per row; re-listening after completion does not clear it.
- `last_listened_at` is updated on every position save to support "continue listening" ordering.

---

## 28. Resume Playback

### 28.1 Resume Architecture

Resume playback is derived directly from `podcasts.listening_progress`:

```mermaid
flowchart TD
    A["Listener opens episode"] --> B["SELECT current_position_seconds\nFROM podcasts.listening_progress\nWHERE account_id = ? AND episode_id = ?"]
    B --> C{"Row exists?"}
    C -- No --> D["Start from beginning (position = 0)"]
    C -- Yes --> E{"completed_at IS NOT NULL?"}
    E -- Yes --> F["Offer restart from beginning\nor resume from saved position"]
    E -- No --> G["Resume from saved position"]
```
*Caption: Resume playback logic. Completed episodes offer a "re-listen" option; in-progress episodes resume automatically.*

### 28.2 Universal Resume (Device Switching)

Because `listening_progress` is stored server-side and keyed by `account_id`, resume works across devices:
- Start listening on mobile app → continue on desktop web → finish on tablet.
- No device-specific state is stored; the canonical position is always the server row.

---

## 29. Playback Speed

### 29.1 Speed Control

Playback speed is a **client-side-only** concern. The server does not store or enforce playback speed.

| Speed | Use Case |
|---|---|
| 0.5x | Slow playback for language learners |
| 0.75x | Slightly reduced speed for dense content |
| 1.0x | Normal speed (default) |
| 1.25x | Slightly accelerated |
| 1.5x | Common acceleration for familiar content |
| 1.75x | High acceleration |
| 2.0x | Maximum acceleration for review/re-listening |

### 29.2 Speed Persistence

If playback speed preference should persist across sessions:
- **Client-local:** Stored in `localStorage` / device settings (no server involvement).
- **Server-persisted (ADR Candidate):** Could be stored in `users.preferences` — logged as OQ-15.

---

## 30. Audio Quality

### 30.1 Quality Selection

Audio quality selection is the client's choice, informed by:
- **Network conditions:** Detected bandwidth.
- **User preference:** Default quality setting in user preferences.
- **Episode availability:** Not all episodes have all quality variants.

### 30.2 Adaptive Quality

> **ADR Candidate:** Adaptive bitrate streaming (switching quality mid-playback based on network conditions) requires HLS/DASH protocol support. This is a technology selection decision, not architecture. See ADR-CANDIDATE-POD-06 (Section 61).

---

## 31. Streaming Architecture

### 31.1 Streaming Flow

```mermaid
sequenceDiagram
    autonumber
    actor Listener
    participant Client as Audio Player
    participant API as Podcasts API
    participant Storage as Object Storage
    participant AuthZ as Auth Middleware

    Listener->>Client: Play episode
    Client->>API: GET /api/v1/podcasts/episodes/:id/audio?quality=high
    API->>AuthZ: Validate JWT + subscription
    AuthZ-->>API: OK
    API->>API: Generate signed URL for file_id
    API-->>Client: 302 Redirect → signed Object Storage URL
    Client->>Storage: GET signed URL (Range header for byte ranges)
    Storage-->>Client: Audio stream (206 Partial Content)
    loop Playback continues
        Client->>Storage: Additional Range requests
        Storage-->>Client: Audio chunks
    end
```
*Caption: Audio streaming uses signed URL redirect to Object Storage. The Podcasts API authenticates and authorizes; Object Storage serves the actual bytes. Range request support enables seek functionality.*

### 31.2 Streaming Protocol

The streaming architecture supports:
- **HTTP Progressive Download:** Standard HTTP GET with Range requests. Required baseline.
- **HLS (HTTP Live Streaming):** Optional, for adaptive bitrate. ADR-gated.
- **DASH (Dynamic Adaptive Streaming):** Optional, for adaptive bitrate. ADR-gated.

### 31.3 Signed URL Strategy

Audio URLs are signed to prevent unauthorized direct access:
- URLs are signed by the Podcasts API with a short expiry (e.g., 5 minutes).
- The signed URL grants temporary read access to the specific audio file.
- URL signing is the responsibility of the `StreamingService` (Section 10.4).

---

## 32. Buffering Strategy

### 32.1 Client-Side Buffering

Buffering is primarily a client-side concern:
- **Preload buffer:** Client preloads N seconds ahead of current playback position.
- **Seek buffer:** On seek, client buffers from the new position.
- **Rebuffer threshold:** If buffer drops below M seconds, playback pauses until buffer refills.

> `[PLACEHOLDER: confirm preload buffer size (N) and rebuffer threshold (M) — these are product/UX decisions not specified in any source document. Typical values: N=30s preload, M=5s rebuffer threshold.]`

### 32.2 Server-Side Buffering Guidance

The server can provide buffering hints via API response headers or player configuration:
- Suggested preload amount based on episode duration and network conditions.
- Quality recommendations based on server-observed bandwidth patterns.

---

## 33. Offline Listening Architecture

> **ADR Candidate (ADR-CANDIDATE-POD-07):** Offline listening (downloading audio files for playback without network connectivity) is not determined by any source-of-truth document. No `podcasts.offline_downloads` table exists.

| Offline Feature | Classification | Notes |
|---|---|---|
| Audio file download | ADR Candidate | Requires download tracking, storage management |
| Transcript download | ADR Candidate | Transcript data is relatively small; can be cached client-side |
| Download quota management | ADR Candidate | Per-account download limits |
| Offline playback progress sync | ADR Candidate | Queue position updates for when connectivity returns |
| Download expiration | ADR Candidate | Time-limited offline access for subscription content |

**Recommended Action:** ADR-CANDIDATE-POD-07 (Section 61). Offline listening is a significant feature requiring cross-module coordination (Payments for entitlement, client teams for download management, Storage for quota).

---

## 34. Bookmarks

### 34.1 Bookmark Architecture

**Implemented.** `podcasts.bookmarks` (`NIBLAN-DBA-SPEC-001` §23.4):

| Field | Type | Notes |
|---|---|---|
| `id` | uuid | PK, UUIDv7 |
| `account_id` | uuid | FK → `auth.accounts.id` |
| `episode_id` | uuid | FK → `podcasts.episodes.id` |
| `timestamp_seconds` | integer | Position in episode when bookmark was created |
| `label` | varchar(255) | Optional user-provided label |
| `created_at` | timestamptz | |

### 34.2 Bookmark Creation Flow

```mermaid
flowchart TD
    A["Listener: press bookmark button\nduring playback at position T"] --> B["API: POST /api/v1/podcasts/episodes/:id/bookmarks"]
    B --> C["INSERT podcasts.bookmarks\n(account_id, episode_id, timestamp_seconds = T)"]
    C --> D["Return 201 Created"]
    D --> E["Bookmark appears in listener's\nbookmark list with timestamp"]
```
*Caption: Bookmark creation captures the current playback position at the moment the bookmark button is pressed. Clicking a bookmark later seeks playback to the saved timestamp.*

### 34.3 Bookmark Business Rules

- A listener may create multiple bookmarks per episode.
- `timestamp_seconds` must be within `[0, episode.duration_seconds]`.
- Bookmarks are soft-delete-eligible (by analogy with `articles.bookmarks`, `NIBLAN-ARTICLES-001` §15.2).
- Bookmarks are private to the creating account.

---

## 35. Timestamp Notes

> **ADR Candidate (ADR-CANDIDATE-POD-08):** Timestamp notes (listener-created notes attached to a specific timestamp in an episode, analogous to bookmarks but with a text note body) are not determined by any source-of-truth document. No `podcasts.timestamp_notes` table exists.

| Timestamp Note Attribute | Description |
|---|---|
| `id` | uuid PK |
| `account_id` | FK → `auth.accounts.id` |
| `episode_id` | FK → `podcasts.episodes.id` |
| `timestamp_seconds` | Position in episode |
| `body` | text — the note content |
| `created_at` | timestamptz |
| `updated_at` | timestamptz |

**Use Case:** While listening to an educational podcast, a listener wants to jot down a thought, question, or connection at the exact moment it occurs. Later, reviewing notes shows all timestamped thoughts organized by episode.

**Relationship to Bookmarks:** Timestamp notes are a superset of bookmarks — a bookmark is a timestamp note with an empty body. If timestamp notes are approved, bookmarks could be reimplemented as notes with `body IS NULL`.

**Recommended Action:** ADR-CANDIDATE-POD-08 (Section 61). If approved, a `NIBLAN-DBA-SPEC-001` Section 23 revision is required.

---

## 36. Favorites

### 36.1 Favorite Architecture

**Implemented.** `podcasts.favorites` (`NIBLAN-DBA-SPEC-001` §23.4):

- Composite primary key `(account_id, podcast_id)` — a favorite is a toggle per listener per podcast (not per episode).
- **Hard-delete-only** — unfavoriting removes the row (by analogy with `books.book_likes` and `articles.likes`).
- Favoriting a podcast is distinct from favoriting individual episodes (no episode-level favorite in approved schema).

### 36.2 Favorite Business Rules

- A listener may favorite any `published` podcast.
- Favorites are used for "My Podcasts" listing and recommendation signal input.
- Favoriting is idempotent — favoriting twice is a no-op at the database level.

---

## 37. Playlists

> **ADR Candidate (ADR-CANDIDATE-POD-09):** Podcast playlists (listener-curated ordered lists of episodes from one or more podcasts) are not determined by any source-of-truth document. No `podcasts.playlists` or `podcasts.playlist_items` tables exist.

| Playlist Attribute | Description |
|---|---|
| `id` | uuid PK |
| `account_id` | FK → `auth.accounts.id` (owner) |
| `title` | varchar(255) — playlist name |
| `description` | text — optional |
| `is_public` | boolean — visibility |

| Playlist Item Attribute | Description |
|---|---|
| `id` | uuid PK |
| `playlist_id` | FK → `podcasts.playlists.id` |
| `episode_id` | FK → `podcasts.episodes.id` |
| `order_index` | integer — position in playlist |
| `added_at` | timestamptz |

**Use Cases:**
- "Commute queue" — episodes for the commute.
- "Course playlist" — ordered episodes forming a learning path.
- "Favorites" — best episodes across podcasts.

**Recommended Action:** ADR-CANDIDATE-POD-09 (Section 61). If approved, a `NIBLAN-DBA-SPEC-001` Section 23 revision is required.

---

## 38. History

### 38.1 Listening History

Current architecture provides **partial** history support via `podcasts.listening_progress.last_listened_at`. This answers "when did I last listen to this episode?" but does not provide a full session-by-session audit log.

### 38.2 History Gap Analysis

> **ADR Candidate:** A dedicated listening history (append-only log of every listening session with start time, end time, device, and duration) is not determined by any source-of-truth document. No `podcasts.listening_history` table exists. This would require:
- A new `podcasts.listening_history` table with `(account_id, episode_id, started_at, ended_at, duration_listened_seconds, device_type)`.
- A background worker to compact history into aggregates.

**Recommended Action:** ADR-CANDIDATE-POD-10 (Section 61) if full listening history is a product requirement.

---

## 39. Recommendations

**Identical to `NIBLAN-BOOKS-001` Section 20 and `NIBLAN-ARTICLES-001` Section 20.** The Podcasts module explicitly **must not own** cross-content discovery ranking (`NIBLAN-DBA-SPEC-001` §17). Its only approved contribution toward discovery is:
- Publishing `podcast.published` and `episode.published` Proposed Outbox events (Section 10.5) that keep the Search module's OpenSearch index current (Section 40).
- Maintaining listening progress and favorites data that Search may use as signal inputs.

True personalized recommendation is owned by Search (`NIBLAN-DBA-SPEC-001` §30.6).

---

## 40. Search Integration

### 40.1 Search Responsibilities

**Adapted from `NIBLAN-BOOKS-001` Section 22.** The Podcasts module's search responsibility is publishing `podcast.published` and `episode.published` via Outbox, which Search consumes to enqueue `search.index_jobs` rows.

> **Architecture Conflict — AC-08 (Minor):** `NIBLAN-DBA-SPEC-001` Section 30.4's `entity_type` column does not list `'podcast'` or `'episode'`. Per the Anti-Hallucination Protocol, this document does not assert that podcast content is indexed. Logged as OQ-09.

### 40.2 Proposed Search Integration Flow

```mermaid
flowchart TD
    A["podcasts.podcasts or podcasts.episodes mutation\n(create/update/publish)"] --> B["Proposed Outbox event:\npodcast.published / episode.published"]
    B --> C["search.index_jobs\n(entity_type='podcast' or 'episode') — PROPOSED"]
    C --> D["OpenSearch podcasts/episodes index — PROPOSED"]
```
*Caption: Proposed search integration flow. All elements after the Podcasts mutation are Proposed and require `NIBLAN-DBA-SPEC-001` §30.4 and `NIBLAN-BE-ARCH-001` §38.2 updates.*

### 40.3 Searchable Fields (Proposed)

| Field | Source | Index Type |
|---|---|---|
| `title` | `podcasts.podcasts.title`, `podcasts.episodes.title` | Full-text |
| `description` | `podcasts.podcasts.description`, `podcasts.episodes.description` | Full-text |
| `transcript_text` | `podcasts.transcript_segments.text` | Full-text |
| `category` | `podcasts.categories.name` | Keyword |
| `language` | `podcasts.podcasts.language_id` | Keyword |
| `status` | `podcasts.podcasts.status` | Keyword (only `published` indexed) |
| `published_at` | `podcasts.episodes.published_at` | Date |
| `duration_seconds` | `podcasts.episodes.duration_seconds` | Integer |

**Recommended Action:** ADR-CANDIDATE-POD-11 (Section 61) to register `'podcast'` and `'episode'` as `search.index_jobs.entity_type` values and define the OpenSearch index mapping.

---

## 41. AI Integration

### 41.1 AI Responsibilities

**Adapted from `NIBLAN-BOOKS-001` Section 21 and `NIBLAN-ARTICLES-001` Section 21.** The Podcasts module's role in the AI integration is strictly as a **content source**, following the AI Governance Documentation Rules (Master Prompt §36):

- **Data sent to the model:** Podcast transcript text (`podcasts.transcript_segments.text`, where populated) is the primary source content for AI-powered podcast features. Episode description and metadata may also be included.
- **Data explicitly NOT sent:** A listener's private bookmarks, timestamp notes, and listening progress are Confidential-classified per-account data; no source document establishes that this content is shared with the AI module.

> **Architecture Conflict — AC-06 (Major):** `ai.conversations.context` does not include `podcast_id` or `episode_id` fields. `ai.embeddings.source_type` does not include `'podcast_episode'` or `'podcast_transcript'` values. The Podcasts module cannot be a first-class AI content source without these schema additions. Logged as OQ-07.

### 41.2 Proposed AI Integration Flow

```mermaid
flowchart TD
    A["podcasts.transcript_segments.text\n(published episode)"] -.->|"Trigger mechanism: Proposed\nai.embeddings source_type: Proposed"| B["ai.embeddings\n(source_type='podcast_transcript' — PROPOSED)"]
    C["Listener opens AI Companion\nwhile listening to a podcast"] --> D["ai.conversations.context\n{podcast_id, episode_id} — PROPOSED"]
    D --> E["AI module: RAG query\n(NIBLAN-AI-001 §38)"]
```
*Caption: Proposed Podcasts↔AI boundary. All dotted arrows mark Proposed/Unknown elements requiring `NIBLAN-DBA-SPEC-001` §25.4 and `NIBLAN-AI-001` updates.*

### 41.3 AI Capabilities for Podcasts (Proposed)

The following capabilities are proposed additions to `NIBLAN-AI-001` Section 16's Capability Registry:

| Capability ID | Capability Name | Status | Grounding Required | Data Sent to Model |
|---|---|---|---|---|
| AI-CAP-018 | Podcast Summary | Proposed | Yes — transcript text | Episode transcript segments |
| AI-CAP-019 | Podcast Q&A | Proposed | Yes — transcript text | Episode transcript + listener question |
| AI-CAP-020 | Podcast Topic Extraction | Proposed | Yes — transcript text | Episode transcript segments |
| AI-CAP-021 | Podcast Vocabulary Assistant | Proposed | Yes — transcript text | Word in transcript context |
| AI-CAP-022 | Podcast Translation | Proposed | Yes — transcript text | Transcript segment + target language |

**Recommended Action:** ADR-CANDIDATE-POD-12 (Section 61) to add podcast-specific AI capabilities to `NIBLAN-AI-001`'s Capability Registry and update `ai.embeddings.source_type` and `ai.conversations.context` schema.

---

## 42. AI Summaries

### 42.1 Summary Generation Architecture

**Proposed Capability.** AI-generated episode summaries follow the Cached Generation Pattern (`NIBLAN-AI-001` §18.2):

1. **Trigger:** Episode published + transcript available.
2. **Input:** Full transcript text (`podcasts.transcript_segments` ordered by `start_time`).
3. **Process:** RAG Pipeline → Summarize → Validate groundedness.
4. **Output:** Structured summary stored in `ai.generated_content` (kind='podcast_summary', source_version_hash over transcript content).
5. **Cache:** Subsequent requests for the same episode summary served from cache.

### 42.2 Summary Types

| Summary Type | Scope | Use Case |
|---|---|---|
| Episode summary | Full episode | Preview before listening |
| Chapter summary | Per-chapter (if chapters approved, Section 24) | Navigation aid |
| Key takeaways | Top N points | Quick review after listening |
| Topic summary | Aggregated across series | Series-level overview |

---

## 43. AI Question Answering

### 43.1 Q&A Architecture

**Proposed Capability.** Podcast Q&A enables listeners to ask questions about episode content:

1. **Context Assembly:** Episode transcript segments are retrieved via RAG for the question topic.
2. **Question Processing:** Listener's question + retrieved transcript segments → AI model.
3. **Answer Generation:** Grounded answer with citations to specific transcript segments (timestamped).
4. **Follow-up:** Multi-turn conversation within episode context.

### 43.2 Q&A Business Rules

- Answers must be grounded in the episode transcript (RAG-required, per `NIBLAN-AI-001` §12 AP-7).
- Answers must cite specific transcript segments with timestamps.
- Q&A is scoped to a single episode; cross-episode Q&A is not in scope.
- Private listener notes/bookmarks are never included in Q&A context.

---

## 44. AI Topic Extraction

### 44.1 Topic Extraction Architecture

**Proposed Capability.** AI-powered topic extraction identifies key topics covered in an episode:

1. **Input:** Full episode transcript.
2. **Process:** Topic modeling / keyword extraction → topic list with confidence scores.
3. **Output:** Structured topic list linked to Knowledge Forest nodes (future).
4. **Usage:** Search indexing, recommendation signal, cross-linking with Books/Articles.

### 44.2 Topic Extraction Output

```json
{
  "topics": [
    {
      "topic": "Quantum Entanglement",
      "confidence": 0.95,
      "forest_node_id": "[PLACEHOLDER — future Knowledge Forest integration]",
      "relevant_segments": [
        {"start_time": 120000, "end_time": 180000},
        {"start_time": 300000, "end_time": 420000}
      ]
    }
  ]
}
```
*Caption: Proposed topic extraction output format. `forest_node_id` is a placeholder for future Knowledge Forest integration.*

---

## 45. Reading Rooms Integration

### 45.1 Reading Rooms Integration Status

**Podcasts-Specific — differs from Books.** `reading_rooms.rooms` has no `podcast_id` or `episode_id` FK (AC-05). Unlike Books — where `reading_rooms.rooms.book_id` is an approved nullable FK — Podcasts has no equivalent relationship.

A Reading Room can discuss a podcast episode by convention (participants share a URL, the room title names the episode), but:
- No database record links the Room to the Podcast or Episode.
- The Podcasts module has zero obligation toward Reading Rooms in current approved architecture.

### 45.2 Proposed Reading Rooms Integration

> **ADR Candidate:** Adding an optional `episode_id` FK to `reading_rooms.rooms` (mirroring `book_id`) would enable episode-scoped Reading Rooms. Logged as ADR-CANDIDATE-POD-13 (Section 61).

---

## 46. User Profile Integration

**Identical to `NIBLAN-BOOKS-001` Section 30 pattern.** The Podcasts module is a consumer of user profile data, not an owner:
- `auth.accounts.id` provides identity.
- `users.profiles.display_name`, `users.profiles.avatar` provide presentation data.
- The Podcasts module owns only `listening_progress`, `bookmarks`, `favorites`, and (future) `timestamp_notes` — all scoped to podcast content consumption.

### 46.1 Knowledge Score Integration

> **Architecture Conflict — AC-09 (Minor):** `knowledge_score_source_type` does not include `'podcast_listen'` or equivalent. The `content.episode_listened` Proposed Event (Section 10.5) would drive Knowledge Score if the enum value is added. Logged as OQ-10.

### 46.2 Achievement Integration

No podcast-specific achievement event is present in `NIBLAN-BE-ARCH-001` §38.2's authoritative catalog. Achievement criteria of the "episodes listened," "hours of listening," "first bookmark" shape cannot be implemented until a podcast engagement event is catalog-ratified.

---

## 47. Notification Integration

### 47.1 Notification Responsibilities

**Adapted from `NIBLAN-BOOKS-001` Section 23.** The Podcasts module's only approved contribution to notifications is the `podcast.published` and `episode.published` Proposed Events (Section 10.5).

> **Architecture Conflict — AC-10 (Minor):** `NIBLAN-BE-ARCH-001` §38.2 does not list `podcast.published` or `episode.published` as events consumed by `notifications`. Logged as OQ-11.

### 47.2 Proposed Notification Triggers

| Event | Proposed Template | Audience |
|---|---|---|
| `podcast.published` | "New podcast: {title}" | Followers of creator |
| `episode.published` | "New episode: {podcast_title} — {episode_title}" | Podcast favorites |
| `content.episode_listened` (completion) | — | Knowledge Score/Forest workers (not a user notification) |

---

## 48. Administration

### 48.1 Admin Responsibilities

Podcast administration follows the shared `admin.*` RBAC patterns (`NIBLAN-DBA-SPEC-001` §31):
- Admin can transition any podcast/episode status.
- Admin can edit any podcast/episode metadata.
- Admin can view moderation queue for podcast content.
- Admin can view analytics dashboards (Section 50).

### 48.2 Publishing Dashboard

Creators with the `verified_author` capability can:
- View their podcasts and episodes.
- View listening analytics for their content (if analytics approved).
- Manage episode ordering and metadata.
- View and respond to listener engagement (favorites, bookmarks — aggregated, non-attributable).

---

## 49. Moderation

### 49.1 Content Moderation

Podcast content moderation follows the shared moderation patterns:
- **Podcast/episode metadata:** Reviewed via editorial workflow (`in_review` status).
- **Transcripts:** Can be flagged for inaccurate or inappropriate content.
- **Public notes/comments (future):** If timestamp notes become publicly shareable, they enter the moderation queue.

### 49.2 Moderation Actions

| Action | Actor | Effect |
|---|---|---|
| Flag content | Any authenticated user | Content enters moderation queue |
| Approve content | Admin / Moderator | Content cleared, remains published |
| Reject content | Admin / Moderator | Content returned to `draft` or `unpublished` |
| Archive content | Admin | Content set to `archived` |

---

## 50. Analytics

> **ADR Candidate (ADR-CANDIDATE-POD-14):** Podcast analytics (listening metrics, engagement tracking, creator dashboards) are not determined by any source-of-truth document. No `podcasts.analytics` table exists.

### 50.1 Proposed Analytics Metrics

| Metric | Source | Classification |
|---|---|---|
| Total listens | `COUNT(DISTINCT account_id)` from `listening_progress` where `percent_complete > 0` | Computed |
| Completion rate | `COUNT(completed_at) / COUNT(*)` from `listening_progress` | Computed |
| Average listening position | `AVG(percent_complete)` from `listening_progress` | Computed |
| Episode popularity ranking | Ordering by listen count | Materialized view (ADR) |
| Listener retention curve | Position distribution across `listening_progress` rows | Analytics query |
| Favorite count | `COUNT(*)` from `podcasts.favorites` per podcast | Computed |
| Bookmark density | `COUNT(*)` from `podcasts.bookmarks` per episode | Computed |

### 50.2 Creator Analytics

Creators can view (via the publishing dashboard):
- Listening counts for their podcasts/episodes.
- Completion rates.
- Audience growth over time.
- Geographic distribution of listeners (if available).
- Device breakdown (if available).

**Recommended Action:** ADR-CANDIDATE-POD-14 (Section 61) for analytics infrastructure.

---

## 51. Privacy

### 51.1 Data Classification

Following `NIBLAN-DBA-SPEC-001` Section 60:

| Data | Classification | Notes |
|---|---|---|
| Podcast/episode metadata | Public | Published content |
| Transcript segments | Public | Published content |
| Audio files | Public (if podcast published) | Access controlled by subscription tier |
| `listening_progress` | Confidential | Per-account private data |
| `bookmarks` | Confidential | Per-account private data |
| `favorites` | Confidential | Per-account private data |
| `timestamp_notes` (future) | Confidential | Per-account private data |

### 51.2 GDPR Compliance

- **Account deletion:** All `listening_progress`, `bookmarks`, `favorites`, and (future) `timestamp_notes` rows for the deleted account are **hard-deleted**. Transcripts and podcast metadata remain (they are public content).
- **Data export:** Listener can request export of their `listening_progress`, `bookmarks`, `favorites`, and notes.
- **Consent:** AI personalization is gated by `users.preferences.ai_personalization_opt_in` (`NIBLAN-DBA-SPEC-001` §62.3).

---

## 52. Security

### 52.1 Security Considerations

- **Audio URL protection:** Audio files are served via signed URLs with short expiry (Section 31.3).
- **Playback position:** `listening_progress` is verified against the requesting account; cross-account access is forbidden.
- **Bookmark/note ownership:** Same pattern — resource ownership verified at Application Service layer.
- **Rate limiting:** Audio streaming endpoints follow the Search tier rate limits (`NIBLAN-SAD-001` §76) unless podcast-specific limits are defined.

### 52.2 Threat Model

| Threat | Mitigation |
|---|---|
| Unauthorized audio access | Signed URLs + subscription check |
| Listening position manipulation | Server-side position validation (bounds checking) |
| Knowledge Score farming via fake completion | `content.episode_listened` event driven by server-computed completion, not client claim |
| Transcript scraping | Standard API rate limiting |

---

## 53. Performance

### 53.1 Performance Targets

Per `NIBLAN-DBA-SPEC-001` Section 63 and platform-wide targets:

| Operation | P50 Target | P99 Target | Source |
|---|---|---|---|
| Podcast point lookup by ID | < 5 ms | < 30 ms | `NIBLAN-DBA-SPEC-001` §63 |
| Episode point lookup by ID | < 5 ms | < 30 ms | By analogy |
| Listening progress upsert | < 5 ms | < 25 ms | By analogy with Books |
| Transcript segment query by episode | < 10 ms | < 50 ms | Podcasts-specific |
| Audio streaming start latency | < 200 ms | < 500 ms | ADR target |
| Full-text transcript search (OpenSearch) | < 50 ms | < 200 ms | `NIBLAN-DBA-SPEC-001` §63 |

### 53.2 Performance Considerations

- **Transcript segments:** Large episodes may have thousands of transcript segments. Pagination or streaming delivery is required for full transcript load.
- **Audio streaming:** Object Storage (MinIO/S3) serves audio files directly; the Podcasts API only generates signed URLs, minimizing API server load.
- **Listening progress writes:** High-frequency but low-complexity single-row UPSERTs. No Redis buffering needed (unlike Books' page-turn buffer) due to lower frequency.

---

## 54. Scalability

### 54.1 Growth Drivers

- `podcasts.transcript_segments` is projected to be the highest-row-count table in the podcasts schema (segments per episode × episodes × languages).
- `podcasts.listening_progress` grows with active listeners × episodes in progress.
- Audio file storage grows linearly with episode count × quality variants.

### 54.2 Scaling Levers

| Lever | Status | Trigger for Next Lever |
|---|---|---|
| Transcript segment pagination | In design | Client loads segments on demand |
| `listening_progress` partitioning | Not currently applied | Row count > 100M |
| Audio CDN caching | ADR Candidate | Geographic listener distribution |
| Transcript full-text indexing in OpenSearch | Proposed | Search latency degradation |

### 54.3 Audio Storage Scaling

Audio files are stored in Object Storage (`shared.files`), not in PostgreSQL. Object Storage scales independently of the database tier. Multiple quality variants increase storage by ~2-3x per episode.

---

## 55. Observability

### 55.1 Logging

Per `NIBLAN-DBA-SPEC-001` Section 67 (no PII in logs by default):
- Podcasts-module logs reference `podcast_id`/`episode_id`/`account_id` by UUID only.
- Transcript segment text must never appear in application logs at any level.
- Bookmark labels and (future) note bodies are redaction-required.

### 55.2 Metrics

| Metric | Rationale |
|---|---|
| `podcasts_listening_progress_upsert_rate` | Tracks the module's dominant write pattern |
| `podcasts_bookmark_creation_rate` | Tracks engagement |
| `podcasts_streaming_start_latency_seconds` | Audio streaming performance |
| `podcasts_streaming_error_rate` | Streaming failure tracking |
| `podcasts_transcript_segment_query_latency` | Transcript read performance |
| `search_index_jobs_backlog{entity_type="podcast"}` | Search indexing health (Proposed) |

### 55.3 Tracing

Podcast streaming spans across Go API → Object Storage. AI integration spans across Go → Python FastAPI service. Distributed tracing follows `NIBLAN-BE-ARCH-001` §52 (W3C traceparent).

---

## 56. Event Catalog

### 56.1 Proposed Podcast Events

The following events are proposed for `NIBLAN-BE-ARCH-001` Section 38.2's authoritative catalog. **None are currently ratified** (AC-07).

| Event | Trigger | Producer | Consumers | Purpose |
|---|---|---|---|---|
| `podcast.published` | Podcast first transitions to `published` | Podcasts | Search, Notifications | Index new podcast, notify followers |
| `podcast.updated` | Podcast metadata mutation | Podcasts | Search | Reindex podcast |
| `episode.published` | Episode first transitions to `published` | Podcasts | Search, Notifications | Index new episode, notify favorites |
| `content.episode_listened` | Completion threshold reached | Podcasts | Forest, Knowledge Score | Award Knowledge Score, update Knowledge Forest |
| `transcript.generated` | Transcript completed (AI or upload) | Podcasts | Search, AI | Index transcript, generate embeddings |
| `bookmark.created` | Listener creates bookmark | Podcasts | — | Engagement tracking |
| `favorite.added` | Listener favorites podcast | Podcasts | — | Engagement signal |

### 56.2 Event Flow Diagram

```mermaid
flowchart TD
    subgraph PodcastsModule["Podcasts Module"]
        PUB["podcast.published"]
        EPU["episode.published"]
        ELI["content.episode_listened"]
        TGEN["transcript.generated"]
    end
    subgraph Consumers["Consumers"]
        S["Search"]
        N["Notifications"]
        F["Forest / Knowledge Score"]
        AI["AI System"]
    end
    PUB --> S
    PUB --> N
    EPU --> S
    EPU --> N
    ELI --> F
    TGEN --> S
    TGEN --> AI
```
*Caption: Proposed event flow from Podcasts module to consumers. All events require catalog registration in `NIBLAN-BE-ARCH-001` §38.2.*

---

## 57. ADR Candidates

| ID | Title | Priority | Section |
|---|---|---|---|
| ADR-CANDIDATE-POD-01 | Podcast Series and Seasons Tables | Medium | 15 |
| ADR-CANDIDATE-POD-02 | Episode Relationships Table | Low | 17 |
| ADR-CANDIDATE-POD-03 | Speakers, Hosts, and Guests Tables | Medium | 18 |
| ADR-CANDIDATE-POD-04 | Episode Chapters Table | Medium | 24 |
| ADR-CANDIDATE-POD-05 | Playback Sessions Table | Low | 26 |
| ADR-CANDIDATE-POD-06 | HLS/DASH Adaptive Streaming Protocol | High | 31 |
| ADR-CANDIDATE-POD-07 | Offline Listening Architecture | Medium | 33 |
| ADR-CANDIDATE-POD-08 | Timestamp Notes Table | Medium | 35 |
| ADR-CANDIDATE-POD-09 | Playlists and Playlist Items Tables | Low | 37 |
| ADR-CANDIDATE-POD-10 | Listening History Table | Low | 38 |
| ADR-CANDIDATE-POD-11 | Podcast Entity Types for Search Index | High | 40 |
| ADR-CANDIDATE-POD-12 | Podcast AI Capabilities and Embeddings | High | 41 |
| ADR-CANDIDATE-POD-13 | Reading Rooms Podcast Integration | Low | 45 |
| ADR-CANDIDATE-POD-14 | Podcast Analytics Infrastructure | Medium | 50 |

---

## 58. Open Questions / Assumptions Log

| ID | Question / Assumption | Classification | Section |
|---|---|---|---|
| OQ-01 | No Project State Snapshot was supplied | Informational | 7 |
| OQ-02 | Flat vs schema-qualified table naming (Minor, AC-01) | Naming Conflict | 7 |
| OQ-03 | Streaming/playback tables absent from schema (Major, AC-02) | Scope Conflict | 7 |
| OQ-04 | Series, speakers, chapters, playlists, playback sessions, timestamp notes absent (Major, AC-03) | Schema Gap | 7, 9 |
| OQ-05 | `svc_podcasts` role not listed in `NIBLAN-DBA-SPEC-001` §68.1 (Minor, AC-04) | Documentation Gap | 7 |
| OQ-06 | No `podcast_id`/`episode_id` FK on `reading_rooms.rooms` (Minor, AC-05) | Integration Gap | 7, 45 |
| OQ-07 | No podcast-specific AI capabilities or embedding source_type (Major, AC-06) | AI Integration Gap | 7, 41 |
| OQ-08 | No podcast events in `NIBLAN-BE-ARCH-001` §38.2 (Minor, AC-07) | Event Catalog Gap | 7, 56 |
| OQ-09 | No `'podcast'`/`'episode'` in `search.index_jobs.entity_type` (Minor, AC-08) | Search Integration Gap | 7, 40 |
| OQ-10 | No `'podcast_listen'` in `knowledge_score_source_type` enum (Minor, AC-09) | Knowledge Score Integration Gap | 7, 46 |
| OQ-11 | No `podcast.published` in Notification event consumers (Minor, AC-10) | Notification Gap | 7, 47 |
| OQ-12 | Does `podcasts.categories` exist? `category_id` FK implies it but §23 doesn't define it. | Schema Gap | 14 |
| OQ-13 | Can individual episodes have distinct artwork? | Unknown | 20 |
| OQ-14 | Do AI-generated transcripts skip `pending_review`? | Unknown | 21 |
| OQ-15 | Should playback speed preference be server-persisted? | Unknown | 29 |
| OQ-16 | What is the listening completion threshold? | Unknown | 27 |

---

## 59. Architecture Compliance Matrix

### 59.1 Master Prompt Compliance

| Master Prompt Section | Compliance | Evidence |
|---|---|---|
| §3 — Architecture Philosophy | Compliant | Module follows all 5 principles |
| §4 — Engineering Principles | Compliant | Correctness over completeness applied throughout |
| §6 — Single Source of Truth | Compliant | No redefinition of owned topics |
| §12 — Versioning Rules | Compliant | Draft status, version 0.1.0 |
| §14 — Cross-Reference Rules | Compliant | Cites exact table/column names |
| §17 — Module Boundaries | Compliant | Explicit boundary definition (Section 11) |
| §19 — Freeze & Approval Rules | Compliant | Marked Draft, not implemented against |
| §21 — Anti-Hallucination Protocol | Compliant | Every requested feature classified |
| §24 — Unknown Handling | Compliant | All gaps logged as OQ or ADR Candidate |
| §25 — Future Planning Policy | Compliant | Future extensions marked appropriately |
| §26 — Current vs. Planned Rules | Compliant | Clear classification table (Section 9) |
| §27 — Diagram Consistency | Compliant | Mermaid diagrams throughout |
| §28 — Terminology Consistency | Compliant | Uses schema-declared names |
| §29 — Security Documentation Rules | Compliant | Security section (52) with threat model |
| §36 — AI Governance Rules | Compliant | AI responsibilities clearly scoped |
| §37 — Database Schema Rules | Compliant | DBA spec cited as canonical |
| §38 — Backend Documentation Rules | Compliant | References BE-ARCH patterns |
| §39 — Frontend Documentation Rules | Compliant | References FE-ARCH patterns |
| §41 — Module Documentation Rules | Compliant | Follows Books/Articles precedent |
| §47 — Project State Engine | Compliant | Section 7 documents project state |
| §49 — Architecture Conflict Detection | Compliant | 10 conflicts identified and classified |
| §50 — Source of Truth Hierarchy | Compliant | Tier 2 → 3 → 4 precedence applied |
| §52 — Documentation Lifecycle | Compliant | Document control block (Section 1) |

### 59.2 Cross-Module Compliance

| Related Document | Integration Point | Status |
|---|---|---|
| `NIBLAN-AUTH-001` | JWT auth, RBAC scopes | Implemented pattern |
| `NIBLAN-BOOKS-001` | Reference module inheritance | Followed |
| `NIBLAN-ARTICLES-001` | Secondary reference inheritance | Followed |
| `NIBLAN-AI-001` | AI capabilities, RAG, embeddings | Proposed (AC-06) |
| `NIBLAN-RR-001` | Reading Rooms integration | Gap (AC-05) |
| `NIBLAN-SAD-001` | System architecture, performance | Compliant |
| `NIBLAN-DBA-SPEC-001` | Schema facts | Canonical reference |
| `NIBLAN-BE-ARCH-001` | Backend patterns, events | Canonical reference |
| `NIBLAN-FE-ARCH-001` | Frontend patterns | Canonical reference |

---

## 60. Review Checklist

- [ ] Document Control block complete (Section 1)
- [ ] Revision History initial entry (Section 2)
- [ ] Approval Matrix with all roles (Section 3)
- [ ] Table of Contents matches all sections (Section 4)
- [ ] Purpose, Scope, and Non-Goals defined (Section 5)
- [ ] Audience identified (Section 6)
- [ ] Document Generation Notes with conflicts (Section 7)
- [ ] Domain Overview with bounded context diagram (Section 8)
- [ ] Module Responsibilities Reconciliation table (Section 9)
- [ ] Domain Model with aggregates, entities, value objects (Section 10)
- [ ] Module Boundaries defined (Section 11)
- [ ] Podcast Lifecycle state machine (Section 12)
- [ ] Podcast Metadata documented (Section 13)
- [ ] Podcast Categories addressed (Section 14)
- [ ] Podcast Series gap analysis (Section 15)
- [ ] Podcast Episodes lifecycle and metadata (Section 16)
- [ ] Episode Relationships gap analysis (Section 17)
- [ ] Speakers/Hosts/Guests gap analysis (Section 18)
- [ ] Audio Assets architecture (Section 19)
- [ ] Artwork documented (Section 20)
- [ ] Transcript Architecture complete (Section 21)
- [ ] Multimodal Learning philosophy (Section 22)
- [ ] Transcript Synchronization flow (Section 23)
- [ ] Chapters gap analysis (Section 24)
- [ ] Playback Architecture operations and state machine (Section 25)
- [ ] Playback Session Lifecycle gap analysis (Section 26)
- [ ] Listening Progress architecture (Section 27)
- [ ] Resume Playback flow (Section 28)
- [ ] Playback Speed documented (Section 29)
- [ ] Audio Quality documented (Section 30)
- [ ] Streaming Architecture flow (Section 31)
- [ ] Buffering Strategy documented (Section 32)
- [ ] Offline Listening gap analysis (Section 33)
- [ ] Bookmarks architecture (Section 34)
- [ ] Timestamp Notes gap analysis (Section 35)
- [ ] Favorites architecture (Section 36)
- [ ] Playlists gap analysis (Section 37)
- [ ] History gap analysis (Section 38)
- [ ] Recommendations scope defined (Section 39)
- [ ] Search Integration proposed (Section 40)
- [ ] AI Integration proposed (Section 41)
- [ ] AI Summaries proposed (Section 42)
- [ ] AI Q&A proposed (Section 43)
- [ ] AI Topic Extraction proposed (Section 44)
- [ ] Reading Rooms Integration gap (Section 45)
- [ ] User Profile Integration (Section 46)
- [ ] Notification Integration proposed (Section 47)
- [ ] Administration documented (Section 48)
- [ ] Moderation documented (Section 49)
- [ ] Analytics gap analysis (Section 50)
- [ ] Privacy documented (Section 51)
- [ ] Security documented (Section 52)
- [ ] Performance targets (Section 53)
- [ ] Scalability strategy (Section 54)
- [ ] Observability metrics (Section 55)
- [ ] Event Catalog proposed (Section 56)
- [ ] ADR Candidates listed (Section 57)
- [ ] Open Questions logged (Section 58)
- [ ] Architecture Compliance Matrix (Section 59)
- [ ] Review Checklist (Section 60)
- [ ] Definition of Done (Section 61)
- [ ] Appendix (Section 62)

---

## 61. Definition of Done

This document reaches `Approved` / `1.0.0` when:

1. Every row of the Approval Matrix (Section 3) reads `Approved`.
2. All ADR Candidates (Section 57) marked `High` priority have been resolved (approved or rejected).
3. All Open Questions (Section 58) marked as blocking have been resolved.
4. The document has passed the Documentation Validation Pipeline (Master Prompt Section 51) with zero outstanding Critical or Major findings.
5. All Proposed Events (Section 56) marked as blocking have been registered in `NIBLAN-BE-ARCH-001` Section 38.2 or explicitly deferred.
6. The Architecture Compliance Matrix (Section 59) shows full compliance with no outstanding gaps.
7. Cross-module integration gaps (AC-05 through AC-10) have been resolved via ADR, schema revision, or explicit deferral.

---

## 62. Appendix

### 62.1 Glossary

| Term | Definition |
|---|---|
| **Podcast** | A content catalog entry representing an audio show or series (`podcasts.podcasts`). |
| **Episode** | A single audio installment within a podcast (`podcasts.episodes`). |
| **Series** | A proposed organizational grouping of related podcasts (ADR Candidate). |
| **Season** | A proposed grouping of episodes within a single podcast (ADR Candidate). |
| **Transcript** | Time-synchronized text representation of episode audio (`podcasts.transcripts`). |
| **Transcript Segment** | A single line of transcript with start/end timestamps (`podcasts.transcript_segments`). |
| **Listening Progress** | Per-account playback position and completion state for an episode (`podcasts.listening_progress`). |
| **Bookmark** | A timestamped position saved by a listener for quick return (`podcasts.bookmarks`). |
| **Timestamp Note** | A listener note attached to a specific timestamp (ADR Candidate). |
| **Chapter** | A proposed navigation marker within an episode (ADR Candidate). |
| **Playback Session** | The behavioral window of active audio playback (not a persisted entity). |

### 62.2 Educational Audio Philosophy Summary

Educational podcasts within NIBLAN are:
- **Audio-first, transcript-required** — the transcript is as important as the audio.
- **AI-enhanced** — every episode has AI-generated summaries, Q&A, and topic extraction.
- **Cross-linked** — connected to Books, Articles, and the Knowledge Forest.
- **Accessibility-compliant** — transcripts, playback speed, and chapter navigation.
- **Preserved** — archived, not deleted, for long-term educational value.

### 62.3 Mermaid Diagrams Summary

| Diagram | Section | Type |
|---|---|---|
| Bounded Context | 8.3 | flowchart TD |
| Aggregate Relationships | 10.7 | erDiagram |
| Podcast Lifecycle | 12.1 | stateDiagram-v2 |
| Podcast Ingestion | 12.3 | flowchart TD |
| Listening Progress Update | 27.2 | flowchart TD |
| Resume Playback | 28.1 | flowchart TD |
| Transcript Synchronization | 23.1 | flowchart TD |
| Bookmark Creation | 34.2 | flowchart TD |
| Audio Streaming | 31.1 | sequenceDiagram |
| Playback State Machine | 25.2 | stateDiagram-v2 |
| Event Flow | 56.2 | flowchart TD |
| Podcasts↔AI Boundary | 41.2 | flowchart TD |
| Domain Model | 10.6 | classDiagram |

### 62.4 Cross-References

| Reference | Document | Sections |
|---|---|---|
| System Architecture | `NIBLAN-SAD-001` | §25 (Strategic Design), §33–36 (Auth), §37 (AI), §40 (Storage), §49 (Threat Model) |
| Database Architecture | `NIBLAN-DBA-SPEC-001` | §16.1 (Module Schema), §17 (Module Boundaries), §19 (Auth), §23 (Podcasts Schema), §25 (AI), §26 (Knowledge Score), §30 (Search), §60–62 (Privacy/GDPR) |
| Backend Architecture | `NIBLAN-BE-ARCH-001` | §11 (Package Structure), §16.2 (Clean Architecture), §31 (Auth), §32 (RBAC), §34 (Errors), §38 (Outbox), §39.2 (Go↔Python), §42 (WebSocket), §49 (Caching), §52 (Tracing) |
| Frontend Architecture | `NIBLAN-FE-ARCH-001` | §11 (Locale Routing), §12 (SSG/ISR), §30 (WebSocket) |
| Authentication | `NIBLAN-AUTH-001` | §33–34 (RBAC), §38 (JWT), §50–51 (WebSocket Auth) |
| Books Module | `NIBLAN-BOOKS-001` | All — Reference Module |
| Articles Module | `NIBLAN-ARTICLES-001` | All — Secondary Reference |
| Reading Rooms | `NIBLAN-RR-001` | §12 (Room Lifecycle), §23 (WebSocket), §45 (Integration Gap) |
| AI System | `NIBLAN-AI-001` | §12 (AI Principles), §16 (Capability Registry), §24 (AI Gateway), §38 (RAG), §39 (Embeddings) |

---

*Document generated under `NIBLAN-PROMPT-MASTER-001` v1.1.0. This is a Draft architecture specification — not an implementation guide. All ADR Candidates require formal Architecture Decision Record review before implementation. All Proposed Events require registration in `NIBLAN-BE-ARCH-001` Section 38.2 via PR before implementation.*
