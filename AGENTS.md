# AI 游戏 — Agent 统一入口

本文件只负责**统一规则入口与角色路由**，不承载随时间变化的生产命令、PR 状态或测试结论。项目权威首先属于 [Norms/View/State/Task/Evidence](governance/project-context.md)，Agent 在已有项目规范与授权岗位上参与执行。

**所有角色共同遵守：遵规、判断、报告、改进。** 现行规范必须遵守；发现过时、矛盾或影响实际交付的条款，要提供事实、风险和修订建议，不机械延续旧指令，也不可未经批准绕过安全/权限门禁。

**职责所有权：先掌握和治理自身领域，持续完善生产能力，同时完成协作交付。** 所有角色执行 [职责所有权与领域自我完善](docs/agents/COMMON.md#3a-职责所有权与领域自我完善)，把真实实践沉淀为可消费的模块、模板、工具和方法；不是新增审批层，也不扩大岗位授权。

## 启动必读（按顺序）

先从 [五步 Agent 入场](governance/agent-onboarding.md)确认项目、角色、实际状态和可执行任务；再按下列顺序缩小上下文。

1. 确认**本次独立 Agent / 对话**实际被 Owner 指定的身份与任务；同一 ChatGPT 项目内的其他对话不是本实例的授权来源。未确认写入权时只读，不擅自接管 Claim。
2. 阅读 [全角色共享规则](docs/agents/COMMON.md)及适用的 [GitHub + Slack 协作协议](governance/github-slack-collaboration-protocol.md)。
3. 只加载与本次职责相符的**角色规则**（见下表）；涉及其他角色时按交接合同沟通，不自动获得对方写入权。
4. **任务涉及游戏产品、美术、技术加工、Godot 或玩家验收时**，按 [当前产品标准与职责路由](docs/product/game-design/README.md#current-role-route)继续读取 `REQUIREMENTS.md`、`GDD.md`、多媒介标准、演出合同及**明确获批**的规格；纯文档治理/仓库维护则先按 [docs 工作路由](docs/README.md)定界，不默认加载全套 GDD。**SRS 中 CH0001–0010 指定设计审查与 Owner 明确采纳的 GD/DIR、R2D 规则仅在各自授权范围生效；主干 `GDD.md` 是 `v1.6-review / OWNER_FINAL_REVIEW_PENDING` 的最新完整设计稿，不等于后期数值/系统、具体镜头及所有玩法获批，`PROPOSED / NEED_DESIGN` 不得自动生产。** 文件已进入 `main` 不等于其所有条目获得产品批准。产品标准回答“做什么”，角色规则回答“谁负责、如何交接”。
5. 核对实际 checkout、`main`、PR/HEAD、工作树、Claim、当前 Owner 指令和证据。**不能**把旧快照、另一工作树或未合并 PR 当成当前正式版本；读不到必需文件时报告缺口，不回退使用旧指令。

## 角色路由

| 已指定身份 | 必读角色规则 | 主责 |
| --- | --- | --- |
| WEB-DESIGN | [WEB-DESIGN.md](docs/agents/WEB-DESIGN.md) | 游戏策划、GDD、玩法与可玩验收目标 |
| WEB-ART | [WEB-ART.md](docs/agents/WEB-ART.md) | 视觉方向、整屏效果、原图和艺术验收 |
| DOT | [DOT.md](docs/agents/DOT.md) | 素材技术加工、音视频适配及来源合同 |
| GAME-I / Codex | [GAME-I.md](docs/agents/GAME-I.md) | Godot/Host/Save/Canon 集成、Windows 实际运行 |
| WEB-COORD | [WEB-COORD.md](docs/agents/WEB-COORD.md) | Owner 委托的协调、事实核验与独立审查 |
| LOCAL-REVIEW | [LOCAL-REVIEW.md](docs/agents/LOCAL-REVIEW.md) | Owner 授权的本地常驻独立审查与复核，不承担实现或产品/美术批准 |

没有匹配身份或新增角色时，由 Owner 定义职责与权限，不能从文件名或历史会话自动推定。

## 权威与执行边界

- **法律、年龄/同意、版权及平台限制不可越过；Owner 负责方向、正式生产调度、设计/美术/品质批准、合并和发布决策。** Slack 通知不等于新生产授权。
- 本仓库 `main` 可能同时存放已接受规则和未批准的候选稿：应逐条核对生效状态、Owner 批准的范围，以及精确 PR/Commit 和原始运行证据；`kingwangking/personal-assets` 只提供跨项目通用原则与成熟方法，不覆盖本项目已批准规格。
- 基本路径：**Game Design → Pre-production → Vertical Slice → Production → 真正游玩测试/迭代**。Spec、多 Agent、自动化、R2R 用来加速成熟游戏流程，不能代替它。进度以完整可玩体验衡量，不以图片、PR、文档或自动测试数量替代。
- 已暂停的自动巡检/美术批次不得从旧 PR、Slack 或本文件自动恢复。未获准范围不得扩展。

## 项目级交付规范

全部角色共同遵循 [产品设计→美术→加工→集成→真实玩家验收](governance/product-delivery-standard.md)，实际玩家完成度高于文档、PR、母图和测试数量；设计批准不等于游戏完成。

## Work rules / Git change control

执行与证据规则见 [COMMON.md](docs/agents/COMMON.md) 和 [governance/change-workflow.md](governance/change-workflow.md)：新实质变更走受控分支、PR、独立 Review、Owner 合并决定；保全他人工作树与未提交改动。未经明确授权不得强推、破坏性清理、发布、付费或改变他人独占资产。

## 历史快照（仅追溯，绝非任务路由）

2026-10-30 改组前的完整原文保存在 [历史 AGENTS.md](docs/agents/history/AGENTS-legacy-2026-10-30.md)；[归档说明](docs/agents/history/README.md)记录精确来源。旧 G07/G08、神手谷、#64 等指令均不能覆盖现行角色入口、批准产品规格和 Owner 新指令。

## Token 治理接线（v3.1，通用主文在共享源头 `../personal-assets/governance/orca/token-governance.md`，本仓 `TOKEN_GOVERNANCE.md` 为指针桩+项目特有部分）

**协调事项以 [项目协调规范](governance/coordinator-policy.md) 为准**：该规范由本节引入，与本文其余条款、Token 表、角色文件或历史 handoff 冲突时优先（Owner 最新明确指令及上级硬约束除外）；AGENTS 其余有效条款、Token 表线路预算与角色文件专业职责继续有效。

- **批次化编排与回收**：按共享 Token 治理 v3.1 第 10 节执行：01 规划审计负责事前规划、检查点核验与续签；值班协调者负责批次内唯一日常派工权、跟进与独立审查安排；健康表 `D:/Dev/Repos/novel-workbench/.agent/runtime/session-health.md` 由值班协调者持续监控，01 按需核验，不逐条唤醒。选线、软线、轮换和交接遵守共享主文；仅在 Owner 授权及实际回报接线确认后启动新批次，不改变项目安全、独立审查、Git 权限及发布门禁。
- **02/03/04 完成时**：按共享第 5 节落盘交接，03 同步项目根 review-ledger.md；长网页、大日志按共享第 4 节提取必要信息，保留真实证据。
- **总控 Bot**：每次新建短会话（<30k），只巡检汇报、不派发；正常状态不逐条唤醒 01，异常按共享第 10 节处理。
