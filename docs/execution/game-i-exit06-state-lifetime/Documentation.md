# 验证与复现

本页按最终提交更新。完整原始日志、隔离 profile、输入 Hash、Gate 结果与包证据位于：

`D:/Dev/Repos/_verification/game-i-exit06-20261214`

## Home/Town 退出残留与复测

在对照副本中只恢复精确源 HEAD `0d33defa4c00ca31d19e0f60c38fe9539f9a5813` 的两个 runner 与音频 helper，再只修改 Home/Town 场景脚本的 `DEFAULT_MAP_SPACE` 声明。两个 `.tscn` 和 `SceneManager` 未改，测试仍调用真实场景异步加载。

- 冷路径对照：`final/opening-no-audio-stop-home-1/home.log` 与 `final/opening-no-audio-stop-town-1/town.log`。helper 只等待、不停止播放器或置空 stream，仍分别出现 1 个匿名 `RefCounted` 残留。
- 候选复测：`final/lazy-mapspace-home-1/home.log`、`final/lazy-mapspace-home-2/home.log`、`final/lazy-mapspace-town-1/town.log`、`final/lazy-mapspace-town-2/town.log`。Home 两次 76/76，首次输入可用分别 3170/3163 ms；Town 两次 59/59；均无 ObjectDB/Resource 退出残留。
- 完整 Program Ready 的最终结果及 Windows 包/Save 证据位于 D 盘本轮证据目录的 `program-ready-final` 子目录；精确 HEAD 与结果文件记录于该目录。

仓库没有测试或生产代码以 `DEFAULT_MAP_SPACE` 作为编译期常量消费；剩余引用仅在各自地图脚本字段和 fallback 路径中。

关键复现入口：

```powershell
pwsh -NoProfile -File apps/rpg-godot/tools/test/run-regressions.ps1 -Suite All -GodotExe <Godot-4.7.2> -ProjectPath apps/rpg-godot -EvidenceRoot <new-D-drive-evidence> -OpeningArtRoot <approved-runtime-inputs> -LegacyArtRoot <validation-only-inputs>
pwsh -NoProfile -File apps/rpg-godot/tools/test/run-program-ready.ps1 -GodotExe <Godot-4.7.2> -ProjectPath apps/rpg-godot -OutputRoot <new-D-drive-evidence> -ContentProfile technical-placeholder -OpeningArtRoot <approved-runtime-inputs> -LegacyArtRoot <validation-only-inputs> -ExportTemplatesRoot <Godot-4.7.2-templates>
pwsh -NoProfile -File scripts/Test-EngineeringPrGate.ps1 -Purpose Technical
```

测试只证明精确记录的 head 上的技术行为；不代表 GUI、Owner 接受、正式内容批准或发布授权。

## 普通存档进程退出诊断

精确提交 `5734c6965f1c1b8f90f15efd3ca1b2255af01751` 的首轮 Program Ready 已通过 All 和 writer，但 reader 19/19 后被严格门禁拦截 2 个 ObjectDB；`program-ready-final/normal-save-evidence/logs/reader.stderr.log` 与 `reader-verbose.stdout.log` 记录了 `AudioStreamWAV` / `AudioStreamPlaybackWAV` 残留。精确提交 `1430a670743dd2da3cbcf6ce1a5f1e733aa3c615` 的 reader-only 等待复跑在 writer 阶段再次发现同样的 2 ObjectDB，reader 因门禁被正确跳过。三轮 writer 无等待重测中第 1 轮 verbose 复现同一 WAV/Playback 对象，第 2、3 轮清洁，表明是间歇性的自然退出竞态；证据位于 `program-ready-final-1430a670-rerun/normal-save-evidence/diagnostic-writer-control/repeat-no-wait`。writer 加 250 ms 等待后 22/22 且无泄漏，reader 加同等待后 19/19 且无泄漏，分别见 `diagnostic-writer/writer-wait250.stdout.log` 和 `diagnostic/reader-wait250.stdout.log`。最终 runner 只在隔离 Save writer/reader 进程结束前等待 250 ms；生产音频、演出、玩法和退出门禁均不变。后续源代码提交 068749a0 完整验收通过；以上失败日志继续作为不可覆盖诊断证据。

## 历史完整技术验收（源代码提交 068749a0）

源代码提交 `068749a0f35fb90ee1b1616a632d6352cc8f6b37`，Git tree `40a3ad8f4b2d05b9bda1e82425adc2774c9e6bcc`，基于 main `d5efd3d21a5f823ce6a2eed8f3ebe3bf946e406d`。精确输入、逐阶段日志和结果文件位于 `D:/Dev/Repos/_verification/game-i-exit06-20261214/program-ready-final-068749`。

