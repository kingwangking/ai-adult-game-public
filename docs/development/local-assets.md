# 本地资源共享操作

项目接收根为 `D:/AI-Assets/ai-adult-game`。接收岗位在领取的批次内接收原件或加工件。GAME-I 通过原 Handoff 取得技术消费授权，随后集成到自己的工作树。资产的用途、许可与审批以原 Handoff 为准。

| 位置 | 用途 |
| --- | --- |
| `incoming/web-art` 和 `incoming/dot` | 已下载、按来源与批次组织的交付 |
| `shared/original` 和 `shared/processed` | 已核验的不可覆盖版本 |
| `lfs-store.git` | 本机持久发布库 |
| Git common dir 下的 `lfs/objects` | 可重建的工作缓存 |
| `C:/Users/LOCAL_USER/AI-Assets-Backup/ai-adult-game` | 独立物理盘上的完整快照 |

## 接收和共享

从原 Handoff 取得文件标识、实际已下载字节和授权范围。为交付生成本地 JSON 投影。必填字段为 `asset_id`、`version`、`batch`、`source`、`source_id`、`task`、`handoff`、`owner_scope`、`license`、`age_use`、`approval`、`kind`、`derived_from` 和 `files`。

- `source` 为 `web-art` 或 `dot`。 `kind` 为 `original` 或 `processed`。原件的 `derived_from` 可为空数组。
- `approval` 填原 Handoff 对应的 `technical`、`research` 或 `approved`。
- 每个文件填 `filename`、绝对本地路径 `local_path`、实际 `bytes`、`sha256` 和 `spec.format`。`spec.format` 填去掉开头点号的文件扩展名，例如 PNG 填 `png`。PNG 另填 `spec.width` 与 `spec.height`。接收脚本核对格式标识和 PNG 尺寸，Godot 导入验证实际纹理解码。

从工程根运行下列命令，为每步选择新的证据目录。独立演练将 `$assetRoot` 指向自己创建的隔离目录，并使用获准的旧资产。

```powershell
$repo = (Get-Location).Path
$assetRoot = 'D:/AI-Assets/ai-adult-game'
$delivery = $env:ASSET_DELIVERY_FILE
$evidence = $env:ASSET_EVIDENCE_ROOT
pwsh -NoProfile -File scripts/assets/Invoke-AssetPool.ps1 -Action Receive -RepositoryRoot $repo -AssetRoot $assetRoot -DeliveryFile $delivery -EvidenceRoot "$evidence/receive"
if ($LASTEXITCODE -ne 0) { throw 'Receive failed' }
pwsh -NoProfile -File scripts/assets/Invoke-AssetPool.ps1 -Action Share -RepositoryRoot $repo -AssetRoot $assetRoot -DeliveryFile $delivery -EvidenceRoot "$evidence/share"
if ($LASTEXITCODE -ne 0) { throw 'Share failed' }
```

`result.json` 分别记录 `BYTES_VERIFIED` 和 `SHARED`。同版本同内容重复执行返回已存在版本。变更内容时分配新版本。活动锁、冲突或中断后检查回执及暂存目录，再以原合同重试。

## 版本化与检出

当前 LFS 范围为玩家纹理、HUD 心形纹理和 `apps/rpg-godot/assets/runtime/` 下的 PNG。相应 `.import` 配置进入 Git。对实际提交运行 `Invoke-LocalLfs.ps1 -Action Publish`，参数为 `RepositoryRoot`、`AssetRoot`、`Ref` 和新 `EvidenceRoot`。发布回执核对提交指针和文件哈希，并从独立缓存读回持久对象。Git ref 推送使用同一个已核本地端点。

检出后对当前精确提交运行 `-Action Hydrate`，通过后运行 `-Action Verify`。这些命令使用与 Publish 相同的参数。两个工作树可共用对象缓存，每个工作树各自持有该提交的文件和导入配置。进入 Godot 前查看通过回执。缺失或损坏的发布对象按 OID 从验证过的快照恢复。

