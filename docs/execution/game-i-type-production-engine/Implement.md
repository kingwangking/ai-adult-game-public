# RPG 类型级生产引擎完善 — Implement Runbook

- Status：`Complete`。Current Milestone：`M0–M7 complete / TYPE_PRODUCTION_READY`；Owner已授权持续实施。
- [Spec](Spec.md) · [Plan](Plan.md) · [Documentation](Documentation.md)。
- 本轮按Owner授权实施完整落地包；每阶段Verify/Repair后继续，不重复询问普通修复。

## 1. Start / Resume

1. 读项目AGENTS/当前角色路由、四文档；个人库只加载Spec §0的适用入口及必要环境绑定。
2. 先读Documentation最后状态，再看实际Git/PR；确认任务工作树，不在Owner main中执行修改。
3. 核对当前阶段源码、输入与工具版本；已有历史PASS不是本包PASS。发现基线变化更新Documentation，不静默改Spec。
4. 默认串行、GAME-I单写共享文件；独立Review另作上下文，未经当时授权不自动创建Agent或发消息。
5. 每次验证使用新证据子目录/独立用户数据，只有本任务创建并核对身份的进程可以关闭。

当前工作树 `D:/Dev/Repos/_campaign-worktrees/ai-game/gv001-program-ready`。已有未提交 `scripts/r2r/capture-game-window.ps1` 保持原样，不stage、不覆盖。旧实验进程10708/43392及其伴随进程不操作；PID会复用，不能拿旧编号当当前身份。

## 2. Execution Rule

执行当前里程碑→最小充分验证→失败查因/修复/重跑→重跑该里程碑门禁→记录真实证据→推进。不得为通过测试削弱Spec或扩大告警忽略。重大Plan变化先写Documentation，改变目标须显式修订Spec。常规错误不逐项询问Owner。

完成一个里程碑后更新Documentation活动状态和证据，不把计划表改成虚假PASS；也不自动merge/release。M0–M7详细退出条件以Plan为准。

## 3. 命令约定与预检 C0

以下PowerShell命令在实施阶段运行。所有原生脚本应独立子进程调用，避免其 `exit` 终止外层执行；多Case参数用PowerShell数组在脚本调用上下文传递。每次检查真实退出码、唯一预期标记和日志，不能只搜索PASS字符串。

```powershell
Set-Location 'D:/Dev/Repos/_campaign-worktrees/ai-game/gv001-program-ready'
$repoRoot = (Get-Location).Path
$projectRoot = Join-Path $repoRoot 'apps/rpg-godot'
git status --short
git log -1 --oneline
git branch --show-current
git remote -v
$sourceCommit = (git rev-parse HEAD).Trim()
$runRoot = Join-Path 'D:/Dev/Repos/_verification' ('type-production-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [guid]::NewGuid().ToString('N').Substring(0,8))
if (Test-Path -LiteralPath $runRoot) { throw 'Evidence root already exists' }
New-Item -ItemType Directory -Path $runRoot | Out-Null
$env:GODOT_EXE = 'D:/Dev/Repos/_verification/g07-w1-gui-20261019/StandardGodot/Godot_v4.7.2-stable_win64_console.exe'
$env:GV001_OPENING_ART_ROOT = 'D:/Dev/Repos/_verification/pr144-program-review-20261102/art-fixture'
$env:GV001_LEGACY_ART_ROOT = 'D:/Dev/Repos/_verification/b01-3b560620-windows-20261028/extracted/internal_art'
$env:GODOT_EXPORT_TEMPLATES_ROOT = 'D:/Dev/Repos/_verification/g07-w1-gui-20261019/StandardProfile/Roaming/Godot/export_templates'
foreach ($path in @($env:GODOT_EXE,$env:GV001_OPENING_ART_ROOT,$env:GV001_LEGACY_ART_ROOT,$env:GODOT_EXPORT_TEMPLATES_ROOT)) {
    if (!(Test-Path -LiteralPath $path)) { throw "Missing input: $path" }
}
Get-Command pwsh,ffmpeg,ffprobe -ErrorAction Stop | Select-Object Name,Source
& $env:GODOT_EXE --version
if ($LASTEXITCODE -ne 0) { throw 'Godot version check failed' }
```

这些是本机已存在路径，不是项目移植前提；异机通过同名环境变量/参数配置，先校验manifest成员Hash。不要复制整个私有素材目录。C0只检查路径存在/版本，素材完整性由C1/C2/C5工具预检决定。

