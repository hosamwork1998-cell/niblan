# NIBLAN Knowledge Forest Architecture

**Document Type:** Enterprise Module Architecture Specification
**Status:** Draft
**Lifecycle State:** Draft (Master Prompt Section 52.1)
**Classification:** Internal — Engineering Confidential

---

## 1. Document Control

> **ADR** = Architecture Decision Record — a documented choice about a significant architectural concern.


| Field | Value |
|---|---|
| Document Title | NIBLAN Knowledge Forest Architecture |
| Document Code | NIBLAN-KF-001 |
| Version | 0.1.0 |
| Owner | Staff Backend Engineer (Knowledge Forest Module) — role, not a named individual |
| Audience | Backend Engineering, Frontend Engineering, AI Systems Engineering, Product, QA, Trust & Safety / Moderation, DevOps/SRE |
| Related Documents | `NIBLAN-PROMPT-MASTER-001` v1.1.0 (governing prompt), `NIBLAN-SAD-001` v1.0.0 (Tier 2, Frozen), `NIBLAN-DBA-SPEC-001` v1.0.0 (Tier 3, Approved/Frozen), `NIBLAN-BE-ARCH-001` v1.1.0 (Tier 4, Draft), `NIBLAN-FE-ARCH-001` v1.0.0 (Tier 5, Approved), `NIBLAN-AUTH-001` v0.1.0 (Draft), `NIBLAN-BOOKS-001` v0.1.0 (Draft), `NIBLAN-ARTICLES-001` v0.1.0 (Draft), `NIBLAN-RR-001` v0.2.0 (Draft), `NIBLAN-AI-001` v0.1.0 (Draft) |
| Storage Location | `docs/10-Knowledge-Forest.md` |
| Review Cycle | Quarterly, or on any breaking change to the `forest`/`knowledge_forest`/`achievements`/`leaderboards` schemas, the Outbox Event Catalog, or this document's proposed KS terminology mapping |

### Document Ownership Block

| Field | Value |
|---|---|
| Document Owner | Staff Backend Engineer (Knowledge Forest Module) |
| Technical Reviewer(s) | Knowledge Forest Module Engineering Lead (role), Staff Frontend Engineer, AI Systems Engineering Lead |
| Architecture Reviewer | Principal Software Architect |
| Final Approver | Principal Software Architect |
| Current Status (Lifecycle State) | Draft |
| Current Version | 0.1.0 |
| Last Review Date | 2026-07-02 |
| Next Scheduled Review | Upon Approval Matrix sign-off, or once `ADR-CANDIDATE-KF-01` (Section 11) is resolved, whichever is sooner |

---

## 2. Revision History

| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 0.1.0 | 2026-07-02 | Staff Backend Engineer (Knowledge Forest Module) | Initial draft. Generated under `NIBLAN-PROMPT-MASTER-001` v1.1.0, reconciled against all nine prior approved documents plus a Document Request introducing "Knowledge Score (KS)" terminology (Section 11). |

---

## 3. Approval Matrix

| Role | Approval Scope | Status |
|---|---|---|
| Staff Backend Engineer (Knowledge Forest Module) — Document Owner | Full document | Pending |
| Principal Software Architect | Architectural coherence, terminology-mapping decision (Section 11), Module Boundaries | Pending |
| Chief Database Architect | Domain Model / schema consistency (Sections 14, 19, 32–36) | Pending |
| Head of Trust & Safety / Moderation | Moderation & Review, Knowledge Decay, Ethics (Sections 24, 23, 28) | Pending |
| AI Systems Engineering Lead | AI Integration, Knowledge Classification (Sections 42, 20) | Pending |
| Staff Frontend Engineer | Forest Visualization, User Profile Integration (Sections 32–37) | Pending |
| Enterprise Documentation Director | Structure, formatting, cross-document consistency | Pending |

> **Status:** This document is `Draft`, version `0.1.0`. It has not passed the Definition of Done (Section 59) in full — see Section 11 for the central architectural question this document raises, and Section 56 for the complete Open Questions log. It must not be implemented against without further review.

---

## 4. Table of Contents

5. Vision
6. Purpose
7. Scope
8. Out of Scope
9. Business Context
10. Audience
11. Document Generation Notes (Project State & Architecture Conflict Detection)
12. Knowledge Philosophy
13. Knowledge Score System
14. Knowledge Score Model
15. Knowledge Score Principles
16. Knowledge Sources
17. Knowledge Evidence
18. Knowledge Events
19. Knowledge Categories
20. Knowledge Classification
21. Knowledge Ownership
22. Knowledge Lifecycle
23. Knowledge Decay
24. Moderation & Review
25. Knowledge Validation
26. Knowledge Integrity
27. Anti-Abuse Strategy
28. Knowledge Score Ethics
29. Architectural Constraints
30. Knowledge Rules
31. Domain Invariants
32. Knowledge Forest Visualization
33. Forest Growth Model
34. Forest Evolution
35. Forest Stages
36. Forest Components
37. User Profile Integration
38. Reading Rooms Integration
39. Books Integration
40. Articles Integration
41. Podcasts Integration
42. AI Integration
43. Knowledge Score Integrations (Cross-Cutting Summary)
44. Achievements Integration
45. Leaderboards Integration
46. Seasons Integration
47. Sword of Knowledge Integration
48. Search Integration
49. Analytics
50. Privacy
51. Security
52. Performance
53. Scalability
54. Future Evolution
55. ADR Candidates
56. Open Questions
57. Architecture Compliance Matrix
58. Review Checklist
59. Definition of Done
60. Appendix

---

## 5. Vision

NIBLAN measures what a reader actually knows, not how long they have been logged in or how many people follow them. Knowledge Score (KS) is the platform's account of a person's accumulated, evidence-backed educational value across every category they engage with — reading, listening, discussing, competing, and creating. The Knowledge Forest is that value made visible: a per-account, per-topic visual map that grows as KS grows, giving every reader a durable, personal record of what they have learned.

## 6. Purpose

This document is the authoritative Tier 6 Module Architecture Specification for the Knowledge Forest module, covering two architectural domains within one physical module (matching the module boundary already established at `NIBLAN-DBA-SPEC-001` Section 26.1): the Knowledge Score system — the business domain governing how educational value is measured, evidenced, categorized, and adjusted — and the Knowledge Forest visualization — the presentation layer that renders accumulated KS as a visual, per-topic forest. It is grounded exclusively in facts already approved in `NIBLAN-DBA-SPEC-001`, `NIBLAN-BE-ARCH-001`, and the sibling module specifications, and — per Section 11 — in a proposed terminology and philosophy layer that this document recommends but does not unilaterally ratify.

## 7. Scope

This document covers: the approved `forest.*`, `knowledge score.*`, `achievements.*`, and `leaderboards.*` schemas (`NIBLAN-DBA-SPEC-001` Section 26) and how the Knowledge Score model maps onto them; the KS lifecycle (award, decay, moderation-driven reduction); knowledge categorization and classification; the Knowledge Forest visual model (growth stages, evolution); and this module's cross-module integration contracts with Books, Articles, Podcasts, Reading Rooms, AI, Achievements, Leaderboards, and Search.

## 8. Out of Scope

This document does not define: content persistence mechanics for Books, Articles, or Podcasts (owned by their respective Tier 6 specifications); identity/credential mechanics (owned by `NIBLAN-AUTH-001`); LLM execution, prompt engineering, or embedding pipelines (owned by `NIBLAN-AI-001` — this document consumes AI classification output, it does not redefine how AI produces it); or concrete infrastructure/transport choices beyond what `NIBLAN-BE-ARCH-001` has already approved. Per the Final Requirements of this document's own Document Request, this document does not duplicate AI, Authentication, Books, or Articles architecture — every fact about those modules is cross-referenced, not restated.

## 9. Business Context

Reader-facing platforms commonly substitute engagement metrics (streaks, follower counts, time-on-app) for evidence of actual learning. NIBLAN's product position is that accumulated, evidenced educational value — not attention or social reach — is the more durable, more trustworthy signal of a reader's growth, and is worth making the platform's central, cross-cutting metric. Knowledge Score exists to make that value legible, comparable (within categories a reader chooses to make visible, Section 21), and durable across a reader's account.

## 10. Audience

This document is written for: backend engineers implementing or extending the `forest`/`knowledge_forest`/`achievements`/`leaderboards` Go module; frontend engineers implementing the profile-facing Knowledge Score display and forest visualization (Sections 32–37); AI Systems Engineers evaluating the classification-assistance capability described in Section 42; Trust & Safety/Moderation reviewing Sections 23–28; and every Tier 6 module owner (Books, Articles, Podcasts, Reading Rooms) whose "Knowledge Score Integration" sections are cross-referenced, not superseded, by this document (Section 43).

---

## 11. Document Generation Notes (Project State & Architecture Conflict Detection)

This section satisfies the Project State Engine (Master Prompt Section 47) and Architecture Conflict Detection (Master Prompt Section 49) requirements and is retained in the published document, consistent with the precedent set in `NIBLAN-RR-001` Section 7.

**Project State Snapshot:** No formal Project State Snapshot was supplied for this generation; this document was produced from the ten supplied source documents (Section 1) plus the Document Request itself. Logged as OQ-01 (Section 56).

### 11.1 The Central Finding

The Document Request states, as settled fact: *"NIBLAN does NOT use an Knowledge Score system,"* *"NIBLAN is not organized around reward-style incentives,"* and *"Knowledge Score (KS) MUST NEVER be represented as a single flat value."* This is checked against `NIBLAN-DBA-SPEC-001` Section 26 (Tier 3, Approved/Frozen), which defines a module explicitly titled **"Knowledge Forest Module (incl. Knowledge Score, Achievements, Leaderboards)"**, whose stated purpose is *"owns the knowledge forest layer end-to-end"* (§26.1, verbatim), backed by an immutable `knowledge_forest.ledger` ledger and a cached, materialized single flat total (`knowledge_forest.knowledge_projection.total_knowledge_score`, `current_milestone`, §26.4.1). The platform Threat & Mitigation Matrix likewise names *"Knowledge Score/knowledge forest cheating (client-forged Knowledge Score awards)"* (`NIBLAN-DBA-SPEC-001` §69) as a named threat.

Per Master Prompt Section 49's Architecture Conflict Detection, this pairing — a Draft document instructing "no Knowledge Score system, not organized around reward-style incentives, and never a flat value" against a Frozen Tier 3 document whose module header literally says "incl. Knowledge Score" and "knowledge forest layer" — must be surfaced, not silently resolved in either direction. It is classified **Major**, not Blocking, for the reason set out in Section 11.3 below: on inspection, the underlying *schema mechanics* are not actually incompatible with the Knowledge Score model the Document Request describes — the conflict is substantially one of terminology, framing, and one genuinely new capability (decay), not a structural contradiction requiring the Frozen schema to be rebuilt.

### 11.2 Reconciliation Strategy

