# Documentation

状态：本轮实现、定向验证及独立代码复核完成，2026-11-04；交付沿用 #161。长期 GAME-I 领域责任持续履行，不等于完整生产引擎成熟。

## 本轮交付

- 在 #161 基点 33036552 上正常合并 main@31c3b130（含已合并 #163），合并提交 f91b1be7；未回写已合并 PR。
- 新增 [程序生产入口](../../development/program-production.md)，核对真实模块消费者、适用边界、制作步骤与技术债责任。加载器、控件工厂、MapSpace 和演出合同均对应现有消费者；未把测试当第二业务消费者，未声称新事件零代码接入。
- 两个现有验证脚本支持可配置素材/模板环境变量，显式参数优先；补齐帮助与 [工具 README](../../../apps/rpg-godot/tools/test/README.md)。保留旧默认路径兼容，未引入新依赖或重建流水线。
- 视频手验工具建立跨根控件的 Tab/反向 Tab 焦点环，结束/失败后把焦点交给可用重播按钮。只修改 tests/nps/video_stage_runner.gd，不修改产品 Stage/Host/Save。

## 验证与证据范围

本地证据根为 `D:/Dev/Repos/_verification/`，不将私有素材或生成副本纳入 Git。

| 检查 | 实际结果 | 证据子目录 |
|---|---|---|
| 两入口 SelfTest | 均 exit 0 / PASS；独立消费者再次核对通过 | gv001-program-production-tools-20261104；独立复核记录 |
| 环境变量配置的 Opening performance-binding | cold import + case 2/2，绑定 146/0，exit 0 | gv001-program-production-tools-20261104/binding-positive |
| 缺 Godot / 缺 Opening 输入 | 分别非零退出；完整入口在 preflight FAIL，没有冻结/候选产物 | gv001-program-production-tools-20261104 下两个 negative 记录 |
| 视频定向回归 | 冷导入 exit 0；13 项焦点/暂停/低动态/结束重播检查，failures=0；原视频 runner 26/0 | gv001-video-manual-focus-20261104 |
| Standard Godot 原生窗口 | 自然结束后重播按钮有焦点；Enter 重播，再 Enter 暂停；截图已目视复核 | gv001-video-focus-native-20261104 |

视频源码 SHA-256：`C752388B6FD673FDEEFCAD344847EEDEFAA64D7C5A132521A4CCDFA472CDB2EA`。原生验证使用上述隔离项目，PID 72136 / HWND 50660938，身份核对后 CloseMainWindow 正常退出；两个原运行进程未操作。截图为 completed-replay-focus.png、replayed-paused.png。这是原生工具预览验证，不是新导出包或全程游戏验收。键盘探针退出仍有原有 2 ObjectDB / 1 Resource 诊断，不宣称无泄漏。

旧完整回归 69/69、Windows 包内 20/20 等仍仅对应 9cba6915 技术冻结及 gv001-full-20261103-run09；本轮未重打完整包，不能把旧包称为含焦点修复的新交付。实际异机接入、新成员效率、正式艺术/编排批次、完整自然试玩仍待真实任务验证。

## 后续责任

独立只读代码复核：stage_preferences 未发现阻断问题，核对代码与既有运行回执，未重跑全套。审查源码 SHA-256：run-program-ready.ps1 `73990589CA8AE38C487CCE87087035CEEB858EA6811D7779475FB3DDE6126915`；run-regressions.ps1 `ABFE79D118A22BA472A053E961B817C1F0D5E12DDAFE3DDBF74FDB4AFC47BD6`；视频源码同上。opening_flow 独立检查模块消费者和工具调用；ListCases 列出19项，但会验证输入并创建副本，文档已明确该行为。

继续按生产入口维护架构集中度、接入规模、资源退出告警和 #143 来源重叠等债务；下一次真实内容消费记录手动步骤、共享核心改动和返工，而非凭模块数量推算效率。旧 export 工具已确认存在且受版本控制，原导航保留。原有未提交捕图脚本不属于本轮交付。
