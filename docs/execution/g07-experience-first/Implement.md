# G07-W0 — 现状核对、执行基线和首包准备记录

> **W1 进展更新（2026-10-19）**：PR #30 exact HEAD `25ce991` 已包含此前 P1 存档失败和 P2 可变完成计数修复；原生回归 **201/201 PASS**。本日 Integrator 在隔离环境完成冷导入，生成并启动 Godot 4.7.2 Windows x86_64 技术 Debug 包，正常标题菜单可见。真实移动、战斗、剧情点击、存档重开和只读重播仍未由玩家操作；素材发行权利未清。PR #30 的当前源码备注仍标明产品验收开放；新证据 PR 的 exact-head Review 与 Owner 实际试玩待完成。**不宣称 W1 GO。** 详见 [2026-10-19 GUI/Export 证据](../g07-parallel-execution/evidence/r1/w1-gui-export-20261019/Integrator-W1-GUI-Export-20261019.md)。

> **PR #29 独立审查意见和精确 W1 Gate（2026-10-17）**： [#29 旧 HEAD `88ded11` 复核](https://github.com/kingwangking/ai-adult-game/pull/29#pullrequestreview-5557393928) 结论 **CHANGES REQUIRED**，P1 `F-G07-29-01`（W1 源代码依赖不足）+ P2 `F-G07-29-02`（冷启动文档导航矛盾）。#28 的 [旧 HEAD `468507a` Review](https://github.com/kingwangking/ai-adult-game/pull/28#pullrequestreview-5557324892) 为 **P1 `F-G06-28-01` OPEN/BLOCKING**；作者修复新 `8dcc9f5` 已跑 26 新 + 142 旧 = 168 native 检查，但尚无其独立新 HEAD Review 结论。**准许**在独立工作树开发 W1 世界地图、原生操作、挑战、脚本、演出呈现和 UI，临时展示型奖励测试必须醒目标 `NOT ACCEPTED / MOCK`。**阻断**正式 `mist_ferry_entrance` 非 F8 Host/Quest/XP/Inventory/NPC 契约接线认定、完整 W1 源码验收、GUI/Owner GO 及任何合并；需独立 Review 批准 #28 修复精确 HEAD 后 pin/rebase W1，执行 legacy empty-plan **不得 COMMITTED** 与 double-activation **不得两份结果**，再证明正确授权事件两检查点、一次写入各项奖励，普通 Save/Reload 无覆盖。

