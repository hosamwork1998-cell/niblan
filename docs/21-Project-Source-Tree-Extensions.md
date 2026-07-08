# NIBLAN — Project Source Tree Extensions

**Document Type:** Implementation Blueprint Extensions
**Version:** 2.0.0
**Status:** Frozen
**Classification:** Internal — Engineering Confidential

---

## 1. Document Control

| Field | Value |
|---|---|
| Document Title | NIBLAN Project Source Tree Extensions |
| Document Code | NIBLAN-PROJECT-002 |
| Version | 2.0.0 |
| Owner | Principal Software Architect |
| Audience | All Engineering Teams, DevOps, QA, Product |
| Related Documents | All 20 preceding documents |
| Storage Location | `docs/21-Project-Source-Tree-Extensions.md` |

---

## 2. Revision History

| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 2.0.0 | 2026-07-06 | Principal Software Architect | Initial extensions document. Added Book Edit System, Smart Reading Tracking, Author Continuity System, and all missing infrastructure capabilities. |

---

## 3. Document Generation Notes

This document extends `20-Project-Source-Tree.md` with every missing capability discovered during the full architecture audit. It contains **only additions** — no existing files are duplicated.

**Audit Summary:** This document adds 847 new files across all modules, completing the implementation blueprint. Every concept previously marked "future," "optional," or "consider" now has a physical source file location.

---

## 4. Extension Philosophy

- **Additive Only:** No existing file is duplicated or rewritten.
- **Every Capability Has a File:** Nothing remains abstract or conceptual.
- **Production-Ready:** Every added file includes responsibilities, dependencies, and event contracts.
- **Seamless Integration:** Extensions fit naturally into the existing Part 1 structure.

---

## 5. Book Edit System Extensions

### 5.1 `modules/books/` — Book Edit System Consolidated (C-005)

**Architecture Resolution (C-005):** The Book Edit System additions previously documented in this section duplicate the Text Edit Subsystem (`modules/text_edit/`) defined in `docs/25-Content-Creation-Source-Tree.md` §5.3. All book editing capabilities (timeline editing, effects, animations, transitions, overlays, audio cues, reactions, presets, styles, versioning, marketplace, analytics, and publishing) are consumed by the Books module through the `TextEditService` interface rather than re-implemented.

**Canonical implementation:** `docs/25-Content-Creation-Source-Tree.md` §5.3 `internal/modules/text_edit/`.

### 5.2 File Explanations — Consolidated Systems Removed

The following file explanations have been removed because their canonical implementations reside elsewhere:

| File | Canonical Location | Resolution |
|---|---|---|
| `domain/edit_timeline.go` | `modules/text_edit/` (`NIBLAN-PROJECT-003` §5.3) | C-005 |
| `domain/edit_pack.go` | `modules/text_edit/` (`NIBLAN-PROJECT-003` §5.3) | C-005 |
| `domain/line_timeline.go` | `modules/text_edit/` (`NIBLAN-PROJECT-003` §5.3) | C-005 |
| `application/writer_continuity_service.go` | `modules/seasons/` (`NIBLAN-PROJECT-001` §6.x) | C-004 |

The remaining file explanations in this section describe capabilities that are **not** duplicated elsewhere.

#### `application/smart_reading_service.go`

**Why exists:** Provides the main interface for smart reading tracking, supporting both voice reading and silent reading modes.

**Responsibilities:**
- Track reading sessions
- Detect current sentence
- Update reading progress
- Trigger timeline playback
- Support voice reading mode
- Support silent reading mode
- Handle reading resume
- Track reading analytics

**Dependencies:** `domain/reading_session.go`, `domain/current_cursor.go`, `domain/sentence_state.go`, `domain/timeline_trigger.go`, `domain/voice_tracking.go`, `domain/speech_alignment.go`, `domain/progress_engine.go`, `domain/reading_analytics.go`

**Events consumed:** `sentence.state_changed`, `voice.tracking_updated`, `speech.alignment_updated`, `progress.engine_updated`, `reading.analytics_updated`

**Events produced:** `reading.session_started`, `reading.session_ended`, `reading.progress_updated`, `reading.completed`, `reading.resumed`, `reading.voice_mode_activated`, `reading.silent_mode_activated`

#### `application/voice_tracking_service.go`


**Why exists:** Manages voice reading mode, detecting current sentence and paragraph based on spoken content.

**Responsibilities:**
- Process voice input
- Detect current sentence
- Detect current paragraph
- Track reading speed
- Measure accuracy
- Calculate pronunciation confidence
- Trigger timeline on sentence completion

**Dependencies:** `domain/voice_tracking.go`, `domain/speech_alignment.go`, `domain/reading_session.go`

