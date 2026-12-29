# 程序高质量工程收敛 — Implement Runbook

工作包导航：[Spec](Spec.md) · [Plan](Plan.md) · [Implement](Implement.md) · [Documentation](Documentation.md) · [执行目录](../README.md)

- Status: IMPLEMENTED / ACCEPTANCE COMPLETE
- Current Milestone: M0–M7完成；程序冻结95249d62，完整流水线/GUI/U1–U4已验证，D08按Owner获批的Windows固定容量校准通过；见Documentation §8。新输入接入后按受影响范围复验，合并/发布决定独立。
- Spec 为冻结意图，Plan 为方案，Documentation 为实际结果。哪些命令实际执行以原始回执为准。

## 1. Start / Resume

1. 读项目 AGENTS、个人资产路由、COMMON/GAME-I、受影响产品批准范围，然后读本四文档与最新证据。身份仍是本对话 GAME-I，不能继承其他对话 Claim。
2. 核对实时 main、#167状态/HEAD、当前独占写区及 dirty；不改变Owner主工作树，不覆盖已有文件/档案、不碰原运行进程。
3. 按Spec依赖合同选最新main建隔离实施分支；若延续本规划PR，在确认仅本作者变更后沿原分支更新。不为每个M新开PR。#167未合并时明确候选依赖，不自动merge主干。
4. 从当前阶段所需源码开始读：素材→home/town与加载器/map-space；装配→World两方法与content-map；工具→batch/preflight/author；恢复→compatibility/Save与case。不再遍历全库。
5. 实施范围内先修复再推进。每阶段记录source/输入、命令/退出码、变化、失败/修复、Done状态。M0–M7是内部检查点，不逐项请求批准。

## 2. 阶段操作与退出

| 阶段 | 执行动作 | 最小验证 / 退出 |
| --- | --- | --- |
| M0 | 复核依赖/权限；冻结合法旧输入和工具版本；建立本机同条件基线、四类旧档副本；登记原错误/预算 | C0/C1/C2/C5采样基线；D01。不得将超界当新预算；缺输入只隔离相关路径 |
| M1 | 实现最小来源/绑定；迁移home/town和默认Resource；去掉可替换来源常量；失败先留原sprite | C2+拟新增来源case；V01/V02/V06；D02。实际两版旧输入仅改Resource/Scene |
| M2 | 迁出两处地图装配描述；白名单动作连接现有World方法；保持ID/节点/顺序/旧覆盖 | C2原消费者、identity/map-composition/outcomes、触及的Retained路径；D03 |
| M3 | 新类型进入同一preflight/依赖图/快照/dock；补示例/字段帮助/预览 | C3与工具负例，CLI/Inspector一致、旧文件不变；D04 |
| M4 | 旧默认/版本/edition/地图路径兼容；副本迁移；清理解绑和已拥有路径的退出诊断 | V05/V06矩阵、20次新绑定循环；C2升级case；D05 |
| M5 | 冻结机制提交；制作U1–U3，工具中记录成本/编辑清单；另一操作者按文档接入 | C4+每单元实际旅程；脚本Hash双清单；D06/D07。失败需机制修复则回前阶段重冻，重做受影响样本 |
| M6 | 同一最终冻结源运行完整流水线；GUI与成对性能、新绑定循环同源复验 | C5；D08。实际进程退出整数码、Save前后/包Hash，不能拼旧证据 |
| M7 | 逐项Spec/Plan/diff/证据/规范收敛；更新稳定导航/合同，提交独立Review，修复后复验 | C6；D09。作者检查不能标独立Review；Owner决定合并/发布 |

## 3. 命令与工具复用

以下从**隔离实施工作树的仓库根**运行。所有输入由实际环境参数提供；私有根不写进游戏Resource，不复用Owner正常用户目录。示例变量须先在本机配置，缺项立即失败。

### C0 — 环境与源码冻结

