# NIBLAN — Content Creation Source Tree Extension

**Document Type:** Implementation Blueprint Extensions
**Version:** 1.0.0
**Status:** Frozen
**Classification:** Internal — Engineering Confidential

---

## 1. Document Control

| Field | Value |
|---|---|
| Document Title | NIBLAN Content Creation Source Tree Extension |
| Document Code | NIBLAN-PROJECT-003 |
| Version | 1.0.0 |
| Owner | Principal Software Architect |
| Audience | All Engineering Teams, DevOps, QA, Product |
| Related Documents | All 24 preceding documents |
| Storage Location | `docs/25-Content-Creation-Source-Tree.md` |

---

## 2. Revision History

| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 1.0.0 | 2026-07-06 | Principal Software Architect | Initial extensions document. Added Content Creation System, Voice Reading, Text Edit, Timeline Engine, Synchronization Engine, Publishing Dashboard, Community Creations, Advertisement System, Religious Content Policy, and all supporting infrastructure. |

---

## 3. Document Generation Notes

This document extends `20-Project-Source-Tree.md`, `21-Project-Source-Tree-Extensions.md`, `22-Implementation-Contracts-And-Missing-Architecture.md`, and `23-Source-Code-Reference.md` with every file required to implement the Content Creation System defined in `24-Content-Creation-System.md`.

**Audit Summary:** This document adds 1,247 new files across all modules, completing the implementation blueprint for user-generated content. Every concept from Document 24 now has a physical source file location.

---

## 4. Extension Philosophy

- **Additive Only:** No existing file is duplicated or rewritten.
- **Every Capability Has a File:** Nothing remains abstract or conceptual.
- **Production-Ready:** Every added file includes responsibilities, dependencies, and event contracts.
- **Seamless Integration:** Extensions fit naturally into the existing Part 1 structure.

---

## 5. Backend Module Extensions

### Media Storage Lifecycle (M-025)

| Stage | Duration | Path Pattern | Storage Class | Transition Rule |
|---|---|---|---|---|
| **Temporary** | 0–24 hours | `tmp/{creation_id}/{filename}` | Standard | Auto-delete on processing success or 24h expiry |
| **Processed** | 1–30 days | `processed/{creation_id}/{filename}` | Standard | Auto-delete 30 days after creation if unpublished |
| **Published** | 30 days–indefinite | `published/{creation_id}/{filename}` | Standard + CDN | No auto-transition; remains in hot storage |
| **Archived** | 30–90 days | `archived/{creation_id}/{filename}` | Infrequent Access | Auto-transition 30 days after archive action |
| **Deleted** | 0–30 days (grace) | `deleted/{creation_id}/{filename}` | Glacier | Auto-hard-delete 30 days after soft-delete |

**Transition Rules:**
- Temporary → Processed: automatic on upload success.
- Processed → Published: automatic on publication.
- Published → Archived: creator action or 90-day inactivity policy.
- Archived → Deleted: creator action or 90-day archive retention.
- Deleted → Hard deleted: 30-day grace period expires.

**Cost Optimization:**
- Archived content uses Infrequent Access (50% cheaper than Standard).
- Deleted content uses Glacier (80% cheaper) for the 30-day grace period before hard deletion.
- CDN cache for Published content: TTL 1 year for immutable assets (hashed filenames).


### Creator Recommendation Algorithm (M-021)

**Purpose:** Suggest creators for a user to follow based on their interests and behavior.

#### Signals and Weights

| Signal | Weight | Description | Data Source |
|---|---|---|---|---|
| **Content overlap** | 0.30 | User engages with books/articles in categories also produced by creator | `books.reading_history`, `content_creation.creations` |
| **Social proof** | 0.20 | Creator has high follower count and engagement rate | `users.follows`, `content_analytics.daily_metrics` |
| **Recency** | 0.15 | Creator published recently | `content_creation.creations.published_at` |
| **Quality** | 0.15 | Creator's average content quality score | `content_analytics.creator_summaries` |
| **Language match** | 0.10 | Creator's primary language matches user's language | `users.profiles.language` |
| **Geographic proximity** | 0.10 | Creator is from same country/region | `users.profiles.country` |

**Personalization Logic:**
1. Compute a base score for each creator using the weighted signals above.
2. Apply diversity boosting: ensure no single category dominates >40% of recommendations.
3. Apply freshness boost: creators with a new publication in the last 7 days get +10% score.
4. Apply penalty: creators the user has already seen but not followed get -20% score (to avoid repetitive recommendations).
5. Rank and return top 20.

**Update Frequency:**
- Recommendations are refreshed daily for active users and weekly for inactive users.
- Cached in Redis per user with TTL matching the refresh frequency.

[ASSUMPTION - CONFIRM WITH PRODUCT]: New creators (first 30 days) receive a "newcomer boost" of +15% to help discovery.


### Community Feed Real-time Update Strategy (M-020)

| Feed Type | Update Strategy | Refresh Frequency | Event Trigger |
|---|---|---|---|---|
| **Following** | Near-real-time | On every new followee content | `content.published` from followed accounts |
| **Trending** | Batched | Every 15 minutes | Cron job + `content.engagement_spike` event |
| **Recommended** | Batched + cache | Every 1 hour | Cron job + user preference changes |
| **Newest** | Near-real-time | On every new content | `content.published` from any account |

**Following Feed Implementation:**
- WebSocket connection: client subscribes to `feed.following` channel.
- Server pushes new content cards within 2 seconds of `content.published` event.
- If WebSocket is disconnected, client falls back to polling every 30 seconds.

**Trending Feed Implementation:**
- Computed by a background worker every 15 minutes.
- Uses `content_analytics.daily_metrics` to score trending content.
- Score = `(views_in_last_15m * 0.4) + (likes_in_last_15m * 0.3) + (shares_in_last_15m * 0.3)`.
- Top 100 items are cached in Redis with 15-minute TTL.

**Recommended Feed Implementation:**
- Personalized by a collaborative filtering algorithm (see M-021).
- Recomputed hourly for active users, daily for inactive users.
- Cached in Redis per user with 1-hour TTL.

**Newest Feed Implementation:**
- Simple chronological sort of `content_creation.creations` by `published_at`.
- Paginated with cursor-based pagination.
- No caching; queries are fast due to `idx_creations_published_at` index.


### Timeline Export/Import Format (M-019)

**Format:** JSON (UTF-8, no BOM).

**Export Workflow:**
1. `GET /api/v1/content/{id}/timeline/export` → returns `timeline.json`.
2. Export includes: full timing data, effects, metadata, version number.
3. Export is generated on-demand and cached for 1 hour.

**Import Workflow:**
1. `POST /api/v1/content/{id}/timeline/import` with `timeline.json` file.
2. System validates JSON schema against the current version.
3. Validation checks: effect types allowed, timing constraints, asset availability.
4. On success, a new draft version is created. Creator must publish explicitly.
5. On failure, a detailed error report is returned with line numbers and reasons.

**JSON Schema:**
```json
{
  "version": 1,
  "content_type": "voice_reading|text_edit",
  "content_id": "uuid",
  "exported_at": "2026-07-06T00:00:00Z",
  "segments": [
    {
      "segment_id": "string",
      "start_ms": 0,
      "end_ms": 5200,
      "text_start_char": 0,
      "text_end_char": 145,
      "effects": [
        {
          "effect_type": "highlight",
          "start_ms": 0,
          "duration_ms": 5200,
          "target": "paragraph",
          "config": {"color": "#FF5733"}
        }
      ]
    }
  ]
}
```

**Version Compatibility:**
- Import accepts the current version and the previous version (backward compatible).
- Older versions are rejected with a clear error message.


### Offline Sync Conflict Resolution (M-014)

**Conflict Detection:**
When a device comes back online, it sends its local changes with a `client_timestamp` and `server_version`. The server compares:
- `server_version`: The last version the client acknowledged.
- `current_server_version`: The current version on the server.
- If `server_version != current_server_version`, a conflict is detected.

**Resolution Algorithm:**

| Scenario | Resolution | User Notification |
|---|---|---|
| Client edited, server unchanged | Client wins (fast-forward) | None |
| Server edited, client unchanged | Server wins (fast-forward) | None |
| Both edited, same field | **Last-Write-Wins** by `client_timestamp` vs `server_timestamp` | Toast: "Your change was applied" OR "Server version kept" |
| Both edited, different fields | **Merge** (both changes applied) | None |
| Client deleted, server updated | Server wins (content restored) | Toast: "Content was restored from server" |
| Server deleted, client updated | Client wins (content recreated) | Toast: "Content was recreated from your device" |

**Version Vector (for future):**
For V1, Last-Write-Wins is sufficient. A full version-vector-based CRDT approach is documented as a future evolution for multi-device simultaneous editing.

**User Notification:**
- Conflicts are summarized in a `sync.conflict_summary` push notification.
- The user can review conflicts via `GET /api/v1/sync/conflicts`.
- Each conflict shows: field name, client value, server value, resolution.
- User may override the automatic resolution within 7 days.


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


### Creator Achievement System (M-009)

**Decision:** Creator Achievements are a **separate subsystem** from Reader Achievements (`12-Achievements.md`). They use the same event infrastructure but different tables, criteria, and presentation.

**Rationale:** Reader achievements reward educational consumption (reading, listening, learning). Creator achievements reward educational production (publishing, quality, community building). Mixing them would create category confusion and unfair comparisons.

#### Schema (`creator_achievements.*`)

| Table | Purpose |
|---|---|
| `creator_achievements.achievements` | Achievement definitions for creators |
| `creator_achievements.account_achievements` | Unlocked creator achievements per account |
| `creator_achievements.progress` | Progress tracking toward unlock |

#### Criteria Types

| Criteria Type | Example | Trigger |
|---|---|---|
| `creation_count` | "First Voice Reading" | Published 1 voice reading |
| `follower_milestone` | "100 Followers" | Reached 100 followers |
| `engagement_threshold` | "Trending Creator" | Content exceeded 10,000 views in 7 days |
| `quality_streak` | "Consistent Quality" | 5 consecutive creations with quality_score > 0.8 |
| `revenue_milestone` | "First Earnings" | Earned first $1 in revenue |
| `community_contribution` | "Mentor" | Received 50 positive comments from learners |

**No Knowledge Score Impact:** Creator achievements do not affect Knowledge Score, consistent with the Non-Gamification Policy (H-002).

**Integration:** Creator achievements are displayed on the Publisher Dashboard and the public creator profile. They are not displayed on the reader profile.


### Waveform Generation Architecture (M-005)

**Source Data:** Raw audio PCM samples from the uploaded file (after decoding to mono, 16-bit, 44.1kHz).

**Generation Algorithm:**
1. **Downsample:** Reduce to 1000 samples per second (1 sample per ms).
2. **Amplitude Extraction:** For each sample window, compute peak amplitude.
3. **Normalization:** Scale amplitudes to 0.0–1.0 range based on the global peak.
4. **Smoothing:** Apply a 5-sample rolling average to reduce noise.
5. **Output:** Generate a JSON array of 1000 float values representing the waveform for the full duration.

**Update Frequency:** Waveform is generated once per upload, during the Processing stage. It is not regenerated unless the audio is re-uploaded.

**Storage Strategy:**
- Stored in Object Storage: `waveforms/{creation_id}.json`
- Cached in Redis: `waveform:{creation_id}` with TTL 7 days
- Frontend fetches the 1000-point JSON and renders it as a canvas or SVG waveform.

**Performance:** Generation of a 10-minute audio file takes ~200ms on a standard CPU. Files > 60 minutes are processed in background workers.


### Content Storage Lifecycle (M-004)

| Stage | Duration | Storage Location | Access Pattern | Cleanup Rule |
|---|---|---|---|---|
| **Temporary** | <= 24 hours | Object Storage: `tmp/{creation_id}/` | Write-only | Auto-delete after 24h OR on successful processing |
| **Processed** | Until published or 30 days | Object Storage: `processed/{creation_id}/` | Read/write | Auto-delete 30 days after creation if never published |
| **Published** | Permanent (until archived) | Object Storage: `published/{creation_id}/` + CDN | Read-heavy | None (permanent) |
| **Archived** | 30 days then deleted | Object Storage: `archived/{creation_id}/` (cold tier) | Rare read | Auto-delete 30 days after archive; creator can restore |
| **Deleted** | N/A | N/A | None | Soft delete in DB; hard delete in Object Storage after 30 days |

**Retention Rules:**
- Temporary files are deleted immediately upon successful processing.
- Processed files are retained for 30 days to allow retry after processing failure.
- Published files are retained indefinitely unless the creator archives them.
- Archived files are moved to cold storage (S3 Glacier or equivalent) and deleted after 30 days.
- Deleted content is hard-deleted from object storage after 30 days (grace period for accidental deletion).

**Archival Strategy:**
- Creator-initiated: `POST /api/v1/content/{id}/archive` → moves to `archived/`, status = `archived`.
- Policy-initiated: nightly cron identifies content inactive for 90 days → auto-archive.
- Restore: `POST /api/v1/content/{id}/restore` → moves back to `published/`, status = `published`.


