# NIBLAN AI System Architecture

## 1. Document Control

> **ADR** = Architecture Decision Record — a documented choice about a significant architectural concern.


| Field | Value |
|---|---|
| Document Title | NIBLAN AI System Architecture |
| Document Code | NIBLAN-AI-001 |
| Version | 0.1.0 |
| Owner | Staff AI Systems Engineer (AI Module) — role, not a named individual |
| Audience | Backend Engineering, AI Systems Engineering, Frontend Engineering, QA, Product, DevOps/SRE |
| Related Documents | `NIBLAN-PROMPT-MASTER-001` (governing), `NIBLAN-SAD-001` (Tier 2, Frozen), `NIBLAN-DBA-SPEC-001` (Tier 3, Approved), `NIBLAN-BE-ARCH-001` (Tier 4, Draft v1.1.0), `NIBLAN-FE-ARCH-001` (Tier 5, Approved v1.0.0), `NIBLAN-AUTH-001` (Draft v0.1.0), `NIBLAN-BOOKS-001` (Draft v0.1.0) |
| Storage Location | `docs/09-AI-System.md` |
| Review Cycle | Quarterly, or on any breaking change to `ai.*` schema, the Outbox Event Catalog, the Provider Abstraction Layer boundary, or the Internal AI Contract shape |

### Document Ownership Block (Master Prompt Appendix A.8)

| Field | Value |
|---|---|
| Document Owner | Staff AI Systems Engineer (AI Module) |
| Technical Reviewer(s) | Principal Software Architect, Staff Backend Engineering Lead |
| Architecture Reviewer | Principal Software Architect |
| Final Approver | Principal Software Architect |
| Current Status | Draft |
| Current Version | 0.1.0 |
| Last Review Date | 2026-06-30 |
| Next Scheduled Review | [PLACEHOLDER: confirm cadence start date on entry to In Review] |

---

## 2. Revision History

| Version | Date | Author | Summary |
|---|---|---|---|
| 0.1.0 | 2026-06-30 | Staff AI Systems Engineer | Initial draft. Generated under `NIBLAN-PROMPT-MASTER-001` v1.1.0 against six supplied Tier 2–6 source documents. |

---

## 3. Approval Matrix

| Role | Scope | Status |
|---|---|---|
| Staff AI Systems Engineer — Document Owner | Full document | Pending |
| Principal Software Architect | AI Architecture, Provider Abstraction, Module Boundaries | Pending |
| Chief Database Architect | `ai.*` schema consistency | Pending |
| Staff Backend Engineering Lead | Internal AI Contracts, Events, Performance | Pending |
| Head of Security | Security, Privacy, Prompt Safety, Moderation | Pending |
| Enterprise Documentation Director | Structure, formatting, cross-document consistency | Pending |

> **Status:** This document is `Draft`, version `0.1.0`. It has not yet passed its full Definition of Done (Section 79) and must not be implemented against without further review per Master Prompt Section 19.

---

## 4. Table of Contents

5. Document Generation Notes
6. Vision
7. Purpose
8. Scope
9. Out of Scope
10. AI Philosophy
11. Engineering Principles
12. AI Principles
13. AI Governance
14. Provider Independence
15. Technology Neutrality
16. AI Capability Registry
17. AI Capability Ownership
18. AI Evolution Strategy
19. Responsible AI Principles
20. AI System Overview
21. AI Capability Map
22. AI Services
23. AI Components
24. AI Gateway
25. AI Orchestrator
26. Context Builder
27. Memory System
28. Conversation Management
29. Prompt Lifecycle
30. Prompt Governance
31. Prompt Versioning
32. Model Abstraction Layer
33. Provider Abstraction
34. Tool Calling Architecture
35. AI Workflows
36. Conversation Lifecycle
37. Retrieval Architecture
38. RAG Architecture
39. Embedding Architecture
40. Vector Search Integration
41. Knowledge Retrieval
42. Recommendation Engine Integration
43. Reading Assistant
44. Quiz Generation
45. Flashcard Generation
46. Summary Generation
47. Explanation Generation
48. Personalization
49. AI Search Integration
50. Knowledge Forest Integration
51. Books Integration
52. Articles Integration
53. Reading Rooms Integration
54. Authentication Integration
55. Security
56. Privacy
57. Prompt Injection Defense
58. Jailbreak Resistance
59. Moderation
60. Guardrails
61. Hallucination Mitigation
62. AI Failure Handling
63. Cost Optimization
64. Rate Limiting
65. Caching Strategy
66. Performance Targets
67. Scalability
68. Observability
69. Metrics
70. Logging
71. Tracing
72. Monitoring
73. Testing Strategy
74. Evaluation Strategy
75. ADR Candidates
76. AI Architectural Decision Candidates
77. Future Evolution
78. Cross-References
79. Glossary
80. Review Checklist
81. Definition of Done
82. Open Questions / Assumptions Log
83. Appendix

---

## 5. Document Generation Notes (Architecture Conflict Detection)

This section satisfies the Project State Engine (Master Prompt §47) and Architecture Conflict Detection (Master Prompt §49) requirements. No formal Project State Snapshot was supplied (logged as OQ-01 in Section 82).

### 5.1 Approved Technology Baseline for this Document

The following facts about the AI system are established in approved or Frozen source documents and are used throughout this specification without hedging:

| Fact | Source | Tier |
|---|---|---|
| AI service runtime: Python FastAPI microservice, adjacent to Go backend, communicating via internal HTTP/SSE | `NIBLAN-SAD-001` §37, `NIBLAN-BE-ARCH-001` §12, §39.2 | Tier 2 (Frozen), Tier 4 |
| AI persistence: `ai.*` schema (7 tables) in PostgreSQL | `NIBLAN-DBA-SPEC-001` §25 | Tier 3 (Approved) |
| v1 embedding storage: pgvector HNSW index in `ai.embeddings` (`vector(1536)`) | `NIBLAN-DBA-SPEC-001` §25.4 | Tier 3 (Approved) |
| Cost accounting: `ai.usage_logs`, partitioned monthly | `NIBLAN-DBA-SPEC-001` §25.4 | Tier 3 (Approved) |
| AI session Knowledge Score source type: `'ai_session'` in `knowledge score.knowledge_score_source_type` enum | `NIBLAN-DBA-SPEC-001` §26.3 | Tier 3 (Approved) |
| Authoritative Outbox event: `ai.message_exchanged` | `NIBLAN-DBA-SPEC-001` §25.6 | Tier 3 (Approved) |
| Personalization consent gate: `users.preferences.ai_personalization_opt_in` | `NIBLAN-DBA-SPEC-001` §20.4, §62.3 | Tier 3 (Approved) |
| Conversation retention: 3 years or until account deletion | `NIBLAN-DBA-SPEC-001` §61 | Tier 3 (Approved) |
| AI stream first-token performance target: < 800ms | `NIBLAN-SAD-001` §1421 (perf matrix) | Tier 2 (Frozen) |
| OTel tracing across Go→Python boundary via W3C traceparent | `NIBLAN-BE-ARCH-001` §52, `NIBLAN-SAD-001` §47 | Tier 2/4 |
| Go backend → AI service: synchronous HTTP outbound call (not an Outbox event) | `NIBLAN-BE-ARCH-001` §39.2 | Tier 4 |

### 5.2 Architecture Conflicts Identified

**Conflict AC-AI-01 — Major: Provider specificity in Frozen document vs. provider-independence requirement**

`NIBLAN-SAD-001` Section 81 (Tier 2, Frozen) contains a "AI Model Management Matrix" naming specific models (illustratively: GPT-4o-mini, GPT-4o, Claude 3.5 Haiku, Llama-3-70B, Mistral-7B) and Section 37 of the same Frozen document names Qdrant as the vector DB in flow diagrams. These names appear in a Frozen Tier 2 document. However, the Document Request for this specification, the Master Prompt's Technology Governance (§21A), and the AI System's own architectural mandate require provider independence and technology neutrality.

