> **来源级产品历史/条件参考（H/L4，2026-10-31 文档整理）**：下文旧“Latest/Current/未合并 PR/下一步”等字样只属于该文的历史日期/决策提案；其真实产品决定有保留价值，但**不可覆盖** [现行 SRS](game-design/REQUIREMENTS.md)和 [CH0001–0010 获认可的特定设计审查](game-design/GCH-OPEN-01-DESIGN-REVIEW.html)。整体 [GDD](game-design/GDD.md)仍 DRAFT，产品与艺术/程序 GO 均需逐项 Owner 确认。此注释不改变原文历史事实，也不授予新任务。

# Product Vision — AI Adult Game

> **当前阅读路由（2026-10-16，待合并文档）：** [统一的游戏产品方向](game-direction.md) 和 [逐项决策台账](decision-ledger.md)。本文件保留 10/08–11 的原始意图与 NPC 人物认知质量要求；此前“游戏类型、引擎尚未决定”等句子是历史快照，已经由 10/12–16 Owner 的后续决定覆盖。

Status: **initial owner intent / discovery baseline** (2026-10-08); superseded on the specific first-value priority by the **2026-10-10 owner direction below**, without deciding final game engine, release channel, or adult content production.

## NPC intelligence quality priority (owner, 2026-10-10; now part of the chapter-RPG experience)

**The first experience to prove is a believable intelligent in-world Character, not a chatbot wrapper, system assistant, task-executing Agent framework or scripted gift/affection menu.** The player freely talks to a selected NPC in a rich, coherent fictional world. The character must understand itself and its environment from its own identity, social position, knowledge, experiences, **personality, comprehension level and competencies**. Replies must match **world logic + character identity logic + personality/ability logic**, with natural uncertainty and persistence.

A quiet/cold role cannot instantly behave like a warm helpful general-purpose assistant. A naive or limited-understanding role cannot abruptly become an all-knowing analyst. Distinct personalities asked the same world question should produce meaningfully different interpretation, judgments, choices and speech—not merely name swapping or catchphrases. **The aim is not to make every NPC maximally smart but to make each NPC's intelligence faithful to its character.**

The world should be developed with meaningful history, places, factions, daily life and events, so characters have something genuine to discuss. Each NPC sees only its plausible portion of this world; complete world documentation is not copied into every role's prompts. The smallest current behavior remains player↔one selected NPC; no NPC↔NPC simulation and no model dialogue writeback into Host facts.

See [character intelligence product goal](character-intelligence-goal.md). The Host + Agent + Integration model is an enabling architecture, **not the primary player-facing success criterion**. Genuine model-produced multi-turn character quality is required before claiming product value; correct API responses and isolation tests alone do not establish it.

## Content design reference — latest owner priority (2026-10-09)

Primary overall narrative reference is **long-form Chinese webnovels**, rather than adult shorts or a standalone AI companion. The intended adult game should have **sustained growth, world rules, recurring people with personal goals, expanding relationship and event consequences** while preserving **simple, rewarding, actually playable activities**. Adult content and authored intimate relationship events belong within this developing world; they should not require ceaseless new adult cinematic assets or unbounded dialogue-model use to maintain player interest.

Adult short drama references may still inform **individual authored events**; existing adult games remain the **interaction/gameplay and production** references. Runtime Agent NPCs remain strictly optional/host-limited and potentially more valuable *because* player and NPC histories now provide context. This does not choose a specific webnovel genre, region, first hero or heroine, engine, art style, distribution, published IP license or app architecture. [C01 long-form webnovel research](research/2026-10-09-long-form-webnovel-game-reference.md).

## Romance scope and coupling — owner decision for C01 (2026-10-09)

The owner proposes **broad romance/攻略 access for most eligible adult NPCs** within a **long-form webnovel-style growth world**, taking inspiration from the player fantasy of `凡人修仙传` adult fanfiction `第二魔仙` (without adapting protected IP). **In the first version, successful romance should have little or ideally ZERO influence on core gameplay/main story**. Romance progression may independently track personal rapport, distinct dialogue and authored content, but must not change core quests, cultivation resources, combat, economy, factions or main story endings. NPC AI can enhance personal identity and interaction **optionally**; it is not necessary to make many NPCs available. See [product research and testable invariants](research/2026-10-09-broad-romance-low-coupling.md).

