> **来源级产品历史/条件参考（H/L4，2026-10-31 文档整理）**：下文旧“Latest/Current/未合并 PR/下一步”等字样只属于该文的历史日期/决策提案；其真实产品决定有保留价值，但**不可覆盖** [现行 SRS](game-design/REQUIREMENTS.md)和 [CH0001–0010 获认可的特定设计审查](game-design/GCH-OPEN-01-DESIGN-REVIEW.html)。整体 [GDD](game-design/GDD.md)仍 DRAFT，产品与艺术/程序 GO 均需逐项 Owner 确认。此注释不改变原文历史事实，也不授予新任务。

# AI Adult Game — Full Software Engineering Program

> **SUPERSEDED FOR CURRENT EXECUTION ORDER (2026-10-17)**：本文件保留 L0–L10 软件工程生命周期、治理、独立 Review、发行门禁，但 2026-10-08 “游戏类型和引擎未定、下一步 C01”已被后来 Owner 定下的 Godot 章节 RPG、多模态导演演出与逐步落档要求覆盖。**当前完整执行层见 [G07 Master Plan](../program/G07-Experience-First-Master-Plan.md) 和 [G07 W0–W5 Plan](../execution/g07-experience-first/Plan.md)**；不要用本文件第 4/8 节旧优先级命令 Codex 重启游戏概念选择。G07 PR 本身为 Draft，合并状态与工程 HEAD 必须分别核实。


Status: **candidate program / under review**, 2026-10-08. Authoritative only after merged to `main`; individual product decisions remain TBD until owner-approved. The project is **greenfield**. This document is the roadmap from problem discovery through operations, **not a claim that any game is implemented**.

## 0. Product invariant

Build an **adult-oriented, engaging playable game** using AI-assisted coding and multimodal asset production as a leverage point. A coherent baseline game has its own gameplay, rules, adult-oriented content, characters, presentation and save data. **Runtime NPC intelligence is optional and measured**, not the core product or a prerequisite for gameplay; it is activated only with allowed inference, explicit consent/cost control, and host-validated actions.

The game **Host** alone owns state and outcomes. No assumption that `ai-character-runtime`, a 72-hour Harness, a vendor SDK, a paid API, a specific adult theme, engine, platform, price, or store is mandatory.

The goal is a real product with playable enjoyment and sustainable solo development, **not** an Agent infrastructure vendor.

## 1. Engineering method and authority

Applicable shared assets in `kingwangking/personal-assets`:
- `project-governance.baseline` **Stable** — Git / Docs / Agent.
- `project-understandability` **Stable** — orientation/navigation/current state/traceability.
- `project-skill-selection` **Stable** — select needed skills; do not blanket-install.
- `software-engineering.execution-model` **Candidate** — problem → requirements → architecture → detailed design → implementation → verification → operation.
- `ai-working.functional-campaign` **Candidate** — complete demonstrable behavior per engineering delivery package.
- `ai-working.wave-scheduling` **Conditional** — only when multiple eligible Campaigns can safely run together.
- `agent-reference-gate` **Conditional** — consequential structural baselines compared with predeclared mature references, **after independent solution reasoning**.
- `agent-systems.host-first-embedded-agents` **Candidate and conditional** — only when actually designing runtime Agent integration.

**Precedence:** owner intent and platform limits → accepted project docs and `main` source → scoped project module contract → applicable shared method. Shared knowledge must not become a second copy of project state.

Process invariant: `Analyze/Plan → Execute (verify/repair internally) → Convergence → Independent exact-head Review → authorized Merge → update current state and traceability`. No Agent may silently self-approve or self-merge. Ordinary failing tests are repair work; fundamental product, secret, spending, store/provider authorization or irreversible scope change is an owner STOP.

## 2. Lifecycle / stage-gated program

These are **logical lifecycle stages**, not a requirement for a giant waterfall, one PR per sub-step or artificially serial work. Each consequential stage has a defined exit artifact and owner acceptance. Exploratory validation/spikes may happen early without prematurely freezing production architecture.

