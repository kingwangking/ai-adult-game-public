# 架构资料路由｜目标概念与真实代码分开

**As-is 优先**：从 [项目真实模块视图](../../governance/project-view.md)找主干 Godot 源入口；再按实际任务和已批准 [SRS](../product/game-design/REQUIREMENTS.md)加载本目录。旧架构提案存在于 `main` 不代表已全部实施或取得产品批准。

| 关注边界 | 文档入口 | 与实际实现的关系 |
| --- | --- | --- |
| Host 规则/事实/允许的 Agent 行为 | [Host / Agent 逻辑边界](host-agent-boundary.md) | Host 拥有 Canon、实际状态/动作与 Save；NPC Agent 不能成为第二事实权威 |
| 人物身份、认知与 Agent Binding | [Intelligence Integration Model](intelligent-integration-model.md) | 概念参考；不能因文档内旧 `engine undecided` 重建已存在 Godot 工程 |
| 剧情与多模态播放边界 | [Multimodal Performance Boundary](multimodal-performance-boundary.md) | 需与最新多媒介产品规范、真实 NPS 源代码比对 |
| NPS 作者/执行/Stage/结果合同 | [NPS Architecture](narrative-performance-system/Architecture.md)、[Host Outcome](narrative-performance-system/HostOutcomeContract.md)、[Stage Contract](narrative-performance-system/StageContract.md) | 原架构为当时设计及可复用合同；实现是否在 `main`、行为/回放是否通过，以确切源码/包为准 |

**维护条件**：实际模块、唯一状态权威、入口或跨系统接口变化才更新 [Project View](../../governance/project-view.md)并审定本目录受影响的合同；普通 PR、测试数量与当前 Writer 状态由原 Task/Evidence 维护，不在架构文档记录第二套进度。
