# G06-P1 — 原始 Godot RPG 工程内的多模态 Stage 最小集成

> **独立 Review 状态提醒**：PR #27 新增修复文件 [Review-Fix-20261017.md](../../docs/execution/g06-p1-native-nps/Review-Fix-20261017.md)，明确 Host 拒绝绝不可伪装完成，及 Dialogue Manager 在精确源码中的运行时 `SCRIPT ERROR` 未闭合。

> **UPDATE 2026-10-17 / P2 部分技术 Gate 已实际执行：** 现已有 `outcome_ledger.gd` 接入原始 `DataManager/SaveFileManager`，三个独立进程持久回执测试、两次主动 OS.kill 后恢复测试、真实 Level Host checkpoint/Skip/Replay 验证与上游正规 Save/Load 回归。完整证据见 [P2-Report](../../docs/execution/g06-p1-native-nps/P2-Report.md)。本文后续 `P1 故意不发 Host 业务命令` 仅描述 **P1 初始阶段的技术现状**；当前 Conductor 可在批准的 Host 演出调用时向 Ledger 写入已授权的**测试剧情回执**，仍不会实际给 Quest/XP/Inventory 发奖，也没达到完整 P2/美术/发行验收。

> **状态：NATIVE HEADLESS SMOKE PASS / NOT FUNCTION COMPLETE / NOT RELEASE CLEARED（2026-10-17）**。直接使用 Godot 4.7.2 和上游 RPG Scene；这里不是另起一套单机剧情播放器，也不代表游戏/美术/商业发行正式验收。

## 源码血缘、许可证及边界

- 上游：`stesproject/godot-2d-topdown-template`，https://github.com/stesproject/godot-2d-topdown-template ，**exact `ea95789514fe28532d4ed444bdd06a9d4cddad31`**，发行 1.9.4；本目录由该 Git SHA 中的 **368 个上游跟踪文件保留，临时文件 `scenes/levels/lev5F7E.tmp` 未纳入；其中三个上游文件在 NPS 集成中修改**，原始根 `LICENSE` MIT 和 `addons/dialogue_manager/LICENSE` MIT 均完整保留。
- 上游的地图/输入/玩家 Scene/相机、交互/基本攻击/库存/保存/菜单、Dialogue Manager 均继续作为原工程资产；**没有搬入 Flare C++ 或 Flare 游戏素材**，也没有以 G05 或 PR #23 单体 Host 取代它。
- **授权未结束**：上游包含人物、TileSet、道具图片、UI 图标等第三方美术及插件素材。根 MIT 是重要来源线索，**不构成对每个媒体文件的独立第三方权利确认**；本 Draft PR 仅供仓库内非商用工程实验，发布/商用/推广前逐项建立素材来源与转授权清单，不明来源者替换或取得许可。
- 首个声音 `scenes/nps/original_motif.wav` 来自本项目 G05 原创 Python 标准库合成示范（12s PCM WAV），非商用音乐作品、非模型生成成果；权属/素材生产参见 [G05 源脚本](https://github.com/kingwangking/ai-adult-game/blob/5cd1c3927ebe8e42e331a8fecbed7d4c7d7b19a5/experiments/g05-multimodal-slice/generate_assets.py)。

## 正式 RPG 工程里的接入方式

- 原始 `scenes/levels/Level.tscn` 仅增添了 `NPSConductor` 场景实例，原玩家、相机、TileMap/Level、交互和 Save 逻辑不变。
- `scenes/nps/conductor.tscn` 在 Godot 可视编辑器中使用可配置 `sample_stages: Array[PackedScene]`，**无需编辑编排器源码即可更换或添加 Stage**。调试构建在 Level 场景按 **F8** 即可进入当前四幕；并非正式游戏剧情触发机制。
- `scripts/nps/conductor.gd` 只认识 `NPSStage` 生命周期、信号和 Stage Scene，**不存在按书法/音乐/漫画/动画类型分支**。启动时暂停原世界，以 Scene 持有视觉/音轨/互动，结束/中断恢复原暂停状态。
- `scripts/nps/stage.gd` 定义有限的 `prepare,play_stage,pause_stage,resume_stage,skip_stage,abort_stage,cleanup_stage` 及 cue/interaction/complete/fail 语义事件；具体素材呈现在各自作者可编辑的 `.tscn` 中。
- 四种原生 Stage：
  1. `letter_stage.tscn`：真实汉字、可点击检查朱印，发 `inspect_seal` 语义互动；
  2. `music_stage.tscn`：**无立绘、无背景插画**的听觉叙事，具独立音频暂停/恢复；
  3. `comic_stage.tscn`：三格分立的空间叙述，第三格检查热点；
  4. `motion_stage.tscn`：Stage 自主 Tween 内部运动与暂停，作为**新第四艺术媒介**仅被 Scene 配置引用，**未修改 Conductor**。
- **P1 故意不发 Host 业务命令**：Stage 互动仅发出被 Conductor 观察的 presentation checkpoint。Canon、经验、奖励、角色 Explore 与持久 `EventActivationId/CheckpointEffectId/Receipt` 在 G06-P2 由现有 RPG Save/规则主责联接，不允许暂用 UI 内存事实冒充 durable Commit。

## 测试入口

使用本项目官方 Godot 4.7.2 Mono Windows x64；命令中的路径必须指向此目录：

```powershell
$exe = 'D:\Dev\Repos\_verification\g03-w1-godot\toolchain\godot\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe'
& $exe --headless --editor --path . --import --quit
& $exe --headless --path . --scene res://tests/nps/smoke_runner.tscn
```

测试真正载入上游 `Level.tscn`，见到 Player/Camera，播放四个原生 Stage、检查中文字/音乐/漫画/运动、暂停/继续、按正常结尾或 Abort 清理、保持 RPG 场景与控制恢复。该测试以 `smoke_runner.tscn` 场景启动，因为 `conductor.gd`/`stage.gd` 引用 `Globals` 自动加载，裸 `--script` SceneTree 入口无法在编译期解析它。当前 Windows 已记录 **Godot 导入 exit 0、0 个脚本 Parse/Compile 错误、Smoke 22 PASS / 0 FAIL、exit 0**。

**日志残留**：上游 Dialogue Manager 的部分 SVG/PNG UID 资源降级加载警告/错误，以及退出时 `2 ObjectDB leaked / 1 resource still in use`，未声称已修复。当前是 headless + Scene 测试，**没有实际 Windows GUI 人工移动/按 F8 试玩、原始 Save/Load 存档回归、画面音色审美通过、素材商用清关**。因此 `NOT FUNCTION COMPLETE`。

## 下一步必须验收

- 在真实 Godot 编辑器/Windows GUI 打开原生 `project.godot`，选择模板 Start Screen 的实际场景，玩家移动并按 F8 触发/完成 Stage，验证输入/窗口比例/点击热点/音量/回退。
- 将游戏世界实际章节点 `ApprovedEvent` 和 Host 原有 Save/Canon 接口接到 Conductor：真实跳过/重播/强退后持久效果与幂等回执从 Host 读取，做到 P2；**不能将脚本的 `ended` 信号直接作为发奖条件**。
- 对每一种媒介由作者在 Godot Scene/AnimationPlayer/专业工具修改一段内容，记录耗时和 glue 比例；必要时按 G06 Review 的阈值比较成熟工具，不能自造剧情编辑器。
- 真正 AGI 多模态视觉/声音与成人角色个人互动属于 P3/P4 验证，不能把这四类程序化/文字占位称为美学创新已经成功。
