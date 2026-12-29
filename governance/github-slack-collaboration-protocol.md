# GitHub + Slack 跨 Agent 协作协议（游戏项目）

**正式仓库**：`kingwangking/ai-adult-game`。即时协作：[`#ai-adult-game`](https://example.invalid/private-resource)（`C0CBDJ7F479`）。

> **GitHub 保留正式任务、版本、Owner 决定、Review、Claim 与交付事实；Slack 承担消息、协商、ACK、阻碍和交接。** 消息发出≠Agent 已上线、认领或执行。角色职责只在 [角色规则](../docs/agents/)维护。

## 信息权威与执行顺序

| 事项 | 应持有的权威 |
| --- | --- |
| Owner 方向、批次/合并/发布批准 | 获批设计/规范及关联 Issue/PR/Owner 决议，必要时同步 Slack |
| 任务目标、范围、唯一 Writer/Claim、阻碍 | 原 GitHub Issue/PR；Slack 发链接与实际 CLAIM/RELEASE/ACK |
| 源码、原图、Manifest、包及可核验工件 | Git/有权源文件/受控资源位置 + 精确 SHA、合法用途 |
| 独立 Review、Fix、重新复核 | 原 PR 精确 HEAD 的 Finding 与 Review；Slack 通知下一责任人 |
| 真实 Windows 产品体验、艺术品质、公开发布 | 绑定同源源码/包/GUI/Save 与明确 Owner 回执；不能由测试或合并自动推断 |

**最短生命周期**：定义任务与消费目标 → DISPATCH → **真正的执行者 CLAIM**（角色、实例、branch/worktree、独占路径、输入 HEAD）→ IMPLEMENT → SUBMIT（PR 和实际证据）→ 独立 REVIEW/修复 → Owner 决策/有权集成 → HANDOFF/限定任务关闭。小文档任务可直接由一个 PR 记录授权，避免无用的 Issue 仪式；复杂跨角色任务优先复用已有 Issue 主线程。

**唯一 Writer**：同一共享文件/索引仅一位受授权者写。**正常交接**：原 Writer 明确 `RELEASE(路径、HEAD、未完成)` → 新 Writer 独立 `ACK/CLAIM(同范围、新分支与输入)`。**原 Writer 已删除、永久离线或确实无法响应的例外**：只有 Owner 可以作显式接管裁决，并在 GitHub 对应 Issue/PR 留下旧 Claim/精确 HEAD、授权转移的具体路径/范围、未完成及未提交内容的保护/恢复要求、旧独占权限撤销与新 Writer 指定；新 Writer 再对**该精确范围**独立 `ACK/CLAIM` 后才可写入。不得仅凭旧 Writer 失联、Slack 派单、角色名称或 WEB-COORD 自行推断释放/抢占；不得扩大 Owner 裁决范围，未提交修改与来源证据保持保护。相同 ChatGPT 项目内的不同对话是独立 Agent；同一 Codex 会话兼任多角色不是多个并行人。普通 DESIGN_GAP/ART_GAP/技术缺口回报给对应上游，不私自重定产品、美术或可发布权限。

## 最小可操作回执（不强制套表）

```text
DISPATCH | Issue/PR | Owner授权范围 | 输入 exact SHA | 消费目标 | Writer路径 | 验收
CLAIM | 实际 Agent/角色 | branch/worktree | 独占文件 | HEAD | 阻碍
SUBMITTED | PR HEAD | 产物 SHA | 已测/未测/退出码 | Review请求
REVIEW | PR@HEAD | Finding与严重度 | 责任人 | 修复/复核证据
RELEASE → ACK | 正常交接：旧/新 Writer | 路径、版本、未完成事项
OWNER_TAKEOVER → ACK/CLAIM | 仅旧 Writer 无法响应时 Owner 在 GitHub 明确裁决 | 旧 Claim/HEAD、限定路径、未提交保护、新 Writer
HANDOFF | 实际交付与消费状态 | 下一责任者 | Owner仍待决定的事项
```

**规范要遵守，也要判断和报告**：发现矛盾/失效，给出链接、风险、修订方案；未经 Owner/有权者正式批准不得绕过。安全、存档、版权、年龄、权限和不可逆风险只暂停受影响路径，已获授权的无关可逆工作可以继续。Slack/ GitHub 不可用时只报告可核实的执行情况，恢复后补写正式记录；不泄露密钥、未获许可原文和私有资产。**本协议生效不重启任何已暂停自动化/美术任务。**
