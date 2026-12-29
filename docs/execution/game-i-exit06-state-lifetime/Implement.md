# 实施记录

## 变更

- `State.on_completion` 使用 `Array[Node]` 加自定义 `State` 数组属性提示，保留原有编辑器筛选及场景 NodePath 序列化，不再让 `state.gd` 以其自身类作为导出容器元素类型。
- 转换前检查整个目标数组：仅允许存活的 `State` 实例（含子类）；空/释放引用或普通 Node 会警告并整组拒绝，避免前几个目标先发生转换。
- 共享进程诊断和 Windows 导出日志门禁不再豁免旧 2 ObjectDB / 1 Resource 组合，并拒绝单独 ObjectDB warning。
- 新增 State 完成目标正反例并接入 All 回归。
- All 回归另发现 Home/Town 各有一个匿名 `RefCounted` 退出残留。隔离对照只等待、不停止播放器或置空 stream 时仍复现，排除新音频清理 helper 的 `stop()` / `stream = null` 为该残留原因。
- Home/Town 的 `.tscn` 与脚本均引用相同默认地图资源。将脚本字段 `DEFAULT_MAP_SPACE` 从 `const preload(...)` 改为实例 `var ... = load(...)`；不改场景引用和 `SceneManager` 异步载入。两个原有 runner 各重复 2 次通过，无退出残留。
- Home 两次真实 New Game 测得首次输入可用时间分别为 3170 ms、3163 ms，均低于 6000 ms；每次 76/76。Town 两次完整流程均为 59/59。

- Save writer/reader 进程在自然退出时会间歇性泄漏一对离家演出音频对象。verbose reader 与 writer 重复证据均定位到 `AudioStreamWAV` 和 `AudioStreamPlaybackWAV`；Stage cleanup 已 stop，残留是音频混音异步排空时序。writer 无等待三轮中 1 轮复现 2 对象、2 轮清洁；writer 与 reader 在测试夹具结束时等待 250 ms 的 A/B 分别 22/22、19/19 且退出清洁。只调整 Save 两个隔离进程 runner 的退出等待，不改生产音频/演出行为。
- 最终 All 全量复跑暴露 `p2b_level_flow.gd` 的另一个间歇残留：10 次 verbose 重复中 4 次于 Level 正常释放后报告 `original_motif.wav` 的 `AudioStreamWAV` / `AudioStreamPlaybackWAV`。测试已结束最后一个 Stage、`queue_free()` Level 并等待一帧；在该夹具最后增加 250 ms 自然混音排空，不干预播放器、不改生产逻辑。修复后独立重复 20/20 退出清洁，全量 All 95/95 通过。
- 最终提交删除了新增 State 测试脚本的自动生成 `.gd.uid`；场景按脚本路径引用，仓库无该 UID 引用。冷导入生成的其余 UID 只留在隔离验证副本，不进入提交。

## 验证

最终代码提交 `16d1d1b80afa2099b4d3f80a036a471af3023b24` 的完整 Program Ready、Windows 解包、普通跨进程 Save 和 Technical 门禁均通过；Program Ready 为六阶段 PASS、All 95/95、Save writer/reader 22/19、解包包体 33/33。最终包 66,224,106 bytes，SHA-256 `D365968E60F448C0EF86B588A5D0815496A8A77DC9B58001C0BE79988F5EC3CD`。详细边界与原始证据见 `D:/Dev/Repos/_verification/game-i-exit06-20261214/Report.md` 及同目录 `program-ready-final-16d1d1b8-r2/`。GUI 与 Owner 内容接受未验证；不合并、不作产品或发布审批。
