# AI 游戏治理｜Git · Docs · Agent

三支柱不变：**Git** 负责可追溯历史、Review、Issue/PR 实际任务；**Docs** 负责项目目的、规范、结构、状态与工程合同；**Agent** 通过 [根 AGENTS](../AGENTS.md)、共享/角色规则进入真实项目。不是 Agent 独立管理平台。

| 要解决的问题 | 当前唯一导航 |
| --- | --- |
| 哪些项目事实有权威、怎样维护？ | [Project Context（Norms/View/State/Task/Evidence）](project-context.md) |
| 主干真正有哪些模块/代码？目标与现状怎样分开？ | [Project View](project-view.md) |
| 新 Agent/压缩会话怎样恢复上下文？ | [五步入场](agent-onboarding.md) |
| Slack、GitHub、Claim/Release/ACK 与审查怎样配合？ | [协作协议](github-slack-collaboration-protocol.md) |
| 产品、美术、DOT、Godot 怎样真实完成消费与验收？ | [项目级交付规范](product-delivery-standard.md) |
| Git 提交与分支工程流程 | [change-workflow](change-workflow.md) |
| 长任务如何交接、暂停和退出；资源如何保全与授权回收？ | [任务退出与资源保全规程](cleanup-and-exit.md)（人工流程；Claim 仍由唯一协作协议定义） |
| 文档专业路由、历史资料与证据查阅 | [Docs 文档总导航](../docs/README.md) → [历史审计与归档](../docs/archive/README.md) |
| 本次玩法、视角、多媒介等已批准规范 | [当前 SRS/GDD/设计入口](../docs/product/game-design/README.md#current-role-route) |
| 当前阶段与真正的工作、阻碍 | [既有状态快照](../docs/status/current-state.md) + [实时 Issue](https://github.com/kingwangking/ai-adult-game/issues) / [PR](https://github.com/kingwangking/ai-adult-game/pulls) |

**每一条规则/任务/状态有自己的权威位置**。角色文件不复制当期 PR 的 HEAD；View 不是进度表，State 是日期快照而不是代替实时 Task。个人资产库提供可选成熟方法，项目业务事实依旧留在本仓库。

遵规、判断、报告、改进：发现规范冲突或过时应提出确切证据与修订方案；权限与安全敏感动作暂停等待有权决定，独立且获授权的安全工作可继续。以真实可玩游戏质量为目标，不造额外治理轮子。
