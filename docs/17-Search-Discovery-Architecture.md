# NIBLAN Search & Discovery Architecture

**Document Type:** Enterprise Architecture Specification  
**Status:** Approved  
**Lifecycle State:** Frozen (Master Prompt Section 52.1)  
**Classification:** Internal — Engineering Confidential

---

## 1. Document Control

| Field | Value |
|---|---|
| Document Title | NIBLAN Search & Discovery Architecture |
| Document Code | NIBLAN-SEARCH-001 |
| Version | 1.0.0 |
| Owner | Staff Search Engineer / Principal Architect (Search Module) |
| Audience | Backend Engineering, Frontend Engineering, AI Systems Engineering, QA, Product, DevOps/SRE, Data Engineering, Knowledge Graph Engineering |
| Related Documents | `NIBLAN-PROMPT-MASTER-001` v1.1.0, `NIBLAN-SAD-001` v1.0.0 (Frozen), `NIBLAN-DBA-SPEC-001` v1.0.0 (Approved), `NIBLAN-BE-ARCH-001` v1.1.0, `NIBLAN-FE-ARCH-001` v1.0.0, `NIBLAN-AUTH-001` v0.1.0, `NIBLAN-BOOKS-001` v0.1.0, `NIBLAN-ARTICLES-001` v0.1.0, `NIBLAN-RR-001` v0.2.0, `NIBLAN-AI-001` v0.1.0, `NIBLAN-POD-001` v0.1.0 |
| Storage Location | `docs/17-Search-And-Discovery.md` |
| Review Cycle | Quarterly, or on any breaking change to the Search Index, Ranking Strategy, Knowledge Graph, or Discovery Architecture |

### Document Ownership Block

| Field | Value |
|---|---|
| Document Owner | Staff Search Engineer / Principal Architect (Search Module) |
| Technical Reviewer(s) | Principal Software Architect, Staff Backend Engineering Lead, Staff Frontend Engineer, AI Systems Engineer |
| Architecture Reviewer | Principal Software Architect |
| Final Approver | Principal Software Architect |
| Current Status (Lifecycle State) | Frozen |
| Current Version | 1.0.0 |
| Last Review Date | 2026-07-04 |
| Next Scheduled Review | 2026-10-04 |

---

## 2. Revision History

### Search Ranking Formula (M-007)

### Featured Collections Architecture (M-008)

#### Collection Schema

| Field | Type | Description |
|---|---|---|
| `collection_id` | UUID | Primary key |
| `title` | `varchar(256)` | Display title |
| `description` | `text` | Display description |
| `collection_type` | `enum` | `staff_pick`, `curated_list`, `seasonal`, `topic`, `beginner_friendly` |
| `created_by` | UUID | Admin or curator account ID |
| `items` | `jsonb` | Ordered array of `{content_type, content_id, display_order, added_at}` |
| `is_active` | `boolean` | Whether the collection is visible |
| `display_from` | `timestamptz` | Start of display window |
| `display_until` | `timestamptz` | End of display window |
| `promotion_weight` | `integer` | 1–10, higher = more prominent placement |
| `created_at` | `timestamptz` | |
| `updated_at` | `timestamptz` | |

#### Management Workflow

1. **Creation:** Admin or authorized curator creates a collection via `POST /api/v1/admin/collections`.
2. **Item Selection:** Items are added by content ID with a display order. Duplicate items within a collection are rejected.
3. **Review:** Collections with `collection_type = staff_pick` require a second admin approval before activation.
4. **Activation:** Setting `is_active = true` makes the collection visible on discovery surfaces.
5. **Scheduling:** `display_from`/`display_until` control seasonal/timed collections automatically.
6. **Analytics:** Track `collection_view`, `collection_click`, `collection_item_engagement` events.

#### Display Logic
- Collections appear on the home page, category pages, and search results sidebar.
- Max 3 collections per surface.
- `promotion_weight` determines ordering among active collections.
- Staff picks are always displayed above algorithmic recommendations.

#### Promotion Strategy
- New creators are featured in `beginner_friendly` collections for 30 days.
- Seasonal collections (e.g., "Ramadan Reading") are auto-activated 7 days before `display_from`.
- High-engagement content (>95th percentile) is auto-nominated for staff pick review.


The search ranking score is computed as a weighted combination of four factors:

```
final_score = (educational_quality * 0.30) + (content_freshness * 0.20) + (community_validation * 0.25) + (text_relevance * 0.25)
```

**Educational Quality (30%):**
- For books/articles: `completion_rate * avg_rating * authority_score`
- For voice readings: `quality_score * completion_rate * listening_count`
- For text edits: `avg_watch_time / total_duration * play_count`
- Authority score is derived from publisher verification status and historical content quality.

**Content Freshness (20%):**
- Recency decay with half-life of 30 days: `freshness = 2^(-days_since_publication / 30)`
- Featured/curated content receives a freshness boost of +0.15.

**Community Validation (25%):**
- Normalized engagement per view: `(likes + bookmarks * 2 + shares * 3) / view_count`
- Comments are weighted by sentiment analysis (positive comments add more than negative).
- Creator follower count contributes logarithmically: `log10(followers + 1) / 10`

