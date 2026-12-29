> **历史 Program 快照（H，2026-10-31 归类）**：下文 2026-10-17～23 的“当前/最新/GO/立即执行/旧 PR Draft”只在原日期有效，**不再授予新批次、子 Agent、工作树或自动生产权限**。今日产品与 Owner 有效决定见 [CH0001–0010 SRS](../product/game-design/REQUIREMENTS.md)；本次任务/Claim/实际状态见 [项目 Context](../../governance/project-context.md)与实时 GitHub。内容保留作为历史方案或经审核的方法参考。

# AI 游戏 R2R — 独立 Campaign 对话 × 独立 Git Worktree 的滚动执行方案

**执行选择（Owner 2026-10-22）**：大粒度 R2R 启用 **独立 Campaign 对话＋独立工作树**；大型可拆分任务采用 **Program Lead → 多个并行 Campaign Lead → 各 Lead 自行派出子 Agent** 的两级分工。模型和推理强度按角色/风险/实际可用资源选择，**不再仅限 GPT-6 Luna / xhigh**。本地编码主执行渠道仍为 Codex。

**本文状态：已记录执行约定，初始分支/启动任务可用；独立 Codex 对话与本地 Worktree 是否真的创建，必须根据实际本地运行记录核实。** 这不是已经验收的游戏实现、Windows 打包证据或允许自动发布的指令。

## 当前 RUN 的产品价值调度（Owner 2026-10-22 纠偏，最高优先级）

