> **现行导航（2026-10-31）**：本文件后续保留了大量旧 #64/神手谷/`main@4f672a5` 的日期快照，其“Current”不再代表今日有效任务。请先读 [项目上下文](../governance/project-context.md) → [五步入场](../governance/agent-onboarding.md) → 本角色规则 → 实时 Issue/PR/HEAD，再按下表只读相关专业合同。

| 任务类型 | L4 选择性阅读 |
| --- | --- |
| WEB-DESIGN 产品与关卡 | [现行 SRS/GDD](product/game-design/README.md#current-role-route)与对应模块/玩家用例 |
| WEB-ART 画面/演出 | 已批准的 [演出合同](product/game-design/GCH-OPEN-01-PERFORMANCE.md)、[多媒介规范](product/game-design/MULTIMODAL-ART-STANDARD.md)、角色与场景来源 |
| DOT 技术加工 | 获批艺术 Manifest/原件/Usage、消费者 Godot 规格，必要时读多媒介规范 |
| GAME-I Godot/Save/Host/NPS | [真实项目视图](../governance/project-view.md) → [产品需求](product/game-design/REQUIREMENTS.md) → 相关架构/源码/测试 |
| WEB-COORD 或独立 Review | [协作协议](../governance/github-slack-collaboration-protocol.md)、目标 PR exact HEAD、产品/艺术交付合同与证据 |

---
> **Current documentation route — checked 2026-10-27:** Read [Current State](status/current-state.md) for active EU work and exact evidence, then [Project Map](agent/project-map.md) for task routing. GAME-I is the sole shared-game integration owner; runtime story stays within CH0001–CH0099, with Host/Save/Canon authority and rights limits intact. The [Owner directive](https://github.com/kingwangking/ai-adult-game/issues/80#issuecomment-6399430332) and [GAME-I assignment](https://github.com/kingwangking/ai-adult-game/pull/64#issuecomment-6399437669) define scope.

> **Authority and evidence refs — checked 2026-10-27:** [main `4f672a5`](https://github.com/kingwangking/ai-adult-game/tree/4f672a5caf1dea0c03d4ae809a4db27fb4dff73f) remains the integrated tree and has no Godot project; its C00/C01 discovery text applies to main. [PR #131 `12ec9db`](https://github.com/kingwangking/ai-adult-game/commit/12ec9db0c9467d2e239b6f81adbc41459e21504e) is the frozen main-based private Godot 4.7.2 technical baseline, Draft/Open, scoped review complete, and awaiting Owner merge GO. [PR #64](https://github.com/kingwangking/ai-adult-game/pull/64) is the active game-development Draft; live head `da01093` was checked for this note, so refresh it before work. The latest package is separate: source [`f12628b3`](https://github.com/kingwangking/ai-adult-game/commit/f12628b30eca6f7cbfd2200ce38c5bcba5ff5b38), ZIP SHA-256 `039734D64E0CB58DD9D32414CD2F79A692F525B4DEB43C74EAF86D1EA2337C63`, package-session Save SHA-256 `26406C2C16B8719B01B57619191DDD2C0923D7E4F69DC774586AF3BAF7786F2F`. It verified a bounded Continue→admission replay/Skip→movement→Save→real process exit→fresh Continue flow; 166 private sidecar files were hash-checked outside the ordinary ZIP/Git. The [evidence packet](execution/r2r-campaign-conversations/evidence/20261026-presence-cr06b/README.md) records remaining limits: full natural-loop pacing, double-opponent victory and Owner acceptance remain open. Do not transfer evidence to a newer source.

> **Historical authority and evidence snapshot — 2026-10-26 (superseded; retained for dated context):** main 4f672a5caf1dea0c03d4ae809a4db27fb4dff73f is integrated truth; PR #64 head c67e3fc9916a1e2698370d80fa356f7ca448bf7f is Draft/Open; the latest Windows package in the [10/26 evidence packet](execution/r2r-campaign-conversations/evidence/20261026-presence-cr06b/README.md) was built from cb8102bbb3717f2298b20152caf1bea5166d44cb (ZIP SHA-256 B2236CC62135BF7072DF386B840F98203293FABF940239575E29D91123B2AB0F). Startup/import/profile/export/headless passed; PrintWindow showed Continue, while actual Continue/movement/new-HUD play remain NOT VERIFIED. Earlier f0f55fdf package evidence is distinct and separately scoped. These refs are not interchangeable. Dated banners below are preserved historical snapshots; refresh live refs before claiming current status.

> **Historical W5/W6 planning snapshot — 2026-10-21 (no longer current routing):** [W5/W6 two-wave master](program/G08-W5-W6-Playable-Quality-and-World-Depth.md) → [W5 Spec](execution/g08-wave5-continuous-play/Spec.md) → [W5 Plan](execution/g08-wave5-continuous-play/Plan.md) → [W5 Codex task](execution/g08-wave5-continuous-play/LocalCodex-Task.md) → **after W5 exact-HEAD source Review** [W6 Spec](https://github.com/kingwangking/ai-adult-game/blob/9f2b9c36a6cc7409bf87f8c6a92b75fcd6c8640d/docs/execution/g08-wave6-world-depth/Spec.md) → [W6 Plan](https://github.com/kingwangking/ai-adult-game/blob/b8b9012cf8c36997d3606d17a053539b12349776/docs/execution/g08-wave6-world-depth/Plan.md) → [W6 Codex task](https://github.com/kingwangking/ai-adult-game/blob/b366238b48dc80748b7dfabcd49b4ef7e4c430a6/docs/execution/g08-wave6-world-depth/LocalCodex-Task.md), using [shared interface/evidence grades](execution/g08-w5-w6-shared/Acceptance-and-Interfaces.md). W4 [PR #52](https://github.com/kingwangking/ai-adult-game/pull/52) is Draft and Review pending; GUI/Owner gate not accepted. This planning-only branch does not change W4 runtime, send local Codex tasks, or require independent novel-upstream work. CH0099 gameplay limit unchanged.

# Documentation Index

> **Historical scope snapshot — 2026-10-20:** The latest [G08 gameplay-only Codex instruction](execution/g08-gameplay-first/LocalCodex-Task.md) **replaces** the original “gameplay + novel batch processing in one local task”. This PR sends only G08 Gameplay A–E/Integrator to local Codex; novel dissection/game creation preparation is a **fully separate possible web-side workflow, not yet assigned or started**. The [future content schema](production/frm-future/README.md) is an interface only, NOT a local implementation deliverable. The CH0099 runtime freeze is unchanged. Older G08 “parallel lane” language below is historical.


> **Historical G08 execution snapshot — 2026-10-20:** Runtime story content is **FROZEN AT CH0099**; the next large Campaign must improve **actual playable RPG experience**, not advance the novel. Start at [G08 Experience First / Story Freeze](program/G08-Gameplay-First-Story-Freeze.md) → [G08 Wave Plan](execution/g08-gameplay-first/Plan.md) → [G08 Local Codex Task](execution/g08-gameplay-first/LocalCodex-Task.md) → [G08 Implement Ledger](execution/g08-gameplay-first/Implement.md). CH0100+ future novel work proceeds as **parallel batch [preproduction metadata](production/frm-future/README.md)** only (NOT_IN_RUNTIME), without new Godot chapters/approved events. Older G07/U4 chronology below describes completed/historical work, **not authorization to expand narrative again**; GUI is still NOT VERIFIED, no merge/rights/public release.


> **Historical game-source snapshot — Owner 2026-10-19:**当前直接研发《凡人修仙传》游戏，玩家扮演韩立；本机 `D:\Dev\Repos\book-dissect\books\BOOK-FRM` 拥有全本与拆书资料。先看 [原著内容源/游戏改编契约](program/FRM-Source-of-Truth-and-Game-Adaptation.md) → [G07–G08 超大粒度总规划](program/G07-Mega-Implementation-Program.md) → [本地 Codex 任务](execution/g07-mega-implementation/LocalCodex-Task.md)。早期《霁雨渡》只用于 Godot/Host/NPS 技术回归，旧“原创题材待定/凡人只作参考”历史文档被当前研发决定覆盖；原著商业改编与公开发行权利仍需独立核实。


> **Historical G07 route snapshot — 2026-10-19:** [G07–G08 超大粒度完整游戏生产 Campaign](program/G07-Mega-Implementation-Program.md) → [Wave/并行集成 Plan](execution/g07-mega-implementation/Plan.md) → [Codex 冷启动任务](execution/g07-mega-implementation/LocalCodex-Task.md) → [执行状态](execution/g07-mega-implementation/Implement.md)。现从 #37 真实 W1 GUI 候选出发，**六条大功能线并行实现双章可玩游戏、U2 集中集成、U3 Owner 整体试玩并迭代**。下文 G07-W0/W1“一阶段一停”的旧导航仅为历史阶段事实，不再作为阻止 W2/W3/W4 正式研发的阶段门禁；架构/资金/版权/合并的实际 Gate 仍有效。


> **Historical G07 routing snapshot — 2026-10-17:** Owner 2026-10-17 决定将完整规划落档、逐步执行，当前从 G06 技术验证转到**真实可玩游戏体验**；此文档所在 PR 与源 PR #24/#26/#27/#28 均 Draft，状态以实际 HEAD 与 Review 为准。

- **[历史 G07 游戏开发路线（2026-10-19）](program/G07-Experience-First-Master-Plan.md)**：W0–W5 可玩剧情/多艺术演出/AGI 内容制作/实际智能 NPC/Owner 试玩验收，以及 G08 多章节和 G09 发布完整生命周期。
- **[G07 玩家体验规格](execution/g07-experience-first/Spec.md)**：完整可玩短章、离线内容、艺术和 Agent 功能/体验验收。
- **[G07 分阶段执行计划](execution/g07-experience-first/Plan.md)**：每步交付/Gate、先做 RPG 可玩、后做真实艺术及 Agent，不得跳阶段。
- **[G07-W0 真实现状审计记录](execution/g07-experience-first/Implement.md)**：实际 PR #24/#26/#27/#28 精确 HEAD、已验证与仍缺失之处。
- **[G07-W1 本地 Codex 超大粒度实施包](execution/g07-experience-first/LocalCodex-Task.md)**：无需依赖聊天上下文，目标直指真实 GUI 可玩短章节。


**阅读顺序（2026-10-16 待合并的方向收敛）：** 后续 Owner 已决定主角视角章节式 RPG 与 Godot 技术路线。下述 C00/C01 文献保存的是历史阶段快照，不是最新游戏类型的选择依据。G02 Flare/G03 Godot 都有未合并技术原型，但尚无已验收的可发行成品。

- **[统一游戏产品方向](product/game-direction.md)：主角叙事视角、章节式 RPG、探索/战斗、Canon/Exploration、AI NPC 与成人关系产品范围。**
- **[历史决策台账](product/decision-ledger.md)：10/08–16 已定/被取代/未决事项及来源。**
- **[多模态剧情演出核心](product/multimodal-performance-direction.md)：小说内容适配的书法、音乐、插画、动画等多媒介/多审美表达；离线完整体验 + 可选 AGI 扩展。**
- **[多模态小说内容演出矩阵](product/narrative-performance-matrix.md)：26 类小说内容、媒介/审美风格族、主角交互、离线内容和实时 AI 边界。**
- [最小 Godot 演出/Host/AI 职责边界](architecture/multimodal-performance-boundary.md)：成熟引擎和已有插件优先，不再造专用剧情引擎。
- **[G06 — 叙事演出体系架构](architecture/narrative-performance-system/Architecture.md)：从故事语义、导演谱、Beat/Cue/Checkpoint、多媒体轨和主角参与建立 NPS；取代 G05 先做画风对照的旧前置。**
- [G06 Stage 最小接入契约](architecture/narrative-performance-system/StageContract.md)：新增任意艺术形式不修改 Conductor。
- [G06 Host 事件/跳过/重播提交契约](architecture/narrative-performance-system/HostOutcomeContract.md)：业务幂等、确认回执与跨进程恢复。

- [G06 内容编排契约](architecture/narrative-performance-system/AuthoringModel.md)：一个事件多种艺术版本、Godot 原生作者工作流、素材身份与读档。
- [G06 设计工作与后续工程顺序](architecture/narrative-performance-system/ExecutionPlan.md)：先确定职责和作者编辑边界，再到成熟 RPG 主工程验证。

- [Product vision](product/vision.md): early player-facing purpose and NPC intelligence intent; later game direction above takes precedence.
- [Full engineering master program](product/delivery-master-plan.md): L0–L10, requirements→architecture→functional Campaigns→release gates.
- [Project map](agent/project-map.md): current source/document routing, real vs target.
- [Skill Selection](agent/skills.md): task-scoped AI engineering capabilities, installed-vs-deferred truth.
- [C00 program/onboarding execution](execution/c00-program-and-onboarding/Spec.md): Spec / Plan / Implement / Documentation.
- [C01 product discovery execution](execution/c01-product-discovery/Spec.md): reference research, game concept alternatives and owner selection; first-pass research active, concept not accepted.
- [C01 concept comparison](product/concept-options.md): historical four game concepts, superseded for game-type selection.
- [Mature NPC roleplay solution reuse study](product/research/2026-10-09-mature-npc-roleplay-reuse-survey.md): **current source reuse priority**, SillyTavern/RisuAI/Agnai/game SDK comparison, policies and solo chat proof plan.
- [NPC identity,攻略玩法与成长专题讨论](product/research/2026-10-09-character-identity-romance-gameplay-discussion.md): candidate identity model, game dimensions and AI-on/off test; **not a frozen design**.
- [Broad NPC romance with minimal main-game impact](product/research/2026-10-09-broad-romance-low-coupling.md): owner V0 direction; romance progress is separate from main growth/quests, most eligible adults approachable.
- [Long-form webnovel → adult game reference](product/research/2026-10-09-long-form-webnovel-game-reference.md): **current primary content/world structure** — long-term growth, relationships, serialized arcs, optional NPC intelligence, compact prototype.
- [Adult short-drama adult-content selection & integration](product/research/2026-10-09-adult-short-drama-adult-content-selection.md): adult intimacy as story premise/driver/change, real adult catalog samples, erotic short-film fantasy-first sourcing, topic selection matrix.
- [Adult short-drama narrative research](product/research/2026-10-09-adult-short-drama-narrative-reference.md): primary emotional/character reference; keep real adult-game gameplay and interactions.
- [Adult-game lightweight mechanics research](product/research/2026-10-08-adult-games-lightweight-mechanics.md): HuniePop, Mirror, Dusk Pub, Crush Crush, Summer Memories and Succumate, with direct gameplay/reuse comparisons.
- [Reference / policy register](product/research/2026-10-08-source-register.md): official game and platform sources; remaining evidence gaps.
- [AI asset-production feasibility](product/research/2026-10-08-ai-asset-production-feasibility.md): candidate workflow, not produced media.
- [Provisional requirement seed](product/requirements-seed.md): candidate FR/NFR traceability, not approved PRD.
- [Open product decisions](product/open-decisions.md): only genuinely still-open camera/art/IP/production/distribution questions.
- [**Primary NPC intelligence product goal**](product/character-intelligence-goal.md): believable identity, world logic, personality/cognitive ability, and real multi-turn character dialogue; **takes precedence over generic Agent infrastructure experiments**.
- [**跨项目情境化智能体认知材料（个人资产库 PR #10）**](https://github.com/kingwangking/personal-assets/pull/10)：环境是什么、主体在其中是什么、主体—环境关系；与游戏接入契约互补，非代码架构或独立 Runtime。
- [**Agreed Host + Agent + Integration conceptual model**](architecture/intelligent-integration-model.md): unified system-level and character-level integration, seven binding questions and cognition/action/continuity boundaries; **not implemented Runtime**.
- [Host and optional Agent boundary](architecture/host-agent-boundary.md): logical architecture, not an implemented runtime.
- [Current state](status/current-state.md): authoritative progress and next step.
- [Development bootstrap](development/bootstrap.md): current repository/environment provenance, no invented build commands.
- [Governance](../governance/README.md): change process and review rules.

This project starts from **player experience**. AI Coding, AI images, videos, music, and voice generation are production tools; runtime NPC AI is a separately justified opt-in capability.

Status in these docs is explicit: `candidate` and `target` are not implementation facts.
