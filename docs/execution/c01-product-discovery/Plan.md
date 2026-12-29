# C01 — Product Discovery Plan

Status: candidate; execute only when integrated program/current state authorizes it. Research independently **before** mature reference comparisons to avoid reference capture.

## Explicit adult-game lens (owner correction 2026-10-08)

Prioritize **existing adult games** where simple puzzles, short management tasks, small exploration or mini-activities support rich character/content progression. [Source-backed adult-game mechanics research](../../product/research/2026-10-08-adult-games-lightweight-mechanics.md) is the active comparator. The Douyin clips were merely the owner's *example of simple yet rich gameplay*, not permission to change the genre, platform, target audience or main product. Do not plan mini-program distribution or invent a universal framework. Practical module reuse remains a later implementation criterion once an adult-game playable slice exists.

## M1e — Mature NPC feature analysis → independently developed implementation (OWNER-CORRECTED)

**Current decision 2026-10-09:** [Source-backed functional reference research](../../product/research/2026-10-09-mature-npc-roleplay-reuse-survey.md) is for **feature behavior and content standards, not mandatory use or installation**. The owner explicitly chooses **AI-assisted independent implementation** instead of adopting SillyTavern/RisuAI as a shipping game dependency. The scope is an original long-form world, individual NPC card and player persona, role-aware dynamic world info, isolated player-NPC history, and a replaceable model connection. **No** NPC-NPC actions, romantic progression buttons, world changes or adult content generation now.

Implement small working capabilities **one increment at a time** with tests; I04 implements the first independently written keyword-triggered Lorebook and per-NPC knowledge scope (built with Python standard library, no copied reference source). Keep agent models interchangeable: current model API/policy is not a blocker for neutral world/role engineering, although genuine NPC quality needs later real model evaluation. GPL/AGPL is not a bar to studying functionality, but direct code/assets copying still requires license review.

**Historical alternate (not prerequisite):** installing SillyTavern for comparison and RisuAI A/B can be useful if a specific feature cannot be understood from behavior/docs. It is not a mandatory execution gate before own implementation.

## M1e-history — prior mature-roleplay comparison (historical recommendation)

Owner direction: investigate **mature roleplay NPC software before writing more custom runtime**. [Evidence and options](../../product/research/2026-10-09-mature-npc-roleplay-reuse-survey.md) compare SillyTavern, RisuAI, Agnai, Convai, Inworld, Character Card standards and license/policy barriers. Candidate first experiment: **unmodified SillyTavern release as a test workbench**; shared World Info, player Persona, separate adult NPC Character Cards, **solo one-on-one** player chat, model API that actually returns dialogue. **RisuAI** is the alternate A/B benchmark.

No NPC-to-NPC conversations, world writeback, gift/favor button gates, large handmade memory/RAG/router framework, unauthorized direct GPL/AGPL copy or presumption of adult Provider permission. Commercial packaging and true role quality are still unverified. This is a research-driven proposed experiment, NOT an installed or approved final engine.

## M0 — Baseline and hypotheses

Read `docs/product/vision.md`, `delivery-master-plan.md`, `open-decisions.md`, `docs/status/current-state.md` and this packet. Explicitly reconstruct no selected genre/engine/distribution.

Independently propose 2–4 distinct hypotheses with a specific playable loop, adult content role and repeat motivation. Mark assumptions.

## M1d — Character identity + interactive攻略 dimensions + local growth (DISCUSSION STAGE)

Owner direction: in the absence of separate hand-written storylines for most adult NPCs, **characters must still know who they are and behave plausibly**, and攻略 needs its own replayable gameplay around social understanding, personal motives and development. Discussion reference: [NPC identity / romance gameplay / growth](../../product/research/2026-10-09-character-identity-romance-gameplay-discussion.md).

