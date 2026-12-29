> **历史 Program 快照（H，2026-10-31 归类）**：下文 2026-10-17～23 的“当前/最新/GO/立即执行/旧 PR Draft”只在原日期有效，**不再授予新批次、子 Agent、工作树或自动生产权限**。今日产品与 Owner 有效决定见 [CH0001–0010 SRS](../product/game-design/REQUIREMENTS.md)；本次任务/Claim/实际状态见 [项目 Context](../../governance/project-context.md)与实时 GitHub。内容保留作为历史方案或经审核的方法参考。

# G08 — Gameplay-First 游戏体验攻坚 Campaign（2026-10-20）

> **Owner 最新决定（2026-10-20，覆盖本 PR 初版双线同任务安排）**：
>
> **本地 Codex 本轮只执行游戏体验研发。** 当前 Godot Runtime 剧情冻结在《凡人修仙传》CH0099；不再增加 CH0100+ 章节、地图剧情、Host Canon Event、NPS Stage 或剧情入口。游戏侧持续用已有 CH0001–CH0099 做探索、真实战斗、修炼、角色互动、视听与 UI 的**超大粒度并行开发**。
>
> **小说拆书 → 游戏创作准备是另一条独立工作流，不纳入本 PR 的 Codex 执行包，也不与游戏侧共用启动提示词、Agent 排期、开发 Wave、交付门禁、验收或进度台账。** 该线可能由**网页端持续进行**；执行者、节奏和具体任务由 Owner 以后独立决定。此处只保留最小交付接口和未来素材隔离规则，**不是对本地 Codex 的任务授权，也不宣称网页端已经启动任何持续工作**。
>
> 本计划以 [PR #45](https://github.com/kingwangking/ai-adult-game/pull/45) 精确 HEAD `21d47f148720c459cf99645beeaaabaabeb8540e`（U4 CH0099、Draft/Open/Unmerged）为源基线；见 [游戏侧执行 Plan](../execution/g08-gameplay-first/Plan.md)、[Codex 独立冷启动任务](../execution/g08-gameplay-first/LocalCodex-Task.md)、[游戏侧执行账本](../execution/g08-gameplay-first/Implement.md)。原 G07/本 PR 初版“把后续小说批处理也派给本地 Codex”的指令**废止**。

## 1. 目标与现状

已接入《凡人修仙传》韩立开篇至 CH0099；其中 CH0070–CH0099 的治疗 → 十八岁/第八层修炼 → 彩霞山门冲突 → 返乡为四段摘要式可互动内容，**不是 30 个独立游戏关卡**。U4 的 Godot 4.7.2 回归 33/33 进程通过、Windows Debug 导出和标题启动冒烟通过；完整 GUI 长流程、跨进程 Continue/只读 replay 和真实视听产品体验经 Owner 前轮明确跳过，仍 **NOT VERIFIED**。本次没有新玩法代码或新 GUI 验收。

**现在的瓶颈不是小说章节不够，而是玩家输入密度、地图与战斗深度、修炼实操、NPC 和演出的体验。** 不再用“多覆盖几十章/多做几个剧情按钮”衡量产品进展。先把已做内容变成真正能玩的 RPG，再在完整版本上集中修改。

## 2. 当前 Runtime 内容冻结

**不允许：**
- 新增 CH0100+ 的游戏章节、剧情 Stage、正式剧情 Event/Catalog、世界 Canon 路由或正式主线剧情任务。
- 让后期人物、装备、修为、时间点、知识/秘密提前出现在本期韩立世界；更不能把尚未明确成年的人物直接归为成人关系角色。
- 将“新的固定剧情摘要/纯文字点击”冒充关卡、战斗、探索或高质量演出。
- 推翻已确立 Godot RPG / 单一 Host + Save / NPS Conductor + Stages / Canon–Explore / bounded Agent，重建新引擎或第二套世界权威。

**允许且要求：**
- 在 CH0001–CH0099 既有事件、地图与原著时点里，扩写**玩法化空间**：多路线地形、敌人 AI/攻击/受击/失败重试、战斗/武器/装备与技能、探索反馈、操控式修炼、可保存的 NPC 局部互动、真实视觉/音频/镜头/演出升级。
- 原著没写明的游戏数值或场景距离按 `GAMEPLAY_ADAPTATION` 明确分层，不改变原著固定战果、人物生死、物件获得时间、年龄或人物信息边界。
- 修复地图不可达、角色交互无反馈、剧情暂停/恢复、字幕/输入焦点、存档迁移和重复结算等具体缺陷；复用已落地的模板与 Godot 原生组件。
- 集中整理玩家体验证据；不需要每个功能、小 PR、脚本或截图都请求 Owner GO。

## 3. 只有一条本地 Codex 工作流：Game Experience

| Codex Lane | 整包玩家可见成果 | 验收重点 |
| --- | --- | --- |
| **G-A 场景/探索** | 原有神手谷、李家院落、山门/彩霞路线及返乡等地图的导航、分岔、发现、交互、危险与回访 | 正常玩家不读开发文档也能找到目标、完成实际探索 |
| **G-B 战斗/修炼** | 多种敌人模式、索敌/伤害/反馈/失败恢复，武器装备区别，御风诀/罗烟步/火弹术与体力/灵力的真实战斗策略 | 玩家通过操作赢得战斗并理解成长，Host 结果不被伪造 |
| **G-C NPC/世界反应** | 当前已出现的原著人物在场、知识/性格/关系差异，局部 Explore 与可保存对话行为 | 当期时点一致，AI-off 可用，私人关系不能改 Canon |
| **G-D 美术/音频/演出** | 升级现有治疗/修炼/夜战/离别的镜头、动作/画面、声音、字幕与玩家参与；媒体丢失可回退 | 视觉听觉明显不同，不只是纯 Label 和代码几何占位 |
| **G-E 产品 UI/QA** | HUD、任务/装备/状态、操作引导、设置、存档/继续、Windows 真机测试与回归 | 开机能玩、操作不打架、资源/存档可靠 |
| **G-I Integrator** | 共享 core 独占写入，合成一个连贯的 Windows 可玩候选，固定 SHA、负例、回归和 Review | **一个真正可玩的游戏**，不是五条技术分支拼截图 |

按资源情况滚动运行 3–5 条真实功能 Lane；Integrator 拥有共享 `project.godot`、Autoload、`DataManager`/`SaveFileManager`、`FRMCampaignState`、`NPSApprovedEventCatalog`/Conductor/HostBridge、地图路由与主菜单。功能工作树隔离、Draft PR、Review 可异步，不安排任何 `G-P` 小说处理 Agent，不扫描全书做内容生产，不要求 G08 游戏侧完成小说整理进度。

**优先形成约 20–40 分钟的密集可操作垂直切片**（只是计划制作量，不是延长等待的硬指标）：现有神手谷修炼 → 真实侦察/山门遭遇 → 两种以上敌人/术法战斗 → NPC 互动 → 现有 NPS 演出结算/返回世界 → 存档/恢复。然后将玩家手感和关卡质量推广到本期其余区域。

## 4. 小说创作准备：只保留跨流接口，不下发本地任务

后续可能在**网页端**沿用本机 `D:\Dev\Repos\book-dissect\books\BOOK-FRM` 的全本/拆书资料进行分卷、分事件、批量转为游戏化制作资产。**这属于待另行安排的独立任务，不是 G0/G1/G2/G3 的 Lane 或里程碑；网页端不自动取得本机文件访问和后台持续执行能力。** 由 Owner 另行决定具体项目入口、资料访问方式、生产提示词、批次、进度记录、Review 与交付方式。

游戏侧只需要在未来能**按需接收**最小数据接口：书本 `chapter_id/source_version`、GameArc/Beat、人物年龄/知识时点、固定 Canon/玩法化提议、Map/Quest/Combat、NPS Cue/Asset/rights、校验状态。原始来源层与待生产内容完全独立于 `apps/rpg-godot`；未来工单只能以 `NOT_IN_RUNTIME` 存储，不会自动导入新增剧情。参考 [未来游戏内容接口说明](../production/frm-future/README.md) 和 [示意 schema](../production/frm-future/game-arc.schema.json)，**接口文档保留不等于启动批量生产**。

游戏开发不依赖小说线的批次完成，也不为等待小说资料暂停或分配 Agent。将来恢复 CH0100+ 游戏剧情开发，需 Owner 新指令；小说生产流何时独立启动、在哪里执行，也需另行决定。

## 5. 工程、授权与体验 Gate

- 保留 Godot 本项目已经使用的 Top-Down Template/Health/Inventory/StateMachine、Dialogue Manager、NPS + Host；对缺口才按真实版本/许可参考 ARPG Kit，优先薄适配而非造轮子。
- 如果 GUI 因 Owner 决定或工具问题暂时跳过，老实记 `NOT VERIFIED`；自动 33/33 或窗口响应只证明技术基线，不能证明玩家手感、战斗/音画、跨进程恢复。
- 一个 Gameplay Lane 交完整功能包 Draft PR 和负例；Integrator G2 真实集成、Windows Debug 运行、保存/重开/replay，集中 Review 修阻断。Owner 按整个产品一次给主要体验问题，不每个小 UI bug 裁决。
- 不自动合并 main，不擅自付费 Live AI，不发行未经授权的原著改编游戏/第三方图音资产，不把整部原著或长段文本上传游戏 Git。Raw 小说源 SHA 与 manifest 不一致仍待未来独立来源核查，但**不作为 G08 玩法开发的批处理任务**。

## 6. G0 → G1 → G2 → G3（**仅游戏研发**）

1. **G0 真实体验缺口审计（短）**：固定 #45 精确源、复用/所有权、CH0099 freeze test、地图/操作/玩法问题，不启动小说内容处理。
2. **G1 多 Agent 大功能包生产**：G-A/B/C/D/E 和唯一 Integrator；持续实现、修 bug、测试、提交 Draft PR，不逐小步停工。
3. **G2 整体可玩候选与批量修复**：把现有 99 章内的玩法能力接成一个 Windows 体验切片，回归、真实输入证据与否、修复/存档/回放、exact-HEAD Review。
4. **G3 Owner 集中试玩和下一轮大批量体验修改**：依完整包反馈继续优化，剧情仍停 CH0099。若 Owner 不试玩，则如实保持产品 `NOT VERIFIED`，不构成其他工程自动停工。
5. **独立决策**：只有 Owner 明确批准才解冻 CH0100+ 的实际剧情生产；小说整理工作流另定任务节奏，不能由此计划静默启动。

**G08 完成标准只涉及本地游戏开发产物；完全不包含“未来小说整理完成多少批/多少章”的指标。** 本文仅为规划，Codex 玩法开发尚未按此新版方案实际启动。