This supersedes any earlier implication that every adult/relationship outcome must rewrite world facts or create a branching main quest. The game Host still owns all authoritative state, including both core world records and personal romance progression, with separate effect permissions. This is a **candidate product model**, not an approved technical design, free use of existing IP or permission to generate adult assets.

## The game to create

Build a compelling adult-oriented game that takes advantage of today's AI capabilities **without requiring the player to pay for or run inference for basic play**. The game should have a coherent, fun, repeatable player loop, attractive characters and presentation, and adult-directed content integrated deliberately into gameplay, relationships and rewards.

**10/12–14 的后续 Owner 产品方向已定：** 玩家以故事主角身份亲历并操控角色，采用**传统 RPG + 固定章节演出 + 可暂停主线探索/战斗/练级/NPC 互动 + 玩家主动进入下一章**。这覆盖旧 C01 的“游戏类型仍未选定”。但“主角视角”是**玩家角色定位**，不等于锁定物理第一人称/第三人称/俯视镜头，也不等于选了 2D/2.5D/3D 美术。

**10/16 的后续技术路线已定：** Godot 4 + 原始维护中的 Godot RPG 项目优先 + 成熟 ARPG/剧情组件，Flare 不整体移植；见尚未合并的 [G03 技术 ADR / PR #22](https://github.com/kingwangking/ai-adult-game/pull/22)。具体世界/IP、商业权利、摄像机、美术、发行、收费仍 OPEN。完整统一定义见 [Game Direction](game-direction.md)。

## Two independent AI tracks

### Development-time / asset-production AI — primary productivity track
- AI coding for application and pipeline work with tests/review.
- Existing multimodal tools for text, images, voices, music, audio and short-form motion/video, conditioned on capability, licensing, consent, character consistency, suitability and production economics.
- Prefer composition/editing/strong presentation of limited reusable assets before attempting expensive full-motion generation.
- Prioritize inexpensive demonstrable results first; increase artistic asset quality after the game concept proves engaging.

### Runtime Agent/NPC AI — current intelligence prototype is a primary feature
- The host game world owns NPC identity, state, rules, events, actions, content triggers, and save files.
- Agent(s) may act as bounded NPC identities; Game Harness assembles identity, visible world context, past experience, allowed actions, budget, lifecycle and tools.
- On intentional opt-in with a compatible model/API key or permitted paid feature, NPC AI may create natural dialogue, remember relevant experiences and propose host-authorized actions.
- Inference runs on demand or under approved tight limits, not as a per-frame/per-NPC background requirement.
- The game executes and records only world-valid effects. If AI requests an impossible effect it is rejected; no independent AI world Canon competes with the game.
- Model errors/offline/disabled states must not damage baseline game or saves.

## First value validation

Prototype a small internally consistent world and at least two characters with deliberately different knowledge, personality and comprehension, then use **actual model inference** to compare their answers to the same questions and across multiple turns. Judge world consistency, role fidelity, personality and cognitive differences, conversational naturalness, uncertainty, continuity, player engagement, latency and cost. A no-inference baseline may still help compare costs and presentation, but **must not replace testing the real AI character capability**. Nothing forces adoption of the entire `ai-character-runtime`.

## Content/business constraints to research

The product is intended for consenting adults only. Research and comply with applicable laws, ages and consent boundaries, third-party rights, distribution/processor restrictions and selected AI provider terms. Bring-your-own-key does not override provider or storefront rules. Exact rules depend on target market and distribution route; verify before committing production.

## Explicit non-goals now

- Selling a generic AI agent framework.
- Building a continuously autonomous world simulation as a prerequisite.
- Committing to 72-hour operational stress gates before a game prototype exists.
- Treating a chatbot as the entire product.
- Choosing engine, platform, pricing, story or adult content style without product research.
