> **历史 Program 快照（H，2026-10-31 归类）**：下文 2026-10-17～23 的“当前/最新/GO/立即执行/旧 PR Draft”只在原日期有效，**不再授予新批次、子 Agent、工作树或自动生产权限**。今日产品与 Owner 有效决定见 [CH0001–0010 SRS](../product/game-design/REQUIREMENTS.md)；本次任务/Claim/实际状态见 [项目 Context](../../governance/project-context.md)与实时 GitHub。内容保留作为历史方案或经审核的方法参考。

# G07–G08《凡人修仙传》超大粒度完整游戏生产 Campaign（2026-10-19）

> **LATEST OWNER UPDATE — 2026-10-20:** CH0099 playable story freeze and G08 gameplay-only [program](G08-Gameplay-First-Story-Freeze.md) now govern local Codex execution. A parallel future novel/game-content planning workflow **is not in the local task**, even if old campaign prose describes it as parallel; possible web-side execution requires independent future instructions. Do not launch Codex novel batch jobs.


> **CURRENT OWNER OVERRIDE — 2026-10-20:** The U0–U4 G07 plan below remains historical baseline, but next development **must NOT continue CH0100+ story**. The newer [G08 Gameplay-First Story-Freeze Campaign](G08-Gameplay-First-Story-Freeze.md) takes priority: keep source narrative at CH0001–CH0099, strengthen maps/exploration, enemy combat, cultivation, NPC interaction, visual/audio scenes, UI/Windows experience in large parallel packages; process later BOOK-FRM content into separate **NOT_IN_RUNTIME** batch Game Production Assets only. Preserve Host/Save/NPS boundaries and release/approval gates. If old instructions differ, newer G08 Owner decision wins.


> **最新 Owner 内容源决定：直接改编《凡人修仙传》，扮演韩立。** [原著与拆书数据源唯一契约](FRM-Source-of-Truth-and-Game-Adaptation.md) 优先于本文件旧“原创世界/原创角色/待定题材”措辞；本机 `D:\Dev\Repos\book-dissect\books\BOOK-FRM` 已确认有全本、章节、宏观资料。首轮以原著开篇/七玄门相关实证章节制作连续游戏章节；现有《霁雨渡》W1 是技术测试 fixture，不是正式游戏世界。**源章/人物/修为/时间线真实核验，原著改编权与素材发行权另外管理；仅限内部研究试玩，不代表可公开发行。**

> **LATEST OWNER EXECUTION DIRECTION / SUPERSEDES SERIAL W-GATES FOR DEVELOPMENT.** 产品目标与原有 Host、NPS、Godot 架构不变；**改变的是执行粒度和阶段放行规则**：不再逐个 W1→W2→W3→W4 等待 Owner 试玩或单项阶段 GO 后才编码。先大规模实现真正可玩的游戏，再对完整版本集中体验、修正和迭代。本文在独立 Draft PR 中，尚非 main 已合并事实；作为 Codex 执行输入需经一次独立规划 Review，但无需再次召开逐模块决策会。
>
> **精确源码基线（计划建档时）**：`kingwangking/ai-adult-game` PR #37 HEAD `09227b417a19153057f897c6c82ce970dd563003`，其 base 为 #30 `25ce991111cbdf6f3a8362dc893ba21e0c8d1408`；该堆栈及 #28–#36 均应视作 Draft/未合并候选，启动前查实时 HEAD。#37 完成了实际 Windows 操作链路，28/28 W1 回归；新 HEAD 独立源码 Review 已书面记录 NO BLOCKING SOURCE FINDINGS，但未宣称艺术品质、产品 GO、商用授权。PR #31 的旧并行方案是历史起点，**本方案覆盖其“后续 W 正式实现只能 PREP”的串行限制**。
>
> [完整冷启动任务](../execution/g07-mega-implementation/LocalCodex-Task.md) · [大粒度 Wave/分工](../execution/g07-mega-implementation/Plan.md) · [证据与现状](../execution/g07-mega-implementation/Implement.md)