```powershell
$ErrorActionPreference = 'Stop'
$repo = (git rev-parse --show-toplevel).Trim()
$project = Join-Path $repo 'apps/rpg-godot'
$sourceCommit = (git rev-parse HEAD).Trim()
$dirty = @(git status --porcelain)
if ($dirty.Count -gt 0) { throw 'Commit owned changes before freezing verification source.' }
$requiredInputs = @('GODOT_EXE','GV001_OPENING_ART_ROOT','GV001_LEGACY_ART_ROOT',
  'GODOT_EXPORT_TEMPLATES_ROOT','GAME_I_QUALITY_EVIDENCE_ROOT')
foreach ($name in $requiredInputs) {
  $value = [Environment]::GetEnvironmentVariable($name, 'Process')
  if ([string]::IsNullOrWhiteSpace($value)) { throw "Missing input: $name" }
}
$godotExe = (Resolve-Path -LiteralPath $env:GODOT_EXE).Path
$openingArt = (Resolve-Path -LiteralPath $env:GV001_OPENING_ART_ROOT).Path
$legacyArt = (Resolve-Path -LiteralPath $env:GV001_LEGACY_ART_ROOT).Path
$exportTemplates = (Resolve-Path -LiteralPath $env:GODOT_EXPORT_TEMPLATES_ROOT).Path
$evidenceRoot = [IO.Path]::GetFullPath($env:GAME_I_QUALITY_EVIDENCE_ROOT)
if (Test-Path -LiteralPath $evidenceRoot) { throw 'Choose a NEW evidence root.' }
if ($evidenceRoot.StartsWith($repo.TrimEnd('\','/') + [IO.Path]::DirectorySeparatorChar,
    [StringComparison]::OrdinalIgnoreCase)) { throw 'Evidence must be outside checkout.' }
New-Item -ItemType Directory -Path $evidenceRoot | Out-Null
git status --short
git log -1 --format=fuller
& $godotExe --version
if ($LASTEXITCODE -ne 0) { throw 'Godot version check failed.' }
Get-Command ffmpeg,ffprobe -ErrorAction Stop | Select-Object Name,Source
```

保存完整SHA、程序树清单、Godot/模板/工具版本、设备/窗口、输入白名单/Hash。引擎和模板保持现有锁定4.7.2合同；实际版本不同先解决，不自动升级。EvidenceRoot及各子目录必须新建，重复运行换后缀，不覆盖第一次失败。sourceCommit变更后重新赋值，不能将旧SHA带到新代码。

### C1 — 现有工具自检

仅在修改对应工具/失败规则或M0确认环境时运行；它不证明Godot游戏或GUI通过。

```powershell
& "$project/tools/test/run-regressions.ps1" -SelfTest
if ($LASTEXITCODE -ne 0) { throw 'Regression harness self-test failed.' }
& "$project/tools/test/run-program-ready.ps1" -SelfTest
if ($LASTEXITCODE -ne 0) { throw 'Program-ready harness self-test failed.' }
```

### C2 — 冷导入和受影响回归

```powershell
& "$project/tools/test/run-regressions.ps1" -GodotExe $godotExe `
  -ProjectPath $project -SourceCommit $sourceCommit -Suite Opening `
  -OpeningArtRoot $openingArt -LegacyArtRoot $legacyArt `
  -EvidenceRoot (Join-Path $evidenceRoot 'm1-opening-01')
