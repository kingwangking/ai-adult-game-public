# GAME-I 程序自查报告｜PR #144｜2026-11-02

> 修复更新：下面第1–7节保留原审查快照；Owner 后续授权的 F-01–F-04 修复与验证见第8节。原快照中的“本轮未修改实现”仅指报告初次提交。

**结论：可保留现有工程骨架并开展有界修复准备，但当前不具备完整 CH0001–0010 程序交付条件。** 已提交候选能通过本轮选定技术检查；本地未提交增量有一项阻断脚本加载的错误。以下分别列出程序缺陷、测试问题和未完成需求，不将美术未交付等同于程序错误。

本报告是 GAME-I 作者侧自查，**不是独立 Review、艺术批准或玩家验收**。本轮没有修复/修改程序实现，只增加本报告。没有启用正式生产、修改其他作者工作树或干预两个既有运行实验。

## 1. 精确审查范围与方法

- 冻结程序源：#144 提交 f37699cc974bc90e41ecfc2c8937b1baf6796514。
- 比对主干：eee3f6195da4c6d510d29e6602cf8e032b4558a3；程序规则依据主干 SRS、GDD S17/S18/S19、O01–O09 演出合同及艺术交接规范中明确获批部分。
- 另审本地 3 个修改文件：project.godot、frm_opening_training_level.gd、frm_opening_training_level_runner.gd；39 个未跟踪 UID 保持原样。该增量不在上述提交内。
- 从 Git 冻结提交导出独立源码副本；使用现有 Godot 4.7.2、现有 runner、独立合成存档槽和评审专用 profile。程序文件原件不写入，源码自查使用现有 engineering-reuse 入口及已知操作流程，不增加依赖。
- 静态审查覆盖开场/城镇/攀登/训练、StartScreen、NPS stage/Host bridge/event catalog、共享暂停/Save UI、临时素材加载入口及相关测试；未声称逐行审计整个历史 Godot 工程。
- 评审额外探针只在隔离副本内执行，不混入产品源码。首次测量无输出的辅助探针不计入有效证据；最终字号结论来自实际训练关卡内插桩测量。

## 2. 确认的程序与测试问题

### F-01｜P1｜本地未提交增量：同名变量/函数使训练场脚本无法解析

位置：[当前本地脚本第195行](../../apps/rpg-godot/scripts/frm/frm_opening_training_level.gd)。**此处行号属于未提交文件；f37699cc 不含该函数。**

变量 _training_prompt_label 在第15行已声明为 Label，新增辅助函数在第195行再次使用同名。Godot 实测：

> Parse Error: Function "_training_prompt_label" has the same name as a previously declared variable.

复制这 3 个本地修改文件后，训练 runner 的 preload/global class 解析也随之失败，不能开始执行断言；外部看门狗最终超时。独立直接加载探针也复现同一根因。探针脚本自身正常退出 0 **不代表被加载脚本编译成功**，必须检查解析日志。

影响：当前本地训练关卡与依赖它的测试不能运行；不能将上一轮已提交版本的 61/0 套用于本地增量。

建议：重命名新标签工厂函数及调用点，保留既有 Label 字段；重新冷加载并运行实际本地增量的训练检查。此修复不依赖新美术。**本轮未修改实现。**

### F-02｜P2｜已提交版本：演出暂停没有停止镜头 Tween

