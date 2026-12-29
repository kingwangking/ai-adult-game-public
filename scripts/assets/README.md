# 本地资源工具

在 Windows PowerShell 7 中从受控工程工作树运行。每次写入独立的 `EvidenceRoot`，以真实退出码和该目录的 `result.json` 或 `summary.json` 判断结果。

| 入口 | 操作 |
| --- | --- |
| `Invoke-AssetPool.ps1` | `Inspect` 查看布局。`Receive` 核对交付清单与字节。`Share` 生成不可覆盖的共享版本。 |
| `Invoke-LocalLfs.ps1` | `InitStore` 建立或核对本地裸库。`Verify` 核对精确提交的工作文件。`Publish` 发布后从空缓存读回。`Hydrate` 取回精确提交的文件。 |
| `Invoke-AssetBackup.ps1` | `Create` 封存提交、对象、共享版本和授权输入。用快照内入口执行 `Verify` 与 `Restore`。 |
| `Test-LocalAssetSharing.ps1` | `-SelfTest` 检查入口。`-Phase` 选择 `Baseline`、`Pool`、`Lfs`、`Worktrees`、`Recovery` 或 `All`。实际试验使用独立目录。 |

使用 [本地资源共享操作](../../docs/development/local-assets.md) 确定资产根、交付格式和恢复步骤。发布、恢复、配置回退和实机验收的完整配方见 [Implement](../../docs/execution/local-assets-sharing/Implement.md)。
