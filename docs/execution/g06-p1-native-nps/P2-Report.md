# G06-P2 — 原始 RPG SaveOwner 与 NPS 事件结算接线（2026-10-17）

> **独立 Review 缺陷修复更新**：原 `66124e0` 的错误 Host 拒绝→`ended(completed)` 已经在新源码修正，新验证与插件错误见 [Review-Fix-20261017.md](Review-Fix-20261017.md)。本文较早的测试矩阵是基线证据，**以该新文件的修复覆盖为准**。

> **阶段状态：核心持久回执/跨进程恢复 + 实际 Level 集成测试通过；正式 RPG Quest/XP/Inventory/关系业务发放尚未接入。NOT FUNCTION COMPLETE / Draft PR #27。** 本报告不宣称高质量艺术、美学 GO、商业许可、正式发奖、真实玩家长时体验。

## 1. 本次实际源码（接在已有 Godot 主工程上）

- `apps/rpg-godot/scripts/SaveFileManager.gd`：**继续使用原有 Resource 与 user://save.tres/.res 单一存档**，新增 `nps_activations` Resource 字段；写文件改为同目录 pending ResourceSaver + rename，并返回真实 Error 状态；仅 DEBUG 允许覆盖存档路径，以免测试碰到用户真存档。
- `apps/rpg-godot/scripts/autoloads/DataManager.gd`：仍是唯一 RPG Save owner，`game_saved` 只在真正写入成功后发出。
- `apps/rpg-godot/scripts/nps/outcome_ledger.gd`：构造时**显式接收原 SaveFileManager Resource**，无独立数据库/存档/付费 AI。提供合法 Activation、允许检查点、稳定 Effect ID、持久 Checkpoint Receipt、Host 结算 Receipt、跳过策略、只读 Replay。重复写入、错版本、冲突效果和未完成强制 checkpoint fail-closed。此文件持有**游戏业务结果的本地试验性账本**，不拥有全游戏 Canon 事件系统或发奖器。
- `apps/rpg-godot/scripts/nps/conductor.gd`：用 `/root/DataManager.get_file_data()` 建立 Ledger；`begin_host_presentation` / `replay_host_presentation` 对接 RPG Host；Stage 的实际检查动作交由 Ledger 按审批白名单持久化，**只有 Host 回执成功后对外发成功结果**。自然完成/合法跳过才请求 Resolve；Abort/Failed 无法自动发奖，Replay 只读。调试 F8 可启动固定离线原创事件，Shift+F8 回看已有已结算事件，非最终 UI/章节 Trigger。
- Stage↔Conductor 修改仅限检查点额外提供值；**保留无媒介类型特判**，书信/音乐/漫画/动画各自管理内部艺术；音效/版式仍为工程语义样本。

## 2. 真实执行证据（Windows Godot 4.7.2）

| 测试 | 真实结果 | 验证意义 |
| --- | --- | --- |
| `--headless --editor --path apps/rpg-godot --import --quit` | **exit 0、脚本 Parse/Compile 0** | 项目新/旧 GDScript 可解析；上游本来就有退出资源释放残留 |
| `--headless --path apps/rpg-godot --script res://tests/nps/smoke.gd` | **21 PASS / 0 FAIL, exit 0** | 旧四艺术 Stage 行为未回归 |
| `--headless --path apps/rpg-godot --script res://tests/nps/p2_integration.gd` | **17 PASS / 0 FAIL, exit 0** | 实际原始 Level / DataManager / Stage → Host Receipt → Skip/Replay / 常规 Save/Reload 路径 |
| `--headless --path apps/rpg-godot --script res://tests/nps/rpg_controls.gd` | **9 PASS / 0 FAIL, exit 0** | **原始 `playground_02`** Level 真输入动作 `move_right`，暂停演出/Abort/恢复后玩家再次继续移动 |
| `--headless --path apps/rpg-godot --script res://tests/nps/p2_persistence.gd -- phase=phase1/phase2/phase3` | 上轮 **8+10+6=24 PASS**；本次最终提交前重跑精确源码 | 三个**真正独立 Godot 进程**串行写/读；检查点已确认→下次运行读到 pending→Host commit→再次运行只读 Replay；丢 ACK 重试不重复 |
| `--headless --path apps/rpg-godot --script res://tests/nps/p2_crash.gd -- phase=kill_after_effect/kill_after_commit/verify` | **2+3+4=9 已观察 PASS**（外加主动 OS.kill 两次） | 检查点落盘后终止进程/Host commit 落盘后终止进程，第三次新进程仍可读同一 Receipt，不重写。Godot self-kill 进程退出码表现为 0；**不能据此称任意断电容灾已经证明** |
| Windows Godot UI `--scene res://scenes/levels/playground_02.tscn` | **原生窗口成功、真实地图/主角/敌人/HUD 屏幕截图已捕获** | GUI 地图渲染通过；第二次自动 SetForegroundWindow 失败，**没有声称真实 Playground GUI 的 F8 全四段流程已完成** |
| Windows Godot UI `--scene res://scenes/levels/Level.tscn` | 早期 P1 原生窗口观察到一次 F8 书信舞台，但未复验当前 P2 精确源码下的完整 GUI 互动 | 基础 Level 是空白场景，不能冒称完整地图/人工演出通关；当前唯一公开截图为 Playground 地图 |

