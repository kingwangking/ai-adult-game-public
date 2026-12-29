# G06-P2b — 原始 RPG 业务结算最小集成

> 状态：工程验证 / Draft / 未合并。基于经独立 Review 无阻断问题的 PR #27 exact HEAD `36bc2df57ad47a82c5b3bdc8120466ae434a1828`，在独立工作树上开发，不修改该已审查 HEAD。

## 目的

NPS 不能因为影片播放完毕就“发奖励”。本包把一个**原创作者批准**的固定事件 `mist_ferry_entrance` 接到原有 RPG Host：玩家检查朱印，并对成年 NPC 林听澜做出三选一个人回应；Host 必须在**同一次原生 SaveFileManager 写入**中确认事件结算、实际 DataPlayer 经验、原项目 ContentItem 背包物品、DataGame 任务完成和 NPC 私人回应。跳过未完成强制动作、伪造奖励、保存失败或回放不应重复发放。

## 实施

- `scripts/nps/approved_event_catalog.gd`：唯一可信作者事件白名单；固定 **25 点测试经验、一枚“旧钟朱印”道具、任务 `mist_ferry_intro` 完成和 NPC 私人回答**。不接受 Stage/Agent 自行提出的奖励数值，也不意味着正式游戏数值已确定。
- `scripts/nps/gameplay_settlement.gd`：从同一 `SaveFileManager` 的 `player_data/game_data` 复制状态；校验检查点、已完成任务和物品资源后生成待提交效果，不自行保存第二份数据库。
- `scripts/nps/outcome_ledger.gd`：`ResolveActivation` 在一次 `SaveFileManager.write_save_file()` 中写游戏状态和事件回执；失败恢复全部三组内存状态；重播/重复激活不再二次加经验或背包物品。
- `entities/player/data_player.gd` 持久新增经验整数；`scripts/data_game.gd` 新增任务和个人 NPC 状态；`DataManager._get_game_data` 改为保存当前状态而不是原样每次重建空的 `DataGame`。
- `NPSConductor.begin_catalog_presentation` 仅接收本地批准的事件描述；提交成功后刷新原玩家背包以免普通存档覆盖已发道具。新增 `choice_stage.tscn`，沿用现有 Stage 信号契约。
- 已有书法、纯音乐、漫画和动态舞台不需要新的中央媒介类型分支，也不要求运行时 AI。

## 验证入口

```powershell
godot --headless --editor --path apps/rpg-godot --import --quit
godot --headless --path apps/rpg-godot --script res://tests/nps/p2b_business.gd -- mode=write
godot --headless --path apps/rpg-godot --script res://tests/nps/p2b_business.gd -- mode=read
godot --headless --path apps/rpg-godot --script res://tests/nps/p2b_level_flow.gd
```

此外需重跑 P1/P2 的 `smoke.gd`、`p2_integration.gd`、`p2_rejection.gd`、`rpg_controls.gd` 与三进程 `p2_persistence.gd`。最终 HEAD 的正式测试数字以实际运行结果为准，不能把 Import exit 0 等同于无插件运行时错误。

## 明确限制

- **不是完整任务系统**：只有一条受信任原创固定事件。任务日志、等级曲线、战斗经验算法、道具经济与 NPC 关系玩法仍未完整设计和实现；新增 DTO 是真实存档事实，不是完整 RPG 系统。
- **不是艺术审美成功**：书法仍以文字演示，尚未接入高品质 AGI 制片/动画/语音；不恢复先做三套风格板的前置要求。
- **不是商业发行许可**：上游 Dialogue Manager 首次导入时的媒体 UID/图片缺失、编辑器 `Nil*float` SCRIPT ERROR、退出时资源释放问题及第三方美术权利均仍开放。
- **不是掉电级绝对事务**：单次资源文件写入+重命名减少部分失败窗口；磁盘损坏、强制掉电、批量复杂状态竞争、历史存档迁移都待验证。
- **不是最终 GUI 体验或 AI 自主主线**：正式世界触发权限、5–10 分钟人工试玩、生产内容/人物关系产品需求与可选 Agent 智能增益均另设 Gate。

继续遵循 NPS 的 Host owns Canon / Stage owns art / Agent optional 原则。所有 PR 均保持 Draft/Open/Unmerged，等待确切提交 HEAD 独立复核。