if ($LASTEXITCODE -ne 0) { throw 'Focused regressions failed; preserve and repair.' }
```

wrapper创建 `m1-opening-01/first-import-project`，后续author/预览使用该隔离副本。当前main的 `opening-home/opening-town/opening-outcomes` 属于FULL_ONLY，故上例运行完整Opening，不能加这三个CaseNames伪造定向可执行性。只改类型工具时可在新EvidenceRoot传 `-CaseNames @('content-map-identity','type-map-composition','type-content-preflight')`；执行前核对冻结版本FOCUSED表，ordered writer/reader必须完整有序组，不能拆跑。M2触及旧World的哪些路径，额外选择对应Retained用例；M4用现有 `type-content-upgrade` 及新增兼容负例。最终All由C5统一执行，不用机械重复。

**拟新增case合同（尚未实现，不要现在调用）**：来源/绑定正负例、home/town替换与20次释放、装配合同、批次新依赖/诊断/快照、兼容矩阵。放入既有tests和run-regressions，明确FOCUSED或FULL_ONLY及独立退出策略，按真实行为命名；对应包内消费者检查也登记到run-program-ready。不要以“测试数量达到旧值”替代检查新字段。

### C3 — 同一内容工具预检/快照/比较

```powershell
$importedProject = Join-Path $evidenceRoot 'm1-opening-01/first-import-project'
& "$project/tools/content/Invoke-ContentAuthor.ps1" -GodotExe $godotExe `
  -ProjectPath $importedProject -Action validate-batch `
  -Source 'res://content/production/type-engine/b1.tres' `
  -EvidenceRoot (Join-Path $evidenceRoot 'm3-existing-batch-01')
if ($LASTEXITCODE -ne 0) { throw 'Batch preflight failed.' }
```

新增素材/装配批次实现后，将Source替换为**实际存在**的新batch，并在Documentation记录路径。`-Action snapshot-batch -Source <旧batch> -Output <新content快照.tres>`，再 `-Action compare-batch -Source <冻结旧快照> -Target <新batch>`；每次传相同已导入隔离ProjectPath和新的EvidenceRoot。不能拿更新后的同一资源比较两次伪造兼容。预览复用现有 `Invoke-ContentPreview.ps1`，按实际帮助传值，独立UserDir/时限，不直接在Owner源码导入。

### C4 — 制作演练与成本

```powershell
& "$project/tools/content/rehearse-content.ps1" -GodotExe $godotExe `
  -ProjectPath $project -SourceCommit $sourceCommit -OpeningArtRoot $openingArt `
  -EvidenceRoot (Join-Path $evidenceRoot 'm5-rehearsal-u1-01')
if ($LASTEXITCODE -ne 0) { throw 'Rehearsal failed.' }
```

该现成配方只证明其原技术事件/地图/演出；**重复跑三次不等于U1–U3**。M3/M5在同一工具补齐新来源绑定与配方参数，或者按工作台原生命令在三个独立副本制作Plan中不同输入，留下可重放recipe和实际产物。原配方只比对scripts的Hash，本包另记录 `scenes/**/*.gd`，测试探针单列；不得用漏算局部消费者声称L=0。

每单元记录：operator身份/环境、template/input/source SHA、编辑文件及C0/C1/C2/L/K、按顺序手工步骤、主动制作/诊断分钟、工具等待秒、首次失败、修复与重跑、世界/Stage/Host/Save结果。新机制修复不藏进“内容制作”；机制冻结后重新计算。非作者照导航做一次合法变体，不代写对方回执；暂无操作者则D07 Pending，但继续M6等无依赖工作。

### C5 — 最终同源候选、实机与性能

```powershell
$sourceCommit = (git rev-parse HEAD).Trim()
if (@(git status --porcelain).Count -gt 0) { throw 'Final source must be clean.' }
pwsh -NoProfile -File "$project/tools/test/run-program-ready.ps1" -GodotExe $godotExe `
  -ProjectPath $project -OpeningArtRoot $openingArt -LegacyArtRoot $legacyArt `
  -ExportTemplatesRoot $exportTemplates -ContentProfile technical-placeholder `
  -OutputRoot (Join-Path $evidenceRoot 'm6-final-package-01')
