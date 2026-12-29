# C01 — Adult Game Product Discovery & Concept Selection / Spec

Status: **Ready after C00 integration**. Research Campaign; no chosen final genre, engine, monetization or art style.

## Goal

From an adult-oriented AI-era game product perspective, propose **2–4 genuinely different gameplay concepts** that a solo AI-assisted developer can test, compare them against mature existing games/market expectations, and recommend one **for owner selection** based on player enjoyment, practical content production, differentiation, costs and distribution viability.

**Not** a generalized NPC runtime design contest. Runtime Agent benefits are evaluated per concept as optional.

## Owner correction — lightweight gameplay within adult games (2026-10-08)

"Simple and gameplay-rich" is an **evaluation preference for adult-game mechanics**, NOT a switch to mini-programs, Douyin publishing, mobile casual titles or a generic portfolio platform. The original goal of researching adult-oriented games is unchanged. Evaluate multiple small mechanics and practical game-module reuse **in adult games**. No large runtime/framework architecture is authorized solely by this preference. Evidence: [Adult-game lightweight mechanics research](../../product/research/2026-10-08-adult-games-lightweight-mechanics.md).

## Owner content-reference priority — adult short dramas (2026-10-09)

The **primary narrative/emotional reference** is **adult short dramas**, especially high-density adult relationships, desire, strong character contrasts, social power, betrayal, reversal and reward. Mature adult games remain the **gameplay/interaction** reference. This is *not* a conversion into passive micro-drama, a mini-program or a pure visual novel. Study [adult short-drama narrative research](../../product/research/2026-10-09-adult-short-drama-narrative-reference.md) and connect a short-drama **emotional payoff to a real player action**. The final narrative setting and mechanism remain open decisions.

## Owner research correction — explicit adult-content selection (2026-10-09)

The preceding adult short-drama report focused on **general short-drama twists** and was therefore insufficient. C01 MUST directly investigate **actual adult-oriented series and erotic short films**, classifying non-explicit `steamy` dramas separately from genuinely adult erotic films. Focus on **why adult intimacy/desire is central to selection, where it occurs (premise, goal, turning point, consequence, standalone adult fantasy), and how it changes the character relationship and playable game**. Only then compare adult-game mechanics.

New task-local evidence: [Adult short dramas — content selection and adult-scene integration](../../product/research/2026-10-09-adult-short-drama-adult-content-selection.md), with official titles/first-party catalog claims and nonrepresentative audience discussion. **A normal romance plot plus an optional end CG is NOT sufficient adult-content design.** Do not infer how explicit scenes actually are from promotional labels, and do not claim watching full films.

## Current owner research priority — long-form webnovels (2026-10-09)

The owner has **superseded adult short dramas as the primary *overall narrative/world* reference** and selected **long-form Chinese webnovels** for C01 product exploration. Rationale: dramatic shorts bias toward a high volume of authored adult media and leave limited use for intelligent NPCs; a standalone AI companion over-relies on model inference. Long-form fiction offers sustained world rules, player growth, expanding relationships, interwoven events and adult intimacy with persistent consequences. [Current primary research note](../../product/research/2026-10-09-long-form-webnovel-game-reference.md).

**Reference hierarchy now:** long-form webnovels for story/world/progression design; adult games for actual playable mechanics; adult shorts for bounded event/scene pacing; optional AI companions for one local NPC interaction pattern, not the core gameplay. **Do not** automatically select cultivation, gender target, open-world simulation, large story script, generic story engine or game stack. Base game must still work offline without inference. The short-drama conclusions remain historical supporting research, not active first priority.

C01's **Done gate additionally requires** a comparison of 2–4 long-form-story game containers with `initial player capability → growth ladder → widening social circle → recurring NPC motives → long-arc event pressure → adult relationship consequences`, an actual lightweight player loop and a scoped intelligent-NPC hypothesis, including one small playable slice and no extrapolation from novel reader count to adult-game revenue.

## Owner gameplay/romance decoupling — broad adult NPC攻略 (2026-10-09)

