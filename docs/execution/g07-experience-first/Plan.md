> **历史执行工作单（H，2026-10-31 归类）**：本文的旧 START/LocalCodex/Plan/Kickoff 只反映当时授权与来源，不是当前可执行的指令。**不得据此启动旧 G07/G08 Wave、Campaign 子 Agent、Worktree 或暂停中的美术/定时任务**。今日任务需先核 [项目 Context](../../../governance/project-context.md)→[已认可 SRS/范围](../../product/game-design/REQUIREMENTS.md)→当前 Owner 指令及 Issue/PR/Claim；旧证据不自动适用于新的游戏包。

# G07 执行分包 — 严格一步一停，先完成可玩游戏体验

> **2026-10-19 研发源决定更新**：当前游戏直接基于《凡人修仙传》原著、扮演韩立、由本机 `book-dissect/books/BOOK-FRM` 的全文及多维拆书数据提供事实；见 [FRM 契约](../../program/FRM-Source-of-Truth-and-Game-Adaptation.md) 与 [Mega Plan](../g07-mega-implementation/Plan.md)。本篇 W1《霁雨渡》任务仅是旧已完成的**技术验证样例**；其内部触发/奖励/Save/NPS 可以复用，但场景人物并非正式原著内容。当前超大并行 Campaign 按原著源章建立双章/多地图游戏，不回到逐 W 审美 Gate 阻断生产。


> **2026-10-19 最新 Owner 执行覆盖（仅改变开发顺序）**：本篇“一步一停”和 W2–W5 HOLD 是旧阶段计划；目前正式执行请走 [Mega Wave Plan](../g07-mega-implementation/Plan.md) 与 [本地 Codex 全任务](../g07-mega-implementation/LocalCodex-Task.md)。从 #37 完整 GUI W1 源码候选出发，Owner 已授权 U0→U1 大粒度多线并行→U2 可玩整合，不必等待简陋 W1 的独立产品审美 GO。保留 Host/Save/Canonical 状态完整性、PR Review、重大外部付费/权利/发行/合并控制。


> **2026-10-18 W1 最新有效状态**：#28 `8dcc9f5` P1 和 #29 `136310d` P1 都已通过独立复核，**W1 全部产品开发/合法 Host 结算联调均可开始**。下方 10/17 的“BLOCKED”只记录当时审查状态，现在已解锁。实际 W1 代码、真实 Windows GUI 玩家路线、Owner 验收仍未完成；详见 [W1 启动单](W1-Kickoff-20261018.md)。

> **PR #29 Review P1 Gate（2026-10-17，待新 HEAD 复核）**：旧 #29 HEAD `88ded11` 已获 [独立 Review](https://github.com/kingwangking/ai-adult-game/pull/29#pullrequestreview-5557393928) **CHANGES REQUIRED**：P1 `F-G07-29-01` 需要阻止尚未独立复核的 #28 作者奖励结算缺陷传播到 W1 的世界触发/最终验收，P2 `F-G07-29-02` 修正旧冷启动导航。#28 原 `468507a` **P1 `F-G06-28-01` OPEN**，作者新 `8dcc9f5` 修复+168/168 测试 **不是独立 Review PASS**。详见 [W0 源审查记录](Implement.md)。

> **W0 后续精确依赖更新（2026-10-17）：** #28 初次 Review 为 CHANGES REQUIRED（`F-G06-28-01`），作者已在 `8dcc9f5` 修复并通过本地 168/168 native checks，**新 HEAD 等待独立复核**。W1 可准备隔离实现，但不得把 #28 说成已审核通过；如 Reviewer 有进一步 Findings，应先按 exact source 修复并重新确认 W1 源码基准。具体见 [W0 执行记录](Implement.md)。

> **状态：W0 FACT AUDIT DONE / W1 ISOLATED WORLD+GUI DEV READY / W1 AUTHORED REWARD + FINAL GATE BLOCKED ON #28 NEW-HEAD REVIEW / W2–W5 HOLD**。与 [现行总控](../../program/G07-Experience-First-Master-Plan.md)、[产品验收规格](Spec.md)、[审计报告](Implement.md)、[Codex 无上下文执行包](LocalCodex-Task.md) 配套。**完整执行计划已经有了，不以“等待下一次讨论再规划”为理由空转。**

