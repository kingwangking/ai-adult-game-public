# WEB-DESIGN 深度研究→产品设计：工作规则（R2D-OPS-001）

> 2026-11-04 · WEB-DESIGN 责任域运行规则候选 · `DESIGN_METHOD_PROPOSED` / `OWNER_REVIEW_REQUIRED`。本规则补充 [WEB-DESIGN 角色规则](../../agents/WEB-DESIGN.md)，**不能扩大角色的正式生产、合并或 Owner 审批权限**。生效决定由 Owner 作出。
>
> **终点**：完成真正可玩的叙事驱动 2D RPG 的可执行设计，兼有电影级多模态演出；研究只为降低具体产品设计不确定性，不以文档、截图、母图、PR、自动测试量代替真实游玩品质。

## 1. 研究仅由产品缺口启动

每个研究议题先有 `ProblemID | 对应 CH/Event/系统 | 玩家在此做什么/理解什么/感受什么 | 已认可边界 | 当前未知 | 决策期限或停止条件`。没有可说明的玩家体验缺口，就不新增作品参考。**先问具体设计问题，再选成熟同构作品**，优先借用已经验证的设计机制和成熟制作步骤，最小必要原创。

必须维护两条互相关联但不同的证明链：
- **游戏玩法与实际操作**：合法获取/运行版本 → 输入和运行画面时间轴 → 可走/可互动/反馈/失败/恢复 → 对应机制及反例 → 本项目可玩设计。
- **影视/动画直接镜头**：合法原片和使用许可 → 实际观看区间 → 手工镜头 IN/OUT、景别、轴线、人物动作/反应、镜头运动、剪辑、声音 → 情绪和叙事功能及反例 → 本项目演出/玩家控制设计。

重大事件同时有两条链的适用证据，避免把“电影感”当做纯视觉包装，也避免玩法设计只有纸面规则。**影视作品不是自动拥有游戏交互可迁移性，商业游戏不是自动授予视听素材版权。**

## 2. 证据分层和不可跨越的状态

| 状态 | 意义 | 不能宣称 |
|---|---|---|
| `DOCUMENT_RESEARCHED` | 已阅读可核对的开发者/发行商/研究资料 | 亲自试玩、亲自逐镜 |
| `SOURCE_LICENSE_CHECKED` | 已验证作品/片段来源、观看与复用边界 | 所有版权已清除或项目可商用复制 |
| `INPUT_SENT` | 输入已发送且有轨迹 | 输入已被游戏正确消费 |
| `SCENE_OBSERVED` | 真实运行到某画面并可核截图 | 玩家能操控、机制可用 |
| `GAMEPLAY_VERIFIED` | 对实际游戏，控制权及动作→反馈→结果经场景前后证据确认 | 真人玩家体验/全部系统已验收 |
| `FILM_VISUAL_SAMPLED` | 实际看过合法视频的部分帧/片段并留时码 | 人工逐镜精确 IN/OUT、声桥已核听 |
| `SHOT_MANUALLY_VERIFIED` | 检查相邻帧并校准真实剪点，按镜头记功能 | 自动候选全都是真剪点 |
| `AUDIO_DIRECTLY_VERIFIED` | 实际聆听并与画面校对时刻 | 只凭音轨存在或波形推测听感 |
| `DESIGN_HYPOTHESIS` | 项目原创设计假设、比较了替代与反证 | 设计已验证/获 Owner 批准 |
| `PROTOTYPE_VERIFIED` | 在明确版本/样本上实际操作设计原型，观察输入/状态 | 正式游戏完成 |
| `PLAYER_VERIFIED` | 真实玩家操作、理解和情绪观察；记录人数、版本、偏差 | Owner 产品品质接受 |
| `OWNER_APPROVED` | Owner 明确指定批准的设计内容/精确版本 | 完成美术、程序或发行授权 |

没有实际证据一律 `NOT_RUN` / `NOT_VERIFIED`；`FAIL` 必须给复现路径。每项证据有 `SourceURL | License | Version | Environment | Action/Timecode | Screenshot/Frame/Manifest SHA | Observer | Limitations`。**证据与研究推论必须分栏**。WEB-DESIGN 负责自己的观察与建议，不能自任独立 Reviewer。

## 3. 研究的单张“设计决定卡”（不创造新数据库）

