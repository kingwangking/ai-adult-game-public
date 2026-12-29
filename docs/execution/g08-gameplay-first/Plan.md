> **历史本地 Codex 启动/执行工作单（H，2026-10-31 归类）**：旧 START/LocalCodex/Plan 的命令语气只属于当时的 G08/R2R 项目状态；**不得执行为当前指令，也不得创建 Agent/Worktree、重启暂停的旧任务**。必须以 [项目 Context](../../../governance/project-context.md)→[当前获批准的产品要求](../../product/game-design/REQUIREMENTS.md)→Owner 实时任务/Claim 重新定界，既往 PASS 仅对原 Source/Package 有效。

# G08 Gameplay-First — 本地 Codex 专属超大粒度执行 Plan

> **Owner 2026-10-20 最新职责拆分：本 Plan 只下发游戏体验研发，不下发任何小说拆书/后续章节游戏化预制片任务。** 原著 CH0100+ 资料整理将以完全独立的节奏/提示词，可能由网页端持续进行，待 Owner 另行确定；**不得分配本地 Codex Agent、抢占并发槽、设为集成前置、纳入本 PR/本执行账本交付门槛或在 G0/G1/G2 偷做**。唯一内容规则是当前 Godot Runtime 故事冻结 CH0099。详见 [最新总规划](../../program/G08-Gameplay-First-Story-Freeze.md)。

## G0 — 短时核对实际游戏体验底座

1. **精确 source**：只读核对 PR #45 exact HEAD `21d47f148720c459cf99645beeaaabaabeb8540e`、最新 Review/分支关系；本计划分支基于 #45。旧 U4 33/33 Godot 回归和 Windows Debug 标题启动是自动证据，完整 GUI 依 Owner 前轮指示跳过、**NOT VERIFIED**。
2. **现状评估**：只读当前 `scenes/levels/`、`frm_world_level.gd`、Godot RPG Player/Health/Combat、御风/罗烟/火弹、原有任务/HUD/UI、各 NPS Stage，形成 `Experience-Gap-Audit.md`：哪些可用、哪些仅按钮/演出摘要、哪些玩家操作真实缺失。把缺口按“玩家能否操作/看懂/感受”排序，拒绝新大平台设计论文。
3. **架构/复用**：保留现有 Godot Top-Down Template、Dialogue Manager、Host+Save/NPS；参考现有 Godot 组件和 ARPG Kit 的可拆部件，以实际代码缺口/版本/license 做小范围 adopt/adapt 决策，绝不新造引擎或第二套世界事实存档。
4. **共享写者**：唯一 Integrator 维护 `project.godot`、Autoload、`DataManager`/`SaveFileManager`、`FRMCampaignState`、`NPSApprovedEventCatalog`、Conductor/HostBridge、`frm_world_level.gd`、全局场景路由与菜单；各 lane 独立 worktree、明确 owned scene/scripts/tests、所需 shared patch 提给 Integrator。
5. **剧情边界校验**：明确发现并拒绝新增 CH0100+ Runtime GameChapterId、正式 Story Event/Stage/Quest、地图剧情/角色知识时间点。**不要为了校验去预处理 CH0100+ 原文；只核对游戏项目中新创建的 Runtime 变动**。
6. 输出 `Source-Pins.md`、`Experience-Gap-Audit.md`、`Interfaces-and-Owners.md` 以及适当的复用对照，不用问 Owner 哪段小说先拆；G0 结束立即进入 G1。

## G1 — 五条游戏大功能包并行，1 个 Integrator

| Game lane | 一整个功能包交付 | 文件边界（按实码校准） | 负例/质量关键 |
| --- | --- | --- | --- |
| **G-A 地图与探索** | 让现有神手谷、李宅、彩霞山门/战场/返乡等场景形成真正可探索的连通路径，分岔/回头路/环境层次/互动/目标线索/可发现物件与风险 | Own 地图 Scene、环境资源、局部互动脚本；共享 `frm_world_level.gd`/路由让 Integrator 接线 | 无入口、目标不可达、穿墙、掉出地图、素材缺失 fail-open 或地图返回丢进度 |
| **G-B 战斗与修炼** | 实际敌人 AI 索敌/攻击/伤害/受击/死亡/重试、不同敌人行为/武器/装备效果、清晰 HP；把 W 御风诀、R 罗烟步、F 近身火弹术与敌人/地形/体力/灵力构成真实操作玩法 | Own 专属战斗/AI/技能/敌人 scenes/tests；共享 Player/Health/Input、Host 由 Integrator 集成 | 无限施法、瞬移穿墙、敌人缺失仍过关、伤害越权、重放/死亡重复奖励 |
| **G-C NPC 与世界反馈** | 原著当前时期的韩立/厉飞雨/莫大夫及在场人物具区别身份/对话/态度/地点行为，局部 Explore 与长期/章节内反馈，AI-off 可玩 | Own NPC data/Dialogue/互动场景与 tests；Host 私有关系存档只可由 Integrator 加字段 | 角色未来知识、虚构原著关系、未成年人不当性内容、私有状态污染 Canon |
| **G-D 视听与 NPS** | 把已有治疗/训练/彩霞冲突/返乡的 code-drawn Cue/字幕场景升级为有真实镜头/角色动作/音频层次/视觉资源/交互节奏的体验；可暂停/跳过/回放/媒体失败回退 | Own Stage scene、scripts/nps/stages、Cue/授权资源；原 NPS Conductor/Ledger 由 Integrator 控制 | 音频残留、输入锁死、资源缺失崩溃、跳过/replay 二次结算 |
| **G-E 玩家 UI、QA 与 Windows** | 主菜单、HUD、任务日志/地图标记、背包/装备/修炼资源与技能反馈、操作提示、字幕音量/可访问性、存档/Continue、Windows Debug 真包与回归 | Own UI 与 tests/build/qa 证据；project.godot/global menu 由 Integrator 接线 | 按键冲突/失焦、中文裁切、存档向前迁移、进程重启状态与只读回放 |
| **G-I Integrator** | 接线共享 Player/World/Save/NPS、把五条 Lane 的成果合为完整连续可操作 RPG slice、Review/回归/Windows 原包与哈希，维护唯一技术台账 | 所有共享核心/分支依赖树/最终 integrated branch | 共享接口回退、未合并当合并、非真实 GUI 记 PASS、跨章越权 |