## 1. 统一执行组织

**一个 W = 一个真实可验收的玩家/内容成果**，允许本地 Codex 在已定义接口下大粒度并行（World/RPG、Director/媒体、GUI/状态、测试与构建），由**一个 Integrator** 在确切游戏源分支组合验证；不在所有小步骤上人为拆数十个 PR。

每个 W 的文档保持 Spec/Plan/Implement/Documentation（确无必要可在当前总包通过单文档路由）与 exact SHA；标准步骤依次：产品用例 → 既有成熟工程/插件复用 → 受限设计 → 实装 → Godot native/headless + GUI + Windows 包 → 独立 Review → Owner 亲自试玩评判 → 更新 current-state/decision-ledger 和下一阶段输入。需要改重大方向、付费、权利、素材成人界限时暂停该点征询，**普通编译/测试失败由 Codex 在本 W 内迭代修好**。

## 2. W0 — 恢复执行真相及下一个生产入口（本轮已经执行）

**已完成**：
- 核实产品方向 #24、NPS #26、原 RPG 集成 #27、P2b 业务样本 #28 的 exact HEAD、堆叠分支、Draft/Open 状态（日期 2026-10-17）。
- 核实 #28 当前**无已登记独立 Reviews**（截至本轮查询），不能继承 #27 的 NO BLOCKING FINDINGS 为 #28 自己的 PASS；#27 最新 HEAD 已经接受独立复核、但仍 Draft/未合并。
- 从最新产品/架构与旧生命周期文档回收决定和重要遗留风险，标明早期 10/08 C00/C01 和 10/10 七玄门 Q0 是**历史事实，不是当前执行顺序**。
- 创建 G07 现行总计划、实际玩家用例、可执行 W1 输入与 Gate，并重新接线项目 docs 导航/状态。
- **无新增游戏代码/素材、没有审美/发行 GO**；当前还要由独立 Reviewer 核实 G07 文档 PR 的准确性，才能认定正式架构治理门禁关。

**W0 Gate**：冷启动 Codex 仅凭仓库文档可知道下一步做什么、从哪个精确 commit 开始、什么不能做、怎样证明真能玩、哪几个 PR 不能自行合并。**本 Gate 为文档内部准备完成，不等于文件已经合并为 main 现行事实。**

## 3. W1 — 原生 RPG 的第一段完整玩家旅程（下一项工程）

### 3.0 W1 当前执行与验收门

**最新执行更新（2026-10-18）**：PR #28 exact `8dcc9f55fb858d305e4d5acbd443692d3c7504f7` 与 PR #29 exact `136310dbbfbc5f0f5a70c74f59d0b3276adb88fe` 均已获得独立 NO BLOCKING FINDINGS，源门禁已放行；PR #30 从审查后的源码基线实施。旧的 #28 Review 未完成阻断措辞已被当前 kickoff 和当前 HEAD Review 事实替代。

- **W1 工程实现**：正常 title → 原生 Playground/玩家/敌人 → 区域剧情触发 → 原 NPS Stage → 同一 SaveFileManager 事务奖励 → 地图 HUD → 原生存档 Continue。设计与操作见 [tiny design note](W1-Design-Note.md) 和 [操作说明](W1-Player-Guide.md)。
- **自动验证**：Godot 4.7.2 运行 201 项既有及新增断言，全部 PASS；包括空奖励/旧 COMMITTED 反例、作者事件真实效果、存档写入失败保护、成功保存→标题→Continue、存档读写/崩溃恢复、原 RPG 输入和 W1 章节路线。`committed_event_count` 验证契约、回执、必需检查点、业务效果和绑定任务完成事实，不依赖玩家当前持有奖励。
- **仍未放行 W1 完成**：Windows GUI 证据仅确认 title 菜单；桌面工具对游戏窗口抓取两次超时，未完成人工键鼠全程通关。Owner 试玩与 PR #30 exact-head 独立 Review 均待完成。自动测试不能替代人工 GUI 和 Owner Gate，不得进入 W2 或宣称产品 GO。
- **打包状态**：无 `export_presets.cfg` 且未发现 Godot 4.7.2 导出模板，未产出 Windows 包。第三方 RPG sprites/tiles/font 商用权利仍待核实；故事与角色是临时非商用样例。