## 0. 执行原则：整体架构稳住，产品先长大

- **先实现后修改**：首次大规模实现以《凡人修仙传》原文章节为剧情/人物/世界基线，允许临时、非最终的游戏改编设计、素材/数值；在可玩集成包里不断替换和改进。不得以“没选最终画风、内容质量未裁决”为由停止地图、战斗、剧情、NPC、导演系统等模块开发。
- **大功能包并行**：按完整玩家功能域划分，而不是每个 UI、按钮、脚本一个 PR。Agent 只在真实共享接口、资源或 Windows GUI 争用时同步；实现和局部回归可以持续前行。
- **架构红线少而硬**：沿用 Godot 4 RPG 主工程、原 `SaveFileManager`/`DataManager`、原 Player/Inventory/Health、NPS Stage+Conductor、Host 奖励/Canon 唯一权威和可选 Agent Adapter。不能创建第二套存档、事件权威、游戏引擎、通用 Agent 平台或同功能重复插件。
- **独立 Review 是异步质量保障，不是每一小步的生产停止按钮**：各大包完成即提交 Draft PR 供独立 Review，未合并功能线可继续做自身的下一子功能；Integrator 只将来源清楚、测试充分且已复核的候选纳入统一预览分支，阻断级架构/数据问题优先解决。**不自动合并 GitHub main**。
- **Owner 只在真正重要的地方判断**：重大产品方向改变、付费模型/API/素材供应商、第三方/商业 IP、成人内容合规/年龄资格、资源再分发、公开发行和最终产品 RC。**不再要求对每个 8–15 分钟占位场景单独审美 GO 才允许其他模块开发**。整包体验评估集中在可玩候选形成后。
- **实测优先于仪式**：Godot 自动检查、真实 Windows GUI 和存档验证必须有；文档数量/Review 数量/测试累计数不当作“游戏好玩”的证明。允许新玩法形成后的迭代返工。

## 1. 不可改变的产品目标和本轮完整交付靶面

玩家直接扮演《凡人修仙传》的韩立，在原著世界及其可验证的时代阶段中，在离线 Godot 2D RPG 中自由探索、战斗成长、获得物品/任务、从一个连通区域/章节进入下一个；由真实世界人物/事件触发书法、画面、音乐、漫画、动效/镜头等**由叙事需要主导的多媒介作品**，玩家能参与、选择、跳过、返回世界并保存恢复。Canon 主线由作者/Host 决定；Exploration/个人经历与成年 NPC 的关系、私人记忆和态度可因玩家行动变化，但不反向篡改固定主线。可关闭的运行时 Character Agent 在明确授权时增强角色，而**无联网/无 API key/无 Agent 仍应完整玩通**。成人向题材及成年 NPC 关系体验是目标组成部分，具体表现/平台条款与素材须独立合规确认，不因技术原型使用中性样例而取消此定位。

**U1 大粒度目标是“可完整游玩的一小段游戏”，非小实验**。可按工程暂定靶面实现**至少两个根据《凡人修仙传》连续原著情节改编的游戏章节、三个可探索且能往返的区域、若干有意义的遭遇/支线/成长/装备、至少三位按所选原著时间点确定身份、认知/行动与实际年龄的 NPC、两段区别明显且与操作关联的多模态故事演出、完整保存/Continue/回放/AI-off**。数量只用于防止团队再次交付“1 敌人+25XP+1 物品”的伪完整游戏；Codex 可根据真实工作量调整具体数量，但不能将每个子系统降成互不相连的 Demo。目标演示时长可先按约 30–60 分钟制作量估算，不作为必须拖延到时长达标的硬门禁。后续 U2/U3 推进到可反复试玩的 G08 前期产品。