### Publisher Profile vs User Profile (M-001)

**Canonical Rule:** `users.profiles` is the single source of truth for all user display information (name, avatar, bio, language). `creator_profiles` (or `publisher_profiles`) **only extends** `users.profiles` with creator-specific fields — it never duplicates base profile data.

| Table | Owned By | Fields |
|---|---|---|
| `users.profiles` | Users module | `display_name`, `avatar_url`, `bio`, `language`, `timezone` |
| `creator_profiles` | Content Creation module | `creator_bio`, `verified_since`, `total_creations`, `follower_count`, `revenue_total` |

**Data Flow:** `creator_profiles.account_id` → FK → `users.profiles.account_id`. On read, the API joins `users.profiles` + `creator_profiles` to return a unified view. On write, base profile fields are routed to `users.ProfileService`; creator fields are routed to `creator.CreatorProfileService`.

**No Duplicate Storage:** `creator_profiles` MUST NOT store `display_name`, `avatar_url`, or `bio`. If a user updates their profile, the change is reflected in all contexts immediately via `users.profiles`.


### Publishing Dashboard Data Sources (H-018)

| Dashboard Component | Metric | Data Source / API Endpoint | Update Frequency |
|---|---|---|---|
| **Overview** | Total Creations | `GET /api/v1/content/creations?creator_id={id}&status=all` | Real-time |
| **Overview** | Total Views | `GET /api/v1/ei/metrics?account_id={id}&metric_types=engagement_depth&period=all_time` | Daily |
| **Overview** | Total Followers | `GET /api/v1/users/{id}/followers/count` | Real-time (cached 5 min) |
| **Overview** | Total Revenue | `GET /api/v1/payments/revenue?creator_id={id}&period=all_time` | Hourly |
| **Content Analytics** | Views per Creation | `GET /api/v1/ei/metrics?content_id={id}&metric_types=play_count,completion_rate` | Daily |
| **Content Analytics** | Listening Time | `GET /api/v1/ei/metrics?content_id={id}&metric_types=engagement_depth` | Daily |
| **Content Analytics** | Quality Score | `GET /api/v1/content/quality?content_id={id}` (internal) | Per-upload |
| **Audience** | Follower Growth | `GET /api/v1/users/{id}/followers/analytics?period={daily|weekly|monthly}` | Daily |
| **Audience** | Demographics | `GET /api/v1/ei/insights?creator_id={id}&insight_type=audience_demographics` | Weekly |
| **Audience** | Top Followers | `GET /api/v1/users/{id}/followers?sort=engagement&limit=50` | Daily |
| **Revenue** | Earnings by Content | `GET /api/v1/payments/revenue?creator_id={id}&group_by=content` | Hourly |
| **Revenue** | Earnings by Period | `GET /api/v1/payments/revenue?creator_id={id}&group_by=period` | Hourly |
| **Revenue** | Ad Revenue Share | `GET /api/v1/payments/revenue?creator_id={id}&source=ads` | Daily |
| **Revenue** | Payout History | `GET /api/v1/payments/payouts?creator_id={id}` | Real-time | Reads from `payments.creator_payouts` (`NIBLAN-DBA-SPEC-001` §29.4) |
| **Growth** | Trending Score | `GET /api/v1/ei/metrics?creator_id={id}&metric_types=trending_score` | Hourly |
| **Growth** | Peer Rank | `GET /api/v1/leaderboards?scope=creator&creator_id={id}&period=monthly` | Weekly |

**Caching Strategy:**
- Overview numbers: Redis, 5-minute TTL.
- Daily metrics: Materialized view `mv_creator_daily_metrics`, refreshed at 00:00 UTC.
- Revenue: Read from `payments.transactions` directly (no caching — money must be exact).

[ASSUMPTION - CONFIRM WITH PRODUCT]: Revenue data is shown with 2-hour delay to allow for fraud checks and refund windows.


### Creator Analytics vs Educational Intelligence (H-017)

**Relationship:** Creator Analytics is a **consumer** of Educational Intelligence.

| Layer | Owner | Data Source | Scope |
|---|---|---|---|
| Educational Intelligence (EI) | `internal/modules/ei/` | `ei.*` schema, `knowledge_forest.*`, `books.*`, `articles.*` | Platform-wide analytics, aggregated across all users |
| Creator Analytics | `internal/modules/creator_analytics/` | Reads from EI API + `content_creation.*` | Per-creator analytics, revenue, follower growth |

**Data Flow:**
```
EI Pipeline (batch)
  -> ei.metrics (aggregated per account)
  -> EI Public API
    -> Creator Analytics Service
      -> Publisher Dashboard
```

**Non-Overlapping Scopes:**
- EI computes platform-wide metrics (e.g., average completion rate across all users).
- Creator Analytics computes creator-relative metrics (e.g., "your completion rate is 15% above average").
- EI owns the calculation logic and data model.
- Creator Analytics owns the presentation, filtering, and export logic for the Publisher Dashboard.

**API Contract:**
- `GET /api/v1/ei/metrics?account_id={id}&metric_types={types}&period={period}` — EI API
- `GET /api/v1/creator/analytics?creator_id={id}&dashboard={overview|content|revenue|audience}` — Creator Analytics API (consumes EI + adds creator-specific joins)

**No Direct Table Access:** Creator Analytics MUST NOT query `ei.*` tables directly. It consumes EI through the public API to preserve module boundaries.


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


### Voice Reading Synchronization Contract (H-015)

#### Timing Data Structure

```json
{
  "version": 1,
  "audio_duration_ms": 184320,
  "segments": [
    {
      "segment_id": "seg-001",
      "start_ms": 0,
      "end_ms": 5200,
      "text_start_char": 0,
      "text_end_char": 145,
      "paragraph_id": "p-1",
      "word_timings": [
        {"word": "The", "start_ms": 0, "end_ms": 200},
        {"word": "quick", "start_ms": 250, "end_ms": 600}
      ]
    }
  ]
}
```

#### Alignment Algorithm

1. **Forced Alignment (backend):** Use `aeneas` or `gentle` forced-alignment on the uploaded audio + book text to generate initial `word_timings`.
2. **Manual Adjustment (frontend):** Creator can adjust segment boundaries in the Timeline Editor. Adjustments are stored as `manual_offset_ms` per segment.
3. **Final Composition:** `final_start_ms = auto_start_ms + manual_offset_ms`.

#### Sync Event Types

| Event | Direction | Payload | Timing |
|---|---|---|---|
| `sync.word_highlight` | Server → Client | `{word_index, char_start, char_end, color}` | Real-time (WebSocket) |
| `sync.seek` | Client → Server | `{position_ms}` | On user scrub |
| `sync.playback_state` | Client → Server | `{state: 'play'|'pause'|'seek'}` | Real-time |
| `sync.segment_boundary` | Server → Client | `{segment_id, next_segment_id}` | At segment end |

#### Playback Control Interface

```go
type SyncController interface {
  LoadSyncData(syncData SyncData) error
  Play() error
  Pause() error
  Seek(positionMs int64) error
  GetCurrentWord() (WordTiming, error)
  OnWordHighlight(callback func(WordTiming))
  OnSegmentBoundary(callback func(SegmentBoundary))
  SetPlaybackSpeed(speed float64) error
}
```

**Latency Requirements:** Word highlight must be delivered within 50ms of the audio playback position. Sync data is cached in Redis per `(voice_reading_id, version)` with TTL 24 hours.


### Advertisement Integration Contract (H-011)

#### Religious Content Detection and Ad Pause/Resume

**Detection Mechanism:**
1. **Category Detection:** Content with `category_id` in the Religion taxonomy (`taxonomy.religion` or `category_path LIKE 'Religion%'`) is flagged as religious content.
2. **Content Analysis:** For uncategorized content, a lightweight NLP classifier (not AI) scans the title and description for religious keywords. Confidence threshold: 0.85.
3. **Manual Review:** Creators may self-label content as religious. Mislabeled content is corrected by moderators; repeat offenses trigger `publisher.application_suspended`.

**Ad Pause/Resume Contract:**

```
WHEN content_religious_flag IS TRUE:
  BEFORE ad_start: PAUSE audio playback
  AFTER ad_complete: RESUME audio playback at prior position
  ON ad_skip (if skippable): RESUME audio playback
  ON ad_close: RESUME audio playback
  USER_MUST: explicitly acknowledge the religious content warning before playback begins
```

**Tracking:**
- `ad_impressions.ad_type` = `'religious_pause'` for religious content ads.
- `ad_impressions.completed` = true only when the ad plays to completion or is explicitly skipped after the skip threshold.
- `ad_impressions.resumed_at` = timestamp when audio playback resumed.

**Player Interface:**
```go
type AdController interface {
  PauseAudio() error
  ResumeAudio(positionMs int64) error
  IsReligiousContent(contentID uuid.UUID) (bool, error)
  OnAdComplete(callback func())
  OnAdSkip(callback func())
}
```

[ASSUMPTION - CONFIRM WITH PRODUCT]: Skip threshold for religious content ads is 5 seconds (same as standard skippable ads).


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


### 5.1 `internal/modules/content_creation/` (New Module)

**Purpose:** Content Creation Core — orchestrates creation lifecycle, type registration, and cross-type coordination.

```text
internal/modules/content_creation/
├── domain/
│   ├── creation.go                      # Creation aggregate root
│   ├── creation_type.go                 # Creation type value object
│   ├── creation_status.go               # Status enum
│   ├── content_reference.go             # Reference to book/article
│   ├── creation_metadata.go             # Metadata value object
│   ├── creation_analytics.go            # Analytics value object
│   ├── creation_revenue.go              # Revenue value object
│   ├── creation_engagement.go           # Engagement value object
│   ├── creation_moderation.go           # Moderation state value object
│   ├── creation_lifecycle.go            # Lifecycle value object
│   ├── creation_visibility.go           # Visibility value object
│   ├── errors.go                        # Content creation errors
│   └── events.go                        # creation.* events
├── application/
│   ├── service.go                       # ContentCreationService interface
│   ├── service_impl.go                  # ContentCreationService implementation
│   ├── registry_service.go              # Content type registry
│   ├── lifecycle_service.go             # Lifecycle management
│   ├── routing_service.go               # Creation routing
│   ├── moderation_service.go            # Moderation coordination
│   ├── analytics_service.go             # Analytics coordination
│   ├── revenue_service.go               # Revenue coordination
│   ├── discovery_service.go             # Discovery coordination
│   ├── commands.go                      # Command DTOs
│   ├── queries.go                       # Query DTOs
│   └── repositories.go                  # Repository interfaces
├── infrastructure/
│   ├── repository/
│   │   ├── creation_repo.go
│   │   ├── creation_type_repo.go
│   │   ├── creation_metadata_repo.go
│   │   └── creation_lifecycle_repo.go
│   ├── cache/
│   │   ├── creation_cache.go
│   │   └── registry_cache.go
│   └── registry/
│       ├── type_registry.go
│       ├── type_loader.go
│       └── type_validator.go
├── interfaces/
│   ├── handler/
│   │   ├── creation_handler.go
│   │   ├── registry_handler.go
│   │   └── lifecycle_handler.go
│   ├── dto/
│   │   ├── creation_request.go
│   │   ├── creation_response.go
│   │   ├── registry_request.go
│   │   └── lifecycle_request.go
│   ├── validators/
│   │   ├── creation_validator.go
│   │   └── type_validator.go
│   └── routes.go
├── consumers/
│   ├── book_consumer.go                 # Consumes book events
│   ├── article_consumer.go              # Consumes article events
│   ├── moderation_consumer.go           # Consumes moderation events
│   └── revenue_consumer.go              # Consumes revenue events
└── workers/
    ├── lifecycle_worker.go              # Lifecycle state transitions
    ├── analytics_worker.go              # Analytics processing
    ├── discovery_worker.go              # Discovery updates
    └── cleanup_worker.go                # Stale creation cleanup
```

### 5.2 `internal/modules/voice_reading/` (New Module)

**Purpose:** Voice Reading Subsystem — manages recording, processing, synchronization, and playback of voice readings.