This document adopts **Knowledge Score (KS)** as its terminology throughout, per the Document Request's explicit instruction, for every business-facing, product-facing, and architectural-narrative use. It does **not** rename the underlying approved physical schema objects (`knowledge_forest.ledger`, `knowledge_forest.account_totals`, `knowledge_score_source_type`, the `forest`/`knowledge score`/`achievements`/`leaderboards` schema names themselves) — those remain exactly as `NIBLAN-DBA-SPEC-001` Section 26 defines them, because renaming a Frozen schema is a Tier 3 document change requiring its own migration ADR (`ADR-CANDIDATE-KF-01`, Section 55), which this Tier 6 document cannot unilaterally execute (Master Prompt Section 16). Every table and diagram below that references the underlying ledger names is labeled **"the KS Ledger (`knowledge_forest.ledger`)"** — introducing the business-facing name while keeping the approved physical name fully visible and traceable, so no reader of this document or any sibling document loses the thread between the two.

### 11.3 Why This Is Substantially Reconcilable, Not a Dead End

A close reading of `NIBLAN-DBA-SPEC-001` Section 26.4 shows the existing schema already implements most of what "Knowledge Score" describes, under different labels:

| KS Requirement (Document Request) | Existing Approved Mechanism |
|---|---|
| "Every user owns a Total KS and Category KS; Total KS derived from all category scores" | `knowledge_forest.knowledge_projection.total_knowledge_score` (cached rollup, explicitly documented as "a cache, not a second source of truth," §26.4.1) is the Total; `forest.node_progress` already tracks `knowledge_mastery` (0–100) and `knowledge_score_earned` **per topic node, per account** — a genuine per-category score, not a flat value at the ledger level |
| "Architecture MUST support unlimited future knowledge categories" | `forest.nodes` is an admin-managed, self-referencing hierarchical taxonomy with no closed enum of topics — already unlimited by construction (§26.2, §26.4) |
| "KS MUST NEVER be manually edited except through approved administrative procedures" | `knowledge_score_source_type` already includes `'manual_admin_grant'` (§26.3) as the sole non-activity-driven source, and every insert "MUST originate from an outbox-event-consuming worker, never directly from a user-facing API call" (§26.4) — this **is** the anti-manual-edit, anti-cheat boundary the Document Request asks for |
| "Every reduction MUST be traceable through moderation history" | `knowledge_forest.ledger.amount` "can be negative (revocation, e.g. fraud reversal)" (§26.4) — negative-amount ledger rows are already the approved mechanism for reductions; each is its own auditable row, never an edit to a prior row |
| "Knowledge Score MUST NEVER be transferred or purchased" | No schema mutation path exists for either — `knowledge_forest.ledger.account_id` is immutable per row and there is no `payments.*` reference anywhere in Section 26's schema |

Genuinely new, not currently approved, and reconciled explicitly at point of use throughout this document: **Decay** (Section 23) as a distinct lifecycle concept; a **content-classification** AI capability (Section 42) distinct from the already-approved moderation/safety capabilities in `NIBLAN-AI-001`; a formalized **moderation-review** pipeline gating KS reductions (Section 24); **Seasons** (Section 46, named only as `NIBLAN-DBA-SPEC-001` §26.7 Future Expansion — "seasonal forest resets/prestige mechanics"); and an entirely undefined concept, **"Sword of Knowledge"** (Section 47), which appears nowhere in any of the ten source documents and is not defined by the Document Request itself.

### 11.4 Framing Conflict (Documentation-Level, Not Functional)

Independent of the schema-mechanics reconciliation above, the Document Request's framing that NIBLAN is not organized around reward-style incentives is in direct tonal tension with `NIBLAN-DBA-SPEC-001` Section 26.1's own self-description ("knowledge forest layer") and the Threat Model's "Knowledge Score/knowledge forest cheating" language (§69). This document does not have authority to edit `NIBLAN-DBA-SPEC-001`; it records this as a **recommended documentation update** — retitling Section 26.1's purpose statement and the §69 threat name to Knowledge-Score-consistent language — as part of `ADR-CANDIDATE-KF-01` (Section 55), rather than silently asserting the DBA spec already says something it does not.

---

## 11.5 Content Seasons
Content Seasons are a content-classification layer for creative works and do not alter Knowledge Score, Knowledge Forest growth, achievements, leaderboards, competitions, or Platform Seasons. They support discovery, filters, recommendations, collections, and campaigns.

## 12. Knowledge Philosophy

Per the Document Request and the reconciliation established in Section 11, Knowledge Score is NIBLAN's account of accumulated, evidenced educational value — not a measure of engagement, attention, or social standing. Four philosophical commitments follow directly and govern every section below:

1. **Evidence before award.** No KS adjustment exists without a traceable originating activity (Section 17) — this is architecturally enforced by the existing anti-cheat boundary (Section 11.3: outbox-worker-only writes to the KS Ledger).
2. **Category before total.** A reader's knowledge is inherently multi-shaped — deep in one topic, shallow in another — and the architecture represents that shape (`forest.node_progress`, Section 19) before it collapses it into any single number.
3. **Human judgment before permanent penalty.** A reduction in KS always traces to a verified moderation decision (Section 24), never to an automated or crowd-sourced signal alone.
4. **Visualization reflects, never determines.** The Knowledge Forest (Section 32) is downstream of KS, never upstream — it has no write path back into the KS Ledger.

## 13. Knowledge Score System

Knowledge Score is the single business-domain concept from which Achievements, Leaderboards, and the Knowledge Forest visualization are all derived (Document Request, Core Concept). Architecturally, this means: `achievements.achievements.criteria_config`'s `knowledge_score_threshold` criteria type (`NIBLAN-DBA-SPEC-001` Appendix B, §75.4) is understood as a **KS threshold**; `leaderboards.leaderboards.type = 'knowledge score'` (§26.4) is understood as a **KS leaderboard**; and `forest.trees.knowledge_invested` (§26.4) is understood as **KS invested in a given topic**. None of these column/type names change (Section 11.2); their business meaning is now stated in KS terms throughout this document and should be stated in KS terms in any future product-facing material, per the Document Request's closing instruction that this document becomes the reference other modules cite instead of redefining KS concepts.