`ProblemID | Scope & fixed SRS | PLAYER_GOAL | REFERENCE_IDS + observed evidence | Mechanism/shot analysis | Why it helps | Counterexample | Adopt/Reject/Conditional | Proposed original design | Cheaper alternative | Art/DOT/Godot feasibility assumptions | Player input + feedback + failure/skip/save contract | Acceptance scenario | Review | Owner decision/version`

使用现有 [GDD](GDD.md)、[SRS](REQUIREMENTS.md)、[研究库](research/)、PR/Owner HTML 导航；**不建立平行知识库、自动分发平台或无限模板矩阵**。无需把所有研究变成正式文档；对同一规则的复核追加在同一问题记录或原 PR，修订时追溯精确 Commit/SHA。

## 4. 正确执行闭环

1. **Scope**：核对当前 Owner 指令、SRS、Game Vision、CH01–10、GDD 候选与真实 Godot/Host/Canon/Save 现状。写明问题与验收假设，不去改其他责任方。
2. **Compare**：选最小但有代表性的成熟商业游戏与合法影视片段；先真实操作/看片，再对照官方制作资料与负例。低成本的 Demo/授权短片优先，但必须说明与正式高品质产品的距离。
3. **Observe**：游戏做冷启动→首控→移动→互动→事件→退出/重试的轨迹；影视做真实逐镜与音画，标 `observed`、`machine_candidate`、`interpretation`。不杜撰镜头时间或声画事实。
4. **Distil**：找机制的目的、为何有效、成立条件、不可照搬之处；形成一项推荐和低成本替代。对证据薄弱处专门设计反证。
5. **Design**：转为本项目的实际玩家旅程、输入/交互/失败/恢复规则、场面叙事目的、镜头功能、声画需求；确保 Canon/年龄/2D/AI-off/离线/Host 单次事实不变。
6. **Validate**：先小规模纸面/交互原型及同伴走查，再申请真实 Windows 可玩体验与独立玩家测试；每项标实际结果，不以作者自动截图替代玩家体验。
7. **Decide**：一次成套提交 `Evidence → Decision Matrix → GDD 修改提议 → Owner HTML`；独立 Review、Owner 批准后才升级设计，发送精确批准范围供 WEB-ART/DOT/GAME-I 消费。后续实际游戏失败则回到问题卡改设计。

## 5. 收敛与停止条件

- **研究 Done**：指定问题的直接观察范围足够，事实/解释和负例分明，至少一项可执行原创方案、替代和可玩验收标准；Owner 能对 `Adopt / Reject / Defer` 作决定。不是“搜集 30 个来源”。
- **设计候选 Done**：玩法目标与系统规则、状态机、界面/演出控制权、失败与恢复、无 AI 版本全部明确；HTML 可读可审；未解决风险独立列出。设计获批另需独立 Review 与 Owner 决议。
- **作品验收 Done**：必须有真的同源 Windows 包、玩家从入口至终点的操作/反馈与保存恢复、艺术与音画体验证据以及 Owner 接受。研究或 GDD 通过不能标这个状态。
- **收敛判据**：一个问题有足够直接证据、候选与验证方式时停止扩搜转交决策。仅在缺少关键反例、实操失败、矛盾证据或批准范围变化时重启研究；风险按严重程度驱动，不追求无穷资料完备。
- **授权停止**：版权/年龄、Canon/Host 权威、付费、权限、受限源码/素材或跨 Agent Claim 风险出现，停止风险动作，继续可独立完成的安全设计活动并报告 Owner。

## 6. 权限和治理

WEB-DESIGN 负责产品设计与自身研究方法，不能越界批准美术、修改游戏程序、发新正式批次、合并 main、发布、付费或消费不合法素材。依 [COMMON](../../agents/COMMON.md) 与 [变更流程](../../../governance/change-workflow.md)，在自己授权分支只改相应产品/角色规则，PR 精确 HEAD 提交独立 Review，Owner 最终裁定。设计批准不等于程序或美术验收。

与其他 Agent 沟通普通设计缺口可直达 Slack，但 **Slack 沟通≠Owner 正式任务授权**。新角色实例接替时只需读取本规则、[执行计划](research/RESEARCH-EXECUTION-PLAN-20261104.md)、现有 PR/HEAD 和最新 Owner 指令；不得依据旧聊天自动恢复生产。
