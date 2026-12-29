> **历史执行工作单（H，2026-10-31 归类）**：本文的旧 START/LocalCodex/Plan/Kickoff 只反映当时授权与来源，不是当前可执行的指令。**不得据此启动旧 G07/G08 Wave、Campaign 子 Agent、Worktree 或暂停中的美术/定时任务**。今日任务需先核 [项目 Context](../../../governance/project-context.md)→[已认可 SRS/范围](../../product/game-design/REQUIREMENTS.md)→当前 Owner 指令及 Issue/PR/Claim；旧证据不自动适用于新的游戏包。

# G07–G08《凡人修仙传》超大粒度 Wave 执行包 / Plan

> **OWNER CORRECTION — 2026-10-20:** For new local execution follow [G08 Gameplay-only Plan](../g08-gameplay-first/Plan.md). No CH0100+ game story; **no novel preproduction Lane assigned to local Codex**. Any earlier combined "gameplay + future-book batch processing" task is superseded and retained only as historical planning. Novel asset preparation may be independently directed later, possibly on web, with separate scheduling and prompts.


> **LATEST OWNER DIRECTION — 2026-10-20:** This is the original G07–G08 storyline expansion plan and completed history. **The current next execution is [G08 Gameplay-First Wave Plan](../g08-gameplay-first/Plan.md): freeze playable story at CH0099, improve game experience now; process future novel CH0100+ in a separate preproduction batch lane only (NOT_IN_RUNTIME).** Do not start more game chapters using the older U4 expansion language. No automatic merge/rights/GUI approval is implied.


> **内容源最新冻结**：`D:\Dev\Repos\book-dissect\books\BOOK-FRM` 为《凡人修仙传》的真实原文章节/宏观拆书资料，目标扮演韩立，从原著开篇及七玄门相关连续情节制作至少两个游戏章节。**先核验章节锚点、人物时点与来源**，再按本 Plan 六线大粒度执行。详见 [FRM 原著源契约](../../program/FRM-Source-of-Truth-and-Game-Adaptation.md)。旧《霁雨渡》是 W1 技术 fixture，不能直接作为正式剧情生产。原文不进游戏仓库。

> 最新 Owner 指令：按完整游戏实现、并行大包、一次集成和整体体验循环推进；**不再按 W1→W2→W3→W4 单项 Owner GO 串行生产**。以 [Mega Program](../../program/G07-Mega-Implementation-Program.md) 为总体职责和约束。每个 Wave 的内部步骤由 Codex/Integrator 自主完成；只在一整个候选交付、重大风险或外部付费/发行授权处征询 Owner。

## A. U0 真实源码基线和复用（应快速完成，不是再造架构）

1. Live fetch GitHub：#28–#37 的 HEAD、review、draft/merged、base 关系；尤其 #37 `09227b417a19153057f897c6c82ce970dd563003` 是当前已可正常玩通的主源码，#31–#36 的 R1 文档在不同的 Draft 分支中，不假定在同一树。Plan branch 以 #37 exact HEAD 为基。原本通过的 #37 新源码 Reviewer 未发现阻断；Owner 产品 GO 尚未做，不阻止并行编码。
2. **Book Source Audit / Source Packet**：首先只读扫描 `D:\Dev\Repos\book-dissect\books\BOOK-FRM` 的 `README.md`、`manifest.json`、`01_source/chapter_boundaries.json`、`02_chapters/`、`03_source_packs/`、`07_models/macro_atlas/`、`08_research/characters/`。确定韩立开篇/七玄门的**确切 CH 索引与范围**，逐条核对人物/地图/势力/年龄阶段/战斗/修炼/事件顺序，建立 `Source-Packet.md` + `Source-Game-Mapping.md`（相对源路径+章节 ID，不复制原文）。不得从记忆填充未经核对的人物/物件。D lane 负责首包，其他线以该首包作为内容同步点，不等全书逐章抽取。
3. 扫描真实 `apps/rpg-godot` RPG/Host/Save/NPS 入口、资源/UID、现有数据层与相关 Review P2。先提交最小集成契约和 source/owner table；不大量先行修改 global APIs。
4. 最先修 **F-G07-37-03 fail-open**：敌人 Scene/HealthController 缺失或无效时拒绝战斗门槛完成，不能无敌人直接进入作者剧情；保留已正常完成 Quest 的 replay 逻辑。用资源失败负例验收。
5. 更新回归测试运行器：新 W1 `--scene res://tests/nps/w1_chapter_flow_runner.tscn`，补旧脚本矩阵；新的 28 项和原 201 历史数不相加冒充新 total。Godot 4.7.2 editor import → source tests → Windows Debug package，隔离缓存/存档。
6. 查成熟源码的**实际版本/tag/文件路径**并写 `Reuse-Decisions.md`：Top-Down Template、ARPG Kit（按 Stats/Items/Quest/Combat 抽取能力）、Dialogue Manager、QuestSystem 与 Godot 原生媒体组件。逐个明确 adopt/adapt/reject；源许可与项目美术/音频使用权分开判断。
7. Owner 已授权普通工程和非付费内部演示迭代，不用回问每条战斗数值/占位剧本；禁止未经授权付费 API、采购、第三方商业 IP、敏感内容素材外发或分发。

