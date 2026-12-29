> **历史执行工作单（H，2026-10-31 归类）**：本文的旧 START/LocalCodex/Plan/Kickoff 只反映当时授权与来源，不是当前可执行的指令。**不得据此启动旧 G07/G08 Wave、Campaign 子 Agent、Worktree 或暂停中的美术/定时任务**。今日任务需先核 [项目 Context](../../../governance/project-context.md)→[已认可 SRS/范围](../../product/game-design/REQUIREMENTS.md)→当前 Owner 指令及 Issue/PR/Claim；旧证据不自动适用于新的游戏包。

# Local Codex Cold Start —《凡人修仙传》G07/G08 Mega Campaign

> **OWNER CORRECTION — 2026-10-20:** This old G07 mega-task is not the current Codex prompt. Use [G08 Gameplay-only LocalCodex task](../g08-gameplay-first/LocalCodex-Task.md). Future novel chapters are **neither playable game content nor a book-preprocessing task for local Codex**. The potential web-side novel-production workflow is separately directed in the future.


> **SUPERSEDED FOR NEW EXECUTION — 2026-10-20:** This is the earlier Codex cold-start instruction for U0–U2/U4 and is historical. For any new local Codex task **read [G08 Gameplay-First task](../g08-gameplay-first/LocalCodex-Task.md)**: stop novel runtime story at CH0099, focus on player experience in large parallel packages; future novel material may be preprocessed into NOT_IN_RUNTIME content assets only. Do not follow older story-expansion steps below as current authority.


**最新 Owner 直接决定：目前开发的就是《凡人修仙传》，玩家扮演韩立。** 内容唯一事实源为本机 `D:\Dev\Repos\book-dissect\books\BOOK-FRM` 全本/章节/拆书资料。先阅读 `docs/program/FRM-Source-of-Truth-and-Game-Adaptation.md`。此内容决定覆盖旧“只研究凡人、正式研发原创剧情”的规则；不得再生产《霁雨渡》或另一套原创世界当正式游戏。**小说全文只读、本机使用，不把原文复制入游戏 Git；版权发行/公开传播另需许可。**

**任务类型：一次大规模游戏生产，不是 W1 小问题修复，不是调研结束后等待聊天确认。**

1. **先进行 BOOK-FRM 只读 Source Audit**：核验 `00_input/`、`01_source/chapter_boundaries.json`、`02_chapters/`、`03_source_packs/`、`07_models/macro_atlas/`、`08_research/characters/` 的实际文件和覆盖；从《凡人修仙传》原著开篇/七玄门相关章节提取**精确 CH 序列**、人物、当时年龄、地点、境界、功法/战斗、事件因果与所知边界，输出不复制全文的 `Source-Packet.md` 和 `Source-Game-Mapping.md`。不要依模型常识胡编原著，不要为了两章目标直接重命名 W1 角色和地图。
2. 在 `kingwangking/ai-adult-game` 从 GitHub 读取最新 PR/Review 状态，特别是源 #37 HEAD `09227b417a19153057f897c6c82ce970dd563003` 及本规划 PR。先阅读 `AGENTS.md` 的最新 Owner Override、`docs/program/G07-Mega-Implementation-Program.md` 和本目录 `Plan.md`。仅按实际 Git 树/来源 pin 工作，不能混淆 #31/#36 的未合并 docs 分支与 #37 源码。
3. **本次 Owner 授权：** 以现有 Godot RPG/Save/Host/NPS 架构为底座，连贯推进 **U0 → U1 并行 A–F 大功能包 → U2 完整可玩集成候选**。不要在 W1 演示内容、某个 NPC 文案、每个 UI 截图、单个微 PR 或 Owner 先审美 GO 处停工；从实际缺陷快速修、回归、集成，形成真实产品后集中试玩。
4. 由 **一个 Integrator** 冻结共享核心 single-writer、source SHA、功能接口、工作树隔离与 GUI 独占；按照可用子 Agent 槽位并行推动 A 原著世界的游戏化/成长、B 原著事件多媒体演出、C 原著人物/Explore、D **原著 Source Steward +** 资产制片、E 受限 AI NPC/AI-off、F UI/Windows QA。功能线可以滚动并发而非硬等六 Agent 同时启动。默认使用本机配置的 `gpt-6-luna + xhigh`，不要对已结束 Agent 重跑“配置统一”。
5. **优先成熟源码复用**：Godot Top-Down Template 本仓库已有底座；对 ARPG Kit / Dialogue Manager / QuestSystem / Godot 内建 Stage/Animation/Media 按实际缺口做短对照（记录来源版本/许可证），复用/组合/薄适配，禁止另造引擎、SaveManager、任意世界写 Agent、媒体播放器或通用 Agent 平台。无许可证素材只用于清楚标记的内部候选，不能宣称可发布。
6. U0 首批执行时一并关闭 `F-G07-37-03` 缺敌人 fail-open、`F-G07-37-04` 更新 W1 `--scene runner` 和全量测试矩阵；这属于自动执行中的定向硬化，**不得当作需要 Owner 回复才能继续的下个阶段**。
7. U1 每 lane 至少形成一个**能真实使用的完整功能包**，附游戏资源/源码/对应自动回归/证据，提交 Draft PR。U2 在一个独立 integration candidate 中接通“New Game → 探索/战斗成长/装备/任务 → 多人物与多媒介剧情 → 跨章节 → 存档关闭 → Continue/replay → AI-off”长流程，导出真正可用的 Windows Debug 候选包，并留截图/录像、真实操作、日志及 EXE hash。处理发现的普通问题直到可操作；不要只交占位结构。
8. 保持两类不同控制：**可自动继续的开发/测试/Review** 和 **必须人工批准的付费、授权/成人政策、公开发行/合并以及最终产品审美**。无 live 模型审批可先交付真实 UI + scoped adapter + 离线 stub / AI-off 测试，标明 `LIVE NOT TESTED`，其他 A/B/C/D/F 不因之停工。
9. 在真实大包集成之前/之后按来源组织独立 exact-HEAD Review、修复阻断源码问题；不要自动合并任何 PR/main。最终把所有 Draft PR、source/HEAD、复用记录、整体回归、Windows 可玩启动器、已做/未做 GUI/Agent/素材授权、需要 Owner 集中试玩的项目回写 `Implement.md` 和 `docs/status/current-state.md`（由 Integrator 独占编辑），**停在完整候选包的独立 Review / Owner 集中体验 Gate**，而不是每条 lane 的微型审批。

**预期产出：基于《凡人修仙传》原著开篇/七玄门实证情节的双章节可玩 Godot RPG 内部候选及可迭代的技术/内容生产基座，而不是另一个“1 只怪 + 25 XP”的技术 Demo。详细定义与最终验收唯一权威以仓库 `G07-Mega-Implementation-Program.md`、`Plan.md` 为准。**
