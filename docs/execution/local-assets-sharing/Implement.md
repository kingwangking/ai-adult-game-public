# 本地 Assets 共享系统 — Implement Runbook

工作包：[Spec](Spec.md) · [Plan](Plan.md) · [Implement](Implement.md) · [Documentation](Documentation.md) · [执行目录](../README.md)

- 操作入口见 [本地资源共享操作](../../development/local-assets.md)。当前阶段和验证结果见 [Documentation](Documentation.md)。

## 1. Start / Resume

先读根AGENTS→个人资产路由→COMMON/GAME-I→本四文档→当前阶段所需文件。核对Owner当前指令、实时main/#171/#172/接收对话、Claim、checkout与所有dirty。使用本包独立分支，保全主checkout与其他工作树；只加载当前阶段需要的旧资产/代码，不遍历全部美术历史。

实现工作树为 `D:/Dev/la-impl`，分支为 `codex/local-assets-sharing-implementation-20261106`。每次验证使用全新的证据目录。实现授权、基线与最新回执见 Documentation。

若#173已作为纯规划/Review机制合并，M0从核实的`origin/main`新开受控实现分支，沿同一四文档和一份实现PR连续执行；不把已关闭的规划PR冒充实现PR，也不重写原审查证据。

## 2. 已存在的只读命令（可立即执行）

以下在本包工作树运行；PowerShell原生命令之后即时检查真实`LASTEXITCODE`，PowerShell脚本用独立`pwsh -File`调用，避免遗留native退出码。

```powershell
git status --short
git rev-parse HEAD
git rev-parse origin/main
git rev-parse --path-format=absolute --git-common-dir
git worktree list --porcelain
git lfs version
git lfs env
git config --show-origin --get filter.lfs.smudge
git config --show-origin --get core.hooksPath
git ls-tree HEAD .gitattributes .lfsconfig
git ls-tree -r --name-only HEAD apps/rpg-godot
Get-Volume -DriveLetter C,D
Get-Partition -DriveLetter C,D
```

`git config --get`键不存在可退出1，此处是观察，不假报工具失败；不得打印配置全量或带凭据URL。环境证据只保存必要的已脱敏端点/来源与键是否存在。

## 3. 实施接口合同

工具复用PowerShell/.NET文件与Hash、原生Git/LFS命令。必要公共辅助函数限`scripts/assets/LocalAssets.Common.psm1`，避免复制安全/进程处理；无数据库/调度框架。此节冻结最小可执行接口；实现若需增字段，保持旧命令兼容并在Documentation记原因。

| 脚本 | Action/必需参数 | 输出/失败 |
| --- | --- | --- |
| `scripts/assets/Invoke-AssetPool.ps1` | `Inspect/Receive/Share`；`RepositoryRoot,AssetRoot,EvidenceRoot`；Receive/Share另需`DeliveryFile` | 交付/操作回执指向原Handoff，实际文件/Hash/状态；失败非零，完整版本不可覆盖 |
| `scripts/assets/Invoke-LocalLfs.ps1` | `Inspect/InitStore/Verify/Publish/Hydrate`；`RepositoryRoot,AssetRoot,EvidenceRoot`，Verify/Publish/Hydrate需`Ref` | 实际端点、refs、OID/size、发布或检出证明；不自动远程回退 |
| `scripts/assets/Invoke-AssetBackup.ps1` | `Create/Verify/Restore` 共享 `BackupRoot,SnapshotId,EvidenceRoot`。Create 需 `RepositoryRoot,AssetRoot,Ref`，可指定 `RecoveryInputsRoot` 打包批准的恢复输入。Restore 另需 `RestoreRoot`，从快照的 `restore-tools/` 运行 | 快照成员、完整标记和恢复回执。Verify 与 Restore 只接收快照输入 |
| `scripts/assets/Test-LocalAssetSharing.ps1` | `Phase=Baseline/Pool/Lfs/Worktrees/Recovery/All`，`RepositoryRoot,AssetRoot,EvidenceRoot`。Recovery 与 All 另需第二盘上的 `BackupTestRoot`，按环境指定 `RecoveryInputsRoot` | 在隔离根执行正负用例，逐项记录真实退出。游戏验收沿第 6 节的现有入口 |

所有工具实现后有`-SelfTest`入口，检查参数/路径/进程退出合同；SelfTest不替代端到端/游戏验证。`DeliveryFile`是原Handoff投影，包含明确来源与授权，局部文件接收与真实Drive/Library下载回执分开。缺真实下载工具则报具体限制，不能编造成功。

## 4. M0→M7执行顺序

