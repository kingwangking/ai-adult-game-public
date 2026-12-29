> **来源级产品历史/条件参考（H/L4，2026-10-31 文档整理）**：下文旧“Latest/Current/未合并 PR/下一步”等字样只属于该文的历史日期/决策提案；其真实产品决定有保留价值，但**不可覆盖** [现行 SRS](game-design/REQUIREMENTS.md)和 [CH0001–0010 获认可的特定设计审查](game-design/GCH-OPEN-01-DESIGN-REVIEW.html)。整体 [GDD](game-design/GDD.md)仍 DRAFT，产品与艺术/程序 GO 均需逐项 Owner 确认。此注释不改变原文历史事实，也不授予新任务。

# C01 — Four Candidate Playable Concepts (First-Pass Comparison)

> **历史研究备选，已被 2026-10-12–14 Owner 产品方向更新覆盖（仅游戏类型维度）。** 本文的 A–D 方案和“暂未选游戏”是 10/08–09 当时的研究快照；现在已经确定**玩家扮演故事主角、分阶段章节演出、暂停主线探索战斗练级、与 AI NPC 交互**的传统 RPG。请从 [统一游戏方向](game-direction.md) 和 [决策台账](decision-ledger.md) 开始。正式 IP/题材、摄像机与美术仍可讨论，但不重新开始 A–D 游戏类型投票。

> **Gameplay-filter update (2026-10-08):** adult games remain the subject. Favor simple-to-control, varied gameplay and practical repeated production; see the [adult-game lightweight-mechanics comparison](research/2026-10-08-adult-games-lightweight-mechanics.md). The A–D ideas below remain **candidates**, not a mandated large-world genre or mini-program product. No engine/genre selected.

> **Current content-source order, 2026-10-09:** [long-form Chinese webnovels](research/2026-10-09-long-form-webnovel-game-reference.md) are the first priority for enduring world/growth/character structure. The earlier A–D candidates are now *gameplay+setting hypotheses* to evaluate against progression and AI-NPC possibilities; adult shorts become scene-level supporting reference only. **No** specific cultivation/urban/romance genre or game engine chosen.

> **Newest player-experience hypothesis (2026-10-09):** in the evolving long-form world, **most eligible adult NPCs can be pursued independently**, while V0 romance outcomes **do not change core gameplay/main-plot state**. This is **broad romance, low coupling**, not a general character simulation or a mandate to produce huge bespoke adult CG libraries. See [C01 model and core-state comparison test](research/2026-10-09-broad-romance-low-coupling.md). Existing A–D settings/loops remain candidate scaffolds, not selected main-game mechanics.

Status: **RESEARCH IN PROGRESS / NO OWNER SELECTION**, 2026-10-08. Read [independently formed M0 hypotheses](research/2026-10-08-independent-concept-hypotheses.md) before [sourced reference evidence](research/2026-10-08-source-register.md). The below are candidate design models informed by M1 references; a first-pass comparison, **not** proof-of-fun or an accepted PRD.

## Product constraints shared by all concepts

An actual **adult-oriented, consenting-adult game** whose content and social gameplay reinforce one another. Playable and with real world consequences without inference or a key. AI Coding and multimodal asset generation are production techniques; optional runtime NPC Agent may be enabled later with identity/context/actions under game rules and budget. No engine, art, provider, paid services, price or storefront selected.

**Not building:** an AI chatbot masquerading as a game, 100 autonomously simulated NPCs, a free-form adult scene generator, a mandatory external API service, a high-fidelity 3D film-production pipeline, or a complex platform before observing player fun.

## A. Small-Town Relationship Sandbox

**Player fantasy:** get to know a small community of adult characters whose schedules, goals and opinions change with your daily choices.

**Core loop:** choose location/time → explore/interact, earn or trade limited resources → help or negotiate with a recurring character → their trust/availability and an authored scene change → new opportunity on the next time slot.

**5–10-minute slice (candidate):** 1 hub plus 2 enterable places; 2 named adult NPCs; 1 time-of-day change; 1 meaningful resource/relationship tradeoff; 1 conditional authored character outcome; save/reopen. Runtime AI off, all interactions authored. Replaying a choice changes character reaction or access.

**Sample asset basket, hypothetical:** 2–3 fixed locations/maps, 2 character designs with 2–3 expressions each, UI icons, 1 short music loop + 2–4 sound cues, 1 story event illustration; **not a market cost estimate**.

**Runtime AI delta:** character remembers allowed visible events, replies with identity-specific situational wording and may propose one permitted social action. AI cannot rewrite schedule, romance flags, inventory, location, or content-state predicates.

**Analogies:** Love & Sex: Second Base / House Party (different scope). **Top risks:** schedule × character × story combinatorial author burden; empty-world impression if too few activities; adult loops may turn into click-to-increase-affection grinding.

## B. One-Venue Management + Relationship Stories

**Player fantasy:** build and operate a small venue with recurring adult regulars/employees, making daily tradeoffs that influence ongoing character narratives.

**Core loop:** make 1–2 service/resource choices → encounter customers with visible preferences → results modify money/venue reputation/relationship state → downtime choice opens authored adult-focused interaction → next day's challenges differ.

**5–10-minute slice:** one room/venue, one simple time-limited service shift (no need for high-speed twitch mechanics), 2 recurring adult characters, 2 mutually exclusive resource/reputation consequences, one relationship event and explicit day transition. Restart reproduces or changes consequences according to saves.

