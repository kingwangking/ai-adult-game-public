# GV-001 程序准备工程 — Implement Runbook

- 状态：`PROGRAM_READY`。
- 当前里程碑：`main同步至5171ac4b；N1/N2/N3已完成；9cba6915同源流水线、独立Review与有界实机证据见Documentation`。编排试验为可选事项，不属于本包当前执行与完成前置；旧 M6 全路线桌面验证不作为默认下一任务。
- [Spec](Spec.md) · [Plan](Plan.md) · [Evidence](Documentation.md)。

## Start / Resume

**当前入口优先按 [Plan](Plan.md) 的程序主线执行。** 根据已定设计的源码/消费者映射修复共性缺口，以资源替换/暂停/恢复/物理交互的真实消费者验证。下方 M0–M7 是现有实现/验证的可复用配方，不再自行决定下一任务。

当前已进入代码阶段：复用已有分工完成局部修复和独立审查，所有回归在外部隔离副本运行。原捕获脚本未提交修改单独保留，两个旧实验进程不动；没有执行编排试验或发送上游消息。

1. 读根AGENTS、GAME-I/COMMON、当前Owner任务及本包四文档，明确本次处于规划、实现、Review还是上游替换阶段。
2. 重新核对main/#144的SHA、当前Claim、分支和所有未提交内容；本包基线是`8bd8d6c2`，不是声称未来HEAD不再变化。Owner已授权按本规划实施，普通实现不逐步重复问确认。
3. 只读本阶段所需SRS/演出合同及源码，正式编排/资产未到时选`technical-placeholder`，保留现有事件/角色时点和Host政策。
4. 共享核心仅I写；参与者交精确commit及测试，不互拷脏工作树。实际并行必须确认人/Agent、路径和ACK，本规划不自动启动子Agent、定时任务或Slack派单。
5. 用现有Godot/FFmpeg等工具；不调用Claude-DeepSeek、付费/实时模型或安装新依赖。原main与两个运行实验不操作。

## Execution Rule

```text
固定本阶段输入/写区 → 实现 → 最小相关验证
FAIL → 定位 → 修复 → 重验受影响路径 → 保留真实失败证据
PASS → Documentation记source/资源/退出码/范围 → 下一阶段
全部完成 → Spec/Plan/diff/证据收敛 → 独立Review → 修复/复核 → 交接
```

不要用重复跑未变代码、增加测试数或改Spec降低Done代替修复。上游待交付仅影响对应正式内容验收；继续不依赖它的程序工作。

## M0 — 安全冻结、工具与基线

- 保留原project.godot、39个UID、私有内容的状态/Hash快照；先验证写区，再改代码。需改已有WIP同文件时先比对来源并保留完整可恢复字节，不覆盖他人修改。
- 编码在受控工作区进行，运行/导入/验证用仓库外的冻结源。可用独立detached worktree保留Git元数据，便于现有脚本记录SHA；不切换Owner main，不删除既有工作树。
- 记录引擎可执行与完整版本、Windows导出模板位置、PowerShell/FFmpeg/FFprobe版本及所需编码器；执行时缺模板/编码器先查已有安装和成功配方，不默认联网安装或付费。
- 现有305/0是先前审查基线；启动实现时按实际HEAD选择相关用例，既有退出资源诊断单独追踪。正式全套首次执行有失败时先归因，不把基线历史问题藏掉或机械宣称新增缺陷。

以下是M0可复用命令；实际已执行的隔离导入、游戏测试及退出码见Documentation。路径须执行时核实，`$frozenRoot`只能指向本次创建的隔离源：

```powershell
$repoRoot = 'D:/Dev/Repos/_campaign-worktrees/ai-game/local-valley-integration'
$godotExe = 'D:/Dev/Repos/_verification/g03-w1-godot/toolchain/godot/Godot_v4.7.2-stable_mono_win64/Godot_v4.7.2-stable_mono_win64_console.exe'
$sourceSha = (git -C $repoRoot rev-parse HEAD).Trim()
$runRoot = Join-Path 'D:/Dev/Repos/_verification/gv001-program-ready' ([guid]::NewGuid().ToString('N'))
$frozenRoot = Join-Path $runRoot 'source'
git -C $repoRoot worktree add --detach $frozenRoot $sourceSha
$projectPath = Join-Path $frozenRoot 'apps/rpg-godot'
& $godotExe --version
ffmpeg -version
ffprobe -version
ffmpeg -encoders
```

