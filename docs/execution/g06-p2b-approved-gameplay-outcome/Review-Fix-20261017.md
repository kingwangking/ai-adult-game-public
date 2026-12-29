# G06-P2b PR #28 — P1 F-G06-28-01 修复和精确源码验证

> 2026-10-17；作者侧修复待独立 exact-HEAD Review。原 [PR #28](https://github.com/kingwangking/ai-adult-game/pull/28) `468507a8b70208f8b9884aa3737c8ae8440cf3db` 的独立 Review 结论是 **CHANGES REQUIRED**；**不能把修复/测试看作 Reviewer 已关闭 P1**。工程未合并、未发行、未使用付费 AI/在线模型。

## 1. 独立复核发现

原 `NPSOutcomeLedger.begin_activation` 只在调用者提供 `business_plan` 时查作者白名单。通过原公开的 `begin_host_presentation` 或直接调用 Ledger，可以用已批准 `event_id=mist_ferry_entrance` 而不提供 `business_plan`，省略 `personal_reply` 强制检查点并获得无任务/道具/25 XP/人物私答的 **Host COMMITTED** 回执；同一剧情还可以另起合法 activation 领取奖励。原 F8 调试入口恰好使用这条无奖励入口。这不是奖励伪造，是更严重的 **Host 对固定故事契约没有实行必需绑定**。

## 2. 修复范围及不得变更的架构

- **唯一权威在 Host/Ledger，不是“请调用者尽量使用 begin_catalog_presentation”**：`begin_activation` 先按 `event_id` 查 `NPSApprovedEventCatalog`，已批准剧情必须提供 **完全相同** 的 reward plan、`allowed_effects`、`mandatory`、`skip_policy`；遗漏 plan 返回 `author_plan_required`，篡改拒绝。
- **契约版本和业务 scope**：固定剧情显式保存 `contract_version=1` 与 `contract_scope=authored_story`；`commit_checkpoint`、`resolve_activation`、`replay_receipt` 和从既有存档重新获取同一 activation 都要重验所有契约字段。不满足版本、scope、必需检查点/奖励或旧格式的**待完成**记录拒绝推进：`author_contract_migration_required`，不会被“顺带升级”并静默完成。
- **旧的伪 COMMITTED**：若批准剧情保存记录没有实际 `business_effects`，即使尝试补齐契约元数据，仍拒绝作为合法 replay/resolve，错误 `author_committed_effects_missing`。**这不是自动存档迁移**；未完成的历史存档须后续由正式存档迁移流程明确处理，不能默默跳过奖励。
- **单一固定剧情实例**：同一存档中同一 `event_id` 只能有一个 activation 身份，已有未完成/完成/旧错误身份时另一 ID 不能获得第二份批准事件身份；使用原 ID 重试/回放仍走稳定幂等路径。这适用于此示范一次性章节事件，未来可重复事件须有作者设计的合法 occurrence/scope，不能扩成“任何事件永远只能出现一次”的通用规则。
- **开发旁路隔离**：原 F8 使用 `nps_debug_preview` 独立调试事件身份，受 `OS.is_debug_build()` 和**明确的** debug/test event ID 白名单限制。老的 G06/P2 无奖励场景测试继续在非 Canon 的测试 event ID 运行；未知无奖励 event ID 不得在正式运行时获得 Host COMMITTED。禁止调试路径以正式 `mist_ferry_entrance` 事件名绕过固定奖励。
- 没有第二套保存系统，没有将 Stage/AI 赋予奖励写权；`DataManager/SaveFileManager` 唯一原生存档与 `NPSConductor` 媒介无关编排方式都不变。

## 3. Windows Godot 4.7.2 实际执行

源：独立 Windows Git worktree `D:\Dev\Repos\_verification\g06-p2b-gameplay-effects-20261017`；运行环境 Godot `Godot_v4.7.2-stable_mono_win64_console.exe`，日志保存在单独验证目录 `D:\Dev\Repos\_verification\g06-p28-review-fix-validation-20261017`。

- **实际原生导入**：Godot headless editor `--import --quit` exit **0**，新增 GDScript Parse/Compile 错误 0；上游 Dialogue Manager 的 UID 媒体/编辑器/资源泄漏问题仍在，不能宣称干净 GUI 编辑器。
- **新反例覆盖**：`res://tests/nps/p2b_contract_adversarial.gd` **26/26 PASS，exit 0**：同一正式故事从旧 Ledger / Conductor 无计划入口被拒绝、未知事件被拒绝、专用调试事件独立生效、旧不合规待处理存档重载后不能 checkpoint/resolve/replay、旧伪 COMMITTED 无奖励回执不可回放、正规批准事件带 XP/原背包 `ContentItem`/Quest 完成和个人回应成功、第二个 activation ID 无法消耗同一故事。
- **原有受影响回归全部实际重新运行**：
  - `p2b_business.gd` 写入/读取：**19+5/24 PASS**（新版重复事件测试更加严格）；
  - `p2b_level_flow.gd`：**17/17 PASS**；
  - `smoke.gd`：**21/21 PASS**；
  - `p2_integration.gd`：**17/17 PASS**（旧普通 Host 演示更名为**非 Canon 测试 ID**）；
  - `p2_rejection.gd`：**30/30 PASS**；
  - `rpg_controls.gd`：**9/9 PASS**；
  - `p2_persistence.gd` 三进程 **8+10+6/24 PASS**。
- **总计 168/168 项真实 Godot 自动断言通过**。尚未重跑 Windows GUI 人工完整游玩、高品质 AGI 资产、长期断电/多写者测试；这些始终 OPEN。
- 本轮没有修改 Godot 插件/第三方视觉资源或使用未授权商业小说 IP。

## 4. Reviewer 应独立检查的重点

1. 是否所有 Host 入口均无法再以正式批准 `event_id` 而不提供绑定奖励/mandatory/版本/scope 取得 `COMMITTED`？
2. 旧的 **pending** 和伪 **committed** 存档在 Resolve/Replay/Checkpoint 及同 ID 重启时是否 fail closed，是否存在第二个合法 activation ID 重新消费一次性剧情？
3. `DEBUG_ONLY_EVENT_IDS` 是否仅在 debug 模式使用，且不与正式事件 ID 重叠？原 F8 入口是否不再冒充正式剧情完成？
4. 之前已证明的同一次 `SaveFileManager` 写入 XP/Item/Quest/NPC/receipt 是否仍成立，常规存档是否仍保留它们？
5. 代码路径能否由不同成熟媒介 Stage 共用，不因 P1 修复扩成媒介类别特殊处理？

**Review 结论尚未取得，G07-W1 可以准备隔离产品实现，但不得继承 PR #28 的通过身份或合并。** 下一工程 Gate 不继续扩张 Ledger，而是回归真实 GUI RPG 玩家旅程。