```mermaid
flowchart TD
    Sources["Knowledge Sources, §16\n(Books, Articles, Podcasts, Reading Rooms, AI Sessions, Tournaments)"] --> Ledger["KS Ledger (knowledge_forest.ledger), §11.2"]
    Ledger --> Total["Total KS (knowledge_forest.knowledge_projection.total_knowledge_score)"]
    Ledger --> Category["Category KS (forest.node_progress per node), §19"]
    Category --> Total
    Total --> Achievements["Achievements, §44"]
    Total --> Leaderboards["Leaderboards, §45"]
    Category --> Forest["Knowledge Forest Visualization, §32"]
    Total --> Forest
```
*Caption: this is the Overall Knowledge Ecosystem diagram requested for this document (Document Request's Mermaid Diagrams list) — every downstream box is derived from the KS Ledger and Category KS, matching the Document Request's Core Concept statement verbatim ("Achievements, Leaderboards, Seasons and the Knowledge Forest are all derived from Knowledge Score").*

## 14. Knowledge Score Model

Per the Document Request: every account owns a **Total KS** and a set of **Category KS** values; Total KS is derived from Category KS, never stored or edited as an independent flat number.

### 14.1 Approved Mapping

- **Category KS** maps to `forest.node_progress` (`NIBLAN-DBA-SPEC-001` §26.4): one row per `(account_id, node_id)`, carrying `knowledge_score_earned` (the category's accumulated KS) and `knowledge_mastery` (0–100, a normalized derived-display value for that category). `forest.nodes` is the category taxonomy (Section 19).
- **Total KS** maps to `knowledge_forest.knowledge_projection.total_knowledge_score` — already documented as "a cache, not a second source of truth" that "can always be rebuilt by replaying the ledger" (§26.4.1). This satisfies the Document Request's "derived from all category scores" requirement at the architecture level: the total is a computed rollup of ledger activity, never an independently mutable field — the fact that it is also cached for read performance does not make it "a single flat value" in the sense the Document Request is guarding against (an arbitrarily-editable top-line number); it is a fast-path materialization of a derived quantity, exactly as `NIBLAN-BOOKS-001`-style modules already treat every other materialized rollup in the system.
- **KS Ledger** maps to `knowledge_forest.ledger`: immutable, append-only, insert-only via outbox-consuming workers (Section 11.3).

### 14.2 What Is Not Yet Approved

Whether `knowledge_forest.knowledge_projection.total_knowledge_score` should be **computed live as `sum(forest.node_progress.knowledge_score_earned)`** rather than independently accumulated from the same ledger stream is an implementation-level reconciliation question between two already-approved materializations, not a new architectural decision — `[PLACEHOLDER: confirm whether knowledge_forest.knowledge_projection.total_knowledge_score and the sum of forest.node_progress.knowledge_score_earned are guaranteed equal by construction, or may diverge (e.g., a KS-earning activity with no category tag) — not specified in NIBLAN-DBA-SPEC-001 §26]`, logged as OQ-02 (Section 56).

## 15. Knowledge Score Principles

Per the Document Request's required list, restated as architectural principles rather than marketing copy:

| Principle | Architectural Consequence |
|---|---|
| KS is the only primary user metric | No competing top-line metric (a separate "reputation" or "influence" score) is defined anywhere in `NIBLAN-DBA-SPEC-001` — this is consistent with, not contradicted by, current schema |
| KS reflects accumulated educational value | Every KS Ledger row's `source_type` (Section 16) traces to an educational activity, never a UI/engagement action |
| KS is not Knowledge Score, reputation, popularity, or social influence | Section 11's terminology mapping applies the KS label to the same ledger the schema calls `knowledge_forest.ledger`; "not Knowledge Score" is therefore a **framing** commitment (Section 11.4), not a claim that a structurally different mechanism exists |
| KS is independent from follower count | No `knowledge_score_source_type` value derives from `users.*` social-graph activity (`NIBLAN-DBA-SPEC-001` §26.3's enum has no follow/social value) — already true of the approved schema |
| KS is earned only through meaningful educational activities | Enforced by the closed `knowledge_score_source_type` enum (Section 16) — a source not in that enum cannot write to the ledger by construction |
| KS becomes the foundation of user identity across the platform | Architectural implication: Total KS and Category KS are first-class fields on the public-facing profile read model (Section 37), not a buried settings-page statistic |

---

## 16. Knowledge Sources

The Document Request's list of approved sources is checked against the closed `knowledge_score_source_type` enum (`NIBLAN-DBA-SPEC-001` §26.3: `'book_progress'`, `'article_read'`, `'podcast_listen'`, `'ai_session'`, `'tournament'`, `'achievement'` **(deprecated-as-unused — C-003)**, `'manual_admin_grant'`) and the Inter-Module Dependency Matrix's confirmed inbound edges to `forest` (`NIBLAN-BE-ARCH-001` §70.2: Sync-narrow from `users`; Async Outbox-in from `books`, `articles`, `podcasts`, `reading_rooms`, `ai`, `tournaments`).

| Document Request Source | Status | Basis |
|---|---|---|
| Reading Books | **Approved** | `knowledge_score_source_type = 'book_progress'`; `books → forest` Outbox path confirmed (`content.chapter_read` event, `NIBLAN-BE-ARCH-001` §38.2) |
| Reading Articles | **Approved** | `knowledge_score_source_type = 'article_read'`; `articles → forest` Outbox path confirmed in the Dependency Matrix |
| Listening to Podcasts | **Approved** | `knowledge_score_source_type = 'podcast_listen'`; `podcasts → forest` Outbox path confirmed |
| Participating in Reading Rooms | **Dependency path approved; enum value not yet registered** | `reading_rooms → forest` Outbox path is confirmed in the Dependency Matrix, but no `knowledge_score_source_type` value for it exists yet — already logged as `NIBLAN-RR-001` OQ-20 / `ADR-CANDIDATE-RR-07`-adjacent; restated here as OQ-03 (Section 56) |
| Publishing approved educational content | **Not enumerated** | No `knowledge_score_source_type` value corresponds to "authoring," as opposed to "consuming," content; `[PLACEHOLDER: confirm whether author-side KS is in scope for V1]`, logged as OQ-04 |
| Verified performance in approved educational competitions | **Approved** | `knowledge_score_source_type = 'tournament'`; `tournaments → forest` Outbox path confirmed (`competition.tournament_completed` event, `NIBLAN-BE-ARCH-001` §38.2) |
| Seasonal educational competitions | **Not approved — Future** | "Seasons" is named only in `NIBLAN-DBA-SPEC-001` §26.7 Future Expansion; see Section 46 |
| High-quality community contributions | **Not enumerated** | No corresponding `knowledge_score_source_type` value; overlaps conceptually with "Publishing approved educational content," above |
| Future approved educational sources | **Extension point exists** | The enum is closed but extensible via standard schema migration, consistent with every other platform enum's extension pattern (`NIBLAN-DBA-SPEC-001` §9) |

`ai_session` is already an approved source, confirmed by the `ai → forest` Outbox path — this is the schema's own answer to the Document Request's "AI Responsibility" section (Section 42): an AI session can be the *originating activity* whose completion triggers a KS award (e.g., a verified AI-tutored comprehension check), while the AI system itself never computes or awards the amount (Section 42.1), exactly mirroring the existing Books pattern (Section 39).

Per the Document Request's explicit exclusion list (daily login, time online, clicking buttons, random activity, AI usage alone, invitations, unrelated social interactions) — every one of these is already and independently excluded by the closed `knowledge_score_source_type` enum, since none of the seven approved values corresponds to any of them. No architectural change is required to enforce this exclusion; it is already structurally true.

```mermaid
flowchart TD
    Book["Book chapter completed"] -->|book_progress| Ledger["KS Ledger, §11.2"]
    Article["Article read"] -->|article_read| Ledger
    Podcast["Podcast episode listened"] -->|podcast_listen| Ledger
    Tournament["Competition result verified"] -->|tournament| Ledger
    AI["AI session completed, verified"] -->|ai_session| Ledger
    RoomGap["Reading Room participation"] -.->|"source value not yet registered, OQ-03"| Ledger
    Admin["Approved administrative grant"] -->|manual_admin_grant| Ledger
```
*Caption: this is the Knowledge Source Flow diagram requested for this document — solid edges are approved `knowledge_score_source_type` values; the dashed edge marks the one confirmed-dependency-path-but-unregistered-enum-value gap (Section 16 table).*

## 17. Knowledge Evidence

Per the Document Request: every KS adjustment MUST be supported by educational evidence, and MUST NEVER increase without valid evidence. Architecturally, "evidence" is the `source_id` column on the KS Ledger (`knowledge_forest.ledger.source_id`, `NIBLAN-DBA-SPEC-001` §26.4) — a polymorphic, application-validated reference to the triggering entity (a `books.reading_progress` row, an `articles.articles` row, a `tournaments.results` row, etc.). Per the schema's own documented design choice, this reference is intentionally **not** a database-level foreign key ("by design, since the ledger must remain insertable even if a referenced source row is later hard-deleted in another schema," §26.6) — evidence-linking is an application-layer contract, not a database-level constraint, consistent with the polymorphic-reference pattern already used elsewhere in the schema.

### 17.1 Evidence Types (from the Document Request, mapped to approved facts)

| Evidence Type | Approved Basis |
|---|---|
| Completed Reading | `books.reading_progress` reaching a completion threshold, feeding the `content.chapter_read` event (`NIBLAN-BOOKS-001` §25) |
| Reading Progress | Same event, at a finer granularity than full completion — the exact partial-progress KS-award boundary is `[PLACEHOLDER: confirm — the award rule/amount is explicitly the KS module's own not-yet-supplied configuration per NIBLAN-BOOKS-001 §25]`, logged as OQ-05 |
| Reading Session Participation | Reading Rooms source, pending OQ-03's enum registration |
| Published Educational Content | Not yet an approved source (Section 16) |
| Moderator Validation | Section 24's moderation pipeline; the evidentiary basis for any `manual_admin_grant` or reduction-via-negative-amount row |
| Educational Competition Results | `tournaments.results`, feeding the `competition.tournament_completed` event |

### 17.2 Evidence Rules (Architecture Only)

- Every KS Ledger row's `source_id` must resolve, at write time, to a real entity in the producing module — validated by the outbox-consuming worker before insert, not by a database FK (Section 17, above).
- A KS Ledger row with a `source_type` outside the seven approved enum values cannot exist — this is a database-level guarantee (`NIBLAN-DBA-SPEC-001` §26.3's enum constraint), the strongest evidence-integrity mechanism the schema offers.
- Evidence is retained for the life of the KS Ledger row — per `NIBLAN-DBA-SPEC-001` §26's retention rule ("Indefinite... knowledge forest history is product value, not just a log," restated here as "KS history is product value"), evidence is never purged independently of its ledger row.

## 18. Knowledge Events

Per the Document Request: architectural event catalog only — trigger, producer, consumer, purpose — no messaging technology, no implementation.

| Event (Business Name) | Trigger | Producer Module | Consumer Module(s) | Architectural Purpose |
|---|---|---|---|---|
| Knowledge Awarded | A verified educational activity completes (Section 16) | Books / Articles / Podcasts / Reading Rooms / AI / Tournaments (via their own Outbox events, e.g. `content.chapter_read`) | Knowledge Forest (KS Ledger insert) | Originates a new, evidenced KS Ledger row |
| Knowledge Reduced | A moderation decision confirms a reduction (Section 24) | Knowledge Forest (moderation-triggered) | Notifications | Records a negative-amount KS Ledger row, always traceable to a moderation decision (Section 24) |
| Knowledge Classified | Content or activity is tagged to a Knowledge Category | AI (classification-assist, Section 42) or Admin (manual override) | Knowledge Forest, Search | Associates a `source_id` with a `forest.nodes` category, enabling Category KS attribution |
| Knowledge Reviewed | A moderator opens a flagged KS-relevant item for review | Moderation queue (Section 24) | Knowledge Forest | Marks an item as under review, gating any pending reduction |
| Knowledge Validated | A moderator confirms an activity's evidentiary basis is sound | Moderation queue | Knowledge Forest | Closes a review with no adjustment, or confirms an award/reduction is warranted |
| Knowledge Decayed | The decay policy identifies a long-inactive account/category (Section 23) | Knowledge Forest (scheduled process) | Notifications | Records a negative-amount KS Ledger row attributable to inactivity, distinct from moderation-driven reduction |
| Knowledge Restored | A prior reduction is reversed on appeal or correction | Moderation queue | Knowledge Forest, Notifications | Records a new, offsetting positive-amount row — never an edit to the original reduction row (append-only, Section 11.3) |

Per the Document Request's explicit instruction, this catalog names event categories and their architectural purpose only; it does not assign concrete `event_type` string values or messaging-technology detail, consistent with `NIBLAN-BE-ARCH-001` §38.2's own registration process (a real event_type name is assigned only when a PR formally adds it to that authoritative catalog — none of the seven events above exists in that catalog yet, logged as OQ-06, Section 56).

---

## 19. Knowledge Categories

Knowledge Categories map to `forest.nodes` (`NIBLAN-DBA-SPEC-001` §26.2, §26.4): *"Hierarchical topic taxonomy: `id`, `parent_node_id` (self-FK, nullable), `name`, `slug`, `description`. Effectively a curated content taxonomy, edited by Admin, read by all content modules for tagging."* This is already, by construction, an unlimited, hierarchical, admin-extensible category system — the Document Request's "architecture MUST support unlimited future knowledge categories" is satisfied by the existing schema without modification.

### 19.1 Example Categories (Illustrative, Admin-Managed Content, Not Schema)

The Document Request names: Programming, Technology, Artificial Intelligence, Cybersecurity, Psychology, History, Philosophy, Literature, Business, Economics, Medicine, Religion, Languages, Science. These are `forest.nodes` **rows**, not enum values or schema objects — per `NIBLAN-DBA-SPEC-001` §26.4, they are Admin-authored content, not fixed at the architecture level. This document does not assert that these fourteen rows currently exist; it notes only that the schema supports them being created without any schema change (`[PLACEHOLDER: confirm current forest.nodes seed data / taxonomy — not specified in NIBLAN-DBA-SPEC-001]`, logged as OQ-07, Section 56).

### 19.2 Category KS

Every `(account_id, node_id)` pair may have a `forest.node_progress` row carrying `knowledge_score_earned` (Category KS, Section 14.1) and `knowledge_mastery` (0–100, a normalized display value). Because `forest.nodes` is hierarchical (self-referencing `parent_node_id`), a category's KS can in principle be viewed at multiple knowledge milestones of the taxonomy (e.g., "Technology" as a parent of "Programming" and "Cybersecurity") — whether `forest.node_progress` rows aggregate upward automatically (a parent node's displayed KS summing its children) or are tracked independently per node is `[PLACEHOLDER: confirm hierarchical aggregation behavior — not specified in NIBLAN-DBA-SPEC-001 §26]`, logged as OQ-08 (Section 56).

## 20. Knowledge Classification

Classification is the act of associating a `source_id` (Section 17) with one or more `forest.nodes` categories, enabling the Category KS attribution in Section 19.2. Per the Document Request's AI Responsibility section, this document's disposition is set precisely in Section 42; this section covers the classification act itself, independent of who/what performs it.

```mermaid
flowchart TD
    Activity["Educational activity completes, §16"] --> Candidate["Candidate source_id + content metadata"]
    Candidate --> Classify{"Classification mechanism"}
    Classify -- AI-assisted, §42 --> AIRec["AI produces a recommended forest.nodes tag"]
    Classify -- Manual/Admin --> AdminTag["Admin assigns forest.nodes tag directly"]
    AIRec --> Review["Reviewable / overrideable by platform, §42"]
    Review --> Final["Final category assignment"]
    AdminTag --> Final
    Final --> Award["KS Ledger row attributed to category, §19.2"]
```
*Caption: this is the Knowledge Classification Flow diagram requested for this document.*

Per the Document Request: *"The architecture MUST support future non-AI classification mechanisms without changing the Knowledge Score model."* This is already true by construction — classification determines which `forest.nodes` row a `source_id` is tagged to; the KS Ledger and `forest.node_progress` schema (Section 14) has no dependency on *how* that tag was produced, only that it exists. Swapping the classification mechanism (AI-assisted today, a different mechanism in the future) changes nothing about Sections 14, 16, or 17.

## 21. Knowledge Ownership

Per the Document Request: users own their accumulated KS; it is visible, shareable, comparable, and searchable where permitted; it cannot be transferred, merged, or versioned.

- **Visible / Shareable:** Total KS and Category KS are read-model fields on the public profile (Section 37) — no schema change required, since `knowledge_forest.account_totals` and `forest.node_progress` are already account-scoped, readable rows.
- **Comparable:** via Leaderboards (Section 45), which already rank accounts by `knowledge score` per `leaderboards.leaderboards.type = 'knowledge score'` (understood as KS type, Section 13).
- **Searchable where permitted:** no `forest`/`knowledge score`/`achievements`/`leaderboards` → `search` Outbox or Read path is approved anywhere in `NIBLAN-BE-ARCH-001` §70.2's Dependency Matrix (the `content.chapter_read` event feeds `search` directly from `books`, not via `forest`) — "searchable" KS is therefore **not currently an approved integration path**; see Section 48.
- **Non-transferable / non-mergeable:** already structurally true — every `knowledge_forest.ledger` row's `account_id` is set at insert and never updated (append-only, Section 11.3); there is no operation in the schema that reassigns or combines ledger rows across accounts.
- **No versioning:** the KS Ledger's append-only design (Section 11.3) means there is no "version" of a KS value to track — each row is a permanent, individually-dated fact; the *current* Total/Category KS is always the live sum, not a versioned snapshot (Leaderboard period snapshots, Section 45, are a distinct, derived concept).

## 22. Knowledge Lifecycle

Per the Document Request: KS may increase; KS may decay; KS may decrease due to long-term inactivity, verified moderation decisions, confirmed low-quality content, repeated poor competition performance, or official disciplinary action. Community reports alone MUST NEVER reduce KS.

```mermaid
stateDiagram-v2
    [*] --> NoActivity : Account created, zero KS
    NoActivity --> Accumulating : First evidenced award, §16
    Accumulating --> Accumulating : Additional evidenced awards
    Accumulating --> UnderReview : Report filed or automated flag, §24
    UnderReview --> Accumulating : Reviewed, no adjustment warranted
    UnderReview --> Reduced : Moderation decision confirms reduction, §24
    Reduced --> Accumulating : Further awards continue
    Accumulating --> Decaying : Long-term inactivity threshold reached, §23
    Decaying --> Accumulating : Activity resumes
    Reduced --> Restored : Appeal/correction confirmed, §18
    Restored --> Accumulating : Continues normally
```
*Caption: this is the Knowledge Score (KS) Lifecycle diagram requested for this document. The `UnderReview` state is the architectural embodiment of the Document Request's mandatory flow — "Report → Moderator Review → Decision → Knowledge Adjustment (optional)" — no path from `Accumulating` to `Reduced` bypasses `UnderReview`.*

---

## 23. Knowledge Decay

**Not yet approved as current architecture** — decay is named only in the Document Request, with no corresponding mechanism in `NIBLAN-DBA-SPEC-001` §26. It is, however, substantially reconcilable with existing infrastructure (Section 11.3): negative-amount rows are already an approved KS Ledger pattern (used today for "revocation, e.g. fraud reversal," §26.4). This section proposes decay as a **second, distinct use of that same existing mechanism** — pending `ADR-CANDIDATE-KF-02` (Section 55) to register a new `knowledge_score_source_type` value (e.g., `decay_inactivity`) rather than overloading the existing revocation semantics.

```mermaid
flowchart TD
    Scheduler["Scheduled decay evaluation, cadence TBD"] --> Check{"Account/category inactive beyond threshold?"}
    Check -- No --> NoOp["No adjustment"]
    Check -- Yes --> Compute["Compute proposed decay amount — algorithm not defined here, Document Request: 'Do NOT invent scoring algorithms'"]
    Compute --> Insert["INSERT negative-amount row, KS Ledger, source_type = decay_inactivity (proposed)"]
    Insert --> Notify["Knowledge Decayed event, §18"]
```
*Caption: this is the Knowledge Decay Lifecycle diagram requested for this document. Per the Document Request's explicit instruction not to invent scoring algorithms, the decay amount/threshold computation is deliberately left as an unspecified box — this document defines only that decay is architecturally a scheduled, evidence-adjacent (inactivity-duration-based) negative ledger entry, not what number it produces.*

### 23.1 Decay Rules (Architecture Only)

- Decay is **not** moderation-driven (Section 24) — it requires no human review per instance, since it is a policy-driven, not a judgment-driven, adjustment. It is nonetheless fully traceable (every decay row is a normal KS Ledger row with its own `source_type`, satisfying the Document Request's "every reduction MUST be traceable" rule).
- Decay never reduces a category or total below zero — `[PLACEHOLDER: confirm floor behavior — not specified]`, logged as OQ-09 (Section 56).
- Whether decay applies to Category KS, Total KS, or both independently is `[PLACEHOLDER: confirm — not specified]`, logged as OQ-10.
- Per the Document Request's "Recovery After Inactivity" concept (Forest Growth Model, Section 33), a resumed-activity account is not automatically restored to its pre-decay value — new awards simply continue accumulating forward (Section 22's `Decaying → Accumulating` transition), consistent with the append-only, no-versioning principle (Section 21).

## 24. Moderation & Review

Per the Document Request: community reports alone MUST NEVER reduce KS; reports MUST be reviewed; only approved moderation decisions may affect KS. This directly parallels a gap already identified in `NIBLAN-RR-001` Section 22.1: no formal report/flag queue or escalation tier is currently approved anywhere in `NIBLAN-DBA-SPEC-001` or `NIBLAN-BE-ARCH-001` (that document logged this as `ADR-CANDIDATE-RR-06`). This document does not duplicate that finding by inventing a competing moderation subsystem — it names the same gap from the Knowledge Score side and defers to the same resolution path.

```mermaid
flowchart TD
    Report["Community report filed"] --> Queue["Moderator review queue — mechanism per ADR-CANDIDATE-RR-06 / KF equivalent"]
    Queue --> Decision{"Moderator decision"}
    Decision -- Dismiss, no basis --> Close["Close, no KS adjustment"]
    Decision -- Confirmed low-quality/violation --> Adjust["Knowledge Adjustment — negative-amount KS Ledger row"]
    Decision -- Requires evidence review --> Evidence["Cross-check against source_id evidence, §17"]
    Evidence --> Decision
```
*Caption: this is the Moderation Review Flow diagram requested for this document, and is the direct architectural expression of the Document Request's mandatory rule: "Report → Moderator Review → Decision → Knowledge Adjustment (optional)." No arrow connects `Report` directly to `Adjust`.*

### 24.1 What Triggers Review

Per the Document Request's list: long-term inactivity is handled separately as Decay (Section 23), not as a moderation trigger. Moderation-triggered review covers: confirmed low-quality educational content, repeated poor performance in knowledge competitions, and official disciplinary actions. The concrete queueing/escalation infrastructure for this is `[PLACEHOLDER: confirm moderation queue mechanism — this document defers to the same open item logged in NIBLAN-RR-001 §22.1 / ADR-CANDIDATE-RR-06, rather than proposing a second, competing mechanism]`, logged as OQ-11 (Section 56).

## 25. Knowledge Validation

Validation is the moderator action that confirms an activity's evidentiary basis is sound (the "Knowledge Validated" event, Section 18) — distinct from Classification (Section 20, which assigns a category) and from Review (Section 24, which evaluates a report). Validation may occur proactively (spot-checking high-value awards, e.g. `manual_admin_grant` or large `tournament` awards) or reactively (as part of a Section 24 review).

```mermaid
flowchart TD
    Trigger{"Validation trigger"}
    Trigger -- Proactive spot-check --> Sample["Sample high-value KS Ledger rows"]
    Trigger -- Reactive, part of §24 review --> Flagged["Flagged row under review"]
    Sample --> Check["Cross-check source_id against producing module's own record"]
    Flagged --> Check
    Check -- Evidence sound --> Validated["Knowledge Validated event, §18 — no adjustment"]
    Check -- Evidence unsound --> ToModeration["Route to Moderation & Review, §24"]
```
*Caption: this is the Knowledge Validation Flow diagram requested for this document.*

## 26. Knowledge Integrity

Knowledge Integrity is the aggregate property that every KS Ledger row is (a) evidence-backed (Section 17), (b) correctly categorized (Section 19–20), and (c) free of unauthorized manual manipulation (Section 11.3's anti-cheat boundary). It is not a separate schema concept — it is the name for the combined guarantee that Sections 17, 20, and 27 already provide architecturally, restated here as its own chapter per the Document Request's outline.

| Integrity Guarantee | Mechanism |
|---|---|
| No award without evidence | `source_id` requirement, Section 17 |
| No award from an unapproved source | Closed `knowledge_score_source_type` enum, Section 16 |
| Reject deprecated 'achievement' source | Application-layer validation rule: any write attempting `source_type = 'achievement'` is rejected with error code `KS_ERR_DEPRECATED_SOURCE`. See C-003. |
| No client-forged award | Outbox-worker-only write boundary, Section 11.3, `NIBLAN-DBA-SPEC-001` §69's named threat mitigation |
| No silent edit of a past award | Append-only ledger, no `UPDATE`/`DELETE` path, Section 11.3 |
| No reduction without review | Section 24's mandatory Report → Review → Decision flow |

---

## 27. Anti-Abuse Strategy

Extends `NIBLAN-DBA-SPEC-001` §69's already-approved threat mitigation ("Knowledge Score/knowledge forest cheating (client-forged Knowledge Score awards)... `knowledge_forest.ledger` is only ever written by trusted outbox-consuming workers, never directly from a client-facing API") with the additional abuse vectors implied by the Document Request's evidence and ethics requirements.

| Abuse Vector | Mitigation |
|---|---|
| Client-forged award (already approved) | Outbox-worker-only write boundary, `NIBLAN-DBA-SPEC-001` §69 |
| Evidence spoofing (fabricated `source_id`) | Application-layer validation against the producing module's own record before insert (Section 17) |
| Report brigading to force a reduction | Section 24's mandatory human-review gate — no automated report-count threshold alone triggers an adjustment |
| Competition/tournament result manipulation | Owned by `tournaments.*`'s own integrity mechanism (out of this document's scope, Section 8) — this document only consumes a `competition.tournament_completed` event already assumed verified by its producing module |
| AI-assisted classification manipulation (gaming category tags to farm a leaderboard) | Section 42's mandatory reviewable/overrideable requirement — no classification is final without platform review capability |

## 28. Knowledge Score Ethics

Per the Document Request's required list — fairness, transparency, human review for penalties, resistance to manipulation, equal opportunity, educational integrity, community trust, long-term credibility — restated as architectural commitments, each tied to a mechanism already defined above rather than left as unsupported aspiration:

| Ethical Principle | Architectural Mechanism |
|---|---|
| Fairness | Closed, published `knowledge_score_source_type` enum (Section 16) — every account earns KS through the same defined source set, no hidden or account-specific source |
| Transparency | Every KS Ledger row carries a `reason` field (`varchar(200)`, `NIBLAN-DBA-SPEC-001` §26.4) — a human-readable basis for support tooling and, where a reader-facing history view is built, for the reader themselves |
| Human review for penalties | Section 24's mandatory Report → Review → Decision flow; no automated penalty path exists |
| Resistance to manipulation | Section 27's anti-abuse strategy |
| Equal opportunity | The `knowledge_score_source_type` enum applies identically to every account; no plan-tier or payment gate on KS-earning sources appears anywhere in `NIBLAN-DBA-SPEC-001` §26 or §63's `payments.plans.features` catalog (Section 29 confirms this explicitly) |
| Educational integrity | Section 17's evidence requirement; Section 25's validation process |
| Community trust | Section 21's ownership model (visible, comparable, non-transferable) |
| Long-term credibility | Section 11.3's append-only, non-editable ledger — KS history cannot be silently rewritten, including by the platform itself |

## 29. Architectural Constraints

Per the Document Request's required list, each checked against approved schema fact rather than merely asserted:

| Constraint | Status |
|---|---|
| KS MUST NOT be manually edited except through approved administrative procedures | **Approved.** `manual_admin_grant` is the sole non-activity source_type (§26.3); no `UPDATE` path to any award row exists (Section 11.3) |
| KS MUST NEVER be transferred between users | **Approved.** No cross-account mutation path exists (Section 21) |
| KS MUST NEVER be purchased | **Approved.** No `payments.*` reference exists anywhere in `NIBLAN-DBA-SPEC-001` §26; confirmed no sanctioned `forest`/`knowledge score` ↔ `payments` dependency in `NIBLAN-BE-ARCH-001` §70.2 |
| KS MUST NEVER depend on social popularity | **Approved.** No `knowledge_score_source_type` value derives from `users.*` social-graph state (Section 15) |
| KS MUST always be backed by educational evidence | **Approved,** subject to Section 17's `source_id` application-layer (not DB-FK) enforcement caveat |
| Every reduction MUST be traceable through moderation history | **Approved for moderation-driven reductions** (Section 24); **proposed, not yet approved,** for decay-driven reductions (Section 23), which are policy-driven rather than moderation-driven and are traceable via `source_type` rather than a moderation-decision record |
| Every increase MUST be traceable through verified educational activity | **Approved.** Section 17 |

## 30. Knowledge Rules

Consolidated, numbered restatement of the binding rules established across Sections 16–29, for quick implementer reference:

1. A KS Ledger row's `source_type` must be one of the approved `knowledge_score_source_type` enum values (Section 16).
2. A KS Ledger row must carry a resolvable `source_id` except where `source_type = 'manual_admin_grant'` (Section 17).
3. No KS Ledger row is ever updated or deleted after insert; corrections are new, offsetting rows (Section 11.3, Section 22).
4. A reduction (`amount < 0`) requires either a confirmed moderation decision (Section 24) or a decay-policy determination (Section 23) — never a raw report count.
5. Category KS (`forest.node_progress`) and Total KS (`knowledge_forest.account_totals`) must remain mutually consistent per Section 14.2's open reconciliation question.
6. Classification (Section 20) may be AI-assisted but is always platform-reviewable and overrideable (Section 42).
7. No KS-earning source_type may be gated by subscription plan or payment (Section 29).

## 31. Domain Invariants

Restated in the Ubiquitous-Language/invariant style established by `NIBLAN-RR-001` Section 15 (Domain Invariants), for the Knowledge Score domain:

- **Ledger Immutability Invariant:** once inserted, a KS Ledger row's `account_id`, `amount`, `source_type`, and `source_id` never change (Section 11.3).
- **Evidence Invariant:** a KS Ledger row's existence implies a resolvable `source_id` (Section 17), except for the single `manual_admin_grant` exception (Section 30, Rule 2).
- **Non-Negative Floor Invariant (Proposed, Not Yet Approved):** whether Total KS or Category KS may go negative as a result of decay/reduction is `[PLACEHOLDER: confirm — not specified]`, restated from OQ-09 (Section 56).
- **Human-Gated Reduction Invariant:** a moderation-driven reduction is always preceded by a `Knowledge Reviewed`/`Knowledge Validated` event pair (Section 18, Section 24) — never a direct `Knowledge Reduced` event with no prior review.
- **Category Non-Transfer Invariant:** a `forest.node_progress` row's `(account_id, node_id)` pair is immutable — no operation reassigns accumulated category progress from one account or one node to another (Section 21).

---

## 32. Knowledge Forest Visualization

Per the Document Request: the forest is a visualization layer only — it evolves from Total KS, knowledge distribution, category diversity, long-term consistency, and seasonal achievements, and it never affects KS. This maps directly onto `forest.trees` (`NIBLAN-DBA-SPEC-001` §26.4): one tree per `(account_id, topic_node_id)`, with `growth_stage` and `knowledge_invested` (Category KS invested in that topic, Section 19.2) stored per row.

```mermaid
flowchart LR
    KS["Category KS, forest.node_progress, §19.2"] -->|"read-only, one-directional"| Render["Forest Rendering (frontend, §37)"]
    KS -->|"read-only, one-directional"| TreeState["forest.trees.growth_stage / knowledge_invested"]
    TreeState --> Render
    Render -.->|"NO write path back"| KS
```
*Caption: the dashed, crossed-out-style arrow makes explicit the Document Request's rule that "the forest MUST NOT directly affect Knowledge Score (KS)" — there is no approved or proposed mutation path from the visualization layer back into the KS Ledger or `forest.node_progress`.*

## 33. Forest Growth Model

Per the Document Request's required list — Growth Stages, Growth Triggers, Tree Diversity, Forest Density, Branch Expansion, Category Representation, Seasonal Appearance, Recovery After Inactivity — architectural principles only, no formulas.

| Concept | Architectural Basis |
|---|---|
| Growth Stages | **Approved.** `forest_growth_stage` enum: `seed`, `sprout`, `sapling`, `tree`, `ancient_tree` (`NIBLAN-DBA-SPEC-001` §26.3) — exactly five stages, already ratified |
| Growth Triggers | A tree's `growth_stage` is "derived from `knowledge_invested`, but stored (not computed on read) for fast map rendering" (§26.4) — i.e., Category KS crossing a stage threshold is the trigger; the specific thresholds are `[PLACEHOLDER: confirm — not specified, and per the Document Request, not to be invented as a formula here]` |
| Tree Diversity | One tree per `(account_id, topic_node_id)` (`uq_trees_account_topic`, §26.4) — an account's forest is inherently as diverse as the categories it has earned Category KS in |
| Forest Density | A read-model concept (how many trees an account has planted) derived from counting `forest.trees` rows — no dedicated density field or algorithm is approved |
| Branch Expansion | Not an approved schema concept — `forest.trees` has no sub-tree/branch structure; this is `[PLACEHOLDER: confirm whether "branches" map to forest.nodes' own hierarchy (parent/child nodes) or are a purely visual embellishment with no data backing]`, logged as OQ-12 (Section 56) |
| Category Representation | Each `forest.nodes` category an account has any `node_progress` in corresponds to exactly one potential tree (Section 19) |
| Seasonal Appearance | Not approved — depends entirely on the Future/unapproved Seasons concept (Section 46) |
| Recovery After Inactivity | A `Decaying → Accumulating` transition (Section 22) does not reset `forest.trees.growth_stage` to `'seed'` — growth is monotonic with respect to cumulative `knowledge_invested` unless a decay-driven reduction (Section 23) actually lowers `knowledge_invested` below a stage's threshold, in which case `[PLACEHOLDER: confirm whether growth_stage can regress — not specified]`, logged as OQ-13 |

```mermaid
flowchart TD
    Award["Category KS award, §19.2"] --> Invested["forest.trees.knowledge_invested increases"]
    Invested --> Threshold{"Crosses next growth_stage threshold?"}
    Threshold -- No --> Same["growth_stage unchanged"]
    Threshold -- Yes --> Advance["growth_stage advances: seed → sprout → sapling → tree → ancient_tree"]
    Advance --> Render["Forest Rendering updates, §32"]
```
*Caption: this is the Forest Growth Flow diagram requested for this document.*

## 34. Forest Evolution

Per the Document Request, this chapter restates Section 33's concepts at the whole-forest (not single-tree) level: as an account accumulates Category KS across more categories (Section 19), its forest's overall visual maturity is the aggregate of its individual trees' `growth_stage` values (Section 33) — no separate "forest-level" schema field exists beyond the per-tree `forest.trees` rows themselves. Long-term consistency (sustained activity over time, as opposed to a single burst of KS) is not separately tracked by any approved column; if the Document Request's "long-term consistency" criterion is meant to independently affect visual presentation (beyond what `knowledge_invested`/`growth_stage` already capture), that is `[PLACEHOLDER: confirm — not specified]`, logged as OQ-14 (Section 56).

## 35. Forest Stages

Restated directly from the approved enum (Section 33) as its own reference chapter per the Document Request's outline:

| Stage | Enum Value | Position |
|---|---|---|
| Seed | `seed` | Initial state, `forest.trees` default (`NIBLAN-DBA-SPEC-001` §26.4) |
| Sprout | `sprout` | First growth threshold |
| Sapling | `sapling` | Intermediate growth |
| Tree | `tree` | Established growth |
| Ancient Tree | `ancient_tree` | Maximum defined growth stage |

No stage beyond `ancient_tree` is defined in the approved enum; whether a maxed-out tree has any further visual distinction (e.g., a "prestige" variant tied to the Future Expansion note on "prestige mechanics," `NIBLAN-DBA-SPEC-001` §26.7) is Future, not current (Section 54).

## 36. Forest Components

The visual forest's constituent parts, mapped to schema:

| Component | Schema Basis |
|---|---|
| Tree | `forest.trees` row — one per `(account_id, topic_node_id)` |
| Topic / Category Label | `forest.nodes.name` (the category the tree represents) |
| Growth Stage Visual | `forest.trees.growth_stage` (Section 35) |
| Forest (the whole map) | The full set of an account's `forest.trees` rows — not itself a persisted aggregate row, purely a read-model composition |
| Category KS Indicator (per tree) | `forest.trees.knowledge_invested` / `forest.node_progress.knowledge_mastery` |

## 37. User Profile Integration

Per Section 21's ownership model, Total KS, Category KS, and the Knowledge Forest are first-class profile read-model fields — this parallels, and is cross-referenced to, `NIBLAN-FE-ARCH-001`'s profile-facing rendering responsibilities without duplicating that document's frontend architecture (Section 8's Out of Scope).

```mermaid
sequenceDiagram
    autonumber
    actor Viewer
    participant FE as Frontend Profile Page
    participant API as Backend (forest module)
    participant KnowledgeProjection as knowledge_forest.knowledge_projection
    participant NodeProg as forest.node_progress
    participant Trees as forest.trees

    Viewer->>FE: View account profile
    FE->>API: GET account KS summary
    API->>KnowledgeProjection: Read total_knowledge_score, current_milestone
    API->>NodeProg: Read per-category knowledge_score_earned, knowledge_mastery
    API->>Trees: Read growth_stage per tree
    API-->>FE: Total KS, Category KS breakdown, Forest state
    FE-->>Viewer: Render profile: Total KS, top categories, forest visualization
```
*Caption: this is the User Profile Integration diagram requested for this document. Concrete endpoint paths are `[PLACEHOLDER: confirm — pending a Tier 7 API Reference]`, consistent with the same class of gap already logged in every prior Tier 6 document (e.g., `NIBLAN-RR-001` OQ-22).*

---

## 38. Reading Rooms Integration

Per Section 16's finding: the `reading_rooms → forest` Outbox dependency path is approved in `NIBLAN-BE-ARCH-001` §70.2, but no `knowledge_score_source_type` enum value for it is registered yet, and `NIBLAN-RR-001` §28.1 already proposed a candidate event (`reading_reading_rooms.session_participated`) pending the same catalog-registration gap this document independently confirms. This document does not compete with that proposal; it adopts it.

```mermaid
flowchart LR
    Session["reading_rooms.sessions concludes, NIBLAN-RR-001 §16"] --> Outbox["Outbox event, name pending registration"]
    Outbox --> Worker["Forest/KS Worker"]
    Worker --> Ledger["INSERT KS Ledger row, source_type = TBD (proposed: reading_room_participation)"]
```
*Caption: this is the Reading Room → Knowledge Score (KS) diagram requested for this document, consistent with `NIBLAN-RR-001` §28's existing finding.*

## 39. Books Integration

Reproduced in substance from `NIBLAN-BOOKS-001` §25, restated in KS terms per Section 11.2's mapping, not duplicated as competing architecture (Section 8):

```mermaid
sequenceDiagram
    participant RP as books.reading_progress
    participant OB as shared.outbox_events
    participant W as Forest/KS Worker
    participant Ledger as KS Ledger (knowledge_forest.ledger)

    RP->>OB: content.chapter_read written in same transaction
    OB->>W: Relay publishes to niblan:content:content.chapter_read
    W->>Ledger: INSERT (source_type='book_progress', source_id=book_id)
    Note over Ledger: Award amount is the KS module's own\nnot-yet-supplied configuration
```
*Caption: this is the Reading → Knowledge Score (KS) diagram requested for this document, reproduced from `NIBLAN-BOOKS-001` §25 with the KS Ledger label applied per Section 11.2.*

## 40. Articles Integration

By the same confirmed Dependency Matrix path (`articles → forest`, Section 16) and the same `article_read` enum value, applying the identical pattern established in Section 39:

```mermaid
sequenceDiagram
    participant Art as articles.articles (read completion)
    participant OB as shared.outbox_events
    participant W as Forest/KS Worker
    participant Ledger as KS Ledger (knowledge_forest.ledger)

    Art->>OB: content.article_read event (naming pending NIBLAN-BE-ARCH-001 §38.2 registration)
    OB->>W: Relay publishes
    W->>Ledger: INSERT (source_type='article_read', source_id=article_id)
```
*Caption: this is the Article → Knowledge Score (KS) diagram requested for this document. No `content.article_read` event currently appears in `NIBLAN-BE-ARCH-001` §38.2's authoritative Event Catalog (only `article.published` is listed, producer `articles`, consumers `search`/`notifications`) — this is a registration gap of the same kind already found for Reading Rooms (Section 38), logged as OQ-15 (Section 56).*

## 41. Podcasts Integration

No Tier 6 Podcasts module specification (`NIBLAN-PODCASTS-001`) was supplied among this document's source materials — per Section 8's Out of Scope, this document does not define Podcasts' own architecture. What is confirmed from the Dependency Matrix and the `knowledge_score_source_type` enum (Section 16) is the integration contract's existence: a `podcasts → forest` Outbox path is approved, and `'podcast_listen'` is an approved source type. The triggering event's exact name and completion threshold (equivalent to Books' `content.chapter_read`) is `[PLACEHOLDER: confirm — pending NIBLAN-PODCASTS-001, not supplied to this generation]`, logged as OQ-16 (Section 56).

## 42. AI Integration

Per the Document Request's AI Responsibility section: AI MUST NOT create KS; AI MUST only classify knowledge, determine category/tag, assist moderation, and assist evaluation; AI classification recommendations MUST be reviewable and overrideable; the architecture MUST support future non-AI classification without changing the KS model. Checked against `NIBLAN-AI-001`:

### 42.1 What Is Approved

`NIBLAN-AI-001` §59 approves input/output **moderation** (toxicity, PII, prompt-injection detection) as a mandatory AI Gateway capability, and confirms — matching the Document Request's mandate exactly — that flagged/removed AI-generated content "goes through the same Admin moderation queue as other content" (`NIBLAN-AI-001` §59, citing `NIBLAN-DBA-SPEC-001` §31). This satisfies "AI MUST assist moderation" without any new capability being introduced. The `ai → forest` Outbox path (Section 16) and the `'ai_session'` source type confirm AI-triggered activity can be a KS evidence source (Section 17), with the amount/award rule owned by the KS module, never by AI (Section 42.2) — mirroring the identical Books pattern (Section 39).

### 42.2 What Is Not Yet Approved

**Content/topic classification** (assigning a `forest.nodes` category tag to a piece of content or activity, Section 20) is **not** one of `NIBLAN-AI-001`'s currently-approved capabilities — that document's Section 59 Moderation covers safety classification (toxicity/PII/injection), not topical classification. No AI capability registry row in `NIBLAN-AI-001` names "topic classification" or "knowledge categorization" as an approved capability. This is classified Major (a genuine, not-yet-closed gap between what this document needs and what `NIBLAN-AI-001` currently approves) and recommended as `ADR-CANDIDATE-KF-03` (Section 55) — proposing a new AI capability registry row in `NIBLAN-AI-001`, following the same pattern as its existing `ADR-AI-006` (moderation provider, currently a Placeholder there too). This document does not invent that capability's provider or implementation (Section 8's Out of Scope; Master Prompt Section 21A's Technology Decision Governance) — it states only the requirement: AI-produced category recommendations must be reviewable and overrideable (Section 20's diagram already reflects this), consistent with `NIBLAN-AI-001` AP-8's existing platform-wide principle ("Safety Before Capability... Neither is optional per-capability").

