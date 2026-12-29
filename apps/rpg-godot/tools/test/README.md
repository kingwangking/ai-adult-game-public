# Godot 回归与程序准备工具

本目录维护现有程序回归和内部技术候选入口。先运行 `-SelfTest` 检查脚本合同，再按需要运行定向回归或完整程序准备流水线。证据应写到项目外的新目录，避免生成物混入源码。

## 快速检查

在仓库根目录执行。两条命令都不启动 Godot 场景或导出游戏：

```powershell
pwsh -NoProfile -File .\apps\rpg-godot\tools\test\run-program-ready.ps1 -SelfTest
pwsh -NoProfile -File .\apps\rpg-godot\tools\test\run-regressions.ps1 -SelfTest
```

成功时分别输出 `PROGRAM_READY_HARNESS_SELFTEST_RESULT status=PASS` 和 `REGRESSION_OPENING_MEDIA_SELFTEST_RESULT status=PASS`。它们检查退出码/结果标记、前置条件、输入 Hash 与失败门禁；不代表 Godot 场景、Windows 包、GUI 或产品体验通过。

## 环境与素材输入

当前已验证的 Windows 路径使用 Godot 4.7.2 Standard console build、对应的 `4.7.2.stable` Windows Debug export templates、PowerShell 7 (`pwsh`)、`ffmpeg` 和 `ffprobe`。Godot 与素材目录可以通过脚本参数或下表环境变量配置；显式命令行参数优先。未设置时，脚本保留当前工作站的历史默认路径，便于原使用者继续运行。

| 输入 | 环境变量 | 用途 |
| --- | --- | --- |
| Godot console executable | `GODOT_EXE` | 两个入口使用；建议传 Godot 4.7.2 Standard 路径。 |
| Windows Debug templates root | `GODOT_EXPORT_TEMPLATES_ROOT` | 完整程序流水线使用；根目录下须有 `4.7.2.stable/version.txt` 与 Windows Debug templates。 |
| 三张 opening trial PNG 目录 | `GV001_OPENING_ART_ROOT` | Opening 技术试用素材；文件名、大小和 Hash 由 [opening runtime profile](../package/opening-art-runtime-profile.json) 校验。素材不是公开产品资源。 |
| 八张旧 Stage 验证 PNG 的 `internal_art` 根目录 | `GV001_LEGACY_ART_ROOT` | Retained/All 回归需要；只从 [validation manifest](legacy-art-validation-profile.json) 白名单装配，属于 `validation-only`，不作为运行时包内容。 |
| legacy validation manifest | `GV001_LEGACY_ART_MANIFEST` | 默认使用本目录版本化 manifest；覆盖时必须提供来源明确、Hash 可核验的等价 manifest。 |

FFmpeg 工具从 `PATH` 查找。Opening/All 回归会在隔离的 first-import 副本中生成合成媒体 fixture 并校验来源；旧 Stage 测试只装配 manifest 列出的八个文件。缺少素材或工具时应按具体路径/名称失败，不能跳过断言或复制整个私有目录。

其他程序员可以用参数或环境变量提供自己的有效路径，无需改脚本源码。`OutputRoot`/`EvidenceRoot` 必须是此前不存在的新目录；脚本拒绝覆盖已有证据。

## 定向回归

例：在隔离项目副本上只运行独立的 `performance-binding` case。Opening suite 会准备 first-import 副本并生成其媒体 fixture；需提供 Opening 试用素材目录：

```powershell
$env:GODOT_EXE = 'D:\tools\Godot_v4.7.2-stable_win64_console.exe'
$env:GV001_OPENING_ART_ROOT = 'D:\inputs\opening-art'
$project = (Resolve-Path '.\apps\rpg-godot').Path
$evidence = 'D:\verification\gv001-binding-20261104-001'
pwsh -NoProfile -File "$project\tools\test\run-regressions.ps1" `
  -Suite Opening -Case performance-binding -ProjectPath $project -EvidenceRoot $evidence