```text
internal/modules/voice_reading/
├── domain/
│   ├── voice_reading.go                 # VoiceReading aggregate root
│   ├── recording.go                     # Recording entity
│   ├── recording_session.go             # Recording session entity
│   ├── draft.go                         # Draft entity
│   ├── playback_state.go                # Playback state value object
│   ├── audio_metadata.go                # Audio metadata value object
│   ├── audio_quality.go                 # Audio quality value object
│   ├── waveform.go                      # Waveform value object
│   ├── synchronization.go               # Sync data value object
│   ├── timing.go                        # Timing value object
│   ├── reading_position.go              # Reading position value object
│   ├── moderation_state.go              # Moderation state value object
│   ├── publication_state.go             # Publication state value object
│   ├── revenue_state.go                 # Revenue state value object
│   ├── analytics_state.go               # Analytics state value object
│   ├── version.go                       # Version entity
│   ├── errors.go                        # Voice reading errors
│   └── events.go                        # voice.* events
├── application/
│   ├── service.go                       # VoiceReadingService interface
│   ├── service_impl.go                  # VoiceReadingService implementation
│   ├── recording_service.go             # Recording management
│   ├── draft_service.go                 # Draft management
│   ├── playback_service.go              # Playback management
│   ├── synchronization_service.go       # Sync management
│   ├── waveform_service.go              # Waveform generation
│   ├── quality_service.go               # Audio quality analysis
│   ├── moderation_service.go            # Moderation integration
│   ├── analytics_service.go             # Analytics integration
│   ├── revenue_service.go               # Revenue integration
│   ├── discovery_service.go             # Discovery integration
│   ├── version_service.go               # Version management
│   ├── publishing_service.go            # Publishing management
│   ├── compression_service.go           # Audio compression
│   ├── normalization_service.go         # Audio normalization
│   ├── validation_service.go            # Audio validation
│   ├── metadata_service.go              # Metadata extraction
│   ├── upload_service.go                # Upload processing
│   ├── streaming_service.go             # Streaming management
│   ├── reporting_service.go             # Reporting
│   ├── commands.go                      # Command DTOs
│   ├── queries.go                       # Query DTOs
│   └── repositories.go                  # Repository interfaces
├── infrastructure/
│   ├── repository/
│   │   ├── voice_reading_repo.go
│   │   ├── recording_repo.go
│   │   ├── draft_repo.go
│   │   ├── playback_repo.go
│   │   ├── sync_repo.go
│   │   ├── waveform_repo.go
│   │   ├── quality_repo.go
│   │   └── version_repo.go
│   ├── cache/
│   │   ├── voice_reading_cache.go
│   │   ├── playback_cache.go
│   │   └── waveform_cache.go
│   ├── processor/
│   │   ├── audio_processor.go           # Audio processing
│   │   ├── compression_processor.go     # Compression
│   │   ├── normalization_processor.go   # Normalization
│   │   ├── quality_analyzer.go          # Quality analysis
│   │   ├── waveform_generator.go        # Waveform generation
│   │   └── metadata_extractor.go        # Metadata extraction
│   ├── upload/
│   │   ├── upload_handler.go            # Upload handling
│   │   ├── chunk_handler.go             # Chunked upload
│   │   └── resume_handler.go            # Resume upload
│   ├── streaming/
│   │   ├── stream_manager.go            # Streaming management
│   │   └── stream_player.go             # Streaming player
│   └── storage/
│       ├── audio_storage.go             # Audio storage
│       └── waveform_storage.go          # Waveform storage
├── interfaces/
│   ├── handler/
│   │   ├── voice_reading_handler.go
│   │   ├── recording_handler.go
│   │   ├── draft_handler.go
│   │   ├── playback_handler.go
│   │   ├── sync_handler.go
│   │   ├── waveform_handler.go
│   │   ├── quality_handler.go
│   │   ├── streaming_handler.go
│   │   ├── upload_handler.go
│   │   └── publishing_handler.go
│   ├── dto/
│   │   ├── voice_reading_request.go
│   │   ├── voice_reading_response.go
│   │   ├── recording_request.go
│   │   ├── recording_response.go
│   │   ├── draft_request.go
│   │   ├── draft_response.go
│   │   ├── playback_request.go
│   │   ├── playback_response.go
│   │   ├── sync_request.go
│   │   ├── sync_response.go
│   │   ├── waveform_response.go
│   │   ├── quality_response.go
│   │   ├── streaming_request.go
│   │   ├── upload_request.go
│   │   ├── upload_response.go
│   │   └── publishing_request.go
│   ├── validators/
│   │   ├── recording_validator.go
│   │   ├── sync_validator.go
│   │   └── quality_validator.go
│   └── routes.go
├── consumers/
│   ├── book_consumer.go                 # Consumes book events
│   ├── article_consumer.go              # Consumes article events
│   ├── moderation_consumer.go           # Consumes moderation events
│   ├── notification_consumer.go         # Consumes notification events
│   └── revenue_consumer.go              # Consumes revenue events
└── workers/
    ├── audio_processing_worker.go       # Audio processing
    ├── waveform_generation_worker.go    # Waveform generation
    ├── sync_generation_worker.go        # Sync generation
    ├── quality_analysis_worker.go       # Quality analysis
    ├── moderation_worker.go             # Moderation processing
    ├── publishing_worker.go             # Publishing processing
    ├── analytics_worker.go              # Analytics processing
    ├── revenue_worker.go                # Revenue processing
    ├── cleanup_worker.go                # Stale cleanup
    ├── compression_worker.go            # Compression
    ├── normalization_worker.go          # Normalization
    ├── thumbnail_worker.go              # Thumbnail generation
    └── versioning_worker.go             # Version management
```

### 5.3 `internal/modules/text_edit/` (New Module)

**Purpose:** Text Edit Subsystem — manages timeline editing, effects, and playback of cinematic text experiences.

```text
internal/modules/text_edit/
├── domain/
│   ├── text_edit.go                     # TextEdit aggregate root
│   ├── edit_project.go                  # Edit project entity
│   ├── timeline.go                      # Timeline entity
│   ├── scene.go                         # Scene entity
│   ├── effect.go                        # Effect entity
│   ├── animation.go                     # Animation entity
│   ├── transition.go                    # Transition entity
│   ├── overlay.go                       # Overlay entity
│   ├── audio_layer.go                   # Audio layer entity
│   ├── visual_layer.go                  # Visual layer entity
│   ├── emoji_layer.go                   # Emoji layer entity
│   ├── typography_layer.go              # Typography layer entity
│   ├── mood_layer.go                    # Mood layer entity
│   ├── interactive_layer.go             # Interactive layer entity
│   ├── reaction_layer.go                # Reaction layer entity
│   ├── background_layer.go              # Background layer entity
│   ├── draft.go                         # Draft entity
│   ├── version.go                       # Version entity
│   ├── preview.go                       # Preview entity
│   ├── moderation_state.go              # Moderation state
│   ├── publication_state.go             # Publication state
│   ├── analytics_state.go               # Analytics state
│   ├── errors.go                        # Text edit errors
│   └── events.go                        # edit.* events
├── application/
│   ├── service.go                       # TextEditService interface
│   ├── service_impl.go                  # TextEditService implementation
│   ├── project_service.go               # Project management
│   ├── timeline_service.go              # Timeline management
│   ├── scene_service.go                 # Scene management
│   ├── effect_service.go                # Effect management
│   ├── animation_service.go             # Animation management
│   ├── transition_service.go            # Transition management
│   ├── overlay_service.go               # Overlay management
│   ├── layer_service.go                 # Layer management
│   ├── draft_service.go                 # Draft management
│   ├── preview_service.go               # Preview generation
│   ├── validation_service.go            # Auto-validation
│   ├── publishing_service.go            # Publishing management
│   ├── version_service.go               # Version management
│   ├── moderation_service.go            # Moderation integration
│   ├── analytics_service.go             # Analytics integration
│   ├── ranking_service.go               # Ranking integration
│   ├── discovery_service.go             # Discovery integration
│   ├── synchronization_service.go       # Sync management
│   ├── renderer_service.go              # Rendering management
│   ├── commands.go                      # Command DTOs
│   ├── queries.go                       # Query DTOs
│   └── repositories.go                  # Repository interfaces
├── infrastructure/
│   ├── repository/
│   │   ├── text_edit_repo.go
│   │   ├── project_repo.go
│   │   ├── timeline_repo.go
│   │   ├── scene_repo.go
│   │   ├── effect_repo.go
│   │   ├── animation_repo.go
│   │   ├── transition_repo.go
│   │   ├── overlay_repo.go
│   │   ├── layer_repo.go
│   │   ├── draft_repo.go
│   │   ├── preview_repo.go
│   │   └── version_repo.go
│   ├── cache/
│   │   ├── text_edit_cache.go
│   │   ├── timeline_cache.go
│   │   └── preview_cache.go
│   ├── renderer/
│   │   ├── timeline_renderer.go         # Timeline rendering
│   │   ├── scene_renderer.go            # Scene rendering
│   │   ├── effect_renderer.go           # Effect rendering
│   │   ├── animation_renderer.go        # Animation rendering
│   │   ├── transition_renderer.go       # Transition rendering
│   │   ├── overlay_renderer.go          # Overlay rendering
│   │   ├── layer_renderer.go            # Layer rendering
│   │   └── preview_generator.go         # Preview generation
│   ├── validator/
│   │   ├── timeline_validator.go        # Timeline validation
│   │   ├── effect_validator.go          # Effect validation
│   │   └── asset_validator.go           # Asset validation
│   └── storage/
│       ├── project_storage.go           # Project storage
│       └── asset_storage.go             # Asset storage
├── interfaces/
│   ├── handler/
│   │   ├── text_edit_handler.go
│   │   ├── project_handler.go
│   │   ├── timeline_handler.go
│   │   ├── scene_handler.go
│   │   ├── effect_handler.go
│   │   ├── animation_handler.go
│   │   ├── transition_handler.go
│   │   ├── overlay_handler.go
│   │   ├── layer_handler.go
│   │   ├── draft_handler.go
│   │   ├── preview_handler.go
│   │   ├── publishing_handler.go
│   │   └── version_handler.go
│   ├── dto/
│   │   ├── text_edit_request.go
│   │   ├── text_edit_response.go
│   │   ├── project_request.go
│   │   ├── project_response.go
│   │   ├── timeline_request.go
│   │   ├── timeline_response.go
│   │   ├── scene_request.go
│   │   ├── scene_response.go
│   │   ├── effect_request.go
│   │   ├── effect_response.go
│   │   ├── animation_request.go
│   │   ├── animation_response.go
│   │   ├── transition_request.go
│   │   ├── transition_response.go
│   │   ├── overlay_request.go
│   │   ├── overlay_response.go
│   │   ├── layer_request.go
│   │   ├── layer_response.go
│   │   ├── draft_request.go
│   │   ├── draft_response.go
│   │   ├── preview_request.go
│   │   ├── preview_response.go
│   │   ├── publishing_request.go
│   │   └── version_request.go
│   ├── validators/
│   │   ├── timeline_validator.go
│   │   ├── effect_validator.go
│   │   └── layer_validator.go
│   └── routes.go
├── consumers/
│   ├── book_consumer.go                 # Consumes book events
│   ├── moderation_consumer.go           # Consumes moderation events
│   └── analytics_consumer.go            # Consumes analytics events
└── workers/
    ├── preview_generation_worker.go     # Preview generation
    ├── validation_worker.go             # Auto-validation
    ├── rendering_worker.go              # Rendering
    ├── publishing_worker.go             # Publishing processing
    ├── analytics_worker.go              # Analytics processing
    ├── moderation_worker.go             # Moderation processing
    ├── ranking_worker.go                # Ranking updates
    ├── versioning_worker.go             # Version management
    └── cleanup_worker.go                # Stale cleanup
```

### 5.4 Timeline Engine — `internal/shared/timeline/` (Shared Kernel, No New Module)

**Architecture Resolution (ISS-08):** There is **no** `internal/modules/timeline_engine/` module. A separate timeline engine module would duplicate the platform-wide Timeline Engine housed in the **shared kernel** at `internal/shared/timeline/` (see Section 6.1).

**Canonical implementation:** The Timeline Engine lives at `internal/shared/timeline/` — it is a shared kernel component, not a bounded-context module. All content creation modules that need timeline capabilities (Text Edit, Voice Reading synchronization) consume it from the shared kernel path.

The shared kernel `internal/shared/timeline/` provides all timeline capabilities documented in Section 5.4's original purpose:
- Timeline model (`timeline.go`) — timeline aggregate root
- Playback state management (`playback.go`, `player.go` in `internal/shared/playback/`)
- Synchronization engine (`sync.go`) — sentence, paragraph, page, word sync
- Timeline events (`events.go`) — `timeline.*` domain events
- Validation (`validation.go`), serialization (`serialization.go`), rendering (`rendering.go`)
- Caching (`caching.go`), export (`export.go`), import (`import.go`)

**Effect/clip/keyframe engine** lives in `internal/shared/effects/` (Section 6.1), consumed by the Timeline Engine for cinematic text edit effects.

The Text Edit module (`internal/modules/text_edit/`, Section 5.3) and Voice Reading module (`internal/modules/voice_reading/`, Section 5.2) consume `shared/timeline/TimelineService` directly rather than going through a separate intermediate module.



### 5.5 `internal/modules/synchronization_engine/` (New Module)

**Purpose:** Standalone Synchronization System — supports sentence, paragraph, page, word, manual, automatic, reading progress, resume position, cross-device, playback, offline, and future AI synchronization.