**Sample basket:** 1 venue background (day/night variant), 2 character cut-ins + expression layers, limited prop sprites, a two-column task UI, one authored character episode, 1 ambient loop + simple sounds. **Counts are design targets, not validated production cost.**

**Runtime AI delta:** character can respond to actual venue inventory/availability, ask one world-valid follow-up, choose a bounded shift suggestion. No AI-generated authoritative stock/money changes; host enforces transaction.

**Analogy:** Dusk Pub adult venue progression; counterexample Brothel Master high-cost full 3D. **Top risks:** chores crowd out characters/adult content, low interaction variety, customer loop degenerates into clicker.

## C. Real-Time Adventure + Companion Bonding

**Player fantasy:** go on short active expeditions with companions, whose trust and stories respond to real play.

**Core loop:** control character continuously / explore → solve lightweight realtime spatial/encounter challenge → earn resources or uncover clue → companion trust changes in camp/hub → authored adult relationship episode or new adventure option.

**5–10-minute slice:** one short interactive path, one low-complexity real-time challenge (not turn-based combat), one companion with 2 conditional reactions, reward state and return-to-hub, one relationship event, save/reopen. Combat is **not** a requirement until game-feel test succeeds.

**Sample basket:** 2–3 location scenes/tiles, one controllable character with walk/idle animation, companion cut-ins, 1–2 effects or interactable props, audio cues and basic HUD. Higher animation/time/collision uncertainty than A/B/D.

**Runtime AI delta:** companion responds to observed adventure events and may suggest a permitted move/quest action; host verifies. Model inference cannot interrupt real-time controls; background chatter must not impose blocking latency.

**Analogies:** **direct adult action reference not yet independently evidenced**; do not claim equivalent market demand. **Top risks:** polish of movement/interaction/animation, balancing a second adult-story loop, asset complexity.

## D. Interactive Mystery / Relationship Drama

**Player fantasy:** uncover secrets and build adult relationships while choosing what and whom to trust.

**Core loop:** inspect scene / acquire a clue → confront or bond with a character using known facts → narrative branch and relationship shift → lose access to one option or unlock another → alternate choices lead to an authored result.

**5–10-minute slice:** 1 scene with 3 discoverable clues, 2 named adult characters, one reversible/irreversible decision, 2 mutually exclusive short outcomes and persistent consequence. Provide a meaningful puzzle, not just a “next dialogue” button.

**Sample basket:** 1–2 layered backgrounds, 2 characters with expressions, small clue UI, one contextual illustration, ambient sound/music and one branching script. Branch writing/editing remains a material hidden cost.

**Runtime AI delta:** answer freeform player questions only from permitted character knowledge and discovered clues; cannot reveal unknown mystery/canon or award clues without game rule. “What do you know?” and “Why won't you tell me?” should vary with actual save state.

**Analogies:** Being a DIK for adult choices; Scarlet Hollow is **non-explicit structural analogy**, not same-market adult evidence. **Top risks:** writing quality, branch explosion, little active play, Agent inconsistency with mystery.

## First-pass comparative assessment

Ratings are **hypothesis-based relative** to a solo AI-assisted creator, not surveys, conversion estimates or user playtests.

| Evaluation dimension | A — Social Sandbox | B — Venue Management | C — Real-Time Adventure | D — Mystery |
|---|---|---|---|---|
| Distinct repeatable activity | Medium — schedule/errands | Medium-high — venue shift | High — continuous controls | Medium — clue/choice loop |
| Direct comparable adult-game mechanism | Strong (G01/G02) | Strong (G03) | **Missing** in first search | Moderate (G05; G06 analogical) |
| Short-slice illustrative resource burden | Moderate | **Lower** if one scene reused | Higher animation/logic | Lower graphics, higher writing |
| Adult-story / normal-play coupling | Needs careful schedule reward | Can attach to character/team progression | Risk of disconnected rewards | Naturally through authored consequences |
| Intrinsic optional Agent enhancement | Strong: situational social behavior | Medium: bounded tasks + social | Medium: context-aware companion | Medium: dialogue may spoil authored mystery |
| Design-specific risk | Too many locations/characters | Busywork dominates relationship | Feel/animation/polish | Branch quality & passivity |
| Candidate for *first* economical slice | Conditional | **Conditional first-pass priority** | Keep as higher-risk alternative | Conditional |

**Tentative research prioritization (NOT concept acceptance):** Compare **B (venue)** and **A (small social sandbox)** first because they can reuse the same few adult character assets across repeated decisions while providing a real game loop. D remains the narrative-first backup; C remains a higher-cost active-play direction pending same-genre evidence and a low-cost movement feel test. This is not based on quantified player demand, and no irreversible tech/content commitment follows.

## Reality checks and required further research

- User could prefer A/C or another unmodeled concept once examples are inspected. **Owner still chooses.**
- Before C01 Done, gather independent player criticism/praise and demand signals with citations; current first pass relies mostly on official product pages and visible review aggregates.
- Measure *manual editing time per character/illustration*, visual consistency and animation production instead of assuming AI = free.
- Verify safe content/rights/platform requirements for chosen region, and separate pre-generated adult assets from runtime-generation restrictions.
- Next C02 must freeze **one player's first 10 minutes and their meaningful choice/consequence** before selecting engine and making a production-scale plan.

This document is a working decision aid, not a final rank or acceptance gate.
