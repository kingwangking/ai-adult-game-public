# 项目原生上下文｜Norms / View / State / Task / Evidence

> 2026-10-31 项目治理适配。参考 [personal-assets Project Understandability](https://github.com/kingwangking/personal-assets/blob/main/governance/project-understandability.md) 和 [history-uploader 的落地](https://github.com/kingwangking/history-uploader/blob/main/docs/governance/project-context.md)。**项目先有自己的权威事实与规则，再让 Agent 接入**；不另建知识库、状态数据库或调度框架。

| 事实面 | 现有权威与下一跳 | 谁在什么时候维护 |
| --- | --- | --- |
| **Norms · 规范** | [产品路由与 SRS](../docs/product/game-design/README.md#current-role-route)确定已获批准的 **CH0001–0010 指定设计范围**；[GDD v1.6-review](../docs/product/game-design/GDD.md)为主干最新完整设计稿，仍有 `OWNER_FINAL_REVIEW_PENDING` 和 `PROPOSED / NEED_DESIGN` 项；SRS 的限定审批与 Owner 明确采纳的 GD/DIR、R2D 方法不能泛化为全 GDD 执行授权；另见[共同产品交付规范](product-delivery-standard.md)、[GitHub/Slack 协作协议](github-slack-collaboration-protocol.md)及 [COMMON/角色规则](../docs/agents/COMMON.md) | Owner 批准具体规范/模块后，由有权 Writer 通过 GitHub PR 更新；角色更替与文档合并都不扩大批准范围 |
| **View · 结构/能力** | [当前真实项目视图](project-view.md)→源码、架构与模块权威；[旧项目地图](../docs/agent/project-map.md)只定向追溯 | 发生模块边界、数据权威、重要代码入口与产品架构变化时核验 As-is；To-be 必须独立标识 |
| **State · 阶段/风险** | [既有状态与历史证据快照](../docs/status/current-state.md)；**实际** [GitHub Issue](https://github.com/kingwangking/ai-adult-game/issues)、[Open PR](https://github.com/kingwangking/ai-adult-game/pulls)与最新 `main` 优先 | Owner 调整方向、里程碑、重大阻碍/质量判断变化时刷新单一快照；旧“current”语句不能压过最新 Git |
| **Task · 实时授权** | 具体 Issue/PR 的目标、唯一 Writer、Claim/Release/ACK、base/head、独占路径、审查与阻碍 | 实际执行者在认领、范围变更、提交、Review、交接时维护原记录；Slack 消息不等于任务接受 |
| **Evidence · 实际证据** | Git commit/PR Review、[执行证据](../docs/execution/)、Manifest/受控资产、真实 Windows GUI/Save/Package SHA、Owner 验收 | 原始生产者/审查者按精确 Source、产物、环境、操作与限制留证；不在本页复制全部证据 |

## 五层按需路由（不是五个新系统）

```text
L0 根 AGENTS.md：最高共同原则及导航
 → L1 COMMON + 协作/交付协议：如何合作、权限与安全
 → L2 自己的角色规则：我的职责与交付合同
 → L3 实际 Task / State / HEAD / Claim：谁做什么、依据哪版
 → L4 仅此任务需要的产品、艺术、Godot、接口、QA 合同和源码
    E 证据分支：精确 Review、包/素材 SHA、真实测试
    H 历史分支：旧 PR、旧任务、旧 AGENTS，按需追溯
```

**先明确 L3 才选 L4**，不让所有 Agent 一启动就遍历整个仓库。View 与 State 是横向项目信息面，不增设层级。入场走 [五步指南](agent-onboarding.md)。

**入场反例（必须能正确拒绝）**：新 Agent 看到 `main/docs/product/game-design/GDD.md` 的“战斗／成长系统候选”，**不能**因其已在 `main` 或 CH1–10 HTML 已获认可就认定该系统设计获批、通知下游开工。它应指出：`REQUIREMENTS.md` 规定的 CH0001–0010 指定审查内容为已认可范围，GDD v1.6-review 虽是当前完整设计稿，但最终审查及后期 `PROPOSED / NEED_DESIGN` 系统仍待明确批准；若需实施须交 WEB-DESIGN/Owner 裁决。

## 维护与冲突

- 新 Owner 产品/制作决议→该规则权威文件，相关任务/Slack，阶段改变才改 State；角色文件不复制当前批次。
- 架构/入口/模块改变→源码和 View；微小提交无须整表重绘。Claim/PR HEAD/局部测试→原 Task/Evidence；不每次复制到 README。
- 实际可玩里程碑、重大阻断或 Owner 产品判定→原任务/验收证据及 State 摘要；设计批准、技术集成与真正玩家/发行验收分开。
- Agent 离线或新会话接替只需重新读取规范、View、State、原 Task 和 Claim；**不能根据角色名或共享记忆假定有写权**。
- **遵规、判断、报告、改进**：发现规则过期/矛盾，定位来源、影响、风险和修订建议；不可默默越权，风险动作暂停，其他安全且获授权的工作可继续。经有权决定的版本化变更才生效。

共享个人资产只提供跨项目方法，项目事实仍留本仓库。此页本身不授权生产、付费、合并或发布。