退出码必须逐条检查；命令示例不是可以忽略失败继续的脚本。实际驱动复用`Invoke-R2RLoggedProcess`，将APPDATA/LOCALAPPDATA/TEMP/TMP设在本次runRoot并在finally恢复。导入后的配置/翻译重序列化只在隔离源内比对/恢复，记录生成文件与真实构建输入，不把脏原工作区配置混成提交候选。出口：M0证据完整且安全，可开始M1。

## M1 — 接入合同与消费者

- 对照Plan最小字段，在现有Resource/Scene中落实最少必要数据；保持旧Stage调用可用，禁止表现资源注入自由Host计划。
- 固定O02离乡与O06检查的现有event_id及两种技术edition/旧资源输入，明确cue、等待/互动、fallback、返回marker和恢复ID；未审定镜头/台词标技术预览。
- 用现有小型消费者验字段、坏引用、版本、角色时点和Host合同；第二消费者无实际需求的字段先不抽象。
- 出口：V01基础通过，B/C/D/E可以基于同一版本并行。变动字段由I先落最小兼容修订，不让每条线维护一套schema。

## M2 — 可玩程序闭环

- 实现路线选择与临时美术开关解耦，保留旧档/旧路由兼容；不得因为程序预览而把占位资源设为正式批准profile。
- 按已批准O01–O09的玩法语义连接家外/城镇/攀行/练习/检查/恢复/出行/拾瓶/回房；上游新编排未到时使用技术edition，不自行决定新剧情。
- O08必要拾取由玩家完成；查看/摇晃/尝试旋盖有反馈，未知且未打开，无液体声/绿液或未来能力；O09提供真实存档与返回标题/收束。
- 验正常/取消/失误/重复触发、无档与旧档、未完成拾取时Skip/退出。出口：V03通过并给出一条可操作占位路线，未完成项不能转写成ART_GAP。

## M3 — 多媒体、生命周期与无障碍

- 复用NPSStage，新增薄视频Scene；合成短片和可识别音轨仅为测试fixture，禁止调用艺术生成或拿未批准片段凑测试。
- M0确认FFmpeg编码能力后，以明确recipe生成短Ogg Theora合成片；记录命令、工具版本、输入定义、输出Hash和时长。坏文件/缺文件也作为确定负例。具体参数只属fixture，不约束上游母片格式。
- 本机验证原生视频的prepare/paused/finished/stop/bus和暂停后继续，寻址能力以实际测试为准；检查点恢复不依赖任意帧定位，必要时从稳定拍重播。
- I统一准备超时、取消、失败reason、epoch失效及相机/输入/声音/焦点恢复。Stage自己的Tween、动画、音频、字幕时钟都须参与暂停与幂等清理；不以只修改state字符串视作完成。
- 加入低动态、静音可理解、100/140%与高对比、键鼠焦点和触发键释放处理；至少两个现有舞台消费同一设置入口。
- 出口：V02/V05技术检查通过；真正视频播放和音轨行为可观测，不只assert“存在一个节点”。源内和导出包均须验证，后者由M6最终闭合。

## M4 — 预检、回归与出包串联

- 扩展现有资源加载/校验及脚本：给type/version/hash/依赖和fixture可用性明确结果；FFprobe只对实际媒体做格式/时长/声道等可判定检查，Godot播放仍单独验证。
- 复用`run-regressions.ps1`，登记当前home/town/climb/training/CH6–9/outcomes及新接入、恢复、视频用例。保持writer/reader、崩溃恢复等顺序组；增加suite/profile选择，不让缺fixture后继续调用错误场景。
- 薄组合入口的**现有名称**为`tools/test/run-program-ready.ps1`；支持`-GodotExe -OutputRoot -ContentProfile technical-placeholder`。精确参数以脚本Get-Help为准；实际运行及退出码见Documentation。禁止在日志中假装已经执行。
- 入口固定一个源码快照/资源profile，依次预检、冷导入、必检套件、正常Save跨进程组、既有builder、解压/启动/包内验证；一处必检失败即非零退出，不标交付成功，不混用新旧包。
- 已有builder继续负责源码/ZIP摘要、许可证和profile隔离；显式传本次基线，清除旧RuntimeBaselineCommit默认值造成的误导；只有通过全部程序门禁后才给程序候选成功结果。
- 出口：V06正向及失败注入通过；可审机器回执区分工程/GUI/内容验收，不强制新云服务。

## M5 — 统一集成、恢复及两处替换

