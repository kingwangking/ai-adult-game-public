# GAME-I 06：State 导出数组退出残留修复

## 来源与基线

- Owner 任务：工程治理 06「退出诊断与资源泄漏」，仅处理 `State.on_completion` 自引用导出数组及其现行退出门禁。
- 源版本：`d5efd3d21a5f823ce6a2eed8f3ebe3bf946e406d`，Godot `4.7.2.stable.official.ed1daf0bf`。
- 原始复现输入：`m7-verbose-soak.log`（来源 HEAD `92acc655cf4c6db7f2a4d09ac875e85a060ac65e`，仅作为线索，不代表本轮基线）。

## 现象

Godot 以 0 退出且现有场景循环标记成功，但详细退出日志报告 `GDScriptNativeClass`、`state.gd` 与 2 ObjectDB / 1 Resource 残留。最小实验需确认自引用属性与残留因果，并核对替代字段的 Inspector 元数据。

后续完整回归仍发现 Home 与 Town 各有一个匿名 `RefCounted` 退出残留。每个场景脚本与其对应 `.tscn` 都引用同一份 `FRMOpeningMapSpace`；受控 A/B 将脚本级 `preload()` 改为实例 `load()` 后，保留原 `.tscn` 异步加载即可清除该残留。冷启动测试仍必须走真实 New Game 路径。

## 验收

1. `on_completion` 保持 State 类型选择提示及现有 NodePath 场景序列化。
2. 运行时接受 `State` 及其子类；拒绝空、已释放或非 State 节点，且无效列表不得部分触发转换。
3. 修复后的冷导入、目标场景和既有程序路径不再出现 ObjectDB 或 Resource 退出残留。
4. 共享内容/性能诊断及 Windows 导出门禁拒绝 warning-only、旧 2/1 组合及成功标记伴随错误。
5. 不改变状态机转换、存档、玩法或任何产品/美术资料。
6. Home 首次输入可用时间继续满足 6 秒技术目标；Home/Town 仍经原场景加载路径，退出诊断为零。

## 边界

本工作只验证技术退出与受影响程序路径；不构成 GUI、视听品质、产品验收或发布批准。