通过GitHub连接或既有工具重新查#161状态/main修订；只读查询不等于同步。若需要同步main，先确认无冲突写区，在任务分支正常fetch/merge并记录，不切换/覆盖Owner main。旧捕图脚本可作为明确排除项；其他未知脏文件先查明来源。

## 4. 已有可用命令 C1–C2

### C1 — 工具自检

```powershell
pwsh -NoProfile -File "$projectRoot/tools/test/run-regressions.ps1" -SelfTest
if ($LASTEXITCODE -ne 0) { throw 'Regression harness self-test failed' }
pwsh -NoProfile -File "$projectRoot/tools/test/run-program-ready.ps1" -SelfTest
if ($LASTEXITCODE -ne 0) { throw 'Program harness self-test failed' }
```

### C2 — 基线、里程碑与原消费者回归

```powershell
pwsh -NoProfile -File "$projectRoot/tools/content/rehearse-content.ps1" -ProjectPath $projectRoot -GodotExe $env:GODOT_EXE -OpeningArtRoot $env:GV001_OPENING_ART_ROOT -EvidenceRoot "$runRoot/rehearsal"
if ($LASTEXITCODE -ne 0) { throw 'Content rehearsal failed' }
pwsh -NoProfile -File "$projectRoot/tools/test/run-regressions.ps1" -Suite Opening -ProjectPath $projectRoot -EvidenceRoot "$runRoot/opening"
if ($LASTEXITCODE -ne 0) { throw 'Opening suite failed' }
```

M0用现有演练/Opening获取原行为，并按Plan采样；M2–M4只在相关行为发生改变后重跑。原Host定向可用 `-Suite Retained -Case frm-story-host`；资源定向可用 `-Suite Opening -Case presentation-routes`、`content-map-identity`、`performance-score`。每次EvidenceRoot换成新的子目录。Opening中的跨进程组不拆散，`video-stage`等FULL_ONLY用例通过完整Opening运行，不假设支持任意-Case。

### C2b — 原版存档与三次采样

旧档首先复用C2演练的journey存档及Opening中恢复writer/reader留下的隔离profile；根据对应日志/metadata记录确切文件和检查点，不凭文件名猜状态。世界正常存档另用已有入口：

```powershell
pwsh -NoProfile -File "$projectRoot/tools/test/run-normal-save-process.ps1" -ProjectPath $projectRoot -GodotExe $env:GODOT_EXE -EvidenceRoot "$runRoot/baseline-normal-save"
if ($LASTEXITCODE -ne 0) { throw 'Baseline save failed' }
```

若当前验证组覆盖写掉某个中间检查点，在**隔离副本**的验证runner增加在该状态复制测试档的钩子；不得复制正常用户档。钩子和复制出的Hash作为M0证据，标明它不是运行机制变更。已完成/只读回放后、合法检查点和世界内样本全部准备完才结束M0。

对C2已导入且生成合成媒体的Opening快照运行原生soak，使用现有进程捕获工具，保留3次原始结果。以下执行块只放在独立PowerShell执行单元，变量沿C0记录填写；异常路径也恢复环境。

```powershell
. "$projectRoot/tools/r2r/process-capture.ps1"
$sampleProject = Join-Path $runRoot 'opening/first-import-project'
if (!(Test-Path -LiteralPath "$sampleProject/project.godot")) { throw 'Missing imported Opening snapshot' }
$beforeEnv = @{}
$names = @('APPDATA','LOCALAPPDATA','TEMP','TMP','GV001_OPENING_FLOW','GV001_CONTENT_PROFILE','OPENING_ART_TRIAL')
foreach ($name in $names) { $beforeEnv[$name] = [Environment]::GetEnvironmentVariable($name,'Process') }
try {
    foreach ($index in 1..3) {
        $sampleRoot = Join-Path $runRoot "baseline-soak-$index"
        if (Test-Path -LiteralPath $sampleRoot) { throw 'Refuse overwrite sampling evidence' }
        foreach ($name in @('APPDATA','LOCALAPPDATA','TEMP','TMP')) {
            $directory = Join-Path $sampleRoot $name
            New-Item -ItemType Directory -Path $directory -Force | Out-Null
            [Environment]::SetEnvironmentVariable($name,$directory,'Process')
        }
        $env:GV001_OPENING_FLOW='opening'
        $env:GV001_CONTENT_PROFILE='technical-placeholder'
        $env:OPENING_ART_TRIAL=''
        $result = Invoke-R2RLoggedProcess -FilePath $env:GODOT_EXE -Arguments @('--headless','--path',$sampleProject,'--scene','res://tests/nps/frm_w4_soak_runner.tscn','--','mode=bound','cycles=20') -StdoutPath "$sampleRoot/stdout.log" -StderrPath "$sampleRoot/stderr.log" -TimeoutSeconds 600
        $result | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath "$sampleRoot/process.json" -Encoding utf8
        if (!$result.Finished -or !$result.ExitCodeCaptured -or $result.ExitCode -ne 0 -or $result.TimedOut) { throw "Sampling process failed: $sampleRoot" }
        if ($result.Stdout -notmatch 'GV001_BOUND_SOAK_RESULT\s+cycles=20' -or ($result.Stdout + $result.Stderr) -match 'SCRIPT ERROR:|Parse Error:|Compile Error:') { throw "Sampling marker/parser failure: $sampleRoot" }
        # 仍需按既有精确诊断规则检查ERROR、failed=0及节点/音轨，不以本过程退出即判性能PASS。
    }
} finally {
    foreach ($name in $names) { [Environment]::SetEnvironmentVariable($name,$beforeEnv[$name],'Process') }
}
```