**U0 Exit**：Integrator 输出 `Source-Pins.md` + `Reuse-Decisions.md` + `Interfaces.md`/最小共享约定、各 lane owned paths、可运行基线及快速负例；必要时以一个小 bootstrap PR 关闭阻断，然后立即进入 U1，不在此设人工审美 Gate。

## B. U1 六条大功能包并行开工（按 4 个并发槽滚动调度）

| Lane / PR | 真实可玩交付 | 独占资源/主要目录 | 接口/依赖 |
| --- | --- | --- | --- |
| **A 世界/成长** | 至少双章、地图互通、真实战斗变化/成长/装备/掉落、任务/支线、跨章 Save/Continue，玩家从菜单自然进入；必须依 `BOOK-FRM` 实证开篇/七玄门段落改编，原著章节锚点不可缺，已存在 W1 样例只作回归 | `scenes/levels/`、`entities/`、章节专属 `scripts/`、独立 `resources/gameplay` | 必须从 #37 源演化；全局 Host 共享修改由 I 独占 |
| **B 演出/NPS** | 两段故事事件的真正多模态舞台：可检查手札/可听声音/可操作分镜/角色近景/动效；pause/skip/abort/fallback/replay、字幕音量与回地图 | `scenes/nps/` 媒体独立 Scene，`scripts/nps/stages/`、导演 Cue/媒介测试 | 只依赖稳定 Author Event ID 和真实 Stage API；不得修改 Host/Conductor 业务权威 |
| **C 成年角色/Explore** | 来自所选《凡人修仙传》原文章节的真实人物及其当时年龄/身份/认知差异；成年性内容只允许确认成年且满足同意/政策的角色；基础对话与态度，私有探索记忆和跨章可继承/应重置状态，离线仍可玩 | `content/characters/`、`dialogues/`、`scripts/characters/`、角色专属 tests | 持久字段由 I 统一在原 Save schema 内接入；个人关系不能修改 Canon/战斗经济 |
| **D 内容制片/资源** | 基于 `BOOK-FRM` 的开篇双章 Source Packet → Beat/Cue、原著人物/地点/时点锚点、可替换图音文动效、Asset Manifest、预览/导入/来源/许可/版本/回退/成本；经允许的高质内部样本 | `content/`、`assets/`（以当前实际目录为准，不强建空骨架）、`tools/content` | 从 A/B/C 的内容需求采集接口；禁止未授权付费/外发、未清权素材不得标商业发行 |
| **E Agent 小集成** | 一个真实成年 NPC 的 scoped observation、明确 AI-off、离线 mock、超时/取消/旧回复/越权拒绝、记忆边界与可替换 provider 接口；live AI-on 暂为审批状态 | `scripts/agents/`、`tests/agents/`、NPC 可访问上下文夹具 | 不新造 world/save；不引入另仓库 Runtime 为必需依赖；真实模型调用须授权 |
| **F 产品/UI/QA** | 完整 HUD/任务日志/背包装备/成长/交互引导/字幕音量/暂停设置、资源诊断与 Godot Windows 包、隔离存档/连续 GUI 案例 | `scenes/ui/`、`scripts/ui/`、`tests/`、`tools/build`、证据目录 | 项目共享菜单和 `project.godot` 由 I 集成；真实 Windows GUI 同时只能一个操作者 |

**并发原则**：一位 Integrator + 最多 4 个 active Agent slots（`config.toml` 现有默认同类并发 4，只作为当地环境观察，不在计划内写死）；任务队列可含六条 lane，分功能完整包滚动切换。每个 lane 出**一个实质功能 Draft PR**，不按每个按钮/场景分 20 个 PR；必要时一个 lane 多波自我迭代。新 Agent 使用当前配置默认模型/思考等级，已有轮次不追溯重跑。

## C. 共享边界/并行 DAG

`Source-Pins / actual Host APIs` → A、B、C、D、E、F 开发可并行；
`A stable Chapter/Quest/Event IDs` + `B authored Beat/Cue` + `C character identities` → D finalized resources；
`A + B + C` → I authoritative Save/host compatibility + F GUI integration；
`C scoped read projection` + `I host-authority contract` → E agent integration；
`A+B+C+D+F (+E offline)` → U2 integrated Windows candidate；
`U2 playable candidate` → U3 Owner consolidated experience → large-batch refinements；
`U3 satisfying functionality/art goals` → U4 long-form expansion & separate release gates。

允许 Agent 在自己目录内使用 stub/adapters，必须显式标它是待接线候选；不能把 stub 状态写成正式已集成，也不能由 AI Stub 批准 Canon 或发奖。

### Shared source single-writer: Integrator

