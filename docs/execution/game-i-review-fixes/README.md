# 程序复核修复任务

GAME-I 按 Owner 转交的 2026-12-12 本地独立审查修复两项缺陷，先 P1 后 P2。基线为 `c38f773a9d656943b187c2f4628d7d1a0f2b1058`，受控分支为 `codex/game-i-review-fixes-20261212`。原复现位于 `D:/Dev/Repos/_verification/local-review/main-c38f773a-1212/Review.md`。本任务交付可复核 PR，合并由后续独立复核和 Owner 决定。

## 范围和验收

1. P1 修复共享版本被备份静默遗漏。交付的 `asset_id`、`version`、`batch` 保留大小写不敏感的 `.partial-` 临时命名空间。备份只跳过共享目录第三层、名称为 `.partial-` 加 32 位十六进制 GUID、且没有完成回执的写入暂存目录。既有完成版本或其他冲突目录明确失败，提供恢复路径，不能封存遗漏版本的快照。普通版本、临时前缀文件名、正常重试和实际未完成 staging 继续工作。
2. P2 固定两个既有 canonical 地图的必需目标、动作、arrival 和 route 身份，以及 route 对应的路径、门禁和目的 arrival。合同来自原 `village-assembly.tres`、`town-assembly.tres` 和原 World 的动作映射。先检查 ID、动作、路线字段和标签的 String 类型，再检查其值，缺字段、错误类型、改名、合法动作错配、有效但错误的路线字段组合均拒绝。坐标、颜色、展示文字及集合顺序继续可配置。共享 `validation_error()` 供内容预检和运行时 mount 使用，拒绝发生在首次节点、目标或章节来源变更前。

## 执行和证据

沿用 `Invoke-AssetPool`、`Invoke-AssetBackup`、`Test-LocalAssetSharing`、`FRMWorldMapAssembly`、`ContentProductionPreflight`、`type-world-assembly` 和 Program Ready 流水线。测试补进现有入口，原动作实现及资源保持原版本。

- 先用主线工具重现 P1，再用 Pool 测试核对 Receive、Share、快照复制与回执校验。备份复制测试直接载入生产函数体，保留不同物理磁盘门槛。
- P2 定向测试覆盖合同、内容预检和实际运行时注册拒绝，再核对真实地图消费者及合法布局变体。包内测试在内存检查嵌入资源，兼容只读 PCK。
- 在精确候选提交运行本地资源入口检查、Pool/LFS/Worktrees 验证、完整 Godot 回归及 Windows Debug 包内复验。结果以实际退出、原始日志、源码和包哈希判定。
- 本轮输入、临时配置、存档试验和输出使用 `D:/Dev/Repos/_verification/game-i-review-fixes-20261212`。用户要求本轮只用 D 盘，跨物理盘的 Create/Restore 演练另记 `NOT_RUN`，不能绕过门槛或引用旧 PASS 代替。
- 最终 PR 记录精确 base/head、已执行检查及原始证据。保留失败尝试和后续修正的日志，不把作者验证当作独立 Review。

## 恢复与交接

旧共享目录出现 `.partial-` 冲突时，先保全原目录与回执。根据原 Handoff 在合法的新身份下重新 Receive/Share，核对全部成员后重做备份。脚本不自动重命名或移除既有版本。

独立 Review 消费最终 PR HEAD 及上述证据根，复核两项正反例、原有回归和证据归属。Owner 工作树、正式美术、共享资源和运行中的旧进程继续由其原责任人持有。