原runner若只有min/max而无P95原始样本，M0在隔离验证脚本补观测输出，原源码/变更/计算方法一起冻结，随后基线与候选采用同一观测器。headless数据只比较引擎过程与资源，不能作为真实渲染帧率；另在相同原生窗口/输入路径采集3次帧耗时，保留原始样本并按Plan计算同机上界。原生渲染结果没有测得则相关门禁保持NOT_VERIFIED。

## 5. 实施中新增命令合同 C3–C4

下列验收接口现已实现并登记到现有回归器；可用Case定向运行。最终cdf22425流水线覆盖它们，详见Documentation；历史首次交付阶段保留以便追踪。

| 新增Case | 首次交付阶段 | 预期唯一标记（后跟passed/failed计数） |
|---|---|---|
| type-content-preflight | M1 | TYPE_CONTENT_PREFLIGHT_RESULT |
| type-map-composition | M2 | TYPE_MAP_COMPOSITION_RESULT |
| type-gameplay-composition | M3 | TYPE_GAMEPLAY_COMPOSITION_RESULT |
| type-stage-composition | M4 | TYPE_STAGE_COMPOSITION_RESULT |
| type-text-bindings | M4 | TYPE_TEXT_BINDINGS_RESULT |
| type-content-upgrade | M5 | TYPE_CONTENT_UPGRADE_RESULT |

C3调用形式（先完成对应登记）：

```powershell
pwsh -NoProfile -File "$projectRoot/tools/test/run-regressions.ps1" -Suite Opening -Case type-content-preflight -ProjectPath $projectRoot -EvidenceRoot "$runRoot/type-content-preflight"
if ($LASTEXITCODE -ne 0) { throw 'New capability regression failed' }
```

每个runner必须exit 0、标记failed=0、无脚本/解析/意外错误；负例由runner确认明确拒绝，不能把任意非零退出当负例通过。upgrade runner在隔离profile中负责有序旧写/新读子进程并汇总，各子进程退出码都必须有记录；不引入只看总marker的漏检。

C4批次工具合同：沿用 `Invoke-ContentAuthor.ps1` 和 `author-content.tscn`，M1新增 `action=validate-batch`、`source=res://...批次Resource`，M5补 `action=compare-batch`、`source=旧批次`、`target=新批次`。参数白名单、来源路径和输出回执在对应实现时同步README；不扩大旧action参数含义。

```powershell
# M1实现并登记后使用。以下块放在独立PowerShell执行单元中，路径取当前C0/C2记录。
# wrapper可能exit；外层执行器须捕获本执行单元退出码，不把后续任务串在它后面。
$projectRoot = 'D:/Dev/Repos/_campaign-worktrees/ai-game/gv001-program-ready/apps/rpg-godot'
# 从本轮Documentation读取实际runRoot，不从目录中猜测“最新”证据。
if ([string]::IsNullOrWhiteSpace($runRoot)) { throw 'Set runRoot to the current recorded evidence root' }
$sandboxProject = Join-Path $runRoot 'rehearsal/baseline/first-import-project'
& "$projectRoot/tools/content/Invoke-ContentAuthor.ps1" -GodotExe $env:GODOT_EXE -ProjectPath $sandboxProject -EvidenceRoot "$runRoot/batch-check" -Arguments @('action=validate-batch','source=res://content/production/type-engine/b1.tres')
```

上述 `b1.tres` 是M2交付的批次入口；B2/B3同目录命名b2/b3。C4只读取本次已导入快照；若批次在该快照创建后才写入源码，重新用现有回归器创建新快照再验证，不能对旧快照误报新内容结果。不改用Godot `--script`；底层必须 `--scene res://tools/content/author-content.tscn`，避免autoload编译顺序造成exit0假成功。