```

也可传入 `-GodotExe` 和 `-OpeningArtRoot`；命令行参数优先于相应环境变量。`-ListCases -Suite Opening` 会解析 Godot 路径、检查 opening 素材目录、创建隔离源码副本，并显示当前 case 名与 `FOCUSED`/`FULL_ONLY` 分类；它不会启动 Godot 场景。跨进程 Save/恢复组必须按 suite 的登记顺序运行，不可拆分。

缺少 Godot 的负例应非零退出，并在启动场景前停止：

```powershell
$env:GODOT_EXE = 'D:\missing\Godot_v4.7.2-stable_win64_console.exe'
pwsh -NoProfile -File .\apps\rpg-godot\tools\test\run-regressions.ps1 `
  -Suite Opening -ProjectPath .\apps\rpg-godot `
  -EvidenceRoot 'D:\verification\gv001-missing-godot-negative'
```

## 完整技术候选

素材/地图装配的新增定向case为type-art-bindings和type-world-assembly，已进入Opening/All及包内复验。前者实际替换home/town并验证20次装卸、原生Scene槽、来源失败和预检/快照字节门禁；批次预检使用与运行时相同的受控根，缺图不能只凭声明通过。完整流水线冻结原有三张外部opening输入，并保留版本化local/art_trials七文件白名单与逐成员Hash，不复制整个私人素材目录。

历史存档兼容可沿verify-baseline-saves.ps1显式提供至少四个唯一的.tres样本，参数为GodotExe、ProjectPath（已导入隔离项目）、FixtureRoot、SampleNames、EvidenceRoot及完整SourceCommit。只复制具名夹具到专用用户根，验证SaveFileManager读/写新副本、实际退出码和原档Hash不变。空world的纯Host快照与含player_data的完整world分别检查；缺player_data的NPS探针不作为完整world接受。有序NPS检查点恢复仍使用原suite，不将任意个人存档目录当夹具扫描。

类型级候选增加批次关联预检、独立地图、两处练习、局部Stage、文本/声音绑定、旧档迁移，以及material/cue/stage/edition/unknown/missing六种新进程升级用例。`type-practice-host`从正常标题进入声明式practice-world Scene，验证有限练习经真实Bridge/Conductor/Host仅结算一次。`type-production-writer/reader`使用物理移动、E交互、Transfer及跨进程Save；该有序对仍只在完整suite运行。

导出排除另用 `tools/package/test-production-profile.ps1 -GodotExe ... -ProjectPath <已导入隔离工程> -EvidenceRoot <新目录>` 检查Windows Production Review预设。它校验导出ZIP成员没有tests、tools、content_production编辑插件和type-engine技术样本，并以该pack启动正常主场景。Debug验收包保留这些测试入口；生产预设不等于发布授权。不要排除整个addons，Dialogue Manager仍是运行时依赖。

完整命令运行 Retained + Opening 回归、正常 Save→退出进程→新进程 Continue、Windows Debug 导出，以及解压后的 package regressions。它消耗较多时间和磁盘，只在需要完整技术候选证据时运行。下例使用环境配置，输出目录须唯一：

```powershell
$env:GODOT_EXE = 'D:\tools\Godot_v4.7.2-stable_win64_console.exe'
$env:GODOT_EXPORT_TEMPLATES_ROOT = 'D:\tools\Godot\export_templates'
$env:GV001_OPENING_ART_ROOT = 'D:\inputs\opening-art'
$env:GV001_LEGACY_ART_ROOT = 'D:\inputs\legacy\internal_art'
$output = 'D:\verification\gv001-program-ready-20261104-001'
pwsh -NoProfile -File .\apps\rpg-godot\tools\test\run-program-ready.ps1 `
  -OutputRoot $output -ContentProfile technical-placeholder
```

最终状态只表示技术自动化证据。脚本将 GUI 记录为 `NOT VERIFIED`，不决定视听品质、素材权利、Owner 验收或最终 `PROGRAM_READY`。更多参数见 `Get-Help .\apps\rpg-godot\tools\test\run-program-ready.ps1 -Full` 与 `Get-Help .\apps\rpg-godot\tools\test\run-regressions.ps1 -Full`。

类型级 `type-*` 用例及共享内容/性能入口会在退出码为0、有成功标记时仍拒绝脚本错误、资源错误和任意 ObjectDB 泄漏警告，包括过去记录的 `2 ObjectDB / 1 Resource` 组合及单独 warning。Windows 导出日志门禁使用相同严格标准；SelfTest 覆盖 warning-only、旧组合、增长计数与成功标记伴随错误。旧 Retained 故障注入的 case 政策保持独立，不把其预期错误用作全局白名单。性能采样的 soak 在输出全部测量之后才等待 0.2s 完成退出清理；固定采样方法保持不变。
