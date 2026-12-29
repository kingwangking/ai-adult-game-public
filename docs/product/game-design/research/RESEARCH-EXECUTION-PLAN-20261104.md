# WEB-DESIGN 全项目实证研究与设计转化执行计划（R2D-PLAN-001）

> 2026-11-04 · Owner 指令：落档职责工作规则与工作计划，随后按产品目标继续执行。**本计划是 WEB-DESIGN 自身研究/策划工作，不是 WEB-ART、DOT、GAME-I 的生产任务单，也不是 Owner 批准 GDD 全书。** 状态 `IN_PROGRESS / OWNER_REVIEW_REQUIRED`。
>
> 持续规则：[R2D-OPS-001](../RESEARCH-TO-DESIGN-WORK-RULES.md)；当前批准边界：[SRS](../REQUIREMENTS.md)；待审设计基线：[PR #160](https://github.com/kingwangking/ai-adult-game/pull/160)（HEAD `3826eb486e4e2150084c4a2e68d75f54d6b42daa`，状态需随时间复核）；第一批直接观察：[DIRECT-OBS-001](DIRECT-OBSERVATION-20261104.md) / PR #164。

## 0. 目标与输出的“唯一主线”

完成《韩立开篇 CH01–10》的**真正完整、可操作、叙事驱动的 2D RPG 产品设计**，并将可验证的电影/动画演出方法融入 **玩家操作 → 合法剧情触发 → 电影级多模态表演 → 玩家继续控制同一世界**。

本轮研究交付链统一为：

`玩家体验问题 → 真实游戏试玩/合法影视逐镜 → 证据卡和反证 → 成熟机制提炼 → 具体设计方案 + 低成本替代 → 交互/状态/镜头验收 → GDD 修订提案 → Owner 可审 HTML → 独立 Review / Owner 决议`。

**最终产品成功**要在相同 Windows 游戏包上完成真实玩家流程、音画/互动/存档验收。此计划不得以研究文件数量或 PR 数量计完成度。

## 1. 顺序执行：风险优先、遇阻不换成堆文章

| 里程碑 | 本次需完成的实质问题 | 研究方法与必需证据 | 核心设计交付 | 完成门槛 |
|---|---|---|---|---|
| `R0-GOV` | 研究怎样为设计收敛，谁批准什么 | 核实 AGENTS/COMMON/ROLE/SRS，设立证据等级和 Owner 门槛 | R2D-OPS-001 + 本计划 | 规则/计划存于设计路由、非越权，PR 可 Review |
| `R1-PLAY-ENTRY` | Title/New Game/开场/第一控制权怎样不伤沉浸 | 真正运行至少一款有授权条件的 RPG Demo；实际输入、菜单/对话/可走世界前后截图 SHA；版本/环境 | 入口与控制权状态合同 `GD-ENTRY-R1` | 记录输入被消费/未消费的区别和完整负例 |
| `R2-PLAY-LOOP` | 探索/导航/交互/NPC/成长/挑战/失败恢复怎样组成玩家循环 | 实操到真正移动与至少一种世界反馈；参考成熟2D RPG；无法完成即显式 `NOT_RUN`，不能以视频代替 | CH01–10 各章首个输入/互动/失败与回世界矩阵 | 每章有最小可玩行为、反证及验收；未实证项标阻塞 |
| `R3-FILM-SHOTS` | 电影级情绪通过什么镜头、人物动作、声画和时间结构实现 | 合法影片/授权片段；原始来源/许可/版本；逐镜 IN/OUT 与景别/视线/动作/剪辑；音频仅在核听后标完成 | DIR 镜头/场面/声画机制对照卡 | 事实与算法候选分开；至少一段连续的人工镜头段校准 |
| `R4-DISTILL` | 哪些成熟方法真适合 2D RPG，哪些会伤玩法 | 游戏及影视双向对照、正反例、成本/许可/Canon/AI-off/Save 评估 | 采纳/舍弃/条件采纳的设计决策矩阵，GD/DIR 编号 | 每项有玩家受益与替代/反例，不能只有漂亮参考 |
| `R5-DESIGN` | 玩家到底怎样从 CH01 玩到 CH10，如何与演出结合 | 对照 SRS/CH 事件结构、Host/Save/Canon/年龄；人工走查完整输入与恢复路径 | 最小玩家旅程 + N0/O01 等样例事件卡、GDD 修订**提案** | 不能改原著固定剧情，所有输入/返回状态/异常有要求 |
| `R6-OWNER-HTML` | Owner 能否直观审核关键取舍、风险和证据 | 自包含 HTML 目录、决策卡、前后/备选与实证链接；实际浏览器桌面/移动检查 | Owner 可审 HTML 专题，链接现有 GDD Owner HTML（#160 待审） | 无断链/溢出/脚本错误，审批区不预填 PASS |
| `R7-REVIEW` | 证据与设计是否可信，设计是否可交下游 | WEB-REVIEW 独立审查当前精确 HEAD；Owner 具体逐项批准/否决/退回 | PR、Review、Owner 决策版本 | 无审批则 `PROPOSED`；不合并、不派单 |
| `R8-REAL-GAME` | 真实游戏品质是否达标 | 经 Owner 授权的 ART/DOT/GAME-I 真实交付后 Windows 实际游戏、真人玩家测试 | 可玩体验缺陷/设计迭代 | 只有真实全流程体验和 Owner 接受可判 `PLAYER_VERIFIED/OWNER_ACCEPTED` |

**优先顺序**：`R0 → R1/R3 并行研究 → R2/R4 → R5/R6 → R7`。`R8` 是跨岗位真实生产验收，**在 Owner 批准下游生产前不可自行完成或宣称完成**。

## 2. 研究问题与真实验收路径（覆盖整个 CH01–10）

| ProblemID | 已确定玩家体验问题 | 重点映射 | 直接验证角度 | 首选项目内验收 |
|---|---|---|---|---|
| `P-ENTRY` | 新游戏什么时候开始可走？CG/对话/跳过如何恢复控制？ | N0、CH01、O01 | CrossCode 真实输入与同类游戏比较；开场镜头序列 | 冷启动、New Game、Skip、Continue 状态分别可辨 |
| `P-WORLD` | 玩家怎样读懂地形、门/路/遮挡、自由探路？ | CH01–05、CH10 | 2D 探索实际角色移动/碰撞/视线提示 | 无粗 HUD 也能定位目标，可走与视觉一致 |
| `P-NPC` | 场内人物如何对玩家行动给出有界、合法反馈？ | O01、CH02–03、O06 | 对话触发、人物站位与镜头切换实操 | NPC 知识合法，信息重复受限，重进不重复结算 |
| `P-CHALLENGE` | 攀行练习、失败/恢复怎样有操作价值又不改 Canon？ | CH04–09 | 真实挑战失败/重试机制对照 + 低成本手感假设 | 失误有可读反馈、合法恢复、既定剧情结果不变 |
| `P-PACING` | 电影演出如何营造情绪而不吞掉游戏操作？ | N0/O01/O06/O08/CH02/CH06–09 | Spring 逐镜研究、角色微动作/音画与时间轴；游戏首控比较 | 每镜服务理解/情绪；合法 Skip/静音/回世界 |
| `P-RETURN` | 演出后的输入/位置/Save/世界连续性怎样可证？ | 所有重大事件、CH10 | Stage↔World 同源操作、持久化测试设计 | Host 一次结算、重放只读、真实退出 Continue |

## 3. 当前观察材料与证据事实

- 游戏 `GM-CC-01`：`CrossCode` 官方旧版 HTML5 Demo；2026-11-04 在 Windows Chrome 实际完成 Title→剧情场景/对白→`Press WASD to move around`→**方向键持续输入使角色移动/摄影机随动/前景遮挡**→Escape 暂停菜单的可观测操作链。**仅此版本此流程实操通过；战斗、NPC 世界互动、Save/Continue、真人玩家情绪、我方 Godot 完整版本均未核**。原始输入轨迹与画面 SHA 在授权设备临时目录，详见 [DIRECT-OBS-001](DIRECT-OBSERVATION-20261104.md)。
- 影视 `FILM-SPR-01`：Blender Studio 2019《Spring》CC BY 4.0；**完整 240p 合法转码 464.134秒/14,866,921字节/SHA 已核验**，全片每5秒一帧视觉扫片、前77秒13个剪点候选前后帧直接视觉对照已完成；**不是全片人工逐帧精确剪点，也未实际听音/声桥验证**。详情 [SPRING-SHOT-OBSERVATION](SPRING-SHOT-OBSERVATION-20261104.md)。
- 文字研究：PR #160 的 13 个案例与 30 个来源是 `DOCUMENT_RESEARCHED`，不自动升级为直接实证。需有取舍再消费，避免为一个问题再次泛查全网。
- 我方最新 Godot Windows 完整实玩尚无本角色本次证据；不可用历史 Runner/旧 checkout 宣称已经通过。

## 4. 设计规格的最小验证条件

每个重要事件交付以下**可跑的玩家故事**：`前置与年龄/Canon → 可见目的与可走世界 → 输入/目标/反馈 → 演出触发/媒体选择 → 选择/跳过/错误/重看 → Host 唯一结算 → 回同空间/输入 → Save/Continue → 真实游戏验收观察点`。不可跳过 `AI-off`、字幕/静音/减弱动态等重要访问路径。

**不规定未实测的电影时长和镜头数**；先给情绪/叙事功能、时段目的，依据实际游戏与用户验证再决定。

## 5. 决策与后续边界

- **WEB-DESIGN 可独立完成**：研究、真实合法试玩/看片、原创游戏设计提案、低保真 HTML 体验说明、角色规则/计划、自身 PR、征求 Review。
- **不由本任务自行启动**：WEB-ART 母图/导演分镜生产、DOT 加工、GAME-I Godot 改码、非原作者素材商业使用、跨 Agent Claim、付费、合并或发布。
- **Owner 决策点**：是否接受研究方法、是否采纳 H 候选/全游戏 GD-DIR 规则、批准何种原型/具体下游批次、最终验收结论。
- **下一次接续**只需读取本计划、当前 GitHub PR 的准确 HEAD、证据总账与 Slack 最新指令；剩余 `NOT_RUN` 不因会话停止而自动完成，也不擅自创建定时任务。

## 6. 本轮交付状态（2026-11-04，后续必须实测更新）

| 项目 | 实际状态 | 下一关 |
|---|---|---|
| 治理规则、执行计划、角色入口 | `DRAFT_COMMITTED / OWNER_REVIEW_PENDING` | 独立 Review，Owner 逐项确定是否采用 |
| CrossCode 官方旧 Demo | `GAMEPLAY_MOVEMENT_VERIFIED / PAUSE_OBSERVED (bounded)` | 世界 NPC 交互、战斗、失败恢复、Save/Continue、真人体验仍 `NOT_RUN` |
| Spring 合法完整 240p | `FULL_FILM_VISUAL_SAMPLED / OPENING_CUT_PAIR_REVIEWED` | 全片逐帧精准 IN/OUT、实际听音与叙事节奏仍 `NOT_RUN` |
| GD/DIR → 完整 CH01–10 设计 | `6 DESIGN_DECISIONS_PROPOSED / OWNER_PENDING`，详见 [决策稿](../RESEARCH-TO-DESIGN-DECISIONS-20261104.md) | Review / Owner 接受后，才修订或升级正式 GDD |
| Owner 交互 HTML | `CREATED + WINDOWS_CHROME_UI_CHECKED`，见 [Owner HTML](../R2D-OWNER-REVIEW-20261104.html) 与 [QA](../evidence/R2D-OWNER-HTML-QA-20261104.md) | Owner 审查提案；HTML 操作不代表真实 Godot 可玩 |
| 独立 Review / Owner 批准 / 本项目真实玩家 | `NOT_RUN / PENDING` | 不能作者自审替代、不得擅自派下游或合并 |