| Stage | Actual problem / activity | Durable deliverable / pass evidence | Decision gate |
|---|---|---|---|
| L0 — Foundation & governance | real repo, method selection, product intent, boundaries and cold-start entry | program, governance / skill selection, project map and first Campaign | Project Setup |
| L1 — Product discovery | intended adult audience, motivations, genre/play loop hypotheses, mature comparable games, differentiated AI-enabled production, platform viability | evidence-linked competitor/references matrix, 2–4 **distinct** concepts, feasibility and cost hypotheses, decision record | **Problem / Opportunity** |
| L2 — Product requirements & experience | chosen concept's players, complete play journey, adult-content role, core mechanics, presentation, accessibility, save/error states, quality constraints | product brief / PRD, uniquely identified FR/NFR, acceptance conditions, requirement→test mapping; unresolved decisions explicitly TBD | **Requirements** |
| L3 — Proof of fun / experience prototype | minimal playable journey, character/content sample, low-cost multimodal pipeline trial, observe enjoyment and failure modes | playable baseline or disposable prototype, artifact inventory, recorded user observation and revised decisions | **Concept Validation** |
| L4 — Target architecture & technology | compare mature engines/toolchains appropriate to the chosen experience; host state/command/save model; UI/content pipeline; runtime AI only as extension seam | C4-level logical views as needed, stack/engine and sourcing ADRs, module ownership, architecture risk & test strategy | **Architecture / Reference** |
| L5 — Engineering foundation | buildable game shell, repository/native project, content import, deterministic game state and saves, repeatable build & test/packaging | exact executable build+smoke+reopen proof, development/run instructions | **Engineering Base** |
| L6 — Core game Function Complete | player controls/loop, characters and progression, authored events, animation/audio/UI, content gates, persistent consequences | one or more **Functional Campaigns** each delivering a playable vertical slice, integrated end-to-end | **Function Complete** |
| L7 — Asset production & content completion | consistent character identity, AI-assisted text/images/audio/video + authoring/QA pipeline, licensed and provenance-traced deliverables | representative art bible, content build matrix, rights checks, content-complete play path | **Content Complete** |
| L8 — Optional NPC AI experiment | identical baseline scenario vs one bounded NPC Agent upgrade; identity/context/typed tools/permissions, model availability & spend | measurable player-value/cost/latency result, on/off parity, invalid-tool rejection, policy/terms evidence; may be rejected entirely | **AI Go/No-go** |
| L9 — Integration / product validation | full player flow, UI/UX, content cohesion, gameplay balance, save/recovery, security/privacy, performance, compatibility | tested acceptance matrix, field/playtest results, reproducible packaged build, defects addressed | **Release Candidate** |
| L10 — Release / operation / iteration | distribution, age/content classification, lawful asset rights, stores/payment, licensing, privacy, deployment/updates/support | applicable channel approval, release package/manifest, rollback plan, monitoring/feedback and post-release backlog | **Release / Maintain** |

**Notional dependency graph:** L1→L2→L3→L4→L5→L6→L9→L10. L7 may start in L1 as low-cost *experimental* asset exploration but production commits depend on art/style decisions. L8 can be prototyped after a genuine host action loop exists and may be skipped; it must not delay baseline Function Complete. Security, rights, age boundaries and candidate distribution constraints are investigated from L1 and verified again before launch—not deferred to L10.

## 3. Program vs Wave vs Functional Campaign

- **Program** (this document): full product scope, requirement/feature map, accepted decision gates.
- **Wave** (optional coordination): group of concurrently eligible Campaigns; overlaps allowed when exact **integrated** prerequisites and owned seams are satisfied.
- **Functional Campaign**: *one end-to-end demonstrable outcome* with `Spec.md / Plan.md / Implement.md / Documentation.md` under `docs/execution/<campaign>/`; normally one branch / one integrated PR, not a PR for each design/contract/mock/frontend subtask.
- **Workstream**: internal independent assignments for Codex/Agents or research, no separate mandatory merge gate; freeze shared contracts and grant one integrator ownership.

The discovery stage is an intentionally **bounded research Campaign** because mechanics are unknown. Implementation Campaigns become larger only after concept, reuse solution, validation and constraints are sufficiently clear. No arbitrary minimum PR count or daily check-in.

## 4. Initial candidate Campaign map