- I按精确commit接入各线，在一个累计候选验证；冲突按已定接口修复，保留未提交WIP。
- 将稳定表现ID/edition版本和必要局部快照接到现有Save所有者；读旧缺字段有默认值；未知版型/已删除拍回合法稳定点并保留原档。
- 在相同event/Host合同下，O02与O06各进行一次可见资源和技术编排替换；运行和再次Continue，确认常规替换无需修改共享核心。
- 完成必要动作、Skip、只读回放、写盘失败及演出中断后**真实新进程**恢复检查；回放前后存档事实/必要时字节比较，不只检查UI文字。
- 出口：V01–V04与相关保留回归通过；若发现依赖正式内容的艺术缺口只记上游项，程序漏接仍需修。

## M6 — Windows程序验收与稳定性

- 从同一个冻结输入构建占位profile Windows Debug包，核对exe/ZIP/资源版本；实际启动新进程，按正常入口驱动完整占位流程和两个替换事件，实际退出再Continue。
- 实际窗口中操作移动、E/Q/鼠标、暂停/继续/Skip、静音/低动态/字号/高对比、焦点丢失/恢复及有效范围内的窗口变化；明确实际输入工具和测试人员，不拿Input注入当OS键盘证据。
- 验证视频帧确实播放、暂停冻结、恢复与结束；音频的实际路由/暂停/静音及可读替代要有技术证据，主观配乐/配音品质保持待新内容验收。
- 连续20次有界进出/取消/Skip/回放，记录基线/结束时节点、活动音轨、内存、帧时条件及失败；初始ObjectDB/resource诊断须定位或有可审范围说明，新增泄漏/残留不能以“历史警告”掩盖。
- 出口：D01–D05逐项有同源证据。无GUI/实际声音技术验证不能标M6完成；正式艺术/节奏未到不影响其程序技术出口。

## M7 — 收敛、Review与交接

- 用Spec D01–D06和Plan V01–V08核对diff/命令/结果/所有未决项，修复、针对性复验，再收敛；重复测试只针对新变化、失败和真实风险。
- 按实际实现更新开发入口、Stage/恢复契约、接入例子和工具帮助，避免文档仍宣称已替换能力NOT IMPLEMENTED或夸大支持范围。
- 提交独立Review所需四文档、精确source/包/输入、正负/兼容/GUI证据。独立审查未发生标`NOT_RUN`，作者复核只称自查；内部修复不需每步Owner确认。
- Review阻断项关闭且D01–D06满足才交`PROGRAM_READY`；正式素材与编排按Plan到货表继续替换/回归；合并和发布按既有Owner权限。

## Verification Commands — 现有入口与拟新增入口分开

以下命令只在隔离源和独立profile中执行；实际每条必须捕获退出码/解析错误及对应标记。完整suite可能较长，通过进程工具分段收输出，不长时间阻塞用户更新。

```powershell
# 已有：从隔离源运行现有回归和跨进程正常存档组。
& "$projectPath/tools/test/run-regressions.ps1" -GodotExe $godotExe
& "$projectPath/tools/test/run-normal-save-process.ps1" -GodotExe $godotExe

# 已有：定向场景；它们不替代完整suite或Windows GUI。
& $godotExe --headless --path $projectPath res://tests/nps/smoke_runner.tscn
& $godotExe --headless --path $projectPath res://tests/nps/frm_opening_ch6_9_stage_runner.tscn
& $godotExe --headless --path $projectPath res://tests/frm/world/frm_opening_training_level_runner.tscn
& $godotExe --headless --path $projectPath res://tests/frm/world/frm_qixuan_climb_trial_runner.tscn

# 已有：builder本身目前只做有限检查，须由M4入口在完整必检后调用。
& "$projectPath/tools/package/build-windows-debug-candidate.ps1" `
    -GodotExe $godotExe -ProjectPath $projectPath `
    -OutputRoot (Join-Path $runRoot 'candidate') `
    -CandidateName 'GV001-Program-Ready' -RuntimeBaselineCommit $sourceSha

# 已实现：程序候选统一入口；必检失败非零退出。
& "$projectPath/tools/test/run-program-ready.ps1" -GodotExe $godotExe `
    -OutputRoot (Join-Path $runRoot 'program-verification') -ContentProfile technical-placeholder
```

home/town需要明确试装路由和旧fixture时由suite配置，只在对应子进程设置环境并恢复；M2解耦后runner随同更新。旧开关缺失负例应汇总失败退出；不以全局环境污染来“修好”测试。新增runner名称及真实标记登记在现有套件和Documentation；以实际退出码和结果为准。

## STOP / Resume

遵循Plan的限定升级条件。普通失败自行修复，缺正式图/编排继续技术工作。若某条上游内容有缺口，仅冻结其正式profile；若实际工具/硬件条件限制验证，写明缺失、已尝试和可继续部分，不将没有证据的完成项标PASS。恢复时从Documentation最后有证据的阶段继续，不重启历史Campaign。