## 43. Knowledge Score Integrations (Cross-Cutting Summary)

This section consolidates Sections 38–42 and Sections 44–48 into the two diagrams the Document Request separately lists (User Knowledge Journey; Educational Competitions → KS), rather than scattering them into chapters the Document Request's own outline does not name as distinct integration sections (Tournaments has no dedicated "Integration" chapter in the requested outline, unlike Books/Articles/Podcasts/Reading Rooms/AI).

```mermaid
flowchart TD
    Reader["Reader account"] --> Book["Reads a book, §39"]
    Reader --> Article["Reads an article, §40"]
    Reader --> Podcast["Listens to a podcast, §41"]
    Reader --> Room["Joins a Reading Room, §38"]
    Reader --> AISession["Completes a verified AI session, §42"]
    Book --> Ledger["KS Ledger entries accumulate"]
    Article --> Ledger
    Podcast --> Ledger
    Room --> Ledger
    AISession --> Ledger
    Ledger --> CategoryKS["Category KS grows per topic, §19"]
    CategoryKS --> Forest["Forest visibly grows, §32"]
    CategoryKS --> TotalKS["Total KS rises, §14"]
    TotalKS --> Achievements["Achievements unlock, §44"]
    TotalKS --> Leaderboard["Leaderboard rank improves, §45"]
```
*Caption: this is the User Knowledge Journey diagram requested for this document.*