原始上游源码自带 Dialogue Manager SVG/PNG UID 加载问题和 Godot 退出 ObjectDB/resource leak 日志。**仍 OPEN**；绝不以退出码 0 隐瞒这些错误。**可供独立 Reviewer 查看的原生 RPG Playground 截图**（裁切只保留游戏窗口内容）：[native-playground-gui.png](evidence/native-playground-gui.png)。原始 GUI 抓取及运行日志保存在 Windows 隔离证据目录：

`D:\Dev\Repos\_verification\g06-p1-upstream-20261017\`

这些证据文件是本地私有验证记录，本轮不自动上传屏幕其余部分/非项目 UI 到公开 PR。

## 3. 信任边界与本次真正闭合的部分

1. **Host Authority 在同一 RPG SaveFileManager**，不是传媒 Stage 直接增改游戏世界；演出 Completed 不等于世界业务 Committed，必须有持久 Host Receipt。
2. **CheckpointEffectId 受约束**：`activation_id:checkpoint_id` 唯一一次提交；重试返回原 Receipt，变更效力或意外写同一检查点直接冲突。
3. **Abort/Skip/Replay**：Abort 默认 pending；跳过前未完成强制互动则拒绝 Host 结算，合法跳过可 commit；仅跳媒体的政策不能提交；Replay 要求已结算且不可再次写。
4. **正常/强制进程终止后**：读取同一个已保存的 activation/receipt，而非 UI 内存或视频进度。测试存档单独命名，不访问玩家真实 `user://save`。
5. **单写权**：玩家移动、关卡、原有 Save/Load 不被 NPS 替换；没有任何付费推理，视频/AI 内容均不构成要求。

## 4. 明确未完成（下一正式 Gate）

- 正式故事触发权限还只有 **F8 调试入口**；没有 C1/C2 Quest/Combat XP 奖励的真正 Host 指令与一次性发放，也没有个人 NPC 回应写入持久角色关系模型。这些都是新的业务域/角色 Agent 接线任务，不能凭当前 `reward_key` 收据声称经验/物品真的发了。
- 还没有正常启动游戏菜单并真实完成转场、战斗、保存与全游戏回归的人工交互；这里只证明选定 Playground 的地图渲染与按已有输入动作实际位移。
- 没有经过人工手动 Playtest 的同一地图五分钟真实体验、画面音乐审美 GO、正式书法字帖/分镜/动画/AI 影片或完整角色对话。
- 未完成所有上游 sprite、tileset、font、插件图像/授权与发行许可核对；根 MIT + addon MIT 不是全媒体证明。
- 高负载/多存档/磁盘写失败（磁盘满、权限、断电、强杀写入中途）故障注入尚未运行，不能宣称严格的硬盘级原子性或任意断电无损。

## 5. 复核建议

针对新 PR #27 HEAD：Review 应以**现有上游 SaveFileManager 是否继续是唯一 owner**、receipt 在更新/失败后能否查询且重复写不应用第二次、`Conductor` 未因媒体类型膨胀、原始 Level/Playground 动作与当前行为无冲突为重点。具体要核对 NPS `allowed_effects` 的触发来源只来自受信任的游戏代码；不能将未批准模型文本写成最终个人剧情或 Host 结果。Review 未通过前 Draft 不合并。
