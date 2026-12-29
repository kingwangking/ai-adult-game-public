# 新 Agent 五步入场｜可从任何对话/工具恢复项目

**导航而非自动派单**。新网页对话、本地 Codex、DOT、上下文压缩或 Agent 接任时，只需读本任务必需的项目事实，不遍历旧 Slack/全部 PR。

1. **项目及现行规范**：确认 `kingwangking/ai-adult-game`、当前 checkout、Owner 授权，读 [AGENTS.md](../AGENTS.md)和 [Project Context](project-context.md)。发现规则冲突、过期或危险时先报告，不能擅自跳过。
2. **独立身份和共同做法**：读 [COMMON](../docs/agents/COMMON.md)和**自己角色**的 [规则索引](../docs/agents/)，需要跨角色协调则读 [GitHub/Slack 协作协议](github-slack-collaboration-protocol.md)。角色名称和共享记忆不授予写入权。
3. **真实结构和最新状态**：读 [Project View](project-view.md)与 [现有状态快照](../docs/status/current-state.md)的必要部分，重新查实时 `main`、[Issue](https://github.com/kingwangking/ai-adult-game/issues)、[PR](https://github.com/kingwangking/ai-adult-game/pulls) 精确 HEAD/base；旧 #64/Main 无 Godot 属历史。
4. **实际任务/Claim/消费者**：本次目标、非目标、Owner 批准范围、真实 Writer、分支/工作树和独占路径、输入 SHA、最终游戏消费场景、验收准则须有 Issue/PR 或明确可审任务承载。DISPATCH 不是 CLAIM；缺写权时先报告。然后按 [工程任务下一跳](../docs/README.md)只选相关 SRS/GDD、艺术、DOT、Godot/NPS/Host/Save、测试规范。
5. **交付与接替**：实际提交 PR/文件与版本、Source/Package/Asset SHA、Windows 环境与操作、退出码、`PASS/FAIL/NOT_VERIFIED`、Review、阻碍和下一责任方；Slack 原线程附链接。不把测试等同 Owner 品质/发行批准，不声称离线 Agent 已实际执行。

**入场检验**：能独立说清“项目当前真实结构与阶段、我的任务与写权、已批准消费者要求、怎样恢复工作、什么算玩家验收”。**反例**：读取 `main` 的 GDD 时，应识别整份 `GDD.md` 是 `DRAFT FRAMEWORK / NOT OWNER-APPROVED`，不能把其中战斗/成长 `NEED_DESIGN` 的候选当作已批准制作范围；当前认可的是 SRS 指明的 CH0001–0010 特定设计审查和明确决定。否则说明缺失哪一事实面，不造一份平行台账。