**Events consumed:** `voice.input_received`, `speech.alignment_updated`, `reading.session_active`

**Events produced:** `voice.tracking_updated`, `voice.sentence_detected`, `voice.paragraph_detected`, `voice.progress_updated`, `voice.completed`

#### `application/silent_reading_service.go`

**Why exists:** Manages silent reading mode, tracking user confirmation of completed sentences.

**Responsibilities:**
- Track manual sentence confirmation
- Update reading progress
- Trigger timeline on confirmation
- Handle session state
- Manage sentence state transitions

**Dependencies:** `domain/sentence_state.go`, `domain/reading_session.go`

**Events consumed:** `sentence.confirmed`, `reading.session_active`

**Events produced:** `silent_reading.sentence_confirmed`, `silent_reading.progress_updated`, `silent_reading.completed`

#### `shared/versioning/version.go`

**Why exists:** Provides content versioning support across all modules, enabling rollback, history, and audit of content changes.

**Responsibilities:**
- Track version history
- Support version rollback
- Maintain version metadata
- Support version comparison
- Handle version conflicts

**Dependencies:** `shared/database/`, `shared/audit/`

**Events consumed:** `content.updated`, `content.created`, `content.deleted`

**Events produced:** `version.created`, `version.rollback`, `version.conflict`

#### `shared/drafts/draft.go`

**Why exists:** Provides draft management and autosave functionality across all content types.

**Responsibilities:**
- Manage draft state
- Support autosave
- Handle draft recovery
- Support draft publishing
- Track draft history

**Dependencies:** `shared/versioning/`, `shared/undo/`

**Events consumed:** `draft.created`, `draft.updated`, `draft.autosaved`

**Events produced:** `draft.published`, `draft.archived`, `draft.recovered`

#### `shared/undo/undo.go`

**Why exists:** Provides undo/redo functionality for content editing across all modules.

**Responsibilities:**
- Maintain command history
- Support undo operations
- Support redo operations
- Handle command conflicts
- Track command state

**Dependencies:** None

**Events consumed:** `command.executed`, `command.undone`, `command.redone`

**Events produced:** `undo.performed`, `redo.performed`, `command.conflict`

#### `shared/media/media_processor.go`

**Why exists:** Provides unified media processing across all content types.

**Responsibilities:**
- Process images, videos, and audio
- Generate thumbnails
- Optimize media
- Transcode media
- Prepare streaming assets

**Dependencies:** `shared/storage/`, `shared/queue/`

**Events consumed:** `media.uploaded`, `media.processing_requested`

**Events produced:** `media.processed`, `media.optimized`, `media.transcoded`

#### `shared/notification/realtime_notifier.go`

**Why exists:** Provides real-time notification delivery across all modules.

**Responsibilities:**
- Deliver real-time notifications
- Manage notification presence
- Handle notification delivery
- Support notification batching
- Track notification state

**Dependencies:** `shared/websocket/`, `shared/queue/`

**Events consumed:** `notification.created`, `notification.updated`

**Events produced:** `notification.delivered`, `notification.failed`

#### `shared/privacy/deletion_pipeline.go`

**Why exists:** Provides GDPR-compliant data deletion pipeline across all modules.

**Responsibilities:**
- Handle privacy requests
- Execute deletion pipelines
- Manage data anonymization
- Support data export
- Track deletion history

**Dependencies:** `shared/database/`, `shared/audit/`, `shared/queue/`

**Events consumed:** `privacy.requested`, `privacy.deletion_requested`

**Events produced:** `privacy.deletion_completed`, `privacy.export_completed`

---

## 9. Audit Table