编辑入口验收：在隔离项目打开Godot编辑器→选择B1批次→校验→点击一个预置缺失arrival错误→修复资源→重验→启动预览；记录屏幕操作和相同CLI诊断code。关闭编辑插件后再运行游戏，确认运行时无该依赖。不要在Owner工作项目导入/改写文件。

## 6. 最终冻结与交付 C5

M6之前提交本包实现并冻结输入，Documentation记录精确源码树/依赖Hash；未知脏文件不进入最终验收包。排除原捕图脚本的既有修改并留下明确记录，不声称工作树全干净。

```powershell
pwsh -NoProfile -File "$projectRoot/tools/test/run-program-ready.ps1" -ProjectPath $projectRoot -OutputRoot "$runRoot/final-program" -ContentProfile technical-placeholder
if ($LASTEXITCODE -ne 0) { throw 'Final frozen program pipeline failed' }
```

M5应把新增批次检查、完整新增runner和upgrade验证接入上述冻结入口。它已有All、正常跨进程Save、导出与包内验证；不要对相同冻结源无理由重复另跑全部。若修改后新增检查尚未接线，M5未完成，不能以手动只跑旧套件替代C5。

同源Windows包手验B1–B3：合法入口/移动/碰撞→触发/前置失败与成功→演出暂停/恢复→返回/Transfer→日记只读回放→Save→真实进程退出→新进程Continue；覆盖文字/配音缺失回退、低动态/字幕、一个失败恢复路径。采用技术profile，不触及正常存档；图像和声音结果分开记录，截图不能证明音轨正确。至少一条自然连续流程而非全靠内部函数跳过输入。

只向本任务新窗口发送有界输入，沿用现有 `scripts/r2r/send-game-key.ps1` / `capture-game-window.ps1`（已获准验证用途；脏脚本本轮不提交）。启动与关闭记录PID、可执行路径、启动时间、窗口句柄；不结束旧进程。

## 7. 文档/差异检查 C6

```powershell
git diff --check
git diff --stat
git status --short
$packetRoot = Join-Path $repoRoot 'docs/execution/game-i-type-production-engine'
$missing = @()
foreach ($name in @('Spec.md','Plan.md','Implement.md','Documentation.md')) {
    $file = Join-Path $packetRoot $name
    if (!(Test-Path -LiteralPath $file)) { throw "Missing packet file: $name" }
    foreach ($match in [regex]::Matches([IO.File]::ReadAllText($file),'\]\(([^)]+)\)')) {
        $target = $match.Groups[1].Value.Split('#')[0]
        if (!$target -or $target -match '^[a-z]+:') { continue }
        if (!(Test-Path -LiteralPath (Join-Path (Split-Path $file) $target))) { $missing += "$name -> $target" }
    }
}
if ($missing.Count) { throw ($missing -join "`n") }
```

另对照R01–R12、V01–V11、B1–B3、D01–D06逐项确认责任/证据。校验文件存在不等于需求已实现；文档中的未运行命令保留NOT_RUN。

## 8. Current / Remaining Milestones

**M0–M7已完成，D01–D06闭环。** cdf最终All 88项、包内27项及原生B1/B2闭环通过，成对性能18轮完成：时间指标通过，原内存上界超标后按Owner批准的Spec0.3容量例外核验通过。独立交接、工具Review与最终文档收敛通过。恢复时先查看Documentation中的未决项，避免无理由重跑完整流水线。

M1：先做负例fixture→实现图校验→合法批次→登记C3→回归旧工具。M2：先接A表现Scene、再B→真实输入与Save→B1初验。M3：原练习等价迁移→隔离第二消费者→Host负例。M4：两事件逐个切换→文本/媒体→暂停/恢复/失败与B3。M5：旧档差异矩阵→dock/CLI一致→C5接线。M6：冻结工具后重新制作三批次，记录人工成本和核心差异，独立操作及C5/GUI。M7：C6→五方收敛→独立Review→修复→再收敛。

恢复时以Documentation的最新证据决定活动阶段，不能按本段文字推断工作已经完成。最终没有完成的需求列为Pending，不改称“后续优化”。

## 9. STOP / Handoff

按Plan §8处理真正超界决策；普通错误执行修复循环。无法可信验证时说明缺失环境事实及已尝试路径，不杜撰成功。交接必须包括四文档、Git/PR状态、最后完成阶段、实际命令/错误、下一步、保护文件/进程，以及新工具哪些已实现/哪些仍计划。