```mermaid
sequenceDiagram
    participant Tourn as tournaments.results
    participant OB as shared.outbox_events
    participant W as Forest/KS Worker
    participant Ledger as KS Ledger (knowledge_forest.ledger)

    Tourn->>OB: competition.tournament_completed (winner_account_id)
    OB->>W: Relay publishes
    W->>Ledger: INSERT (source_type='tournament', source_id=tournament_id)
    Note over Ledger: Verified result is the evidentiary basis, §17
```
*Caption: this is the Educational Competitions → Knowledge Score (KS) diagram requested for this document, grounded in the confirmed `competition.tournament_completed` event (`NIBLAN-BE-ARCH-001` §38.2) and the approved `'tournament'` source type.*

---

## 44. Achievements Integration

`achievements.achievements`/`achievements.account_achievements` (`NIBLAN-DBA-SPEC-001` §26.4) are owned by the same physical module as the KS Ledger (Section 13) — this is an intra-module relationship, not a cross-module integration. `criteria_type = 'knowledge_score_threshold'` is understood, per Section 13's mapping, as a **KS threshold** achievement; `criteria_config` for it is `{"threshold": integer}` (Appendix B, `NIBLAN-DBA-SPEC-001` §75.4) — an integer floor against Total KS (or, per OQ-08's open hierarchical-aggregation question, possibly a specific Category KS, which `criteria_config` does not currently distinguish).