> **W0 后续状态更新（2026-10-17，优先级高于下方查询快照）：** [PR #28 原 HEAD `468507a` 独立 Review](https://github.com/kingwangking/ai-adult-game/pull/28#pullrequestreview-5557324892) 实际结论 **CHANGES REQUIRED**，P1 `F-G06-28-01`：正式批准故事可沿旧无奖励接口绕过强制检查与剧情奖励。作者侧已提交修复到新 HEAD `8dcc9f55fb858d305e4d5acbd443692d3c7504f7`；原生 Godot 新反例 26/26、旧回归 142/142，总计 168/168 PASS。**这不是新 HEAD 的独立 Review PASS，仍待 exact-head 复核**。G07-W1 可在隔离工作树准备开发，但不允许继承 #28 已审通过、合并或进入产品验收。下方“0 项 Reviews”是**W0 原查询时的历史事实**，不是最新状态。此 G07 文件需随之后的正式 Review 继续更新。

> 本文件是**已经实际执行的 W0 审计事实**，不是臆造的 W1 产品测试。核对时间：2026-10-17。状态 **W0 DOCUMENTATION/AUDIT PERFORMED**；G07 设计 PR 仍待独立 Review，不能标为 main 已集成。参阅 [Master Plan](../../program/G07-Experience-First-Master-Plan.md)、[Spec](Spec.md)、[Plan](Plan.md)。

## 1. 本次已经核对的远程 GitHub 事实

| 资源 | exact HEAD（W0 查询时） | 事实及用途 | 审查/合并状态 |
| --- | --- | --- | --- |
| [PR #24](https://github.com/kingwangking/ai-adult-game/pull/24) | 35ef431425d0987fe95137b76f850afe3bd5bda9 | 玩家主角章节 RPG、Godot 方向及多模态多美学演出为离线游戏核心 | Draft/Open/未合并 |
| [PR #26](https://github.com/kingwangking/ai-adult-game/pull/26) | dac8688e9317a870b6e3a1b244399cc3ff535388 | NPS 事件/导演/Stage/Host 交接架构，独立 Review 无阻断 | Draft/Open/未合并；架构 Review 不等于游戏功能通过 |
| [PR #27](https://github.com/kingwangking/ai-adult-game/pull/27) | 36bc2df57ad47a82c5b3bdc8120466ae434a1828 | Godot 原 RPG 中 NPS、四艺术舞台最小接入、原 DataManager Save/Host 持久回执，修复 Host 拒绝时假完成 | Draft/Open/未合并；最新 HEAD 已经通过对应独立 Review，仍有插件和媒体权利问题 |
| [PR #28](https://github.com/kingwangking/ai-adult-game/pull/28) | 468507a8b70208f8b9884aa3737c8ae8440cf3db | 单一原创事件触发 XP/背包物品/任务/NPC 私人应答的原始 SaveFileManager 业务结算试验 | **Draft/Open/未合并，W0 核对时独立 Review 列表为空（0 项）**；不能自动认为 P2b 已审查通过 |

**堆叠关系**：#24（main 基础）→ #26（基于 #24）→ #27（基于 #26）→ #28（基于 #27）；本 G07 Docs 分支基于 #28 exact HEAD，只为方便 Codex 直接获得正确的最新代码与文档，**并不意味着这些 Draft 已合入 main，或已获得本次 G07 Docs Review**。PR #22 Godot ADR 等历史未合并分支是技术选择来源，不得视为另外自动合并。

**主游戏基座**：原始 GitHub 开源项目 stesproject/godot-2d-topdown-template，pin ea95789514fe28532d4ed444bdd06a9d4cddad31，MIT 根许可证和 Dialogue Manager MIT 插件；上游 369 个 tracked 项中 368 个保留，省略一份原临时文件，3 个原文件因 NPS 集成做适配。**第三方图形、字体等素材没有全部完成商用权利确认。**

## 2. 已有测试证据和不能宣称的事情

PR #27 的可复核结论是已修复的 Host 拒绝/Skip/Replay/持久回执边界，对 G06-P1/P2 受限范围**没有阻断发现**。#28 作者侧报告基于 Windows Godot 4.7.2 的 142/142 测试：4 类媒体 Stage、Host 结算、RPG 基础输入、原生保存以及一个实际测试奖励/个人回应故事闭环。这些是**作者执行证据**；由于 #28 本轮 **无独立 Review**，不得把它误标“独立审查完成”。

**没有完成**：
- 玩家从正规游戏入口连续玩通 8–15 分钟的第一条原创 RPG 故事旅程；有上游 Playground 的原生 GUI 图片与部分基础 Level 舞台示例，**并未在同一个真实地图完成整套 Windows 人工体验**。
- 高品质 AGI 插画、真正书法作品/音乐/角色语音/动态艺术和原生离线最终画面集成；目前 Stage 大多是语义/动画工程占位。
- 一名 NPC 的真实游戏情境受限 AI-on 与 AI-off 体验对照；曾有其它历史角色实验，不能误报成 G07 智能 NPC 功能。
- 完整 RPG 任务、战斗成长、NPC 深关系体系，当前 #28 仅含单一固定原创事件的最小 DTO 与奖励。
- 未解除的上游 Dialogue Manager 图标 UID/资源载入错误、code_edit.gd 的 Nil × float 编辑器运行异常、退出资源泄漏；没完成相应 GUI/内容制片/商业版权 Gate。

**W0 完成的不是代码修改，而是“停止技术原型漂移并建立下一实际产品执行入口”**。未重新运行 #28 的 142 项测试，也未提交/合并任何已有代码 PR。

## 3. 新产品路线对老文档的覆盖

旧 [docs/product/delivery-master-plan.md](../../product/delivery-master-plan.md) 仍描述 2026-10-08 “未选定引擎、先做 C01 概念比较”的历史状态。它的 **L0–L10 软件工程生命周期、方案→执行→独立 Review→授权合并、真实 GUI 与发行权利 Gate 保留**，但其旧 C01/C02 首阶段排序**已被 10/16–17 Owner 选定的 RPG、Godot 和 NPS 决策取代**。现行指挥中心以 G07 总计划 + G07 Plan + 最新 PR 事实为准，历史文档不篡改以免丢失当时依据。

早期 10/10 七玄门/其它商业小说角色认知试验仍可用来研究 agent 的知识边界，**但不是本次要制作的原创、可发行 RPG 纵切面的正式故事 IP 或当前工程入口**。

## 4. 正式执行门槛和下一个明确动作

**W0 签收内容**：四份准确 PR/头指针、真实技术能力边界、未完成演出/AGI/AI 价值验证、长线生产到发行路径、每步停一次的交接规则、Codex 第一执行包（W1）。

**W1 唯一下一项**：在真实、成熟 Godot RPG Playground 工程建立**能够从正常游戏入口开始并由玩家实玩**的原创短章节（移动/探索→实际挑战/战斗→世界触发剧情→互动→结果/奖励 UI→返回→存档再开），不是先写更多游戏账本或重复已有演出 Stage 测试。查看 [LocalCodex-Task.md](LocalCodex-Task.md)。

W1 开工之前：
- **#28 已审旧 HEAD 为 CHANGES REQUIRED，不是“若仍无 Review”**；必须取得新 `8dcc9f5`（或后续精确 HEAD）的独立 source Review **NO BLOCKING FINDINGS**，且复核修复链真实无奖励入口、旧数据迁移、同一剧情双 activation。只允许在此之前隔离并行构造地图/战斗/脚本/音画/UI，不放行正式 Host 授权奖励集成和 W1 Final/Owner 验收。审查后精确 pin/rebase W1 依赖。
- W1 可在 #28 Draft 代码的隔离工作树启动产品功能开发，但**不能把未审查代码合并或声明经过 Review**。
- 真正发生版权、外部 AI 费用/密钥、商业世界/IP 决策时先停在对应项请 Owner 决策；无需重新讨论已确定的 Godot 和 NPS。
- 每阶段完成必须在本文追加：HEAD、执行/测试、GUI 截图、Reviewer Finding、Owner 真实游玩反馈、下一包是否解锁。不能只在聊天中声称“review完成”。

## 5. W0 核对结论

**GO FOR W1 PLANNING/ISOLATED WORK**：已有明确产品方向、成熟 Godot 源与演出/Host 代码基础，足以开始真正游戏短章工程；**NO-GO FOR PRODUCT/PUBLISH/AGI CLAIMS**：没有可靠的可玩体验/优质内容/智能体体验与商业许可结论。下一 Gate 是 W1 Windows 玩家旅程实机验收。

## W1 implementation evidence — 2026-10-18

### Scope implemented

- The normal title menu **New game** entry points to `res://scenes/levels/mist_ferry_chapter.tscn`; **Continue** still loads the level path from the existing save.
- The chapter inherits `playground_02`, preserving its original player, camera, enemy, input, health, collision and inventory. A visible “林听澜 · E 交谈” world marker identifies the existing NPC. The enemy's real HealthController state gates the story interaction.
- The new HUD shows the objective, current health/enemy health, experience, seal count and quest result. It includes native **Save** and **Save and return to title** controls.
- The interaction starts the trusted `mist_ferry_entrance` catalog path, using existing letter/music/comic/motion Stages plus the personal-response choice. The chapter HUD hides while the media Stage is visible. The existing ledger/settlement atomically writes XP +25, `旧钟朱印`, quest completion, Lin Tinglan's personal response and the Host receipt to the original SaveFileManager. The same map resumes afterward. Completed story can only be replayed read-only.
- `committed_event_count` requires a valid contract and receipt, all mandatory checkpoint receipts, matching immutable business effects and the completed quest tied to the activation. It does not change when current XP/item ownership or a later NPC response changes. The adversarial fixture covers invalid legacy committed records and stability after reward consumption.
- `DataManager.save_game()` returns the actual `SaveFileManager.write_save_file()` error. The chapter reports success only on `OK`; a failed write keeps the current map available for retry and never starts a scene transition.

Design and player setup: [W1-Design-Note.md](W1-Design-Note.md), [W1-Player-Guide.md](W1-Player-Guide.md), [W1-Documentation.md](W1-Documentation.md).

### Automated verification

Windows Godot **4.7.2.stable.mono.official.ed1daf0bf**, using the existing toolchain executable and an isolated temporary `APPDATA`/`LOCALAPPDATA` profile. All saves were directed to test-only `user://` names. Native `--headless --path apps/rpg-godot --script ...` runs:

| Suite | Assertions | Result |
| --- | ---: | --- |
| NPS stage smoke | 21 | PASS |
| Host level integration | 17 | PASS |
| Rejection/failure paths | 30 | PASS |
| Persistence phases 1–3 | 24 | PASS |
| Hard-kill recovery phases | 9 | PASS |
| Approved business write/read | 24 | PASS |
| Adversarial contract and invalid legacy COMMITTED | 30 | PASS |
| Existing approved level flow | 17 | PASS |
| Original RPG controls | 9 | PASS |
| W1 chapter integration/save/reopen/replay and save failure | 20 | PASS |
| **Total** | **201** | **PASS** |

The W1 integration covers the title-menu target, challenge gate, trigger connection, Host inspection/choice checkpoints, approved commit, visible reward HUD, simulated write failure with no false success or exit, successful save-and-return through the actual title and Continue buttons, restored player HP/quest/rewards and no-reward replay. Its challenge HP is set to zero by the test fixture; that is not evidence of a human defeating the enemy.

The regular project main scene also launched in Godot 4.7.2 for 120 frames with no script/parse error. Startup emitted one resource-leak warning at exit. The initial clean import reported upstream Dialogue Manager stale-UID/fallback warnings; second editor import completed without GDScript parse errors. These warnings were not treated as proof of final plugin cleanup.

### Windows GUI, package and experience gates

> 本小节记录 2026-10-18 的结果；Windows 导出状态由文末 2026-10-19 follow-up 更新。

- A real Windows Godot game window was launched from the project; [01-live-entry.png](evidence/w1/01-live-entry.png) records the title menu.
- The app-specific `@oai/sky` window capture then failed twice (`FrameArrived timed out` and `window capture timed out`). Per the computer-use recovery rule, no more key/mouse input was issued. Therefore manual movement, combat, stage clicks, save/exit/Continue in the GUI are **NOT VERIFIED**. The screenshot proves the normal menu is visible, not the full player journey.
- `apps/rpg-godot/export_presets.cfg` is absent and no Godot 4.7.2 export templates are installed in the checked user template directory. No Windows package was produced.
- Third-party RPG sprites/tiles/font rights still need confirmation. The chapter and Lin Tinglan remain temporary, non-commercial sample content. W1 does not claim AGI-finished art/audio, voice or runtime Agent behavior.
- PR #30's current-head review comment reports **NO BLOCKING SOURCE FINDINGS / PRODUCT GATE OPEN**; it is a repository-owner `COMMENTED` review, not a third-party `APPROVED` verdict. Owner play verdict is **PENDING**. W1 is not marked complete; do not proceed to W2 on this evidence alone.

## W1 Windows GUI/export follow-up — 2026-10-19

- 已先运行 Godot 4.7.2 `--headless --editor --import --quit`，退出 0 并生成全局脚本类缓存；随后正常 GUI 源工程窗口显示标题菜单。两个 `@oai/sky` 捕获调用均超时；改用 OS 截图备用方案确认窗口，未再注入键鼠。
- 已添加 Windows Desktop x86_64 Debug preset，配置内嵌 PCK；移除指向不存在资源的旧项目图标 UID。标准 Godot 4.7.2 + 官方 Windows 模板导出退出 0，技术包在隔离 profile 的 Windows 进程中启动并显示标题菜单。包在仓库外：`D:\Dev\Repos\_verification\g07-w1-gui-20261019\package\G07-W1-Windows-Debug.exe`；这只证明包能启动到标题，不证明可通关。
- Godot 4.7.2 Mono 下 15 个既有 headless 回归进程再次全部退出 0，**201/201 PASS**。这不替代真实键鼠战斗。
- 在后续 GUI 继续中，已从正常菜单选择 New Game 并看到实际章节地图/HUD。尝试 Right/Down、A 和 8 次分步 Right 输入；地图持续运行，但没有确认到玩家位移。当前 `@oai/sky` 只暴露短按，没有保持方向键接口；`sky` 捕获仍超时，OS 区域截图可用。游戏输入是否有缺陷尚未判定，完整路线仍未验证。
- **仍未执行**：击败敌人、NPC、信件/音乐/漫画/动态/回应、Host 结算、Save→标题→Continue→Replay。隔离 GUI profile 里没有玩家 `save.tres`。Owner 产品体验仍 `NOT RUN`。
- 项目含不完整来源/发行记录的上游图像与图块、嵌入字体和 WAV；该 Debug 包不具备素材发行或商业清权结论。导入仍有 Dialogue Manager 编辑器脚本与资源退出诊断。继续停在 exact-head Review、Owner 实际试玩和素材权利 Gate；不得合并或启动 W2–W4。

## Real-player repair and follow-up — 2026-10-19

The live package exposed an inherited off-route start, an enemy patrol across the chasm, and the template NPC's competing E listener. This patch places the start and a short stationary three-HP encounter on reachable ground and removes the template dialogue listener, reusing the original player/weapon/hurtbox/health/death systems. Physical keyboard movement and defeat are now confirmed in the fresh final package. NPC/media/settlement/save/Continue/replay GUI validation is still in progress; track the authoritative step table in [GUI-Player-Followup.md](../g07-parallel-execution/evidence/r1/w1-gui-export-20261019/GUI-Player-Followup.md).

The W1 test now runs as a normal project scene (`--scene res://tests/nps/w1_chapter_flow_runner.tscn`) with real Autoloads; it delivers actual movement/A input and observes three hits instead of directly clearing enemy HP. Latest result: **27/27 PASS**, exit 0. This supersedes the W1-specific 20-assertion fixture description above; the prior 201 aggregate remains historical, not a full rerun of the changed source. The final Windows package hash, raw logs and current manual evidence are in the linked follow-up. New independent source Review and Owner product acceptance remain pending.

## Completed functional Windows route — 2026-10-19

The subsequent physical session exposed inherited map transfers that discarded W1 when walking west, obscured NPC wayfinding, and a response page wider than the viewport. The chapter now removes demo exits, exposes the gold NPC label, compacts the HUD, and fits the response controls. Final gameplay source is `eb3039900c6f1b88ed5426fd28c2acffa83bd69b`; final chapter regression is **28/28 PASS**, exit 0.

New Game → physical movement/melee → NPC E → letter inspection → audible music with pause/resume → comic inspection → motion pause/resume → personal response → Host settlement/map → save/title → process exit/reopen → Continue → complete read-only replay/map was executed. The first route ran on `a5a303f`; only the observed choice/motion UI repair changed before the final `eb30399` package's Continue/replay. Replay selected a different response yet preserved XP25, seal×1, original `ask`, and the exact on-disk hash. [The final evidence report](../g07-parallel-execution/evidence/r1/w1-gui-export-20261019/GUI-Player-Completion-20261019.md) records every screenshot, log, package fingerprint and remaining limit. This is functional-route evidence, not W1 GO, accepted final art/AI/difficulty or cleared distribution rights. Stop at updated Draft PR #37, new independent Review and Owner product play.