1. Model one specific NPC's `identity / world knowledge / values / goals / limits / perceived player facts / personal relationship history / situation` as a coherent reaction lens. Person prompt alone is insufficient.
2. Compare `gift-and-heart-meter`, `free chat`, and `observation + actual interaction + bounded social decisions + optional AI expression`; do **not** prematurely choose universal formulas or require every NPC to be online.
3. Distinguish **player world growth read only**, **NPC core-world growth read only**, **NPC local relational/personal growth writable**, and **relationship progress**. Explain what changes and which source owns each fact.
4. Test same action across two opposite adult identities; one NPC at different times; unwanted advances, refusal, contradictions, invented world facts, loss of memory and repeated mechanical exploitation.
5. Keep gameplay fun/understandable: local observable progress/feedback, meaningful approach differences, possibility of respectful refusal and negative outcomes without rote grinding.
6. Require equal core-world snapshot after romance vs no-romance using same main-world action trace. Prototype with **two adult NPCs before broad coverage** to establish minimum character quality, scale economics and AI-on/off value.
7. Record ambiguous product choices explicitly (what constitutes gameplay, private vs visible stats, amount of AI necessity, meaning of character growth). **Don't promote debate to final Spec/implementation without owner decision.**

## M1c — Broad romanceable NPCs, independent core-game progress (CURRENT OWNER MODEL)

Latest owner input 2026-10-09: `凡人修仙传` adult fanfiction `第二魔仙` is a useful **player fantasy reference**, not a commercial adaptation license. Much of the **eligible adult NPC cast** should be romanceable; this should not force the main storyline/level/economy to branch or alter. [C01 broad romance, low coupling note](../../product/research/2026-10-09-broad-romance-low-coupling.md).

1. Model **gameplay core** (world/cultivation/progression/main quest) and **romance side experience** (per-adult-character relationship state, differentiated local dialogue/adult content access) as separate **product behavior/effect scopes**, not prematurely as independent services, databases, plugins or AI processes.
2. Validate `V0 romance-state change ≠ core-world mutation` with same initial world snapshot/identical game actions. Allow romance-only progress/acknowledgment; do not enforce global jealousy/unique partner/cross-character cascade.
3. Propose scalable character coverage tiers with realistic **content quality honesty**: broad simple access vs featured adult characters with bespoke authored moments. Measure real creation/edit/art/test effort per added NPC.
4. Compare mature adult-game references for many interactable characters, such as `Harem Collector`, but **do not infer low authoring cost** from its large cast or reproduce its protected IP/non-consensual premise.
5. Protect characters' adult status, agency, refusals, world availability and coherent identity. Plan optional Agent enhancements only after satisfying offline deterministic baseline.
6. Main game first-slice must still have meaningful independent progression and longer-term stakes. Romance cannot become a mandatory unlock/farm requirement. C01 requires a small, traceable concept + future tests; no engine selection without decision.

## M1b — Long-form webnovel world/narrative systems (CURRENT PRIMARY PRIORITY)

Owner directive, 2026-10-09: adult-short-drama-first content strategy is superseded. Use [long-form webnovel-to-adult-game research](../../product/research/2026-10-09-long-form-webnovel-game-reference.md) as main structural entrypoint. Mature adult games remain the gameplay/production reference; adult short dramas now only support *individual event* rhythm and occasional adult-scene structure, not overall content design. AI companion becomes one optional *NPC feature* behind Host actions rather than game premise.

1. **Independent model first:** define what makes a webnovel long-running without writing millions of words: a bounded world, progression loop, stage/faction pressures, recurring adult characters with memory and motives, authored arc beats + reactive variation. Define 2–4 distinct candidate containers spanning different reader fantasies, including female-oriented relationship/agency if appropriate; no genre preselection.
2. **Mature analogs second:** Chinese webnovel genre/overseas data (with reader→game-market limitation) and official games `觅长生`, `鬼谷八荒`, `太吾绘卷` for world, relationships and growth (not clone-size targets). Compare true long-form novel representative titles/chapter/arc structures before proposing setting.
3. **Playable product conversion:** map `adult player objective → simple action/mechanic → Host state & progression → NPC motive/response → author-owned story event → meaningful relationship/adult outcome`. The player must **act**, not just read/generate text.
4. **AI-on/off test:** specify one optional NPC role with strict identity/context/knowledge/actions/cost; model off still provides authored/rule-based behavior.
5. **Budget/scoping:** tiny 5–10-minute slice plus credible longer arc expansion, characters/visual/audio/media edit effort and IP/license limits marked actual/TBD.
6. **Gate:** independent C01 review and later owner choice; no engine or generic runtime commitment, no automatic source use of copyrighted webnovel IP.