**Resolved Policy (NIBLAN-ACH-001 §10.1):** Achievement unlocks do **not** feed back into the KS Ledger. The `'achievement'` source type in `knowledge_score_source_type` is formally deprecated and permanently unused. Every achievement's `knowledge_score_reward` is held at its schema default of `0` — no achievement in the system is configured with a nonzero reward. The flow is strictly one-directional: Knowledge Score unlocks achievements; achievements never increase Knowledge Score. This is architecturally enforced at the application layer, not the schema layer (the column and enum value remain for backward compatibility), and is the binding rule for all module implementations.



## 45. Leaderboards Integration

`leaderboards.leaderboards`/`leaderboards.entries` (`NIBLAN-DBA-SPEC-001` §26.4) are, likewise, an intra-module relationship. A leaderboard with `type = 'knowledge score'` is understood, per Section 13, as a **Total KS leaderboard**; `NIBLAN-DBA-SPEC-001` §26.4 also names `'reading_streak'` as an example non-KS leaderboard type, confirming the schema already anticipates leaderboards on metrics other than KS — this document's scope is limited to the KS-typed leaderboards only (Section 8). Per §26.4's Performance Notes, `leaderboards.entries` is "fully recomputed per period by a batch job reading `knowledge_forest.ledger`" (the KS Ledger) — i.e., leaderboard ranking is already, by construction, derived from KS, never a competing independent score, consistent with Section 13's "all derived from Knowledge Score" principle.

## 46. Seasons Integration

**Not approved — Future.** "Seasonal forest resets/prestige mechanics" appears exactly once in any of the ten source documents, as a single line in `NIBLAN-DBA-SPEC-001` §26.7's Future Expansion list. No `seasons` schema, table, or enum exists anywhere in `NIBLAN-DBA-SPEC-001`; no `season` value appears in any approved enum (including `leaderboards_period`, which enumerates `daily`/`weekly`/`monthly`/`all_time` — no `seasonal` value). This document cannot define a Season Rewards → KS integration contract against a concept that has no approved data model, and does not attempt to.

```mermaid
flowchart TD
    Seasons["'Seasons' — named only in NIBLAN-DBA-SPEC-001 §26.7\nFuture Expansion, no schema exists"] -.->|"No approved integration path"| Ledger["KS Ledger"]
```
*Caption: this is the Season Rewards → Knowledge Score (KS) diagram requested for this document. It is rendered as an explicit absence-of-relationship diagram, consistent with the precedent set in `NIBLAN-RR-001` §26 (Articles Integration, AC-05) for a requested integration with no approved backing — presenting Seasons as a resolved integration would misrepresent `NIBLAN-DBA-SPEC-001`'s own classification of the concept as Future Expansion, not current schema. See Section 54 (Future Evolution) and OQ-17 (Section 56).*

## 47. Sword of Knowledge Integration

**Undefined concept — cannot be architected.** "Sword of Knowledge" does not appear in any of the ten source documents supplied for this generation (`NIBLAN-PROMPT-MASTER-001`, `NIBLAN-SAD-001`, `NIBLAN-DBA-SPEC-001`, `NIBLAN-BE-ARCH-001`, `NIBLAN-FE-ARCH-001`, `NIBLAN-AUTH-001`, `NIBLAN-BOOKS-001`, `NIBLAN-ARTICLES-001`, `NIBLAN-RR-001`, `NIBLAN-AI-001`), nor is it defined anywhere within the Document Request itself — the Document Request names it once, as a section heading, with no accompanying description of what it is, what it represents, or what capability it provides.