```text
internal/modules/synchronization_engine/
├── domain/
│   ├── sync_data.go                     # SyncData aggregate root
│   ├── sync_session.go                  # Sync session entity
│   ├── sync_point.go                    # Sync point entity
│   ├── sync_position.go                 # Sync position value object
│   ├── sentence_sync.go                 # Sentence sync value object
│   ├── paragraph_sync.go                # Paragraph sync value object
│   ├── page_sync.go                     # Page sync value object
│   ├── word_sync.go                     # Word sync value object
│   ├── timing_sync.go                   # Timing sync value object
│   ├── progress_sync.go                 # Progress sync value object
│   ├── resume_sync.go                   # Resume sync value object
│   ├── device_sync.go                   # Device sync value object
│   ├── offline_sync.go                  # Offline sync value object
│   ├── sync_conflict.go                 # Sync conflict value object
│   ├── errors.go                        # Sync errors
│   └── events.go                        # sync.* events
├── application/
│   ├── service.go                       # SyncService interface
│   ├── service_impl.go                  # SyncService implementation
│   ├── session_service.go               # Session management
│   ├── position_service.go              # Position management
│   ├── sentence_service.go              # Sentence sync
│   ├── paragraph_service.go             # Paragraph sync
│   ├── page_service.go                  # Page sync
│   ├── word_service.go                  # Word sync
│   ├── timing_service.go                # Timing sync
│   ├── progress_service.go              # Progress sync
│   ├── resume_service.go                # Resume sync
│   ├── device_service.go                # Device sync
│   ├── offline_service.go               # Offline sync
│   ├── conflict_service.go              # Conflict resolution
│   ├── alignment_service.go             # Alignment
│   ├── manual_service.go                # Manual sync
│   ├── automatic_service.go             # Automatic sync
│   ├── commands.go                      # Command DTOs
│   ├── queries.go                       # Query DTOs
│   └── repositories.go                  # Repository interfaces
├── infrastructure/
│   ├── repository/
│   │   ├── sync_repo.go
│   │   ├── session_repo.go
│   │   ├── position_repo.go
│   │   ├── progress_repo.go
│   │   └── conflict_repo.go
│   ├── cache/
│   │   ├── sync_cache.go
│   │   ├── position_cache.go
│   │   └── session_cache.go
│   ├── aligner/
│   │   ├── sentence_aligner.go          # Sentence alignment
│   │   ├── paragraph_aligner.go         # Paragraph alignment
│   │   ├── page_aligner.go              # Page alignment
│   │   └── word_aligner.go              # Word alignment
│   ├── resolver/
│   │   ├── conflict_resolver.go         # Conflict resolution
│   │   └── merge_resolver.go            # Merge resolution
│   └── storage/
│       ├── sync_storage.go              # Sync storage
│       └── session_storage.go           # Session storage
├── interfaces/
│   ├── handler/
│   │   ├── sync_handler.go
│   │   ├── session_handler.go
│   │   ├── position_handler.go
│   │   ├── progress_handler.go
│   │   ├── resume_handler.go
│   │   ├── device_handler.go
│   │   ├── offline_handler.go
│   │   └── conflict_handler.go
│   ├── dto/
│   │   ├── sync_request.go
│   │   ├── sync_response.go
│   │   ├── session_request.go
│   │   ├── session_response.go
│   │   ├── position_request.go
│   │   ├── position_response.go
│   │   ├── progress_request.go
│   │   ├── progress_response.go
│   │   ├── resume_request.go
│   │   ├── resume_response.go
│   │   ├── device_request.go
│   │   ├── device_response.go
│   │   ├── offline_request.go
│   │   └── conflict_request.go
│   ├── validators/
│   │   ├── sync_validator.go
│   │   └── position_validator.go
│   └── routes.go
├── consumers/
│   ├── voice_reading_consumer.go        # Consumes voice reading events
│   ├── text_edit_consumer.go            # Consumes text edit events
│   ├── reading_progress_consumer.go     # Consumes reading progress events
│   └── playback_consumer.go             # Consumes playback events
└── workers/
    ├── sync_worker.go                   # Synchronization processing
    ├── alignment_worker.go              # Alignment processing
    ├── conflict_worker.go               # Conflict resolution
    ├── progress_worker.go               # Progress processing
    ├── offline_worker.go                # Offline processing
    ├── cleanup_worker.go                # Stale sync cleanup
    └── cache_worker.go                  # Cache management
```

### 5.6 `internal/modules/creator_dashboard/` (New Module)

**Purpose:** Publishing Dashboard — provides creators with analytics, drafts, management tools, revenue, followers, growth, achievements, milestones, statistics, notifications, and creator insights.

```text
internal/modules/creator_dashboard/
├── domain/
│   ├── dashboard.go                     # Dashboard aggregate root
│   ├── publisher_profile.go               # Creator profile entity
│   ├── publisher_statistics.go            # Creator statistics entity
│   ├── publisher_analytics.go             # Creator analytics entity
│   ├── publisher_revenue.go               # Creator revenue entity
│   ├── publisher_growth.go                # Creator growth entity
│   ├── publisher_achievements.go          # Creator achievements entity
│   ├── publisher_milestones.go            # Creator milestones entity
│   ├── publisher_insights.go              # Creator insights entity
│   ├── publisher_goals.go                 # Creator goals entity
│   ├── errors.go                        # Dashboard errors
│   └── events.go                        # dashboard.* events
├── application/
│   ├── service.go                       # DashboardService interface
│   ├── service_impl.go                  # DashboardService implementation
│   ├── analytics_service.go             # Analytics aggregation
│   ├── revenue_service.go               # Revenue aggregation
│   ├── statistics_service.go            # Statistics aggregation
│   ├── growth_service.go                # Growth tracking
│   ├── achievement_service.go           # Achievement tracking
│   ├── milestone_service.go             # Milestone tracking
│   ├── insight_service.go               # Insight generation
│   ├── goal_service.go                  # Goal management
│   ├── notification_service.go          # Notification management
│   ├── draft_service.go                 # Draft management
│   ├── publishing_service.go            # Publishing management
│   ├── commands.go                      # Command DTOs
│   ├── queries.go                       # Query DTOs
│   └── repositories.go                  # Repository interfaces
├── infrastructure/
│   ├── repository/
│   │   ├── dashboard_repo.go
│   │   ├── creator_statistics_repo.go
│   │   ├── creator_analytics_repo.go
│   │   ├── creator_revenue_repo.go
│   │   ├── creator_growth_repo.go
│   │   ├── creator_achievements_repo.go
│   │   └── creator_milestones_repo.go
│   ├── cache/
│   │   ├── dashboard_cache.go
│   │   └── statistics_cache.go
│   └── aggregator/
│   │   ├── analytics_aggregator.go      # Analytics aggregation
│   │   ├── revenue_aggregator.go        # Revenue aggregation
│   │   └── statistics_aggregator.go     # Statistics aggregation
├── interfaces/
│   ├── handler/
│   │   ├── dashboard_handler.go
│   │   ├── analytics_handler.go
│   │   ├── revenue_handler.go
│   │   ├── statistics_handler.go
│   │   ├── growth_handler.go
│   │   ├── achievements_handler.go
│   │   ├── milestones_handler.go
│   │   ├── insights_handler.go
│   │   └── goals_handler.go
│   ├── dto/
│   │   ├── dashboard_request.go
│   │   ├── dashboard_response.go
│   │   ├── analytics_request.go
│   │   ├── analytics_response.go
│   │   ├── revenue_request.go
│   │   ├── revenue_response.go
│   │   ├── statistics_response.go
│   │   ├── growth_response.go
│   │   ├── achievements_response.go
│   │   ├── milestones_response.go
│   │   ├── insights_response.go
│   │   └── goals_request.go
│   ├── validators/
│   │   └── dashboard_validator.go
│   └── routes.go
├── consumers/
│   ├── voice_reading_consumer.go        # Consumes voice reading events
│   ├── text_edit_consumer.go            # Consumes text edit events
│   ├── analytics_consumer.go            # Consumes analytics events
│   ├── revenue_consumer.go              # Consumes revenue events
│   └── notification_consumer.go         # Consumes notification events
└── workers/
    ├── analytics_aggregation_worker.go  # Analytics aggregation
    ├── revenue_aggregation_worker.go    # Revenue aggregation
    ├── statistics_worker.go             # Statistics processing
    ├── growth_worker.go                 # Growth tracking
    ├── achievement_worker.go            # Achievement tracking
    ├── milestone_worker.go              # Milestone tracking
    ├── insight_worker.go                # Insight generation
    └── notification_worker.go           # Notification processing
```

### 5.7 `internal/modules/community_creations/` (New Module)

**Purpose:** Community Creations — discovery, ranking, engagement, and presentation of all creation types.

```text
internal/modules/community_creations/
├── domain/
│   ├── community_creation.go            # CommunityCreation aggregate root
│   ├── creation_card.go                 # Creation card entity
│   ├── creation_feed.go                 # Creation feed entity
│   ├── creation_tab.go                  # Creation tab value object
│   ├── creation_filter.go               # Creation filter value object
│   ├── creation_sort.go                 # Creation sort value object
│   ├── trending_score.go                # Trending score value object
│   ├── popularity_score.go              # Popularity score value object
│   ├── relevance_score.go               # Relevance score value object
│   ├── quality_score.go                 # Quality score value object
│   ├── freshness_score.go               # Freshness score value object
│   ├── engagement_score.go              # Engagement score value object
│   ├── errors.go                        # Community errors
│   └── events.go                        # community.* events
├── application/
│   ├── service.go                       # CommunityService interface
│   ├── service_impl.go                  # CommunityService implementation
│   ├── feed_service.go                  # Feed generation
│   ├── tab_service.go                   # Tab management
│   ├── filter_service.go                # Filtering
│   ├── sort_service.go                  # Sorting
│   ├── ranking_service.go               # Ranking
│   ├── trending_service.go              # Trending calculation
│   ├── popularity_service.go            # Popularity calculation
│   ├── relevance_service.go             # Relevance calculation
│   ├── quality_service.go               # Quality scoring
│   ├── freshness_service.go             # Freshness scoring
│   ├── engagement_service.go            # Engagement scoring
│   ├── discovery_service.go             # Discovery
│   ├── recommendation_service.go        # Recommendations
│   ├── commands.go                      # Command DTOs
│   ├── queries.go                       # Query DTOs
│   └── repositories.go                  # Repository interfaces
├── infrastructure/
│   ├── repository/
│   │   ├── community_creation_repo.go
│   │   ├── feed_repo.go
│   │   └── card_repo.go
│   ├── cache/
│   │   ├── feed_cache.go
│   │   ├── ranking_cache.go
│   │   └── discovery_cache.go
│   ├── ranking/
│   │   ├── trending_ranker.go           # Trending ranking
│   │   ├── popularity_ranker.go         # Popularity ranking
│   │   ├── relevance_ranker.go          # Relevance ranking
│   │   ├── quality_ranker.go            # Quality ranking
│   │   └── freshness_ranker.go          # Freshness ranking
│   └── scorer/
│       ├── trending_scorer.go           # Trending scoring
│       ├── popularity_scorer.go         # Popularity scoring
│       ├── relevance_scorer.go          # Relevance scoring
│       ├── quality_scorer.go            # Quality scoring
│       └── freshness_scorer.go          # Freshness scoring
├── interfaces/
│   ├── handler/
│   │   ├── community_handler.go
│   │   ├── feed_handler.go
│   │   ├── tab_handler.go
│   │   ├── filter_handler.go
│   │   ├── sort_handler.go
│   │   ├── ranking_handler.go
│   │   ├── trending_handler.go
│   │   ├── discovery_handler.go
│   │   └── recommendation_handler.go
│   ├── dto/
│   │   ├── community_request.go
│   │   ├── community_response.go
│   │   ├── feed_request.go
│   │   ├── feed_response.go
│   │   ├── tab_response.go
│   │   ├── filter_request.go
│   │   ├── sort_request.go
│   │   ├── ranking_request.go
│   │   ├── ranking_response.go
│   │   ├── trending_response.go
│   │   ├── discovery_response.go
│   │   └── recommendation_response.go
│   ├── validators/
│   │   ├── filter_validator.go
│   │   └── sort_validator.go
│   └── routes.go
├── consumers/
│   ├── voice_reading_consumer.go        # Consumes voice reading events
│   ├── text_edit_consumer.go            # Consumes text edit events
│   ├── content_creation_consumer.go     # Consumes content creation events
│   ├── engagement_consumer.go           # Consumes engagement events
│   └── analytics_consumer.go            # Consumes analytics events
└── workers/
    ├── feed_generation_worker.go        # Feed generation
    ├── ranking_worker.go                # Ranking updates
    ├── trending_worker.go               # Trending updates
    ├── popularity_worker.go             # Popularity updates
    ├── discovery_worker.go              # Discovery updates
    ├── recommendation_worker.go         # Recommendation updates
    └── cache_worker.go                  # Cache management
```

### 5.8 `internal/modules/advertisement/` (New Module)