Program Ready、冷导入回归与 Windows Debug 打包会复制受控 PNG 的 `.import`，并将其纳入候选源码清单。受控纹理只有 LFS 指针或缺少导入配置时，副本准备失败。`.godot` 和其他自动生成的 `.import` 继续从冷副本排除。

## 快照与独立恢复

用 `Invoke-AssetBackup.ps1 -Action Create` 保存精确提交与该版本的对象闭包。必要参数为 `RepositoryRoot`、`AssetRoot`、`Ref`、`BackupRoot`、`SnapshotId` 和新 `EvidenceRoot`。用 `RecoveryInputsRoot` 纳入明确获准的构建输入。Git 安装在 D 盘时，在输入目录的 `toolchain/git` 放入已验证的 C 盘便携副本。

Create 核对 Git bundle、所选提交的 LFS 端点和发布对象，再封存成员清单。独立试验可将本机隔离池的 file 端点写进试验仓库；恢复保留提交原文，并将实际传输指向 C 盘新库。检查 `result.json` 和快照内的 `COMPLETE.json`。从快照运行 `restore-tools/Invoke-AssetBackup.ps1 -Action Verify`，参数为 `BackupRoot`、`SnapshotId` 和新 `EvidenceRoot`。

### 旧共享版本命名冲突的隔离演练

先在 D 盘新建隔离池、证据目录与隔离目录，复制需调查的共享版本及其 `delivery.json` 到隔离池。核对目录路径、成员、大小和 SHA-256，记录原 Handoff、原路径及身份。对这个副本运行快照扫描，确认 `.partial-` 冲突明确阻断；确认没有活动写入者，并确认隔离目录是共享扫描根之外的新目录。将隔离副本移入该目录，重新核对全部成员哈希并保存隔离回执。保留原交付和隔离副本，回执包含原路径、隔离路径、成员路径、大小和哈希。

根据原 Handoff 为副本分配合法的新资产 ID 或版本，使用隔离副本作为输入，依次运行 Receive 和 Share。核对新版本的每个成员，再在隔离池执行扫描、复制和成员回执校验。损坏任一复制成员应使校验失败。需要撤销时，保留新旧回执和双方字节，将隔离副本恢复到隔离池的原路径并再次确认扫描阻断。正式共享池的变更由资源接收岗位按原交接合同执行。

`Test-LocalAssetSharing.ps1 -Phase Pool` 包含这条 D 盘隔离流程，结果及 `quarantine-receipt.json` 位于指定证据目录。此演练验证扫描、重新交付和复制成员完整性。跨物理盘 Create/Restore、冷导入、打包与读档需在获准的另一物理盘另行执行并记录耗时。本次 D 盘演练不改变备份工具的不同物理盘门槛。

独立恢复时先核对已登记的恢复工具哈希。从同一快照调用 `-Action Restore` 并另传全新 C 盘 `RestoreRoot`。工具在 C 盘建立 Git 工作目录、共享目录、发布库和工作缓存，按快照哈希检出。准备运行游戏时使用已恢复的 `inputs` 中的工具、模板及授权资源。

用快照内的 `Invoke-LocalLfs.ps1 -Action Verify` 复核恢复结果。`RepositoryRoot` 和 `AssetRoot` 分别填写 `RESTORED` 回执的 `repository` 和 `pool`，`Ref` 使用回执的 `commit`。恢复仓库只为该提交保留来源端点身份，Hydrate 和 Verify 的实际库仍以 C 盘配置为准。

恢复时工作目录停在快照提交。现有 Program Ready 入口要求具名分支。先用已核验的 C 盘 Git 在恢复仓库执行 `git switch recovery`，再核对 `git rev-parse HEAD` 与 `RESTORED` 回执的 `commit` 一致。构建和验证输出另写到新 C 盘路径。

## 工程交接

- [范围与验收规格](../execution/local-assets-sharing/Spec.md)
- [工具入口与操作速查](../../scripts/assets/README.md)
- [实施命令和回退配方](../execution/local-assets-sharing/Implement.md)
- [验收矩阵与证据](../execution/local-assets-sharing/Documentation.md)
- [原资产交接标准](../production/art/ASSET-HANDOFF.md)