Per the Anti-Hallucination Protocol (Master Prompt Section 21) and the explicit rule that undefined or unconfirmed terms must not be silently invented a meaning, this document does not guess at a definition (a literal sword icon, a top-rank title, a seasonal reward artifact, and a moderation/administrative tool are all equally plausible readings, and picking one would misrepresent an unconfirmed product concept as settled architecture). This section is retained, per the Document Request's outline, purely to record its status:

`[PLACEHOLDER: "Sword of Knowledge" is referenced by the Document Request but is not defined by that request or by any of the ten supplied source documents; no architecture can be written for an undefined concept. Confirm the intended meaning and product purpose before this section can be authored.]`

Logged as OQ-18 (Section 56) and `ADR-CANDIDATE-KF-04` — recommended as a prerequisite definitional decision, not an architecture decision, since there is not yet a concept to architect.

## 48. Search Integration

Per Section 21's finding: no `forest`/`knowledge score`/`achievements`/`leaderboards` → `search` dependency path is approved in `NIBLAN-BE-ARCH-001` §70.2 — the `search` module's row lists sanctioned Read dependencies only on `books`, `articles`, and `podcasts` (consistent with the finding already independently made in `NIBLAN-RR-001` §31 for Reading Rooms). This means Total KS, Category KS, and forest state are **not currently indexable or searchable**, despite the Document Request's Section 21 (Knowledge Ownership) describing KS as "Searchable (where permitted)."

**Recommended action:** a PR to `NIBLAN-BE-ARCH-001` §70.2 adding a `search` → `forest` `Read (sanctioned)` cell, mirroring the pattern already recommended for Reading Rooms (`NIBLAN-RR-001` `ADR-CANDIDATE-RR-08`). Logged as OQ-19 (Section 56) and `ADR-CANDIDATE-KF-05`.

---

## 49. Analytics

Per `NIBLAN-DBA-SPEC-001` §64/§67 (the same platform-wide dashboard conventions cited by every prior Tier 6 document), the Knowledge Forest/KS module's dashboards additionally track **cost-relevant** metrics — specifically rows-per-active-user for the KS Ledger (`knowledge_forest.ledger`) — "since these directly inform Section 64 capacity forecasts" (§67, verbatim, restated in KS terms). No dedicated `forest.analytics` aggregation table exists; analytics are computed from the KS Ledger, `forest.node_progress`, and `forest.trees` directly, consistent with the pattern already established for Reading Rooms (`NIBLAN-RR-001` §40.3: no dedicated analytics table).

## 50. Privacy

- **Data classification:** Total KS and Category KS are account-linked, evidence-backed activity records. `NIBLAN-DBA-SPEC-001` does not list the KS Ledger among its Restricted-classification examples (password hashes, MFA secrets, payment details, `NIBLAN-SAD-001` §69) — it is treated as Confidential-or-lower, consistent with its status as a visible, shareable, comparable profile field (Section 21).
- **Retention:** `knowledge_forest.ledger` retention is "Indefinite (knowledge forest history is product value, not just a log)... never auto-deleted; only deleted via explicit account-deletion" (`NIBLAN-DBA-SPEC-001` §26/§62, restated in KS terms per Section 11.2) — KS history is retained for the life of the account and removed only via the platform's standard account-deletion/GDPR flow, not via any KS-specific retention rule.
- **Visibility control:** the Document Request's "Searchable (where permitted)" language implies a permission dimension to KS visibility beyond the base "visible/shareable" default (Section 21); no such per-field visibility control (e.g., a reader hiding a specific Category KS from their public profile) is named in any approved document, `[PLACEHOLDER: confirm — not specified]`, logged as OQ-20 (Section 56).

## 51. Security

- **Anti-forgery boundary:** restated from Section 11.3/27 — the outbox-worker-only write path to the KS Ledger is the primary security control, already an approved, named threat mitigation (`NIBLAN-DBA-SPEC-001` §69).
- **Manual grant authorization:** `manual_admin_grant` (Section 16) requires whatever administrative-role authorization gate `NIBLAN-AUTH-001` §34's platform RBAC already defines for admin-tier actions generally — this document does not define a KS-specific admin permission scope beyond the existing `Admin`/`SuperAdmin` platform roles.
- **Moderation-action authorization:** Section 24's reduction-authorizing moderator action likewise relies on existing platform RBAC (`NIBLAN-AUTH-001` §34's `moderate:chat`-equivalent scope, generalized to KS-moderation), rather than introducing a new permission model.

## 52. Performance

Per `NIBLAN-DBA-SPEC-001` §26.8 (restated in KS terms): the KS Ledger "will be the largest single table in the database within 18 months of launch at projected DAU," partitioned monthly "from day one — not a retrofit," with 2B+ projected rows (§64/§67, "every Knowledge Score-earning action generates a row"). Leaderboard batch recomputation (Section 45) "is scheduled off-peak and uses `INSERT ... ON CONFLICT` upserts to avoid lock contention with live reads" (§26.8). No KS-specific latency target beyond the platform's general read/write targets (already cited in `NIBLAN-FE-ARCH-001` §38, `NIBLAN-RR-001` §38) is named in any approved document; `[PLACEHOLDER: confirm KS-Ledger-write and profile-KS-read latency targets — not specified]`, logged as OQ-21 (Section 56).

## 53. Scalability

- **Partitioning:** monthly partitioning of the KS Ledger (Section 52) is the primary schema-level scalability mechanism, identical in kind to `reading_rooms.messages`' quarterly partitioning (`NIBLAN-RR-001` §39) and justified by the same launch-scale volume projection.
- **Materialized rollups:** `knowledge_forest.account_totals` (Total KS cache, Section 14.1) and `leaderboards.entries` (Section 45) both exist specifically so that high-frequency reads (a profile page load, a leaderboard view) never require summing the full KS Ledger live — both are explicitly documented as rebuildable caches, not sources of truth (§26.4.1, §26.8).
- **Write path isolation:** because every KS Ledger write flows through an outbox-consuming worker (Section 11.3), write throughput scales with worker concurrency, independent of the read-path scaling strategy above — the two are architecturally decoupled.

## 54. Future Evolution

Per `NIBLAN-DBA-SPEC-001` §26.7's own Future Expansion list (restated in KS terms) plus this document's own findings:

