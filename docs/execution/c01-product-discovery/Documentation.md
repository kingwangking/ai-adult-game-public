# C01 — Research Campaign Execution Log

**Current: ACTIVE / FIRST-PASS RESEARCH COMPLETE, C01 GATE NOT PASSED** (2026-10-08, branch `research/c01-adult-game-concepts-20261008`). Research was actually performed after C00 governance merged; **no game genre selected, no playable test, no paid assets or Provider calls**.

## Verified prerequisites

- `kingwangking/ai-adult-game` game C00 PR #1 merged via `1f15d9547ac662249c31ec81d09ab18e6779fecf`.
- `kingwangking/personal-assets` project registration PR #9 merged via `3c2d0d20a4791c3c65557ee344ef2cf56bbda3c8`.
- Authorized local Git `main` and `origin/main` were each compared after `git fetch` and `merge --ff-only`: both repositories clean and identical to the respective merge SHA.
- C01 executed on new branch (not directly on `main`). The accepted Product vision remains adult-oriented game first, with AI-assisted production and optional runtime Agent.

## Actual campaign progress

| Stage | Real current result | Evidence and remaining limits |
|---|---|---|
| M0 — independent hypotheses | **DONE (draft hypotheses)** | [2026-10-08 independent concept hypotheses](../../product/research/2026-10-08-independent-concept-hypotheses.md), created **before web reference investigation**. Four forms A social sandbox, B venue management, C realtime exploration/companion, D interactive mystery. No candidate accepted. |
| M1 — comparable games and policy research | **FIRST PASS DONE, deeper market/player evidence PENDING** | [source register](../../product/research/2026-10-08-source-register.md): official product pages for adult relationship/social, venue management, puzzle dating, adult VN; non-explicit branching mystery analogy; first-party Steamworks and itch guidelines; engine/tool references. Most market feedback is developer/storefront self-description or aggregated store scores, **not independent market evidence or hands-on test**. Adult action analogy remains a genuine reference gap. |
| M2 — experience and production modelling | **FIRST PASS DONE, measurements PENDING** | [concept-options](../../product/concept-options.md) has 4 real player loops and 5–10-minute testable slices, preliminary scope comparison. [AI asset pipeline feasibility](../../product/research/2026-10-08-ai-asset-production-feasibility.md) defines consistency/rights/cleanup measurement, **not actual generation**. |
| M3 — compare and seed requirements | **DRAFT / OWNER DECISION PENDING** | Preliminary comparison B vs A research priority only; C high-risk, D narrative-heavy. [requirements seed](../../product/requirements-seed.md) has provisional FR/NFR/acceptance but **no accepted PRD**. |
| M4 — verification, independent Review, decision | **PENDING** | This branch still needs link/source freshness and exact-head Review; C01 exit requires independent gameplay/research evidence as defined below and an owner decision. |

## Key evidence-backed policy result