Most eligible **adult NPCs** should be available to pursue as an **optional romance layer** in a long-running world, rather than a few bespoke heroines. **Romance outcomes should barely affect the core game, and can have ZERO core-game impact in the initial version**. The independent relationship state, reactions and permitted authored adult event access **can still change** within the romance layer. A player's cultivation/growth, resources, exploration, core world canon, factions and story outcome must not be rewritten by the romance layer. The earlier requirement that each adult event change the wider world must be **narrowed** to local relationship/progression acknowledgment. [Precise owner proposal and test invariants](../../product/research/2026-10-09-broad-romance-low-coupling.md).

**C01 requirements:** distinguish `many NPCs are approachable` from `all NPCs have complete unique routes`; cost per NPC, character fidelity, age/consent and world-lifecycle compatibility are unknowns. Prototype the smallest no-AI romance progression along with a real core gameplay loop. Do not build a fully interdependent social simulation, AI companion or universal Agent Runtime.

## NPC identity and romance gameplay as a separate design problem (2026-10-09)

Owner identified the next critical challenge: with **most eligible adult NPCs romanceable and no bespoke storyline for each**, every character must **understand their identity** and respond plausibly to the player's social actions;攻略 itself must have **designed dimensions and challenge tied to character/personal growth**, but **romance has no effect on the core game in V0**.

Dedicated [discussion and candidate design comparison](../../product/research/2026-10-09-character-identity-romance-gameplay-discussion.md) explicitly separates factual identity/knowledge, stable values, motives/limits, personal relationship memory, NPC personal growth, and the player-world's read-only growth. It compares pure numeric, pure AI-chat and hybrid behavioral gameplay and defines an AI-on/off identity-consistency test.

**Important single-way boundary:** `core world → romance` may provide player level, current identity/observed events **read-only**; `romance → core world` must not write quests, resources, endings or factions. Local personal reactions, memories and romance progress can still persist. This is **an open design discussion**, not an approved universal 3-meter implementation or forced AI provider.

## Required research dimensions

1. **Audience / need:** legal adult audience segments; what they enjoy and pay for; distinguish grounded evidence from inference.
2. **Playable loop:** main player activity, meaningful choices, progress/failure, feedback, replay incentive, how adult content participates in game progression.
3. **Reference titles:** comparable mature adult-oriented games and adjacent genres, verified current release/platform/player feedback and *specific* gameplay mechanics, not just art style/screenshots. Prefer primary developer/store documentation plus dated player/community evidence when appropriate.
4. **Content-production economics:** image style/character consistency, limited motion vs full animation, dialogue, voice/music/audio, AI production and manual cleanup; avoid unsupported “cheap AI production” claims.
5. **AI runtime opportunity:** for each concept compare scripted NPC vs bounded-agent ability, additional fun, calls/session and key/provider/platform constraints; null runtime AI is permitted.
6. **Legal/distribution/privacy:** applicable age/consent, rights, platform adult AI-generated content and payment restrictions; verify official, current policy for candidate regions/channels.
7. **Prototype:** one self-contained 5–10-minute baseline slice per shortlisted approach (definition only, no full implementation), observable success/failure signal and asset counts/cost assumptions clearly labeled as estimates or TBD.

## Done / decision criteria

- [ ] Reference inventory with verifiable URLs, dates, source types and observed mechanics.
- [ ] 2–4 distinct concepts each with audience, fantasy/appeal, actual gameplay loop, role of adult content, progression, presentation, resources, optional Agent and 5–10 minute prototype.
- [ ] Comparative criteria: player appeal, distinctiveness, solo feasibility, content consistency, production cost, recurring player inference cost, latency and distribution/provider risk. Score/rank only with evidence or mark uncertainty.
- [ ] Initial practical sample AI asset-production approach; no model/tool/provider purchase before approved decision.
- [ ] Clear recommended concept with trade-offs and evidence vs alternatives; **owner approval required** to freeze concept for C02.
- [ ] A **requirements seed** with provisional FR/NFR/AC identifiers and open assumptions, not prematurely accepted requirements.
- [ ] Independent evidence/source review and update to current state after authorized merge.

## Non-goals and STOP

Do not secretly convert the product into a general AI NPC platform, pick an engine or stack as a research shortcut, buy assets, start external inference, create prohibited content, publish, or assume a store accepts live-generated adult material because the user supplies a key.

Owner decision required for chosen concept, adult gameplay direction, spend, use of identifiable persons' likeness/voice or rights-sensitive content, platform/provider compliance and any material product pivot.