| Campaign | Scope / deliverable | Current state / dependency |
|---|---|---|
| **C00 Engineering Program & Discovery Start** | validate repository and skill baseline, program and routing, product discovery Spec/Plan/runbook; no gameplay implementation | **ACTIVE in this planning PR; not accepted** |
| **C01 Product Discovery & Concept Selection** | evidence-backed market/reference research, target player, multiple game-loop candidates, low-cost visual/asset options, business/distribution constraints; recommend ONE concept for owner selection | READY after C00 integration; **no preselected winner** |
| **C02 Product Requirements & Prototype Acceptance** | full small-scene user journey, adult-content integration, FR/NFR/AC/traceability, prototype success/fail criteria | HOLD until owner accepts C01 concept |
| **C03 Prototype & AI Asset Pipeline Feasibility** | one complete playable non-AI scene, sample assets & production process, user evaluation, revise before production | HOLD until C02 |
| **C04 Technology & Architecture** | mature game engines, UX/game host/save/capability semantics, selected platform & build/release, reference gate | HOLD until concept/prototype facts |
| **C05 Engineering Foundation** | engine-native repository build & test pipeline, save/recovery, resource imports | HOLD until C04 |
| **C06+ Functional Gameplay/Content** | capability-complete vertical Campaigns, scope fixed when actual gameplay requirements exist | unplanned pending C05 |
| **C-AI Optional NPC Intelligence** | host-action contracts, one NPC, provider/consent/cost fallback and value measurement | independent GO/NO-GO after playable host |
| **C-RC Release/Field Validation** | cross-feature packaged tests, player observation, adult content policy/channel eligibility, release readiness | HOLD until Function & Content Complete |

C01 may create an `execution` document bundle and source-linked research files; preliminary choices remain candidates. C01 is not a license to consume API money, install unapproved technology or generate explicit assets.

## 5. Acceptance and quality model

**Requirements traceability:** `product goal → unique requirement ID → acceptance criterion → design owner → implemented source/resource → verification evidence`. An unknown gets `TBD`; no invented numeric limits.

Minimum quality concerns, scaled by stage:
- **Gameplay/Product**: meaningful decisions, understandable feedback, repeated play value, adult experience integrated instead of arbitrary decoration.
- **State**: correct persistent world/character/relationship decisions, save/reopen consistency, no Agent authority leak.
- **Presentation/Assets**: same character identifiable across media, visual/audio rights and provenance, editability, usable asset pipeline.
- **Runtime AI (if activated)**: explicit consent & key handling, valid NPC persona and limited perception, typed allowed actions, denial/timeout fallback, visible spend budgets and no unauthorized edits.
- **Desktop/package**: install/run, startup error, input & display targets, restart/recovery, update path, appropriate performance and privacy.
- **Commercial/Legal**: adults-only framing, consent/age/synthetic likeness/IP risks, distribution/provider/payment policies, current jurisdiction checks and actual channel approval before release.

Evidence level progresses `research → prototype observation → tested implementation → packaged end-to-end → player/market validation`. A mock, plan or internal code test never substitutes for playable enjoyment evidence.

## 6. Important STOP boundaries

Escalate only for: fundamental change to owner product intent (including adult-oriented nature), concept selection with meaningful product trade-offs, unapproved new engine/stack/core dependency, external paid service spending, live API keys/network/provider adult-content permissions, commercial rights exposure, release/store/payment commitment, destructive files/migrations, or repeated inability to verify. Ordinary implementation/test errors remain repairable inside a Campaign.

## 7. Required review and reference comparison

Before freezing **product requirements, game architecture, or release/design standards**, predeclare 1–3 relevant mature reference classes (e.g. generally accepted software lifecycle/verification; actual same-genre game and its core loop; game-engine-native host/save/project patterns) and compare **after** forming the independent candidate. Classify differences as Matched, Intentional Deviation, Unexplained Deviation or Missing Fundamental. Creative plot/visual brainstorming is not forced through a structural reference gate.

Independent review at each consequential Campaign's final HEAD, not necessarily for each small stage note. No self-reported PASS without actual observed evidence and source SHA.

## 8. Immediate next phase

First complete C00 as a documentation/governance slice and merge only after review/owner authorization. Then run **C01 product discovery** using `docs/execution/c01-product-discovery/` evidence. C01 ends with choice-supporting alternatives, not a codebase or preselected technology.

The concrete proposed research and verification protocol is in the C01 execution pack. Current work state always belongs in `docs/status/current-state.md`.
