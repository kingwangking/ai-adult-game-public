> **历史执行工作单（H，2026-10-31 归类）**：本文的旧 START/LocalCodex/Plan/Kickoff 只反映当时授权与来源，不是当前可执行的指令。**不得据此启动旧 G07/G08 Wave、Campaign 子 Agent、Worktree 或暂停中的美术/定时任务**。今日任务需先核 [项目 Context](../../../governance/project-context.md)→[已认可 SRS/范围](../../product/game-design/REQUIREMENTS.md)→当前 Owner 指令及 Issue/PR/Claim；旧证据不自动适用于新的游戏包。

# G07-W1 — 本地 Codex 大粒度执行任务：从技术样本到真正可玩的 RPG 短章

> **LIVE W1 REVIEW REMEDIATION / 2026-10-19**：PR #30 exact HEAD `878d3c4b518a74509a93fda157f6207400a8bc6a` 收到独立 Review：P1 写盘失败假报成功并离场、P2 `committed_event_count` 受可变 XP/库存/NPC 回应影响。修复提交 `c6e59953fe448060d96f7722998c67bb523e8611`，Godot 4.7.2 回归 **201/201 PASS**；包含失败写盘不提示成功/不离场、正常保存后从标题 Continue 恢复、消耗奖励后计数仍稳定。新 HEAD 独立复核待完成。旧的 2026-10-17/18 源码 Review 门禁措辞仅为历史；Windows GUI 全路线和 Owner 试玩仍 NOT VERIFIED，不能宣告 W1 GO。

> **PR #29 Review 修订的 W1 Source Gate（2026-10-17）：** 旧 #29 HEAD `88ded11` [独立 Review](https://github.com/kingwangking/ai-adult-game/pull/29#pullrequestreview-5557393928) 确认 P1 `F-G07-29-01`：#28 旧 `468507a` 的 **P1 `F-G06-28-01` 已经独立重现**，不可当成“可能尚未 Review”。作者新修复 HEAD `8dcc9f5` 168/168 通过，但**尚须其独立 exact-head Review**。在此之前你只能隔离实现 W1 地图/输入/战斗/剧本/多艺术媒介显示/UI；一切尚未审定的奖励演示须标为 `MOCK / NOT ACCEPTED`。**正式非 F8 `mist_ferry_entrance` → XP/Quest/Item/NPC/Host 结算接线、整条最终 GUI/Owner W1 验收、源承认与合并都 BLOCKED**。待 #28 独立 NO BLOCKING FINDINGS 后，以**审核后的最新 SHA** 重新 pin/rebase W1 再执行完整集成，不得回退到 `468507a`。除这一源门禁，继续推进可玩产品开发，不反复制造 Host 通用框架。

> **SOURCE UPDATE（2026-10-17）：** PR #28 已在初次独立 Review 中发现 P1 `F-G06-28-01`，旧 HEAD `468507a` 的作者批准剧情可由 legacy 无奖励路径假完成。作者侧已修至 `8dcc9f55fb858d305e4d5acbd443692d3c7504f7` 并跑 168/168 Godot 测试，但**此 HEAD 还需要独立复核**。在 W1 开始前必须重新查询 #28 最新 HEAD 和 Review，不能误用下方 W0 当时固定 SHA 或误报已被 Reviewer PASS。可以隔离开发 W1，但不得合并未审核上游。

> **执行状态：READY / 尚未启动源码实施 / 仅在 G07 计划落档 Review 后由 Owner 指示启动。** 本文件是**无聊天上下文**的完整可执行输入；可直接作为本地 Codex 的任务，先自行查 GitHub 最新 HEAD，禁止采用本文件里写死的过期 SHA 覆盖新代码。

## 0. 你的任务和正确目标

你在开发 **kingwangking/ai-adult-game**。Owner 已决定当前首要价值验证是：**一个真实可玩、有主角代入感的章节 RPG，包含多种艺术形式导演的丰富剧情表现；AGI 内容生产及受控 NPC Agent 随后以独立 Gate 验证**。游戏不能是一串技术测试、PPT 占位页或聊天机器人。现在做 **W1 原生 RPG 短章节可玩旅程**，不是继续扩展 NPS/Save 基础框架或先制作三画风对照板。