**输入**：G06 真实源必须从 #28 精确 HEAD 或其后经独立 Review 修订的 HEAD 出发；原始上游 Godot 4.7.2 的真正 Playground 场景、Player/Camera/Inventory、已有 NPS/Host Save；G07 [Spec](Spec.md)。不要用 G05 独立小原型替代母工程。

**应交付**：
1. 采用本项目**真实 Playground**/成熟 RPG 原始地图构造起点→空间探索→玩家直接交互 NPC/书信→短战斗或具真实失败/成功状态的小挑战→触发演出→自选回应→奖励/任务/物品 UI 反馈→继续移动/返回→存档退出再打开的**完整路径**。F8 仅作开发旁路，不是唯一触发机制；不得绕开实际游戏世界触发而称完成。
2. 现有 RPG 的原技能/攻击、碰撞、敌人和物品相关机制均必须优先**复用并具可观测表现**；若缺正式经验进阶与任务 UI，只为当前真实玩家反馈补薄的界面/逻辑，不造通用任务服务。输入手柄/键盘/按钮提示与窗口适配至少覆盖一个标准 Windows 窗口尺寸。
3. 复核 #28 源的技术质量及承接方式，确认已接受的可靠性修复继续有效；如果当前仓库 #28 因 Review 改动，则使用经核验的 updated exact HEAD，重新集成，不自行宣布 PR #28 通过。
4. 可运行项目+打包（可行时）+**真实 Windows GUI 游戏内截图/录屏**与操作步骤，保证玩家不是只看 headless logs。
5. 书信/音乐等媒体可暂复用 NPS 工程占位组件用于通路，**W1 合格仅代表玩家循环**；这些占位绝不作为 W2/W3 的艺术质量验收成果。

**W1 验收**：新玩家不看调试说明能找到交互目标；真实移动→战斗/挑战→世界触发→剧情检查/个人回应→世界回归→保存退出/重新进入；至少一次人为中断与存档异常回退；独立 Review 后 Owner 自己玩并评判是否真有游戏感。引擎启动、GUI 出现地图或 142 个自动测试 **均不足以替代整段操作**。

**拆分责任，可在同一个工程包内部有限并行**：World/Game Loop（原 RPG 场景与战斗）；Event/Host（已审定源/触发/反馈）；UI/QA（可见任务/奖励/保存/字幕/按键）；Integrator（统一版本、Windows 可运行交付/证据）。各组不同时改 Player/Save/Conductor 核心文件；冲突所有权明确交给 Integrator。

**W1 STOP 条件**：正式原创剧情/IP 选择、成人具体内容尺度、付费/资源来源阻断，或者必须重写成熟 RPG 引擎才可运行；遇到则留清晰决策项给 Owner，不将技术阻断转变成自研平台提案。

## 4. W2 — 多模态演出真正进入玩家旅程

**依赖**：W1 经真实体验审核，实际场景/角色/事件锚点稳定。
- 根据同一小章不同内容选择主导媒介：至少**可读/可查的书札或书法、角色近景与对白、声音主导段落、画格/分镜/动画的内部运动**，合适时短片/音乐+镜头叠加。
- 把书法/音乐/插画/动画视为**互不依赖的艺术能力**，各 Stage 只由共享生命周期接入，不把它们全收敛成背景图/字幕。
- 玩家可暂停、自选读画节奏、查/答/返回游戏；真实世界空间/人物身份跨媒介一致。
- 使用成熟 Godot Scenes/AnimationPlayer/Tween/Audio/经验证的视频工具/固定对白插件，遇到作者编辑效率问题按 G06-P5 已定阈值实测 Dialogic 等**替代**，不双栈、不自造 NLE。

**W2 Gate**：整章能真实玩过 3–4 类主导艺术媒介并返回 RPG；**独立 Owner 审看**是否让剧情表现丰富，不以几个贴图的存在代替作品完成。

## 5. W3 — AGI 真实内容制作及工程化作者工作流