`apps/rpg-godot/project.godot`、`scripts/autoloads/{DataManager,Globals,SceneManager}.gd`、`scripts/SaveFileManager.gd`、`scripts/nps/{conductor,outcome_ledger,approved_event_catalog,gameplay_settlement}.gd`（以真实大小写及路径为准）、`scenes/menus/start_screen.tscn`、基础跨图换场 `Level`、`docs/status/current-state.md` 和全局接口文档只由 Integrator/短期委派的一名独占作者改。任务 lane 提交最小接口建议与测试，Integrator 在独占窗口一次性接线，避免五位 Agent 并发重写核心。

严禁将未合并 #31–#36 当成当前 #37 工作树上的既有源码；如复用 B0 Stage probe 或 E0 runbook，明确 cherry-pick/摘抄的 source SHA 和对应测试。每条分支锁定 source sha、独立 worktree、独立 Godot `.godot`、`APPDATA/LOCALAPPDATA/TEMP/TMP`、独立 `user://` 测试存档、文件 owner 和可复现命令。

## D. U1 完整包出站与 U2 集成准则（非微步停工）

每条 Lane PR 至少具备：所引用 `BOOK-FRM` 的 Source Packet/章节锚点（禁止复写全文）、源码 + 真实可操作用例 + 针对性负例 + headless/GUI 可重跑方式 + 设计上依赖的共享 ID / schema + 来源/素材许可状态。同步 Review 可异步进行，普通 P2/UI/style finding 由该 lane 连续修复；P0/P1 世界状态损坏、重复发奖、越权、无法正确跨图恢复则优先阻断其集成。

Integrator 每轮按 **Host Save+World → Character/Explore → Stage/NPS → actual media/assets → UI/QA → optional Agent** 的明确依赖顺序，在独立 candidate 分支实现必要 shared API、处理依赖冲突、跑“多章同一主角”长流程。每轮按实际 commit 建 `Integration Ledger`：lane PR/head/source, applied/held, test matrix, GUI artifacts, known issues。

**U2 集成必须真的执行**：
- New Game → 区域 A → 战斗/奖励 → 装备/技能成长 → 支线 → 任务日志 → 有多种媒介的 NPS → 成年 NPC 个人探索 → 路过世界切换 → 第二章不同敌人/任务 → SAVE → 关闭进程 → Continue 第二章 → 返回旧区域 → replay 不重复奖励。
- 一次攻击/丢包/缺敌人/错误 NPS asset/Save 失败 → 游戏以明确错误或本地 fallback 恢复，不直接完成事件或破坏旧存档。
- AI 完全关闭/无网络/无 key → 上述离线链路成立；启用本地 stub → 身份隔离、旧响应/越权/取消等负例成立。真实提供商/费用如未授权标 `LIVE NOT TESTED`。
- Windows Debug 构建/运行与中文/音乐/焦点/资源内存确认；完整测试矩阵重新运行，重要玩法真实键鼠验证，包 sha256 和存档完整性留证。

## E. U3 一次集中 Owner 试玩和大反馈迭代

交付 Owner 一个可直接双击运行的 Windows 可玩候选包及存档隔离说明。以**完整玩法内容**而不是 W1 8–15 分钟原型为判断对象；集中询问：探索/战斗是否让人愿意继续、章节因果是否清楚、NPC 是否有区别、哪一段艺术演出有价值、HUD/任务是否可用、是否愿意持续探索、AI-on 是否确有增益（若 live 授权实际测试）。一次收集主要问题后 Codex 批量处理，不每个 bug 和截图暂停征询。

Owner 并不需要对每个单独 NPC、地图、Stage 做 GO 才允许 U1/U2 继续。若暂时没有真人审美反馈，其他工程内容可继续推进，但不得将缺失的 Owner 体验标为通过。

## F. 立即启动的工期与停止规则

**内容校验门禁不是微审批**：Source Packet 由 Codex 对照 `BOOK-FRM` 逐批自动整理/抽样核查，内部可持续推进；只有重大 Canon 偏离、年龄/同意或版权风险需准确上报，不能静默创造另一部小说。公开发行/原著改编授权与内部开发分离。

- **不是日程估算**：目标以能力包和实际 PR/GUI 交付衡量；不中途无证据声称“X 天就能做完”。允许高并发和整包修复。
- **自动推进**：在 Owner 本次授权的工程边界内，U0→U1→U2 可由本地 Codex 持续自主执行；只在核心架构红线、涉及付费/版权/成人政策的具体外部行为、破坏性数据操作、公开发行和需要人手真实体验时征询。
- **代码质量**：只做保证整包可正确跑通和可维护所必需的薄抽象；不趁机换引擎、重写整套 RPG，亦不允许因包大而省略关键负例、存档迁移或真实 GUI 证据。
- **Git 安全**：PR 仍 Draft/Open；Review 后可有一个明确可运行集成候选，但不得自动 merge main；用户授权合并另做。状态/分支/文档必须与 exact commit 一致。

执行进度与当前源码证据见 [Implement](Implement.md)，单消息冷启动见 [LocalCodex-Task](LocalCodex-Task.md)。