| 阶段 | 实际操作 | 必须验证后再推进 |
| --- | --- | --- |
| M0 | 冻结main/输入/旧消费者、工具/引擎、Git与Hook配置、资产根/缓存、磁盘、原进程；建立新EvidenceRoot | D01；记录实际基线，不改共用配置；盘点是否已有外部Writer新文件 |
| M1 | 先实现Pool/公共路径/证据/退出处理；用两份已有合法旧文件构造WEB-ART与DOT明确技术交付 | V01全矩阵；只在独立试验资产根发布，主shared接收仍归原岗位 |
| M2 | InitStore仅在空新隔离根；实现端点解析/验证、Publish/Hydrate；接上原生LFS | V02；实际空缓存读取对象，错误端点和缺对象在Git指针推送前拒绝 |
| M3 | 选两真实旧消费者；做精确LFS规则与Import白名单；保持原像素；新增native前置校验 | V03；cold import和真实资源消费；其他历史文件不批量脏改 |
| M4 | 从明确refs创建自己受控A/B工作树；建立非共享Git目录空缓存副本 | V04/V05；无网络/原缓存依赖；出错只修隔离输入 |
| M5 | 实现快照Create/Verify/Restore，核C/D磁盘；复制冻结闭包及恢复入口至C；从新C目录独立恢复 | V06；原路径失效和全C无D依赖分别核验，损坏/半成品拒绝；不碰真实源库 |
| M6 | 最终程序/资产冻结；新批次旧素材走全流程；执行原有游戏完整相关流水线和Windows检查 | V01–V07最终同源链；原始进程退出、包/截图/Save前后摘要齐全 |
| M7 | 非作者沿稳定文档执行；提交独立Review并修复；明确激活repo配置、验证所有受影响树并演练回退 | D09/D10；没有授权独立操作者就Pending，不用作者自测替换；最终PASS及必要门禁通过后按Owner条件授权合并 |

每阶段执行→定向验证→失败定位/修复→复验→Documentation记录→推进。工具错误和普通导入/测试失败不逐次请示，不减弱Spec来换PASS。

## 5. 运行配方

以下命令演示已实现的入口。使用前核对 Documentation 中的通过范围。`ASSET_DELIVERY_FILE` 指向原 Handoff 的本地交付文件，需绑定明确的技术用途和实际字节。

```powershell
$repoForAssets = (Get-Location).Path
$assetRootForRun = 'D:/AI-Assets/ai-adult-game'
$evidenceForRun = 'D:/Dev/Repos/_verification/local-assets-sharing-20261106/m1-pool-01'
$deliveryForRun = $env:ASSET_DELIVERY_FILE
if ([string]::IsNullOrWhiteSpace($deliveryForRun)) { throw 'Missing actual delivery input' }
pwsh -NoProfile -File scripts/assets/Invoke-AssetPool.ps1 -Action Receive -RepositoryRoot $repoForAssets -AssetRoot $assetRootForRun -DeliveryFile $deliveryForRun -EvidenceRoot $evidenceForRun
if ($LASTEXITCODE -ne 0) { throw 'Receive failed; preserve input and logs' }
```

主资产根只能在该具体批次已归本Writer时使用；否则将`assetRootForRun`改成本次EvidenceRoot内的隔离资产根。每次命令使用新子EvidenceRoot；Share读取原delivery及已校验incoming，不能借Receive退出0跳过字节核验。

```powershell
$refForAssets = (git rev-parse HEAD).Trim()
if ($LASTEXITCODE -ne 0) { throw 'Cannot resolve frozen ref' }
pwsh -NoProfile -File scripts/assets/Invoke-LocalLfs.ps1 -Action Verify -RepositoryRoot $repoForAssets -AssetRoot $assetRootForRun -Ref $refForAssets -EvidenceRoot 'D:/Dev/Repos/_verification/local-assets-sharing-20261106/m2-verify-01'
if ($LASTEXITCODE -ne 0) { throw 'Do not push pointer refs' }
pwsh -NoProfile -File scripts/assets/Invoke-LocalLfs.ps1 -Action Publish -RepositoryRoot $repoForAssets -AssetRoot $assetRootForRun -Ref $refForAssets -EvidenceRoot 'D:/Dev/Repos/_verification/local-assets-sharing-20261106/m2-publish-01'
if ($LASTEXITCODE -ne 0) { throw 'LFS publish failed' }
```

```powershell
$backupRootForRun = 'C:/Users/LOCAL_USER/AI-Assets-Backup/ai-adult-game'
pwsh -NoProfile -File scripts/assets/Invoke-AssetBackup.ps1 -Action Create -RepositoryRoot $repoForAssets -AssetRoot $assetRootForRun -BackupRoot $backupRootForRun -SnapshotId 'acceptance-01' -Ref $refForAssets -EvidenceRoot 'D:/Dev/Repos/_verification/local-assets-sharing-20261106/m5-backup-01'
if ($LASTEXITCODE -ne 0) { throw 'Snapshot incomplete; no completed marker' }
```

下段在 C 盘独立执行。先按可信快照回执核对 `restore-tools/` 入口、模块哈希及快照标记。若 Git 安装在 D 盘，Create 通过 `RecoveryInputsRoot` 纳入相对路径为 `toolchain/git` 的已核便携副本。Restore 从 C 盘快照调用入口，进程只使用 C 盘工具。