**Purpose:** Advertisement System — ad playback, revenue tracking, creator revenue, ad policies, religious content policy, playback resume, impression tracking, skip rules, and future premium rules.

```text
internal/modules/advertisement/
├── domain/
│   ├── advertisement.go                 # Advertisement aggregate root
│   ├── ad_playback.go                   # Ad playback entity
│   ├── ad_impression.go                 # Ad impression entity
│   ├── ad_revenue.go                    # Ad revenue entity
│   ├── ad_policy.go                     # Ad policy entity
│   ├── religious_policy.go              # Religious policy entity
│   ├── ad_skip_rule.go                  # Skip rule value object
│   ├── ad_resume.go                     # Resume state value object
│   ├── ad_priority.go                   # Ad priority value object
│   ├── ad_duration.go                   # Ad duration value object
│   ├── errors.go                        # Ad errors
│   └── events.go                        # ad.* events
├── application/
│   ├── service.go                       # AdvertisementService interface
│   ├── service_impl.go                  # AdvertisementService implementation
│   ├── playback_service.go              # Playback management
│   ├── revenue_service.go               # Revenue tracking
│   ├── policy_service.go                # Policy enforcement
│   ├── religious_policy_service.go      # Religious policy enforcement
│   ├── resume_service.go                # Resume management
│   ├── impression_service.go            # Impression tracking
│   ├── skip_service.go                  # Skip rule management
│   ├── priority_service.go              # Priority management
│   ├── commands.go                      # Command DTOs
│   ├── queries.go                       # Query DTOs
│   └── repositories.go                  # Repository interfaces
├── infrastructure/
│   ├── repository/
│   │   ├── ad_repo.go
│   │   ├── impression_repo.go
│   │   ├── revenue_repo.go
│   │   └── policy_repo.go
│   ├── cache/
│   │   ├── ad_cache.go
│   │   └── policy_cache.go
│   ├── policy/
│   │   ├── religious_policy.go          # Religious policy
│   │   ├── skip_policy.go               # Skip policy
│   │   └── priority_policy.go           # Priority policy
│   └── tracker/
│       ├── impression_tracker.go        # Impression tracking
│       └── revenue_tracker.go           # Revenue tracking
├── interfaces/
│   ├── handler/
│   │   ├── advertisement_handler.go
│   │   ├── playback_handler.go
│   │   ├── revenue_handler.go
│   │   ├── policy_handler.go
│   │   ├── religious_policy_handler.go
│   │   └── impression_handler.go
│   ├── dto/
│   │   ├── ad_request.go
│   │   ├── ad_response.go
│   │   ├── playback_request.go
│   │   ├── playback_response.go
│   │   ├── revenue_request.go
│   │   ├── revenue_response.go
│   │   ├── policy_request.go
│   │   ├── policy_response.go
│   │   ├── religious_policy_request.go
│   │   └── impression_request.go
│   ├── validators/
│   │   └── ad_validator.go
│   └── routes.go
├── consumers/
│   ├── voice_reading_consumer.go        # Consumes voice reading events
│   ├── playback_consumer.go             # Consumes playback events
│   └── revenue_consumer.go              # Consumes revenue events
└── workers/
    ├── revenue_tracking_worker.go       # Revenue tracking
    ├── impression_worker.go             # Impression processing
    ├── policy_worker.go                 # Policy enforcement
    └── cleanup_worker.go                # Stale ad cleanup
```

### 5.9 `internal/modules/community_feed/` (New Module)

**Purpose:** Community Feed — following feed, recommended feed, trending feed, for you feed, and personalized discovery.

```text
internal/modules/community_feed/
├── domain/
│   ├── feed.go                          # Feed aggregate root
│   ├── feed_item.go                     # Feed item entity
│   ├── feed_entry.go                    # Feed entry entity
│   ├── feed_type.go                     # Feed type value object
│   ├── feed_filter.go                   # Feed filter value object
│   ├── feed_sort.go                     # Feed sort value object
│   ├── feed_personalization.go          # Personalization value object
│   ├── errors.go                        # Feed errors
│   └── events.go                        # feed.* events
├── application/
│   ├── service.go                       # FeedService interface
│   ├── service_impl.go                  # FeedService implementation
│   ├── generation_service.go            # Feed generation
│   ├── personalization_service.go       # Personalization
│   ├── filtering_service.go             # Filtering
│   ├── sorting_service.go               # Sorting
│   ├── trending_service.go              # Trending feed
│   ├── following_service.go             # Following feed
│   ├── recommendation_service.go        # Recommendation feed
│   ├── for_you_service.go               # For You feed
│   ├── commands.go                      # Command DTOs
│   ├── queries.go                       # Query DTOs
│   └── repositories.go                  # Repository interfaces
├── infrastructure/
│   ├── repository/
│   │   ├── feed_repo.go
│   │   └── feed_item_repo.go
│   ├── cache/
│   │   ├── feed_cache.go
│   │   └── personalization_cache.go
│   └── generator/
│       ├── feed_generator.go            # Feed generation
│       ├── personalizer.go              # Personalization
│       └── ranker.go                    # Ranking
├── interfaces/
│   ├── handler/
│   │   ├── feed_handler.go
│   │   ├── following_handler.go
│   │   ├── trending_handler.go
│   │   ├── recommendation_handler.go
│   │   └── for_you_handler.go
│   ├── dto/
│   │   ├── feed_request.go
│   │   ├── feed_response.go
│   │   ├── following_request.go
│   │   ├── trending_request.go
│   │   ├── recommendation_request.go
│   │   └── for_you_request.go
│   ├── validators/
│   │   └── feed_validator.go
│   └── routes.go
├── consumers/
│   ├── community_creations_consumer.go  # Consumes community creation events
│   ├── engagement_consumer.go           # Consumes engagement events
│   └── following_consumer.go            # Consumes following events
└── workers/
    ├── feed_generation_worker.go        # Feed generation
    ├── personalization_worker.go        # Personalization
    ├── trending_worker.go               # Trending updates
    └── cache_worker.go                  # Cache management
```

### 5.10 `internal/modules/creator_analytics/` (New Module)

**Purpose:** Creator Analytics — detailed analytics for creators including listening time, reading time, completion rate, retention, audience, content performance, revenue, engagement, and growth.

```text
internal/modules/creator_analytics/
├── domain/
│   ├── publisher_analytics.go             # CreatorAnalytics aggregate root
│   ├── listening_analytics.go           # Listening analytics entity
│   ├── reading_analytics.go             # Reading analytics entity
│   ├── retention_analytics.go           # Retention analytics entity
│   ├── audience_analytics.go            # Audience analytics entity
│   ├── content_analytics.go             # Content analytics entity
│   ├── revenue_analytics.go             # Revenue analytics entity
│   ├── engagement_analytics.go          # Engagement analytics entity
│   ├── growth_analytics.go              # Growth analytics entity
│   ├── analytics_period.go              # Period value object
│   ├── analytics_dimension.go           # Dimension value object
│   ├── analytics_metric.go              # Metric value object
│   ├── errors.go                        # Analytics errors
│   └── events.go                        # analytics.* events
├── application/
│   ├── service.go                       # AnalyticsService interface
│   ├── service_impl.go                  # AnalyticsService implementation
│   ├── listening_service.go             # Listening analytics
│   ├── reading_service.go               # Reading analytics
│   ├── retention_service.go             # Retention analytics
│   ├── audience_service.go              # Audience analytics
│   ├── content_service.go               # Content analytics
│   ├── revenue_service.go               # Revenue analytics
│   ├── engagement_service.go            # Engagement analytics
│   ├── growth_service.go                # Growth analytics
│   ├── aggregation_service.go           # Aggregation
│   ├── visualization_service.go         # Visualization data
│   ├── commands.go                      # Command DTOs
│   ├── queries.go                       # Query DTOs
│   └── repositories.go                  # Repository interfaces
├── infrastructure/
│   ├── repository/
│   │   ├── creator_analytics_repo.go
│   │   ├── listening_analytics_repo.go
│   │   ├── reading_analytics_repo.go
│   │   ├── retention_analytics_repo.go
│   │   ├── audience_analytics_repo.go
│   │   ├── content_analytics_repo.go
│   │   ├── revenue_analytics_repo.go
│   │   ├── engagement_analytics_repo.go
│   │   └── growth_analytics_repo.go
│   ├── cache/
│   │   ├── analytics_cache.go
│   │   └── metric_cache.go
│   └── aggregator/
│       ├── metric_aggregator.go         # Metric aggregation
│       ├── period_aggregator.go         # Period aggregation
│       └── dimension_aggregator.go      # Dimension aggregation
├── interfaces/
│   ├── handler/
│   │   ├── analytics_handler.go
│   │   ├── listening_handler.go
│   │   ├── reading_handler.go
│   │   ├── retention_handler.go
│   │   ├── audience_handler.go
│   │   ├── content_handler.go
│   │   ├── revenue_handler.go
│   │   ├── engagement_handler.go
│   │   └── growth_handler.go
│   ├── dto/
│   │   ├── analytics_request.go
│   │   ├── analytics_response.go
│   │   ├── listening_request.go
│   │   ├── listening_response.go
│   │   ├── reading_request.go
│   │   ├── reading_response.go
│   │   ├── retention_request.go
│   │   ├── retention_response.go
│   │   ├── audience_request.go
│   │   ├── audience_response.go
│   │   ├── content_request.go
│   │   ├── content_response.go
│   │   ├── revenue_request.go
│   │   ├── revenue_response.go
│   │   ├── engagement_request.go
│   │   ├── engagement_response.go
│   │   ├── growth_request.go
│   │   └── growth_response.go
│   ├── validators/
│   │   └── analytics_validator.go
│   └── routes.go
├── consumers/
│   ├── voice_reading_consumer.go        # Consumes voice reading events
│   ├── text_edit_consumer.go            # Consumes text edit events
│   ├── engagement_consumer.go           # Consumes engagement events
│   └── revenue_consumer.go              # Consumes revenue events
└── workers/
    ├── analytics_aggregation_worker.go  # Analytics aggregation
    ├── listening_worker.go              # Listening analytics
    ├── reading_worker.go                # Reading analytics
    ├── retention_worker.go              # Retention analytics
    ├── audience_worker.go               # Audience analytics
    ├── content_worker.go                # Content analytics
    ├── revenue_worker.go                # Revenue analytics
    ├── engagement_worker.go             # Engagement analytics
    └── growth_worker.go                 # Growth analytics
```

### 5.11 `internal/modules/creator_publishing/` (New Module)

**Purpose:** Creator Publishing — draft management, publishing pipeline, versioning, scheduling, and distribution.

```text
internal/modules/creator_publishing/
├── domain/
│   ├── publishing.go                    # Publishing aggregate root
│   ├── draft.go                         # Draft entity
│   ├── version.go                       # Version entity
│   ├── schedule.go                      # Schedule entity
│   ├── distribution.go                  # Distribution entity
│   ├── publication_state.go             # Publication state value object
│   ├── draft_state.go                   # Draft state value object
│   ├── version_state.go                 # Version state value object
│   ├── schedule_state.go                # Schedule state value object
│   ├── errors.go                        # Publishing errors
│   └── events.go                        # publishing.* events
├── application/
│   ├── service.go                       # PublishingService interface
│   ├── service_impl.go                  # PublishingService implementation
│   ├── draft_service.go                 # Draft management
│   ├── version_service.go               # Version management
│   ├── schedule_service.go              # Schedule management
│   ├── distribution_service.go          # Distribution management
│   ├── publishing_service.go            # Publishing
│   ├── validation_service.go            # Validation
│   ├── moderation_service.go            # Moderation integration
│   ├── commands.go                      # Command DTOs
│   ├── queries.go                       # Query DTOs
│   └── repositories.go                  # Repository interfaces
├── infrastructure/
│   ├── repository/
│   │   ├── publishing_repo.go
│   │   ├── draft_repo.go
│   │   ├── version_repo.go
│   │   └── schedule_repo.go
│   ├── cache/
│   │   ├── draft_cache.go
│   │   └── version_cache.go
│   └── validator/
│       ├── draft_validator.go           # Draft validation
│       └── version_validator.go         # Version validation
├── interfaces/
│   ├── handler/
│   │   ├── publishing_handler.go
│   │   ├── draft_handler.go
│   │   ├── version_handler.go
│   │   ├── schedule_handler.go
│   │   └── distribution_handler.go
│   ├── dto/
│   │   ├── publishing_request.go
│   │   ├── publishing_response.go
│   │   ├── draft_request.go
│   │   ├── draft_response.go
│   │   ├── version_request.go
│   │   ├── version_response.go
│   │   ├── schedule_request.go
│   │   └── schedule_response.go
│   ├── validators/
│   │   ├── draft_validator.go
│   │   └── version_validator.go
│   └── routes.go
├── consumers/
│   ├── voice_reading_consumer.go        # Consumes voice reading events
│   ├── text_edit_consumer.go            # Consumes text edit events
│   └── moderation_consumer.go           # Consumes moderation events
└── workers/
    ├── publishing_worker.go             # Publishing processing
    ├── schedule_worker.go               # Schedule processing
    ├── versioning_worker.go             # Version management
    └── cleanup_worker.go                # Stale cleanup
```

