> **公开阅读版 · 代码和文档快照。** 未包含媒体资产、私有历史或完整运行资源；见 [公开版说明](PUBLIC_SNAPSHOT.md)。

# AI 游戏｜Godot RPG 项目

> **项目现行导航（导航更新：2026-12-14；State 是日期快照）**。本仓库是 AI 辅助制作的**真实可玩 RPG 游戏项目**，不是通用 Agent Framework、单纯的 NPC 聊天系统，也不是历史测试记录的汇总仓库。AI、Spec、多 Agent 与 R2R 服务于传统成熟游戏制作流程。原来的长 README 已按原字节[归档](docs/archive/legacy-entrypoints/ROOT-README-pre-20261031.md)，其中旧 PR/包/阶段结论只代表当时。

## 开始阅读

| 需要解决的问题 | 当前权威入口 |
| --- | --- |
| 项目 Norms / View / State / Task / Evidence | [项目原生上下文](governance/project-context.md) |
| 我是哪位 Agent，当前可做什么 | [根 AGENTS](AGENTS.md) → [五步入场](governance/agent-onboarding.md) → 本角色规则 |
| 现在设计什么游戏、哪些批准了 | [产品设计入口](docs/product/game-design/README.md#current-role-route) → [SRS](docs/product/game-design/REQUIREMENTS.md) → [CH0001–0010 已认可设计审查](docs/product/game-design/GCH-OPEN-01-DESIGN-REVIEW.html) |
| 真实 Godot 系统/源码在哪里 | [As-is 模块视图](governance/project-view.md) → [工程使用入口](docs/development/README.md) |
| 当前进展、主要缺口及下一步 | [当前状态快照](docs/status/current-state.md)，并**再次核对实时** [Issues](https://github.com/kingwangking/ai-adult-game/issues) / [PRs](https://github.com/kingwangking/ai-adult-game/pulls) |
| 各类设计、研发、资产、历史证据如何查 | [文档总导航](docs/README.md) |
| 旧 R2R/G07/G08 执行和 Windows 证据 | [历史索引](docs/archive/README.md)、[执行证据入口](docs/execution/README.md) |

## 仓库目录地图

下表覆盖当前 `main` 跟踪的根目录与文件。按具体任务再进入相应的专业入口；目录存在不表示其内容已获生产或发布批准。

| 根入口 | 内容与用途 | 继续阅读 / 边界 |
| --- | --- | --- |
| [AGENTS.md](AGENTS.md) | 项目 Agent 统一入口、规则和角色路由 | 当前岗位规则见 `docs/agents/`；它不复制实时任务状态 |
| [README.md](README.md) | 项目身份与最快阅读路径 | 本页只作导航，详细工程、产品和历史事实留在对应权威处 |
| [.agents/](.agents/) | 仓库级 Agent 支持资产 | [engineering-reuse Skill](.agents/skills/engineering-reuse/SKILL.md)；按需路由，不表示运行时自动载入，也不是角色规则权威 |
| [.github/](.github/) | GitHub 配置和仓库工作流 | `workflows/`；不取代任务授权与分支门禁 |
| [apps/](apps/README.md) | 当前游戏应用源码目录与导航 | 进入 [Godot RPG 工程](apps/rpg-godot/)；工程、产品边界与上游模板说明见该入口 |
| [docs/README.md](docs/README.md) | 11 个文档家族的总导航 | 按职责进入工程、产品、愿景、执行或历史资料 |
| [experiments/](experiments/) | `qixuanmen-q0/` 技术试验 | 试验目录不自动成为正式游戏实现或产品批准 |
| [governance/](governance/) | 项目上下文、结构视图、入场、协作和交付规则 | `project-context.md` 组织 Norms / View / State / Task / Evidence |
| [scripts/](scripts/) | 项目维护、门禁和证据脚本 | 根目录含 `Test-EngineeringPrGate.ps1`、`Test-StabilityEvidence.ps1`、`Verify-EngineeringEvidence.ps1`；`assets/` 提供资产操作，`r2r/` 保存并行工作工具；历史脚本不自动启动任务 |
| [R2R.md](R2R.md) | R2R 方法入口和旧自动调度撤销说明 | 历史 Campaign 计划和证据见 `docs/program/`、`docs/execution/`、`docs/archive/` |
| [.gitattributes](.gitattributes)、[.gitignore](.gitignore)、[.lfsconfig](.lfsconfig) | Git 属性、忽略与 LFS 配置 | 这些文件描述版本/存储行为；被忽略不等于可删除 |

## 当前产品与工程边界

- **现行产品设计入口**是 [SRS 与 GDD v1.6-review](docs/product/game-design/README.md#current-role-route)：SRS 的 CH0001–0010 指定模块审查与 Owner 已明确采纳的设计方法按各自范围生效；完整 GDD v1.6-review 是 `DRAFT FRAMEWORK / NOT OWNER-APPROVED`，仍标 `OWNER_FINAL_REVIEW_PENDING`。只有 CH0001–0010 指定范围内明确标记的决定获限域认可；其余 `PROPOSED / NEED_DESIGN`、后期数值与未批准镜头不得直接启动生产。
- 游戏现有 [Godot 工程](apps/rpg-godot/project.godot)，包含地图、玩家互动、Host/Canon/Save 与 NPS 的历史技术基础；**源代码存在、PR 已合并 ≠ 当前模块已经真实可玩或美术已验收**。既有素材与代码可在年龄、来源、许可和批准范围内复用。
- 工作按 **Owner → WEB-DESIGN → WEB-ART →（如需技术加工则 DOT）→ GAME-I/Codex → 真实游戏测试/Owner 验收**的专业责任链协作；WEB-ART 与 DOT 均可在获授权时直接向受控本地 shared 池交付，DOT 不是固定中转。只有 Owner 能决定正式批次、主要产品/美术取舍、受保护的合并与发布；旧自动化/美术生产不自动恢复。
- Host 是世界事实、Canon 结算和存档权威；NPC Agent 仅在合法授权范围提供可选增强。未成年角色只作非性化叙事，受保护小说、私有媒体或密钥不可未经授权公开传播。内部研究不等于商业改编/发布许可。
- **不要把源工程模板的 README** [`apps/rpg-godot/README.md`](apps/rpg-godot/README.md)（上游 2D Top-Down Template 说明）直接当作本游戏的玩法、发行或运行验收文件。项目命令及实际包证据按 [工程入口](docs/development/README.md)选择。

## 版本与审核

GitHub `main` 是已合并代码、受控规范与版本来源，但同一树中的 `DRAFT` 文件不会因合并自动得到 Owner 的产品批准。当前任务/Writer/Claim/分支以具体 Issue/PR 精确 HEAD 为准；Slack 负责即时沟通，不能代替交付、Review 或 Windows 实测。

本项目的成功标准是**真实 Windows 游戏中完整、可理解、可操作、有质量的玩家体验**，不是截图、母图、PR、文档或自动测试数量。