**本 Campaign 完成时至少交付：**真实 Windows 候选包；上述双章/连通探索与 RPG 成长；固定主线与可变个人进展互不越权；能欣赏且可暂停/跳过/恢复的实际离线多媒介演出；经 BOOK-FRM 原文章节定位、改编标记及资源权利标记的可替换内容；可靠 Save/Continue/崩溃保护；玩家无需读技术文档就能操作的菜单/HUD/设置/指引；角色 AI-off 完整路径；一条可选的受限 Agent-on 集成候选及可测替身（真实提供商开启另有明确外部授权）；可复现 GUI 与自动化证据；已知艺术/许可/发行差距清单。

## 2. 当前架构判断：可以大规模扩展，不重画骨架

**内容来源属于架构输入而不是新 Runtime**：原著真相唯一依据是 `book-dissect/books/BOOK-FRM`；由 D lane 按实际章节建立 `source_chapter_ids → game_chapter_id/event_id/npc_id/map_id`，A/B/C/E/F 只消费定位后的短 Source Packet，不自造另一套开篇、韩立身份或七玄门时间线。小说章与游戏章是不同 ID，不要求预拆完全书再编游戏。详细见 [内容来源契约](FRM-Source-of-Truth-and-Game-Adaptation.md)。

| 层 | 单一职责与已有复用 | 允许的新增 |
| --- | --- | --- |
| Godot RPG Host | `stesproject/godot-2d-topdown-template` 的人物、战斗输入、Health、地图、场景切换、背包、存档是运行时底盘；本仓库 `apps/rpg-godot` 为唯一 Game Host | 数据驱动的章节/地图、敌人行为、技能成长/装备、任务与可见 UI、工具化作者工作流 |
| Authoritative game/save | 原 `DataManager` / `SaveFileManager`、已有 `NPSApprovedEventCatalog`、`NPSGameplaySettlement` 和 `NPSOutcomeLedger` 负责世界事实/奖励、事件合法提交、恢复与重复抑制 | 给新增章节/任务/探索状态补白名单和必要持久字段；先经过迁移及失败回滚测试 |
| NPS 表演 | `NPSStage` + `NPSConductor` 生命周期/语义检查点；原 letter/music/comic/motion/choice 例子是扩展起点 | 各媒体独立 Scene 与 Cue/manifest/本地 fallback；真内容取代“解释架构”的占位文字；**Conductor 不写媒体类型 switch** |
| Canon / Explore | 作者定稿事件链与可变个人状态区分；NPC/Agent 不拥有新的世界权威 | 跨章节的临时探索重置规则、个人关系/已知线索/有来源记忆；不写回核心剧情、战斗数值/经济 |
| 可选 Agent | Host → 有界角色身份/可观察知识/局部工具 → 可替换 provider；模型返回仅为语言或待 Host 校验的建议 | AI-off 稳定，离线 stub/受限适配可先实现；真实 API/live/费用须权限/政策明确许可 |
| Build/QA | Godot 4.7.2 Windows 标准版 Debug 导出 + Mono headless 测试、隔离 `user://`、真实 GUI 证据 | 全量回归矩阵修正、集成包一键启动、资源/许可证清单、运行时日志及存档版本回归 |

**必须在 U0 确认的三处架构问题：**（1）可跨地图/章节且不回到裸模板 Playground 的入口与状态机；（2）原 `SaveFileManager` 加入任务/关系/探索/装备字段后向前兼容及持久回执关系；（3）NPS 目前真实 GDScript Stage API 与设计 `StageContract.md` 不完全相同，新增 Stage 只薄适配，不另建 DSL/播放器。若实装揭示核心边界错误，可对边界最小修正并写 ADR；不因外围美术/关卡变化重新设计整体架构。

**#37 已知项顺带硬化**：敌人资源缺失时 `_enemy_defeated()` 不得 fail-open 放行剧情（F-G07-37-03）；W1 测试现为 `--scene ...w1_chapter_flow_runner.tscn`，历史矩阵须更新并全量复跑（F-G07-37-04）。这些放在持续生产中的工程线解决，**不是等待启动大项目的人工阻断**。

## 3. 成熟源码对照，先组合再最小自研

