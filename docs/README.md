# 文档总导航｜L0–L4 + Evidence / History

**本页是路由，不是任务派单或第二份状态表。** 历史版索引[逐字归档](archive/legacy-entrypoints/DOCS-README-pre-20261031.md)，其过期 “Current PR64/神手谷/2026-10-27” 不再拥有当期优先级。生效权威与维护规则按 [Project Context](../governance/project-context.md) 执行。

## 自上而下找到本次工作

| 层/事实面 | 应读取的**唯一或首要**入口 | 负责回答 |
| --- | --- | --- |
| **L0 · 项目准则** | [根 AGENTS](../AGENTS.md) | 项目是什么；不能越过什么 |
| **L1 · 项目共同规范** | [COMMON](agents/COMMON.md)、[协作协议](../governance/github-slack-collaboration-protocol.md)、[产品交付标准](../governance/product-delivery-standard.md) | 规则、交接、证据及授权 |
| **L2 · 专业角色** | [WEB-DESIGN](agents/WEB-DESIGN.md) / [WEB-ART](agents/WEB-ART.md) / [DOT](agents/DOT.md) / [GAME-I](agents/GAME-I.md) / [WEB-COORD](agents/WEB-COORD.md) / [LOCAL-REVIEW](agents/LOCAL-REVIEW.md) | 本次角色职责、输入输出和禁区；**只加载自己的** |
| **L3 · 实时任务** | [State 快照](status/current-state.md) → 实时 [Issue](https://github.com/kingwangking/ai-adult-game/issues) / [PR](https://github.com/kingwangking/ai-adult-game/pulls) / 确切 HEAD + 当前 Claim | 谁负责什么、在哪个分支、进度/阻断/版本 |
| **L4 · 专业工程合同** | 以下按任务分类，不默认全部读取 | 当前任务怎样按已批准产品/系统规格正确完成 |
| **E · 原始证据** | [执行证据目录](execution/README.md)、PR Reviews、源/产物 SHA、合法受控素材 | 到底做了/测了什么 |
| **H · 历史** | [历史索引](archive/README.md)、[旧 Program](program/README.md)、Git 精确旧提交 | 当时为什么这样做；**不是今日工作单** |

**项目原生事实面**：[Norms / View / State / Task / Evidence](../governance/project-context.md)、[As-is/To-be 模块视图](../governance/project-view.md)、[五步 Agent 入场](../governance/agent-onboarding.md)。项目事实留在项目，不由 Agent 角色规则、聊天记忆或个人资产库另建一份。

## L3 已确认任务 → L4 按职责选读

| 任务 | 最少专业资料与真实消费位置 |
| --- | --- |
| 产品定位、关卡、任务、NPC、核心游戏循环 | [当前产品路由](product/game-design/README.md#current-role-route) → [SRS](product/game-design/REQUIREMENTS.md)、[获认可模块设计](product/game-design/GCH-OPEN-01-DESIGN-REVIEW.html)；[GDD v1.6-review](product/game-design/GDD.md)是主干当前完整设计稿，但 Owner 最终审查及显式 `PROPOSED` 项仍独立受控 |
| 美术方向、人物、地图、UI/UX 表现与镜头 | [SRS/已认可设计](product/game-design/README.md#current-role-route) → [美术生产与视觉基线主入口](production/art/README.md) → [多媒介规范](product/game-design/MULTIMODAL-ART-STANDARD.md)、[模块演出合同](product/game-design/GCH-OPEN-01-PERFORMANCE.md)；具体素材仍须 WEB-ART/Owner 批准 |
| DOT 技术美术/音视频加工 | 已批准视觉 Target/原件/Manifest + [多媒介/演出合同](product/game-design/MULTIMODAL-ART-STANDARD.md) + 真实 Godot 消费接口 |
| Godot 游戏/界面/流程实现 | [开发导航](development/README.md) → [项目视图](../governance/project-view.md) → [产品需求](product/game-design/REQUIREMENTS.md)、[架构索引](architecture/README.md)、必要源码/测试 |
| 程序工程质量目标、配置生产能力与持续治理 | [质量标准](development/program-engineering-quality.md) → [当前评估与执行包](execution/game-i-engineering-quality/Documentation.md)；稳定准则、日期快照和实际工程缺口分开 |
| Host、Save、Canon、NPS、可选 NPC Agent | [架构与实现区分](architecture/README.md) → [主工程源码](../apps/rpg-godot/) / [现有测试](../apps/rpg-godot/tests/) |
| Windows/GUI、存档、完整玩家体验验证 | 目标 PR exact HEAD + [制作/验收标准](../governance/product-delivery-standard.md) + 同源 Windows 包、操作与外部证据；历史包 PASS 不外推 |
| 规则/目录治理、跨 Agent 协作与独立审查 | [治理入口](../governance/README.md) + 本次授权 Issue/PR/Claim + 相关事实/源码 |

## 各文档家族的权威边界

| 家族 | 入口和用途 | 权威边界 |
| --- | --- | --- |
| [`agent/`](agent/project-map.md) | [兼容项目导航](agent/project-map.md)、[工具/Skill 状态](agent/skills.md)；例如仓库内的 [engineering-reuse Skill](../.agents/skills/engineering-reuse/SKILL.md) | `project-map.md` 路由至 `governance/project-view.md`；`skills.md` 记录安装与适用状态，不定义岗位权限或实时 Claim |
| [`agents/`](agents/COMMON.md) | [COMMON](agents/COMMON.md) 与根 `AGENTS.md` 指定的角色规则，例如 [GAME-I](agents/GAME-I.md)、[WEB-DESIGN](agents/WEB-DESIGN.md)、[WEB-ART](agents/WEB-ART.md)、[DOT](agents/DOT.md)、[WEB-COORD](agents/WEB-COORD.md)、[LOCAL-REVIEW](agents/LOCAL-REVIEW.md) | 当前共享规范和职责边界；`agents/history/` 只作追溯，旧命令不可执行 |
| [`architecture/`](architecture/README.md) | 系统结构、逻辑边界及架构合同 | 描述应与当前源码的 As-is 核对；计划状态不等于实现 |
| [`archive/`](archive/README.md) | 旧入口、原文和历史材料的归档/追溯路由 | 历史相对链接可能在原位移动后失效；不改其历史原文、不自动重启旧任务 |
| [`development/`](development/README.md) | 实际工程、工具、程序生产和验证入口 | 当前工具/命令以已核对的源码与任务证据为准 |
| [`execution/`](execution/README.md) | Spec、Plan、Implement、Documentation 和原始交付证据 | 已完成的 Campaign/任务是历史，除非有新授权，不自动运行 |
| [`product/`](product/README.md) | 产品研究及当前产品资料；从 [game-design README](product/game-design/README.md) 或[当前路由](product/game-design/README.md#current-role-route)进入 | SRS 仅在明确认可的范围内生效：CH0001–0010 指定设计审查及 Owner 明确采纳的决定；完整 GDD v1.6-review 是 `DRAFT FRAMEWORK / NOT OWNER-APPROVED`，状态为 `OWNER_FINAL_REVIEW_PENDING`；仅 CH0001–0010 指定范围内明确标记的决定获限域认可，其他 `PROPOSED / NEED_DESIGN` 不得自动生产。进入 `main` 不等于全稿批准。`product/vision.md` 是较早产品发现基线，不是当前规格入口 |
| [`production/`](production/README.md) | 当前生产规范；[美术工作、视觉基线与资产交接](production/art/README.md) 是专业入口 | 规范/视觉参考不单独批准生产批次、素材权利或玩家验收 |
| [`program/`](program/README.md) | G07/G08/R2R 等历史 Program 契约、计划和可定向来源 | 不是实时任务队列；当前工作以 Owner 授权、Issue/PR、Claim 与精确 HEAD 为准 |
| [`status/`](status/current-state.md) | 重要阶段、风险和方向的日期快照 | 快照不能替代实时 GitHub Issue/PR/Claim，也不应复制普通提交状态 |
| [`vision/`](vision/GAME-VISION-001.md) | [GAME-VISION-001 / GV-001](vision/GAME-VISION-001.md) 的统一愿景引用、版本与原图来源元数据 | Owner 选定的跨专业顶层参考，不替代 SRS/GDD 批准、年龄/版权判断或实际产品验收；该页说明原 PNG 尚未进入 GitHub 树 |

**容易混淆的入口：** `docs/agent/` 是兼容导航和技能安装/状态记录；`docs/agents/` 才是当前共享与角色规则。`docs/vision/GAME-VISION-001.md` 标识 Owner 选定的产品/艺术总愿景；`docs/product/vision.md` 保留早期产品发现。愿景图不把图中示例自动变成获批玩法、角色/年龄设定或可用素材；具体生产仍走当前产品路由及各自的批准边界。

此目录保留大量历史证据的**原路径**，不物理挪动带 SHA/截图引用的旧 Campaign；只有现行导航入口被重构。文档合并不代表已执行/已验证游戏内容，不授权重新派单。
