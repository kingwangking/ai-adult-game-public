# PLAY-01 — Implement

Status: DELIVERED_FOR_REVIEW。工作树 D:/Dev/Repos/_campaign-worktrees/ai-game/play01-configurable-production；分支 codex/play01-configurable-production-20261104。恢复先读Documentation，核对HEAD/原脏文件保护。

2026-11-05出口：冻结程序b45160d84928b58092436e00982782bce4232423，package-04源码92/0、包内31/0及同包GUI/正常Save→进程退出→新进程Continue通过；本轮GUI已正常关闭，旧进程未参与。资源替换与组合配置演练、首次K/L补齐及仍需L的旧地图美术来源边界见Documentation。后续为文档变化，不能将文档HEAD冒称重新出包；独立Review/Owner/正式艺术验收待办，不重新从M0启动。

流程：映射→最小接线→定向冷导入/真实消费者→修复→配置替换演练→冻结回归/包/GUI/读档→文档收敛/PR。复用 tools/test/run-regressions.ps1（-Case定向）、run-program-ready.ps1及现有capture/有界key脚本；Godot/素材路径从前包证据核验，不抄入产品运行逻辑。

所有运行用独立EvidenceRoot/user目录；错误/超时/非零退出不得由成功marker覆盖。GUI进程必须核对本轮PID/路径/开始时间，只关闭本轮对象。旧保护进程和gv001-program-ready中的脏捕图脚本不动。

重大产品/年龄/权限/新依赖或正式艺术决定才升级；Owner已授权本轮旧资产程序消费，普通代码修复继续执行。禁止自行合并或发布。

## 操作入口

恢复时先git status与git log核对本分支和Documentation记录；未提交内容不覆盖。内容编辑对象和媒体字段见[内容工作台](../../../apps/rpg-godot/tools/content/README.md#play-01-首次序列与家庭戏消费)。先以现有Invoke-ContentAuthor的validate-batch检查res://resources/performances/play01/batch.tres；使用说明和必需参数沿同一README，不另建工具。

项目根PowerShell定向验证（EvidenceRoot须新建唯一目录；Godot及素材环境按[验证工具说明](../../../apps/rpg-godot/tools/test/README.md)配置）：

```powershell
$env:GODOT_EXE = 'D:/tools/Godot_v4.7.2-stable_win64_console.exe'
$env:GV001_OPENING_ART_ROOT = 'D:/inputs/opening-art'
$env:GV001_LEGACY_ART_ROOT = 'D:/inputs/legacy/internal_art'
$evidence = 'D:/verification/play01-focused-001'
& ./apps/rpg-godot/tools/test/run-regressions.ps1 -Suite All -Case type-play01-video,type-play01-normal,type-play01-skip,type-play01-reader,frm-story-conductor,performance-binding -EvidenceRoot $evidence -TimeoutSeconds 45
```

只在程序行为变化或首个最终候选需要完整证据时，以现有run-program-ready.ps1 -OutputRoot <唯一目录> -ContentProfile technical-placeholder冻结当前clean commit，再运行全回归/跨进程Save/生产排除/Windows导出/包内复验。ExportTemplatesRoot、OpeningArtRoot、LegacyArtRoot均可显式传入；不要将本机素材目录写入产品运行代码。完整候选使用已冻结目录，不在冻结后修改内容覆盖它。

GUI只用同一解压包的正常入口、独立APPDATA；依次New Game→N0→实际移动/门E→六功能拍→R0移动→正常Save→关闭本轮进程→新进程Continue。每步留截图/实际输入/观察和包Hash。只有核对PID/路径/开始时间的本轮窗口可发送有界按键或关闭；遇到失焦立即停输入并重新核对，不能绕过脚本保护。不得把脚本操作者当成首次真人玩家或独立Reviewer。

结果回填Documentation的D1–D5和PLAY01-AT映射。失败保留原目录及准确源码；修复后用新目录运行受影响验证。正式资产未到、独立Review未做或真人品质未验，均列为待办，不用历史#161或自动化PASS覆盖。