```powershell
$backupRootForRecovery = 'C:/Users/LOCAL_USER/AI-Assets-Backup/ai-adult-game'
$recoveryRootForRun = 'C:/Users/LOCAL_USER/AI-Assets-Recovery/ai-adult-game/m5-restored-01'
Push-Location -LiteralPath (Join-Path $backupRootForRecovery 'acceptance-01')
try {
    pwsh -NoProfile -File restore-tools/Invoke-AssetBackup.ps1 -Action Restore -BackupRoot $backupRootForRecovery -SnapshotId 'acceptance-01' -RestoreRoot $recoveryRootForRun -EvidenceRoot 'C:/Users/LOCAL_USER/AI-Assets-Recovery/ai-adult-game/m5-restore-log-01'
    if ($LASTEXITCODE -ne 0) { throw 'Restore failed' }
} finally { Pop-Location }
```

Restore 仅接收快照输入，始终写新目录。D 盘失效演练核对全 C 绝对路径及实际子进程和传输回执，物理 D 盘仍在线。运行第 6 节整包入口前，用 C 盘 Git 在恢复仓库执行 `git switch recovery`，并核对 `git rev-parse HEAD` 与恢复回执的 `commit` 一致。该分支由恢复入口创建，整包预检需要具名分支。

## 6. 复用现有游戏入口

以下脚本在main已存在；先读其参数和[测试工具README](../../../apps/rpg-godot/tools/test/README.md)，核实引擎、模板与私有旧输入，再调用。`run-program-ready`组织原有冷导入、完整回归、正常Save、导出和包内复验；本系统检查资产完整性后接它，不复制其内部流程。

```powershell
pwsh -NoProfile -File apps/rpg-godot/tools/test/run-program-ready.ps1 -SelfTest
if ($LASTEXITCODE -ne 0) { throw 'Existing pipeline entry failed' }
pwsh -NoProfile -File apps/rpg-godot/tools/test/run-regressions.ps1 -SelfTest
if ($LASTEXITCODE -ne 0) { throw 'Existing regression entry failed' }
```

实际完整调用按该README的现有`GodotExe/ExportTemplatesRoot/OpeningArtRoot/LegacyArtRoot/OutputRoot/ContentProfile`参数，在**恢复后的最终源码**执行，并将真实source/dirty写入原回执。预先`-ListCases`核实际用例集合，不硬编码#171的94/33作为本包基线。没有私有输入时先核既有受控输入，不从Owner未提交PNG猜素材；相关Done保持未验，不静默换成只跑SelfTest。

Windows验证使用自己的新包、新用户根和经PID/启动时间/路径核对的窗口，观察实际Player与HUD、暂停、Save→退出→新进程Continue；不操作四个旧Mono进程。必要时复用项目已获准的R2R有界键盘脚本，保存截图/退出证据。

## 7. 收敛、修复和STOP

按D01–D10核对Spec↔Plan↔实际源码/配置↔原始证据↔稳定文档，Reference Gate分Matched/Intentional Deviation/Unexplained Deviation/Missing Fundamental。缺对象、指针残留、错误端点、未完成快照、未知实际退出、未实际独立复演均不能签Ready。

Owner已授权调用本地常驻LOCAL-REVIEW，实际对话ID在Documentation。主执行者提交PR、精确head/base、审查类型与证据，读取其独立结果；CHANGES_REQUIRED由原Writer修复并提交新SHA复核。最终精确版本PASS、必要检查/仓库门禁通过、依赖明确后可自行转Ready并按期望head合并，记录merge SHA和origin/main；发布仍须Owner决定。普通修复只重跑受影响验证，最终源码/资产改变必须补同源链；纯文档修正只重验链接/命令/diff。不因缺网页Reviewer停下已授权工程任务，也不把本地Review变成自动PASS。

STOP采用Spec人工边界。回退时保留incoming失败副本、不可变发布对象、有效快照；恢复repo键与Hook的本次前值，不删除原资产或他人工作。接续者从Documentation的最后已证里程碑继续，不从聊天记忆重造状态。

### 仓库配置激活与回退

配置作用于 Git common dir。先在隔离仓库验证本机端点和回退，记录 `lfs.url`、`lfs.pushurl`、`lfs.repositoryformatversion`、`filter.lfs.*` 的逐键原值，以及 `pre-push`、`post-checkout`、`post-commit`、`post-merge` 的原文件和哈希。核查 `core.hooksPath` 和各工作树的 HEAD、状态，再使用仓库级 `git config --local` 设置 `lfs.url`、`lfs.pushurl` 为 `file:///PRIVATE_LOCAL_PATH`，执行 `git lfs install --local --skip-smudge`。检查各树 `git lfs env` 的有效 `Endpoint` 与 `LocalMediaDir`。

回退从该次激活前的回执逐键执行 `git config --local --unset-all <key>`，然后按原顺序 `git config --local --add <key> <value>` 恢复多值键。对照激活前后 Hook 哈希，恢复该次变动的原文件。本轮已有 Hook 原样保留。回退后重核配置、Hook 和各树状态，保留资产池、对象和快照。