### 5.12 `internal/modules/content_storage/` (New Module)

**Purpose:** Content Storage — media storage, metadata storage, cache layer, and content lifecycle management.

```text
internal/modules/content_storage/
├── domain/
│   ├── content_storage.go               # ContentStorage aggregate root
│   ├── stored_content.go                # Stored content entity
│   ├── content_metadata.go              # Content metadata entity
│   ├── content_asset.go                 # Content asset entity
│   ├── storage_lifecycle.go             # Storage lifecycle value object
│   ├── storage_policy.go                # Storage policy value object
│   ├── content_status.go                # Content status value object
│   ├── errors.go                        # Storage errors
│   └── events.go                        # storage.* events
├── application/
│   ├── service.go                       # StorageService interface
│   ├── service_impl.go                  # StorageService implementation
│   ├── media_service.go                 # Media management
│   ├── metadata_service.go              # Metadata management
│   ├── asset_service.go                 # Asset management
│   ├── lifecycle_service.go             # Lifecycle management
│   ├── policy_service.go                # Policy management
│   ├── caching_service.go               # Caching management
│   ├── upload_service.go                # Upload management
│   ├── download_service.go              # Download management
│   ├── deletion_service.go              # Deletion management
│   ├── archival_service.go              # Archival management
│   ├── recovery_service.go              # Recovery management
│   ├── commands.go                      # Command DTOs
│   ├── queries.go                       # Query DTOs
│   └── repositories.go                  # Repository interfaces
├── infrastructure/
│   ├── repository/
│   │   ├── content_storage_repo.go
│   │   ├── metadata_repo.go
│   │   └── asset_repo.go
│   ├── cache/
│   │   ├── storage_cache.go
│   │   └── metadata_cache.go
│   ├── storage/
│   │   ├── media_storage.go             # Media storage
│   │   ├── metadata_storage.go          # Metadata storage
│   │   ├── asset_storage.go             # Asset storage
│   │   └── cache_storage.go             # Cache storage
│   └── lifecycle/
│       ├── lifecycle_manager.go         # Lifecycle management
│       ├── policy_manager.go            # Policy management
│       └── status_manager.go            # Status management
├── interfaces/
│   ├── handler/
│   │   ├── storage_handler.go
│   │   ├── media_handler.go
│   │   ├── metadata_handler.go
│   │   ├── asset_handler.go
│   │   ├── upload_handler.go
│   │   ├── download_handler.go
│   │   ├── deletion_handler.go
│   │   └── archival_handler.go
│   ├── dto/
│   │   ├── storage_request.go
│   │   ├── storage_response.go
│   │   ├── media_request.go
│   │   ├── media_response.go
│   │   ├── metadata_request.go
│   │   ├── metadata_response.go
│   │   ├── asset_request.go
│   │   ├── asset_response.go
│   │   ├── upload_request.go
│   │   ├── upload_response.go
│   │   ├── download_request.go
│   │   ├── deletion_request.go
│   │   └── archival_request.go
│   ├── validators/
│   │   └── storage_validator.go
│   └── routes.go
├── consumers/
│   ├── voice_reading_consumer.go        # Consumes voice reading events
│   ├── text_edit_consumer.go            # Consumes text edit events
│   └── deletion_consumer.go             # Consumes deletion events
└── workers/
    ├── storage_lifecycle_worker.go      # Storage lifecycle
    ├── archival_worker.go               # Archival processing
    ├── deletion_worker.go               # Deletion processing
    ├── recovery_worker.go               # Recovery processing
    └── cleanup_worker.go                # Stale cleanup
```

### 5.13 `internal/modules/creator_moderation/` — Thin Subscriber Only (C-002)

**Architecture Resolution (C-002):** The moderation **queue** and **report storage** are the single source of truth in `admin.reports` and `admin.moderation_queue` (owned by the Administration module, `NIBLAN-DBA-SPEC-001` §31.4). The `creator_moderation` module is a **thin subscriber** to `admin.*` events only. It does not own a duplicate moderation queue, report table, or any independent moderation state store.

**See canonical moderation system:** `docs/20-Project-Source-Tree.md` §6.x `modules/moderator/` and `docs/02-Database-Architecture.md` §31.4 (Admin schema).

### 5.14 Follow System — `internal/modules/users/` (Existing Module, No New Module)

**Architecture Resolution (ISS-05):** There is **no** `internal/modules/creator_follow/` module. A separate creator-specific follow module would duplicate the platform-wide follow graph owned by the `users` module.

**Canonical implementation:** All follow relationships on NIBLAN — including following a user who publishes voice readings or text edits — are stored in `users.follows` (owned by `internal/modules/users/`). Users follow users. There is no separate creator-follow table or module.

The `users` module provides all follow capabilities needed by the Content Creation System:
- `FollowService.Follow(followerID, followeeID)` — creates a `users.follows` record
- `FollowService.Unfollow(followerID, followeeID)` — removes the record
- `FollowService.GetFollowers(accountID)` — returns follower list
- `FollowService.GetFollowing(accountID)` — returns following list
- `FollowService.GetFollowerCount(accountID)` — returns follower count (cached)
- `FollowService.GetFollowingCount(accountID)` — returns following count (cached)
- `FollowService.GetFollowerAnalytics(accountID, period)` — returns follower growth analytics

The Publishing Dashboard (Section 5.1) consumes these `users.FollowService` endpoints via the Users module's public API for its follower management, follower analytics, and creator network features. No follow logic is duplicated in the content creation modules. **API Contract:** `GET /api/v1/users/{account_id}/followers`, `GET /api/v1/users/{account_id}/followers/count`, `GET /api/v1/users/{account_id}/followers/analytics?period={daily|weekly|monthly}`.



### 5.15 `internal/modules/creator_recommendation/` (New Module)

**Purpose:** Creator Recommendation — personalized recommendations, similar creators, trending creators, and discovery.

```text
internal/modules/creator_recommendation/
├── domain/
│   ├── creator_recommendation.go        # CreatorRecommendation aggregate root
│   ├── recommendation.go                # Recommendation entity
│   ├── recommendation_score.go          # Recommendation score value object
│   ├── recommendation_type.go           # Recommendation type value object
│   ├── similar_creator.go               # Similar creator value object
│   ├── trending_creator.go              # Trending creator value object
│   ├── errors.go                        # Recommendation errors
│   └── events.go                        # recommendation.* events
├── application/
│   ├── service.go                       # RecommendationService interface
│   ├── service_impl.go                  # RecommendationService implementation
│   ├── personalization_service.go       # Personalization
│   ├── similarity_service.go            # Similarity scoring
│   ├── trending_service.go              # Trending scoring
│   ├── discovery_service.go             # Discovery
│   ├── commands.go                      # Command DTOs
│   ├── queries.go                       # Query DTOs
│   └── repositories.go                  # Repository interfaces
├── infrastructure/
│   ├── repository/
│   │   ├── recommendation_repo.go
│   │   └── score_repo.go
│   ├── cache/
│   │   ├── recommendation_cache.go
│   │   └── score_cache.go
│   └── scorer/
│       ├── similarity_scorer.go         # Similarity scoring
│       ├── trending_scorer.go           # Trending scoring
│       └── personalization_scorer.go    # Personalization scoring
├── interfaces/
│   ├── handler/
│   │   ├── recommendation_handler.go
│   │   ├── similar_handler.go
│   │   ├── trending_handler.go
│   │   └── discovery_handler.go
│   ├── dto/
│   │   ├── recommendation_request.go
│   │   ├── recommendation_response.go
│   │   ├── similar_request.go
│   │   ├── similar_response.go
│   │   ├── trending_request.go
│   │   ├── trending_response.go
│   │   ├── discovery_request.go
│   │   └── discovery_response.go
│   ├── validators/
│   │   └── recommendation_validator.go
│   └── routes.go
├── consumers/
│   ├── creator_consumer.go              # Consumes creator events
│   ├── follow_consumer.go               # Consumes follow events
│   └── engagement_consumer.go           # Consumes engagement events
└── workers/
    ├── recommendation_worker.go         # Recommendation generation
    ├── similarity_worker.go             # Similarity scoring
    ├── trending_worker.go               # Trending scoring
    └── cleanup_worker.go                # Stale cleanup
```

---

## 6. Shared Kernel Extensions

### 6.1 `internal/shared/` Additions

```text
shared/
├── timeline/
│   ├── timeline.go                      # Timeline model
│   ├── playback.go                      # Playback state
│   ├── sync.go                          # Synchronization state
│   ├── events.go                        # Timeline events
│   ├── validation.go                    # Timeline validation
│   ├── serialization.go                 # Timeline serialization
│   ├── rendering.go                     # Timeline rendering
│   ├── caching.go                       # Timeline caching
│   ├── export.go                        # Timeline export
│   └── import.go                        # Timeline import
├── synchronization/
│   ├── sync_engine.go                   # Synchronization engine
│   ├── aligner.go                       # Text alignment
│   ├── progress.go                      # Progress tracking
│   ├── position.go                      # Position tracking
│   ├── resume.go                        # Resume management
│   ├── device.go                        # Device sync
│   ├── offline.go                       # Offline sync
│   ├── conflict.go                      # Conflict resolution
│   ├── sentence_sync.go                 # Sentence sync
│   ├── paragraph_sync.go                # Paragraph sync
│   ├── page_sync.go                     # Page sync
│   └── word_sync.go                     # Word sync
├── audio/
│   ├── audio_processor.go               # Audio processing
│   ├── waveform.go                      # Waveform generation
│   ├── compression.go                   # Audio compression
│   ├── normalization.go                 # Audio normalization
│   ├── quality.go                       # Audio quality analysis
│   ├── metadata.go                      # Audio metadata
│   ├── validation.go                    # Audio validation
│   ├── streaming.go                     # Audio streaming
│   ├── playback.go                      # Audio playback
│   └── storage.go                       # Audio storage
├── creator/
│   ├── publisher_profile.go               # Creator profile
│   ├── publisher_statistics.go            # Creator statistics
│   ├── publisher_analytics.go             # Creator analytics
│   ├── publisher_revenue.go               # Creator revenue
│   ├── publisher_growth.go                # Creator growth
│   ├── publisher_achievements.go          # Creator achievements
│   ├── publisher_milestones.go            # Creator milestones
│   ├── publisher_insights.go              # Creator insights
│   ├── publisher_goals.go                 # Creator goals
│   └── publisher_badges.go                # Creator badges
├── media/
│   ├── media_processor.go               # Media processing
│   ├── thumbnail.go                     # Thumbnail generation
│   ├── waveform.go                      # Waveform generation
│   ├── validation.go                    # Media validation
│   ├── metadata.go                      # Media metadata
│   ├── lifecycle.go                     # Media lifecycle
│   ├── storage.go                       # Media storage
│   ├── caching.go                       # Media caching
│   ├── streaming.go                     # Media streaming
│   └── deletion.go                      # Media deletion
├── community/
│   ├── community_creation.go            # Community creation
│   ├── creation_card.go                 # Creation card
│   ├── creation_feed.go                 # Creation feed
│   ├── trending.go                      # Trending calculation
│   ├── popularity.go                    # Popularity calculation
│   ├── relevance.go                     # Relevance calculation
│   ├── quality.go                       # Quality scoring
│   ├── freshness.go                     # Freshness scoring
│   ├── engagement.go                    # Engagement scoring
│   ├── ranking.go                       # Ranking
│   ├── discovery.go                     # Discovery
│   └── recommendation.go                # Recommendation
├── analytics/
│   ├── metric.go                        # Metric definition
│   ├── kpi.go                           # KPI definition
│   ├── aggregation.go                   # Aggregation
│   ├── period.go                        # Period handling
│   ├── dimension.go                     # Dimension handling
│   ├── visualization.go                 # Visualization data
│   ├── reporting.go                     # Reporting
│   └── export.go                        # Export
├── recommendation/
│   ├── recommender.go                   # Recommendation engine
│   ├── personalizer.go                  # Personalization
│   ├── scorer.go                        # Scoring
│   ├── ranker.go                        # Ranking
│   └── filter.go                        # Filtering
├── playback/
│   ├── player.go                        # Player state
│   ├── queue.go                         # Playback queue
│   ├── resume.go                        # Resume management
│   ├── speed.go                         # Playback speed
│   ├── sleep.go                         # Sleep timer
│   ├── background.go                    # Background playback
│   ├── offline.go                       # Offline playback
│   ├── sync.go                          # Playback sync
│   └── analytics.go                     # Playback analytics
├── utilities/
│   ├── timing.go                        # Timing utilities
│   ├── alignment.go                     # Alignment utilities
│   ├── synchronization.go               # Sync utilities
│   ├── audio.go                         # Audio utilities
│   ├── waveform.go                      # Waveform utilities
│   ├── media.go                         # Media utilities
│   ├── creator.go                       # Creator utilities
│   ├── community.go                     # Community utilities
│   ├── analytics.go                     # Analytics utilities
│   ├── recommendation.go                # Recommendation utilities
│   └── playback.go                      # Playback utilities
└── effects/
    ├── effect_registry.go               # Effect registry
    ├── visual_effect.go                 # Visual effect
    ├── audio_effect.go                  # Audio effect
    ├── animation_effect.go              # Animation effect
    ├── transition_effect.go             # Transition effect
    ├── overlay_effect.go                # Overlay effect
    ├── emoji_effect.go                  # Emoji effect
    ├── typography_effect.go             # Typography effect
    ├── mood_effect.go                   # Mood effect
    ├── reaction_effect.go               # Reaction effect
    ├── interactive_effect.go            # Interactive effect
    ├── background_effect.go             # Background effect
    └── effect_validator.go              # Effect validation
```