- [Steamworks Content Survey](https://partner.steamgames.com/doc/gettingstarted/contentsurvey) distinguishes pre-generated and live-generated AI content and states Valve **does not currently want to ship Live-Generated AI Adult Only Sexual Content**. This is a *store release constraint*, **not** evidence that all AI NPC dialogue in an adult game is forbidden or that every channel shares Steam's policy. Any specific version must be assessed on its actual content and chosen store/provider.
- [itch.io platform notice](https://itch.io/updates/update-on-nsfw-content) explains 2025 adult NSFW catalog deindexing/payment-processor conflict; official [FAQ](https://itch.io/docs/creators/faq#is-adult-content-allowed) and [quality guidelines](https://itch.io/docs/creators/quality-guidelines) should be rechecked before a distribution decision.

## Reference Gate (first-pass SELF comparison, not final independent)

Declared reference targets: genre-homologous mature adult game loops, adjacent choice-driven games only as analogy, official publishing/AI policy, engine-native functionality only after concept.
- Matched: adult game can have a repeatable ordinary mechanic + relationship/content progression; compact setting can still host meaningful reactive characters; engine and multimodal production mature options exist.
- Intentional deviation: one/two NPC prototype rather than large cast; stylized asset reuse rather than 3D/full video; baseline AI-off; runtime optional.
- **Unexplained/uncertain:** direct adult action+companion game comparable missing for C, actual cost/time/consistency unknown, player criticism and willingness to pay not evidenced, selected distribution/provider unverified.
- **Gate: HOLD FOR RESEARCH**, no false PASS for whole C01.

## Next bounded research work

1. Deepen title-by-title user feedback and recent reviews/community discussions using dated URLs; identify recurring pain points and what players actually value (not unsupported positive-review counts).
2. Obtain 1–2 credible homologous adult-action title references for C or explicitly retire C from current round with justified scope.
3. Produce a rough **resource/time/cost hypothesis** for small A/B/D slice plus the simplest asset editing/limited animation route, keeping numbers as TBD until measured.
4. Re-evaluate real candidate distribution, target adult audience/region, provider content and asset rights; no paid integration without permission.
5. Converge and request independent exact-HEAD C01 Review; recommend concept with uncertainty and seek owner choice before C02.

## No claims of completion

C01 not accepted, owner concept not chosen, release eligibility not granted, game engine not installed, game loop not coded or played, media not generated/paid, models not invoked. **C01 remains an active research Campaign on an unmerged branch.**


## Owner clarification and research correction (2026-10-08)

Owner corrected the assistant's **unapproved switch to a Douyin/mini-program product strategy**: only the *gameplay* should be light and varied, while C01 should **directly research adult games**. This was not a change to a different publisher, platform, audience or product family.

**Action taken:** branch commits for the mistaken platform/portfolio pivot were reversed in a normal Git commit (no force-push or rewritten history), restoring the adult-game-focused first-pass C01 baseline. The two misleading docs `docs/product/lightweight-game-portfolio-strategy.md` and `docs/product/research/2026-10-08-douyin-mini-game-mechanics-and-platform.md` were deleted from the **active branch tree** as no longer applicable (their historical commits remain in Git). Existing sources, adult genre hypotheses and C01 research results were kept.

**Replacement evidence:** [2026-10-08 Adult Games: Lightweight Yet Rich Gameplay](../../product/research/2026-10-08-adult-games-lightweight-mechanics.md) studies **HuniePop, Mirror, Dusk Pub - Adult Only, Crush Crush, Summer Memories, Succumate, Princess & Conquest** using actual Steam game pages, plus dated individual player opinions where available. It distinguishes simple inputs, substantive loops, adult character progression, production load and reusable game-level elements; no Steam score interpreted as audited sales or a first-hand playtest.

**Correct current task:** compare *small and varied mechanics in adult games*, then propose a compact adult-game prototype that validates actual fun, visual rewards and modest reuse. Do not launch a generic framework or choose mini-program release. **C01 remains research-only / not accepted**, no gameplay, engine, Provider, paid asset work, or market-quality PASS claimed.


## C01 content reference clarification — adult short dramas (2026-10-09)

Owner identified **adult short dramas as the primary reference for emotional narrative and relationship design**. Earlier adult-game reference work remains valid for gameplay and production. A new [dated source-backed research note](../../product/research/2026-10-09-adult-short-drama-narrative-reference.md) covers Chinese short-drama character/conflict/reversal techniques, current ReelShort steamy/relationship tropes, and the risks of formulaic hooks; then maps *player-caused* reversals to short genuine game loops. The source classes differ: association and publisher material are not a direct proof of adult-game market demand.

Scope: **research / design evidence only**, not a selected story, genre, content license, publisher, AI Provider or completed C01. No code, assets, inference or explicit scenes generated.


## C01 correction — adult short-drama *adult content* and selection, not only generic conflict (2026-10-09)

The owner identified an actual research gap: previous "short-drama emotional mechanism" findings were **equally true of ordinary, non-adult dramas**. Additional [source-backed research](../../product/research/2026-10-09-adult-short-drama-adult-content-selection.md) now separates (a) non-explicit or `steamy` adult-themed dramatic serials from (b) adult-only erotic shorts; maps actual official ReelShort premises, adult-content plot function, standalone audience-submitted adult-fantasy concept sourcing at XConfessions, and selective dated Reddit signals. It proposes adult content integration roles: premise/goal/turn/consequence/standalone fantasy; evaluates subjects by sustained adult-event potential, player action effects, and limited media production.

**Correct evidence strength:** first-party synopses/classification + small community discussions; **no complete episode viewing, actual depiction-level measurement, commercial conversion proof, or finished game**. Some website metadata is dynamic. The new note is evidence-informed C01 research, not acceptance of any subject, sexual-content style, game mechanics, provider or distribution. No runtime work, code, generation or purchase occurred.


## Owner content-direction adjustment — long-form webnovels (2026-10-09)

The owner explicitly reconsidered **adult-short-drama-first** (large pre-generated adult-scene burden, limited NPC intelligence) and **AI-companion-first** (model dependency) and directed C01 to prioritize **long-form webnovel worlds and arcs** instead. This is **not** withdrawal of the adult-game goal or a specific choice of cultivation, male/female audience, engine or continuous NPC autonomy. The already-produced adult short-drama references are retained as **historical supporting evidence for individual events**, not erased or mislabeled as the current research priority.

New first-pass research: [2026-10-09 Long-Form Webnovel → Adult Game](../../product/research/2026-10-09-long-form-webnovel-game-reference.md) cites industry webnovel/overseas reading data and official `觅长生/鬼谷八荒/太吾绘卷` pages for structurally playable growth/social relations. These **do not verify** specific novel chapter arcs or adult-game demand; further work must analyze actual works and prototype-feasible progression/character structures, with one AI-off and optional AI-on NPC interaction. No implementation, assets, purchased IP, model calls, playable test or independent review claimed.

**C01 Gate: STILL HOLD / research in progress; owner choice pending.**


## C01 owner idea: broad romanceable adult NPCs, initial zero core impact (2026-10-09)

Owner invoked `凡人修仙传` adult fanfiction `第二魔仙` as an example of the **appeal of reaching adult characters that readers previously imagined as romanceable** while keeping the appealing underlying progression world. **Most eligible adult NPCs can be pursued**. Unlike earlier working assumptions, **romance progress should have little/no core game impact, potentially completely ZERO impact for V0**. World/story/level/resource/faction/quest state must not be rewritten by per-character adult relationship outcomes; personal NPC romance state and content acknowledgment are allowed and should persist. This is a product simplification, not a demand for a large social agent framework.

New [C01 design/reference note](../../product/research/2026-10-09-broad-romance-low-coupling.md) clarifies: separate behavior scopes, no forced cross-NPC jealousy/branching, tiers for honest breadth vs bespoke depth, deterministic state-invariance tests, authorship/content effort and IP permission constraints; `Harem Collector` is an analogous adult RPG *type* with large content scope, not proof of cheap production.

**No finished mechanics, implementation/AI/provider/assets or IP authorization.** Research and owner concept/tech decisions still pending.


## New dedicated discussion — credible NPC identity and攻略 as gameplay (2026-10-09)

Owner stressed a **previously underdesigned gameplay requirement**: romanceable adult characters without bespoke story branches still must plausibly understand their identity, respond normally and exhibit individually meaningful攻略/growth choices. We created [a candidate design research/discussion memo](../../product/research/2026-10-09-character-identity-romance-gameplay-discussion.md) with 3 approach comparisons, identity/knowledge/values/motives and personal-memory model, growth split (player/world NPC/local NPC/relationship) and explicit **core world read-only into romance, romance no core writeback** invariant; two contrasting adult NPC examples and AI-on/off adversarial identity tests.

Reference comparisons: Crusader Kings III's personality-behavior tension (community Wiki), Suck Up!'s AI social conversational *game challenge* (primary Steam page and mixed player reviews), UIST 2023 Generative Agents memory/plan/reflection (academic), and this project's host-first candidate method. **These are research references, not a proven implementation stack**. No gameplay mechanics, numerical formulas, AI model, framework, media or tests were created. **C01 still active, owner choices open**.


## Mature NPC roleplay reuse investigation — 2026-10-09

User requested **mature, source-backed NPC character solutions instead of repeating homemade Agent infrastructure**. [Study](../../product/research/2026-10-09-mature-npc-roleplay-reuse-survey.md) compares SillyTavern, RisuAI, Agnai, Convai, Inworld Runtime, early OpenNPC and portable Character Card V2 / World Info source specifications. **SillyTavern** is the leading *external test workbench* candidate because it already supports solo player↔NPC chats, world lore, player Persona, individual role cards, model API adapters, and chat memory/summary extensions. RisuAI is the independent comparison candidate. Inworld AUP strongly conflicts with adult-targeted content; GPL/AGPL prevent assuming code is freely copied into a proprietary game.

This is **research only**: no local candidate installed, no real model in-role interaction passed, no code copied from candidates, no commercial license reviewed, and no owner approval of final engine. I03's existing custom Python Agent branch should not expand its prompt/memory infrastructure ahead of the mature-workbench trial. Keep no NPC-NPC and no world writes.


## Owner correction — feature reference and own implementation (2026-10-09)

Earlier suggestion that SillyTavern must be installed before independent coding was **not accepted**. Owner's current direction is **learn mature software behavior/structures, then independently implement the necessary NPC/world functionality with AI coding assistance**. Current neutral product stage does **not generate adult media**, so adult-specific Provider limitations are deferred from engineering critical path; live model access still needed for eventual genuine NPC ability tests, not for deterministic context routing/scope tests.

New [reference study correction](../../product/research/2026-10-09-mature-npc-roleplay-reuse-survey.md) and stacked I04 branch `iteration/i04-knowledge-scope-20261009` capture the first small original implementation inspired by World Info features: keyword activation, world-vs-NPC access boundaries, context selection budgets. No reference-source code reused. No NPC-NPC, world writeback, gift/favor logic or mature content production. Neither C01 nor I04 is merged or final concept approval.