if ($LASTEXITCODE -ne 0) { throw 'Final pipeline failed.' }
```

完整命令复用冻结、All、旧批次、Save、导出与包内测试；M3/M4需把新批次/新包内检查纳入同一入口。脚本成功只表示技术自动化；GUI独立记录，检查最终抽取EXE/包Hash，不能运行另一工作树编辑器后声称同包实测。

性能命令对M0和M6各自**已导入隔离工程**分别运行；`$measuredProject`明确从该次结果得到，不能指向Owner工程。参数/工作负载不变，原始samples和仪器Hash保存。

```powershell
# 先设置 $measuredProject 为本次已导入基线或候选的绝对路径。
foreach ($displayMode in @('headless','native')) {
  pwsh -NoProfile -File "$project/tools/test/measure-production.ps1" -GodotExe $godotExe `
    -ProjectPath $measuredProject -OpeningArtRoot $openingArt -DisplayMode $displayMode `
    -Runs 3 -EvidenceRoot (Join-Path $evidenceRoot "m6-metrics-$displayMode-01")
  if ($LASTEXITCODE -ne 0) { throw "Metrics failed: $displayMode" }
}
```

不要把既有soak覆盖误当新绑定覆盖：另运行M4登记的新组件安装/替换/退出20次检查；新媒体/组合负载另列测量。按Spec固定上界计算P95和内存，异常先成对复测/修复，不自行放宽。无新代码/输入/疑点时不重复已经充分的整套测量。

完整流水线和测量入口通过独立pwsh进程调用，再检查其整数退出码；不要对未显式exit的内层PowerShell脚本误读之前命令留下的LASTEXITCODE。Godot子进程仍由原进程捕获器逐一核验退出码、超时、marker和诊断。952测量曾在三轮均成功后被作者外层driver的旧LASTEXITCODE误判；保留headless-01，修正driver后headless-02与native-01作为最终成对证据，不修改测试阈值。m6-package-05同样因作者额外的exit LASTEXITCODE保留了外层1，其内部六阶段及所有实际子进程PASS/整数0仍须分别核查，不能把外层1伪写0；处置与Review见Documentation。

**Windows真实流程**：最终包正常入口→新游戏/既有候选入口→可见角色移动、脚点/遮挡、碰撞/门外E拒绝→合法门E→正常与Skip/暂停恢复→同世界输入归还→Save→实际退出进程→新进程Continue→地点/位置/目标/设置正确且能移动、无重播/重结算。home/town两来源与U1–U3均有受影响可见验证；静音/140%字幕/高对比/低动态使用既有设置，不冒充正式艺术验收。

捕获窗口/PID/exe/start time及退出码，只向本轮自有并核对的窗口发有界输入。可沿用户已授权的现有验证按键脚本，先核对当前脚本路径和参数；不用工具缺少接口为理由反复失败，也不碰原运行中进程。作者OS按键不是首次真人无攻略体验。坏档/未知版本在副本验收，正常Owner档不可用作夹具。

### C6 — 文档、职责、参考门与交付

```powershell
git diff --check
git diff --stat
git status --short
```

检查受影响Markdown的相对链接、存在路径、标题/显式HTML锚点；从AGENTS/文档/开发/程序生产/执行入口逐跳抵达规范与本包，再能返回；四文档互链。程序/内容变更核查工具帮助、两个消费者、旧默认和回退说明；不可只验证本四文档自身。

按Spec D01–D09逐项填入source/结果/证据，不留“未来优化”掩盖必需项。对照Godot原生职责、Wesnoth内容/机制边界、CDDA兼容、OpenRA字段/依赖：分类Matched/Intentional Deviation/Unexplained Deviation/Missing Fundamental。未解释偏差和缺基本职责先修；这一步是作者Reference Gate，不等于独立Review。

提交受控PR：目标、当前main/#167依赖、实际消费者/输入、C/L/K/成本、运行/包/GUI/Save、已知未知、回退与独立Review。独立Review基于精确HEAD/diff/raw evidence关闭阻断；本作者不自签。Owner授权前不合并/发布。#167仍未决时给出依赖顺序和可独立部分，不能把候选融合说成主干能力。

## 4. Repair / STOP / Resume

`失败→保存原始结果→定位字段/调用/版本→范围内修复→最小充分复验→更新证据→继续`。编译、预检、测试、链接与可逆重构失败通常不是请示点。必要Plan调整记原因、影响、被替代证据；不能改Spec阈值迎合实现。

只有Plan定义的真实边界才暂停受影响路径。缺输入记录具体根/文件/用途，不扫描私人目录找替代；缺Review/真人艺术不冒充通过，继续能独立完成的程序工作。恢复时读Documentation当前阶段和最新refs，不依赖聊天口头记忆。
