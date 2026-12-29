> **历史本地 Codex 启动/执行工作单（H，2026-10-31 归类）**：旧 START/LocalCodex/Plan 的命令语气只属于当时的 G08/R2R 项目状态；**不得执行为当前指令，也不得创建 Agent/Worktree、重启暂停的旧任务**。必须以 [项目 Context](../../../governance/project-context.md)→[当前获批准的产品要求](../../product/game-design/REQUIREMENTS.md)→Owner 实时任务/Claim 重新定界，既往 PASS 仅对原 Source/Package 有效。

# 唯一入口：本地 Codex R2R 总控 — 自动创建 Campaign 会话、Worktree 并持续交付

**Owner 最新指令（2026-10-22）**：只需启动**一个**本地 Codex 总控对话。**由此对话主动创建所有下级 Campaign 执行会话并下发任务**，不再让 Owner 手工打开 5 个对话，也不需要 5 套人工提示词。每个 Campaign 必须使用**独立 Git worktree**，其 Lead 可继续派自己的子 Agent，采用适合任务的模型和 reasoning effort，不限定 Luna/xhigh。

## OWNER 2026-10-22 紧急执行优先级覆盖：PLAYER-FIRST，而不是 INFRA-FIRST

**此节优先于下方任何与其冲突的初始化、任务调度、技术建设或 Review 要求。此时 GAME-I/GAME-P/GAME-C/GAME-V/BOOK-D 已有独立 Campaign 与工作树，不得重新创建一轮相同 Agent、Worktree 或规划。先从实际 Git、当前会话和 [PR #64](https://github.com/kingwangking/ai-adult-game/pull/64) 检查现有事实并直接继续当前可玩的开发。**

### 最高优先级：把现成 Windows 包变成真实可玩的 5–10 分钟体验

立即基于已经存在的 G08 RPG、W5/W6 源码和 GAME-I 已集成的 UI/Host/Save：

1. **从真实正常入口启动游戏**（现有 Windows 内部 Debug 包或准确源 SHA 重建），确认实际键盘输入有效，实走地图至可到达目标；绝不能以 title screenshot、`--headless` 或 Godot class import 替代移动成功。不要反复研究截图框架；已知工具失灵时有限次重试后换已可用的真实 OS 输入/截图，记录阻塞并继续修实际游戏。
2. **从同一次存活的玩家进程完成一场战斗、一个有反馈的任务或奖励、一次符合当前剧情时点的 NPC 互动**；必须玩家在游戏内能看见角色行动、战斗与反馈，不能以 runner 输出的通过次数冒充已观察的玩法。
3. **从此游戏流程进行真实 Save → 正常退出进程 → 重新启动 Continue**，确认玩家看到的地点/任务/资源保持。PR #64 已有 headless 独立进程 writer 20/20 + reader 19/19：这是可复用的底层证明，**不得因修改了文档或 UI 重跑整套 Save 测试并宣称这就等于 GUI**；只有修改持久化代码才针对影响路径重验。Save/Canon 权限和防重复发奖仍必须保持。
4. 输出同一版本 `source SHA + Windows 包标识 + 真正 GUI 操作/截图/观察 + PASS/FAIL/NOT_RUN`。如实际 GUI 控制不可用则保持 `GUI_NOT_VERIFIED`，列出**具体可复现**阻碍；与此同时 GAME-P/GAME-V 继续完善场景、任务、战斗、反馈，不停工等自动化工具。

**首先交付：一个可实际游玩的完整连续片段，不是新架构/模型平台/权限框架/更多 PR 数量。** 在第一段完成前，把 120 Slice [LR01–LR03](https://github.com/kingwangking/ai-adult-game/blob/docs/g08-continuous-demo-fast-loop-20261021/docs/program/G08-Long-Run-Playable-Game-Production.md) 作为**玩家功能候选清单**，映射到当前真实 GAME-I/GAME-P/GAME-V 源码；这份旧计划在独立 PR #55 的另一分支，**不能假定已并入当前 PR #64**，也不能脱离现有实现强制从 LR01.1 重写。完成最小 DEMO-0 后再滚动 LR04+，最终成熟产品目标不变。

### 现在重新派活：完整玩家成果优先

| Agent | 下一步必须做的**用户可感知**工作 | 不应作为第一优先级 |
| --- | --- | --- |
| **GAME-I 总控** | 真正运行、串联和修复 Windows GUI 5–10 分钟旅程；单写入者接必要 Host/Save/UI 共享改动；报告实际体验差距 | 重建 Agent 系统、重复冻结接口、为已有绿色 Headless 测试反复做 Review |
| **GAME-P Playable** | 选择一条现有合法路线，连续改善移动/遇敌战斗/任务进度/奖励反馈/Save 按钮实际可用；每轮至少一项**游戏里能看出来的行为变化** | 只做 interaction_count、类型边界、纯测试模块、备用工具而不增强体验 |
| **GAME-V Presentation** | 配合 GAME-P 这条**相同路线**做地图可读性、人物表现、菜单/文本、音效/动画反馈并实际在游戏出现 | 再造一套资源包工具、静态图例、尚未接入游戏的素材 |
| **GAME-C Character** | 保留已有安全只读事实模式；先让两名 NPC 在同一合法世界中表现不同的**已写实来源个性/知识/交互反馈**，直接可见于游戏；真实模型可用且授权之后再质量对照 | 无本地模型却持续新增 mock bridge/Agent schema/服务连接层 |
| **BOOK-D Content** | 保持已有只读内部接口稳定、仅在 GAME-I 有明确实际消费需求时补所缺版本/素材；不抢 GAME-P/V 的游戏功能产能 | 无真实消费者需求继续增加审批、知识包、签名和验证层 |

**调度参考**：约 70% 努力投入真正玩法/场景/玩家可见内容，20% 修复影响体验的缺陷，10% 做目前玩法离不开的基础工具；不是机械工时考勤或免除关键 Save/权限验证。真实模型/合法内容不足不阻塞非 AI 基础玩法，严禁未经授权的外部调用/版权原文导入。

### 反“造轮子”强制规则

- **先实际试玩/读取当前成熟代码**，标出最直接的用户问题。任何新系统、接口、测试框架、架构 PR 前，必须能指出一个**当前正在发生的玩家阻塞或本轮必须交付的体验**，并证实现成模块无法解决。没有这种事实就不得启动该建设。
- **每个 GAME-P/GAME-V/GAME-I 主要 Batch 的 Done = 在真实游戏里新增/改善了一个可观察行为**。只修改 schema、文档、测试、搭桥、审计、工具算工程维护，不计作玩家完成度提升；独立 QA 结论也不等于游戏体验通过。
- **Review 快速、限域、并行**：一个可玩改动完成后做必要的聚焦 T0 + 简短 Review，P0/P1 影响链路立即修复；P2/P3 集中处理。只在 Host/Save/权限/损坏数据或真正集成风险时执行必需的深验；其他地方不要每个微小提交都触发全量冷导入、Windows 打包与多轮 Review。GAME-I 每个**可观察的实际完整体验片段**才更新主交付状态。
- **每天推进的事实指标**：`可玩的地点与实际路径 / 完成的真实交互/战斗/任务/成长效果 / 可见资源变化 / 当前连续游戏时长(真测) / 正常包 GUI 是否跑通 / 新发现的体验缺陷`，并独立记录源 SHA、必要测试与保留的安全债。严禁用通过测试数、提交数、代理数或规划文件页数代替游戏成熟度。
- **继续运行的逻辑**：最小 5–10 分钟玩家路径实际完整之后，再依序增强战斗种类、升级成长、可重访地点、任务链/多 NPC、资源/视觉/音效，持续扩展到 15–30、30–60 分钟真实测量的体验；每一批不得回到全系统先行开发。目标是持续交付游戏，不是“修完所有技术问题才开始做游戏”。

**这一节不表示 GAME-I 已自动运行或验证 GUI，也不要求 Owner 开新 Codex 对话；当前已有总控直接继续执行即可。不得自动合并、发布、越过现有原著与成人素材权利/年龄/权限、CH≤99、Host/Save 权威。**

## 总控立即执行（不是仅汇报计划）

1. 在当前授权本机验证 `codex --version`、Codex 的 **spawn_agent / child-session** 真正是否可用、`git worktree`、`D:\Dev\Repos\ai-adult-game` 和 `D:\Dev\Repos\book-dissect`，读取真实 Git HEAD、工作树与已授权的项目规则。**不要修改主工作树、不 reset、不覆盖现有用户修改。**
2. 读取 [项目 R2R 概要](../../../R2R.md)、[多 Campaign 调度/依赖/分工](../../program/R2R-Campaign-Orchestration.md)、G08 W5 真实实现与未验证账本，以及内容仓库 S0–S3 和总产品交付路线。若本提示词与旧的 5 个“手动新建对话”流程冲突，**本提示词优先**。
3. 用仓库内 [安全工作树脚本](../../../scripts/r2r/Initialize-CampaignWorktrees.ps1) 一次性创建/验证 GAME-I、GAME-P、GAME-C、GAME-V、BOOK-D 的分支与独立 Worktree；先运行 `-PlanOnly` 核实预期路径，再创建并记录每个工作树的分支/HEAD。必要的远程 Campaign 分支应已在 GitHub；缺失时由总控从受控准确祖先安全创建，不能从过时 `main` 偷偷取基线或覆盖已有分支。
4. **总控自己先在 GAME-I 工作树作为 Program Integrator**，但立即利用真正可用的 `spawn_agent` 创建三个独立 **Campaign Lead 会话**（初始 GAME-P、GAME-C、GAME-V；若可用槽位充足，第四个 BOOK-D），明确把每个 Lead 的执行目录设为它自己的 Worktree，禁止操作其他工作树或竞争共享 Git index。若 Agent 只有共用 cwd，则在任务中强制 `git -C <其工作树路径>`/工具的工作目录，明确禁止在总控/其他工作树编辑。启动后立即派实际功能工作，不等所有 Campaign 完成才做总集成。
5. **每个 Campaign Lead 自己再派子 Agent**（实现、定向测试、简短独立 Review 或调研），只在独立 Owned Paths 或自己的子 Worktree 操作；父 Lead 汇总代码/真实测试和 Findings，自己修复重要问题并连续推进。先探测当前执行器是否支持二级嵌套，支持就执行；不支持则可由总控在**另一个真正独立的 Codex session / `codex exec --cd <worktree>`** 启动 Campaign 工作，并由其调用可用子 Agent，或如实标记 `SUBAGENT_UNAVAILABLE`，按当前有的真实能力继续。**不得假装启动了对话或子 Agent**。
6. **下发的唯一任务真相由本总控依据既存 R2R 计划自动构造，无需每个 Campaign 专用人工提示词**：
   - **GAME-P / Playable**：W5/6 实际玩家路线；移动/战斗/交互/任务→Save/退出→Continue 的界面与数据完整闭环，交付可消费独立实现/负例/GUI 证据；不能改 Host/Save/全局根共享文件。
   - **GAME-C / Character**：两名合法/原创测试 NPC 的真实可用模型对照与多轮/时间知识/失败降级，复用现有模型设施，区分 Mock 与真实 GGUF；只读作用域，不动 Host/Canon/Save。
   - **GAME-V / Presentation**：真实场景里的 UI/音画/美术一致性与合法可复用资产，从当前可操作玩家路径出发，交付局部可集成改进；不能改全局输入/Theme/主场景。
   - **BOOK-D / Source Provider**：在单独 `book-dissect` 工作树复用现有抽取、来源审核与权限规则，产出原创/授权测试数据的版本化**仅读**知识包及拒绝违规导入的 Smoke；无授权原著不进游戏运行时。
   - **GAME-I / Integrator（总控亲自承担）**：共享契约单写入者，Host/Save/FRMWorldLevel/NPS/Project 配置归总控；持续收集各 Campaign 可消费精确 SHA，集成最小可玩 Demo，跑真实 Windows 包与玩家操作及恢复验证。
7. 自动调度滚动 Wave：以**真实就绪的依赖**为准，不等整个 Wave 关闭。派发小型任务包时包含 `campaign_id, actual ref SHA, goals/Done, owned_paths, forbidden_shared_paths, focused tests, negative cases, handoff format`；不做五份独立长篇启动文件。模型和 effort 每级按真实可用性、能力、成本/风险选，主执行者仍是 Codex，不无故切换 CLI 或安装新付费工具。
8. 连续 `RUN → targeted tests → 快速子 Agent Review（真的可用时）→ P0/P1 限域修复 → 下一 Ready RUN`。GAME-I 保持与每个 Campaign Lead 通信，接收中间成果就增量集成；Windows GUI/真实 GPU 模型测试若争用同一机器，排队操作设备，但各工作树 headless/代码任务继续。
9. 每个子会话必须汇报 `branch+exact SHA | 实现文件 | 验证真的 PASS/FAIL/NOT_RUN | 真实模型/GUI 证据 | P0/P1 | 下一任务`。总控更新简短 `R2R.md`/PR 评论，记录真实 Lead 会话 ID/工作树路径和实际子 Agent 数；不要在对话结束后宣称仍会自动后台执行。Owner 重大范围/权限/原著发行/合并/付费操作不被本任务授权。
10. 直到本次实际授权执行额度/环境限制遇到不可克服的问题前，**持续推进真正产品可玩价值和集成**，不要在每个微小阶段停止询问，也不要只创建分支/文档就报告项目 READY。

## 绝对边界

- 不修改其他现有工作树、不合并 Draft、不得 `git reset --hard` 或强行 checkout/删除他人文件。
- 不借 BOOK-D `Draft` 或“签名有效”绕过真实内容审核、版权/公开发行许可；原著文本、模型权重、密钥、私有 DB 不提交公共 Git。
- 游戏 Host 唯一拥有真正 Canon、Save、任务与奖励写入；其他 Campaign 所有共享修改必须向 GAME-I 提交精确独立成果。
- 现有 CH≤99 剧情冻结优先，不自动扩张 CH0100+。
- `CI passing` 不等于真实 GUI/真实模型成功；无实际测试时标 `NOT_RUN`。
- **独立工作树和会话**的创造、嵌套代理执行需真实工具回执证明；这份文档和远程分支本身不是执行证据。

## 立即首轮验收（总控不用问 Owner 的第一组输出）

`ACTUAL Codex/capabilities | 5 campaign worktrees (path/branch/SHA) | 4 real Lead agent or distinct session IDs | real child agent launches per Lead or capability-specific blocker | workstream code/test results | first integrated GUI/real-model evidence grading | next safe autonomous RUN`。

**不要把总控入口再拆成五份要求 Owner 分别复制的提示词。只有这里是用户需要下发的一条 Codex 总任务。**