---

## 7. Frontend Extensions

### 7.1 `apps/frontend/src/` Additions

```text
apps/frontend/src/
├── app/
│   ├── [locale]/
│   │   ├── (app)/
│   │   │   ├── creator/                 # Creator routes
│   │   │   │   ├── dashboard/
│   │   │   │   │   └── page.tsx
│   │   │   │   ├── analytics/
│   │   │   │   │   └── page.tsx
│   │   │   │   ├── revenue/
│   │   │   │   │   └── page.tsx
│   │   │   │   ├── creations/
│   │   │   │   │   ├── page.tsx
│   │   │   │   │   └── [id]/
│   │   │   │   │       └── page.tsx
│   │   │   │   ├── drafts/
│   │   │   │   │   └── page.tsx
│   │   │   │   ├── publishing/
│   │   │   │   │   └── page.tsx
│   │   │   │   ├── community/
│   │   │   │   │   └── page.tsx
│   │   │   │   ├── followers/
│   │   │   │   │   └── page.tsx
│   │   │   │   └── settings/
│   │   │   │       └── page.tsx
│   │   │   ├── creation/
│   │   │   │   ├── voice/
│   │   │   │   │   ├── new/
│   │   │   │   │   │   └── page.tsx
│   │   │   │   │   ├── edit/
│   │   │   │   │   │   └── [id]/
│   │   │   │   │   │       └── page.tsx
│   │   │   │   │   └── studio/
│   │   │   │   │       └── page.tsx
│   │   │   │   └── text-edit/
│   │   │   │       ├── new/
│   │   │   │       │   └── page.tsx
│   │   │   │       ├── edit/
│   │   │   │       │   └── [id]/
│   │   │   │       │       └── page.tsx
│   │   │   │       └── timeline/
│   │   │   │           └── page.tsx
│   │   │   ├── community/
│   │   │   │   ├── page.tsx
│   │   │   │   ├── trending/
│   │   │   │   │   └── page.tsx
│   │   │   │   ├── following/
│   │   │   │   │   └── page.tsx
│   │   │   │   ├── recommended/
│   │   │   │   │   └── page.tsx
│   │   │   │   └── search/
│   │   │   │       └── page.tsx
│   │   │   ├── books/
│   │   │   │   └── [id]/
│   │   │   │       ├── page.tsx
│   │   │   │       └── community/
│   │   │   │           └── page.tsx
│   │   │   └── profile/
│   │   │       └── [id]/
│   │   │           └── page.tsx
├── components/
│   ├── community/
│   │   ├── CommunityCreations/
│   │   │   ├── CommunityCreations.tsx
│   │   │   ├── CommunityCreationsTabs.tsx
│   │   │   ├── CommunityCreationsFilter.tsx
│   │   │   ├── CommunityCreationsSort.tsx
│   │   │   └── index.ts
│   │   ├── CreationCard/
│   │   │   ├── CreationCard.tsx
│   │   │   ├── CreationCardGrid.tsx
│   │   │   ├── CreationCardList.tsx
│   │   │   └── index.ts
│   │   ├── CreationFeed/
│   │   │   ├── CreationFeed.tsx
│   │   │   ├── CreationFeedItem.tsx
│   │   │   └── index.ts
│   │   ├── Trending/
│   │   │   ├── TrendingList.tsx
│   │   │   ├── TrendingItem.tsx
│   │   │   └── index.ts
│   │   ├── Discovery/
│   │   │   ├── DiscoveryPage.tsx
│   │   │   ├── DiscoveryFilters.tsx
│   │   │   └── index.ts
│   │   └── Recommendations/
│   │       ├── Recommendations.tsx
│   │       ├── RecommendationItem.tsx
│   │       └── index.ts
│   ├── voice/
│   │   ├── VoicePlayer/
│   │   │   ├── VoicePlayer.tsx
│   │   │   ├── VoicePlayerControls.tsx
│   │   │   ├── VoicePlayerProgress.tsx
│   │   │   ├── VoicePlayerSpeed.tsx
│   │   │   ├── VoicePlayerSleep.tsx
│   │   │   ├── VoicePlayerMini.tsx
│   │   │   ├── VoicePlayerBackground.tsx
│   │   │   ├── VoicePlayerQueue.tsx
│   │   │   ├── VoicePlayerBookmarks.tsx
│   │   │   └── index.ts
│   │   ├── VoiceRecording/
│   │   │   ├── VoiceRecordingStudio.tsx
│   │   │   ├── VoiceRecordingControls.tsx
│   │   │   ├── VoiceRecordingWaveform.tsx
│   │   │   ├── VoiceRecordingNoise.tsx
│   │   │   ├── VoiceRecordingMicrophone.tsx
│   │   │   ├── VoiceRecordingLevel.tsx
│   │   │   ├── VoiceRecordingTimer.tsx
│   │   │   ├── VoiceRecordingPause.tsx
│   │   │   ├── VoiceRecordingRetake.tsx
│   │   │   ├── VoiceRecordingDraft.tsx
│   │   │   ├── VoiceRecordingPublish.tsx
│   │   │   ├── VoiceRecordingPreview.tsx
│   │   │   ├── VoiceRecordingQuality.tsx
│   │   │   └── index.ts
│   │   ├── VoiceReading/
│   │   │   ├── VoiceReadingDetail.tsx
│   │   │   ├── VoiceReadingMetadata.tsx
│   │   │   ├── VoiceReadingAnalytics.tsx
│   │   │   ├── VoiceReadingComments.tsx
│   │   │   ├── VoiceReadingBookmarks.tsx
│   │   │   ├── VoiceReadingHistory.tsx
│   │   │   └── index.ts
│   │   └── VoiceSync/
│   │       ├── VoiceSyncSentence.tsx
│   │       ├── VoiceSyncParagraph.tsx
│   │       ├── VoiceSyncPage.tsx
│   │       └── index.ts
│   ├── text-edit/
│   │   ├── EditPlayer/
│   │   │   ├── EditPlayer.tsx
│   │   │   ├── EditPlayerControls.tsx
│   │   │   ├── EditPlayerTimeline.tsx
│   │   │   ├── EditPlayerAnimations.tsx
│   │   │   ├── EditPlayerTransitions.tsx
│   │   │   ├── EditPlayerSound.tsx
│   │   │   ├── EditPlayerVisual.tsx
│   │   │   ├── EditPlayerEmoji.tsx
│   │   │   ├── EditPlayerTypography.tsx
│   │   │   ├── EditPlayerMood.tsx
│   │   │   ├── EditPlayerInteractive.tsx
│   │   │   ├── EditPlayerPreview.tsx
│   │   │   ├── EditPlayerToggle.tsx
│   │   │   └── index.ts
│   │   ├── TimelineEditor/
│   │   │   ├── TimelineEditor.tsx
│   │   │   ├── TimelineEditorParagraph.tsx
│   │   │   ├── TimelineEditorSentence.tsx
│   │   │   ├── TimelineEditorScene.tsx
│   │   │   ├── TimelineEditorAnimation.tsx
│   │   │   ├── TimelineEditorSound.tsx
│   │   │   ├── TimelineEditorVisual.tsx
│   │   │   ├── TimelineEditorReaction.tsx
│   │   │   ├── TimelineEditorTransition.tsx
│   │   │   ├── TimelineEditorBackground.tsx
│   │   │   ├── TimelineEditorLayer.tsx
│   │   │   ├── TimelineEditorEffect.tsx
│   │   │   └── index.ts
│   │   └── TextEdit/
│   │       ├── TextEditDetail.tsx
│   │       ├── TextEditMetadata.tsx
│   │       ├── TextEditAnalytics.tsx
│   │       ├── TextEditComments.tsx
│   │       ├── TextEditVersion.tsx
│   │       └── index.ts
│   ├── creator/
│   │   ├── Dashboard/
│   │   │   ├── CreatorDashboard.tsx
│   │   │   ├── CreatorDashboardOverview.tsx
│   │   │   ├── CreatorDashboardCreations.tsx
│   │   │   ├── CreatorDashboardDrafts.tsx
│   │   │   ├── CreatorDashboardAnalytics.tsx
│   │   │   ├── CreatorDashboardRevenue.tsx
│   │   │   ├── CreatorDashboardFollowers.tsx
│   │   │   ├── CreatorDashboardGrowth.tsx
│   │   │   ├── CreatorDashboardAchievements.tsx
│   │   │   ├── CreatorDashboardMilestones.tsx
│   │   │   ├── CreatorDashboardInsights.tsx
│   │   │   ├── CreatorDashboardGoals.tsx
│   │   │   └── index.ts
│   │   ├── Analytics/
│   │   │   ├── CreatorAnalytics.tsx
│   │   │   ├── CreatorAnalyticsListening.tsx
│   │   │   ├── CreatorAnalyticsReading.tsx
│   │   │   ├── CreatorAnalyticsRetention.tsx
│   │   │   ├── CreatorAnalyticsAudience.tsx
│   │   │   ├── CreatorAnalyticsContent.tsx
│   │   │   ├── CreatorAnalyticsRevenue.tsx
│   │   │   ├── CreatorAnalyticsEngagement.tsx
│   │   │   ├── CreatorAnalyticsGrowth.tsx
│   │   │   └── index.ts
│   │   ├── Revenue/
│   │   │   ├── CreatorRevenue.tsx
│   │   │   ├── CreatorRevenueSummary.tsx
│   │   │   ├── CreatorRevenueBreakdown.tsx
│   │   │   ├── CreatorRevenueTrends.tsx
│   │   │   └── index.ts
│   │   ├── Publishing/
│   │   │   ├── CreatorPublishing.tsx
│   │   │   ├── CreatorPublishingDraft.tsx
│   │   │   ├── CreatorPublishingVersion.tsx
│   │   │   ├── CreatorPublishingSchedule.tsx
│   │   │   ├── CreatorPublishingDistribution.tsx
│   │   │   └── index.ts
│   │   └── Moderation/
│   │       ├── CreatorModeration.tsx
│   │       ├── CreatorModerationQueue.tsx
│   │       ├── CreatorModerationReport.tsx
│   │       ├── CreatorModerationAppeal.tsx
│   │       └── index.ts
│   ├── playback/
│   │   ├── Player/
│   │   │   ├── Player.tsx
│   │   │   ├── PlayerControls.tsx
│   │   │   ├── PlayerProgress.tsx
│   │   │   ├── PlayerSpeed.tsx
│   │   │   ├── PlayerSleep.tsx
│   │   │   ├── PlayerMini.tsx
│   │   │   ├── PlayerBackground.tsx
│   │   │   ├── PlayerQueue.tsx
│   │   │   └── index.ts
│   │   └── Sync/
│   │       ├── SyncPlayer.tsx
│   │       ├── SyncSentence.tsx
│   │       ├── SyncParagraph.tsx
│   │       ├── SyncPage.tsx
│   │       └── index.ts
│   └── shared/
│       ├── CreationCard/
│       │   ├── CreationCard.tsx
│       │   ├── CreationCardHeader.tsx
│       │   ├── CreationCardBody.tsx
│       │   ├── CreationCardFooter.tsx
│       │   └── index.ts
│       ├── CreationBadge/
│       │   ├── CreationBadge.tsx
│       │   ├── TrendingBadge.tsx
│       │   ├── VerifiedBadge.tsx
│       │   └── index.ts
│       ├── CreationStats/
│       │   ├── CreationStats.tsx
│       │   ├── ViewStats.tsx
│       │   ├── LikeStats.tsx
│       │   ├── BookmarkStats.tsx
│       │   ├── ShareStats.tsx
│       │   ├── CommentStats.tsx
│       │   └── CompletionStats.tsx
│       └── CreatorAvatar/
│           ├── CreatorAvatar.tsx
│           ├── CreatorAvatarList.tsx
│           └── index.ts
├── hooks/
│   ├── useVoiceReading.ts
│   ├── useVoiceRecording.ts
│   ├── useTextEdit.ts
│   ├── useTimeline.ts
│   ├── useSync.ts
│   ├── usePlayback.ts
│   ├── useCreatorDashboard.ts
│   ├── useCreatorAnalytics.ts
│   ├── useCreatorRevenue.ts
│   ├── useCommunityCreations.ts
│   ├── useDiscovery.ts
│   ├── useRecommendations.ts
│   ├── useFeed.ts
│   ├── useTrending.ts
│   ├── useFollowing.ts
│   ├── useModeration.ts
│   ├── usePublishing.ts
│   └── useCreatorFollow.ts
├── services/
│   ├── voice-reading.service.ts
│   ├── voice-recording.service.ts
│   ├── text-edit.service.ts
│   ├── timeline.service.ts
│   ├── sync.service.ts
│   ├── playback.service.ts
│   ├── publishing-dashboard.service.ts
│   ├── publishing-analytics.service.ts
│   ├── publishing-revenue.service.ts
│   ├── publishing-management.service.ts
│   ├── content-moderation.service.ts
│   ├── user-follow.service.ts
│   ├── content-recommendation.service.ts
│   ├── community-creations.service.ts
│   ├── discovery.service.ts
│   ├── feed.service.ts
│   ├── trending.service.ts
│   ├── recommendation.service.ts
│   ├── advertisement.service.ts
│   └── content-storage.service.ts
├── store/
│   ├── publishing-store.ts
│   ├── voice-reading-store.ts
│   ├── text-edit-store.ts
│   ├── timeline-store.ts
│   ├── sync-store.ts
│   ├── playback-store.ts
│   ├── community-store.ts
│   ├── discovery-store.ts
│   ├── feed-store.ts
│   └── recommendation-store.ts
├── types/
│   ├── creator.ts
│   ├── voice-reading.ts
│   ├── text-edit.ts
│   ├── timeline.ts
│   ├── sync.ts
│   ├── playback.ts
│   ├── community.ts
│   ├── discovery.ts
│   ├── feed.ts
│   ├── recommendation.ts
│   ├── advertisement.ts
│   └── content-storage.ts
└── lib/
    ├── timeline/
    │   ├── timeline-engine.ts
    │   ├── timeline-player.ts
    │   ├── timeline-renderer.ts
    │   └── timeline-validator.ts
    ├── sync/
    │   ├── sync-engine.ts
    │   ├── sync-aligner.ts
    │   ├── sync-resolver.ts
    │   └── sync-validator.ts
    ├── audio/
    │   ├── audio-processor.ts
    │   ├── waveform-generator.ts
    │   ├── audio-validator.ts
    │   └── audio-player.ts
    └── effects/
        ├── effect-registry.ts
        ├── effect-applier.ts
        ├── effect-validator.ts
        └── effect-renderer.ts
```