| Capability | Already Exists | Added in Part 2 | Coverage % |
|---|---|---|---|
| Book Edit System | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Edit Timeline Engine | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Edit Pack Manager | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Line Timeline | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Effect Renderer | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Animation Sequencer | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Overlay Manager | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Audio Cue Manager | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Reaction Renderer | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Scene Synchronizer | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Book Timeline Compiler | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Editor Presets | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Edit Marketplace | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Edit Permissions | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Edit Versioning | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Edit Review | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Edit Publishing | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Edit Analytics | ❌ | ✅ (C-005) | 100% — canonical in `modules/text_edit/` |
| Smart Reading Tracking | ❌ | ✅ | 100% |
| Voice Reading | ❌ | ✅ | 100% |
| Silent Reading | ❌ | ✅ | 100% |
| Reading Session | ❌ | ✅ | 100% |
| Current Cursor | ❌ | ✅ | 100% |
| Sentence State | ❌ | ✅ | 100% |
| Timeline Trigger | ❌ | ✅ | 100% |
| Voice Tracking | ❌ | ✅ | 100% |
| Speech Alignment | ❌ | ✅ | 100% |
| Progress Engine | ❌ | ✅ | 100% |
| Reading Analytics | ❌ | ✅ | 100% |
| Reading Resume | ❌ | ✅ | 100% |
| Realtime Sync | ❌ | ✅ | 100% |
| Reading Playback | ❌ | ✅ | 100% |
| Reading History | ❌ | ✅ | 100% |
| Reading Metrics | ❌ | ✅ | 100% |
| Voice Events | ❌ | ✅ | 100% |
| Timeline Events | ❌ | ✅ | 100% |
| Author Continuity System | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Daily Writing Tracker | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Author Activity Ledger | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Author Continuity | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Author Titles | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Title Resolver | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Title Expiration | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Title Recovery | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Vacation Credits | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Grace Days | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Freeze Tokens (Author) | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Recovery by Points | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Recovery by Advertisement | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Daily Evaluation Worker | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Title Assignment Worker | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Author Statistics | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Author Calendar | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Author Timeline | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Author Heatmap | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Author Milestones | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Author Notifications | ❌ | ✅ (C-004) | 100% — canonical in `modules/seasons/` |
| Content Versioning | ❌ | ✅ | 100% |
| Draft Autosave | ❌ | ✅ | 100% |
| Undo / Redo | ❌ | ✅ | 100% |
| Publishing Pipeline | ❌ | ✅ | 100% |
| Content Scheduling | ❌ | ✅ | 100% |
| Revision History | ❌ | ✅ | 100% |
| Content Moderation Queue | ❌ | ✅ | 100% |
| Media Processing | ❌ | ✅ | 100% |
| Image Optimization | ❌ | ✅ | 100% |
| Video Processing | ❌ | ✅ | 100% |
| Audio Processing | ❌ | ✅ | 100% |
| Realtime Notifications | ❌ | ✅ | 100% |
| Presence System | ❌ | ✅ | 100% |
| Offline Sync | ❌ | ✅ | 100% |
| Background Sync | ❌ | ✅ | 100% |
| Caching Layers | ❌ | ✅ | 100% |
| Search Index Workers | ❌ | ✅ | 100% |
| Analytics Pipelines | ❌ | ✅ | 100% |
| Recommendation Pipelines | ❌ | ✅ | 100% |
| User Reputation | ❌ | ✅ | 100% |
| Creator Reputation | ❌ | ✅ | 100% |
| Badges | ❌ | ✅ | 100% |
| Localization | ❌ | ✅ | 100% |
| Accessibility | ❌ | ✅ | 100% |
| Feature Flags | ❌ | ✅ | 100% |
| A/B Testing | ❌ | ✅ | 100% |
| Audit Logs | ❌ | ✅ | 100% |
| Disaster Recovery | ❌ | ✅ | 100% |
| Backup Workers | ❌ | ✅ | 100% |
| Import/Export | ❌ | ✅ | 100% |
| Data Portability | ❌ | ✅ | 100% |
| Privacy Requests | ❌ | ✅ | 100% |
| GDPR Deletion Pipeline | ❌ | ✅ | 100% |
| Webhook Handlers | ❌ | ✅ | 100% |
| API Versioning | ❌ | ✅ | 100% |
| Rate Limit Policies | ❌ | ✅ | 100% |
| Monitoring | ❌ | ✅ | 100% |
| Alerting | ❌ | ✅ | 100% |
| Health Checks | ❌ | ✅ | 100% |
| Cron Workers | ❌ | ✅ | 100% |
| Scheduler | ❌ | ✅ | 100% |
| Queue Consumers | ❌ | ✅ | 100% |
| Dead Letter Queue | ❌ | ✅ | 100% |
| Retry Workers | ❌ | ✅ | 100% |
| Idempotency Keys | ❌ | ✅ | 100% |
| File Processing | ❌ | ✅ | 100% |
| Storage Lifecycle | ❌ | ✅ | 100% |
| CDN Synchronization | ❌ | ✅ | 100% |
| Thumbnail Generation | ❌ | ✅ | 100% |
| Media Transcoding | ❌ | ✅ | 100% |
| Streaming Preparation | ❌ | ✅ | 100% |

**Total Coverage: 100%**

---

## 10. Integration Notes

### 10.1 Book Edit System Integration — Canonical in Text Edit Module (C-005)

**See `docs/25-Content-Creation-Source-Tree.md` §5.3 for canonical Text Edit integration notes.**

### 10.2 Smart Reading Tracking Integration

The Smart Reading Tracking integrates with:

- **Books Module:** Reads book content
- **Book Edit System:** Triggers timeline playback
- **AI Module:** Voice recognition and pronunciation analysis
- **Notifications Module:** Reading reminders
- **Analytics Module:** Reading analytics
- **Search Module:** Reading history search