位置：[frm_opening_ch6_9_event.gd:275](https://github.com/kingwangking/ai-adult-game/blob/f37699cc974bc90e41ecfc2c8937b1baf6796514/apps/rpg-godot/scripts/nps/stages/frm_opening_ch6_9_event.gd#L275)，以及 NPSStage 的 pause_stage/resume_stage 生命周期。

该 stage 仅在 state=playing 时累加 _motion_time，但 _animate_camera_to_beat 创建的 Tween 没有随 pause_stage 暂停。Conductor 将 stage 设为 PROCESS_MODE_ALWAYS，因此世界树暂停也不能替代 stage 自身的生命周期处理。

有效探针：加载真实 formula_assessment 场景，prepare/play→推进一次镜头→等待0.08秒→pause_stage→等待0.35秒，实测：
- state 始终为 paused；
- zoom：1.015 → 1.0249961251；
- focus_x：390 → 352.0147246；
- moved_while_paused=true。

现有 stage runner 的暂停断言只检查 _motion_time，没有检查 _camera_tween 或实际镜头参数，因而漏报。该问题是**直接生命周期复现**，不是已完成的 OS 暂停交互测试；当前共享 UI 还会拒绝在 active story 时打开暂停页，不能声称已有完整的演出暂停入口。

建议：为 stage 统一暂停/恢复 Tween、动画与声音轨，并让控制入口实际调用该生命周期；回归同时检查时钟、镜头参数、输入与结果恰好一次。

### F-03｜P2｜已提交版本：训练场新 HUD 未接入字号/高对比度设置

位置：[新 HUD 的创建](https://github.com/kingwangking/ai-adult-game/blob/f37699cc974bc90e41ecfc2c8937b1baf6796514/apps/rpg-godot/scripts/frm/frm_opening_training_level.gd#L88)；[继承的设置更新](https://github.com/kingwangking/ai-adult-game/blob/f37699cc974bc90e41ecfc2c8937b1baf6796514/apps/rpg-godot/scripts/frm/frm_world_level.gd#L3651)。

新目标栏/提示/反馈建在独立 OpeningTrainingHud CanvasLayer 中，采用固定字号；继承的方法只遍历旧 hud_layer（此关卡已将其隐藏）。新训练交互卡同样使用固定字体，并未声明自己的 accessibility 更新入口。

有效动态证据来自真实训练 Level：调用 apply_accessibility_preferences(1.4,true) 前后，OpeningTrainingObjective 的 font_size 均为10。即使继承的旧 HUD 已更新，玩家实际看见的新目标栏没有变大。该测量验证的是字体设置未传播；没有将此结果扩展成“所有高对比度画面都不可读”的结论。

建议：把独立 HUD 与训练交互卡纳入同一现有设置广播；以基础字号计算缩放并重排面板/焦点/行数。验收应针对实际可见的控件，不能只测被隐藏的旧 HUD。

### F-04｜P2｜已提交版本：开场测试的前置条件失败后仍继续，报错后不能正常退出

位置：[frm_opening_home_runner.gd:302](https://github.com/kingwangking/ai-adult-game/blob/f37699cc974bc90e41ecfc2c8937b1baf6796514/apps/rpg-godot/tests/prototypes/frm_opening_home_runner.gd#L302)、[专用方法调用:343](https://github.com/kingwangking/ai-adult-game/blob/f37699cc974bc90e41ecfc2c8937b1baf6796514/apps/rpg-godot/tests/prototypes/frm_opening_home_runner.gd#L343)。

关闭 OPENING_ART_TRIAL 时，runner 记录前置条件失败，却继续正常 New Game 路径；取得旧 FRMWorldLevel 后，只检查非空，仍调用新开场专用 _context_prompt_copy，触发不存在的方法错误。测试未给出完整结果/退出，被外部140秒看门狗终止。

这是测试健壮性错误，不把一次使用错误前置条件的执行解释成新开场代码崩溃。正确启用开关但未提供旧私有素材时，另一次执行为61/2；失败项是缺少 idle/walk fixture，不计为已证明程序缺陷。补齐同一冻结提交中的3份素材并设置 OPENING_ART_ROOT 后，完整开场 runner 为71/0、退出0。

建议：在 Debug/开关/目标场景类型等关键前置条件失败时立即汇总失败并退出；必须调用的子类型方法前校验场景或脚本类型。记录素材 fixture 的准备方式，并保持外部超时保护。

## 3. 完整模块的交付缺口（与上面缺陷分开）

| 编号 | 实际缺口与源码依据 | 对交付的影响 |
|---|---|---|
| C-01 | StartScreen._start_new_game 在951–959行仅于 Debug + OPENING_ART_TRIAL=1 时选择 frm_opening_home；普通入口仍走旧 start_level | 属既有试装入口设计，非本轮同步回归；但不能作为无需开发开关的正式新模块入口交付。应解耦“选择新版开篇流程”和“启用临时美术” |
| C-02 | FRMOpeningTrainingLevel 只保留3个CH5–9目标；_remove_later_transfers 移除除入口标记外的全部 Transfer；恢复演出完成后 objective_target_id 返回空串，交互仅提示修习暂告段落 | 当前新路线到 CH9 为止，没有接上获批 CH10 的出行→踢碰→拨叶/拾取→检查/打不开→回房/模块收束；不能用旧广域神手谷路径冒充已经完成该新链 |
| C-03 | 新演出集中于角色几何绘制/静态候选及小范围动作；动态音画、可调音轨/低动态方案、完整 O01–O09 输入/暂停/异常组合尚无同源成品证据 | 新素材交付时仍需真实接线、演出状态与玩家操作验收；静态图替换不能自动补齐 |
| C-04 | 本轮 Save writer/reader 与 Host 测试均为明确的合成前置状态；攀登 runner 检查暂停打开，但没有以实际进程重启覆盖所有岩壁/绳索/失手/演出中断点 | 现有技术骨架可复用，但稳定检查点、自然整条新路线、低动态/大字号/声音、实际 Windows 输入与整包重启仍需验证；不将“未测”标成“保存损坏” |

C-01/C-02 是完整 CH1–10 交付的 P1 级阻断条件，不是已证明的已发布产品故障。是否对整条路线立即实施，仍按本轮报告后的 Owner 批准任务推进。

## 4. 已有可复用能力与证据边界

- 继续使用原 FRMWorldLevel、Transfer、PlayerEntity、SceneManager、DataManager/SaveFileManager、Host/NPS outcome ledger；本轮没有发现理由重建引擎、存档或演出调度平台。
- 新增 CH6–9事件在 approved_event_catalog 注册，bridge 对先前 Host receipt 有顺序校验；训练局部体感不应直接授予固定结果。现有 Host 用例18/0可作该限定范围的工程证据，不能扩展成所有剧情/回放路径已审完。
- 新场景多数保留原 Save group 与 UI/Host 接线；普通 Save→新进程 Continue 的39项合成检查通过。并未证明新 CH1–10 全链已经完整。
- home 与 town 的普通场景/移动接线、climb 的固定未登顶结果、碰撞及局部进度可作为后续基线。旧 art root、硬编码资源SHA/尺寸、tres与底图碰撞仍绑定候选版本，应只按新批准 Manifest 做最小适配，不能直接替换任意图片。
- 本轮没有把年龄未核准的图判作可消费；未将十岁素材用于成年表现。这里没有艺术终选或发行权结论。

## 5. 本轮实际验证

源码冻结后冷导入退出0。导入生成的配置/翻译输出在隔离副本中恢复为受控源码，再运行以下检查。**8个有效现有用例执行合计349通过、0失败**，不包含故意错误前置执行、定向缺陷探针及本地解析失败：

| 用例 | 结果 | 范围 |
|---|---:|---|
| qixuan climb runner | 57/0，exit0 | 合成攀登与转场 |
| normal home runner（正确开关与同源3份素材） | 71/0，exit0 | 注入输入/普通关卡，不是实际OS试玩 |
| opening town runner，phase=town | 39/0，exit0 | 城镇限定用例 |
| opening outcomes runner | 18/0，exit0 | Host固定结果限定用例 |
| start screen，mode=menu-invalid | 64/0，exit0 | 合成坏档/入口控制 |
| normal save writer | 20/0，exit0 | 独立合成槽，真实分进程 |
| normal save fresh reader | 19/0，exit0 | 对应writer的恢复 |
| training runner + 可见字号测量 | 61/0，exit0 | 原现有断言通过，但额外测量确认 F-03 |

额外不通过/缺陷证据：镜头暂停后移动（F-02）；错误前置的 home runner 报错后超时（F-04）；正确开关但缺 fixture 的61/2；本地增量解析失败及 runner 超时（F-01）。最初字号辅助包装器没有取得测量，不作为结论依据，后续直接在真实关卡插桩测得10→10。

冷导入和部分 runner 退出时仍有2个ObjectDB实例及1个resource未释放警告。本轮未确定泄漏根因/是否新引入，不作为新增严重故障，但不能声称日志无错误。没有运行自然 Windows GUI 验收，没有检查声音实际听感，也未触碰原有两个运行实验。

## 6. 建议修复顺序与美术对接

1. **先解除本地解析阻断**：重命名冲突符号，验证真实WIP，而非重复旧候选PASS。
2. **并行准备不依赖新图的程序工作**：补演出暂停生命周期与可见HUD设置传播；加前置失败立即退出、镜头冻结及140%实际控件检查。
3. **再按获批范围补闭环**：将新版开篇入口与试装美术开关解耦，补CH10及模块结束/保存恢复；以一次不造假前置的完整路线为验证消费者。
4. **逐批对接新美术**：每次明确场景/事件ID、源和派生SHA、人物时点、画布与相机尺度、脚底/交互坐标、碰撞/遮挡、控件状态、音画轨、降级与返回位置。缺少上述实物/规格时给出ART_GAP，不自行定画风或先批量改碰撞。
5. **最后做同源Windows验收**：从正常入口开始，覆盖真实操作、演出暂停/重入/跳过、坏档回退、只读回放和 Save→退出进程→Continue。届时分别报告工程PASS、艺术与玩家结果。

## 7. 恢复与证据

本轮本地日志、隔离源和探针保存在 D:/Dev/Repos/_verification/pr144-program-review-20261102/：import.log、checks.json、additional-checks.json、pause-camera.log、local-parse.log、training-font2.log、home-with-fixture.log，以及各runner日志。prepare.py、checks.py、additional.py、font_probe.py、home_fixture.py 可追溯实际命令；探针只在 source/apps/rpg-godot 内。

最终检查：原工作树3个实际修改文件与39个UID保持不变。报告随原PR交付，但审查对象仍为报告开头的程序源码SHA及明确列出的WIP，不把报告提交本身冒充另一次代码验证。

## 8. Owner 授权后的程序修复｜2026-11-02

修复基线为报告提交 b8cec9250f2b18c8f7e4e295bfd95a71d3c7d9d8。按 Owner“优化修改一下”的指令，完成以下不依赖新美术的有界修复；保留并纳入原本地墨大夫紧凑提示改动，不覆盖其他工作树。修改内容和本节随同一个修复提交交付，未合并 main。

| 项目 | 实际修复 | 回归证据 |
|---|---|---|
| F-01 | 将新标签工厂改名为 _make_training_prompt_label，保留原 Label 字段及紧凑 NPC 提示逻辑 | 隔离冷导入退出0；实际训练关卡和新增增量可加载，训练66/0 |
| F-02 | 演出 pause/resume 同步暂停/恢复镜头 Tween；接入可见暂停按钮与 Esc，暂停时禁用下一拍 | 独立真实 stage 中注入 Esc，等待后镜头参数保持不变；按暂停按钮恢复后镜头继续；stage92/0 |
| F-03 | 从 FRMWorldLevel 提取既有控件设置逻辑供新 HUD、NPC 提示和训练卡复用；按基础字号缩放/恢复并解除文字行数裁切；按实测高度重排训练卡 | 连续两次140%设置无累乘，目标栏和训练正文均放大，高对比度生效；训练卡不超出视口；恢复100%后字号/颜色还原 |
| F-04 | Debug、试验开关、存档目录任一前置失败即汇总退出；调用开场专用方法前检查目标场景及方法 | 缺开关时正常汇总2通过/1预期失败、退出1，无脚本异常或看门狗超时；同源素材 fixture 下正常开场71/0 |

验证使用既有 Godot 4.7.2、隔离源码/profile/合成存档，以及原冻结的3份美术 fixture；未引入新依赖或新生产素材。冷导入退出0后恢复隔离副本的受控项目配置/翻译输出。最终选定正向检查 **7组，共343通过、0失败，所有进程退出0**：

| 用例 | 最终结果 |
|---|---:|
| CH6–9 stage（含 Esc/镜头冻结与按钮恢复） | 92/0 |
| training（含实际可见控件设置和训练卡布局） | 66/0 |
| normal home（正确开关和同源素材） | 71/0 |
| normal Save writer | 20/0 |
| fresh-process Save reader | 19/0 |
| qixuan climb | 57/0 |
| Host opening outcomes | 18/0 |

首轮训练64/2暴露了远处提示测试不应强制提前创建惰性控件，以及放大后的训练卡定位错误；分别改为验证远处不显示提示、修正 CanvasLayer 内的绝对定位后，重跑66/0。攀登首轮56/1：人物从投影起点下方进入时，固定12个物理帧不足以跨过测试阈值（侧偏18→0.3999，进度0→0.0365）。测试改为最多40帧等待实际居中与前进，保留原最终进度上限/不跳过攀登断言；未修改攀登玩法。修正测试时一次浮点类型推断导致解析失败，已显式声明 float，并以最终57/0取代该无效执行。所有中间失败保留在日志中，不计入最终PASS。

最终证据位于 D:/Dev/Repos/_verification/pr144-program-review-20261102/fixes/：stage.log、training-2.log、home-no-trial.log、home-with-fixture.log、save-writer.log、save-reader.log、climb-final.log、host.log 和 final-checks.json。初轮记录 checks.json 不覆盖，保留修复前失败。缺开关负向检查单列，不混入343项正向结果。

边界：本轮为作者侧修复及自动回归，**没有独立 Review、自然 Windows GUI/声音或玩家验收**。现有退出时 ObjectDB/resource 警告仍未消除。C-01 正式入口、C-02 CH10/模块结束链以及 C-03/C-04 完整音画与整路存档验收仍待后续交付。没有改变 Save schema、Host/Canon 固定结果或消费新批准前的美术；原 project.godot、39个未跟踪UID、私有文件及两个既有运行实验保持原状。