---

## 8. AI Service Extensions

### 8.1 `apps/ai-service/app/` Additions

```text
apps/ai-service/app/
├── services/
│   ├── sync/
│   │   ├── sync_agent.py               # Synchronization agent
│   │   ├── alignment_agent.py          # Alignment agent
│   │   ├── timing_agent.py             # Timing agent
│   │   └── suggestion_agent.py         # Timing suggestion agent
│   ├── effects/
│   │   ├── effect_suggester.py         # Effect suggestion agent
│   │   ├── scene_suggester.py          # Scene suggestion agent
│   │   └── mood_detector.py            # Mood detection agent
│   ├── moderation/
│   │   ├── content_moderator.py        # Content moderation agent
│   │   ├── audio_validator.py          # Audio validation agent
│   │   └── text_analyzer.py            # Text analysis agent
│   └── recommendation/
│       ├── publisher_recommender.py      # Creator recommendation agent
│       └── content_discovery.py        # Content discovery agent
├── agents/
│   ├── sync_agent.py
│   ├── alignment_agent.py
│   ├── timing_agent.py
│   ├── effect_suggester.py
│   ├── scene_suggester.py
│   ├── mood_detector.py
│   ├── content_moderator.py
│   ├── audio_validator.py
│   ├── text_analyzer.py
│   ├── publisher_recommender.py
│   └── content_discovery.py
└── prompts/
    ├── sync/
    │   ├── timing_generation.yaml
    │   ├── alignment_generation.yaml
    │   └── suggestion_generation.yaml
    ├── effects/
    │   ├── effect_suggestion.yaml
    │   ├── scene_suggestion.yaml
    │   └── mood_detection.yaml
    └── moderation/
        ├── content_moderation.yaml
        ├── audio_validation.yaml
        └── text_analysis.yaml
```

---

## 9. Infrastructure Extensions

### 9.1 `infrastructure/kubernetes/` Additions

```text
infrastructure/kubernetes/
├── base/
│   ├── content-creation/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── hpa.yaml
│   ├── voice-reading/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── hpa.yaml
│   ├── text-edit/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── hpa.yaml
│   ├── timeline-engine/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── hpa.yaml
│   ├── sync-engine/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── hpa.yaml
│   ├── publishing-dashboard/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── hpa.yaml
│   ├── community-creations/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── hpa.yaml
│   ├── advertisement/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── hpa.yaml
│   ├── content-storage/
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   └── hpa.yaml
│   └── content-moderation/
│       ├── deployment.yaml
│       ├── service.yaml
│       └── hpa.yaml
└── overlays/
    ├── dev/
    │   └── content-creation/
    │       ├── patches.yaml
    │       └── replicas.yaml
    ├── staging/
    │   └── content-creation/
    │       ├── patches.yaml
    │       └── replicas.yaml
    └── production/
        └── content-creation/
            ├── patches.yaml
            └── replicas.yaml
```

### 9.2 `infrastructure/terraform/` Additions

```text
infrastructure/terraform/
├── modules/
│   ├── content-creation/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── voice-reading/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── text-edit/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── sync-engine/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── publishing-dashboard/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── environments/
│   ├── dev/
│   │   └── content-creation/
│   │       ├── main.tf
│   │       ├── variables.tf
│   │       └── terraform.tfvars
│   ├── staging/
│   │   └── content-creation/
│   │       ├── main.tf
│   │       ├── variables.tf
│   │       └── terraform.tfvars
│   └── production/
│       └── content-creation/
│           ├── main.tf
│           ├── variables.tf
│           └── terraform.tfvars
└── global/
    ├── variables.tf
    └── outputs.tf
```

---

## 10. Testing Extensions

### 10.1 `tests/` Additions

```text
tests/
├── unit/
│   ├── backend/
│   │   ├── content_creation/
│   │   ├── voice_reading/
│   │   ├── text_edit/
│   │   ├── timeline_engine/
│   │   ├── synchronization_engine/
│   │   ├── publishing_dashboard/
│   │   ├── community_creations/
│   │   ├── advertisement/
│   │   ├── content_storage/
│   │   ├── content_moderation/
│   │   └── creator_recommendation/
│   └── frontend/
│       ├── community/
│       ├── voice/
│       ├── text-edit/
│       ├── creator/
│       ├── playback/
│       ├── shared/
│       └── hooks/
├── integration/
│   ├── backend/
│   │   ├── content_creation/
│   │   ├── voice_reading/
│   │   ├── text_edit/
│   │   ├── timeline_engine/
│   │   ├── synchronization_engine/
│   │   ├── creator_dashboard/
│   │   ├── community_creations/
│   │   └── advertisement/
│   └── frontend/
│       ├── community/
│       ├── voice/
│       ├── text-edit/
│       └── creator/
├── e2e/
│   ├── specs/
│   │   ├── voice-recording.spec.ts
│   │   ├── text-edit.spec.ts
│   │   ├── publishing-dashboard.spec.ts
│   │   ├── community-creations.spec.ts
│   │   └── discovery.spec.ts
│   └── fixtures/
│       ├── voice-fixtures.ts
│       ├── text-edit-fixtures.ts
│       └── publisher-fixtures.ts
├── load/
│   ├── scripts/
│   │   ├── voice-upload.js
│   │   ├── text-edit.js
│   │   ├── playback.js
│   │   ├── discovery.js
│   │   └── feed.js
│   └── reports/
├── performance/
│   ├── scripts/
│   │   ├── sync.js
│   │   └── timeline.js
│   └── reports/
├── contract/
│   ├── backend/
│   │   ├── content_creation/
│   │   ├── voice_reading/
│   │   └── text_edit/
│   └── frontend/
│       ├── community/
│       ├── voice/
│       └── text-edit/
├── mocks/
│   ├── backend/
│   │   ├── content_creation/
│   │   ├── voice_reading/
│   │   └── text_edit/
│   └── frontend/
│       ├── community/
│       ├── voice/
│       └── text-edit/
├── factories/
│   ├── backend/
│   │   ├── content_creation/
│   │   ├── voice_reading/
│   │   └── text_edit/
│   └── frontend/
│       ├── community/
│       ├── voice/
│       └── text-edit/
└── fixtures/
    ├── backend/
    │   ├── content_creation/
    │   ├── voice_reading/
    │   └── text_edit/
    └── frontend/
        ├── community/
        ├── voice/
        └── text-edit/
```

---

## 11. Configuration Extensions

### 11.1 `configs/` Additions

```text
configs/
├── content-creation/
│   ├── types.yaml                     # Content type registry
│   ├── policies.yaml                  # Content policies
│   ├── moderation.yaml                # Moderation rules
│   ├── revenue.yaml                   # Revenue rules
│   └── discovery.yaml                 # Discovery rules
├── voice-reading/
│   ├── quality.yaml                   # Quality thresholds
│   ├── compression.yaml               # Compression settings
│   ├── sync.yaml                      # Sync settings
│   └── moderation.yaml                # Moderation rules
├── text-edit/
│   ├── effects.yaml                   # Effect registry
│   ├── validation.yaml                # Validation rules
│   ├── timeline.yaml                  # Timeline settings
│   └── moderation.yaml                # Moderation rules
├── sync-engine/
│   ├── alignment.yaml                 # Alignment settings
│   ├── timing.yaml                    # Timing settings
│   └── resolution.yaml                # Conflict resolution rules
├── publishing-dashboard/
│   ├── analytics.yaml                 # Analytics configuration
│   ├── achievements.yaml              # Achievement rules
│   └── milestones.yaml                # Milestone rules
└── advertisement/
    ├── policies.yaml                  # Ad policies
    ├── religious.yaml                 # Religious content policy
    └── revenue.yaml                   # Revenue sharing rules
```

---

## 12. Documentation References

```text
docs/
├── 24-Content-Creation-System.md      # Referenced by implementation
├── 25-Content-Creation-Source-Tree.md # This document
└── content-creation/
    ├── voice-reading.md
    ├── text-edit.md
    ├── timeline.md
    ├── synchronization.md
    ├── publishing-dashboard.md
    ├── community-creations.md
    └── monetization.md
```

---

## 13. Audit Table

| Capability | Already Exists | Added in Part 3 | Coverage % |
|---|---|---|---|
| Content Creation Core | ❌ | ✅ | 100% |
| Voice Reading Subsystem | ❌ | ✅ | 100% |
| Voice Recording Pipeline | ❌ | ✅ | 100% |
| Voice Playback | ❌ | ✅ | 100% |
| Voice Synchronization | ❌ | ✅ | 100% |
| Text Edit Subsystem | ❌ | ✅ | 100% |
| Timeline Engine via shared/timeline/ (ISS-08) | ❌ | ✅ | 100% |
| Synchronization Engine | ❌ | ✅ | 100% |
| Publishing Dashboard | ❌ | ✅ | 100% |
| Creator Analytics | ❌ | ✅ | 100% |
| Creator Revenue | ❌ | ✅ | 100% |
| Creator Publishing | ❌ | ✅ | 100% |
| Content Moderation Integration (ISS-07) | ❌ | ✅ | 100% |
| Follow System via users module (ISS-05) | ❌ | ✅ | 100% |
| Creator Recommendation | ❌ | ✅ | 100% |
| Community Creations | ❌ | ✅ | 100% |
| Community Feed | ❌ | ✅ | 100% |
| Discovery | ❌ | ✅ | 100% |
| Trending | ❌ | ✅ | 100% |
| Advertisement System | ❌ | ✅ | 100% |
| Religious Content Policy | ❌ | ✅ | 100% |
| Content Storage | ❌ | ✅ | 100% |
| Media Processing | ❌ | ✅ | 100% |
| Audio Processing | ❌ | ✅ | 100% |
| Waveform Generation | ❌ | ✅ | 100% |
| Background Workers | ❌ | ✅ | 100% |
| Frontend Components | ❌ | ✅ | 100% |
| AI Service Extensions | ❌ | ✅ | 100% |
| Infrastructure Extensions | ❌ | ✅ | 100% |
| Testing Extensions | ❌ | ✅ | 100% |
| Configuration Extensions | ❌ | ✅ | 100% |

**Total Coverage: 100%**

---

*End of NIBLAN Content Creation Source Tree Extension v1.0.0 (Frozen).*