**依赖**：W2 的艺术 cue/分镜和原创角色 identity 锚点。
- 真实调用经授权且可用的 AGI/制作工具生成或编辑插画、构图、字画、声音、音频、动画等，并与人工审校协同；按情节自由选风格，**禁止强制的三风格对照板**。
- 记录每个资产 ID、出处/许可/人工编辑、内容审核、中文原字稿/语音稿、人物一致性、压缩包大小与生产时间，不能将不明来源素材推到可商用分支；模型不可达时清楚标记阻断而非交付程序化占位。
- 产物全部进入离线 Godot 发行素材，不需实时模型连网或 AI key 观看。
- 创作效率实际观察不少于 3 类不同媒介作者任务，延续 G06-P5 约定调查阈值：2/3 人工 glue ≥25%，或重用同一媒介仍需 >30 分钟人工桥接，则对比成熟工具，不能优先自写新框架。

**W3 Gate**：作者/Owner 观看同一章对真实音画、中文、人物连续性和节奏做 GO/NO GO；授权已知、费用已知、离线打包，能按同样方法制作第二个素材单元而无大量核心代码更改。

## 6. W4 — NPC Agent 在真正游戏中的受限 AI-on/off

**依赖**：W1 具完整离线交互，W2/3 形成稳定角色/空间/演出媒体接口。
- 选择该原创短章中一个明确**成年**、身份/知识/性格/目标与已知事件明确的人物，建立角色知情数据及可验证反例；
- 无模型运行时全流程不缩水；在局部对话/表达节点手动选择 AI-on，用已有独立 Agent/Host 尝试有界多轮对话；
- 模型给出建议性角色语言/情绪变化但不写 Canon/Inventory/Quest，受限个人响应在 Host 授权后可持久；同场景体验 AI-on/off、加入延迟与错误兜底；
- 采集有意义的差异证据：会否越权、胡编未知、角色一致性、拒绝和玩家代入，延迟/费用/吞吐。真实预算/隐私/成人模型政策需先获 Owner 授权，未经授权可先离线模拟，但**模拟不能验收 AI-on**。

**W4 Gate**：Owner 亲自对比“真实可玩的离线版本”与“受控 NPC 版本”；确认/否决智能体的体验增益，而不是只证明 API 连通。

## 7. W5 — 纵切面完整体验和进入正式生产的 Gate

- Windows 可运行包、操作/恢复脚本、完整产品任务和 GUI/音频/编排、互动可用性与性能/无障碍、存档/异常恢复、实际权限/版权；
- Owner 亲自游戏体验报告：最有代入感的三段、最弱的三段、是否“像游戏而非 PPT”、什么时候 AI 真有价值；
- 独立 Review 重点查产品逻辑、Art/NPS/AI Host、数据一致性、包与版权；记录可重复制片/维护成本；
- 正式裁决 GO→G08 多章节/正式 RPG 玩法与规模化内容生产，或迭代当前剧本与媒介，或停止不成立的玩法方向。

## 8. 继续到 G08/G09 的路线不能留空

**G08 游戏完整化**：冻结正式长篇世界/角色/章节规划、核心 RPG 战斗/成长/任务/物品/社交模型、UI/UX、探索时空与章节回归；作者生产大量脚本/插画/音乐/音频/动画并保留每件作品的权利和素材 pipeline；可扩展的离线 NPC 基础行为与有限 Agent 插点、任务经济平衡、Windows 构建和自动/手动 Campaign 验收。

**G09 发行运维**：真实平台/目标地区/内容分级/隐私/商用 IP 清关、Windows 安装与更新、存档迁移、第三方插件与媒体运行、长时性能、玩家反馈、RC/发布审批、回滚和维护。Owner 没授权平台与付费渠道前不擅自发行。

## 9. 当前执行停止点

**W0 已建档；W1 具备明确可执行任务**。具体单次大粒度本地 Agent 指令见 [LocalCodex-Task.md](LocalCodex-Task.md)。等 W1 的 source/GUI/Owner Gate 完成，再进入 W2，不继续无限扩展 G06-P2b 的底层账本。每次更新本文件 W 状态和 [Implement](Implement.md) 证据，严禁只在对话里记“review完成”。