**首要目标：真实 Windows 包 5–10 分钟连续 GUI 可玩。** 以[唯一 Codex 总控的 PLAYER-FIRST 指令](../execution/r2r-campaign-conversations/START-ONE-CODEX.md)为具体执行控制面。原有 [120 Slice 玩家功能清单（另一个未合并 PR #55）](https://github.com/kingwangking/ai-adult-game/blob/docs/g08-continuous-demo-fast-loop-20261021/docs/program/G08-Long-Run-Playable-Game-Production.md)只作为已有的玩家价值备选任务表，**不再与 R2R 构成另一套独立总控或要求按顺序补所有基建模块**。已实现的源码能力复用，不按 Slice 序号重做。

**当前关键路径**：GAME-I 真正启动/操控 Windows 包→ GAME-P 使同一游戏世界的移动/战斗/任务反馈可玩→ GAME-V 改善这一条路线的地图/UI/音画→ GAME-I 做 NPC、真实存档→OS 退出→Continue 的整链实际观察；GAME-C 先复用当前只读事实 + 两 NPC 已实现/可实现的明显角色差异，真实推理模型缺失不得阻塞基础游戏；BOOK-D 暂停主动扩建知识/合规/Schema，只有 GAME-I 提交明确消费者阻塞才新增对应能力。

**反空转约束**：任何新 Campaign Workstream 都必须绑定 `player_action → actual_godot_screen_behavior → observable_result → (source SHA, evidence or NOT_RUN)`。只有「新协议/测试/命令/PR/Review 数量增加」的 Batch 不计游戏功能进度。约 70% 产品玩法内容、20% 相关缺陷、10% 必需底座是资源倾斜参考；安全相关 P0/P1 的 Save/权限/Canon 验证不能跳过，但普通 Review 与 headless 不能成为游戏开发的主要交付物。**连续两个主 Batch 未增加用户可感知的完整行为**时，Integrator 必须调转为真实玩家路径和现存源码，不得再开同构基建工作。

**对话/工作树保持现状**：真实 Campaign Lead 会话已经存在，使用原会话/工作树继续；不因本次方法纠偏重启五个对话、新建 worktree、复制一套架构或新建 PR。现有 Codex 总控负责自动分派和修复。缺少真实 GUI 工具时明确隔离阻塞并继续可行游戏开发，不能把工具修复无限扩大为产品主线。

## 一、产品与证据权威

1. 既有 [游戏产品愿景](../product/vision.md)、[角色智能目标](../product/character-intelligence-goal.md)、[G08 玩法与剧情冻结](G08-Gameplay-First-Story-Freeze.md)、[W5/W6 游戏体验计划](G08-W5-W6-Playable-Quality-and-World-Depth.md) 与项目根 [AGENTS.md](../../AGENTS.md) 为实际需求/安全权威；本文件只增加 **Agent/对话/Worktree 执行编排**，不重设游戏。
2. 游戏代码真实父基线：[W5 Draft PR #54](https://github.com/kingwangking/ai-adult-game/pull/54)，`daf33e220e4762b8dfefdc3dbc2065ca70743019`，基于 W4 未合并 Draft。已记录 49/49 Cold Import、Windows Debug 候选包，完整打包 GUI / Save→OS 退出→Continue / Owner 试玩仍不能宣称已通过。所有本轮分支必须从此精确基线的 **本规划启动提交**衍生，不能从落后的 `main` 当作已含 W5。
3. 上游知识/内容父基线：[book-dissect R2R Draft PR #39](https://github.com/kingwangking/book-dissect/pull/39)，`8d235a91891222902a67f84fe565564b385f36c5`，其父分支还包含未合并的 S0–S3 #26–#38；Python 合成测试 ≠ 真实模型/版权批准。内容仓库拥有抽取/审校/导出，**不拥有 Godot Host/Canon/Save 写权限**。
4. 复用方法资产：[Spec 执行协议](https://github.com/kingwangking/personal-assets/blob/feature/method-composition-r2r-20261022/methods/software-engineering-execution-model/execution-protocol.md)、[Functional Campaign](https://github.com/kingwangking/personal-assets/blob/feature/method-composition-r2r-20261022/methods/functional-campaign/README.md)、[Wave Scheduling](https://github.com/kingwangking/personal-assets/blob/feature/method-composition-r2r-20261022/methods/wave-scheduling/README.md)、[嵌套 Agent/R2R 组合](https://github.com/kingwangking/personal-assets/blob/feature/method-composition-r2r-20261022/methods/r2r-composition/multi-agent-execution.md)，以及 [R2R Skill 改进候选 PR #3](https://github.com/kingwangking/r2r/pull/3)。这些 PR 当前还是提议/候选，**不声称已安装到本地 Codex**。
5. 本次 R2R Demo READY 最短有效证据：真实 Windows 正常打包界面启动→移动→战斗/任务→NPC→真实 Save→退出进程→Continue→只读回放；在同一合法内部/原创测试世界，两个角色经**真实可运行的模型**对同一问题体现知识、性格与能力差异，并支持有限的多轮记忆/失败降级。技术 Mock 成功不能替代这一证据。

## 二、由一个 Codex 总控自动派发的独立 Campaign Cells

**唯一对话入口：[START-ONE-CODEX](../execution/r2r-campaign-conversations/START-ONE-CODEX.md)。** Owner 只启动总控一次，由总控创建独立工作树、启动各 Campaign 会话/子 Agent 并分发任务；**无需人工分别打开 5 个对话或复制 5 份提示词**。

| Campaign | GitHub 仓库 / 分支 | 工作树（相对 `D:\\Dev\\Repos\\_campaign-worktrees`） | 总控自动分配的第一项交付 |
| --- | --- | --- | --- |
| GAME-I / 主控自身 | `ai-adult-game` / `campaign/r2r-game-integration-20261022` | `ai-game/integration` | Host/Save 单写入、持续集成和真实打包 |
| GAME-P / 自动派出 | `ai-adult-game` / `campaign/r2r-game-playable-20261022` | `ai-game/playable` | 玩家 GUI、战斗/任务和 Save→Continue |
| GAME-C / 自动派出 | `ai-adult-game` / `campaign/r2r-game-character-20261022` | `ai-game/character` | 两个角色的真实模型、多轮质量与降级 |
| GAME-V / 自动派出 | `ai-adult-game` / `campaign/r2r-game-presentation-20261022` | `ai-game/presentation` | UI/音画在真实玩家路径中的体验 |
| BOOK-D / 自动派出 | `book-dissect` / `campaign/r2r-book-export-20261022` | `book/source-export` | 原创/合法资料来源、审核及仅读导出 |

**总控派发规则**：从原有 R2R Program 与产品 Spec 直接构造 scoped task（目标、Owned Paths、输入 SHA、验收、负例、禁止共享写入），优先真实 `spawn_agent`，需要独立持久 CLI 会话时按当前支持能力调用 `codex exec --cd <worktree>`，记录真实 session/agent ID。Campaign Lead 自己再派 Workstream 子 Agent；若工具不支持，报告实际降级，不虚构并行。会话间数据以 Git SHA、PR/Issue 和总控集成记录传递。

**工作树单位**：一条 Campaign 主工作树只由其 Campaign Lead 管理；Lead 真正派出的多个子 Agent 必须使用**互不冲突的 Owned Paths**，若执行器要求独立写入工作目录，子 Agent 自行创建本 Campaign 下的子工作树／Worktree（名称包含 Cell＋Child ID），不得共写同一个 Git Index 或绕过 Integrator 的共享文件保护。Child HEAD/补丁先交 Campaign Lead 整合，不能直接把多个 Child 的提交推入全局集成分支。

**已经落盘的是分支和启动配置时才可称“准备好”；GitHub 分支 ≠ 本地工作树；工作树 ≠ Codex 对话；对话 ≠ 实际子 Agent 已运行。**

## 三、并行边界：单写入者的核心规则

**GAME-I 独占共享修改/最终接线**（其他 Cell 可以发集成申请并附 diff/测试）：

- `project.godot`、全局启动、输入总映射和全局 Theme；
- `FRMWorldLevel`、Host / Runtime/CanonEvent、SaveFileManager/DataManager，游戏世界/存档权威；
- NPSConductor/Ledger、全局剧情进程/奖励一次性发放；
- 公共 DTO/Schema、共享接口迁移、主 regression 清单、发布配置和公共安装包。

**GAME-P 局部所有权**：玩家地图/碰撞、局部敌人与战斗体验、已有合法游戏路线的交互相关小组件和局部测试。共享世界/Save 写入需求必须提交 GAME-I 单独接线；禁止改主状态的所有权。

**GAME-C 局部所有权**：双角色测试样例、独立实际推理 Harness、角色答案标注/评测、Scoped Context/NPC Adapter 的独立文件；可提出 Host 仅读上下文接口 Contract，由 GAME-I 实现/验证。不得借模型建议向 Host 直接写 Canon/Save。

**GAME-V 局部所有权**：新素材、局部视觉效果/演出组合、非共享 UI 子节点、无敏感资产的主题/字体建议和独立场景/截图测试。共享主题、输入或地图根编辑统一交 GAME-I。仅使用合法/授权或原创可发布资源；实际原著改编未获得发行授权时只能内部候选。

**BOOK-D 局部所有权**：`book-dissect` 原有抽取与证明链、严格来源与章节/审核上下文、仅读导出/跨语言数据契约及其独立负例。禁止从原著私有语料直接自动批准游戏运行时；原文/模型/key/私有数据库绝不上传 Git 或发往公开服务。

所有 Cell 第一步必须列出 **Owned Paths / Shared I-only Paths / Test Paths / Input Source Pin**。例如 GUI 独占 Windows 桌面实际输入时，GAME-I 负责排队执行和录证，其他 Cell 在各自 Worktree 运行不会争夺用户前台焦点的 headless/unit 工作；真实 GGUF 内存/GPU 测试同样按照运行资源分配，不能因为有多个 Worktree 就假定硬件可同时支撑所有推理。

## 四、Wave：滚动启动，不等整批关门

```text
短预检：验证 Git SHA、现有 W5 package、源/输出权限和唯一 Host 集成者
      │
Wave 0 — 四条独立可工作的 Campaign 纵横并进
      ├── GAME-P 真实 Windows 打包玩家路线 ──[受桌面资源排队]─┐
      ├── GAME-C 真实双角色模型比较（必要时 CPU/GPU 独占） ─┤
      ├── GAME-V 美术与交互局部资源 / 截图对照 ────────────┤
      └── BOOK-D 法律边界内证据与仅读资产 Contract ───────┘
           ║  GAME-I 提前参与：协议/Host 唯一写入者、追踪运行证据
           ▼
Wave 1 — 按依赖就绪滚动打开（可与 Wave 0 部分并发）
      ├── GAME-I 接可合成路线 + 真实角色只读 Adapter
      ├── GAME-P 下一条更丰富的合法地图/战斗循环
      ├── GAME-C 多轮记忆、失效/时间线/模型断连负例
      └── BOOK-D 导出版本/拒绝版本、消费端本地导入 Smoke
           ▼
Wave N — 扩角色/地图/玩法/演出，局部 HARDEN 穿插其中
           ▼
同一 Windows 包/源码 SHA 的完整真实玩家路径 + 权利/Owner GO
```

**Hard**：GAME-I 不得在未完成权限与验收前把 BOOK-D `Draft/NOT_IN_RUNTIME` 导出升级为合法游戏发布资产；真实模型对比没通过不应阻断纯玩法改进。

**Shared-contract**：源导出 DTO/版本字段由 BOOK-D 与 GAME-I 协商一个版号、测试样例和拒绝条件；冻结后独立实现，最后由 I 接线。

**Integration**：GAME-P/GAME-V 的局部能力可先在独立场景/用例得到 L1，再由 I 集成提升到 L2/L3；绿测不等于 GUI 用户验收。

**Risk/permission**：无版权/发行权仅 HOLD 相关导出和发布路径，原创/已授权小世界测试和普通游戏改进可继续。

**No dependency**：地图战斗、源抽取内部 QA、可独立的 UI 资源可并发推进。

主流程不得等所有 Campaign 完结才启动下一个安全 RUN；也不得只靠多个未合并 Draft 造成假集成。实用策略是每个 Campaign 一条真正独立长期 PR，GAME-I 对共享变更建立明确集成/变更来源账本，定期选取**经局部验收的精确提交**接到受控 I 分支；分支间冲突单独修复，不直接同时写主游戏工作树。

## 五、每个 Campaign Agent 必须实际再派子 Agent

推荐每个 Lead 的三个子职责（数量/并行度按当前 Codex 真正支持和当前本机资源动态调整）：

- **Implementation 子 Agent**：针对一个 Workstream 的专属文件/小规模实现；
- **Focused verification 子 Agent**：跑相应自动测试、真实样本负例和证据，必要时由 I 调度 GUI 资源；
- **Review / repair 子 Agent**：与实现分离的轻量本轮源码 Review；发现 P0/P1 就限域报告并由 Lead 分配修复，安全路径继续；普通 P2/P3 收敛队列化。

允许复用成熟源码、适当增设研究/演出/性能子 Agent，但**不得固定 GPT-6 Luna/xhigh**。模型选取策略：是否真的可用和被授权 → 能否操作必要工具与代码 → 正确性/数据风险 → 复杂度/上下文 → 成本/延迟 → 可用 effort。关键架构、Host Save 及安全检查倾向强推理；明确的小测试/改名/文档可低 effort/脚本。对整个项目没有固定 Agent 数、固定模型数量或强行占满本机 CPU/GPU 的目标。

**若当前 Codex 无法在 Campaign 对话内实际派出子 Agent**：记录 `SUBAGENT_UNAVAILABLE` 和实际工具限制，顺序执行 Scoped Workstreams；不要发明 Agent 或错误标记并行已完成。独立 Campaign 对话与其 Git Worktree 仍可保留，后续能力允许时再启用二级派发。

## 六、快速 Review、修复和 R2R 持续 RUN

每个 Campaign Lead 内部反复执行 `Spec/Plan → 关键成果实现 → focused tests → 独立子 Agent 轻量 Review（若真实可用）→ 修复 → next Ready Workstream`，从 W5 的不足出发产生实物，不因 docs-only 或普通 P2/P3 循环暂停。GAME-I 集成时运行受影响的 Host/Save/NPS/权限负例，然后用最终源码做真实 Windows Debug 包/GUI/保存恢复；只把**真正跑过**的结果标记 PASS，未运行/超时为 NOT_RUN/NOT_VERIFIED，禁止从此前别的提交/假模型推断最终状态。

- P0/P1 的真实不可逆/数据/权限错误阻断其依赖与集成；必要的深度验证不可因速度目标跳过。
- 可以继续的独立 Campaign 不被无关的 P0/P1 阻塞；普通 P2/P3 分 Area 批处理。
- I 从**真实玩家路径失败**反馈到拥有对应源码的 Campaign，必要时调整 Campaign 目标/下一个 Wave。
- 每条 Campaign 的独立对话保持自己的 Source Pin、Owned Paths、Commit/Findings、Next Ready；GAME-I 负责唯一全局产品状态/发布授权，避免多个主 Agent 竞争“当前事实”。
- 每次停止或交接应把结果写入 Git Issue/PR/工作包，确保**不依赖对话隐藏上下文**即可恢复。

## 七、首次执行与当前 NOT_RUN

**仓库自动初始化入口**：`scripts/r2r/Initialize-CampaignWorktrees.ps1`。该脚本只 `fetch` 五条已建立的远程分支、在 `D:\Dev\Repos\_campaign-worktrees` 创建对应 Worktree，**不修改任何当前打开的主工作树、不启动 Codex、不合并、不删除文件、不联网下载模型**。脚本必须由本地 Codex/用户实际执行，返回路径、branch、HEAD 证据；当前远端计划完成不代表脚本已跑。

**总控自动启动顺序**：总控 GAME-I 先快速冻结共享缝隙，随后用当前实际可用的 Agent/CLI 创建 GAME-P/GAME-C/GAME-V/BOOK-D 独立会话；由各 Campaign 自行派子 Agent，不需要 Owner 逐一打开。实际前台 GUI/模型硬件争用由 GAME-I 排队，不以“统一等待”的方式冻结代码生产。

**待核验/待完成**：脚本执行及本地 Worktree 数量，总控与各子 Campaign 会话真实创建、每个 Lead 子 Agent 实际派发、本地真实 GGUF、Windows 打包整链、合法资产接线、独立审查/Owner READY，当前全部不得据规划声称 PASS。

本文件只为 R2R 从 Campaign 扩展到全局 READY 提供**复用分工/调度**；超长能力图与下一批任务仍以 [上游 R2R 60 Slice 程序](https://github.com/kingwangking/book-dissect/blob/feature/r2r-ready-program-reset-20261022/docs/program/r2r-game-readiness-program.md) 为对照，不将本地游戏任务自动委派到上游网页 Agent。