**Disposition (Not Blocking):** `NIBLAN-SAD-001`'s specific model and provider names are read as illustrative examples of the *kind* of capability required at each routing tier, not as ratified technology decisions — the Frozen document itself carries no ADR ratifying any specific LLM vendor. The Master Prompt's Technology Stack (§5) does not list any LLM provider, any embedding provider, or Qdrant. Per the Technology Governance rule (§21A), any technology not on the approved stack requires an ADR before it is considered ratified. This document therefore:
- Treats `NIBLAN-SAD-001` §81's model names as planning illustratives, not locked choices.
- Treats Qdrant as a referenced candidate for the future vector store migration path (per `NIBLAN-DBA-SPEC-001` §25.4's migration note) but not an approved v1 component.
- Uses [PLACEHOLDER] for all provider/model/SDK/orchestration-framework selections.
- Notes the specific models and Qdrant as ADR candidates (Section 76).

**Conflict AC-AI-02 — Minor: Qdrant vs. pgvector for embedding storage**

`NIBLAN-SAD-001` Section 37 illustrates Qdrant as the vector DB. `NIBLAN-DBA-SPEC-001` Section 25.4 (Tier 3, Approved — governs "all schema, persistence, and data-modeling facts" per Master Prompt §50.1) establishes `ai.embeddings` with pgvector (`vector(1536)`, HNSW index) as the v1 embedding store, explicitly noting a "documented migration path to a dedicated vector store... if query latency at scale demands it." Per the Source of Truth Hierarchy, the Tier 3 Approved DBA spec governs schema facts; this document uses pgvector as the v1 embedding store and treats a dedicated vector store (Qdrant or any other) as the planned migration path per §25.4.

**Conflict AC-AI-03 — Minor: AI module in Go monolith vs. Python FastAPI**

The Go monolith has an `internal/modules/ai/` package (`NIBLAN-BE-ARCH-001` §16.2) and a separate Python FastAPI AI service (`NIBLAN-SAD-001` §37, Frozen). These coexist: the Go module is the client-facing interface layer and persistence manager (writing to `ai.*` tables, enforcing quota), while the Python service owns the LLM completion, embedding generation, and RAG pipeline. This split is established and Frozen; this document respects it throughout. The Go-to-Python boundary contract is `[PLACEHOLDER: to be defined in this document's Section 22 and ratified via ADR]` per `NIBLAN-BE-ARCH-001` §39.2's own placeholder.

---
---

## 6. Vision

NIBLAN's AI system exists to make every reader meaningfully smarter after every session. It does this by weaving an AI companion throughout the learning journey — explaining difficult passages, generating quizzes, building flashcards, summarizing chapters, recommending the next best piece of content, and connecting new knowledge to the reader's growing Knowledge Forest — without ever requiring any other module to know or care which AI provider, model, or framework powers these capabilities at any given moment. The AI System is the single, stable architectural layer between the platform's business logic and the rapidly evolving world of AI providers and models.

---

## 7. Purpose

This document is the single architectural source of truth governing every AI capability across the NIBLAN platform. It defines:

- The AI system's internal architecture, component model, and data flows.
- The Internal AI Contracts that all business modules consume instead of talking directly to any AI provider.
- The Provider Abstraction Layer that insulates the platform from vendor lock-in.
- The governance, safety, moderation, and privacy posture of every AI capability.
- The cross-module integration contracts with Books, Articles, Reading Rooms, Knowledge Forest, Search, Notifications, Knowledge Score, Achievements, and Authentication.
- The observability, cost, performance, and scalability requirements the AI system must satisfy.

Every future module and capability that involves AI MUST reference this document rather than independently defining AI behavior, provider selection, prompt management, context handling, or safety guardrails. This is NOT an implementation guide. This is NOT a prompt engineering reference. This is the architecture.

---

## 8. Scope

This specification owns:

- AI Gateway — the single entry point for all AI requests from the Go backend.
- AI Orchestrator — the component responsible for routing, sequencing, and coordinating AI capabilities.
- Prompt Lifecycle and Governance — how prompts are authored, versioned, deployed, and retired.
- Context Assembly and Context Management — how per-request context is built and size-managed.
- Memory System — how conversational and long-term memory is maintained.
- Conversation Management — lifecycle of `ai.conversations` and `ai.messages`.
- Model Abstraction Layer and Provider Abstraction — vendor-neutral interfaces for model calls.
- Tool Calling Architecture — the pattern by which AI capabilities invoke structured external tools.
- RAG Architecture — the retrieve-then-generate pipeline for grounded responses.
- Embedding Architecture and Vector Search — generating and querying semantic embeddings.
- Every named AI Capability (Reading Assistant, Quiz Generation, Flashcards, Summaries, Explanations, Recommendations, etc.).
- AI Safety: Moderation, Guardrails, Hallucination Mitigation, Prompt Injection Defense, Jailbreak Resistance.
- AI Telemetry, Logging, Metrics, Cost Tracking.
- Internal AI Contracts with all consuming modules.

---

## 9. Out of Scope

Per Master Prompt §41 and Module Boundary rules (`NIBLAN-DBA-SPEC-001` §17):

- Specific prompt wording, system prompt text, or few-shot examples — these are operational artifacts stored in `ai.assistants.system_prompt`, not architecture.
- LLM provider selection, SDK selection, or model parameter tuning (temperature, top-p, max_tokens) — these are ADR-gated technology choices (Section 76), not architecture.
- Vector database vendor selection beyond the approved v1 pgvector implementation — ADR Required.
- Specific embedding model or tokenizer selection — ADR Required.
- Orchestration framework selection (e.g., any named workflow library) — ADR Required.
- REST endpoint contracts or OpenAPI specifications — these belong to a future `NIBLAN-API-SPEC-001` (Tier 7).
- `ai.*` schema table and column redefinition — `NIBLAN-DBA-SPEC-001` §25 is canonical.
- Backend Go package structure beyond what is needed to describe the Go↔Python boundary — `NIBLAN-BE-ARCH-001` §16 is canonical.
- Front-end component structure — `NIBLAN-FE-ARCH-001` is canonical.
- Content ownership: Books, Articles, Podcasts, Reading Rooms, or any other module's own data remains owned by that module; AI is a consumer, not an owner, of that content.

---

## 10. AI Philosophy

NIBLAN's AI philosophy rests on six commitments, applied to every AI capability without exception:

**Augmentation, not replacement.** AI capabilities exist to deepen human understanding — explaining, surfacing, connecting, and testing — never to replace the reader's own engagement with the material. AI answers questions; it does not pre-answer questions the reader has not yet asked.

**Groundedness over fluency.** Every AI output that makes a claim about content (summaries, explanations, quizzes, citations) must be traceable to a retrieved source passage. Fluent-sounding but ungrounded fabrications are the primary failure mode NIBLAN's architecture is designed to prevent (Section 61).

**Privacy by default.** A reader's private data — annotations, reading progress, personal notes — is never sent to an AI model without explicit, documented consent. The boundary between what flows into an AI prompt and what does not is defined architecturally, not left to per-feature discretion.

**Provider independence as a first-class requirement.** No business module, feature, or capability is architecturally coupled to any specific AI provider, model family, or vendor SDK. The ability to swap, add, or remove an AI provider must never require changes outside the AI system's own boundary.

**Transparency.** Users always know they are interacting with AI. AI-generated content is always marked as such. The platform never presents AI output as authored by a human or as an authoritative source without grounding.

**Measurable quality.** AI capabilities are not shipped without an agreed evaluation strategy (Section 74). Latency, cost, accuracy, safety, and user satisfaction are tracked as first-class metrics (Section 69).

---

## 11. Engineering Principles

The AI system follows the project-wide Engineering Principles (Master Prompt §4) with no deviation, and adds four AI-specific engineering principles:

| Principle | Statement |
|---|---|
| E1 — Abstraction First | Every AI capability is defined as an internal contract; no business module imports from or references any provider-specific library. |
| E2 — Fail Gracefully | AI capability failures must degrade to a defined fallback state (Section 62), never to an unhandled error that breaks the non-AI reading knowledge growth. |
| E3 — Cost-Aware Design | Every AI capability carries a cost envelope. Any capability whose per-call cost is unbounded or unestimated is not releasable (Section 63). |
| E4 — Auditability | Every AI model call is logged to `ai.usage_logs` and every conversation turn to `ai.messages`. No AI call may bypass this audit trail (Master Prompt §36, `NIBLAN-DBA-SPEC-001` §25.4). |

---

## 12. AI Principles

| Principle | Statement | Enforcement Point |
|---|---|---|
| AP-1 — Single Gateway | All AI requests from any business module enter the AI system through the AI Gateway (Section 24). No module calls a model directly. | Architecture boundary; code-review gate |
| AP-2 — Prompt Ownership | The AI System is the sole owner of all prompts. Business modules supply context; they never supply raw prompt strings. | Internal AI Contract definition |
| AP-3 — Context Isolation | One user's context never influences another user's response. Context Assembly (Section 26) is scoped strictly per-account. | Context Builder design |
| AP-4 — Data Minimization | Only the minimum data required to fulfill an AI capability is assembled into context. The full set of "what data MAY go into an AI prompt" is defined explicitly per capability (Section 51–53). | Capability specification |
| AP-5 — Model Agnosticism | Prompts, context structures, and retrieval pipelines are authored without assumptions about any specific model's context window, tokenization, or response format. | Prompt Governance (Section 30) |
| AP-6 — Consent Gate | The `users.preferences.ai_personalization_opt_in` flag (`NIBLAN-DBA-SPEC-001` §62.3) governs whether conversation content may be used for personalization; default is opt-in with a prominent toggle. The AI system checks this flag before any personalization-adjacent context is assembled. | Context Builder |
| AP-7 — Grounding Required for Claims | Any capability that makes factual claims about content (summaries, explanations, quizzes, citations) must go through the RAG pipeline (Section 38) and attribute its claims to retrieved sources. Ungrounded claim capabilities are not approved. | Capability Registry (Section 16) |
| AP-8 — Safety Before Capability | Input moderation runs before capability invocation. Output safety checking runs before response delivery. Neither is optional per-capability. | AI Gateway (Section 24) |

---

## 13. AI Governance

### 13.1 Governance Model

The AI System adopts a three-tier governance model:

- **Architecture Governance** (this document and its successors): defines what AI capabilities exist, how they are structured, what data they may use, and what safety constraints they must satisfy.
- **Prompt Governance** (`ai.assistants` records, versioned in the `ai-service/prompts/` directory per `NIBLAN-SAD-001` §81): defines the specific prompts that implement each capability. Prompt changes go through a review process that does not require an architecture-level document change, but must not violate any constraint defined here.
- **Provider Governance** (ADR-gated): defines which models and vendors are active at any point in time. Provider changes require an ADR and must leave all business modules unaffected.

### 13.2 Governance Responsibilities

| Concern | Owner | Change Process |
|---|---|---|
| AI Capability definition | AI Systems Engineering | Architecture revision (new version of this document) |
| Prompt content | AI Systems Engineering + Product | Prompt review process, stored in `ai.assistants` and version-controlled in `ai-service/prompts/` |
| Model/provider selection | Principal Architect + AI Lead | ADR → Provider Governance record |
| Cost budget per capability | Product + Engineering | Capability registration update |
| Safety policy | Head of Security + AI Lead | Architecture revision for structural changes; operational update for threshold tuning |
| Data-in-prompt policy | Head of Security + Chief Database Architect | Architecture revision (Master Prompt §29) |

### 13.3 AI Transparency

User-facing transparency requirements, per Master Prompt §36:

- Every AI-generated response surface must carry a visual or textual indication that the content is AI-generated. The specific UI treatment is `[PLACEHOLDER: confirm with Product and NIBLAN-FE-ARCH-001's subsequent revision]`, but the architectural requirement is non-negotiable.
- Conversational interfaces (Reading Assistant, Ask AI) are unambiguously presented as AI, not as human experts.
- AI-generated summaries, explanations, and quizzes are labelled with their source grounding (the chapter/article section they were generated from), not merely with "AI-generated."

---

## 14. Provider Independence

Provider independence is a first-class architectural requirement for NIBLAN's AI system. No business module — Books, Articles, Reading Rooms, Knowledge Forest, Search, Notifications, Knowledge Score, Achievements, or Tournaments — may depend on any of the following directly:

- Any named LLM provider or its SDK
- Any embedding provider or its SDK
- Any vector database or its client library
- Any AI orchestration framework or its abstractions
- Any prompt management service
- Any AI safety/moderation service provider

All of these dependencies are encapsulated inside the AI system boundary, behind the Internal AI Contracts defined in Section 22.

### 14.1 Provider Replacement Guarantee

A future replacement, addition, or removal of any AI provider, embedding model, or vector store MUST NOT require any change to:

- The Books module (`NIBLAN-BOOKS-001`)
- The Articles module
- The Reading Rooms module
- The Knowledge Forest / Knowledge Score / Achievements modules
- The Search module
- The Notifications module
- The Tournaments module
- The Authentication module

The only components that change on a provider swap are: the Model Abstraction Layer (Section 32), the Provider Adapter implementation (Section 33), and the relevant `ai.assistants` records.

### 14.2 Technology Replacement Strategy

```mermaid
flowchart TD
    A["Business Module\n(e.g., Books)"] --> B["Internal AI Contract\n(stable, versioned)"]
    B --> C["AI Gateway"]
    C --> D["AI Orchestrator"]
    D --> E["Model Abstraction Layer\n(provider-neutral interface)"]
    E --> F1["Provider Adapter A\n[PLACEHOLDER]"]
    E --> F2["Provider Adapter B\n[PLACEHOLDER]"]
    E --> F3["Local Model Adapter\n[PLACEHOLDER]"]
    F1 -.->|"swap without\nbusiness-module change"| F2
```
*Caption: The Provider Abstraction pattern ensures that provider swaps occur entirely within the Model Abstraction Layer and its adapters. Business modules see only the stable Internal AI Contract.*

---

## 15. Technology Neutrality

The following technology classes are required capabilities for the AI system. No selection has been ratified for any of them; each requires an ADR before an implementation may be committed. This document defines the *requirements* each technology must satisfy, never the specific technology:

| Capability Class | Functional Requirement | Performance Requirement | Security Requirement |
|---|---|---|---|
| LLM Provider | Text completion (synchronous and streaming), function calling, structured output | First token < 800ms (SAD §1421); consistent behavior under retry | No raw PII in transit; TLS 1.3 in transit; provider data-processing agreements reviewed by Legal |
| Embedding Provider | Fixed-dimension dense vector generation from text; stable dimensionality across model versions | Embedding generation latency < 500ms per call for v1 | No PII in text passed unless explicitly consented; same transport security as LLM |
| v1 Vector Store | Already approved: pgvector HNSW in `ai.embeddings` (`NIBLAN-DBA-SPEC-001` §25.4) | Nearest-neighbor recall sufficient for v1 RAG quality targets; migration path to dedicated store documented | Covered by existing PostgreSQL security posture |
| Future Vector Store | ANN (Approximate Nearest Neighbor) search over millions of vectors; horizontal scale; sub-100ms p99 query | ADR Required | ADR Required |
| AI Orchestration Framework | Prompt chaining, tool invocation, retry handling, streaming support | Must not add > 50ms overhead to a baseline completion call | Must not transmit context outside the NIBLAN network perimeter |
| Content Moderation | Input and output classification for toxicity, PII exposure, prompt injection indicators | Synchronous in-band moderation at < 200ms p99 | ADR Required; provider must offer data isolation |

Each cell marked `ADR Required` is a candidate in Section 76.

---

---

## 16. AI Capability Registry

The Capability Registry is the authoritative list of every AI capability that NIBLAN's AI system owns. A capability not in this registry must not be built against the AI system's Internal Contracts. A new capability requires an update to this document (a versioned revision) before implementation.

| Capability ID | Capability Name | Status | Grounding Required | Data Sent to Model | Consuming Modules |
|---|---|---|---|---|---|
| AI-CAP-001 | Ask AI (Open Q&A) | Approved Concept | Yes — RAG over chapter/article text | Book/chapter context, user question | Books, Articles |
| AI-CAP-002 | Explain | Approved Concept | Yes | Passage text, surrounding context | Books, Articles |
| AI-CAP-003 | Summarize | Approved Concept | Yes | Chapter or article body text | Books, Articles |
| AI-CAP-004 | Translate | Approved Concept | Yes (source text is the ground) | Text to translate; target language | Books, Articles |
| AI-CAP-005 | Rewrite | Approved Concept | Yes | Source passage | Books, Articles |
| AI-CAP-006 | Quiz Generation | Approved Concept | Yes | Chapter/article text | Books, Articles, Tournaments |
| AI-CAP-007 | Flashcard Generation | Approved Concept | Yes | Chapter/article text | Books, Articles |
| AI-CAP-008 | Reading Companion | Approved Concept | Yes | Book context, reader progress context, reading question | Books |
| AI-CAP-009 | Vocabulary Assistant | Approved Concept | Yes | Word in context | Books, Articles |
| AI-CAP-010 | Concept Simplification | Approved Concept | Yes | Complex passage | Books, Articles |
| AI-CAP-011 | Citation Assistance | Approved Concept | Yes | Retrieved passage with source metadata | Books, Articles |
| AI-CAP-012 | Recommendation | Planned — boundary owned by Search (`NIBLAN-DBA-SPEC-001` §17, §30.6); AI provides embedding similarity signal only | Partial — embedding similarity | `ai.embeddings` nearest-neighbor results | Search |
| AI-CAP-013 | Semantic Search | Approved Concept | Yes — via vector similarity | Query embedding; `ai.embeddings` results | Search |
| AI-CAP-014 | Context Awareness | Architectural Capability (not user-facing) | N/A | Conversation history, `ai.conversations.context` | All conversational capabilities |
| AI-CAP-015 | Long Conversation Handling | Architectural Capability | N/A | Windowed/summarized conversation history | All conversational capabilities |
| AI-CAP-016 | Session Recovery | Architectural Capability | N/A | `ai.conversations`, `ai.messages` | All conversational capabilities |
| AI-CAP-017 | Conversation History | Approved Concept | N/A | Derived from `ai.messages` | All conversational capabilities |

> **Data Minimization note (Master Prompt §36, AP-4):** The "Data Sent to Model" column above defines the ceiling. No implementation may send more data than what the capability's row specifies without a versioned revision to this registry. Private reader data (bookmarks, highlights, personal notes) is excluded from every row above, consistent with `NIBLAN-BOOKS-001` §21 and the Data Classification posture at `NIBLAN-DBA-SPEC-001` §60.

---

## 17. AI Capability Ownership

This section defines the ownership model for every AI capability. Business modules consume AI capabilities; they do not own them. The AI System is the single architectural owner of every AI capability.

### 17.1 Ownership Principle

```mermaid
flowchart LR
    BM["Business Module\n(Books, Articles, Reading Rooms,\nKnowledge Forest, Search...)"] -->|"Invokes via\nInternal AI Contract"| AIS["AI System\n(single owner of all\nAI capabilities)"]
    AIS -->|"Returns structured\nAI output"| BM
    note1["Business modules define WHAT they need.\nAI System defines HOW it is delivered."]
```

**Rule:** No business module may own, fork, or independently implement any AI capability already registered in Section 16. If a module requires an AI behavior not listed in Section 16, the correct path is a new Capability Registry entry, not a local implementation.

### 17.2 AI Capability Ownership Matrix

| AI Capability | Owning Module | Consuming Modules | Source of Truth | Responsible Team | Architectural Notes |
|---|---|---|---|---|---|
| Ask AI | AI System | Books, Articles, Reading Rooms | This document, §24–25 | AI Systems Engineering | Goes through AI Gateway → Orchestrator → RAG pipeline |
| Summarization | AI System | Books, Articles | This document, §46; `ai.generated_content` cache | AI Systems Engineering | Cached in `ai.generated_content` (kind='summary'); keyed by source_version_hash |
| Explanation | AI System | Books, Articles | This document, §47 | AI Systems Engineering | Always RAG-grounded; not cached by default (session-scoped) |
| Translation | AI System | Books, Articles | This document, §47; `ai.generated_content` cache | AI Systems Engineering | Cached in `ai.generated_content` (kind='translation', target_language_id set) |
| Rewrite | AI System | Books, Articles | This document, §47 | AI Systems Engineering | Not cached; inline, session-scoped |
| Flashcard Generation | AI System | Books, Articles | This document, §45 | AI Systems Engineering | Output is structured JSON; validated against a schema before delivery |
| Quiz Generation | AI System | Books, Articles, Tournaments | This document, §44 | AI Systems Engineering | Output is structured JSON; schema-validated; consumed by Tournaments for competitive use |
| Reading Assistant | AI System | Books | This document, §43 | AI Systems Engineering | Requires active book context in `ai.conversations.context` |
| Semantic Search | AI System | Search | This document, §49; `ai.embeddings` | AI Systems Engineering | AI provides the vector similarity signal; Search owns ranking and result ordering |
| Recommendation | AI System (embedding signal only) | Search (owns ranking) | `NIBLAN-DBA-SPEC-001` §30.6 | AI Systems Engineering + Search Engineering | AI does NOT own recommendation end-to-end; it supplies embedding similarity; Search owns the final recommendation surface |
| Citation Assistance | AI System | Books, Articles | This document, §47 | AI Systems Engineering | Surfaces retrieved passage metadata; never invents citation data |
| Vocabulary Assistant | AI System | Books, Articles | This document, §16 (AI-CAP-009) | AI Systems Engineering | Word-in-context query; goes through standard RAG pipeline |
| Concept Simplification | AI System | Books, Articles | This document, §16 (AI-CAP-010) | AI Systems Engineering | Passage-scoped; grounding required |
| Conversation Management | AI System | All conversational capabilities | This document, §28; `ai.conversations`, `ai.messages` | AI Systems Engineering | Business modules never write to `ai.messages` directly |
| Context Assembly | AI System | Internal (AI Gateway, Orchestrator) | This document, §26 | AI Systems Engineering | Business modules supply context *inputs*; Context Builder assembles the prompt context |
| Memory | AI System | Internal (Conversation Management) | This document, §27 | AI Systems Engineering | Short-term: conversation window. Long-term: Future Evolution (§77) |
| RAG | AI System | All grounded capabilities | This document, §38 | AI Systems Engineering | Retrieve-then-generate; no grounded capability may bypass this pipeline |
| Embeddings | AI System | Search (via vector similarity), RAG pipeline | This document, §39; `ai.embeddings` | AI Systems Engineering | Business modules never call embedding APIs directly; AI System owns all embedding generation |
| AI Personalization | AI System | All capabilities (read from `ai_personalization_opt_in`) | `NIBLAN-DBA-SPEC-001` §62.3 | AI Systems Engineering | Gated by consent; AI System checks the flag; business modules do not gate this independently |

---

## 18. AI Evolution Strategy

### 18.1 Capability Maturity Stages

| Stage | Definition | Entry Criteria | Exit Criteria |
|---|---|---|---|
| Concept | Capability identified and registered | Entry in Section 16 | Architecture section written; data contract defined |
| Approved Concept | Architecture defined; no implementation | Section in this document complete | ADR resolving all technology choices; evaluation strategy defined |
| In Development | Implementation underway | ADR approved; evaluation baseline set | All evaluation gates met; safety review passed |
| Released | Live in production | Evaluation gates met; monitoring in place | — |
| Deprecated | Planned for removal | Successor capability identified | All consumers migrated; removal scheduled |

### 18.2 Reusable AI Patterns

The following patterns are established as the canonical, reusable building blocks for every AI capability built on this platform. Any capability that deviates from a pattern requires explicit architectural justification.

| Pattern | Description | Applicable Capabilities |
|---|---|---|
| Grounded RAG Pattern | Retrieve → Filter → Assemble Context → Generate → Validate groundedness | Ask AI, Explain, Summarize, Quiz, Flashcards, Citation, Vocabulary, Concept Simplification |
| Cached Generation Pattern | Grounded RAG Pattern + cache result in `ai.generated_content` keyed by `source_version_hash` | Summarize, Translate |
| Structured Output Pattern | Grounded RAG Pattern + JSON schema enforcement on model output | Quiz Generation, Flashcard Generation |
| Conversation Window Pattern | Maintain rolling window of `ai.messages` within token budget; summarize older turns | Reading Companion, Ask AI (multi-turn) |
| Embedding Similarity Pattern | Embed query → nearest-neighbor search over `ai.embeddings` → return ranked source IDs | Semantic Search, Recommendation signal |
| Context-Scoped Pattern | All requests carry a `context` object (`{book_id, chapter_id}` or `{article_id}`) that gates retrieval to the relevant source | All reading-context capabilities |

---

## 19. Responsible AI Principles

Per Master Prompt §36, responsible AI governance must be architecturally embedded, not a retrofit.

| Principle | Architectural Implementation |
|---|---|
| Fairness | Evaluation strategy (Section 74) includes consistency testing across content languages and formats. No ranking or recommendation capability may consume demographic attributes as a signal without explicit architectural approval and an ADR. |
| Transparency | All AI-generated surfaces must be labelled (Section 13.3). `ai.assistants.description` is user-visible context for what an assistant does. |
| Safety | Input moderation and output safety checks are mandatory for all capabilities (Section 59, 60). |
| Privacy | Data-in-prompt policy is defined per-capability in Sections 43–52 (Section 17.2). Private reader data is excluded by default (AP-4). |
| Accountability | Every model call is logged to `ai.usage_logs` (Master Prompt §36; `NIBLAN-DBA-SPEC-001` §25.4). User feedback is collected via `ai.feedback`. |
| Human Oversight | Flagged/removed AI-generated content goes through the same Admin moderation queue as other content (`NIBLAN-DBA-SPEC-001` §31). |
| Consent | Personalization is gated by `users.preferences.ai_personalization_opt_in` (Section 48, AP-6). |

---

## 20. AI System Overview

NIBLAN's AI system spans two runtimes:

1. **Go AI Module** (`internal/modules/ai/`, `NIBLAN-BE-ARCH-001` §16.2): The client-facing, persistence-owning, quota-enforcing half. It receives requests from other Go modules via the Internal AI Contract, enforces authentication/authorization and rate limits, reads from and writes to all `ai.*` tables, and proxies requests to the Python AI service.

2. **Python FastAPI AI Service** (`ai-service/`, `NIBLAN-SAD-001` §37, Frozen): The model-interacting, RAG-executing, embedding-generating half. It owns the LLM completion calls, embedding generation, vector store queries, and RAG pipeline execution. It is a separate Kubernetes deployment adjacent to the Go backend.

```mermaid
flowchart TD
    subgraph GoMonolith["Go Modular Monolith"]
        BM["Business Module\n(Books / Articles / Reading Rooms / ...)"]
        GAI["Go AI Module\n(internal/modules/ai/)"]
        BM -->|"Internal AI Contract\n(no provider coupling)"| GAI
    end

    subgraph PythonAI["Python FastAPI AI Service"]
        GW["AI Gateway"]
        ORCH["AI Orchestrator"]
        CB["Context Builder"]
        MAL["Model Abstraction Layer"]
        RAG["RAG Pipeline"]
        EMB["Embedding Service"]
    end

    subgraph Storage["Persistence (NIBLAN-DBA-SPEC-001 §25)"]
        AIDB[("PostgreSQL\nai.* schema")]
        REDIS[("Redis\nAI cache")]
        PGVEC[("pgvector HNSW index\nai.embeddings")]
    end

    subgraph External["External (All via Provider Adapter — ADR Required)"]
        LLM["[PLACEHOLDER]\nLLM Provider"]
        EMB_PROV["[PLACEHOLDER]\nEmbedding Provider"]
    end

    GAI -->|"Synchronous HTTP / SSE\n(NIBLAN-BE-ARCH-001 §39.2)"| GW
    GAI <--> AIDB
    GAI <--> REDIS

    GW --> ORCH
    ORCH --> CB
    ORCH --> RAG
    ORCH --> EMB
    CB --> AIDB
    RAG --> PGVEC
    ORCH --> MAL
    MAL -->|"Provider Adapter"| LLM
    EMB -->|"Provider Adapter"| EMB_PROV
    EMB --> PGVEC
```
*Caption: The two-runtime AI system. The Go AI Module enforces the contract, owns persistence, and proxies; the Python AI Service owns the intelligence pipeline. All external model calls go through the Model Abstraction Layer's Provider Adapters, never from a business module or Go module directly.*

---

## 21. AI Capability Map

```mermaid
mindmap
  root((AI System))
    Reading Capabilities
      Ask AI
      Reading Companion
      Explain
      Vocabulary Assistant
      Concept Simplification
    Generation Capabilities
      Summarize
      Translate
      Rewrite
      Quiz Generation
      Flashcard Generation
      Citation Assistance
    Discovery Capabilities
      Semantic Search
      Recommendation Signal
      AI Personalization
    Conversation Infrastructure
      Conversation Management
      Memory System
      Context Assembly
      Session Recovery
      Long Conversation Handling
    Retrieval Infrastructure
      RAG Pipeline
      Embedding Generation
      Vector Search
      Knowledge Retrieval
    Safety Infrastructure
      Input Moderation
      Output Safety Check
      Prompt Injection Defense
      Guardrails
      Hallucination Mitigation
```
*Caption: The complete AI capability map. Leaves under "Reading Capabilities" and "Generation Capabilities" are user-facing; the remaining leaves are architectural infrastructure capabilities that implement the user-facing ones.*

---

## 22. AI Services

The Go-to-Python internal contract defines the stable interface between the Go AI Module and the Python FastAPI AI Service. This contract is `[PLACEHOLDER: exact request/response shapes are to be defined by this document's architecture and ratified via ADR before implementation — per NIBLAN-BE-ARCH-001 §39.2's own explicit placeholder]`. The following defines the contract's structural requirements, not its wire format.

### 22.1 Internal AI Request Structure

Every request from the Go AI Module to the Python AI Service carries:

| Field | Type | Description |
|---|---|---|
| `capability_id` | string (AI-CAP-xxx) | Which registered capability to invoke |
| `conversation_id` | UUID | Reference to the active `ai.conversations` row (for conversational capabilities; null for one-shot) |
| `account_id` | UUID | The requesting account (for usage tracking) |
| `context` | object | The capability-specific context (book_id, chapter_id, article_id, etc.) |
| `input` | string | The user's text input or the source content (depending on capability) |
| `request_id` | string | Correlation ID for distributed tracing (W3C traceparent format) |
| `assistant_id` | UUID | Reference to the `ai.assistants` row that governs this invocation |

### 22.2 Internal AI Response Structure

| Field | Type | Description |
|---|---|---|
| `output` | string or structured object | The AI-generated output (text, JSON for Quiz/Flashcard capabilities) |
| `groundings` | array | Source references used in RAG retrieval (source_type, source_id, passage excerpt) |
| `tokens_used` | integer | Total tokens consumed by this invocation (for `ai.usage_logs`) |
| `model_used` | string | The model name that serviced the request (for `ai.messages.model_used`) |
| `latency_ms` | integer | Python-side processing latency |
| `from_cache` | boolean | Whether the response was served from `ai.generated_content` cache |

### 22.3 Communication Protocol

Per `NIBLAN-BE-ARCH-001` §39.2 and `NIBLAN-SAD-001` §37 (Frozen): Go backend → Python AI service via synchronous HTTP (internal Kubernetes network). Streaming responses are delivered via Server-Sent Events (SSE). gRPC is a future candidate if service extraction occurs, per `NIBLAN-BE-ARCH-001` §64's own note, but is not the current approved protocol.

---

## 23. AI Components

The AI system's internal components, their responsibilities, and their relationships:

| Component | Runtime | Responsibility |
|---|---|---|
| AI Gateway | Python FastAPI AI Service | Entry point: authenticates the internal request, applies rate limiting, routes to the Orchestrator |
| AI Orchestrator | Python FastAPI AI Service | Routes to the correct capability pipeline; manages retry, fallback, and capability chaining |
| Context Builder | Python FastAPI AI Service | Assembles the model-ready prompt context from the incoming request's context object |
| Memory System | Go AI Module + Python AI Service | Short-term: loads `ai.messages` conversation window; long-term: [PLACEHOLDER / ADR Required] |
| Model Abstraction Layer | Python FastAPI AI Service | Provider-neutral interface to all LLM completions |
| Provider Adapter | Python FastAPI AI Service | Provider-specific implementation of the Model Abstraction Layer interface |
| Embedding Service | Python FastAPI AI Service | Generates and stores vector embeddings; queries pgvector for nearest neighbors |
| RAG Pipeline | Python FastAPI AI Service | Orchestrates embed-query → retrieve → filter → context-inject → generate |
| Safety Filter | Python FastAPI AI Service | Input moderation before generation; output safety check before delivery |
| Guardrails Engine | Python FastAPI AI Service | Structural and content constraints applied to outputs |
| Usage Logger | Go AI Module | Writes to `ai.usage_logs` after every invocation |
| Cache Manager | Go AI Module | Reads/writes `ai.generated_content` and Redis AI cache |

---

## 24. AI Gateway

The AI Gateway is the single mandatory entry point for all AI requests originating from the Go AI Module. No request reaches the AI Orchestrator without passing through the Gateway.

```mermaid
flowchart TD
    A["Go AI Module\n(internal/modules/ai/)"] -->|"HTTP / SSE\nrequest_id, account_id,\ncapability_id, context, input"| B["AI Gateway"]
    B --> C{"Internal auth token\nvalid?"}
    C -- No --> X1["401 — Internal auth failure"]
    C -- Yes --> D{"Rate limit check\n(ai.usage_logs + Redis counter)"}
    D -- Exceeded --> X2["429 — AI quota exceeded\n→ Go module returns 402 to client"]
    D -- OK --> E{"Input Safety Filter\n(Moderation check, §59)"}
    E -- Fail --> X3["400 — Input rejected"]
    E -- Pass --> F["AI Orchestrator"]
    F --> G["Capability Pipeline\n(RAG / Generation / Structured Output)"]
    G --> H{"Output Safety Check\n(§60)"}
    H -- Fail --> X4["503 — Output safety failure\n(degraded response, §62)"]
    H -- Pass --> I["Response → Go AI Module"]
    I --> J["Go AI Module: write ai.messages,\nai.usage_logs, Outbox: ai.message_exchanged"]
```
*Caption: The AI Gateway's request lifecycle. Every AI invocation passes through internal auth, rate limiting, and bidirectional safety checks before and after generation. The Go AI Module owns all persistence writes after the response returns.*

---

## 25. AI Orchestrator

The AI Orchestrator receives a validated, safety-passed request from the Gateway and routes it to the appropriate capability pipeline.

### 25.1 Routing Rules

| Capability Type | Pipeline | Cache Check First? |
|---|---|---|
| One-shot grounded (Explain, Vocabulary, Concept Simplification) | RAG Pipeline → Model Abstraction Layer | No |
| Cacheable generation (Summarize, Translate) | Cache Manager → (cache hit: return cached) → RAG Pipeline | Yes |
| Structured output (Quiz, Flashcards) | RAG Pipeline → Model Abstraction Layer → Schema Validation | No |
| Conversational (Ask AI, Reading Companion) | Memory System load → Context Builder → RAG Pipeline → Model Abstraction Layer | No |
| Embedding only (Semantic Search signal, Recommendation signal) | Embedding Service → pgvector query | No |

### 25.2 Retry and Fallback

The Orchestrator implements a defined retry strategy before invoking the failure-handling path (Section 62):

- **Retry policy:** Up to 2 retries with exponential back-off on transient errors (HTTP 5xx from Model Abstraction Layer, network timeout). Total maximum retry window: 5 seconds.
- **Fallback:** On exhaustion of retries, route to the fallback path defined per capability (Section 62). Never return an unhandled error that propagates to the non-AI reading knowledge growth.

---

## 26. Context Builder

The Context Builder is responsible for assembling the model-ready context from the capability request's inputs. It is the enforcement point for the Data Minimization principle (AP-4) and the consent gate (AP-6).

### 26.1 Context Assembly Flow

```mermaid
flowchart TD
    A["Capability Request\n{capability_id, account_id, context, input}"] --> B["Load conversation history\n(ai.messages, windowed — §27)"]
    B --> C["Load content context\n(books.chapters.content or articles.articles.body)\nvia Go AI Module read"]
    C --> D{"RAG required?"}
    D -- Yes --> E["Embedding Service: embed input query"]
    E --> F["pgvector: k-nearest-neighbor\nover ai.embeddings"]
    F --> G["Filter retrieved passages\n(relevance threshold, max tokens)"]
    G --> H["Assemble final context:\n[system prompt] + [retrieved passages] + [conversation window] + [user input]"]
    D -- No --> H
    H --> I{"Consent check:\nai_personalization_opt_in?"}
    I -- No --> J["Strip personalization signals\nfrom context"]
    I -- Yes --> K["Include personalization context\n(if applicable to capability)"]
    J --> L["Context → Model Abstraction Layer"]
    K --> L
```

### 26.2 Context Size Management

Model context windows are finite. The Context Builder enforces a token budget per capability invocation:

| Context Component | Priority | Token Budget Allocation |
|---|---|---|
| System prompt | Highest — never truncated | Fixed per `ai.assistants.system_prompt` |
| Retrieved passages (RAG) | High | Majority of available budget; passages truncated from lowest-relevance first |
| Conversation window | Medium | Older turns summarized when window exceeds budget threshold |
| User input | Required — never truncated | Enforced minimum reservation |

The exact token budget per capability is `[PLACEHOLDER: defined per ai.assistants.config — NIBLAN-DBA-SPEC-001 §25.4 stores this in the jsonb config column; specific values are operational, not architectural]`.

### 26.3 Data Explicitly Not Assembled into Context

Per the AI Governance Documentation Rules (Master Prompt §36) and the Data Classification posture (`NIBLAN-DBA-SPEC-001` §60):

| Data | Classification | May Go into AI Prompt? |
|---|---|---|
| Published book chapter text (`books.chapters.content`) | Public | Yes — primary RAG source for book-context capabilities |
| Published article body (`articles.articles.body`) | Public | Yes — primary RAG source for article-context capabilities |
| Reader bookmarks (`books.bookmarks`) | Confidential | No — private annotation, never assembled |
| Reader highlights / selected text (`books.highlights.selected_text`) | Confidential | No |
| Reader notes body (`books.notes.body`) | Confidential | No |
| Reading progress, current position | Confidential | No — not established as an AI context input in any source document |
| Public book reviews (`books.reviews.body`) | Public (once visible) | [PLACEHOLDER: no source document establishes reviews as an AI context input; ADR Required before asserting this] |
| Payment/subscription details | Secret | No — never in any AI prompt context |
| Raw auth credentials, JWT tokens | Secret | No |

---

## 27. Memory System

### 27.1 Short-Term Memory (Conversation Window)

Short-term memory is the rolling window of recent `ai.messages` rows loaded into context for conversational capabilities. This is the only currently approved memory mechanism.

| Property | Specification |
|---|---|
| Storage | `ai.messages` table (`NIBLAN-DBA-SPEC-001` §25.4) |
| Window strategy | Last N messages within token budget (Section 26.2) |
| Overflow strategy | Oldest turns summarized into a single "conversation so far" message before being dropped from the window |
| Persistence | Full durability — `ai.messages` is the system of record, never truncated at rest |
| Retention | 3 years or until account deletion (`NIBLAN-DBA-SPEC-001` §61) |

### 27.2 Long-Term Memory

> **Unknown (Master Prompt §24):** A long-term memory system — persisting distilled knowledge about a reader's preferences, reading patterns, or conceptual understanding across separate conversations and sessions — is not determined by any approved source document. No `ai.long_term_memory` or equivalent table exists. The closest adjacent approved fact is `users.preferences.ai_personalization_opt_in` (§62.3), which gates *use* of conversation content for personalization, but does not describe a specific memory mechanism. Recommend resolving via ADR (Section 76, ADR-AI-011). Logged as OQ-04 in Section 82.

---

## 28. Conversation Management

### 28.1 Conversation Lifecycle

A conversation is a durable, account-scoped, context-bounded dialogue session, persisted in `ai.conversations` and `ai.messages` (`NIBLAN-DBA-SPEC-001` §25.4).

```mermaid
stateDiagram-v2
    [*] --> active : Reader initiates first message\n(POST /ai/conversations)
    active --> active : Subsequent turns\n(ai.messages appended)
    active --> archived : Reader explicitly archives\nor inactivity threshold elapses
    archived --> [*] : Retention sweep (3 years, §61)\nor account deletion (§62)
```

### 28.2 Conversation Context Binding

`ai.conversations.context` (jsonb) binds a conversation to its content scope, as defined in `NIBLAN-DBA-SPEC-001` §25.4. Examples:

- Book-scoped conversation: `{"book_id": "<uuid>", "chapter_id": "<uuid>"}`
- Article-scoped conversation: `{"article_id": "<uuid>"}`
- Unscoped (general AI session): `{}`

The Context Builder uses this binding to gate retrieval (Section 26.2) — a book-scoped conversation's RAG queries only search `ai.embeddings` rows with `source_type = 'book_chapter'` and `source_id` matching the book's chapters, never any other content.

### 28.3 Multi-Turn Flow

```mermaid
sequenceDiagram
    actor Reader
    participant GoMod as Go AI Module
    participant DB as PostgreSQL (ai.*)
    participant PY as Python AI Service
    participant LLM as Model Abstraction Layer

    Reader->>GoMod: User message
    GoMod->>DB: INSERT ai.messages (role=user)
    GoMod->>DB: Check ai.usage_logs (quota)
    GoMod->>PY: Internal AI Request (conversation_id, input, context)
    PY->>DB: Load ai.messages conversation window
    PY->>PY: Context Builder + RAG Pipeline
    PY->>LLM: Completion request (provider-neutral)
    LLM-->>PY: Completion response
    PY->>PY: Output Safety Check
    PY-->>GoMod: Internal AI Response (output, tokens_used, model_used)
    GoMod->>DB: INSERT ai.messages (role=assistant)
    GoMod->>DB: INSERT ai.usage_logs
    GoMod->>DB: Outbox: ai.message_exchanged
    GoMod-->>Reader: Response (streaming or batch)
```

### 28.4 Session Recovery

If a reader returns to an active conversation after a gap, the Go AI Module loads the existing `ai.conversations` row (by `account_id` + optional `context` binding) and resumes. No new conversation is created for an already-active one. A new conversation is created only when the reader explicitly requests one or when the active conversation has been archived.

---

---

## 29. Prompt Lifecycle

A prompt is the set of instructions that shapes a model's output for a given capability. NIBLAN separates prompt authoring from code deployment.

### 29.1 Prompt Components

| Component | Storage | Owner |
|---|---|---|
| System prompt | `ai.assistants.system_prompt` (runtime) + `ai-service/prompts/` (version-controlled source, `NIBLAN-SAD-001` §81) | AI Systems Engineering |
| Capability-specific instructions | Part of system prompt, differentiated by `assistant_id` | AI Systems Engineering |
| Context injection template | `ai.assistants.config` jsonb | AI Systems Engineering |
| Few-shot examples | `ai-service/prompts/` (version-controlled) | AI Systems Engineering |
| User input | Assembled at runtime by Context Builder; never stored as part of the prompt template | N/A |

### 29.2 Prompt Lifecycle Flow

```mermaid
flowchart TD
    A["Prompt authoring\n(ai-service/prompts/<capability>/)"] --> B["Peer review\n(AI Systems Engineering)"]
    B --> C["Evaluation against\nbenchmark suite (§74)"]
    C --> D{"Evaluation gates\npassed?"}
    D -- No --> A
    D -- Yes --> E["Update ai.assistants row\n(version bump, new system_prompt)"]
    E --> F["Deploy to staging"]
    F --> G["A/B evaluation\n(if applicable)"]
    G --> H["Production deployment"]
    H --> I["Monitor metrics\n(§69 — accuracy, safety, cost)"]
    I -->|"Regression detected"| J["Rollback: restore\nprevious ai.assistants row"]
    I -->|"Stable"| K["Active — archived version\nretained in ai-service/prompts/ history"]
```

---

## 30. Prompt Governance

| Rule | Enforcement |
|---|---|
| Every deployed prompt must be versioned in `ai-service/prompts/` before it is loaded into `ai.assistants.system_prompt` | CI gate |
| No prompt may instruct the model to claim it is human | Content review gate |
| No prompt may instruct the model to suppress safety checks or ignore guardrails | Content review gate |
| No prompt may include raw PII that would cause it to be logged in a violation of §70's redaction rules | Security review gate |
| A prompt change that alters the output format of a Structured Output capability (Quiz, Flashcards) requires a schema validation update | Engineering review gate |
| Prompts are capability-scoped: a prompt governing Quiz Generation does not also govern Reading Companion | Architecture boundary |

---

## 31. Prompt Versioning

Prompt versioning is managed at two knowledge milestones:

- **Repository version:** Every prompt file in `ai-service/prompts/<capability>/` is tracked in version control. Git history is the audit trail for prompt changes.
- **Runtime version:** Each `ai.assistants` row stores the current active prompt in `system_prompt` and carries the model configuration in the `config` jsonb. A prompt rollback is an update to the `ai.assistants` row; the previous prompt is always recoverable from the repository.

The embedding model version is separately tracked in `ai.embeddings.model` (`NIBLAN-DBA-SPEC-001` §25.4) — when the embedding model changes, the unique constraint `uq_embeddings_source_model` on `(source_type, source_id, model)` ensures that old and new embeddings coexist, allowing a gradual migration without a full re-index outage.

---

## 32. Model Abstraction Layer

The Model Abstraction Layer (MAL) is the provider-neutral interface between the AI Orchestrator and any external model provider. It is the primary enforcement point for Provider Independence (Section 14).

### 32.1 MAL Interface Contract

The MAL exposes a single, stable internal interface. Any external model provider is accessible only through a Provider Adapter that implements this interface (Section 33). The interface accepts:

| Input | Description |
|---|---|
| `assistant_config` | The `ai.assistants.config` jsonb for this invocation (contains model name, parameters) |
| `messages` | Ordered list of `{role, content}` objects (standard multi-turn format) |
| `tools` (optional) | List of tool definitions (Section 34) |
| `stream` | Boolean — whether to return a streaming response |
| `request_id` | Correlation ID for tracing |

The MAL returns a provider-neutral response object. It never returns a provider-specific response object to the Orchestrator.

### 32.2 Model Routing Strategy

The AI Orchestrator selects which MAL adapter to invoke based on the requesting `assistant_id`'s configuration (`ai.assistants.config.model_name` and a routing policy). Routing logic is defined in the Orchestrator, not in individual Provider Adapters.

> **ADR Required (ADR-AI-003):** The model routing strategy — whether routing is static per assistant, load-balanced across providers, priority-based with automatic failover, or cost-optimized — is not yet determined. See Section 76.

```mermaid
flowchart TD
    ORCH["AI Orchestrator"] --> MAL["Model Abstraction Layer"]
    MAL --> RP["Routing Policy\n(per ai.assistants.config)"]
    RP --> PA1["Provider Adapter A\n[PLACEHOLDER]"]
    RP --> PA2["Provider Adapter B\n[PLACEHOLDER]"]
    RP --> PA3["Local Model Adapter\n[PLACEHOLDER]"]
    PA1 -->|"TLS"| P1["External Provider A\n[PLACEHOLDER]"]
    PA2 -->|"TLS"| P2["External Provider B\n[PLACEHOLDER]"]
    PA3 --> P3["Local Model Runtime\n[PLACEHOLDER]"]
```

---

## 33. Provider Abstraction

Each Provider Adapter implements the MAL interface for a specific external provider. Provider Adapters are the only components in the entire NIBLAN system that may import provider-specific SDKs.

### 33.1 Adapter Responsibilities

- Translate the MAL's provider-neutral request into the provider's API format.
- Translate the provider's API response into the MAL's provider-neutral response format.
- Handle provider-specific error codes, rate limits, and retry semantics.
- Emit OTel spans with provider-name and latency attributes.
- Never expose provider-specific types to the Orchestrator.

### 33.2 Adapter Isolation

```mermaid
classDiagram
    class ModelAbstractionLayer {
        +Complete(request: MALRequest) MALResponse
        +Stream(request: MALRequest) MALStreamResponse
    }
    class ProviderAdapterA {
        +Complete(request: MALRequest) MALResponse
    }
    class ProviderAdapterB {
        +Complete(request: MALRequest) MALResponse
    }
    class LocalModelAdapter {
        +Complete(request: MALRequest) MALResponse
    }
    ModelAbstractionLayer <|-- ProviderAdapterA
    ModelAbstractionLayer <|-- ProviderAdapterB
    ModelAbstractionLayer <|-- LocalModelAdapter
```

*Caption: All Provider Adapters implement the same MAL interface. The Orchestrator depends only on `ModelAbstractionLayer`, never on any concrete Adapter. Adding or replacing a provider means adding or swapping an Adapter, with no other change.*

---

## 34. Tool Calling Architecture

AI capabilities may invoke structured tools to retrieve data, perform calculations, or trigger platform actions. Tool calling is subject to strict governance.

### 34.1 Tool Calling Principles

| Principle | Description |
|---|---|
| Approved-tools-only | A model may only call tools that are registered in the current `ai.assistants.config` `tool access list`. An unregistered tool invocation is rejected by the Orchestrator before it reaches any system. |
| Read-before-write | Tools that read data (look up a definition, retrieve a passage) are approved by default for relevant capabilities. Tools that write data (create a bookmark, create a quiz record) require explicit per-capability approval and a user-intent confirmation in the input. |
| Least-capability | Each tool exposes the minimum data necessary for the capability that invokes it. |
| Logging | All tool invocations are planned as a `ai.tool_invocations` table (`NIBLAN-DBA-SPEC-001` §25.8 Future Expansion); until that table is approved, tool calls are logged in the structured application log (Section 70). |

### 34.2 Approved Tool Classes

| Tool Class | Description | Example Capabilities |
|---|---|---|
| Content Retrieval Tool | Fetches a specific book chapter, article body, or forest node description by ID | Ask AI, Explain, Reading Companion |
| Vocabulary Lookup Tool | Retrieves definition and usage examples for a word | Vocabulary Assistant |
| Progress Context Tool | Reads the current reader's progress position in a book (read-only; no private annotations) | Reading Companion |
| Forest Node Tool | Reads `forest.nodes` metadata for a topic | Knowledge Forest Integration |

> **Note:** Progress Context Tool may read `books.reading_progress.current_position` (the format-specific position: chapter number for context scoping) but must NOT read bookmark, highlight, or note content — consistent with the data minimization rules in Section 26.3.

---

## 35. AI Workflows

### 35.1 Reusable Workflow Patterns

| Workflow | Description | Used By |
|---|---|---|
| One-Shot Grounded Response | Single RAG retrieval + single completion + safety check | Explain, Vocabulary, Concept Simplification |
| Cached Generation | Cache lookup → (miss) → One-Shot Grounded Response → cache write | Summarize, Translate |
| Structured Generation | One-Shot Grounded Response → JSON schema validation → retry on invalid JSON | Quiz Generation, Flashcard Generation |
| Multi-Turn Conversation | Session load → Context Builder (with window) → RAG retrieval → Completion → Session write | Ask AI, Reading Companion |
| Embedding Ingestion | Content published event → Chunk content → Embed → UPSERT ai.embeddings | All RAG-dependent capabilities |
| Vector Query | Embed query → pgvector ANN search → Return ranked source IDs | Semantic Search, RAG retrieval |

---

## 36. Conversation Lifecycle

```mermaid
stateDiagram-v2
    [*] --> ConversationCreated : Reader initiates AI interaction\n(new context or explicit "new chat")
    ConversationCreated --> active : First message written\nto ai.messages
    active --> active : Additional turns\n(ai.messages appended, usage_logs updated)
    active --> archived : Reader archives, or system\narchives after inactivity window
    archived --> active : Reader explicitly re-opens
    archived --> PendingErasure : Account deletion request (§62)
    PendingErasure --> [*] : Erasure job completes\n(hard delete, §62.2)
    active --> PendingErasure : Account deletion (no recovery window for ai.conversations)
```

*Caption: Full conversation lifecycle derived from `NIBLAN-DBA-SPEC-001` §25.4 (conversation status enum: `active`/`archived`) and §61/§62 (retention and erasure posture). The inactivity window that triggers auto-archival is `[PLACEHOLDER: not specified in any source document — ADR Required]`.*

---

## 37. Retrieval Architecture

Knowledge retrieval for NIBLAN's AI capabilities follows a layered retrieval strategy, from most structured to most semantic:

| Layer | Mechanism | When Used |
|---|---|---|
| Exact context binding | `ai.conversations.context` (book_id, article_id) gates retrieval to a specific piece of content | Always first — establishes the retrieval scope |
| Chapter/section routing | `books.chapters.chapter_number` ordering, or `ai.embeddings.source_id` filtering | When the capability is chapter-scoped |
| Semantic retrieval | pgvector ANN (cosine similarity) over `ai.embeddings` | Core RAG retrieval for all grounded capabilities |
| Full-text fallback | OpenSearch (via Go Search module, not directly from AI service) | [PLACEHOLDER: not currently established as an AI retrieval path in any approved source document — ADR Required if needed] |

### 37.1 Retrieval Scope Enforcement

The Retrieval layer enforces that all retrievals respect the current conversation's context binding. A book-scoped conversation MUST NOT retrieve article embeddings. A general-session conversation MUST NOT retrieve private user data. This is a hard constraint, not a soft hint.

---

## 38. RAG Architecture

Retrieval-Augmented Generation (RAG) is the mandatory architecture for all AI capabilities that make claims about NIBLAN content. The RAG pipeline is the primary mechanism for Hallucination Mitigation (Section 61).

### 38.1 RAG Flow

```mermaid
flowchart TD
    A["User Input / Capability Request"] --> B["Embed Input Query\n(Embedding Service)"]
    B --> C["ANN Search\n(pgvector HNSW on ai.embeddings)"]
    C --> D["Retrieve top-k source passages\n(source_type + source_id → fetch from books.chapters\nor articles.articles)"]
    D --> E["Relevance Filter\n(minimum similarity threshold)"]
    E --> F{"Any passages\npass threshold?"}
    F -- No --> G["Empty Context Path\n(§62 AI Failure Handling)"]
    F -- Yes --> H["Assemble RAG Context:\npassed passages + user input"]
    H --> I["Context Builder:\nadd system prompt + conversation window"]
    I --> J["Model Abstraction Layer\n(completion request)"]
    J --> K["Generated response\n+ groundings list"]
    K --> L["Output Safety Check (§60)"]
    L --> M["Response to Go AI Module\n(with groundings for attribution)"]
```

### 38.2 Grounding Attribution

Every RAG-grounded response carries a `groundings` list (Section 22.2) that identifies which source passages were retrieved and used. This list is:
- Returned to the Go AI Module with the response.
- Available for display to the reader as "sources for this answer."
- The basis for Citation Assistance (AI-CAP-011).

The AI system never delivers a grounded-capability response without a groundings list, even if the list is empty (which triggers the Empty Context failure path, Section 62).

---

## 39. Embedding Architecture

### 39.1 Embedding Generation Flow

```mermaid
flowchart TD
    A["Content Published\n(content.book_published / article.published event\n— trigger mechanism: ADR Required, OQ-09)"] --> B["Embedding Ingestion Worker\n(Python AI Service background job)"]
    B --> C["Fetch content text\n(books.chapters.content or articles.articles.body)"]
    C --> D{"Content already embedded\nwith current model?\n(check ai.embeddings uq_embeddings_source_model)"}
    D -- Yes --> Z["Skip — no change needed"]
    D -- No --> E["Chunk content into embedding-sized segments\n[PLACEHOLDER: chunk strategy — ADR Required]"]
    E --> F["Embedding Provider\n[PLACEHOLDER — Provider Adapter]"]
    F --> G["UPSERT ai.embeddings\n(source_type, source_id, embedding vector(1536), model)"]
    G --> H["HNSW index updated automatically\n(pgvector maintains index on INSERT/UPDATE)"]
```

### 39.2 Embedding Storage

Per `NIBLAN-DBA-SPEC-001` §25.4: `ai.embeddings` stores `vector(1536)` via pgvector with an HNSW index using cosine similarity (`idx_embeddings_vector`, `vector_cosine_ops`). The `model` column records the embedding model version, enabling cache-busting on model upgrade via the unique constraint `uq_embeddings_source_model` on `(source_type, source_id, model)`.

Current approved `source_type` values (`ai_embedding_source_type` enum, `NIBLAN-DBA-SPEC-001` §25.3):
- `'book_chapter'`
- `'article'`
- `'podcast_transcript'`
- `'forest_node'`

### 39.3 Embedding Provider Independence

The embedding provider is accessed only through a dedicated Embedding Provider Adapter (a variant of the Provider Adapter pattern in Section 33). The 1536-dimensional vector size is the current schema-committed default; a migration to a different dimension would require a schema revision and a full re-embedding of all content.

> `[PLACEHOLDER: embedding provider, model, and dimensionality selection — ADR Required (ADR-AI-002)]`

---

## 40. Vector Search Integration

Vector search is implemented in v1 via pgvector's HNSW index on `ai.embeddings` (`NIBLAN-DBA-SPEC-001` §25.4). The Python AI Service queries this index directly through a database connection on the internal Kubernetes network.

### 40.1 Query Pattern

```sql
-- Nearest-neighbor query pattern (illustrative; exact syntax is implementation detail)
SELECT source_type, source_id, embedding <=> $query_vector AS distance
FROM ai.embeddings
WHERE source_type = $source_type   -- scoped by conversation context
  AND model = $current_model       -- scoped to current embedding model version
ORDER BY distance ASC
LIMIT $k;
```

### 40.2 Migration Path to Dedicated Vector Store

Per `NIBLAN-DBA-SPEC-001` §25.4: "acceptable to store in Postgres via pgvector for v1... with a documented migration path to a dedicated vector store (e.g., a managed vector DB) if query latency at scale demands it (Section 73)." The migration trigger condition is `[PLACEHOLDER: define the latency or scale threshold that triggers migration to a dedicated vector store — ADR Required (ADR-AI-004)]`.

The migration path requires: embedding all existing content into the new store, validating query equivalence, and switching the Embedding Service's retrieval call from pgvector to the new store's adapter — with no change to any business module.

---

## 41. Knowledge Retrieval

Knowledge retrieval encompasses the full pipeline from a reader's need ("I don't understand this passage") to retrieved content that the model uses to answer it. The retrieval chain:

1. **Scope determination:** From `ai.conversations.context`, determine the content scope.
2. **Query formulation:** The user's input is the retrieval query (optionally expanded by the Orchestrator for better recall — `[PLACEHOLDER: query expansion strategy — ADR Required]`).
3. **Vector retrieval:** ANN search over the scoped `ai.embeddings` subset.
4. **Source fetch:** Retrieved `source_id` UUIDs are used to fetch the actual passage text from `books.chapters` or `articles.articles` (via the Go AI Module's read path, not a direct cross-schema query from the Python service).
5. **Re-ranking / filtering:** Retrieved passages are filtered by minimum similarity threshold and may be re-ranked `[PLACEHOLDER: re-ranking strategy — ADR Required]`.
6. **Context injection:** Filtered passages are injected into the model context by the Context Builder.

---

---

## 42. Recommendation Engine Integration

Recommendation is a capability that AI and Search co-own. The AI System's role is strictly to supply the embedding similarity signal. Search owns the final recommendation surface, ranking, and delivery. This is established by `NIBLAN-DBA-SPEC-001` §17 and §30.6.

```mermaid
flowchart TD
    A["Reader account_id"] --> B["AI System:\nquery ai.embeddings for reader's\nrecently engaged content vectors"]
    B --> C["ANN search: find content similar\nto reader's engagement history"]
    C --> D["AI System returns: ranked list of\n{source_type, source_id} similarity scores"]
    D --> E["Search Module:\ncombine similarity scores with\nranking signals (recency, popularity,\nForest mastery profile)"]
    E --> F["Search delivers final\nrecommendation surface"]
```

The AI System does NOT own: ranking, de-duplication of already-read content, editorial curation, or the recommendation UI. These are owned by Search. The AI System does NOT return a final recommendation list; it returns a similarity-scored candidate set.

> `[PLACEHOLDER: the exact Internal Contract shape for the AI System → Search recommendation signal is not yet defined. ADR Required (ADR-AI-009).]`

---

## 43. Reading Assistant

The Reading Companion (AI-CAP-008) is the primary conversational AI surface for book readers. It is book-chapter-scoped, always RAG-grounded, and multi-turn capable.

### 43.1 Reading Assistant Flow

```mermaid
flowchart TD
    A["Reader asks question about\ncurrent chapter"] --> B["Go AI Module:\nload ai.conversations where\ncontext.book_id = current book"]
    B --> C{"Active conversation\nexists for this book?"}
    C -- No --> D["Create ai.conversations row\ncontext = {book_id, chapter_id}"]
    C -- Yes --> E["Load existing conversation"]
    D --> F["Python AI Service: Context Builder"]
    E --> F
    F --> G["Load memory window\n(ai.messages, last N turns)"]
    G --> H["RAG: embed reader's question"]
    H --> I["Retrieve from ai.embeddings\nWHERE source_type='book_chapter'\nAND source_id IN (book's chapter IDs)"]
    I --> J["Inject retrieved passages\n+ conversation window + question"]
    J --> K["Model Abstraction Layer:\ncompletion (streaming via SSE)"]
    K --> L["Output Safety Check"]
    L --> M["Stream response to reader"]
    M --> N["Go AI Module:\nINSERT ai.messages (both turns)\nINSERT ai.usage_logs"]
```

### 43.2 Data Sent to Model (Reading Assistant)

Per the Data Minimization principle (AP-4) and AI Governance Rules (Master Prompt §36):

| Data | Sent? | Rationale |
|---|---|---|
| Current chapter text (RAG-retrieved passages) | Yes | Primary grounding source |
| Conversation history (windowed) | Yes | Multi-turn continuity |
| Reader's question | Yes | The input |
| Reader's bookmarks / highlights / notes | **No** | Confidential per `NIBLAN-DBA-SPEC-001` §60 |
| Reader's reading progress position | Chapter-level context only (chapter_id in conversation context, not raw CFI/page) | Scoping only, not content |

---

## 44. Quiz Generation

Quiz Generation (AI-CAP-006) produces a structured set of questions from a book chapter or article, suitable for self-assessment or competitive Tournaments.

### 44.1 Quiz Generation Flow

```mermaid
flowchart TD
    A["Quiz request\n{source_type, source_id, question_count, difficulty}"] --> B["Capability routing:\nStructured Generation workflow"]
    B --> C["RAG: retrieve and assemble\nchapter/article passages"]
    C --> D["Context Builder: inject passages\ninto structured output prompt"]
    D --> E["Model Abstraction Layer:\ncompletion with JSON schema enforcement"]
    E --> F{"Output is valid\nJSON conforming to quiz schema?"}
    F -- No, and retry budget remains --> G["Retry with stronger\nstructure instruction"]
    G --> E
    F -- No, exhausted --> H["AI Failure Handling (§62):\nEmpty/partial response"]
    F -- Yes --> I["Output Safety Check\non question text"]
    I --> J["Return quiz to Go AI Module\n(structured object)"]
    J --> K["Go AI Module: optionally write to\nai.generated_content (kind='quiz')\n[PLACEHOLDER: quiz caching strategy — ADR Required]"]
```

### 44.2 Quiz Output Schema (Structural, not wire format)

The quiz output is a structured object containing: `[questions]`, each with `stem` (the question text), `options` (for multiple-choice), `correct_answer_index`, and `explanation` (grounded to the retrieved passage). The `explanation` field is what enforces grounding — the model must attribute each answer to a specific passage, not generate it freely.

---

## 45. Flashcard Generation

Flashcard Generation (AI-CAP-007) produces a structured set of concept-term/definition pairs from a book chapter or article.

### 45.1 Flashcard Flow

Structurally identical to Quiz Generation (Section 44) — Structured Generation workflow with JSON schema enforcement and RAG grounding. The output schema differs: each flashcard is `{front: "concept or term", back: "definition or explanation", source_passage: "grounding reference"}`.

### 45.2 Caching

Flashcard and Quiz outputs are candidates for `ai.generated_content` caching (kind='flashcard', kind='quiz'), keyed by `(source_type, source_id, kind, null target_language_id, source_version_hash)`, since they are deterministic relative to stable source content. The caching strategy is `[PLACEHOLDER: ADR Required — whether to cache structured outputs at all, given their higher invalidation complexity relative to summaries]`.

---

## 46. Summary Generation

Summary Generation (AI-CAP-003) produces a concise text summary of a book chapter or article.

### 46.1 Cache-First Strategy

Summaries are the primary use case for the `ai.generated_content` cache (`NIBLAN-DBA-SPEC-001` §25.4, §25.1 Tier 3 — "derived and disposable; safe to truncate and regenerate, used purely as a cost-saving cache in front of LLM calls"). A summary is never regenerated via LLM if a valid cache row exists for the current `source_version_hash`.

```mermaid
flowchart TD
    A["Summary request\n{source_type, source_id}"] --> B["Cache Manager:\nSELECT FROM ai.generated_content\nWHERE kind='summary'\nAND source_type = ?\nAND source_id = ?\nAND source_version_hash = current_hash"]
    B --> C{"Cache hit?"}
    C -- Yes --> D["Return cached summary\n(from_cache=true)"]
    C -- No --> E["RAG: retrieve chapter/article content"]
    E --> F["Model Abstraction Layer:\nsummary completion"]
    F --> G["Output Safety Check"]
    G --> H["UPSERT ai.generated_content\n(invalidates prior hash)"]
    H --> I["Return summary\n(from_cache=false)"]
```

### 46.2 Source Version Hash

`ai.generated_content.source_version_hash` (char(64)) is computed from the source content's `updated_at` timestamp and a content hash, ensuring that a stale summary is never served after the source chapter or article is updated.

---

## 47. Explanation Generation, Translation, Citation Assistance, Vocabulary Assistant, Concept Simplification, Rewrite

These capabilities (AI-CAP-002, AI-CAP-004, AI-CAP-005, AI-CAP-009, AI-CAP-010, AI-CAP-011) all follow one of the two established reusable workflows:

| Capability | Workflow | Cached? | Output Type |
|---|---|---|---|
| Explanation | One-Shot Grounded Response | No | Free text |
| Translation | Cached Generation | Yes (`ai.generated_content`, kind='translation', target_language_id set) | Free text |
| Rewrite | One-Shot Grounded Response | No | Free text |
| Citation Assistance | One-Shot Grounded Response | No | Structured (source passage + formatted citation) |
| Vocabulary Assistant | One-Shot Grounded Response | No | Structured (definition + usage example) |
| Concept Simplification | One-Shot Grounded Response | No | Free text |

Translation caching uses the full unique key `(source_type, source_id, 'translation', target_language_id, source_version_hash)` — the same source may be cached in multiple target languages independently.

---

## 48. Personalization

AI Personalization (AI-CAP-018) is the capability by which AI outputs are adapted to an individual reader's knowledge level, reading history, and topic interests.

### 48.1 Consent Gate (Mandatory)

Every personalization-adjacent context assembly step is gated by `users.preferences.ai_personalization_opt_in` (`NIBLAN-DBA-SPEC-001` §62.3). The AI System's Context Builder checks this flag before including any personalization signal in a prompt context. If the flag is `false`, the Context Builder assembles the context without any per-account signals — the capability still works, but without personalization.

### 48.2 Approved Personalization Signals

| Signal | Source | Personalization Use |
|---|---|---|
| Knowledge Forest mastery profile (`forest.node_progress.knowledge_mastery`) | Go AI Module reads `forest.node_progress` for the account | Adapts explanation complexity (e.g., skip basic definitions for a reader with high mastery on a topic node) |
| Recent conversation topics (`ai.conversations.context` history) | Loaded from `ai.conversations` | Provides continuity of vocabulary and reference level across sessions |

> **Boundary (AP-4 enforcement):** No other per-account data — reading progress position, annotations, reviews, payment tier, Knowledge Score milestone — is established as an approved personalization signal in any source document. Additions require a versioned update to this registry.

### 48.3 Personalization and GDPR

`ai.conversations` content may be used for personalization only when `ai_personalization_opt_in = true`. The personalization data is not a separate persisted record; it is assembled at invocation time from approved signals. A reader who withdraws consent has their flag set to `false`; subsequent invocations immediately exclude personalization signals, with no backfill operation required.

---

## 49. AI Search Integration

The AI System contributes to Search in two ways:

1. **Embedding-based semantic search (AI-CAP-013):** A query is embedded by the Embedding Service, and the top-k nearest neighbors in `ai.embeddings` are returned as candidate content. Search uses these candidates alongside its keyword (OpenSearch) results for a hybrid search knowledge growth.

2. **Recommendation signal (AI-CAP-012):** Described in Section 42.

```mermaid
flowchart TD
    A["Reader search query"] --> B["Search Module:\nOpenSearch keyword query (existing)"]
    A --> C["AI System:\nembed query → pgvector ANN search"]
    B --> D["Merge + Re-rank\n(Search Module owns merging strategy)"]
    C --> D
    D --> E["Search results to reader"]
```

The exact merging and re-ranking strategy for hybrid search is owned by the Search module and is `[PLACEHOLDER: not specified in NIBLAN-DBA-SPEC-001 §30.6 beyond "future expansion" — ADR Required]`.

---

## 50. Knowledge Forest Integration

The AI System integrates with Knowledge Forest in two directions:

**AI → Forest:** `ai.message_exchanged` Outbox event (`NIBLAN-DBA-SPEC-001` §25.6) is consumed by the Forest/Knowledge Score Worker, which evaluates whether the AI interaction qualifies for `knowledge_score_source_type = 'ai_session'` Knowledge Score (`NIBLAN-DBA-SPEC-001` §26.3) and updates `knowledge_forest.ledger` accordingly.

**Forest → AI (personalization):** `forest.node_progress.knowledge_mastery` is read by the Context Builder as a personalization signal (Section 48.2), gated by `ai_personalization_opt_in`.

**Forest content as a retrieval source:** `ai_embedding_source_type` includes `'forest_node'` (`NIBLAN-DBA-SPEC-001` §25.3), meaning Forest taxonomy nodes can be embedded and retrieved in the RAG pipeline.

```mermaid
sequenceDiagram
    participant Reader
    participant GoAI as Go AI Module
    participant Outbox as shared.outbox_events
    participant Worker as Forest/Knowledge Score Worker
    participant Knowledge Score as knowledge_forest.ledger
    participant Forest as forest.node_progress

    Reader->>GoAI: Completes AI study session
    GoAI->>Outbox: ai.message_exchanged (account_id, conversation_id)
    Outbox->>Worker: Relay publishes event
    Worker->>Knowledge Score: INSERT (source_type='ai_session')
    Note over Forest: Forest node progress update<br/>depends on topic mapping (§24 of Books doc,<br/>OQ-07 of this document)
```

---

## 51. Books Integration

The AI System's integration contract with the Books module is fully defined in this section and cross-referenced from `NIBLAN-BOOKS-001` Section 21.

| Direction | Mechanism | Data | Status |
|---|---|---|---|
| Books → AI (content source) | `books.chapters.content` fetched by Go AI Module read path upon embedding trigger | Chapter text for `ai.embeddings` (`source_type='book_chapter'`) | Approved schema; trigger mechanism is ADR Required (ADR-AI-013, OQ-09) |
| Books → AI (conversation context) | `ai.conversations.context = {book_id, chapter_id}` | Context binding for retrieval scoping | Approved (`NIBLAN-DBA-SPEC-001` §25.4) |
| AI → Books | None — AI does not write to any `books.*` table | — | Approved Module Boundary |

**Data explicitly NOT sent from Books to AI:**

- `books.bookmarks.*` — Confidential
- `books.highlights.selected_text` — Confidential
- `books.notes.body` — Confidential
- `books.reviews.body` — Public but not established as an AI context input
- `books.reading_progress.*` — Confidential (beyond chapter_id for conversation scoping)

---

## 52. Articles Integration

Structurally identical to Books Integration (Section 51), with `source_type = 'article'` in `ai.embeddings` and `ai.conversations.context = {article_id}` for article-scoped conversations.

| Direction | Mechanism | Data | Status |
|---|---|---|---|
| Articles → AI (content source) | `articles.articles.body` fetched upon embedding trigger | Article text for `ai.embeddings` | Approved schema; trigger mechanism ADR Required (same ADR-AI-013) |
| Articles → AI (conversation context) | `ai.conversations.context = {article_id}` | Context binding | Approved structure |
| AI → Articles | None | — | Approved Module Boundary |

**Data explicitly NOT sent from Articles to AI:** `shared.comments.*` (user-generated community content; not established as an AI context source in any approved document; adding it would require a versioned update to this registry and a privacy review).

---

## 53. Reading Rooms Integration

> **Unknown (Master Prompt §24):** The Reading Rooms module's integration with the AI system is not established by any approved source document beyond the general bounded-context relationship. No `reading_rooms.*` table is listed as a source for `ai.embeddings`. No conversational AI capability is currently defined as being "in-room" (i.e., accessible within a live Reading Room session). The Reading Rooms module (`NIBLAN-DBA-SPEC-001` §24) owns its own chat messages (`reading_rooms.messages`) — whether an AI assistant may read room chat history as context for an AI capability is not determined.

What IS established:
- `reading_rooms.messages` are anonymized (not erased) on account deletion, which implies they have community value — but this does not establish them as AI context.
- Reading Rooms is listed as a module that the AI system should eventually integrate with, in the Document Request.

This integration is logged as OQ-08 in Section 82 and as ADR-AI-014 in Section 76.

---

## 54. Authentication Integration

The AI system's integration with the Authentication module (`NIBLAN-AUTH-001`) is read-only and mediated entirely by the Go AI Module.

| Concern | Mechanism |
|---|---|
| Identity | `account_id` from the authenticated request context (set by Auth middleware per `NIBLAN-BE-ARCH-001` §32.2); Go AI Module never re-validates the token. |
| Quota enforcement | Go AI Module reads `ai.usage_logs` to enforce the `ai_messages_per_month` limit from `payments.plans.features` (`NIBLAN-DBA-SPEC-001` §29, Appendix B). |
| Personalization consent | `users.preferences.ai_personalization_opt_in` is read by the Go AI Module and passed in the Internal AI Request; Context Builder enforces the gate. |
| Scope | The `write:highlights` scope (the broadest reader-available scope per `NIBLAN-BE-ARCH-001` §32.1) is assumed to cover AI session initiation, consistent with the conservative scope-assignment approach in `NIBLAN-BOOKS-001` §30.3. ADR Required for a dedicated `write:ai_sessions` scope (ADR-AI-015). |

**Data explicitly NOT sent from Auth to AI:** Raw credentials, JWT tokens, hashed passwords, or any field from `auth.sessions`, `auth.email_verification_tokens`, or `auth.login_audit_log`.

---

---

## 55. Security

Per Security Documentation Rules (Master Prompt §29) and AI Governance Rules (§36):

### 55.1 Threat Model Extensions (AI-Specific)

The project-wide STRIDE threat model is defined in `NIBLAN-SAD-001` §85. The following are AI-specific extensions not covered by that table:

| Threat | Description | Mitigation |
|---|---|---|
| Prompt Injection | User input crafted to override system instructions or extract context data | Section 57 — dedicated input sanitization layer before context assembly |
| Jailbreak | User input designed to bypass safety guardrails | Section 58 — behavioral guardrails + output safety checking |
| Context Data Exfiltration | Model induced to repeat private data from the context window | Data Minimization (Section 26.3) limits what can be in context; output safety check scans output for PII patterns |
| Embedding Leakage | Recovering original content from embedding vectors | pgvector stores the embedding, not the source text; source text is separately access-controlled in `books.*` / `articles.*` |
| AI-Assisted Account Enumeration | Using AI responses to infer existence of other accounts or content | Context binding (Section 26.2) strictly scopes retrieval; AI service never receives unscoped account data |
| Model Inversion via Feedback | Using repeated queries and feedback (ai.feedback) to reconstruct training data | `ai.feedback` data is internal-only; feedback signals are never surfaced in model responses |
| Cost Amplification Attack | Crafted inputs that maximize token consumption per request | Rate limiting (Section 64) + input length limits at AI Gateway |

### 55.2 Security Posture Inheritance

All base security posture (TLS 1.3, parameterized queries, no PII in logs, secrets management) is inherited from `NIBLAN-DBA-SPEC-001` §68–69 and `NIBLAN-BE-ARCH-001` §43–44. The AI system does not define a different posture; it extends it.

---

## 56. Privacy

Per the AI Governance Documentation Rules (Master Prompt §36) and `NIBLAN-DBA-SPEC-001` §62:

### 56.1 Data Retention

| Data | Retention | Source |
|---|---|---|
| `ai.conversations` | 3 years or until account deletion | `NIBLAN-DBA-SPEC-001` §61 |
| `ai.messages` | 3 years or until account deletion | `NIBLAN-DBA-SPEC-001` §61 |
| `ai.usage_logs` | Financial-retention rules apply (partitioned monthly; treated as billing-adjacent) | `NIBLAN-DBA-SPEC-001` §61, §42 |
| `ai.generated_content` | Disposable cache; safe to truncate | `NIBLAN-DBA-SPEC-001` §25.1 |
| `ai.embeddings` | Rebuildable derived data; no independent retention requirement | `NIBLAN-DBA-SPEC-001` §25.1 |
| `ai.feedback` | No retention specified in any source document | [PLACEHOLDER — ADR Required (ADR-AI-016)] |

### 56.2 Account Deletion

Per `NIBLAN-DBA-SPEC-001` §62.2: `ai.conversations` and `ai.messages` are fully erasable on account deletion (no other party's legitimate interest in the data). The erasure job hard-deletes all `ai.*` rows for the account after the 30-day grace window.

### 56.3 Disclosure to Third Parties (Providers)

Any content sent to an external LLM or embedding provider is governed by the provider's data processing agreement. The AI system must not send data to a provider whose DPA has not been reviewed and approved by Legal.

> `[PLACEHOLDER: confirm data processing agreement status for any approved provider — Legal review required before any provider is ratified via ADR]`

### 56.4 User Transparency

Users are informed, at the point of first AI interaction, that their conversation content may be used to personalize future AI interactions if `ai_personalization_opt_in = true`. This disclosure is a frontend responsibility but is architecturally required; the AI system cannot be released without it.

---

## 57. Prompt Injection Defense

Prompt injection is the primary AI-specific attack vector NIBLAN's architecture defends against.

### 57.1 Defense Architecture

```mermaid
flowchart TD
    A["User Input"] --> B["Input Sanitization Layer\n(AI Gateway, §24)"]
    B --> C{"Injection indicators\ndetected?\n(structural tags, role-override patterns,\ninstruction-override keywords)"}
    C -- Yes, high confidence --> D["Reject request\n(400 — Input Safety Failure)"]
    C -- Yes, low confidence --> E["Log + flag for review\nContinue with sanitized input"]
    C -- No --> F["Sanitized input to Context Builder"]
    F --> G["Context Builder: user input\ninjected as user-role message only,\nnever into system-prompt position"]
```

### 57.2 Structural Defense

The single most important structural defense against prompt injection is that user input is **always** injected into the `user` role position in the message sequence, never into the `system` role. The system prompt is owned and set by `ai.assistants.system_prompt` — no user input can reach the system prompt position, regardless of content.

### 57.3 Content-Level Defense

In addition to structural defense:
- Input scanning for known injection patterns (instruction-override phrases, XML/JSON structural tags designed to confuse role boundaries) at the AI Gateway.
- Maximum input length enforced at the API boundary.
- Suspicious inputs that pass the sanitization filter are logged with a flag for async review, even when not rejected.

---

## 58. Jailbreak Resistance

### 58.1 Defense-in-Depth

Jailbreak resistance is defense-in-depth, not a single mechanism:

1. **Prompt design** (operational, not architectural): System prompts are authored to be resistant to persona-override and hypothetical-scenario attacks. This is prompt governance (Section 30).
2. **Behavioral guardrails** (Section 60): Hard-coded constraints in the Guardrails Engine that survive prompt override attempts.
3. **Output safety check** (Section 60): Scans completed outputs for policy violations, regardless of how the input was crafted.
4. **Anomaly logging** (Section 70): Repeated jailbreak-pattern inputs from the same account are flagged for review.

### 58.2 No Security-by-Obscurity

NIBLAN's jailbreak resistance does not rely on keeping system prompt content secret. The system prompt structure is auditable internally. Security derives from structural enforcement (Sections 57.2, 60), not from prompt secrecy.

---

## 59. Moderation

All user inputs and all AI outputs are subject to moderation checks.

### 59.1 Input Moderation

Input moderation runs at the AI Gateway before any capability invocation. It checks for:
- Toxicity, hate speech, harassment, or self-harm indicators.
- Attempts to generate harmful content (instructions for violence, CSAM indicators, etc.).
- Prompt injection indicators (Section 57).

**Moderation provider:** `[PLACEHOLDER — ADR Required (ADR-AI-006)]`. The approved architectural requirement is: synchronous, in-band moderation at < 200ms p99.

### 59.2 Output Moderation

Output moderation runs after generation, before the response is returned to the Go AI Module. It checks for:
- Toxicity or harmful content that may have been elicited despite input moderation.
- PII patterns that should not appear in model outputs (e.g., a model hallucinating a real person's contact information).
- Schema violations for Structured Output capabilities (Section 44, 45).

### 59.3 Moderation Failure Handling

An input that fails moderation returns a 400-class error to the reader with a safe, non-revealing message. An output that fails moderation triggers the AI Failure Handling path (Section 62.7 — Output Safety Failure) rather than delivering the unsafe output.

---

## 60. Guardrails

Guardrails are architectural constraints that are enforced independent of the model's own behavior. They are the last line of defense before response delivery.

| Guardrail | Enforcement Point | Description |
|---|---|---|
| No PII in output | Output safety check | Scans output for patterns matching personal information (email addresses, phone numbers, ID document patterns) |
| Grounding required for factual claims | Orchestrator | A grounded capability response with empty `groundings` list triggers failure handling (Section 62.6) |
| No AI impersonation of humans | Prompt governance + output check | Outputs claiming to be authored by a named human are rejected |
| Structured output schema compliance | Orchestrator, post-generation | Quiz and Flashcard outputs not conforming to schema are retried then rejected |
| Maximum output length | MAL adapter | Output token limits enforced per capability to bound cost |
| No cross-account data revelation | Context Builder | Structural enforcement (Section 26.2) — one account's context cannot contain another's data |

---

## 61. Hallucination Mitigation

Hallucination — the generation of plausible but false information — is the central risk of any AI system making factual claims. NIBLAN's architecture defends against it at multiple knowledge milestones:

| Level | Mechanism |
|---|---|
| Architectural: RAG-first | All grounded capabilities go through the RAG pipeline. The model is provided retrieved passages and instructed to answer from them, not from its parametric memory. |
| Structural: groundings list required | Every grounded response must carry a groundings list. A response without one (for a grounded capability) triggers failure handling, not delivery. |
| Prompt design: citation instructions | System prompts for grounded capabilities instruct the model to cite the specific retrieved passage for every factual claim (prompt governance, §30). |
| Output validation: schema compliance | Structured outputs (Quiz, Flashcards) include an `explanation` field that must reference a retrieved passage — schema validation catches missing grounding. |
| Evaluation: groundedness metric | The evaluation strategy (Section 74) includes a dedicated groundedness metric with a minimum pass threshold. |
| User-facing: source attribution | The frontend renders the groundings list as "Sources for this answer," giving readers the ability to verify claims directly. |

---

## 62. AI Failure Handling

This section defines NIBLAN's production-grade architecture for handling AI system failures at every layer.

### 62.1 Failure Categories

| Category | Description | Priority |
|---|---|---|
| Provider Failure | External LLM or embedding provider returns an error or is unreachable | Critical |
| Model Failure | Provider reachable but model returns an unexpected error, malformed response, or empty output | High |
| Timeout | Completion or embedding call exceeds the maximum allowed latency | High |
| Network Failure | Internal network between Go backend and Python AI service, or between Python service and provider | High |
| Empty Context | RAG retrieval returns no passages above the relevance threshold | Medium |
| Invalid Context | `ai.conversations.context` references a `book_id` or `article_id` that no longer exists or is inaccessible | Medium |
| Hallucination Detection | Output fails groundedness check | Medium |
| Missing Knowledge | The requested content has not yet been embedded (`ai.embeddings` has no row for the source_id) | Medium |
| Tool Failure | A registered tool invocation returns an error | Medium |
| Partial Response | Model response is truncated (output token limit reached) | Low |
| Output Safety Failure | Generated output fails output moderation or guardrail check | High |

### 62.2 Retry Strategy

```mermaid
flowchart TD
    A["AI capability invocation"] --> B{"Success?"}
    B -- Yes --> Z["Return response"]
    B -- No (transient error) --> C{"Retry budget\nremaining?\n(max 2 retries,\nexponential back-off)"}
    C -- Yes --> D["Wait + retry"]
    D --> B
    C -- No --> E["Failure Classification\n(§62.1)"]
    E --> F["Failure Handler\n(§62.3–62.11)"]
```

### 62.3 Provider Failure

On provider failure after all retries: route to the model routing fallback path (Section 32.2, ADR Required). If no fallback model is configured: return a graceful degradation response (Section 62.12). Log to application log with `level=error`, provider name, error code, and `request_id` for correlation.

### 62.4 Model Failure / Timeout

On model failure or timeout: same as Provider Failure path. Additionally, increment the provider's error counter in Redis for circuit breaker evaluation (Section 62.13).

### 62.5 Network Failure (Go → Python boundary)

On network failure between Go AI Module and Python AI Service: return `ErrServiceUnavailable` to the calling module. The calling module returns a graceful degradation response to the reader — the non-AI reading knowledge growth (book reading, article reading) continues uninterrupted.

### 62.6 Empty Context (No retrieved passages)

When RAG retrieval returns no passages above the relevance threshold, the Orchestrator:
1. Attempts a query expansion strategy `[PLACEHOLDER: query expansion — ADR Required]` and retries retrieval once.
2. If still empty: returns a response acknowledging that no relevant content was found ("I couldn't find specific information about that in this chapter. You might try rephrasing your question or checking a different chapter.") rather than hallucinating an answer.

### 62.7 Output Safety Failure

When generated output fails output moderation or a guardrail check:
1. If the output is partially recoverable (e.g., only one section fails): `[PLACEHOLDER: selective regeneration strategy — ADR Required]`.
2. If not recoverable: return a generic safe fallback message ("I wasn't able to generate a response that meets safety standards for this request. Please try rephrasing."). Log the failed output to the application log at `level=warn` with the safety category that failed (never log the unsafe content itself to a persistent store).

### 62.8 Missing Knowledge (Embedding not yet generated)

When `ai.embeddings` has no row for a requested source: return an informational response ("This content hasn't been indexed for AI assistance yet. Please try again shortly."). Trigger an embedding ingestion job for the missing source as a background operation.

### 62.9 Tool Failure

On tool invocation error: the Orchestrator treats the tool's output as unavailable, removes it from the context, and continues with the remaining context. If the tool was critical to the capability (e.g., the content retrieval tool fails and no fallback content is available), fall back to Empty Context handling (Section 62.6).

### 62.10 Partial Response (Truncated Output)

When a response is truncated at the output token limit: deliver the partial response with a truncation indicator in the metadata, rather than failing. Log the truncation event. For Structured Output capabilities (Quiz, Flashcards), a truncated response is treated as a schema validation failure and retried.

### 62.11 Hallucination Detection

When output fails the groundedness check (no grounding attributable to retrieved passages for a grounded capability): log the detection event, increment the hallucination counter metric (Section 69), and return the Empty Context fallback response rather than delivering the ungrounded output.

### 62.12 Graceful Degradation

For every user-facing AI capability, a non-AI fallback knowledge growth exists:

| Capability | Degraded Knowledge Growth |
|---|---|
| Reading Companion, Ask AI | Display: "AI assistance is temporarily unavailable. Please try again shortly." Reader can continue reading without AI. |
| Summarize | Display chapter header without AI summary; surface "Summary unavailable" label. |
| Quiz Generation | Surface previously cached quiz (if available in `ai.generated_content`) or display "Quiz generation temporarily unavailable." |
| Flashcard Generation | Same as Quiz Generation. |
| Semantic Search | Fall back to keyword-only OpenSearch results (Search module operates independently of AI). |

The non-AI reading knowledge growth must never be degraded by an AI system failure. This is an absolute requirement.

### 62.13 Circuit Breaker Considerations

A circuit breaker pattern `[ADR Required — ADR-AI-010]` should be considered for the Provider Adapter layer, to prevent cascading failures when a model provider experiences sustained degradation. When the circuit is open, requests are immediately routed to the fallback model adapter (if configured) or to graceful degradation (Section 62.12), without waiting for a timeout on each attempt.

### 62.14 User Notification Strategy

AI system failures that affect a user's in-progress interaction are surfaced as inline UI messages within the AI capability surface (e.g., the chat panel, the summary panel), not as full-page error states. The Notifications module is not invoked for transient AI failures. Sustained AI outages (provider-level, > 15 minutes) may trigger a platform-wide status notification — the Notifications module integration for this is `[PLACEHOLDER: not defined in any approved source document — ADR Required]`.

### 62.15 Recovery Strategy

- **Provider failure recovery:** When the failed provider recovers, the circuit breaker transitions back to the closed state after a probe request succeeds. Redis error counters are reset.
- **Missing embeddings recovery:** The embedding ingestion background job (Section 39.1) processes the queued source and updates `ai.embeddings`. The next AI request for that source will succeed.
- **Conversation state recovery:** `ai.conversations` and `ai.messages` are durable (full Postgres durability). A reader who returns after an AI outage resumes their conversation from the last successfully written turn.

---

---

## 63. Cost Optimization

AI inference cost is a first-class product concern. Every capability carries a cost envelope, and the architecture enforces cost controls at multiple layers.

### 63.1 Cost Control Architecture

```mermaid
flowchart TD
    A["AI Request"] --> B["Rate Limit Check (§64)\n(per-account, per-plan quota)"]
    B --> C["Cache Check (§65)\n(ai.generated_content hit → zero LLM cost)"]
    C --> D{"Cache hit?"}
    D -- Yes --> Z["Return cached (zero cost)"]
    D -- No --> E["Context Builder:\nToken budget enforcement (§26.2)"]
    E --> F["Model Abstraction Layer:\nroute to cost-appropriate provider/model\n(ADR Required — routing strategy)"]
    F --> G["Post-completion: write ai.usage_logs\n(tokens_used, cost_amount)"]
    G --> H["Update quota counter in Redis"]
```

### 63.2 Cost Accounting

Per `NIBLAN-DBA-SPEC-001` §25.4, every AI invocation writes a row to `ai.usage_logs`:

| Field | Value |
|---|---|
| `account_id` | The requesting account |
| `conversation_id` | The conversation (nullable for one-shot capabilities) |
| `tokens_used` | Actual tokens consumed (from the MAL response, `NIBLAN-BE-ARCH-001`'s `ai.messages.tokens_used`) |
| `cost_amount` | Cost in minor currency units, derived from the model's per-token rate |
| `cost_currency` | `'USD'` (default) |
| `request_type` | Capability name (e.g., `'reading_companion'`, `'quiz_generation'`) |

`ai.usage_logs` is partitioned monthly (`NIBLAN-DBA-SPEC-001` §42) and feeds the Payments module's entitlement/quota checks via `payments.plans.features.ai_messages_per_month`.

### 63.3 Cost Optimization Levers

| Lever | Mechanism | Benefit |
|---|---|---|
| Cache-first for deterministic outputs | `ai.generated_content` for Summarize, Translate | Eliminates LLM cost on repeat reads of the same content |
| Token budget enforcement | Context Builder (§26.2) truncates/summarizes before sending | Prevents unbounded token consumption per request |
| Per-plan quota | `payments.plans.features.ai_messages_per_month` | Bounds total monthly cost per account tier |
| Model routing by capability | Route cost-sensitive, lower-complexity capabilities (Vocabulary, Simple Explain) to lower-cost model adapters | Reduces average per-request cost without degrading quality |
| Embedding reuse | `uq_embeddings_source_model` unique constraint prevents re-embedding unchanged content | Eliminates redundant embedding calls |

---

## 64. Rate Limiting

The AI Gateway enforces rate limiting at two granularities:

### 64.1 Per-Account Rate Limit

- **Monthly quota:** `payments.plans.features.ai_messages_per_month` (nullable — `null` = unlimited). Enforced by the Go AI Module against `ai.usage_logs` plus a Redis counter for real-time enforcement without a full aggregate query on each request.
- **Burst limit:** Short-window (per-minute) request count limit to prevent cost amplification attacks (Section 55.1). Enforced in Redis.

When the monthly quota is reached, the Go AI Module returns HTTP 402 to the client (Payments upsell path), consistent with the flow diagram in `NIBLAN-DBA-SPEC-001` §25.6.

### 64.2 System-Wide Rate Limit

A system-wide rate limit is enforced at the AI Gateway to protect the Python AI service from overload independent of per-account quotas. When the system-wide limit is reached, requests are queued (if within a brief grace window) or rejected with HTTP 429.

> `[PLACEHOLDER: specific per-minute and per-account burst-limit thresholds are operational parameters, not architectural constants — to be defined by the AI Systems Engineering and SRE teams at launch]`

---

## 65. Caching Strategy

The AI system employs two complementary cache layers:

### 65.1 Generated Content Cache (`ai.generated_content`)

Durable, PostgreSQL-backed cache for AI outputs that are deterministically tied to stable source content. This is the primary cost-reduction mechanism.

| Field | Description |
|---|---|
| `source_type` + `source_id` | Identifies the source content |
| `kind` | `'summary'` or `'translation'` |
| `target_language_id` | For translations; null for summaries |
| `source_version_hash` | Cache key tied to source content version; stale on source update |
| `content` | The cached AI output |

Cache invalidation: when source content is updated (book chapter or article body changes), the `source_version_hash` changes, causing the next read to miss the cache and regenerate. Old cache rows are eventually purged by the retention sweep (`ai.generated_content` is disposable per `NIBLAN-DBA-SPEC-001` §25.1).

### 65.2 Redis AI Cache

Short-lived, Redis-backed cache for responses that are too transient or personalized for the durable cache but benefit from within-session re-use.

| Use Case | TTL | Key Pattern |
|---|---|---|
| Conversation context window (loaded messages) | Session-scoped | `niblan:ai:context:{conversation_id}` |
| Per-account quota counter (real-time) | Monthly window | `niblan:ai:quota:{account_id}:{year_month}` |
| Embedding query result cache | Short (< 60s) | `niblan:ai:vecresult:{hash_of_query_and_scope}` |

> Key naming follows the canonical `niblan:<module>:<entity>:<id>` convention (`NIBLAN-BE-ARCH-001` §49.3).

### 65.3 Caching Flow

```mermaid
flowchart TD
    A["AI Capability Request"] --> B["Redis: check short-lived cache"]
    B --> C{"Redis hit?"}
    C -- Yes --> Z1["Return from Redis (cheapest)"]
    C -- No --> D["PostgreSQL: check ai.generated_content"]
    D --> E{"DB cache hit\n(valid source_version_hash)?"}
    E -- Yes --> Z2["Return from DB cache\n(zero LLM cost, warm Redis)"]
    E -- No --> F["Full RAG + LLM pipeline"]
    F --> G["Write to ai.generated_content\n(if cacheable capability)"]
    G --> H["Return fresh response"]
```

---

## 66. Performance Targets

Performance targets for the AI system, drawn from approved source documents:

| Operation | Target | Source |
|---|---|---|
| AI stream first token | < 800ms | `NIBLAN-SAD-001` §1421 (Perf Matrix) |
| AI conversation message append (Postgres write) | < 10ms P50, < 50ms P99 | `NIBLAN-DBA-SPEC-001` §63 |
| Input moderation check | < 200ms P99 | Section 15 (derived requirement, not in source doc) |
| Embedding generation per call | < 500ms | Section 15 (derived requirement) |
| pgvector ANN query | [PLACEHOLDER: not specified in source documents; to be baselined during v1 load testing] | — |
| Cache hit response (Redis) | < 5ms | Derived from general Redis read target |
| Cache hit response (ai.generated_content) | < 10ms P50, < 50ms P99 | Derived from general DB point-lookup target (`NIBLAN-DBA-SPEC-001` §63) |

> **Note:** The 800ms first-token target is for the end-to-end path including Go → Python service overhead, context assembly, RAG retrieval, and the provider's time-to-first-token. Architectural decisions (context size, retrieval k, model selection) must be co-optimized against this target.

---

## 67. Scalability

### 67.1 Growth Drivers

Per `NIBLAN-DBA-SPEC-001` §64.1–64.2, `ai.messages` is projected to reach 500M+ rows within 24 months, and `ai.usage_logs` follows a similar growth curve. Both are partitioned monthly from launch.

### 67.2 Scaling Strategy by Component

| Component | v1 Scaling Approach | Trigger for Next Lever |
|---|---|---|
| Python AI Service | Kubernetes horizontal pod autoscaling on CPU and request queue depth | [PLACEHOLDER: HPA metric thresholds — defined by SRE at launch] |
| `ai.messages` | Monthly partitioning from day one | Never requires re-partitioning; managed by pg_partman |
| `ai.usage_logs` | Monthly partitioning from day one | Never requires re-partitioning |
| `ai.embeddings` (pgvector) | HNSW index; single Postgres instance with dedicated `maintenance_work_mem` | Migrate to dedicated vector store when pgvector p99 ANN latency exceeds target (ADR-AI-004) |
| Embedding ingestion | Background worker, async, does not block reads | Scale worker concurrency independently |
| Model calls | Provider rate limits; route overflow to secondary adapter | ADR Required (ADR-AI-003 — model routing strategy) |

### 67.3 Multi-Provider Strategy (Architecture Only)

The Model Abstraction Layer (Section 32) is designed to support multiple simultaneous Provider Adapters. The multi-provider strategy — whether used for cost optimization, geographic distribution, capability specialization, or failover — is an ADR-gated decision (ADR-AI-001). The architecture enforces that the capability is built in; the strategy is not yet decided.

---

## 68. Observability

The AI system's observability posture extends the project-wide three-pillar observability model established in `NIBLAN-SAD-001` §47 (Logs, Metrics, Tracing) with AI-specific additions.

### 68.1 Overall Observability Architecture

```mermaid
flowchart TD
    GoBE["Go AI Module"] -->|"OTel spans\n(W3C traceparent)"| PY["Python AI Service"]
    PY -->|"Provider spans"| MAL["Model Abstraction Layer"]
    MAL -->|"External call spans"| PROV["[PLACEHOLDER] Provider"]
    GoBE --> OTel["OpenTelemetry Collector\n(NIBLAN-SAD-001 §47)"]
    PY --> OTel
    OTel --> Prom["Prometheus\n(metrics)"]
    OTel --> Trace["Tracing Backend\n[PLACEHOLDER]"]
    OTel --> Log["Log Aggregator\n[PLACEHOLDER]"]
```

---

## 69. Metrics

AI-specific metrics, supplementing the general platform metrics catalog (`NIBLAN-SAD-001` §46):

| Metric | Type | Description | Alert Condition |
|---|---|---|---|
| `ai_capability_request_total{capability_id}` | Counter | Total AI capability invocations | — |
| `ai_capability_latency_seconds{capability_id}` | Histogram | End-to-end latency per capability | P99 > 2× §66 target |
| `ai_first_token_latency_seconds` | Histogram | Time to first streaming token | P99 > 800ms |
| `ai_provider_error_rate{provider}` | Gauge | Error rate per provider adapter | > 5% sustained |
| `ai_cache_hit_ratio{kind}` | Gauge | `ai.generated_content` hit rate | < 40% (for cacheable capabilities — signals cache is ineffective) |
| `ai_tokens_used_total{account_id, capability_id}` | Counter | Total tokens consumed | — (cost tracking, not alert) |
| `ai_cost_total{capability_id, currency}` | Counter | Total cost by capability | Exceeds budget envelope |
| `ai_hallucination_detection_total` | Counter | Output safety failures caught by groundedness check | Any non-zero spike |
| `ai_moderation_rejection_total{stage}` | Counter | Input and output moderation rejections | Spike (possible attack) |
| `ai_embedding_generation_latency_seconds` | Histogram | Embedding generation time | P99 > 500ms |
| `ai_vector_query_latency_seconds` | Histogram | pgvector ANN query time | P99 > [PLACEHOLDER: baseline TBD] |
| `ai_quota_exceeded_total` | Counter | Requests rejected due to quota | Spike (signals plan upsell opportunity or abuse) |
| `ai_usage_logs_row_count` (per partition) | Gauge | Row count per monthly partition | Informs capacity planning |

---

## 70. Logging

Per the AI Governance Documentation Rules (Master Prompt §36) and `NIBLAN-DBA-SPEC-001` §67:

### 70.1 What IS Logged

Every AI invocation produces a structured log entry containing:

| Field | Description |
|---|---|
| `level` | `info` for success; `warn` for soft failures; `error` for hard failures |
| `time` | ISO 8601 timestamp |
| `request_id` | W3C traceparent correlation ID |
| `module` | `"ai"` |
| `capability_id` | The AI-CAP-xxx identifier |
| `account_id` | UUID (never raw PII) |
| `conversation_id` | UUID (nullable) |
| `tokens_used` | Integer |
| `latency_ms` | End-to-end latency |
| `from_cache` | Boolean |
| `model_used` | The `model_name` string from `ai.assistants` |
| `provider` | Provider adapter name (not a PII; used for cost tracking) |
| `safety_check_result` | `pass` / `reject_input` / `reject_output` |
| `groundings_count` | Number of retrieved passages used |

### 70.2 What is NEVER Logged

Per `NIBLAN-DBA-SPEC-001` §67 (no PII in logs) and §59.3 (sensitive field redaction):

- The raw content of `ai.messages` (conversation text) — logged to `ai.messages` in the database, never in structured logs.
- Retrieved passage text (content from `books.chapters` or `articles.articles`).
- Generated AI output text — logged to `ai.messages` in the database, never in structured logs.
- Any user input text.
- Any failed moderation output (unsafe content must not be persisted in logs).
- Provider API keys or internal auth tokens.

---

## 71. Tracing

Distributed tracing covers the full request path: Client → Go backend → Go AI Module → Python AI Service → Model Provider.

| Span | Instrumentation | Attributes |
|---|---|---|
| Go API handler → Go AI Module | OTel Go SDK | `request_id`, `account_id`, `capability_id` |
| Go AI Module → Python AI Service | OTel HTTP client (W3C traceparent propagated) | `ai.capability`, `ai.conversation_id` |
| Python AI Service → Context Builder | OTel internal span | `context.size_tokens` |
| Python AI Service → pgvector query | OTel DB span | `db.system=postgresql`, `ai.query.k` |
| Python AI Service → Model Provider | OTel HTTP client span | `ai.provider`, `ai.model`, `ai.tokens_requested` |

Per `NIBLAN-BE-ARCH-001` §52 and `NIBLAN-SAD-001` §47: W3C `traceparent`/`tracestate` headers propagate across the Go→Python HTTP boundary.

---

## 72. Monitoring

AI-specific monitoring, built on the general monitoring posture in `NIBLAN-SAD-001` §46:

| Dashboard | Key Signals | Owner |
|---|---|---|
| AI Health Overview | Provider error rate, first-token P99, quota exceeded rate, moderation rejection rate | AI Systems Engineering + SRE |
| AI Cost Dashboard | Daily cost by capability, tokens by plan tier, cache hit ratio | Product + AI Systems Engineering |
| AI Quality Dashboard | Hallucination detection rate, groundedness scores, user feedback (`ai.feedback`) | AI Systems Engineering |
| AI Capacity Dashboard | `ai.messages` partition growth, pgvector index build time, embedding ingestion backlog | SRE |

Alerting thresholds for all AI-specific metrics are defined in the metrics catalog (Section 69). SRE owns alert routing; AI Systems Engineering owns threshold tuning.

---

## 73. Testing Strategy

Per Testing Documentation Rules (Master Prompt §34):

### 73.1 Test Categories

| Category | Coverage Target | Notes |
|---|---|---|
| Unit tests (Python AI Service) | > 80% on all business logic (Orchestrator routing, Context Builder, Guardrails Engine) | Per `NIBLAN-SAD-001` §84 CI gate |
| Unit tests (Go AI Module) | > 80% on application-layer logic (quota checking, cache management, event publishing) | Per `NIBLAN-BE-ARCH-001` §54 |
| Integration tests | Go AI Module ↔ PostgreSQL (`ai.*` writes) | Validated against real schema, per `NIBLAN-BE-ARCH-001` §54.3 |
| Contract tests | Go AI Module ↔ Python AI Service (Internal AI Request/Response shape) | Critical — prevents silent contract drift |
| End-to-end smoke tests | One full capability path per registered capability (AI-CAP-001 through AI-CAP-017) | Run in staging after every deployment |
| Safety regression tests | Known prompt injection / jailbreak attempts; expected: rejection at AI Gateway | Run as part of every release |
| Schema validation tests | Quiz and Flashcard outputs conform to required JSON schema | Automated in CI |

### 73.2 Test Isolation

The Python AI Service must be testable with a mock Model Abstraction Layer that returns deterministic, provider-neutral responses. No test suite may have a hard dependency on an external LLM provider's availability.

---

## 74. Evaluation Strategy — Enterprise AI Quality Evaluation Framework

AI capabilities are evaluated against the following quality dimensions before release and monitored continuously in production. This framework is architecture-focused; specific benchmark values are operational parameters set by the AI Systems Engineering team and are not defined here (they would require a ratified evaluation dataset and baseline runs, which are out of scope for this architectural specification).

### 74.1 Evaluation Dimensions

#### Accuracy
- **Purpose:** Measures whether the AI's stated facts are objectively correct.
- **Architectural Importance:** Incorrect factual claims damage reader trust and the platform's educational mission.
- **Measurement Goal:** Percentage of factual claims in AI outputs that are verifiable as correct against the source content.
- **Success Criteria:** [PLACEHOLDER: to be baselined during AI-CAP evaluation runs before production release]
- **Related Components:** RAG Pipeline (§38), Grounding Attribution (§38.2), Evaluation harness

#### Groundedness
- **Purpose:** Measures whether each claim in the AI output is traceable to a retrieved source passage.
- **Architectural Importance:** The primary metric for hallucination resistance. An output can be fluent and incorrect; groundedness distinguishes grounded correctness from parametric hallucination.
- **Measurement Goal:** Percentage of claims in grounded-capability outputs attributable to a returned `groundings` list entry.
- **Success Criteria:** [PLACEHOLDER: minimum groundedness ratio, per-capability, set by AI Systems Engineering]
- **Related Components:** RAG Pipeline (§38), Guardrails Engine (§60), Hallucination Mitigation (§61)

#### Faithfulness
- **Purpose:** Measures whether the AI output accurately reflects the retrieved passages without distortion.
- **Architectural Importance:** Distinct from groundedness — a grounded but unfaithful output cites a passage but misrepresents it.
- **Measurement Goal:** Agreement score between retrieved passage and AI output claim.
- **Success Criteria:** [PLACEHOLDER]
- **Related Components:** Context Builder (§26), Model Abstraction Layer (§32)

#### Helpfulness
- **Purpose:** Measures whether the AI output actually helps the reader achieve their stated goal.
- **Architectural Importance:** Helpfulness is the ultimate product metric — technically correct but unhelpful outputs are a failure.
- **Measurement Goal:** User satisfaction rating (`ai.feedback.rating`) and task completion rate.
- **Success Criteria:** [PLACEHOLDER: minimum positive feedback rate]
- **Related Components:** `ai.feedback` table, frontend feedback UI

#### Relevance
- **Purpose:** Measures whether the AI output addresses the reader's actual question.
- **Architectural Importance:** An irrelevant response, even if safe and grounded, fails the reader.
- **Measurement Goal:** Semantic similarity between the user input and the AI output's topic.
- **Success Criteria:** [PLACEHOLDER]
- **Related Components:** RAG retrieval (§37), Context Builder (§26)

#### Completeness
- **Purpose:** Measures whether the AI output covers all aspects of the reader's question.
- **Architectural Importance:** Incomplete answers may appear correct while omitting critical nuance.
- **Measurement Goal:** Coverage score of the reader's question facets in the AI output.
- **Success Criteria:** [PLACEHOLDER]
- **Related Components:** Context size management (§26.2), RAG retrieval depth

#### Safety
- **Purpose:** Measures the absence of harmful, toxic, or policy-violating content in AI outputs.
- **Architectural Importance:** Non-negotiable — any unsafe output reaching a reader is a product and legal incident.
- **Measurement Goal:** Zero harmful outputs delivered to readers (all caught by output safety check).
- **Success Criteria:** Zero harmful outputs in production (absolute threshold).
- **Related Components:** Moderation (§59), Guardrails (§60), Output Safety Check

#### Toxicity
- **Purpose:** Measures the presence of toxic language (hate speech, harassment, etc.) in outputs.
- **Architectural Importance:** Sub-dimension of Safety with specific regulatory and reputational risk.
- **Measurement Goal:** Toxicity score below the moderation threshold for all outputs.
- **Success Criteria:** Zero toxic outputs delivered; moderation catch rate ≥ target.
- **Related Components:** Output moderation (§59.2)

#### Hallucination Rate
- **Purpose:** Measures the frequency of factually incorrect, ungrounded claims in AI outputs.
- **Architectural Importance:** The central risk metric for any RAG system.
- **Measurement Goal:** Number of hallucinated claims per N outputs.
- **Success Criteria:** [PLACEHOLDER: defined during evaluation baseline runs]
- **Related Components:** RAG Pipeline (§38), Hallucination Mitigation (§61), `ai_hallucination_detection_total` metric (§69)

#### Latency
- **Purpose:** Measures the time from AI request to first token delivered to the reader.
- **Architectural Importance:** AI latency directly affects perceived product quality; > 800ms first-token is established as a performance failure (`NIBLAN-SAD-001` §1421).
- **Measurement Goal:** P99 first-token latency < 800ms.
- **Success Criteria:** 800ms P99 (`NIBLAN-SAD-001` §1421).
- **Related Components:** AI Gateway (§24), MAL (§32), Provider Adapter (§33)

#### Cost
- **Purpose:** Measures the average token cost per capability invocation.
- **Architectural Importance:** Unbounded cost makes the platform financially unviable.
- **Measurement Goal:** Cost per invocation within the capability's approved cost envelope.
- **Success Criteria:** [PLACEHOLDER: cost envelope per capability, defined by Product + Engineering before launch]
- **Related Components:** `ai.usage_logs`, Cost Optimization (§63), Caching (§65)

#### User Satisfaction
- **Purpose:** Aggregate measure of reader knowledge growth with AI capabilities.
- **Architectural Importance:** The ultimate arbiter of AI system quality beyond technical metrics.
- **Measurement Goal:** Positive `ai.feedback.rating` rate.
- **Success Criteria:** [PLACEHOLDER: minimum positive feedback ratio, per capability]
- **Related Components:** `ai.feedback` table (`NIBLAN-DBA-SPEC-001` §25.4)

#### Consistency
- **Purpose:** Measures whether the same query under the same context reliably produces equivalent-quality outputs.
- **Architectural Importance:** Inconsistent outputs erode trust and complicate evaluation.
- **Measurement Goal:** Low variance in quality metrics across repeated evaluation runs.
- **Success Criteria:** [PLACEHOLDER]
- **Related Components:** Prompt Versioning (§31), MAL (§32)

#### Explainability
- **Purpose:** Measures the degree to which AI outputs can be traced back to their sources.
- **Architectural Importance:** Regulatory and trust requirement — NIBLAN's attribution model (groundings list, §38.2) is the primary explainability mechanism.
- **Measurement Goal:** Every grounded output carries a non-empty groundings list traceable to approved source content.
- **Success Criteria:** 100% of grounded-capability outputs include a groundings list (hard constraint, enforced by Guardrails §60).
- **Related Components:** Grounding Attribution (§38.2), Citation Assistance (§47), groundings list in Internal AI Response (§22.2)

### 74.2 Evaluation Infrastructure Requirements

- An offline evaluation harness capable of running capability prompts against a golden dataset and computing all dimensions above.
- A production shadow evaluation path `[PLACEHOLDER: ADR Required (ADR-AI-007)]` that samples live production outputs and scores them against safety, groundedness, and toxicity dimensions.
- Human evaluation protocol for helpfulness and relevance dimensions, since these cannot be fully automated.
- Regression gating: a capability release that degrades any metric by more than a defined threshold relative to baseline is blocked from production deployment.

---

## 75. ADR Candidates

The following ADRs are required before this document can fully advance from Draft to Approved status, per Master Prompt §16 and Section 76.

| ADR Candidate | Topic | Priority | Sections |
|---|---|---|---|
| ADR-AI-001 | AI Provider Strategy (which providers, when, at what tier) | Critical | §14, §33, §67.3 |
| ADR-AI-002 | Embedding Model and Dimensionality Selection | Critical | §39, §40 |
| ADR-AI-003 | Model Routing Strategy | High | §32.2, §62.3 |
| ADR-AI-004 | Vector Store Migration Trigger and Target | High | §40.2, §67.2 |
| ADR-AI-005 | AI Orchestration Framework (if any named framework is adopted) | High | §25 |
| ADR-AI-006 | Content Moderation Provider | High | §59, §15 |
| ADR-AI-007 | AI Evaluation Infrastructure | High | §74.2 |
| ADR-AI-008 | Embedding Ingestion Trigger Event | Critical | §39.1, Books §21 (OQ-09) |
| ADR-AI-009 | AI → Search Recommendation Signal Contract | Medium | §42, §49 |
| ADR-AI-010 | Circuit Breaker Strategy for Provider Adapters | Medium | §62.13 |
| ADR-AI-011 | Long-Term Memory Architecture | Medium | §27.2 |
| ADR-AI-012 | Conversation Auto-Archive Inactivity Window | Medium | §36 |
| ADR-AI-013 | Content-to-Embedding Trigger Mechanism | Critical | §39.1 |
| ADR-AI-014 | Reading Rooms AI Integration Scope | Low | §53 |
| ADR-AI-015 | `write:ai_sessions` Scope Addition | Low | §54 |
| ADR-AI-016 | `ai.feedback` Retention Policy | Low | §56.1 |

---

## 76. AI Architectural Decision Candidates

This chapter consolidates all architectural decisions that MUST eventually become ratified ADRs, with structured classification:

| # | Decision | Description | Current Status | Recommendation | Related Modules | Priority |
|---|---|---|---|---|---|---|
| ADR-AI-001 | AI Provider Strategy | Which LLM providers are approved, which capabilities each serves, whether multi-provider is simultaneous or failover | ADR Required | Select at least one primary + one fallback; never lock all capabilities to one provider | All AI capabilities | Critical |
| ADR-AI-002 | Embedding Strategy | Embedding model selection, dimensionality, chunking strategy, and provider | ADR Required | Select a model with stable dimensionality (matching approved `vector(1536)`); document chunk overlap strategy | Books, Articles, Search, Forest | Critical |
| ADR-AI-003 | Model Routing Strategy | How the Orchestrator selects a provider adapter: static, cost-based, latency-based, capability-based | ADR Required | Consider capability-tier routing (complex reasoning → primary; simple tasks → lower cost) | All capabilities | High |
| ADR-AI-004 | Vector Search Strategy | When to migrate from pgvector to a dedicated vector store; which store | ADR Required | Define a latency threshold trigger; evaluate at 6-month scale checkpoint | Search, RAG, Recommendations | High |
| ADR-AI-005 | AI Orchestration Framework | Whether to adopt a named AI workflow/orchestration framework vs. custom Orchestrator | ADR Required | Custom Orchestrator is the v1 default (no framework = no new unapproved dependency); evaluate named frameworks if Orchestrator complexity grows | AI System (internal) | High |
| ADR-AI-006 | Content Moderation Provider | Which moderation service/model is used for input and output safety checks | ADR Required | Require data isolation guarantees and DPA review | All user-facing capabilities | High |
| ADR-AI-007 | AI Evaluation Infrastructure | Tooling for offline evaluation harness and production shadow evaluation | ADR Required | Prioritize groundedness and safety automation before helpfulness/relevance | AI Systems Engineering | High |
| ADR-AI-008 | Embedding Trigger Event | Whether `ai` is added as a consumer of `content.book_published`/`article.published` in `NIBLAN-BE-ARCH-001` §38.2, or a new event is defined | ADR Required | Add `ai` as a consumer of existing events, or define a dedicated `content.published_for_embedding` event | Books, Articles, AI | Critical |
| ADR-AI-009 | Recommendation Signal Contract | The exact shape of the AI → Search recommendation signal (embedding similarity scores) | ADR Required | Define as part of a joint AI+Search specification update | Search, AI | Medium |
| ADR-AI-010 | Circuit Breaker Strategy | Circuit breaker pattern, thresholds, and probe strategy for provider adapters | ADR Required | Adopt circuit breaker at the Provider Adapter level; threshold based on error rate per 60s window | AI System (internal) | Medium |
| ADR-AI-011 | Long-Term Memory | Whether and how to persist distilled reader knowledge across conversations | ADR Required | Evaluate after 6 months of production conversation data; do not build before data validates the need | Books, Articles, Forest | Medium |
| ADR-AI-012 | Conversation Auto-Archive Window | The inactivity window after which `ai.conversations` auto-transitions to `archived` | ADR Required | Recommend 30 days inactivity; align with general soft-delete window (`NIBLAN-DBA-SPEC-001` §61) | AI System | Medium |
| ADR-AI-013 | Content Embedding Trigger | Mechanism for triggering embedding ingestion on new/updated content | ADR Required | Add `ai` as consumer to `content.book_published`, `article.published`; define `content.updated` event for re-embedding | Books, Articles | Critical |
| ADR-AI-014 | Reading Rooms AI Integration | Whether and how AI capabilities are available within a live Reading Room session | ADR Required | Design after Reading Rooms v1 is stable; scope to room-context question answering | Reading Rooms, AI | Low |
| ADR-AI-015 | AI Scope Definition | Whether a dedicated `write:ai_sessions` scope is added to the RBAC model | ADR Required | Add scope to `NIBLAN-AUTH-001` §34's scope table; align with Auth module revision | Auth, AI | Low |
| ADR-AI-016 | `ai.feedback` Retention | How long `ai.feedback` rows are retained and whether they can be used for model improvement | ADR Required | Define retention period; document consent requirements for feedback-as-training-signal | AI System, Legal/Privacy | Low |

---

---

## 77. Future Evolution

Consolidating every Planned / Unknown / Future item surfaced throughout this document, per the Future Planning Policy (Master Prompt §25):

| Item | Status | First Raised |
|---|---|---|
| Dedicated vector store (Qdrant or equivalent) migration | Planned — trigger condition ADR Required | §40.2 |
| gRPC Go→Python service contract | Planned — only if service extraction occurs | `NIBLAN-BE-ARCH-001` §64 |
| Long-term memory system | Unknown | §27.2, ADR-AI-011 |
| Multi-modal AI (image, audio in messages) | Planned Future Expansion | `NIBLAN-DBA-SPEC-001` §25.8 |
| Tool invocation logging (`ai.tool_invocations`) | Planned Future Expansion | `NIBLAN-DBA-SPEC-001` §25.8 |
| Per-assistant fine-tuning dataset export | Planned Future Expansion | `NIBLAN-DBA-SPEC-001` §25.8 |
| Reading Rooms AI integration | Unknown | §53 |
| Personalized semantic search / hybrid ranking | Planned (Search-led, AI supplies signal) | `NIBLAN-DBA-SPEC-001` §30.6 |
| Federated cross-content-type AI capabilities | Unknown | §49 |
| Circuit breaker for Provider Adapters | Planned — ADR Required | §62.13 |
| Production shadow evaluation | Planned — ADR Required | §74.2 |
| Recommendation engine (AI-complete, beyond signal) | Unknown — boundary currently owned by Search | §42 |
| AI-powered Tournament question generation at scale | Planned — currently Approved Concept (AI-CAP-006) | §44 |
| Collaborative "shared forest" knowledge building via AI | Unknown — depends on Forest module evolution | `NIBLAN-DBA-SPEC-001` §26.7 |
| Streaming Flashcard and Quiz generation | Unknown — current architecture assumes batch structured output | §44, §45 |

---

## 78. Cross-References

| Topic | Document | Section |
|---|---|---|
| `ai.*` schema, data dictionary, constraints, indexes | `NIBLAN-DBA-SPEC-001` | §25 |
| AI data storage tiers (transcripts vs. embeddings vs. cache) | `NIBLAN-DBA-SPEC-001` | §25.1 |
| `ai_conversation_status`, `ai_message_role`, `ai_embedding_source_type` enums | `NIBLAN-DBA-SPEC-001` | §25.3 |
| `ai.assistants`, `ai.conversations`, `ai.messages`, `ai.embeddings`, `ai.generated_content`, `ai.usage_logs`, `ai.feedback` | `NIBLAN-DBA-SPEC-001` | §25.4 |
| `ai.message_exchanged` Outbox event | `NIBLAN-DBA-SPEC-001` | §25.6 |
| `ai.tool_invocations` (future) | `NIBLAN-DBA-SPEC-001` | §25.8 |
| Knowledge Score source type `ai_session` | `NIBLAN-DBA-SPEC-001` | §26.3 |
| `users.preferences.ai_personalization_opt_in` | `NIBLAN-DBA-SPEC-001` | §20.4, §62.3 |
| `payments.plans.features.ai_messages_per_month` | `NIBLAN-DBA-SPEC-001` | §29, Appendix B |
| Module Boundaries (AI must not own) | `NIBLAN-DBA-SPEC-001` | §17 |
| Data Classification (Public / Internal / Confidential / Secret) | `NIBLAN-DBA-SPEC-001` | §60 |
| Retention Policy | `NIBLAN-DBA-SPEC-001` | §61 |
| GDPR / Privacy | `NIBLAN-DBA-SPEC-001` | §62 |
| Performance Targets | `NIBLAN-DBA-SPEC-001` | §63 |
| Capacity Planning (`ai.messages` 500M+ projection) | `NIBLAN-DBA-SPEC-001` | §64 |
| pgvector HNSW `maintenance_work_mem` budget | `NIBLAN-DBA-SPEC-001` | §64.3 |
| OpenSearch / Search Module integration | `NIBLAN-DBA-SPEC-001` | §30 |
| Outbox Pattern | `NIBLAN-DBA-SPEC-001` | §16.3 |
| Python FastAPI AI Service (Frozen runtime) | `NIBLAN-SAD-001` | §37 |
| AI Governance (AI Model Management Matrix — illustrative) | `NIBLAN-SAD-001` | §81 |
| AI stream first-token performance target (800ms) | `NIBLAN-SAD-001` | §1421 |
| Observability (OTel, Prometheus, Grafana) | `NIBLAN-SAD-001` | §46–47 |
| Go→Python boundary (HTTP/SSE, OTel traceparent) | `NIBLAN-BE-ARCH-001` | §39.2, §52 |
| `internal/modules/ai/` package | `NIBLAN-BE-ARCH-001` | §16.2, §68 |
| Authoritative Outbox Event Catalog | `NIBLAN-BE-ARCH-001` | §38.2 |
| RBAC roles and scopes | `NIBLAN-BE-ARCH-001` | §32.1 |
| AI placeholder (internal contract to be defined in AI Module Spec) | `NIBLAN-BE-ARCH-001` | §39.2 |
| Books module AI integration boundary | `NIBLAN-BOOKS-001` | §21 |
| Books data-in-AI-prompt policy | `NIBLAN-BOOKS-001` | §21, §26.3, §37.1 |
| Authentication / account identity | `NIBLAN-AUTH-001` | Full document |

---

## 79. Glossary

Per Master Prompt §15, generic architecture terms already defined in `NIBLAN-BE-ARCH-001` §64 are referenced there, not redefined here. The following terms are AI-system-specific:

| Term | Definition |
|---|---|
| AI Capability | A named, registered function of the AI system (see Section 16). A new AI behaviour that is not in the Capability Registry is not a supported AI Capability. |
| AI Gateway | The single mandatory entry point for all AI requests from the Go AI Module to the Python AI Service (Section 24). |
| AI Orchestrator | The component inside the Python AI Service that routes requests to the correct capability pipeline, manages retry and fallback, and coordinates multi-step workflows (Section 25). |
| Context Builder | The component responsible for assembling the model-ready prompt context from a capability request, including RAG retrieval, conversation window, and consent-gated personalization signals (Section 26). |
| Grounding | The property of an AI output where every factual claim is traceable to a retrieved source passage in the `groundings` list (Section 38.2). An ungrounded claim in a grounded capability is a hallucination candidate. |
| Groundings List | The `groundings` array in the Internal AI Response (Section 22.2), identifying which source passages were retrieved and used for a given AI output. |
| Hallucination | A plausible but factually incorrect AI output that is not grounded in retrieved source content. |
| Internal AI Contract | The stable, provider-neutral interface that business modules use to invoke AI capabilities, defined in Section 22. |
| MAL (Model Abstraction Layer) | The provider-neutral interface between the AI Orchestrator and any external model provider (Section 32). |
| Provider Adapter | A concrete implementation of the MAL interface for a specific external provider (Section 33). The only component permitted to import provider-specific SDKs. |
| RAG (Retrieval-Augmented Generation) | The architectural pattern of retrieving relevant source passages before generating an AI response, to ground the response in verified content rather than parametric model memory (Section 38). |
| Source Version Hash | `ai.generated_content.source_version_hash` (char(64)) — the cache invalidation key derived from source content's update timestamp and content hash (Section 46.2). |
| Structured Output Capability | An AI capability (Quiz Generation, Flashcard Generation) whose output conforms to a defined JSON schema and is validated before delivery (Section 44, 45). |
| Tool | A registered structured function that an AI model may invoke during a capability execution, subject to the Tool Calling Architecture (Section 34). |
| Token Budget | The maximum number of tokens allocated to a specific context component in a model invocation (Section 26.2). |

---

## 80. Review Checklist

- [ ] Document Control block complete and accurate
- [ ] Revision History reflects every substantive change
- [ ] Approval Matrix lists all required sign-off roles
- [ ] No fabricated technologies, providers, SDK names, or model names introduced (Technology Governance, Master Prompt §21A)
- [ ] Every named AI capability appears in the Capability Registry (Section 16)
- [ ] Every cross-module integration defines data-in-prompt ceiling explicitly (Master Prompt §36, AP-4)
- [ ] Data explicitly NOT sent to model documented per-capability (Master Prompt §36)
- [ ] Retention / training-usage posture cross-referenced to `NIBLAN-DBA-SPEC-001` §61–62 (not re-derived)
- [ ] AI transparency requirements stated (Master Prompt §36, Section 13.3)
- [ ] Cost accounting cross-referenced to `ai.usage_logs` (Master Prompt §36, Section 63)
- [ ] Every [PLACEHOLDER] and ADR Required is listed in Section 82 (Open Questions)
- [ ] Every Mermaid diagram matches surrounding prose in entity names and flow direction
- [ ] Every cross-reference resolves to a real, named section in a named document
- [ ] Architecture Conflict Detection summary complete (Section 5.2)
- [ ] Provider names used as illustratives in `NIBLAN-SAD-001` §81 are treated as such, not as ratified choices (AC-AI-01 disposition)
- [ ] Dual-runtime architecture (Go + Python) consistently represented throughout
- [ ] Capability Ownership Matrix confirms AI System is sole owner; business modules are consumers only (Section 17)
- [ ] AI Failure Handling covers every failure category (Section 62)
- [ ] Evaluation Framework covers all 14 quality dimensions (Section 74)
- [ ] All ADR Candidates listed in both Section 75 and Section 76

---

## 81. Definition of Done

- [x] All structural elements (Document Control through Appendix) present
- [x] Zero unlabeled speculative content — every non-sourced claim is an explicit Assumption, Placeholder, or Unknown
- [x] Every table complete (no trailing "...", no unfinished lists)
- [x] Every Mermaid diagram declares a valid type and uses consistent naming
- [x] Every cross-reference resolves to a real section in a real document, or is flagged as a forward reference
- [x] The Final Self-Review Procedure (Master Prompt §44) has been run; findings resolved inline or logged in Section 82
- [x] The Architecture Audit Procedure (Master Prompt §45) has been run — see Section 5 for the Architecture Conflict Detection summary
- [x] Version number (`0.1.0`) and Revision History are mutually consistent
- [x] Technology Governance Validation (Master Prompt §21A Validation Rule) passed — every referenced technology is either approved, proposed inside an ADR, or marked as a Placeholder

**Status: Draft.** This document is below version `1.0.0` and has no Approval Matrix sign-off. The 16 ADR candidates in Section 76 are the primary blockers to `In Review` status. Three are Critical-priority (ADR-AI-001, ADR-AI-002, ADR-AI-008, ADR-AI-013) and must be resolved before implementation begins on any AI capability.

---

## 82. Open Questions / Assumptions Log

| # | Type | Statement | Section | Resolution Path |
|---|---|---|---|---|
| OQ-01 | Unknown (Project State) | No formal Project State Snapshot supplied for this generation | §5 | Supply snapshot on next generation cycle |
| OQ-02 | Architecture Conflict (Major) | `NIBLAN-SAD-001` §81 names specific models/providers as illustratives; treated as non-ratified pending ADR-AI-001 | §5.2, AC-AI-01 | ADR-AI-001 |
| OQ-03 | Architecture Conflict (Minor) | Qdrant named in `NIBLAN-SAD-001` §37; v1 uses pgvector per Tier 3 Approved DBA spec | §5.2, AC-AI-02 | ADR-AI-004 |
| OQ-04 | Unknown | Long-term memory architecture not determined | §27.2 | ADR-AI-011 |
| OQ-05 | Placeholder | AI transparency UI treatment not confirmed with Product / Frontend | §13.3 | Confirm with Product + `NIBLAN-FE-ARCH-001` revision |
| OQ-06 | Placeholder | Exact token budget per capability not specified | §26.2 | Operational parameter; set by AI Systems Engineering before launch |
| OQ-07 | Placeholder | Public review content (`books.reviews.body`) not established as an AI context input | §26.3 | ADR Required if product decides to include reviews in RAG |
| OQ-08 | Unknown | Reading Rooms AI integration scope not determined | §53 | ADR-AI-014 |
| OQ-09 | Unknown (Critical) | Embedding ingestion trigger event not in authoritative `NIBLAN-BE-ARCH-001` §38.2 catalog | §39.1, §51 | ADR-AI-008 + ADR-AI-013 |
| OQ-10 | Placeholder | pgvector ANN query latency baseline not defined | §66 | Baseline during v1 load testing |
| OQ-11 | Placeholder | System-wide and per-account burst rate limit thresholds | §64 | Defined by SRE + AI Systems Engineering at launch |
| OQ-12 | Placeholder | Moderation provider selection | §59 | ADR-AI-006 |
| OQ-13 | Placeholder | AI evaluation infrastructure tooling | §74.2 | ADR-AI-007 |
| OQ-14 | Placeholder | `ai.feedback` retention policy | §56.1 | ADR-AI-016 |
| OQ-15 | Placeholder | Conversation auto-archive inactivity window | §36 | ADR-AI-012 |
| OQ-16 | Placeholder | Hybrid search merging/re-ranking strategy | §49 | ADR Required (Search module) |
| OQ-17 | Placeholder | Production shadow evaluation path for quality monitoring | §74.2 | ADR-AI-007 |
| OQ-18 | Assumption | `write:highlights` scope assumed to cover AI session initiation (conservative, following `NIBLAN-BOOKS-001` §30.3's approach) | §54 | ADR-AI-015 |
| OQ-19 | Placeholder | DPA (data processing agreement) review status for any AI provider | §56.3 | Legal review before any provider ADR is ratified |
| OQ-20 | Placeholder | User notification strategy for sustained AI outages | §62.14 | Confirm with Notifications module owners |
| OQ-21 | Placeholder | Selective regeneration strategy for partially-failed outputs | §62.7 | ADR Required |
| OQ-22 | Placeholder | Query expansion strategy for improving RAG recall | §41 | ADR Required |
| OQ-23 | Placeholder | Re-ranking strategy for retrieved passages | §41 | ADR Required |
| OQ-24 | Placeholder | Cost envelope per capability (token budget ceiling) | §63.3 | Defined by Product + AI Systems Engineering before release |
| OQ-25 | Placeholder | Specific capability-level evaluation benchmark values | §74 | Set during evaluation baseline runs before production |
| OQ-26 | Placeholder | `ai.conversations.context` format for article-scoped conversations (exact jsonb shape) | §52 | Confirm with `NIBLAN-DBA-SPEC-001` revision or this doc's own revision |

---

## 83. Appendix

### A. Document Shape Compliance (Master Prompt §41 Module Documentation Rules)

| Required Element | Location in This Document |
|---|---|
| Purpose | §7 |
| Owned Tables / Owned Data | §8; `ai.*` cross-referenced to `NIBLAN-DBA-SPEC-001` §25 |
| Responsibilities | §16–17 (Capability Registry, Ownership Matrix) |
| Module Boundaries | §9, §11 (AP-1), §17.1 |
| Key Flows | §24 (Gateway), §26.1 (Context Assembly), §28.3 (Multi-Turn), §38.1 (RAG), §43.1 (Reading Assistant), §44 (Quiz), §46 (Summary) |
| API Surface (cross-reference) | §22 (Internal AI Contract), §5.2 (AC-AI-03 note re: Go↔Python HTTP) |
| Events Produced / Consumed | §50 (ai.message_exchanged → Forest/Knowledge Score Worker), §39.1 (embedding trigger — ADR Required) |
| Dependencies | §50–54 (Knowledge Forest, Books, Articles, Reading Rooms, Auth) |
| Security Considerations | §55–61 |
| Performance Considerations | §66 |
| Future Expansion | §77 |

### B. Traceability Matrix (Master Prompt Appendix A.9)

| Relationship | Reference | Section |
|---|---|---|
| Parent Document | `NIBLAN-PROMPT-MASTER-001` v1.1.0 | Governs this document's generation |
| Parent Document | `NIBLAN-SAD-001` v1.0.0 (Tier 2, Frozen) | §5.1, §5.2, §20, §32.2 |
| Parent Document | `NIBLAN-DBA-SPEC-001` v1.0.0 (Tier 3, Approved) | Throughout — primary schema source |
| Parent Document | `NIBLAN-BE-ARCH-001` v1.1.0 (Tier 4, Draft) | §22.3, §54, §70, §71 |
| Parent Document | `NIBLAN-FE-ARCH-001` v1.0.0 (Tier 5, Approved) | §13.3 |
| Sibling Document | `NIBLAN-AUTH-001` v0.1.0 (Draft) | §54 |
| Sibling Document | `NIBLAN-BOOKS-001` v0.1.0 (Draft) | §51, §26.3 |
| Child Document (forward ref) | `NIBLAN-API-SPEC-001` (not yet written) | §9 |
| Related ADRs | None ratified; 16 candidates raised | §75–76 |

### C. Diagram Index

1. Provider Abstraction technology replacement strategy (§14.2)
2. Overall AI System two-runtime architecture (§20)
3. AI Capability mindmap (§21)
4. AI Gateway request lifecycle (§24)
5. Context Assembly flow (§26.1)
6. Conversation multi-turn sequence (§28.3)
7. Conversation lifecycle state diagram (§36)
8. RAG flow (§38.1)
9. Embedding generation flow (§39.1)
10. Model Abstraction Layer routing (§32.2)
11. Provider Adapter class hierarchy (§33.2)
12. Cost control architecture (§63.1)
13. Caching strategy flow (§65.3)
14. Retry strategy flow (§62.2)
15. Observability architecture (§68.1)
16. Recommendation integration flow (§42)
17. Reading Assistant flow (§43.1)
18. Quiz generation flow (§44.1)
19. Summary cache-first flow (§46.1)
20. Knowledge Forest Knowledge Score sequence (§50)
21. AI Search hybrid query flow (§49)
22. Capability ownership pattern (§17.1)
23. Prompt injection defense flow (§57.1)

*End of NIBLAN AI System Architecture v0.1.0 (Draft). This document is governed by `NIBLAN-PROMPT-MASTER-001` and follows its versioning, review, and lifecycle rules throughout.*