请先读顺序：
1. AGENTS.md 与 governance/change-workflow.md；
2. docs/program/G07-Experience-First-Master-Plan.md；
3. docs/execution/g07-experience-first/{Spec,Plan,Implement}.md；
4. docs/product/{game-direction,multimodal-performance-direction,narrative-performance-matrix}.md；
5. docs/architecture/narrative-performance-system/{Architecture,StageContract,HostOutcomeContract,AuthoringModel}.md；
6. docs/execution/g06-p1-native-nps/ 下的 P1/P2 真实证据；
7. docs/execution/g06-p2b-approved-gameplay-outcome/Implement.md 和 apps/rpg-godot/**实际项目**。

## 1. 仓库与源码起点

- Repository：https://github.com/kingwangking/ai-adult-game
- G07 规划 PR：从分支 docs/g07-experience-first-master-program-20261017 读取，先核实其最新 HEAD；它以 #28 为基础。
- 正式 RPG 代码底座：Draft PR #28 \`feature/g06-p2b-host-gameplay-effects-20261017\`，W0 核实 exact \`468507a8b70208f8b9884aa3737c8ae8440cf3db\`，**执行时先通过 GitHub 查 PR 是否 Review 和当前 SHA，必要时改用其修复 HEAD**。
- 依赖 PR #27 exact \`36bc2df57ad47a82c5b3bdc8120466ae434a1828\`（已独立 Review 无阻断），上游 stesproject/godot-2d-topdown-template exact \`ea95789514fe28532d4ed444bdd06a9d4cddad31\`，Windows Godot 4.7.2 Mono 原生可运行。
- 当前用户主工作区 D:\Dev\Repos\ai-adult-game 可能另有开发，**先确认工作树状态，不覆盖、不 reset、不强推任何现有分支**。优先自行建立新隔离 Git worktree（如 D:\Dev\Repos\_verification\g07-w1-playable-20261017），在 G07 规划 PR 的正确依赖上启动一个独立 Draft 实现 PR。多 Agent 可并行不同互斥路径，最后由单一 Integrator 集成。
- 原项目 apps/rpg-godot 内已有 Level/Playground、PlayerEntity、Camera/战斗/Inventory、DataManager/SaveFileManager、NPSConductor 和各艺术 Stage。**不要重新造 RPG 底座、第二套 Save、通用电影剪辑器，也不移植 Flare。**

## 2. W1 实现范围（一个大的功能 Campaign，非纯策划）

### 2.0 阶段性允许范围与**审查阻断**（不得跳过）

**允许先行、可并行**：场景/碰撞/移动/可验证战斗或挑战/故事与互动位置/媒体布局/可读 UI/保存与返回体验。Stage/奖励位置可用**醒目标 `MOCK / NOT ACCEPTED` 的非 Canon 假反馈**联调玩家观感，绝不能向真正 `mist_ferry_entrance` 写入 Host 真实 COMPLETED/奖励并据此报告验收。

**禁止在 #28 独立新 HEAD Reviewer 关闭 P1 前**：接受作者批准剧情的 `EventActivation`/真实 Reward 结算、正式非 F8 地图 Trigger → XP/ContentItem/Quest/NPC 绑定、当前 W1 集成源验收、完整 GUI 通关/Owner GO、合并父 PR/子 PR。若当前试玩已包含这样一条真实剧情触发，应明确标 `BLOCKED / UNVERIFIED`，不能借 168/168 自动检查冒充已审核。

**Reviewer 必须自行复现的 W1 必经反例**：
1. `mist_ferry_entrance` 经**旧入口** `begin_activation/begin_host_presentation` 传空奖励方案，任何 checkpoint 组合均不能提交 `COMMITTED`。
2. 同一**一次性**作者剧情以两个不同 activation ID 不允许两套矛盾完成回执；旧存档非法 pending/committed 必须 fail-closed 并有迁移状态说明。
3. 通过**正式作者 catalog** 及 `inspect_seal` + `personal_reply` 两个必要动作才能一次性完成，Host receipt、25 样本 XP、一个原生 ContentItem、Quest 和 NPC 回应在同一 SaveFileManager 事务出现。重复 Replay、普通 RPG Save/Reload 不能再次发奖励或清除状态。
4. 正常 GUI 游戏必须显示结果并能返回真实地图继续玩；这项在 #28 Gate 通过前仅能预演，**不能 W1 结项**。

**放行后续整条体验验收的必要步骤**：等 #28 精确源码取得独立复核通过，在 W1 实施记录中注明 Reviewer 和 SHA、重新 pin/rebase 依赖，复验上述原生负例，再以 Windows GUI 完整可玩流程、原存档与 Owner 试玩证据进行最终验收。

**必须形成从玩家开始到玩家结束的正常 GUI 游戏流程：**

A. **世界入口**：在现有 Playground/地图中，玩家无需 F8、调试命令或测试脚本，就能从真实开始界面/世界入口以 WASD/方向按键移动，看到地图、人物、可交互对象及明确目标/操作说明。保留原 Player/Camera/collision 的真正玩法行为。

B. **真实 RPG 行动**：至少一次可感知的原生成熟战斗/技能或有胜负反馈的挑战，打击/失败/胜利可以通过真实输入和游戏状态辨认，不要只写入 \`quest_state\` 假装战斗。原底座现有实现优先；必要才轻量补齐。

C. **世界触发剧情**：通过已探索的 NPC/场景入口等正常 game trigger 驱动作者批准的 EventActivation，接入现有 NPS Stage 编排；F8 作为开发旁路可以保留，但正式玩家路线不依赖 F8。

D. **玩家可参与剧情**：检查真正可读的手札、继续/暂停声音段、漫画或动态舞台与角色固定回应；保留 StageConductor 纯协议接入和 Host 的状态权限。此 W 允许低成本可识别媒体过渡占位，但**不能冒充已实现高级 AGI 音画**。

E. **结果可见并可恢复**：完成合法检查点后在实际游戏 UI 看到任务/道具/经验/角色回应的反馈；继续移动、保存、离开、重新打开、按场景恢复。阻断条件、跳过、失败、返回地图均有可理解的反馈。不得重复发 XP/奖励，也不得把局部 NPC 回答写成 Canon。

F. **原始 UI 与工具异常治理**：仅修复阻止 W1 游戏真实操作的上游 Dialogue Manager UID/图像/Editor runtime 问题，保留来源和精准复测；别为了插件边缘告警回到无限代码审计。必须标注第三方 sprites/tilesets/font 图片发行许可仍待核实。

## 3. 原创情节与审美边界

为避免无谓等待，可以继续把《霁雨渡·无字的信》作为**暂用原创可玩工作样例**：雨后探索到钟楼、听见钟声、与成年守卷人林听澜互动、检查无字信、通过一项与玩家操作相关的挑战、选择个人回应、返回地图。具体对白/环境/战斗内容按玩家体验和空间逻辑打磨，但**不能擅自把这套世界和角色冻结为正式商业题材**。不要引入《凡人修仙传》等未获授权商业小说人物/地图/对白，禁止未获权利的真人肖像/声线。

W1 的重心是**可玩完整性**。高品质真实 AGI 制片、书法审美、视频与丰富音乐归 W2/W3；运行时 NPC AI 归 W4。不要通过“先必须生成三种视觉风格”卡住 W1。

## 4. 必须执行的实际验证

- Godot 4.7.2 在 Windows 原生项目导入与可操作 GUI，具体版本、执行命令和退出码记录。
- 真实玩家路线必须至少完整走一遍：地图移动→原生 RPG 行动→交互触发剧情→至少两个不同媒介 Stage→检查/选择→Host 合法结算→可见奖励/状态→返回同世界→保存退出后重开。
- 截图/短录屏/玩家操作按键与入口文档落入 PR evidence；不能只有 headless smoke/控制台输出。**人工 GUI 观察与 Owner 体验 GO 另记，不能自审替代**。
- 原始 RPG 运动/战斗/输入/场景转移、原有 NPS 四舞台/异常恢复、Save/Load/Receipt、P2b 业务样本的回归，按受影响路径运行并精确记录 SHA；负例不能重发奖励。
- Windows 独立开机后的用户能知道从哪个菜单开始、怎么打/互动、怎么看任务/物品、如何保存，不能靠 Agent 提示 F8。
- 记录复用上游功能与需要新增代码边界；游戏内容镜头/风格是素材/Scene 配置，不应不断修改中央 Conductor。
- 有必要时真实 Windows 打包到可执行形式；若被上游工具/环境挡住，如实记 BLOCKED，不冒充发布包已通过。

## 5. 完工交付与停止条件

完成 W1 应有：
- 一个**独立 Draft PR**，包含源码、资源、用户路线/操作指南和 exact HEAD 测试证据；
- 完整 \`Spec/Plan/Implement/Documentation\` 或 G07 档案路由，注明新玩家的路径、游戏内反馈、暂用剧情局限；
- 工程 PASS 和实际 GUI 体验截图/录屏，**没有亲自试玩的 Owner 评价仍写 NOT VERIFIED**；
- 独立 exact-HEAD Review，问题必须由本地 Codex 在 PR 内修复，不能自行合并；
- 更新 G07 Plan/Implement 和状态，通知网页端/Owner **停一次**，等待验收/授权再进入 W2。

**如果 #28 尚未独立 Review**：可以在隔离分支准备 W1 并运行，但必须把其上游源风险标为 OPEN，不能写“依赖已审核通过”、不能自行合并到主线。对于实际版权/付费 Provider/成人生成内容/引擎转向，报告真实需要 Owner 授权的事项并停止该相关动作；正常编码/测试失败则自己修复后继续。不要从聊天或者旧版 C01 重新选游戏类型。

**本阶段唯一合格的最终报告核心是：玩家能否真的在 Windows GUI 从起点玩到结局并保存再开？** 如果答案仍是否，W1 没完成，无论自动测试数量有多少。