- Program Ready：`TECHNICAL_PIPELINE_PASS_GUI_NOT_VERIFIED`，六阶段全部 PASS；`All` 为 95/95，failed=0、missing exit codes=0。普通 Save writer 22/22、reader 19/19，两个子进程退出码 0，stderr 无退出残留。
- Windows Debug 包：66,224,019 bytes，SHA-256 `1473B68E4FAD791DD8B07D397D77FC811CD2A539D3A2A8929E0FDA47943664D6`；解包后 33 项回归 PASS，含 package Save writer/reader。
- 独立 D 盘 `Test-EngineeringPrGate.ps1 -Purpose Technical` PASS；结果和隔离临时目录在 `technical-gate-isolated/`。对本轮 147 个 stderr 日志的 ObjectDB、Resource、GDScript parse/error 退出诊断扫描命中 0 项。
- 原始 Home runner 首次输入可用 3170/3163 ms（小于 6000 ms），Home 76/76，Town 59/59；其余路线计数见逐项日志。Godot GUI、真实桌面验收和 Owner 内容接受仍未验证。
- 较早的 `37d853ca` 验证副本清单为 1144 项，比 clean clone 的 1037 个 tracked app paths 多 107 个未跟踪 UID sidecar（106 个 `.gd.uid`、1 个 `.gdshader.uid`）。此差异及来源现由下节的干净冷导入实测进一步核实。验证副本另有 `chara-hero.png`、`heart.png` 两个 LFS 水化文件；二者只属于 D 盘验证输入，未提交，Owner 工作树和素材未改动。

## 最终验证代码快照与退出诊断（Program Ready 输入提交 16d1d1b8）

Program Ready 使用的精确代码提交为 `16d1d1b80afa2099b4d3f80a036a471af3023b24`，tree `ffc22462846345958b6a0c2f360062c4abbfd0fe`，`apps/rpg-godot` 子树 `767334bf70ca105178e6ee3f4595e9d84b643e58`。最终 PR 交付树只在后续补充文档后变化，程序子树与该受测快照一致；最终 PR 的 base/head/tree 见同目录 `final-handoff.json`。完整 Program Ready 原始结果位于 `D:/Dev/Repos/_verification/game-i-exit06-20261214/program-ready-final-16d1d1b8-r2`。

- Program Ready 状态 `TECHNICAL_PIPELINE_PASS_GUI_NOT_VERIFIED`，六个阶段全部 PASS。All 回归 95/95，失败 0，95 个进程退出码均采集。普通 Save writer 22/22、reader 19/19，退出码分别为 0；解包包体 33/33 PASS，所有包体用例的运行诊断均通过。
- Windows Debug 候选包 66,224,106 bytes，SHA-256 `D365968E60F448C0EF86B588A5D0815496A8A77DC9B58001C0BE79988F5EC3CD`。Godot 为 4.7.2 stable，导出与包启动均通过。
- 汇总检查 260 个 stdout/stderr 进程日志中的 ObjectDB、Resource、GDScript parse/error 退出诊断，命中 0 项。扫描索引、逐日志 SHA-256 及复跑脚本位于 `program-ready-final-16d1d1b8-r2/exit-diagnostic-scan/` 和同目录 `exit-diagnostic-scan.ps1`。预期负例中的保存拒绝和未注册演出 warning 仍保留在原日志，并由对应测试验证；它们不是退出残留。
- 独立 `scripts/Test-EngineeringPrGate.ps1 -Purpose Technical` PASS，退出码 0，证据在 `D:/Dev/Repos/_verification/game-i-exit06-20261214/technical-gate-16d1d1b8`。
- 实际 20 轮 P2B Level 流程在旧版本的 10 轮重复中有 4 轮于正常退出时出现 `AudioStreamWAV` 与 `AudioStreamPlaybackWAV` 残留。verbose 原始日志表明它们来自演出音频 `original_motif.wav` 的异步混音释放。只在测试夹具 `p2b_level_flow.gd` 的 Level 释放及一帧等待后增加 250 ms 自然排空，20/20 重测退出清洁；没有停止/置空生产播放器，也没有改生产路径。证据在 `p2b-repeat-diagnostic-37d853` 与 `p2b-fixed-repeat-37d853`。
- `.uid` 勘误：前一验证副本的 107 个未跟踪副文件（106 `.gd.uid`、1 `.gdshader.uid`）与最终干净 Program Ready 冷导入新增的 108 个 sidecar 中 107 个逐路径完全匹配，证明这些文件由 Godot 工具冷导入自动生成。最终 run 冷导入前后 sidecar 数为 250 → 358；新增项为 107 `.gd.uid` 和 1 `.gdshader.uid`。额外一项是新增 State 测试的 `.uid`，已从最终提交移除；场景按脚本路径引用，仓库无 UID 引用。107 项逐项映射见 `uid-sidecar-audit/untracked-uid-sidecars.csv`，108 项冷导入前后差分及多出 sidecar 说明见 `uid-cold-import-proof/cold-import-generated-uid-delta.csv` 和 `.json`。最终 Program Ready 的干净源清单为 1036 项；生成 sidecar 只留在隔离验证副本，未提交。
- 同一 D 盘验证副本含两个已核对 LFS 水化文件：`chara-hero.png` SHA-256 `741110E0D6F8516DB51B0B55D666638D72829D784956E656E64B88A8CA7E3214`，`heart.png` SHA-256 `B372B2820F479B490BCC5296756A9ECB3F57F7D5A9482C95DCB0D5654E2CA68E`。它们是验证输入，不是本次仓库提交。
- Godot GUI 和真实桌面玩家验收未验证；技术占位素材不代表正式美术批准。最终 PR HEAD、tree、外部检查状态与交付哈希以同一证据根的 `final-handoff.json` 和 `Report.md` 为准。

最终 PR HEAD、精确树、D 盘最终复跑结果及远端检查状态以同证据根目录的 `final-handoff.json` 和 `Report.md` 为准。