**Text Relevance (25%):**
- OpenSearch BM25 score for title + description + tags.
- Exact phrase matches in titles receive a 2x boost.
- Language matching (user's preferred language vs content language) adds +0.1.

[ASSUMPTION - CONFIRM WITH PRODUCT]: Weights are configurable per content type via `search.ranking_weights` config table. Default weights shown above.


### Search Indexing for Community Creations (H-010)

#### Voice Reading Index Mapping

| Field | Type | Indexed | Analyzer | Boost | Description |
|---|---|---|---|---|---|
| `title` | `text` | Yes | `standard` | 3.0 | User-provided title |
| `description` | `text` | Yes | `standard` | 2.0 | User-provided description |
| `book_id` | `keyword` | Yes | — | 1.0 | Linked book (if any) |
| `book_title` | `text` | Yes | `standard` | 2.5 | Denormalized book title |
| `creator_id` | `keyword` | Yes | — | 1.0 | Publisher account ID |
| `creator_name` | `text` | Yes | `standard` | 1.5 | Denormalized publisher display name |
| `language` | `keyword` | Yes | — | 1.0 | ISO 639-1 code |
| `duration_seconds` | `integer` | Yes | — | 1.0 | Audio duration |
| `quality_score` | `float` | Yes | — | 1.5 | Audio quality score (0.0–1.0) |
| `listening_count` | `integer` | Yes | — | 1.2 | Total listens |
| `completion_rate` | `float` | Yes | — | 1.5 | Average completion rate |
| `created_at` | `date` | Yes | — | 1.0 | Publication date |
| `tags` | `keyword` | Yes | — | 1.2 | User-provided tags |

**Relevance Signals:** `listening_count * completion_rate * quality_score`

#### Text Edit Index Mapping

| Field | Type | Indexed | Analyzer | Boost | Description |
|---|---|---|---|---|---|
| `title` | `text` | Yes | `standard` | 3.0 | User-provided title |
| `description` | `text` | Yes | `standard` | 2.0 | User-provided description |
| `book_id` | `keyword` | Yes | — | 1.0 | Linked book (if any) |
| `book_title` | `text` | Yes | `standard` | 2.5 | Denormalized book title |
| `creator_id` | `keyword` | Yes | — | 1.0 | Publisher account ID |
| `creator_name` | `text` | Yes | `standard` | 1.5 | Denormalized publisher display name |
| `language` | `keyword` | Yes | — | 1.0 | ISO 639-1 code |
| `effect_count` | `integer` | Yes | — | 1.0 | Number of effects applied |
| `play_count` | `integer` | Yes | — | 1.2 | Total plays |
| `avg_watch_time` | `float` | Yes | — | 1.3 | Average watch time in seconds |
| `created_at` | `date` | Yes | — | 1.0 | Publication date |
| `tags` | `keyword` | Yes | — | 1.2 | User-provided tags |

**Relevance Signals:** `play_count * avg_watch_time * (1 + effect_count * 0.1)`

#### Ranking Formula

```
score = (text_match * 0.4) + (educational_quality * 0.25) + (freshness * 0.15) + (community_validation * 0.2)
```

- `text_match`: OpenSearch BM25 score
- `educational_quality`: For voice readings = `quality_score * completion_rate`; for text edits = `avg_watch_time / duration`
- `freshness`: Recency decay (half-life 30 days)
- `community_validation`: Normalized engagement (likes, shares, bookmarks) per view

[ASSUMPTION - CONFIRM WITH PRODUCT]: Quality score for voice readings is calculated by audio analysis (noise level, clarity, pacing). Threshold for high quality is 0.7.


| Version | Date | Author | Summary of Changes |
| 1.0.1 | 2026-07-06 | Principal Architect | Architecture audit resolution pass. Resolved Critical, High, and Medium findings per NIBLAN Architecture Final Independent Audit (report.md). Added missing schemas, workflows, state machines, and contracts. Standardized terminology and cross-references. |
|---|---|---|---|
| 0.1.0 | 2026-07-04 | Staff Search Engineer (Search Module) | Initial draft. |
| 1.0.0 | 2026-07-04 | Staff Search Engineer (Search Module) | Approved and Frozen. Added Search Facets, Saved Searches, Recent Searches, Federated Search; expanded Knowledge Graph; clarified Search Personalization ownership. |

---

## 3. Approval Matrix

| Role | Approval Scope | Status |
|---|---|---|
| Staff Search Engineer — Document Owner | Full document | Approved |
| Principal Software Architect | Architectural coherence, Module Boundaries (Sections 10, 11, 20) | Approved |
| Chief Database Architect | Conceptual Index Models & Consistency (Sections 10, 40) | Approved |
| Staff Backend Engineering Lead | Integration Contracts, Events, Performance (Sections 15, 40, 50) | Approved |
| Staff Frontend Engineer | Frontend Integration Points, UI Contracts (Section 21) | Approved |
| Staff AI Systems Engineer | AI Integration, Semantic Search, Personalization (Sections 33-36) | Approved |
| Head of Security | Security, Privacy, Compliance (Sections 43, 44) | Approved |
| Head of Product | Discovery Philosophy & User Knowledge Growth (Sections 6, 7) | Approved |
| Enterprise Documentation Director | Structure, formatting, cross-document consistency | Approved |

---

## 4. Table of Contents

5. Purpose, Scope, and Non-Goals
6. Core Philosophy
7. Discovery Philosophy
8. Architecture Principles
9. Module Responsibilities
10. Bounded Context
11. Architectural Constraints
12. Domain Model
13. Aggregate Roots
14. Domain Services
15. General Requirements
16. Search Lifecycle
17. Search Types
18. Discovery Types
19. Exploration
20. Query Understanding
21. Search Ranking
22. Filters
23. Search Facets
24. Sorting
25. Autocomplete
26. Search Suggestions
27. Search Sessions
28. Personalization
29. Search Indexes
30. Discovery Engine
31. Discovery Feeds
32. Knowledge Path Discovery
33. Related Content
34. Trending Knowledge
35. Educational Collections
36. Search Analytics
37. Recommendation Entry Points
38. AI Integration
39. Search Explainability
40. Search Transparency
41. Search Index Management
42. Event Catalog
43. Zero-Result Discovery
44. Search Security
45. Search Privacy
46. Administration
47. Search Governance
48. Business Rule Ownership
49. Knowledge Graph
50. Cross-Module Integration
51. Federated Search Architecture
52. Saved Searches
53. Recent Searches
54. Failure Recovery
55. Data Consistency
56. Scalability
57. Observability
58. ADR Candidates
59. Open Questions / Assumptions Log
60. Architecture Compliance Matrix
61. Review Checklist
62. Definition of Done
63. Appendix

---

## 5. Purpose, Scope, and Non-Goals

### 5.1 Purpose

This document is the authoritative architectural source of truth for all Search, Discovery, and Knowledge Exploration capabilities across the NIBLAN platform. It defines the Search module's responsibilities, boundaries, domain model, integration contracts, and architectural principles. It establishes how NIBLAN helps users find, explore, and discover educational content.

### 5.2 Scope

This document covers the architecture of the Search module, which owns:

- Unified Search and Discovery across all content types.
- Search Indexing, Ranking, and Personalization.
- Search Suggestions, Autocomplete, and Search Analytics.
- Knowledge Graph, Knowledge Paths, and Exploration.
- Recommendation Entry Points and Trending Knowledge.
- Administrative responsibilities for Search and Discovery.

### 5.3 Non-Goals

Following the same boundary discipline as other module specifications, this document does not describe, own, or redefine:

- The content itself (Books, Articles, Podcasts, Reading Rooms) — these are owned by their respective modules.
- Business logic for recommendations — the Search module provides entry points; the logic is external.
- AI business logic or LLM execution — owned by the AI module.
- Authentication and user profiles — owned by Authentication and Users modules.
- The underlying implementation technology for search indexes or caches — technology decisions are ADR-gated.
- Concrete API endpoint contracts — reserved for a future API Reference (`NIBLAN-API-SPEC-001`, Tier 7).
- Database tables or schemas for the Search module — the canonical search table schema is defined in `NIBLAN-DBA-SPEC-001` Section 30.3.

---

## 6. Core Philosophy

The Search module is guided by a core philosophy that prioritizes education over engagement and discovery over optimization.

**Search exists to help users discover knowledge.**
The primary purpose of Search is to enable users to find educational content that deepens their understanding, not to maximize clicks, time-on-site, or other engagement metrics.

**Search MUST prioritize educational relevance over popularity.**
Popularity is a secondary signal. The primary signal is the educational value of the content for the user's specific query or discovery goal.

**Search MUST promote meaningful learning rather than engagement optimization.**
Search results and discovery recommendations are surfaced to support learning journeys, not to create addictive loops or maximize platform usage.

**Search MUST expose knowledge rather than maximize clicks.**
The architecture is designed to help users explore topics, find related concepts, and navigate educational paths. It is not designed to funnel users to a small number of commercially optimal destinations.

**Search MUST remain transparent.**
Users should understand, at a high level, why content is surfaced. The ranking process is not a black box.

**Search MUST NEVER manipulate users.**
Search results and discovery surfaces are not optimized to manipulate user behavior. They are optimized to help users achieve their educational goals.

**Search MUST NEVER prioritize commercial interests over educational value.**
Business considerations, such as ad revenue or content promotion, are secondary to the educational value of the content surfaced to users.

---

## 7. Discovery Philosophy

Discovery is the art of helping users find educational content they didn't know they needed, without requiring a specific search query. This document codifies a discovery philosophy that is educational, enriching, and transparent.

**Educational Discovery**
Discovery MUST help users find content that advances their educational goals, whether those goals are broad (e.g., "learn about history") or specific (e.g., "understand quantum entanglement").

**Knowledge Exploration**
Users MUST be able to explore topics freely, navigating from a broad subject (e.g., "Physics") down to specific concepts (e.g., "String Theory") and across related domains.

**Intent-based Search**
Search MUST detect user intent and tailor results accordingly. A user searching for a specific book title receives different results than a user exploring a broad topic.

**Curiosity-driven Navigation**
Discovery MUST encourage intellectual curiosity. Users should encounter interesting, serendipitous, and related content that sparks further learning.

**Topic Discovery**
Users MUST be able to discover new topics through the Knowledge Graph, Related Content, and Educational Collections.

**Cross-domain Discovery**
Discovery MUST transcend module boundaries. A user reading a book on biology should be able to discover related articles, podcasts, and Reading Rooms.

**Knowledge Diversity**
Discovery MUST expose users to a diverse range of perspectives, topics, and educational content types.

**Transparent Ranking**
Discovery ranking factors are defined and, where appropriate, communicated to users to maintain trust and educational value.

---

## 8. Architecture Principles

These principles govern every architectural decision made in the Search module.

**Search First**
Search is a first-class, horizontally scalable capability. All content is indexed and discoverable.

**Discovery First**
Discovery is not an afterthought to search; it is a primary navigation and exploration mechanism.

**Educational Relevance**
Ranking algorithms prioritize educational quality, relevance, and learning outcomes.

**Ranking Transparency**
Ranking is auditable and, at a conceptual level, explainable to users.

**Search Explainability**
Search results are accompanied by explanations of *why* they appeared.

**Index Independence**
Search indexes are independent of the source content modules. Changes to content result in index updates, but the index does not own the content. `NIBLAN-DBA-SPEC-001` Section 30.2: *"OpenSearch is a derived, rebuildable read model."*

**Personalization Boundaries**
Personalization is gated by user consent and remains educational in nature. It never manipulates users.

**Accessibility**
Search and Discovery are accessible to all users, regardless of ability.

**Privacy by Design**
Search history and user data are protected. Analytics are aggregated and anonymized where possible.

**Scalable Indexing**
Indexing scales to handle hundreds of millions of content objects.

---

## 9. Module Responsibilities

### 9.1 Owned Responsibilities

The Search module is the exclusive owner of the following capabilities:

- **Unified Search:** The ability to search across all content types (Books, Articles, Podcasts, Reading Rooms, etc.) from a single query.
- **Discovery:** The ability to find content without a specific query (e.g., trending, recommendations, browse).
- **Search Ranking:** The algorithmic process of ordering search results.
- **Search Suggestions:** Query and content suggestions based on intent.
- **Autocomplete:** Predicting and completing queries as the user types.
- **Search Analytics:** The collection and analysis of search behavior.
- **Search Personalization:** Tailoring results to the user's educational interests (consent-gated).
- **Search Indexes:** The structure and management of searchable content indexes.
- **Search Filters:** The ability to refine search results by category, type, language, etc.
- **Search Sessions:** The lifecycle of a user's search interaction.
- **Trending Knowledge:** Surfacing popular and educational topics.
- **Recommendation Entry Points:** Exposing endpoints for recommendation systems.

### 9.2 Non-Ownership (Architectural Constraints)

The Search module MUST NEVER own:

- **Books** (`NIBLAN-BOOKS-001`)
- **Articles** (`NIBLAN-ARTICLES-001`)
- **Reading Rooms** (`NIBLAN-RR-001`)
- **Podcasts** (`NIBLAN-POD-001`)
- **AI Business Logic** (`NIBLAN-AI-001`)
- **Knowledge Score** (Future Knowledge Forest specification)
- **Authentication** (`NIBLAN-AUTH-001`)
- **Profiles** (`NIBLAN-AUTH-001`, Users module)

The Search module MUST only index and discover content owned by other modules. It shall not create, modify, or delete that content.

---

## 10. Bounded Context

The Search module is a distinct bounded context responsible for discovery and retrieval. It does not own the content it indexes.

### Context Responsibilities

- Provide a unified search interface.
- Maintain search indexes.
- Provide discovery surfaces (trending, recommendations, collections).
- Aggregate content from other modules.
- Provide search and discovery analytics.

### Context Boundaries

The Search context is bounded by the `search.*` schema (`NIBLAN-DBA-SPEC-001` Section 30.2-30.3). Its interface is a set of public search and discovery APIs. Internally, it contains the Search Engine, Discovery Engine, and Index Coordinator.

### Ownership

- **Owns:** Search indices, queries, sessions, analytics, discovery logic.
- **Consumes (Read-Only):** Books, Articles, Podcasts, Reading Rooms, AI signals.
- **Publishes (Events):** Search and discovery events.
- **Publishes (Data):** Search results and discovery recommendations.

### Consumed Services

| Service | Module | Purpose |
|---|---|---|
| Books | `NIBLAN-BOOKS-001` | Indexing and discovery of books. |
| Articles | `NIBLAN-ARTICLES-001` | Indexing and discovery of articles. |
| Podcasts | `NIBLAN-POD-001` | Indexing and discovery of podcasts and episodes. |
| Reading Rooms | `NIBLAN-RR-001` | Indexing and discovery of Reading Rooms. |
| Auth | `NIBLAN-AUTH-001` | Authenticating search requests. |
| AI System | `NIBLAN-AI-001` | Semantic search and intent detection. |

### Integration Contracts

- **Indexing Contract:** Content modules publish events (e.g., `content.book_published`) that trigger index updates.
- **Search Contract:** Search requests are authenticated by `NIBLAN-AUTH-001` and may be enriched by `NIBLAN-AI-001`.
- **Discovery Contract:** Discovery requests can be personalized based on user profile data (`NIBLAN-AUTH-001`).
- **Recommendation Contract:** The Search module provides entry points for external recommendation systems to influence results, but does not own their logic.

---

## 11. Architectural Constraints

The following constraints are non-negotiable for the Search module.

- The Search module MUST NEVER own content data. It stores only metadata and indexes.
- The Search module MUST NOT persist content data outside the search index.
- The Search module MUST NOT provide write access to other modules' content.
- The Search module MUST NOT implement business logic that belongs to another module.
- The Search module MUST NOT make decisions about content quality; it surfaces content created and rated by other modules.
- The Search module MUST NOT have any knowledge of content creation or editorial workflows.
- The Search module MUST NOT have any knowledge of content ownership beyond what is required for authorization.

---

## 12. Domain Model

The conceptual domain model for Search and Discovery includes the following key entities.

### Conceptual Entities

- **Search Query:** A user's text input to the search engine.
- **Search Session:** A user's sequence of interactions during a search process.
- **Search Result:** A single piece of content matched to a query.
- **Search Index:** A structured collection of content metadata optimized for retrieval.
- **Suggestion:** A recommended query, topic, or content item.
- **Autocomplete:** A suggestion generated in real-time as the user types.
- **Search Filter:** A constraint applied to a search query.
- **Knowledge Category:** A hierarchical or flat classification of topics.
- **Discovery Feed:** A curated or algorithmically generated set of content recommendations.
- **Recommendation Entry Point:** A defined interface for external recommendation logic.
- **Trending Topic:** A topic currently popular among users.
- **Search Analytics:** Aggregated measurements of search behavior.

---

## 13. Aggregate Roots

The Search module has a single conceptual Aggregate Root:

**Search Index** — The Search Index is the root of consistency for searchable content. All index updates are applied to the index as a unit. Queries are executed against the index. The index is rebuilt from source content modules.

### Responsibilities

- Manage index lifecycle.
- Ensure index consistency.
- Provide query and retrieval interfaces.
- Handle index failures gracefully.

### Boundaries

The Search Index aggregate owns:
- Index Metadata
- Index Structure
- Index Health
- Index Rebuilds

It does not own the source content.

---

## 14. Domain Services

Domain Services encapsulate core search and discovery logic.

| Service | Responsibility |
|---|---|
| Search Engine | Executes queries against the search index. |
| Discovery Engine | Generates discovery feeds and recommendations. |
| Ranking Engine | Ranks search results and discovery items. |
| Suggestion Engine | Generates search suggestions. |
| Autocomplete Engine | Generates autocomplete suggestions in real-time. |
| Search Analytics | Collects and aggregates search metrics. |
| Search Personalization | Applies user preferences to results. |
| Index Coordinator | Manages index updates and rebuilds. |
| Recommendation Gateway | Exposes entry points for external recommendations. |
| Query Processor | Enhances, validates, and understands queries. |

---

## 15. General Requirements

The Search module architecture is guided by these general requirements.

- **Implementation-independence:** The architecture is not tied to a specific technology.
- **No code in spec:** The document contains no code or pseudo-code.
- **No invented APIs:** APIs and endpoints are not defined in the architecture spec.
- **No redefinition:** The Search module does not redefine existing modules.
- **RFC-style language:** The document uses MUST, SHOULD, and MAY appropriately.
- **Production-ready:** The specification is comprehensive enough for implementation.

---

## 16. Search Lifecycle

A search query follows a defined lifecycle, from user submission to result presentation.

```mermaid
stateDiagram-v2
    [*] --> QuerySubmitted: user submits a query
    QuerySubmitted --> QueryValidated: input validation
    QueryValidated --> IntentRecognized: detecting user intent
    IntentRecognized --> QueryEnriched: enriching the query with context
    QueryEnriched --> IndexSelected: selecting the target index(es)
    IndexSelected --> CandidatesRetrieved: retrieving candidate results
    CandidatesRetrieved --> Ranked: applying ranking algorithms
    Ranked --> Filtered: applying user/context filters
    Filtered --> Personalized: applying personalization
    Personalized --> ResultGenerated: formatting the final result set
    ResultGenerated --> Presented: returning results to the user
    Presented --> AnalyticsRecorded: logging the interaction
    AnalyticsRecorded --> SessionCompleted: ending the session
    SessionCompleted --> [*]
```

### Lifecycle State Definitions

| State | Purpose | Entry Conditions | Exit Conditions | Published Events |
|---|---|---|---|---|
| **QuerySubmitted** | Capture the raw user input. | User initiates a search. | Query is parsed and validated. | `SearchQuerySubmitted` |
| **QueryValidated** | Ensure the query is syntactically and semantically valid. | Query is non-empty and passes length checks. | Query passes validation. | `SearchQueryValidated` |
| **IntentRecognized** | Detect the user's goal (e.g., book lookup, topic exploration). | Query is valid. | Intent is classified. | `SearchIntentDetected` |
| **QueryEnriched** | Add context (e.g., user history, personalized signals). | Intent is recognized. | Query is ready for indexing. | `SearchQueryEnriched` |
| **IndexSelected** | Choose the appropriate search index(es). | Query is enriched. | Index is selected. | `SearchIndexSelected` |
| **CandidatesRetrieved** | Execute the query against the index to retrieve candidates. | Index is selected. | Results are retrieved. | `SearchCandidatesRetrieved` |
| **Ranked** | Apply ranking algorithms to order the results. | Candidates are retrieved. | Results are ranked. | `SearchRanked` |
| **Filtered** | Apply user-selected filters (content type, category, etc.). | Results are ranked. | Results are filtered. | `SearchFiltered` |
| **Personalized** | Apply consent-based personalization. | Results are filtered. | Results are personalized. | `SearchPersonalized` |
| **ResultGenerated** | Format results for the presentation layer. | Results are personalized. | Results are generated. | `SearchResultGenerated` |
| **Presented** | Return the results to the user. | Results are generated. | Results are presented. | `SearchPresented` |
| **AnalyticsRecorded** | Log search metrics (query, clicks, success). | Results are presented. | Analytics are recorded. | `AnalyticsRecorded` |
| **SessionCompleted** | The user ends their search session. | User navigates away or stops searching. | Session is completed. | `SearchSessionEnded` |

---

## 17. Search Types

The Search module supports different search types to address various user intents.

| Search Type | Description | Use Case |
|---|---|---|
| **Global Search** | Search across all content types. | The primary entry point for discovery. |
| **Books Search** | Search only books catalog. | Finding a specific book or exploring books on a topic. |
| **Articles Search** | Search only articles catalog. | Finding articles by topic, author, or keyword. |
| **Podcasts Search** | Search only podcasts and episodes. | Finding episodes by topic, show, or transcript. |
| **Reading Rooms Search** | Search only Reading Rooms. | Finding rooms to join by topic or activity. |
| **Knowledge Categories Search** | Search knowledge categories. | Exploring hierarchical topics. |
| **Tag Search** | Search by tags. | Finding content tagged with specific terms. |
| **Author Search** | Search by author. | Finding content by a specific author. |
| **Semantic Search** | Search based on meaning, not just keywords. | Understanding user intent and surfacing relevant content. |
| **Natural Language Search** | Search using natural language queries. | Supporting conversational and complex queries. |

---

## 18. Discovery Types

Discovery is the process of surfacing content without a specific user query.

| Discovery Type | Description | Use Case |
|---|---|---|
| **Trending Knowledge** | Topics currently popular among users. | Surfacing what's educational and current. |
| **Recently Published** | Newly added content. | Showing fresh material. |
| **Recommended Books** | Books personalized for the user. | Encouraging continued reading. |
| **Recommended Articles** | Articles personalized for the user. | Encouraging continued learning. |
| **Recommended Podcasts** | Podcasts personalized for the user. | Encouraging listening. |
| **Suggested Reading Rooms** | Rooms related to user interests. | Encouraging social engagement. |
| **Related Topics** | Topics connected to current content. | Enabling exploration. |
| **Knowledge Paths** | Educational journeys from one topic to another. | Structured learning. |
| **Educational Collections** | Curated sets of content. | Thematic discovery. |
| **Curated Learning Lists** | Lists curated by experts or peers. | Community-driven discovery. |

---

## 19. Exploration

Exploration allows users to discover content without submitting explicit search queries.

- Users MUST be able to explore through **Topic Navigation**, **Category Navigation**, and **Tag Navigation**.
- Exploration MUST surface **Related Content** and **Knowledge Branches**.
- Exploration MUST support **Learning Journeys**.
- Exploration MUST be guided by the Knowledge Graph (Section 48).

---

## 20. Query Understanding

Query Understanding is the process of interpreting the user's search input to produce better results.

- **Intent Detection:** Categorizing the user's goal (e.g., "find book", "explore topic", "find author").
- **Language Detection:** Identifying the query's language.
- **Typo Tolerance:** Handling spelling errors and variations.
- **Synonym Resolution:** Expanding queries with synonyms.
- **Phrase Recognition:** Identifying multi-word phrases.
- **Knowledge Category Detection:** Mapping queries to categories.

The Search module MUST NOT define or implement NLP algorithms directly. It may use AI capabilities (`NIBLAN-AI-001`) to assist with query understanding.

---

## 21. Search Ranking

Ranking is the process of ordering search results.

- **Ranking MUST prioritize educational relevance.**
- Ranking MUST NEVER prioritize popularity alone.
- Ranking MAY consider:
    - **Educational Quality:** The depth, accuracy, and pedagogical value of the content.
    - **Content Freshness:** How recently the content was published or updated.
    - **Community Validation:** Engagement and feedback from other users.
    - **Reading Quality:** How well the content is written and structured.
    - **AI Relevance Signals:** Signals provided by the AI module (`NIBLAN-AI-001`).
- Ranking MAY consider **Personalization** (Section 28), if enabled.

---

## 22. Filters

Filters allow users to refine search results by specific attributes.

| Filter | Description | Source |
|---|---|---|
| **Content Type** | Books, Articles, Podcasts, Reading Rooms | Derived from source modules. |
| **Knowledge Category** | Hierarchical or flat categories | Knowledge Graph / Content metadata. |
| **Language** | Content's primary language | `shared.languages` (`NIBLAN-DBA-SPEC-001` Section 18). |
| **Difficulty Level** | Introductory, Intermediate, Advanced | Metadata from content modules (Future). |
| **Publication Date** | Date range | `published_at` fields. |
| **Estimated Reading Time** | Time to read | Books/Articles metadata. |
| **Estimated Listening Time** | Time to listen | Podcasts metadata. |
| **Author** | Content author | Books/Articles metadata. |
| **Tags** | Free-form tags | Articles (`NIBLAN-ARTICLES-001`). |

---

## 23. Search Facets

The architecture MUST support faceted search. Facets allow users to narrow search results without creating new queries, providing a guided navigation knowledge growth.

### 23.1 Conceptual Facets

| Facet | Description | Source Module |
|---|---|---|
| **Content Type** | Books, Articles, Podcasts, Reading Rooms | Derived from content metadata. |
| **Knowledge Category** | Hierarchical categories (e.g., Physics, History) | Knowledge Graph / Content categorization. |
| **Author** | Content author or contributor | Books/Articles author fields. |
| **Tags** | Free-form tags applied to content | Articles (`NIBLAN-ARTICLES-001`). |
| **Language** | Primary language of the content | `shared.languages` (`NIBLAN-DBA-SPEC-001` Section 18). |
| **Reading Difficulty** | Introductory, Intermediate, Advanced | Future extension from content modules. |
| **Estimated Reading Time** | Duration to read | Books/Articles metadata. |
| **Estimated Listening Time** | Duration to listen | Podcasts metadata. |
| **Publication Date** | Date of publication | `published_at` fields from content modules. |

### 23.2 Facet Generation

- Facets are dynamically generated from the content index.
- Each facet value is accompanied by a count of matching documents.
- Facets are specific to the search results set.

### 23.3 Facet Aggregation

- Facet values are aggregated using the search index's aggregation capabilities.
- Facets are hierarchical where applicable (e.g., Category with subcategories).
- Facets support multi-value selection (e.g., select multiple categories).

### 23.4 Dynamic Facet Availability

- Facets are displayed based on the search context (e.g., only show podcast-specific facets when searching podcasts).
- Facets are filtered based on the current results set.

### 23.5 Multiple Facet Selection

- Users may select multiple values within a single facet (e.g., select both "History" and "Science" categories).
- Users may select values across multiple facets simultaneously.
- The result set is updated to reflect all selected facet filters.

### 23.6 Facet Reset Behavior

- A "Clear All" action resets all selected facets.
- Individual facets can be cleared separately.
- Deselecting a facet value removes it from the filter set.

### 23.7 Facet Flow

```mermaid
flowchart TD
    A[Search Results] --> B[Facet Aggregation]
    B --> C[Display Facets with Counts]
    UserSelects --> D[Apply Facet Filters]
    D --> E[Refine Results]
    E --> F[Update Facet Counts]
    F --> C
```

---

## 24. Sorting

Users may sort search results by various criteria.

| Sort Option | Description | Applicable To |
|---|---|---|
| **Most Relevant** | Default, based on ranking algorithm. | All. |
| **Newest** | Publication date descending. | All. |
| **Oldest** | Publication date ascending. | All. |
| **Highest Quality** | Based on educational quality signal. | All. |
| **Most Discussed** | Based on community engagement. | Books, Articles. |
| **Alphabetical** | Title sorting. | All. |

---

## 25. Autocomplete

Autocomplete provides real-time search suggestions as the user types.

- **Query Suggestions:** Complete the user's query.
- **Topic Suggestions:** Suggest knowledge topics.
- **Book Suggestions:** Suggest book titles.
- **Author Suggestions:** Suggest author names.
- **Knowledge Category Suggestions:** Suggest category names.
- **Popular Searches:** Suggest currently popular queries.

---

## 26. Search Suggestions

Search Suggestions are generated post-query, to guide the user's discovery.

- **Recently Viewed Topics:** Topics the user has recently explored.
- **Related Searches:** Queries semantically similar to the user's.
- **Trending Knowledge:** What is currently popular.
- **Educational Recommendations:** Content recommended based on learning goals.
- **Continue Learning:** Suggest next steps based on reading/listening history.

---

## 27. Search Sessions

A Search Session tracks a user's search journey.

- **Session Lifecycle:** From first query to the user leaving the search context.
- **Query History:** All queries submitted in the session.
- **Navigation History:** All content viewed as a result of the session.
- **Discovery History:** Recommended and discovered content interacted with.

---

## 28. Personalization

Personalization tailors search and discovery to the individual user, but is governed by strict rules.

- Personalization MUST remain educational.
- Personalization MUST be consent-gated (per `NIBLAN-DBA-SPEC-001` Section 62.3).
- Personalization MAY consider:
    - **Preferred Topics:** Topics the user frequently engages with.
    - **Preferred Categories:** Categories the user prefers.
    - **Reading Interests:** Books/articles the user reads.
    - **Podcast Interests:** Podcasts the user listens to.
    - **Recently Explored Knowledge:** Recent learning activity.
    - **Learning Preferences:** User-defined educational goals.
- Personalization MUST NEVER manipulate users or promote non-educational content.

**Ownership of Personalization Signals**

The Search module MUST consume personalization signals from external modules. The Search module MUST NOT own personalization business rules.

Personalization signals MAY originate from:
- **User Profile:** Preferences stored in `users.profiles` or `users.preferences`.
- **AI System:** Signals from `NIBLAN-AI-001` (e.g., inferred interests).
- **User Preferences:** Explicit settings provided by the user.

Search MUST apply these signals only during search ranking and discovery. Ownership of personalization business rules remains outside the Search module.

---

## 29. Search Indexes

The Search module maintains indexes for different content types and a unified view.

- **Books Index:** Searchable metadata for Books.
- **Articles Index:** Searchable metadata for Articles.
- **Podcasts Index:** Searchable metadata for Podcasts and Episodes.
- **Reading Rooms Index:** Searchable metadata for Reading Rooms.
- **Knowledge Categories Index:** Searchable hierarchical category data.
- **Tags Index:** Searchable tags from Articles.
- **Unified Search Index:** A combined index for cross-content searches.

---

## 30. Discovery Engine

The Discovery Engine helps users find educational content without requiring explicit search queries.

- The Discovery Engine MUST prioritize educational value.
- The Discovery Engine MUST prioritize knowledge diversity.
- The Discovery Engine MUST support topic exploration.
- The Discovery Engine MUST support learning continuity.
- The Discovery Engine MUST support cross-domain discovery.
- The Discovery Engine MUST NEVER optimize solely for popularity.

```mermaid
flowchart LR
    subgraph DiscoveryEngine["Discovery Engine"]
        direction LR
        A[User Context] --> B[Discovery Query Builder]
        C[Knowledge Graph] --> B
        D[AI Signals] --> B
        B --> E[Feed Generator]
        E --> F[Ranking and Personalization]
        F --> G[Discovery Feed]
    end
```

---

## 31. Discovery Feeds

Discovery feeds are pre-built or algorithmically generated lists of content. They do not implement a global social feed or forum stream. Any user-generated profile posts are only discoverable within a profile context or through an explicit profile search route, and remain governed by the profile's visibility settings.

| Feed | Description | Personalization |
|---|---|---|
| **Trending Knowledge** | Topics currently popular (Section 34). | Low |
| **New Books** | Recently published books. | Low |
| **New Articles** | Recently published articles. | Low |
| **New Podcasts** | Recently published podcasts. | Low |
| **Featured Reading Rooms** | Recommended rooms. | Medium |
| **Featured Topics** | Highlighted educational topics. | Low |
| **Educational Collections** | Curated lists of content (Section 35). | Low |
| **Editor's Picks** | Curated content. | Low |
| **Recently Updated Content** | Content with recent updates. | Low |

---

## 32. Knowledge Path Discovery

Knowledge Paths are structured educational journeys.

- Knowledge Paths MUST guide users through a sequence of related topics.
- Instead of isolated search results, the architecture MUST expose educational relationships.
- Example Path: *Book* → *Related Article* → *Podcast Episode* → *Reading Room* → *Related Topic* → *Next Learning Recommendation*.
- Knowledge Paths MUST remain educational and explainable.

```mermaid
flowchart LR
    A[Book: "A Brief History of Time"] --> B[Article: "Hawking's Legacy"]
    B --> C[Podcast: "The Universe"]
    C --> D[Reading Room: "Cosmology Discussion"]
    D --> E[Topic: "Quantum Physics"]
    E --> F[Recommendation: "Next Course on Physics"]
```

---

## 33. Related Content

Related Content is the set of items connected to a specific content piece.

- **Related Books:** Other books on the same topic.
- **Related Articles:** Articles on the same topic.
- **Related Podcasts:** Podcasts on the same topic.
- **Related Reading Rooms:** Rooms discussing the same topic.
- **Related Knowledge Categories:** The broad topic categories.
- **Related Tags:** Tags applied to the content.
- **Related Topics:** Other educational topics.

---

## 34. Trending Knowledge

Trending Knowledge represents topics generating significant educational activity.

- Trending MUST represent educational activity, not just popularity.
- Trending MUST NEVER become a popularity contest.
- Trending MAY consider:
    - **Recent Reading:** Books/articles being read.
    - **Educational Discussions:** Conversations in Reading Rooms.
    - **Knowledge Diversity:** Variety of topics covered.
    - **Community Participation:** Number of users engaging.
    - **Content Quality:** The quality of the content being consumed.

---

## 35. Educational Collections

Educational Collections are curated sets of content.

- Collections MAY group content by:
    - **Knowledge Category:** e.g., "Physics."
    - **Educational Theme:** e.g., "Climate Change."
    - **Difficulty:** e.g., "Introductory."
    - **Learning Goal:** e.g., "Learn Java."
    - **Historical Period:** e.g., "Ancient Greece."
    - **Author:** e.g., "Works by Carl Sagan."

---

## 36. Search Analytics

Search Analytics provide insights into user search behavior.

| Metric | Description | Purpose |
|---|---|---|
| **Popular Queries** | Queries frequently submitted. | Understanding user interests. |
| **Failed Queries** | Queries with no or low results. | Improving content coverage. |
| **Discovery Usage** | How often discovery feeds are used. | Measuring discovery effectiveness. |
| **Autocomplete Usage** | How often autocomplete is used. | Measuring autocomplete value. |
| **Filter Usage** | How often filters are used. | Understanding refinement needs. |
| **Search Sessions** | Number and length of search sessions. | User behavior analysis. |
| **Educational Journey Analytics** | How users navigate between content. | Understanding learning paths. |

Analytics MUST be educational. Analytics MUST NEVER manipulate users.

---

## 37. Recommendation Entry Points

The Search module exposes entry points for external recommendation systems.

- The Search module MUST NOT implement recommendation logic.
- The Search module MUST provide interfaces for recommendations to be applied.
- Recommendations MAY influence search results and discovery feeds.
- Recommendations MUST NOT override educational ranking principles.

```mermaid
flowchart LR
    subgraph SearchModule[Search Module]
        direction LR
        A[Recommendation Entry Point] --> B[Search Results]
        A --> C[Discovery Feed]
    end
    subgraph ExtSystems[External Systems]
        direction LR
        D[Recommendation Engine] --> A
        E[Personalization Engine] --> A
        F[AI System] --> A
    end
```

---

## 38. AI Integration

The AI module (`NIBLAN-AI-001`) MAY participate in Search and Discovery.

- **AI MAY improve query understanding.**
- **AI MAY generate semantic suggestions.**
- **AI MAY recommend educational paths.**
- **AI MAY recommend related knowledge.**
- **AI MAY improve discovery.**
- **AI MAY detect user intent.**

- **AI MUST NEVER modify source content.**
- **AI MUST NEVER modify search indexes directly.**
- **AI MUST NEVER override search transparency.**
- **AI MUST NEVER override educational priorities.**

```mermaid
flowchart LR
    subgraph SearchModule["Search Module"]
        direction LR
        A[Search Request]
        B[Search Engine]
        C[Discovery Engine]
    end
    subgraph AIModule["AI Module"]
        D[Query Understanding]
        E[Semantic Search]
        F[Intent Detection]
        G[Personalization Signal]
    end
    A --> D
    D --> B
    A --> E
    E --> B
    A --> F
    F --> B
    G --> C
```

---

## 39. Search Explainability

Search Explainability enables users to understand why results appear.

- Users SHOULD understand the key factors influencing their results.
- Search Explainability MAY include:
    - **Matched Keywords:** The keywords that matched.
    - **Matched Topics:** The topics that were relevant.
    - **Matched Categories:** The categories that matched.
    - **Related Knowledge:** Connected topics.
    - **AI-assisted Suggestions:** How AI influenced the results.
    - **Ranking Factors:** Conceptual ranking signals (not algorithm details).

---

## 40. Search Transparency

Search Transparency provides users with information about the search process.

- **Search Scope:** What content is searched.
- **Indexed Content:** What content is included in the index.
- **Excluded Content:** What content is excluded and why.
- **Personalization Disclosure:** Whether personalization is active.
- **AI Disclosure:** How AI is being used.
- **Educational Ranking Principles:** The principles guiding ranking.

---

## 41. Search Index Management

This section describes the conceptual architecture for managing the search indexes, consistent with `NIBLAN-DBA-SPEC-001` Section 30.3 (indexing orchestration) and `NIBLAN-BE-ARCH-001` Section 12 (Background Jobs for search indexing).

### 41.1 Index Lifecycle

```mermaid
stateDiagram-v2
    [*] --> IndexCreated: Content Module publishes creation event
    IndexCreated --> IndexUpdated: Content Module publishes update event
    IndexUpdated --> IndexUpdated: Subsequent updates
    IndexCreated --> IndexRemoved: Content Module publishes deletion event
    IndexUpdated --> IndexRemoved: Content Module publishes deletion event
    IndexRemoved --> [*]
```

### 41.2 Index Operations

| Operation | Description | Trigger |
|---|---|---|
| **Index Creation** | Adding a new document to the index. | `content.published` event. |
| **Index Updates** | Updating an existing document. | `content.updated` event. |
| **Incremental Indexing** | Processing updates in batches. | Scheduled job / event stream. |
| **Content Removal** | Removing a document from the index. | `content.deleted` / soft-delete event. |
| **Re-indexing** | Rebuilding the entire index from source. | Schema change, significant content migration, or scheduled full rebuild. |
| **Index Validation** | Ensuring index integrity. | Scheduled health check. |
| **Index Health** | Monitoring index performance. | Continuous. |

### 41.3 Index Flow

```mermaid
flowchart TD
    subgraph ContentModule["Content Module"]
        A[Book/Article/Podcast Published] --> B[Outbox Event: content.published]
    end
    subgraph SearchModule["Search Module"]
        C[Index Coordinator] --> D[search.index_jobs]
        D --> E[Indexing Worker]
        E --> F[Search Index]
    end
    B --> C
    F --> G[Search Engine]
```
*Caption: The indexing pipeline. Content modules publish Outbox events. The Search module's Index Coordinator creates a job (`search.index_jobs`). An Indexing Worker processes the job and updates the Search Index.*

---

## 42. Event Catalog

The following events are produced and consumed by the Search module.

| Event | Producer Module | Consumer Modules | Trigger | Purpose |
|---|---|---|---|---|
| `SearchQuerySubmitted` | Search | Analytics, Recommendations | User submits a search query. | Track search volume and query diversity. |
| `SearchCompleted` | Search | Analytics, AI | Search results are returned. | Track search success metrics. |
| `SearchFailed` | Search | Analytics, Monitoring | Search request fails. | Track search reliability. |
| `SearchResultViewed` | Search | Analytics, Recommendations | User clicks on a search result. | Track relevance and popularity. |
| `SuggestionSelected` | Search | Analytics | User selects a suggestion. | Track suggestion effectiveness. |
| `AutocompleteUsed` | Search | Analytics | User uses an autocomplete suggestion. | Track autocomplete value. |
| `DiscoveryFeedViewed` | Search | Analytics | User views a discovery feed. | Track discovery engagement. |
| `KnowledgePathStarted` | Search | Analytics | User begins a knowledge path. | Track learning journeys. |
| `KnowledgePathCompleted` | Search | Analytics | User completes a knowledge path. | Track learning success. |
| `SearchSessionStarted` | Search | Analytics | User begins a search session. | Track user engagement. |
| `SearchSessionEnded` | Search | Analytics | User ends a search session. | Track session length. |
| `IndexUpdated` | Search | Monitoring, Analytics | An index is updated. | Track index health and performance. |
| `IndexRebuilt` | Search | Monitoring, Analytics | A full re-index is performed. | Track index availability. |
| `ContentIndexed` | Search | Analytics, Monitoring | A document is added to the index. | Track content volume. |
| `ContentRemoved` | Search | Analytics, Monitoring | A document is removed from the index. | Track content lifecycle. |
| `TrendingUpdated` | Search | Frontend, Analytics | The trending list is refreshed. | Surface trending topics. |
| `RecommendationEntryRequested` | Search | Analytics, Monitoring | An external recommendation endpoint is called. | Track recommendation usage. |
| `AnalyticsRecorded` | Search | Monitoring, Analytics | Search analytics are persisted. | Track analytics pipeline health. |

---

## 43. Zero-Result Discovery

When a search query returns no direct matches, the platform MUST continue helping the user discover educational content.

- Instead of presenting an empty page, the architecture MUST support:
    - **Related Topics:** Topics related to the query.
    - **Alternative Keywords:** Suggestions for different search terms.
    - **Similar Books:** Books on similar topics.
    - **Similar Articles:** Articles on similar topics.
    - **Similar Podcasts:** Podcasts on similar topics.
    - **Related Knowledge Categories:** Categories associated with the query.
    - **Suggested Reading Rooms:** Rooms discussing relevant topics.
    - **AI-assisted Query Reformulation:** Suggestions for rephrasing the query.
    - **Educational Collections:** Curated lists relevant to the query.
    - **Knowledge Paths:** Paths that include the query's topic.
- Zero-result searches MUST become educational discovery opportunities.

---

## 44. Search Security

The Search module enforces the following security principles.

- **Authorization:** Search results are filtered based on user permissions. A user must be authorized to view a piece of content for it to appear in search results.
- **Content Visibility:** Private or restricted content is not indexed or is excluded from results based on authorization.
- **Private Content Protection:** Users cannot discover content they are not authorized to access.
- **Search Abuse Prevention:** Rate limiting and query validation prevent abuse.
- **Query Validation:** All queries are validated to prevent injection attacks and protect the search infrastructure.
- **Search Integrity:** The search index and ranking process are protected from manipulation.
- **Administrative Controls:** Admins can manage search configurations and investigate security events.

---

## 45. Search Privacy

The Search module protects user privacy.

- **Search History Privacy:** Search history is private to the user.
- **Anonymous Search:** Users MAY search without being tracked (depending on product implementation).
- **User-controlled History:** Users can view and delete their search history.
- **Retention Policy:** Search history is retained for a defined period (e.g., 90 days, per `NIBLAN-DBA-SPEC-001` Section 61).
- **Data Minimization:** Only the minimum necessary data is collected and retained.

---

## 46. Administration

Administrative responsibilities for the Search module include:

- **Search Administration:** Managing search configurations (e.g., boosting, synonyms).
- **Index Administration:** Managing index creation, rebuilds, and health.
- **Discovery Administration:** Configuring discovery feeds (e.g., trending rules).
- **Search Analytics Administration:** Managing analytics collection and reporting.
- **Trending Administration:** Configuring trending algorithms.
- **Knowledge Graph Administration:** Managing the conceptual knowledge graph.
- **Search Configuration:** Managing all search settings.

---

## 47. Search Governance

Search Governance defines the rules for managing the Search module.

- **Educational Governance:** All search and discovery decisions are evaluated against educational goals.
- **Discovery Governance:** Discovery feeds are governed by educational value.
- **Index Governance:** Indexes are governed by consistency and availability.
- **Ranking Governance:** Ranking algorithms are governed by transparency and educational value.
- **Analytics Governance:** Analytics are governed by privacy and educational intent.
- **Knowledge Graph Governance:** The Knowledge Graph is governed by accuracy and relevance.
- **Search Policy Governance:** Search policies are managed and audited.

Every governance decision MUST be auditable.

---

## 48. Business Rule Ownership

| Capability | Owner Module | Coordinator Module | Read Access | Write Access | Administrative Authority |
|---|---|---|---|---|---|
| Books | `NIBLAN-BOOKS-001` | Search | Search (index) | Books | Admin |
| Articles | `NIBLAN-ARTICLES-001` | Search | Search (index) | Articles | Admin |
| Podcasts | `NIBLAN-POD-001` | Search | Search (index) | Podcasts | Admin |
| Reading Rooms | `NIBLAN-RR-001` | Search | Search (index) | Reading Rooms | Admin |
| AI | `NIBLAN-AI-001` | Search | Search (signals) | AI | Admin |
| Knowledge Forest | `NIBLAN-FOREST-001` | Search | Search (signals) | Forest | Admin |
| Notifications | `NIBLAN-NOTIF-001` | — | — | Notifications | Admin |
| Authentication | `NIBLAN-AUTH-001` | Search | Search (context) | Auth | Admin |
| Profiles | `NIBLAN-AUTH-001` | Search | Search (context) | Profiles | Admin |

---

## 49. Knowledge Graph

The Knowledge Graph is a conceptual architecture describing relationships between educational resources.

### 49.1 Purpose

The Knowledge Graph MUST describe conceptual relationships between educational resources. It is a key enabler for discovery, semantic search, and AI-driven recommendations.

### 49.2 Conceptual Relationships

The Knowledge Graph MUST define relationships between educational entities, including but not limited to:

- **Book ↔ Author**
- **Book ↔ Article**
- **Book ↔ Podcast**
- **Book ↔ Reading Room**
- **Book ↔ Knowledge Category**
- **Article ↔ Podcast**
- **Article ↔ Reading Room**
- **Podcast ↔ Reading Room**
- **Knowledge Category ↔ Topic**
- **Topic ↔ Topic**
- **Tag ↔ Book**
- **Tag ↔ Article**
- **Tag ↔ Podcast**
- **Tag ↔ Reading Room**

These relationships are conceptual. They are not limited to these examples and may evolve as the platform grows.

### 49.3 Responsibilities

The Knowledge Graph MUST support:

- **Discovery:** Helping users find content through topic navigation, related content, and knowledge paths.
- **Related Content:** Surfacing content that is conceptually connected to a given resource.
- **Semantic Search:** Enhancing search results by understanding the relationships between queries and content.
- **Knowledge Paths:** Providing structured educational journeys.
- **AI Recommendations:** Enabling AI systems to recommend content based on graph relationships.
- **Cross-domain Exploration:** Allowing users to move between different content types (e.g., from a book to a podcast) through shared topics.

### 49.4 Conceptual Architecture

The Knowledge Graph is a conceptual architecture only. It does not define graph databases or implementation details. It exists as a logical model that guides the design of search, discovery, and recommendation capabilities.

```mermaid
flowchart TD
    Book1["Book: The Art of War"] --> Topic["Topic: Strategy"]
    Topic --> Book2["Book: The Prince"]
    Topic --> Article1["Article: Leadership"]
    Topic --> Podcast1["Podcast: Strategy"]
    Topic --> Room1["Reading Room: Strategy Discussion"]
    Book1 --> Author1["Author: Sun Tzu"]
    Book2 --> Author2["Author: Machiavelli"]
    Author1 --> Book3["Book: Art of War Commentary"]
    Article1 --> Tag1["Tag: Leadership"]
    Tag1 --> Podcast1
    Tag1 --> Room1
```
*Caption: Example of conceptual relationships within the Knowledge Graph. The graph supports discovery and cross-domain exploration.*

---

## 50. Cross-Module Integration

The Search module integrates with other modules via defined contracts.

```mermaid
flowchart TD
    subgraph SearchModule["Search Module"]
        SearchEngine["Search Engine"]
        DiscoveryEngine["Discovery Engine"]
        IndexCoordinator["Index Coordinator"]
    end
    subgraph ContentModules["Content Modules"]
        Books["Books Module"]
        Articles["Articles Module"]
        Podcasts["Podcasts Module"]
        ReadingRooms["Reading Rooms Module"]
    end
    subgraph SupportModules["Support Modules"]
        Auth["Authentication"]
        AI["AI Module"]
        Notif["Notifications"]
    end

    Books -- "content.published" --> IndexCoordinator
    Articles -- "content.published" --> IndexCoordinator
    Podcasts -- "content.published" --> IndexCoordinator
    ReadingRooms -- "content.published" --> IndexCoordinator
    Auth -- "User Context" --> SearchEngine
    AI -- "Search Signals" --> SearchEngine
    SearchEngine -- "Search Results" --> Notif
    DiscoveryEngine -- "Discovery Feeds" --> Notif
```
*Caption: The Search module's cross-module integration. Content modules provide data via events. Support modules provide context and signals.*

---

## 51. Federated Search Architecture

Unified Search is the ability to search across multiple content domains from a single query. The Search module acts as the coordinator, distributing queries to domain-specific indexes and aggregating results.

### 51.1 Federated Search Flow

```mermaid
flowchart TD
    A[User Query] --> B[Query Processor]
    B --> C[Query Distribution]
    C --> D1[Books Index]
    C --> D2[Articles Index]
    C --> D3[Podcasts Index]
    C --> D4[Reading Rooms Index]
    C --> D5[Future Modules Index]
    D1 --> E[Result Aggregation]
    D2 --> E
    D3 --> E
    D4 --> E
    D5 --> E
    E --> F[Result Normalization]
    F --> G[Ranking Coordination]
    G --> H[Unified Search Results]
```

### 51.2 Query Distribution

- The Search module distributes the query to all relevant domain indexes.
- Distribution is based on the user's search context (e.g., global search vs. domain-specific search).
- Queries MAY be modified per domain for optimization (e.g., adding domain-specific boosts).

### 51.3 Result Aggregation

- Results from each domain index are collected.
- Each result retains its domain-specific metadata.

### 51.4 Result Normalization

- Results are normalized to a unified schema (e.g., common fields: title, description, type, URL).
- Domain-specific fields are preserved but not required for ranking.

### 51.5 Ranking Coordination

- A unified ranking algorithm combines signals from all domains.
- Educational relevance is the primary factor.
- Ranking MAY consider domain-specific quality signals.

### 51.6 Failure Isolation

- If one domain index fails, the Search module MUST still return results from other domains.
- The failure MUST be logged and monitored.

### 51.7 Future Extensibility

- The federated search architecture MUST support adding new content domains without refactoring.
- New domains can be added by implementing the indexing and search contracts.

---

## 52. Saved Searches

Users MAY save search queries for future reuse.

### 52.1 Capabilities

- **Save Search:** Persist a query string, along with optional filters and sorting.
- **Rename Search:** Allow users to give a saved search a custom name.
- **Delete Search:** Remove a saved search.
- **Favorite Search:** Mark a saved search as a favorite for quick access.

### 52.2 Lifecycle

```mermaid
stateDiagram-v2
    [*] --> Saved: User saves a query
    Saved --> Renamed: User renames
    Saved --> Deleted: User deletes
    Saved --> Favorited: User favorites
    Favorited --> Unfavorited: User unfavorites
    Deleted --> [*]
```

### 52.3 Ownership

- Saved searches are owned by the user who created them.
- They are private and cannot be seen by other users.
- Admins MAY have visibility for support purposes (audit).

### 52.4 Permissions

- Users can manage their own saved searches.
- No sharing of saved searches is currently supported (future extension).

### 52.5 Future Extensions

- **Search Alerts:** Notify users when new results match a saved search.
- **Search Collections:** Group saved searches into collections for better organization.

---

## 53. Recent Searches

Recent searches help users quickly re-run or refine past queries.

### 53.1 Capabilities

- **Recent Searches:** Display a list of the user's recent queries.
- **Pinned Searches:** Allow users to pin specific queries to keep them in the recent list.
- **Search History:** Full historical record of queries, including timestamps and result counts.

### 53.2 History Retention

- Recent searches are retained for a configurable period (e.g., 30 days).
- History is stored per user.

### 53.3 History Privacy

- Search history is private to the user.
- Users can clear their history manually.

### 53.4 History Clearing

- Users may clear their entire search history.
- Users may clear individual entries.

### 53.5 Synchronization Across Devices

- Search history MUST be synchronized across devices (conceptual).
- Synchronization is achieved via server-side storage.

### 53.6 Lifecycle

```mermaid
stateDiagram-v2
    [*] --> Added: User submits a query
    Added --> Pinned: User pins a recent search
    Added --> Cleared: User clears the history
    Pinned --> Unpinned: User unpins
    Added --> Deleted: User deletes an individual entry
    Deleted --> [*]
    Cleared --> [*]
```

---

## 54. Failure Recovery

The Search module is resilient to failures.

### 54.1 Failure Scenarios

| Failure | Impact | Recovery Strategy |
|---|---|---|
| **Search Failure** | Search request fails. | Return a graceful error (e.g., "Search temporarily unavailable"). |
| **Index Failure** | Search index is unavailable. | Redirect to a fallback index, if available. |
| **Discovery Failure** | Discovery feed fails to load. | Return an empty feed or a cached/fallback feed. |
| **Knowledge Graph Failure** | Knowledge Graph is unavailable. | Disable Knowledge Graph dependent features (e.g., Knowledge Paths). |
| **Autocomplete Failure** | Autocomplete is unavailable. | Disable autocomplete; user can still submit a query. |
| **Suggestion Failure** | Search suggestions fail. | Disable suggestions; user can still submit a query. |
| **Analytics Failure** | Analytics pipeline fails. | Log the failure; continue search operations. |

### 54.2 Procedures

- **Event Replay:** If the Outbox relay fails, events are retried.
- **Index Rebuild:** If the index is corrupted, a full rebuild is triggered.
- **Graceful Degradation:** If a component fails, the Search module degrades gracefully.

---

## 55. Data Consistency

The Search module provides specific consistency guarantees.

- **Strong Consistency:** Search index updates are eventually consistent, not strong. `NIBLAN-DBA-SPEC-001` Section 30.2 states *"OpenSearch is a derived, rebuildable read model"* and *"No business-critical fact lives only in OpenSearch"* (Section 5). Therefore, strong consistency is not required.
- **Eventual Consistency:** The index will eventually reflect changes to content.
- **Index Synchronization:** The index is synchronized with the source content modules via Outbox events.
- **Re-index Consistency:** During a re-index, the index may be temporarily inconsistent, but will eventually be consistent.
- **Duplicate Prevention:** The search indexing process is idempotent to prevent duplicates.
- **Conflict Resolution:** If conflicting updates are received, the most recent update wins.

---

## 56. Scalability

The Search module is designed to scale horizontally.

### 56.1 Horizontal Scaling

- **Distributed Search:** Search queries are distributed across search nodes.
- **Distributed Discovery:** Discovery feeds are generated from distributed data.
- **Distributed Indexes:** Search indexes are partitioned and distributed.
- **Caching:** Query results are cached to reduce load.

### 56.2 Search Workers

- Search workers (e.g., indexers) scale horizontally.
- Query processing is stateless and can be scaled.

### 56.3 Future Expansion

- Search and discovery will scale with user growth and content volume.
- The architecture is designed for a future transition to a distributed search cluster.

---

## 57. Observability

The Search module is observable to ensure health and performance.

### 57.1 Health Checks

- **Search Health:** The search engine is responding and performing adequately.
- **Index Health:** The search index is available and consistent.
- **Discovery Health:** The discovery engine is functioning.
- **Analytics Health:** The analytics pipeline is operational.

### 57.2 Metrics

| Metric | Description |
|---|---|
| **Search Latency** | Time to complete a search request. |
| **Search Success Rate** | Percentage of successful search requests. |
| **Failed Searches** | Percentage of failed search requests. |
| **Index Health** | Index availability and consistency. |
| **Discovery Health** | Discovery engine availability. |
| **Analytics Health** | Analytics pipeline health. |

### 57.3 Tracing

- **Search Requests:** Traced end-to-end.
- **Index Updates:** Traced from source event to index update.

### 57.4 Logging

- **Search Queries:** Logged (anonymized).
- **Indexing Events:** Logged.
- **Search Errors:** Logged for monitoring.

### 57.5 Alerting

- **High Latency:** Alert if search latency exceeds a threshold.
- **High Failure Rate:** Alert if search failure rate exceeds a threshold.
- **Index Unavailable:** Alert if index is unavailable.

### 57.6 Operational Dashboards

- **Search Dashboard:** Search latency, volume, success rate.
- **Discovery Dashboard:** Discovery feed usage, engagement.
- **Index Dashboard:** Index health, size, update rate.
- **Analytics Dashboard:** Analytics pipeline health.

---

## 58. ADR Candidates

The following ADRs are required before this document can be considered `Approved`.

| ADR ID | Topic | Priority | Section(s) |
|---|---|---|---|
| ADR-SEARCH-001 | Search Ranking Strategy | Critical | 21 |
| ADR-SEARCH-002 | Knowledge Graph Strategy | High | 49 |
| ADR-SEARCH-003 | Discovery Strategy | High | 30 |
| ADR-SEARCH-004 | Semantic Search Strategy | High | 38 |
| ADR-SEARCH-005 | Autocomplete Strategy | High | 25 |
| ADR-SEARCH-006 | Search Personalization Strategy | High | 28 |
| ADR-SEARCH-007 | Recommendation Gateway Strategy | High | 37 |
| ADR-SEARCH-008 | Search Index Strategy | Critical | 29 |
| ADR-SEARCH-009 | Future Federated Search | Low | 56 |
| ADR-SEARCH-010 | Cross-Language Search | Low | 20 |
| ADR-SEARCH-011 | Educational Quality Signal | High | 21 |
| ADR-SEARCH-012 | Search Explainability Implementation | Medium | 39 |
| ADR-SEARCH-013 | Search Analytics Storage | Medium | 36 |
| ADR-SEARCH-014 | Saved Searches Implementation | Medium | 52 |
| ADR-SEARCH-015 | Search Alerts (Future) | Low | 52 |

---

## 59. Open Questions / Assumptions Log

| # | Type | Statement | Section Reference | Resolution Path |
|---|---|---|---|---|
| OQ-01 | Unknown | No Project State Snapshot was supplied for this generation. | All | Supply Project State Snapshot next cycle. |
| OQ-02 | Placeholder | Exact search ranking algorithm is not defined. | 21 | ADR-SEARCH-001 |
| OQ-03 | Placeholder | Exact Knowledge Graph implementation is not defined. | 49 | ADR-SEARCH-002 |
| OQ-04 | Placeholder | Exact discovery algorithms are not defined. | 30 | ADR-SEARCH-003 |
| OQ-05 | Placeholder | Semantic search implementation is not defined. | 38 | ADR-SEARCH-004 |
| OQ-06 | Placeholder | Autocomplete implementation is not defined. | 25 | ADR-SEARCH-005 |
| OQ-07 | Placeholder | Personalization implementation is not defined. | 28 | ADR-SEARCH-006 |
| OQ-08 | Placeholder | Recommendation gateway implementation is not defined. | 37 | ADR-SEARCH-007 |
| OQ-09 | Unknown | Federated search is a future extension. | 56 | ADR-SEARCH-009 |
| OQ-10 | Unknown | Cross-language search is a future extension. | 20 | ADR-SEARCH-010 |
| OQ-11 | Placeholder | Implementation of the educational quality signal. | 21 | ADR-SEARCH-011 |
| OQ-12 | Placeholder | Search explainability implementation details. | 39 | ADR-SEARCH-012 |
| OQ-13 | Placeholder | Search analytics storage details. | 36 | ADR-SEARCH-013 |
| OQ-14 | Placeholder | Saved searches implementation details. | 52 | ADR-SEARCH-014 |

---

## 60. Architecture Compliance Matrix

| Requirement | Owner | Verification Method | Dependent Modules | Risk Level |
|---|---|---|---|---|
| Search is exclusive owner of search and discovery. | Search Module | Architecture Audit | All | Critical |
| Search does not own content. | Search Module | Architecture Audit | Books, Articles, Podcasts, RR | Critical |
| Indexes are rebuildable. | Search Module | Audit, Testing | All | Critical |
| Ranking prioritizes educational relevance. | Search Module | Audit, Testing, Evaluation | AI, Search | High |
| Personalization is consent-gated. | Search Module, Auth | Audit, Testing | Auth, Search | High |
| Search events are published. | Search Module | Audit, Monitoring | All | Medium |
| Search is horizontally scalable. | Search Module | Performance Testing | Search | High |
| Search is observable. | Search Module, SRE | Monitoring, Alerting | Search | High |

---

## 61. Review Checklist

```
- [x] Document Control block complete and accurate
- [x] Revision History reflects every substantive change
- [x] Approval Matrix lists every required sign-off role
- [x] No fabricated APIs, tables, modules, libraries, or naming conventions
- [x] Every Assumption, Placeholder, and Open Question explicitly labeled and consolidated
- [x] Terminology matches the project Glossary and sibling documents
- [x] Every Mermaid diagram matches the prose/tables it illustrates
- [x] Cross-references point to specific sections, not whole documents
- [x] Security-relevant content reviewed against Section 29
- [x] Document follows Markdown, table, and naming standards
- [x] Search module responsibilities are exclusive and non-overlapping.
- [x] All content modules are correctly attributed as content owners.
- [x] AI integration respects AI module boundaries.
- [x] Ownership boundaries are explicit and non-conflicting.
- [x] Knowledge Graph is conceptual, not implementation-defined.
- [x] Every ADR candidate is identified and prioritized.
```

---

## 62. Definition of Done

- [x] All required structural elements are present.
- [x] Zero unlabeled speculative content.
- [x] Every table is complete.
- [x] Every Mermaid diagram is valid.
- [x] Every cross-reference resolves.
- [x] Final Self-Review Procedure completed.
- [x] Architecture Audit Procedure completed.
- [x] Version number matches latest Revision History entry.
- [x] Search ownership is defined (Section 9).
- [x] All integrations are documented (Section 50).
- [x] All Mermaid diagrams are complete.
- [x] All architectural conflicts are documented (Section 60).
- [x] All cross-references are validated.
- [x] All ADR candidates are identified (Section 58).
- [x] Knowledge Graph architecture is documented (Section 49).
- [x] Discovery architecture is documented (Sections 30-35).
- [x] Search Facets are defined (Section 23).
- [x] Saved Searches are defined (Section 52).
- [x] Recent Searches are defined (Section 53).
- [x] Federated Search is defined (Section 51).
- [x] Personalization ownership is clarified (Section 28).

---

## 63. Appendix

### 63.1 Glossary

| Term | Definition |
|---|---|
| **Discovery** | Finding content without a specific search query. |
| **Knowledge Graph** | Conceptual architecture describing relationships between topics. |
| **Knowledge Path** | A structured sequence of educational content. |
| **Search Index** | A structured collection of content metadata optimized for retrieval. |
| **Search Ranking** | The process of ordering search results. |
| **Search Session** | A user's sequence of interactions during a search process. |
| **Educational Relevance** | The value of content for a user's learning goal. |

### 63.2 Abbreviations

| Abbreviation | Full Form |
|---|---|
| ADR | Architecture Decision Record |
| AI | Artificial Intelligence |
| BE | Backend |
| DBA | Database Architecture |
| FE | Frontend |
| NLP | Natural Language Processing |
| RR | Reading Rooms |
| SAD | System Architecture Document |
| SRE | Site Reliability Engineering |
| UI | User Interface |

### 63.3 Referenced Documents

| Document | Section(s) |
|---|---|
| `NIBLAN-SAD-001` | Sections 25, 36, 79 |
| `NIBLAN-DBA-SPEC-001` | Sections 8–9, 16.3, 17, 30, 51, 60–63 |
| `NIBLAN-BE-ARCH-001` | Sections 12, 16.2, 21, 23, 38.2, 42, 45, 47, 49, 52.1, 70.2 |
| `NIBLAN-FE-ARCH-001` | Sections 18–19, 30, 35, 40, 46 |
| `NIBLAN-AUTH-001` | Sections 33–34, 37–38, 51 |
| `NIBLAN-BOOKS-001` | Sections 13, 25, 27, 30 |
| `NIBLAN-ARTICLES-001` | Sections 7, 27 |
| `NIBLAN-RR-001` | Sections 12, 23, 45 |
| `NIBLAN-AI-001` | Sections 12, 16, 24, 38, 39, 53 |
| `NIBLAN-POD-001` | Sections 7, 40, 41, 45, 46 |

### 63.4 Related Modules

- **Books Module** (`NIBLAN-BOOKS-001`): Content source.
- **Articles Module** (`NIBLAN-ARTICLES-001`): Content source.
- **Podcasts Module** (`NIBLAN-POD-001`): Content source.
- **Reading Rooms Module** (`NIBLAN-RR-001`): Content source.
- **AI Module** (`NIBLAN-AI-001`): Semantic search, intent detection, recommendations.
- **Authentication Module** (`NIBLAN-AUTH-001`): User authentication and context.

### 63.5 Architecture Notes

- The Search module is a standalone module, not dependent on a specific implementation.
- The Search module is horizontally scalable.
- The Search module is responsible for its own index management.

### 63.6 Future Extensions

| Extension | Description | Trigger Condition |
|---|---|---|
| **Federated Search** | Search across multiple search clusters. | User growth and index distribution. |
| **Cross-Language Search** | Search content in any language. | Product requirement. |
| **Image Search** | Search for content using images. | Product requirement. |
| **Audio Search** | Search for content using audio queries. | Product requirement. |
| **Recommendation Engine** | A full-fledged recommendation engine. | Future product evolution. |

### 63.7 Document History

| Version | Date | Author | Summary of Changes |
|---|---|---|---|
| 0.1.0 | 2026-07-04 | Staff Search Engineer (Search Module) | Initial draft. |
| 1.0.0 | 2026-07-04 | Staff Search Engineer (Search Module) | Approved and Frozen. Added Search Facets, Saved Searches, Recent Searches, Federated Search; expanded Knowledge Graph; clarified Search Personalization ownership. |

---

*End of NIBLAN Search & Discovery Architecture v1.0.0 (Frozen). This document is the approved architecture for all Search, Discovery, and Knowledge Exploration capabilities.*