- **Seasonal resets / prestige mechanics** (Section 46): contingent on a Tier 3 schema addition defining what a "Season" actually is — no work can begin here until that definition exists.
- **Collaborative "shared forests" for Reading Rooms** (`NIBLAN-DBA-SPEC-001` §26.7, verbatim): a room-level aggregate visualization distinct from any individual member's own forest — would require its own reconciliation against `NIBLAN-RR-001`'s Not-Approved-capabilities list (that document's §19) before being architected.
- **Achievement tiers** (bronze/silver/gold variants of the same `code`, §26.7): a `criteria_config`/schema extension, not a new module.
- **Decay formalization** (Section 23): promotion from this document's proposed mechanism to an approved, ADR-ratified one (`ADR-CANDIDATE-KF-02`).
- **AI-assisted classification** (Section 42.2): promotion from Unknown to an approved `NIBLAN-AI-001` capability (`ADR-CANDIDATE-KF-03`).
- **Terminology migration** (Section 11): the full KS rename of physical schema objects, if ratified (`ADR-CANDIDATE-KF-01`).

---

## 55. ADR Candidates

| Recommended ADR | Decision Needed | Raised In |
|---|---|---|
| `ADR-CANDIDATE-KF-01` | Terminology/schema migration: rename `knowledge score.*`/`forest`/"knowledge forest" language to Knowledge-Score-consistent naming in `NIBLAN-DBA-SPEC-001`, or formally ratify KS as a documentation-layer term over the unchanged physical schema | Section 11 |
| `ADR-CANDIDATE-KF-02` | Register a formal decay mechanism: new `knowledge_score_source_type` value(s), scheduling cadence, floor behavior | Section 23 |
| `ADR-CANDIDATE-KF-03` | Add a topic/knowledge-classification AI capability to `NIBLAN-AI-001`'s capability registry | Section 42.2 |
| `ADR-CANDIDATE-KF-04` | Define "Sword of Knowledge" before any architecture can be written for it | Section 47 |
| `ADR-CANDIDATE-KF-05` | Add `search` → `forest` Read (sanctioned) dependency path | Section 48 |

### Inherited ADR Candidates (Not Duplicated)

| Reference | Decision Needed | Owning Document |
|---|---|---|
| `ADR-CANDIDATE-RR-06` | Moderation tooling scope (reports, review queue) | `NIBLAN-RR-001` §22.1 — this document's Section 24 defers to it rather than proposing a competing mechanism |
| `ADR-CANDIDATE-RR-07` | `reading_rooms` → `notifications` Outbox path, including a KS-relevant `member_joined`/session-participation event | `NIBLAN-RR-001` §29 |
| `ADR-AI-006` | AI moderation provider | `NIBLAN-AI-001` §59 |

## 56. Open Questions

| # | Type | Statement | Section Reference | Resolution Path |
|---|---|---|---|---|
| OQ-01 | Unknown | No Project State Snapshot was supplied for this generation. | Section 11 | Supply a Project State Snapshot on the next revision cycle |
| OQ-02 | Placeholder | Whether Total KS and the sum of Category KS are guaranteed equal by construction is not specified. | Section 14.2 | Confirm with schema owner; may require a database trigger/constraint |
| OQ-03 | Gap (shared with `NIBLAN-RR-001` OQ-20) | No `knowledge_score_source_type` value exists for Reading Room participation despite an approved dependency path. | Section 16, Section 38 | PR to `NIBLAN-DBA-SPEC-001` §26.3 and `NIBLAN-BE-ARCH-001` §38.2 |
| OQ-04 | Placeholder | Whether author-side KS (publishing content) is in scope for V1 is not specified. | Section 16 | Product decision |
| OQ-05 | Placeholder | The exact partial-reading-progress KS-award boundary is not specified (inherited from `NIBLAN-BOOKS-001` §25's own open item). | Section 17.1 | KS module's own reward-rule configuration, not yet supplied |
| OQ-06 | Gap | None of this document's seven proposed Knowledge Events exist in `NIBLAN-BE-ARCH-001` §38.2's authoritative Event Catalog yet. | Section 18 | PR to `NIBLAN-BE-ARCH-001` §38.2 |
| OQ-07 | Placeholder | Current `forest.nodes` seed data/taxonomy content is not specified. | Section 19.1 | Confirm with schema/content owner |
| OQ-08 | Placeholder | Hierarchical Category KS aggregation behavior (parent/child nodes) is not specified. | Section 19.2 | Confirm with schema owner |
| OQ-09 | Placeholder | Whether KS may go negative (decay/reduction floor behavior) is not specified. | Section 23.1, Section 31 | Product/engineering decision |
| OQ-10 | Placeholder | Whether decay applies to Category KS, Total KS, or both is not specified. | Section 23.1 | Product decision, part of `ADR-CANDIDATE-KF-02` |
| OQ-11 | Placeholder | Moderation queue mechanism is not specified (deferred to `ADR-CANDIDATE-RR-06`, not duplicated). | Section 24.1 | `ADR-CANDIDATE-RR-06` |
| OQ-12 | Placeholder | Whether "Branch Expansion" maps to `forest.nodes`' own hierarchy or is purely visual is not specified. | Section 33 | Confirm with product/design owner |
| OQ-13 | Placeholder | Whether `growth_stage` can regress on decay-driven reduction is not specified. | Section 33 | Product/engineering decision |
| OQ-14 | Placeholder | Whether "long-term consistency" independently affects forest visual presentation beyond `knowledge_invested`/`growth_stage` is not specified. | Section 34 | Product/design decision |
| OQ-15 | Gap | No `content.article_read` (or equivalent) event exists in the authoritative Event Catalog. | Section 40 | PR to `NIBLAN-BE-ARCH-001` §38.2 |
| OQ-16 | Placeholder | Podcasts' triggering event name/threshold for KS award is not specified (no Tier 6 Podcasts spec supplied). | Section 41 | Pending `NIBLAN-PODCASTS-001` |
| OQ-17 | Unknown — Future | "Seasons" has no approved schema; only named in Future Expansion. | Section 46, Section 54 | Product/architecture decision, Tier 3 schema addition required first |
| OQ-18 | Unknown — Undefined Concept | "Sword of Knowledge" is undefined by any source document or by the Document Request itself. | Section 47 | `ADR-CANDIDATE-KF-04` — definitional decision required before any architecture work |
| OQ-19 | Gap | No `search` → `forest` dependency path is approved. | Section 48 | `ADR-CANDIDATE-KF-05` |
| OQ-20 | Placeholder | Per-field KS visibility control (hiding a specific Category KS) is not specified. | Section 50 | Product decision |
| OQ-21 | Placeholder | KS-Ledger-write and profile-KS-read latency targets are not specified. | Section 52 | Establish via load testing, consistent with the same class of gap in `NIBLAN-RR-001` §38 |

## 57. Architecture Compliance Matrix

Consistent with the honest-assessment discipline established in `NIBLAN-RR-001` §56 — this is not a blanket attestation.

| Reference Document | Referenced Sections | Architectural Dependencies | Compliance Status | Open Issues |
|---|---|---|---|---|
| `NIBLAN-PROMPT-MASTER-001` | §§16, 21, 21A, 26, 47, 49 | Anti-Hallucination Protocol, ADR governance, Current-vs-Planned rules | **Compliant** | None blocking — every Document Request claim beyond approved schema is explicitly reconciled (Section 11), not silently adopted; undefined concepts (Section 47) are flagged, not invented |
| `NIBLAN-SAD-001` | §§8, 49, 69 | Future Capabilities list, Threat & Mitigation Matrix | **Compliant with Noted Exception** | Section 11.4's documentation-tone tension ("knowledge forest" framing) is flagged, not silently overridden |
| `NIBLAN-DBA-SPEC-001` | §§9, 26, 62, 64, 67, 69, 75 | Canonical `forest`/`knowledge score`/`achievements`/`leaderboards` schema | **Compliant — no schema contradicted** | This document proposes zero schema changes as already-approved fact; every extension (decay source type, new events) is an explicit ADR candidate (Section 55) |
| `NIBLAN-BE-ARCH-001` | §§38.2, 70.2 | Event Catalog, Inter-Module Dependency Matrix | **Partially Compliant** | Two Event-Catalog registration gaps (OQ-03, OQ-06, OQ-15) and one Dependency Matrix gap (OQ-19, `search`) — all flagged with recommended PRs |
| `NIBLAN-FE-ARCH-001` | (cross-referenced generally for profile rendering) | Frontend read-model consumption | **Compliant** | No frontend architecture duplicated (Section 37 cross-references rather than restates) |
| `NIBLAN-AUTH-001` | §34 | Platform RBAC for admin/moderation actions | **Compliant** | No new permission model introduced (Section 51) |
| `NIBLAN-BOOKS-001` | §25 | Knowledge Score/KS Integration pattern | **Compliant** | Reproduced in substance (Section 39), not duplicated as competing architecture |
| `NIBLAN-ARTICLES-001` | (no direct KS section found) | `article_read` source type | **Compliant** | OQ-15's event-registration gap noted, not silently assumed resolved |
| `NIBLAN-RR-001` | §§22.1, 28, 29, 31, 56 | Moderation gap, KS/Knowledge Score Integration, Notifications/Search gaps | **Compliant** | Every shared open item (OQ-03, OQ-11, OQ-19) explicitly cross-referenced to its origin, not duplicated as a competing finding |
| `NIBLAN-AI-001` | §59 | Moderation capability, AP-8 principle | **Partially Compliant** | Topic-classification capability gap (Section 42.2) flagged as `ADR-CANDIDATE-KF-03`, not silently assumed to exist |

### 57.1 Overall Disposition

**Conditionally Compliant.** This document contradicts no Frozen or Approved schema decision. Its central finding (Section 11) is a terminology and framing reconciliation, not a structural one — the underlying `forest`/`knowledge score`/`achievements`/`leaderboards` architecture already substantially implements the Knowledge Score model the Document Request describes. Five new ADR candidates and one undefined concept (Sword of Knowledge) remain open. Per Section 59, this document does not enter the Frozen state until the Approval Matrix (Section 3) is signed off and these items are resolved or explicitly accepted as known gaps.

## 58. Review Checklist

```
- [ ] Document Control block complete and accurate
- [ ] Revision History reflects every substantive change
- [ ] Approval Matrix lists every required sign-off role
- [ ] Section 11's Knowledge Score/KS reconciliation is read and understood by every reviewer before approving any other section
- [ ] No fabricated tables, enums, events, or endpoints — every domain-model claim traces to NIBLAN-DBA-SPEC-001 §26
- [ ] Every Document Request capability is explicitly reconciled against approved schema (Sections 14, 16, 19, 33), not silently adopted or silently dropped
- [ ] "Sword of Knowledge" (Section 47) is confirmed as genuinely undefined before this document is approved with that section left as a Placeholder
- [ ] "Seasons" (Section 46) is confirmed as Future/unapproved, not silently treated as current architecture
- [ ] Every Mermaid diagram matches the prose/tables it illustrates
- [ ] Cross-references point to specific sections of specific documents, not whole documents (Section 60.B)
- [ ] No AI capability is asserted beyond what NIBLAN-AI-001 §59 currently approves (Section 42)
- [ ] No duplicated architecture from Books, Articles, Authentication, or AI System (per this document's Final Requirements)
```

## 59. Definition of Done

```
- [x] All 54 Document-Request-outlined chapters are present (Sections 5–54), plus this document's own required front-matter and closing sections
- [x] Zero unlabeled speculative content — every non-sourced claim is an explicit Assumption, Placeholder, or reconciliation entry (Section 11, Section 56)
- [x] Every table is complete (no trailing "...", no "etc." substituting for a finished list)
- [x] Every Mermaid diagram listed in the Document Request's Mermaid Diagrams section is present: KS Lifecycle (§22), Knowledge Classification Flow (§20), Knowledge Validation Flow (§25), Moderation Review Flow (§24), Forest Growth Flow (§33), Knowledge Source Flow (§16), User Knowledge Journey (§43), Reading→KS (§39), Article→KS (§40), Reading Room→KS (§38), Educational Competitions→KS (§43), Season Rewards→KS (§46), Knowledge Decay Lifecycle (§23), User Profile Integration (§37), Overall Knowledge Ecosystem (§13)
- [x] "KS" abbreviation used consistently across all tables and diagrams per the Document Request's explicit instruction
- [x] Every cross-reference resolves to a real, named section in a real, named document, or is explicitly flagged as forward-referencing a not-yet-written document
- [x] Section 11's Architecture Conflict Detection finding is fully reconciled at point of use throughout and consolidated in Section 56
```

This document is a **Draft**, version `0.1.0`. It carries 21 Open Questions (Section 56), five new ADR candidates (Section 55), and one entirely undefined requested concept (Sword of Knowledge, Section 47) that cannot be architected until it is first defined. It does not enter the Frozen state until the Approval Matrix (Section 3) is fully signed off, `ADR-CANDIDATE-KF-01` (the central terminology question, Section 11) is resolved by the Principal Software Architect, and every Blocking-equivalent item above is resolved.

---

## 60. Appendix

### A. Terminology Mapping Quick Reference (Section 11.2)

| Business Term (This Document) | Approved Physical Schema (`NIBLAN-DBA-SPEC-001` §26) |
|---|---|
| Knowledge Score (KS) | The business concept; no single physical column |
| Total KS | `knowledge_forest.knowledge_projection.total_knowledge_score` |
| Category KS | `forest.node_progress.knowledge_score_earned` (per `node_id`) |
| KS Ledger | `knowledge_forest.ledger` |
| Knowledge Category | `forest.nodes` |
| KS Milestone | `knowledge_forest.milestones` / `knowledge_forest.knowledge_projection.current_milestone` |
| Growth Stage | `forest.trees.growth_stage` (`forest_growth_stage` enum) |
| KS-Backed Achievement | `achievements.achievements` where `criteria_type = 'knowledge_score_threshold'` |
| KS Leaderboard | `leaderboards.leaderboards` where `type = 'knowledge score'` |

### B. Traceability Matrix

| Relationship | Reference | Section/Location |
|---|---|---|
| Parent Document | `NIBLAN-SAD-001` (Tier 2, Frozen) | §§8, 49, 69 |
| Parent Document | `NIBLAN-DBA-SPEC-001` (Tier 3, Approved/Frozen) | §§9, 26, 62, 64, 67, 69, 75 |
| Parent Document | `NIBLAN-BE-ARCH-001` (Tier 4, Draft) | §§38.2, 70.2 |
| Sibling Document | `NIBLAN-FE-ARCH-001` (Tier 5, Approved) | General profile-rendering cross-reference |
| Sibling Document | `NIBLAN-AUTH-001` (Draft) | §34 |
| Sibling Document | `NIBLAN-BOOKS-001` (Draft) | §25 |
| Sibling Document | `NIBLAN-ARTICLES-001` (Draft) | General Knowledge Score/KS source cross-reference |
| Sibling Document | `NIBLAN-RR-001` (Draft, v0.2.0) | §§22.1, 28, 29, 31, 56 |
| Sibling Document | `NIBLAN-AI-001` (Draft) | §59, AP-8 |
| Not-yet-written, forward-referenced | `NIBLAN-PODCASTS-001` (Tier 6, does not yet exist) | Section 41 |
| Not-yet-written, forward-referenced | `NIBLAN-API-SPEC-001` (Tier 7, does not yet exist) | Section 37 |
| Related ADR Candidates | `ADR-CANDIDATE-KF-01` through `KF-05` | Section 55 |

### C. Achievement Criteria Config Reference (Reproduced, Not Redefined)

Reproduced verbatim from `NIBLAN-DBA-SPEC-001` Appendix B (§75.4), for KS-relevant `criteria_type` values only:

| `criteria_type` | `criteria_config` Shape |
|---|---|
| `knowledge_score_threshold` (KS threshold) | `{ "threshold": "integer" }` |
| `count_threshold` | `{ "entity": "string", "count": "integer" }` |
| `streak` | `{ "unit": "day", "length": "integer" }` |

---

*End of NIBLAN Knowledge Forest Architecture v0.1.0 (Draft — see Document Control, Section 1 and Section 11's central reconciliation finding).*