**只启动 G-A/G-B/G-C/G-D/G-E/G-I 的游戏 Agent/工作包。** 适配本机并发容量滚动而不是假定六个 Agent 同时运行；允许任务内容大、逐完整模块交付 Draft PR，不给每个按钮做 PR；不要把全书数据抽取/世界资料库建设伪装成 G-C 或 G-D 前置需求。

**局部游戏化要符合已发生的原著**：玩法侧可对已经发生的彩霞死契/神手谷修炼等建立侦察、路线选择、限定遭遇、修炼练习、武器/技能反馈，但不改原著战果/生死/装备时间点。对自设数值/敌人/战斗模型标 `GAMEPLAY_ADAPTATION`；不得补写后续 CH0100+ 的故事。

## G2 — 一次集成成真正可玩的游戏

1. **Integrator 集成**：以 PR #45 source 为唯一公共祖先，按 source SHA 和具体 PR/commit 引入已 Review 的 G-A…G-E；共享核心由 I 单写且保留 Host-Canon/Save/NPS，禁止分支外本地隐式依赖。
2. **可操作体验 Slice**：真实玩家从菜单/可靠的隔离 QA checkpoint 进入**已有** CH≤99 的情境 → 连通多地图探索 → 多敌人实际战斗受击/躲闪/失败恢复 → W/R/F 术法与 HP/Mana/Stamina → NPC 对话与状态反馈 → 两种以上原有 NPS 表演 → 回主世界 → save/退出进程 → 重启 Continue → 已提交事件只读 replay。QA 快速跳进旧时点必须显式 `DEV_ONLY` 且不能冒充正常剧情通过。
3. **定向与全量回归**：固定 Godot 4.7.2 和旧 33/33 基线，新增真实地形/碰撞/敌人/修炼/媒体/输入/Save schema3/Host负例，区分单元模拟与真实磁盘/跨进程用例，严防体验大改导致重复奖励、神秘存档丢失。
4. **Windows 内部包**：Debug 导出/启动器、包哈希、source pin、日志、截图/真机输入证据。此前 Owner **只跳过上一轮 GUI**；本轮有条件可对整体包做真实 GUI，但任何没做/工具超时的项目写 `NOT VERIFIED`，不能宣称产品 GO。
5. **大包 Review + 成组修正**：PR 仍 Draft/Open；P0/P1 Host/Save/Canon/权限/风险阻断相应集成，普通 UI/数值/手感/图音效果继续一批一批修，最后输出一个明显优于 U4 的 Windows 可玩包交 Owner 集中体验。

## G3 — 集中试玩 / 大批次体验迭代

Owner 不是被要求裁决每个 UI、敌人、Stage 或小问题。提交一整个系统完成度明显改善的游戏候选、正常玩家路线和未验证声明，一次收集探索/战斗/人物/演出/界面/节奏主要问题；本地 Codex 批量修复/再次集成。**直到 Owner 明确解冻，不做 CH0100+ Runtime 正式剧情。**

## 唯一跨流接口（不是 Codex 的生产工作包）

未来小说整理可能由网页端独立执行，使用另一个任务提示词和进度计划；本 G08 Codex 只保证现有 Chapter/Map/Quest/Event/NPC/Stage ID 稳定、现有资源来源可追溯，**不要求读取 CH0100+ 全文、不生成 novel JSONL、不验证新生产 schema、不维护小说批次、不等待网页端交付**。接收未来数据要等 Owner 新指令，参见 [独立未来制片接口](../../production/frm-future/README.md)。

**停点：** 完整游戏体验功能包 + 统一 Windows 候选和新 exact-HEAD Review / Owner 集中体验；原著版权/素材发行许可与付费 Live NPC 分开审批。不得自动合并或公开发行。交付清单**不包含小说预制作成果**。