| 系统 / 成熟来源 | 现成价值 | 本项目取舍与责任 |
| --- | --- | --- |
| [Top-Down Template](https://github.com/stesproject/godot-2d-topdown-template) | 原版已有 controller、Health、state machine、interaction、Inventory、Save/Load、scenes transition | **直接复用仓库已落地副本**。保留 Host/Save 单一权威；删除/替换模板演示路径要在章节内完成，避免裸地图切换 |
| [ARPG Kit](https://github.com/ClarkWain/godot-arpg-kit) | Godot 4 GDScript components，战斗、Stats、status、skills、items、装备/掉落、quest 的可拆选 Resource + tests | **选定缺口时只借鉴/移植最小模块**，通过兼容性与 license 验证；不能整包复制覆盖当前 RPG 数据模型。对比具体 Stats/Equipment/Combat 的 adapter 成本 |
| [Godot Dialogue Manager](https://github.com/nathanhoad/godot_dialogue_manager) | 已集成的非线性 Dialogue、条件/分支、Editor/Runtime | **保留已 pin 的插件版本**，不因新版本存在就盲升；调查插件的 editor theme `Nil * float` 错误及实际运行兼容性 |
| [QuestSystem](https://github.com/shomykohai/quest-system) | Godot Resource quest、事件/状态、序列化/本地化 | 只作**成熟对照候选**，已有 `quest_state`/Host 权威不能被其替换；先证明玩家任务日志/多章条件有哪些具体缺口 |
| Godot 自带 Scenes / Resources / TileMap / AnimationPlayer / Tween / AudioStreamPlayer / VideoStreamPlayer | 可视编辑、资源导入和多样媒介原生生命周期 | 优先 Scene/Resource/Animation 组合；媒体特有组件放在 Stage 内，不造 NLE、通用编辑器或全类型序列化框架 |
| 现有 `ai-character-runtime`、成熟角色 Harness/对话方案 | 可参考有界上下文、身份、测试、可替换模型的思路 | **不是默认子系统依赖**；先从游戏中的单 NPC 实际交互倒推最小 Adapter，可通过离线 stub 模拟超时/拒绝；不复用另一套世界/存档 |

公开参考的版本、API、license、资产许可需在本地代码审计时锁定 commit/tag 并形成 `reuse-decision`，尤其**源码 MIT 不自动授予随源码附带的每张图/字/音乐的商用权**。对比结果可选四种：直接用、组合、薄适配、最小自研；不可只列名称不看源码/实际引擎版本。

## 4. 超大功能包：单包要能形成玩家可见完整能力

### A — RPG World & Progression（主游戏大包）
- 根据 BOOK-FRM 证据构造的韩立早期原著路线、双章以上地图往返；起点/任务引导/完成/下一章自然衔接，允许临时探索与回主线；不能继承模板出口使玩家进入裸 Playground。
- 真实玩家控制、碰撞、交互、多个敌人/行为/技能或战斗变化，角色生命/失败/恢复、装备/物品、经验/等级/成长及掉落的可见 UI；基础任务/支线及章节转换。
- 数据驱动内容是为了**低成本添加下一个区域/敌人/任务**，不是预建通用 MMO 规则引擎。留有调难度的参数。关闭 AI 不影响玩家完整通关。
- **完成指标**：至少一次进入第二章、跨地图往返、任务接受/完成/奖励、装备/成长影响实际玩法、失败恢复和重启读档；完整包 GUI 可操作。

### B — NPS / 多媒介演出大包
- 基于真实 NPS `Stage` / `Conductor` 和 B0 探针，制作**跨两个关键事件**的导演谱、Stage Scene、语义 checkpoint、pause/resume/skip/fallback/replay，和回地图时清理声音/焦点/输入。
- 至少体现**文本/书法、声音主导、可检查画面、角色近景或真实动效**之间的美学差异；按剧情挑主导媒介，不为占位配额做 5 个按钮页。媒体导入/压缩/字幕/减少动态/音量/可访问性与真实 GUI 验证一同进行。
- 支持作者保留原稿、cue、角色/地点身份锚点和可替换资源 manifest。最终高质量图片/音轨/动画是持续替换目标；许可未知时只用明确允许内部测试的素材并标 `INTERNAL_ONLY`。
- **完成指标**：世界里触发两段不同演出并回归原状态；玩家可以检查/选择/跳过/中断，错误素材有可理解本地 fallback；不重复结算。

### C — Characters / Canon–Explore / Offline Interaction（角色大包）
- 为多位**真实原著人物（其所处原著时间点/年龄先核实）**做身份、动机、知识来源和未知范围、基础对白/角色表现、私人关系与可持久的探索经历；每位人物对同一问题的离线行为或文本至少显著不同。
- 固定故事 Canon 与可变 Explore 独立持久；主角离开章节探索、恢复或开启下一章不会用私人态度冲掉主线事实；NPC 关系不暗改 XP/装备/阵营/主线结局。
- NPC 能拒绝/有自己的意愿；原著未成年人阶段只做普通社交/修炼/剧情，成年 NPC 关系产品目标在人物确已成年、同意与政策确认后保留，但**正式亲密/露骨内容、涉及第三方人物或模型策略的素材生产**须先具具体许可、成年人资格、同意边界及渠道政策；可先用中性内容完成所有软件功能。
- **完成指标**：多角色真实可交谈、独立经历/偏好可保存、跨章节策略可验证、AI-off 必须完整可玩。

### D — Content Production & Authoring（制片生产大包）
- 基于 `BOOK-FRM` 实证原著章节制作两章剧情/Beat/Cue/角色/地点/字幕/素材 manifest 和制作清单；Godot 资源导入+可重跑 QA/预览、资源 hash/来源/许可/修订/成本/回退与不同媒介对齐。
- **先利用现有成熟工具与作者工作流**，只有遇到真实重复胶水成本才做批处理脚本；不做另一个编辑器/生成平台。授权范围内尽可能做**真正有可观赏性的内部原型内容**，同时维护媒体源文件/人工修订。不能把纯几何占位冒充正式 AI 绘画。
- API/商业 AI/外包/新素材采购超出已授权范围时独立标 `EXTERNAL_APPROVAL_REQUIRED`，**只阻断该素材生产动作，不阻断其余功能**；可继续用经许可内部样本推进工程。
- **完成指标**：第二次新增一段人物/演出/任务主要通过内容和资源配置完成，核心源码无需重写，资源断链能被检查。

### E — Optional Character Agent（有界智能大包）
- 在 C 的一个真实角色/地点里实现 **Host-scoped observation → provider adapter → typed reply/proposal → read-only/Host-authorized effect → UI/optional memory** 的完整可替换连接；身份/知识/局部态度和当前故事时间一致，越权/未来知识/错 NPC/过期回复拒绝。
- AI-off 是真实游戏的默认/断网回退；先把离线 fake provider、超时、错误、取消、旧响应、预算/次数拒绝、隐私日志最小化写入自动/GUI 测试。用户明确开启且 provider/成人政策/费用和数据规则获审批后，才进行 real AI-on 人物对照。
- **完成指标**：离线版本与 Agent 模拟模式可演示；真实模型未获授权则清晰标 `LIVE NOT TESTED`，不得伪装已实现活人级角色体验。不创建第二套 Canon/Save/通用 Agent Runtime。

### F — Product UI / QA / Windows Runtime（玩家体验与集成大包）
- 可发现的主菜单、地图/HUD、任务记录、背包/装备/人物状态、交互提示、章节/个人关系、字幕/音效/显示设置、操作教学、暂停/返回；让玩家不用读开发日志就能完成双章。
- Windows 持续构建、干净 profile、一键启动、`user://` 安全隔离、存档升级/错误恢复、真实玩家 GUI 验证与性能/音频/失焦/中断；资源导入 UID/插件告警逐项追踪。原来的 15-test/201 记录属历史版本，本 HEAD 需修订 W1 `--scene` 入口后重跑跨系统矩阵。
- **完成指标**：统一 Windows 预览包中完成从新游戏到两章故事、战斗、不同 NPC、演出、成长、保存进程重启的真实长流程，主要错误可复现/定位。发行素材权利和渠道仍独立于技术可玩性。

## 5. 共享接口和写权限：只冻结关键边界

**唯一 Integrator** 管理共享 `project.godot`、Autoload、`SaveFileManager.gd` / `DataManager.gd`、NPS Conductor/Ledger、主菜单、全局 `docs/status/current-state.md`、跨地图/跨章节路由；分工作者用 feature branch + 隔离 worktree，不争抢这些路径。需要改共享核心时先发最薄 `interface change request` 给 Integrator，Integrator 在统一树实现或授予短期独占窗口；**禁止各 lane 同时自造第二套 Event/Save**。测试 profile、Godot `.godot` cache、包输出、Windows GUI 会话分别隔离；GUI 一个操作会话独占，但不会因此停止所有 headless/内容工作。

**跨包最小接口草案，实施时绑定真实 GDScript：**
- `ChapterId/MapId/QuestId/EventId/NpcId` 稳定且全局不冲突，章节转场由 Host 确认和保存；场景/资源位置不得作为唯一游戏业务身份。
- `Quest/Inventory/XP/Equipment` 变动经原 Host game actions；UI 仅读快照/信号，不双向直接篡改 Save。
- `NPS` 用作者批准 `event_id + activation_id + stage scenes + declared checkpoints`，旧 completion/skip/replay 保留现有回执语义；所有新媒体不得凭“播放结束”提交奖励。
- `Explore` 每 NPC 的私有已知与关系受 schema/white-list/数据所有权限制，章节迁移单独定义持久与重置字段；无权写固定 Canon。
- `Agent` 提供只读 role-limited context 和待展示的自然语言/经 Host 二次裁决的 proposal；旧 token、错世界/错角色/过期回答全部丢弃，Secret 不入存档。
- `Media` 指向离线可引用的 Godot 资源及作者 manifest ID，失败/不可用时可静态/字幕回退，不依赖 API 实时生成。

这不是要求现在实现统一 `IWorldEverythingService`；先从两章贯通中形成稳定的真实接口，再抽取必要共享部分。

## 6. 交付节奏：Wave 并行，不逐 W 阶段停工

**U0 — 极速基线/复用/集成契约（一次，短且必须）**：首先只读检查 `BOOK-FRM` 全文/真实章边界/宏观资料的完成状态，产出已证实的开篇/七玄门 `Source Packet`（章节、人物、地点、事件、时点、改编映射）作为六线共同输入，不能把小说原文提交游戏仓库。pin 当前所有 PR、核对 branch/base/head；用 #37 修复后的源建立单一集成候选树和共享路径 map；落实 `F-G07-37-03` 异常 fail-closed、`F-G07-37-04` 测试入口；审查成熟源码/许可证、资源/存档版本，生成各 lane 自足的任务 brief。这是启动大规模功能生产的配置步骤，不是数周架构重构。

**U1 — 超大功能生产（六线并行）**：A 游戏本体、B 演出、C 角色、D 制片、E Agent、F UI/QA 同时进入完整功能包实现。单 Agent 优先交付一个可测完整子功能串，而非几十个杂散 PR。受机器容量约束可先 4 个执行 Agent 并发，后续 Wave 换槽而不是牺牲容量。每条线可以持续编写下个功能，不必等前一条 Owner 产品裁决。Integrate 以每批可运行事实推进。

**U2 — 集成/补洞**：Integrator 接线 A+B+C+D+F，必要时 E 的无 live stub；可自动/手动进行多地图+双章+NPC+演出+Save/Continue 演练；集中修复接口/存档/分屏/音频/资源问题。功能包独立审查与整合 Review 可与其他工作线继续生产并行；每次集成都固定输入 SHA、受影响测试与 build。

**U3 — 一次完整高密度玩家体验和集中修订**：真实 Windows 长流程试玩之后，由 Owner **一次性提出主要体验问题、缺失内容和质量方向**；Codex 按成组问题连贯修正而不是每个截图请示。可进行多轮“大改 → 试玩 → 再改”，不是回到微步。需真实媒体/美术的审美替换优先于样例重复添量。

**U4 — 后续产品扩容与发行就绪（独立大包）**：功能完整证明后扩大章节/内容量、长期世界、AI-on 人物体验、稳定性/平衡/本地化/高质素材与打包，进入 G08/G09；公开分发、付费、敏感素材和合规仍有明确 Owner Gate。

**唯一需要主动停下所有相关 lane 的硬问题**：核心权威/Save 会重复发奖或错账、跨章节数据损坏/越权、版权或不可逆用户数据风险、共享结构无法组合导致大面积返工。小 UI、占位剧情审美、敌人难度、素材未定则标限制继续生产。

## 7. 可验收但不绑死审美的整包质量标准

1. **Function Complete**：真实操作两章连通的 RPG（不是场景列表）：地图探索/战斗/掉落成长/任务/交互/多人物/多媒介演出/保存恢复；玩家可完成固定剧情，同时私有 Explore 选择可见，AI-off 完整。
2. **Host Integrity**：重复 Event/掉帧/断电/写盘失败/从错章节 Continue 不允许重复奖励、错误 Canon、静默丢失角色存档；新增敌人/素材失败不能直接跳过任务门槛。
3. **NPS Integrity**：媒体 pause/resume/skip、迟到回调、背景音残留、fallback/焦点/字幕、完成和 Host 持久提交分离，离线可看。
4. **Agent Isolation**：无密钥/超限/禁用/过期情况下游戏照玩；模拟适配全链路、live 状态只按实际；模型不能改 Host 任务/Canon。
5. **Windows Reality**：重跑更新后的全量 Godot 回归；至少一次真机长流程、新存档/旧存档/干净 profile、Windows export/start、性能/音频/中文检查；不拿截图标题或人工改 HP 当成功。
6. **Source/Artifact Traceability**：输入源 PR/HEAD/分支、许可证/素材来源/花费、各 lane PR、Integrate HEAD、可运行 EXE hash、失败列表均能在仓库恢复。
7. **Owner Product Review**：是集中审查整包“是否值得玩、内容/人物/节奏/艺术何处弱”，不是微型样例 W1 的等待门槛。可裁决继续迭代，而非每轮只能 GO/NO-GO。

## 8. 立刻执行与仓库事实策略

**当前生产内容源：** [《凡人修仙传》 BOOK-FRM Source Contract](FRM-Source-of-Truth-and-Game-Adaptation.md)。它是本次 Owner 2026-10-19 最新内容决定；任何旧“原著仅研究参考/正式原创题材待定”的句子都是历史，不是当前 Codex 生产指令。

完整大包拆解及并行/依赖在 [Plan](../execution/g07-mega-implementation/Plan.md)；本地 Codex 不依赖聊天的短任务入口在 [LocalCodex-Task](../execution/g07-mega-implementation/LocalCodex-Task.md)。

当前所有数据/源码均处于多层 Draft PR 候选；新大包分支从 #37 精确 HEAD 开始，**不默认其他未合并 PR #31–#36 已经出现在本树**。要使用其附属文件/测试时 pin 目标 SHA、显式 cherry-pick/port 或独立读取，不能以合并事实作依据。旧 `AGENTS.md`、G07-W1 顺序 Gate 只是当时的 Owner 规划快照；本文件的 **2026-10-19 最新 Owner 超大粒度执行指令**对“先等 W1 审美 GO 再开 W2”优先。未合并的本计划仍需在 GitHub 中独立 Review 后作为正式权威启动；一旦有源 HEAD 变化以新的 kickoff pin 为准。

**一句话任务：在已验证的 Godot/Host/NPS 骨架上，同时长出世界/战斗/成长、两个可玩章节、多模态剧情、真人物与可选智能、制片素材流和完整 Windows 体验；先做到一整个可玩版本，再集中迭代。**