## M1a-2 — Adult-content integration / subject selection (HISTORICAL SUPPORTING RESEARCH)

The original M1a `强人设 / 强冲突 / 强反转` applies to ordinary short drama too and **does not finish adult-game research**. Study [adult short-drama adult-content/selection evidence](../../product/research/2026-10-09-adult-short-drama-adult-content-selection.md) separately:
- **Classification:** domestic mainstream mature romance; ReelShort `Steamy / Erotica` adult-themed series; actual adult-only erotic short films; do not blur their release or explicitness levels.
- **Sampling:** actual official descriptions, adult-content position and narrative function across `Submitting to My Ex's Dad`, `Swallow Me Whole`, `Salt Kiss` etc; independent viewer demand hints; XConfessions viewer-fantasy-selected shorts.
- **Design hypothesis:** compare adult relationship premise vs adult fantasy first, and 5 placements of intimacy (trigger, goal, turning point, complication, self-contained adult story).
- **Acceptance:** shortlist 2–3 adult-specific topics with a real *gameable* loop, multi-event variation and low scene/character production burden; cite source dates, unknown actual screen content and licensing.
- **NOT YET DONE:** actual episode-by-episode view/cut timing and representative audience or paid-conversion validation.

## M1a — Mature adult short-drama story machinery

Primary **narrative** references: actual Chinese adult/mature relationship short dramas and cross-cultural steamy relationship serials. Analyze strong roles, emotional hooks, conflicts, reversals, rewards, and content reuse, and include examples of derivative/repetitive formula failure. Source-backed entry: [2026-10-09 adult short-drama narrative reference](../../product/research/2026-10-09-adult-short-drama-narrative-reference.md).

Keep *gameplay* references in M1 below. For a concrete game proposal, connect one short-drama-style emotional reversal with one genuine 5–10-minute **player-driven** loop and a manageable character/background/animation inventory. Neither purely narrated scenes nor an Agent chatbot is enough. Don't equate domestic mainstream short drama licensing/rating with permission to publish explicit adult content.

## M1 — Mature comparable source investigation (reference targets declared now)

- Games in the **same concrete gameplay genres** suggested at M0, with accessible primary product pages, gameplay walkthroughs/videos, mechanics descriptions and recent dated player reactions when possible.
- Engines/toolchains with existing mature 2D/3D/visual-novel state/save, branching dialogue and game UI (candidate categories only, not technology commitment).
- Current primary storefront/publishing and AI-provider adult-content policies for likely channels.
- Mature multimodal asset generation and edit workflows with rights/terms and feasibility evidence.

Research *after* M0. For each source capture publication/update date, investigated feature, positives/negatives, exact claim supported, and whether evidence is unverified/ambiguous.

## M2 — Player & solo-production models

For each hypothesis:
- player actions → game state change → visible/audio/adult content outcome → new choice / repeat incentive;
- content production checklist and estimated edit burden;
- if AI runtime on: exact extra player action, input context, tools, fallback, expected calls, inference provider/terms and cost estimate **or TBD**;
- risk: art/character continuity, interface usability, development time, commercial/age/rights constraints.

## M3 — Compare candidate concepts and propose prototype

Use same criteria for all candidates. Describe which are prototype-testable, which assumptions remain serious and which adult-oriented player value is being sold. Prefer low-cost expressive content over uncontrolled high-fidelity production.

Recommend one candidate with explicit alternatives/trade-offs; do not assert owner acceptance. Define C02 handoff requirements.

## M4 — Verify / Review / handoff

Run source-date and policy freshness review, self-consistency and plausible feasibility check, independently verify result claims, update Documentation, produce comparative brief and prototype scope. Gate status remains `OWNER DECISION PENDING` until owner selects.

## Output ownership

- `docs/product/research/` (dated sources / market & asset evidence)
- `docs/product/concept-options.md` (candidates with comparison)
- `docs/product/requirements-seed.md` (provisional IDs)
- `docs/execution/c01-product-discovery/Documentation.md` (progress, evidence, blockers)
- `docs/status/current-state.md` (actual state)

No separate research app or new Agent orchestration service.