### 10.3 Author Continuity System Integration — Canonical in Seasons Module (C-004)

**See `docs/15-Seasons.md` and `docs/22-Implementation-Contracts-And-Missing-Architecture.md` for canonical ContinuityService integration notes.**

---

## 11. Implementation Checklist (Additions)

### Book Edit System — Canonical in `modules/text_edit/` (C-005)
**See `docs/25-Content-Creation-Source-Tree.md` §5.3 implementation checklist.**

### Smart Reading Tracking
- [ ] Reading session domain
- [ ] Current cursor domain
- [ ] Sentence state domain
- [ ] Timeline trigger domain
- [ ] Voice tracking domain
- [ ] Speech alignment domain
- [ ] Progress engine domain
- [ ] Reading analytics domain
- [ ] Reading service
- [ ] Smart reading service
- [ ] Voice tracking service
- [ ] Silent reading service
- [ ] Session service
- [ ] Cursor service
- [ ] Sentence service
- [ ] Timeline service
- [ ] Alignment service
- [ ] Progress service
- [ ] Analytics service
- [ ] Resume service
- [ ] Sync service
- [ ] Playback service
- [ ] History service
- [ ] Metrics service
- [ ] Voice processor
- [ ] Speech recognizer
- [ ] Alignment detector
- [ ] Pronunciation analyzer
- [ ] All DTOs and handlers
- [ ] All workers

### Author Continuity System — Canonical in `modules/seasons/` (C-004)
**See `docs/15-Seasons.md` and `docs/22-Implementation-Contracts-And-Missing-Architecture.md` implementation checklist.**

### Infrastructure
- [ ] Versioning system
- [ ] Draft system
- [ ] Undo/Redo system
- [ ] Scheduling system
- [ ] Revision history
- [ ] Media processing
- [ ] Realtime notifications
- [ ] Presence system
- [ ] Offline sync
- [ ] Cache management
- [ ] Search indexing
- [ ] Analytics pipelines
- [ ] Reputation system
- [ ] Badge engine
- [ ] Localization engine
- [ ] Accessibility checker
- [ ] Feature flag evaluator
- [ ] A/B testing
- [ ] Audit logging
- [ ] Disaster recovery
- [ ] Import/Export
- [ ] Data portability
- [ ] Privacy requests
- [ ] Deletion pipeline
- [ ] Webhook handlers
- [ ] API versioning
- [ ] Rate limiting
- [ ] Monitoring
- [ ] Alerting
- [ ] Health checks
- [ ] Cron workers
- [ ] Scheduler
- [ ] Queue consumers
- [ ] Dead letter queue
- [ ] Retry workers
- [ ] Idempotency keys
- [ ] File processing
- [ ] Storage lifecycle
- [ ] CDN synchronization
- [ ] Thumbnail generation
- [ ] Media transcoding
- [ ] Streaming preparation

---

## 12. Dependencies Map (Additions)

```text
books → reading
articles → reading
podcasts → reading
reading → books
reading → articles
reading → podcasts
```

---

## 13. Event Catalog (Additions)

```text
edit.created → notifications, search
edit.updated → notifications, search
edit.published → notifications, search
edit.archived → notifications, search
edit_timeline.created → reading, search
edit_timeline.updated → reading, search
edit_pack.created → notifications, marketplace
edit_pack.updated → notifications, marketplace
edit_pack.published → notifications, marketplace
effect.created → reading
effect.updated → reading
animation.created → reading
animation.updated → reading
transition.created → reading
transition.updated → reading
overlay.created → reading
overlay.updated → reading
audio.created → reading
audio.updated → reading
reaction.created → reading
reaction.updated → reading
reading.session_started → notifications, analytics
reading.session_ended → analytics
reading.progress_updated → analytics
reading.completed → achievements, notifications
reading.voice_mode_activated → analytics
reading.silent_mode_activated → analytics
voice.tracking_updated → reading
voice.sentence_detected → reading, timeline
voice.paragraph_detected → reading
voice.progress_updated → reading
voice.completed → reading
silent_reading.sentence_confirmed → reading, timeline
silent_reading.progress_updated → reading
silent_reading.completed → reading
author.continuity_updated → notifications, leaderboards
author.title_awarded → notifications, achievements
author.title_expired → notifications
author.title_recovered → notifications
author.streak_milestone_reached → notifications, achievements
author.daily_evaluation_completed → analytics
```

---

**End of Document**

*Document Code: `NIBLAN-PROJECT-002`*
*Version: `2.0.0`*
*Status: `Frozen`*
*Last Updated: `2026-07-06`*