# GV-001 程序准备工程 — Documentation / Evidence

- 状态：`PROGRAM_READY`（本包已定共性程序范围、旧资产技术 profile）；2026-11-03。正式艺术/编排和完整自然试玩不在此状态中冒充通过。
- [Spec](Spec.md) · [Plan](Plan.md) · [Implement](Implement.md) · [接入示例](../../architecture/narrative-performance-system/ProgramReadyIntegration.md)。

## 最终程序交付 — 2026-11-03

本节是当前结论，下方实施中/待验证记录保留为历史。程序主线 N1→N2→N3 已闭合；编排试验未执行，不是完成依赖。

- 冻结程序与独立 Review：`9cba69159d4e3c37646fd1940c749f6cbd78d212`。独立审查关闭 MapSpace 三项及公共暂停 P2；最终未发现阻断项。Review 是源码审查，下面运行结果是独立证据，二者不混称。
- 全链路：`D:/Dev/Repos/_verification/gv001-full-20261103-run09/program-ready-result.json`。干净程序树，Godot `4.7.2.stable.official.ed1daf0bf`；All **69/69**，正常 Save writer **22/0** / fresh reader **19/0**，Windows Debug 导出及解压包内 **20/20**。回执保留自动化原始状态 `TECHNICAL_PIPELINE_PASS_GUI_NOT_VERIFIED`；另附下面实机记录，不改写机器回执。
- ZIP：`windows-debug-candidate/GV001-Program-Ready-Internal-Candidate.zip`，SHA256 `2E1EC3C38A3B99F549B8DB4268EBBBA7B788CDFF872DD69E34F9364B7D36F3A4`；EXE SHA256 `7D9071AFFD15CD7AEE1D4B64A75D13CF8879A0B9C2AA8DEB668485680E8C5470`。
- 程序源清单 SHA256：`82b858e7e59b5912078d8f4f91322df6b1b4524c543e13877e5d706540fa3201`。合成媒体 SHA256 `3755d88e9899b2fbd391f5145d277c66156fe7bf16df80bb2db13dcd4e646536`；全部输入规格和白名单由同目录 input manifest 记录。
- 收尾再次 fetch，main 新增 #158，已正常合并 `5171ac4b`。其九个变更全部位于美术试验文档目录，`git diff 9cba6915 HEAD -- apps/rpg-godot` 为空；因此上述运行时证据仍对应精确相同程序。最新 Owner 决策为 OPEN-C 方向已选、v2 未开始、具体编排未冻结、无新增 GAME-I 接线授权，未因此启动试验。

### Done 与实证

| 出口 | 已完成证据 |
|---|---|
| D01 功能可运行 | All 69/69 覆盖已批准开篇行为与保留功能；world 311/0、home 76/0、town 59/0；瓶子真实输入路线与跨进程检查包含在完整套件，固定未打开结果及必要观察仍由原 Host 规则保证 |
| D02 替换可重复 | binding 146/0、两个事件×两种 edition、真实 family consumer；home/town 两个 MapSpace 消费者及非法字段/碰撞/脚点/旧障碍清理正负例。实机 replacement 与旧档切换可见 |
| D03 故障/兼容 | 受控加载/保存失败、事件 ID 错配、失效版本与 checkpoint、Abort/Skip、旧档恢复和只读 Replay 在同源 suite/PCK 检查；readonly marker/Save 字节不变 |
| D04 可重建 | 同源冻结、输入 Hash、合成素材重复生成、完整必检、出包和包内启动/存档均 PASS；没有跳过失败门禁 |
| D05 实机技术 | 同源包正常 New Game→真实走到门口→事件→公共暂停/恢复同一拍→新进程 Continue 同一拍；换 edition→合法起点→必要摘要→返回世界→菜单 Save→新进程 Continue 保持已完成；设置可达/可关闭；原生音视频自然完成和音频峰值；20 次混合稳定性见下 |
| D06 可交接 | 本四文档与 ProgramReadyIntegration 接入说明、默认值/拒绝行为/命令齐备；9cba6915 独立源码 Review 无阻断 |

实机证据根：`D:/Dev/Repos/_verification/gv001-windows-native-9cba6915-20261103`，摘要 `bounded-native-result.json`，启动 pin、stdout/stderr 与截图 01–29 保留。关键截图：05 原版本、06 暂停、07 同拍恢复、08/10 同拍新进程恢复、12 替换版本、17 返回世界、20 正常菜单保存、23 设置、25 完成事件的新进程恢复、26 原生视频。输入仅向已核对本轮 PID/HWND 发送；一次失焦被脚本拒绝，无键盘注入，随后重新核对。外部有界按键脚本仅增加 Tab 以检查视频工具，不修改产品代码。测试结束关闭了本轮新进程；两个原有实验 PID 10708/43392 仍保留。

原生视频：实际解码至 2.963s 后 completed，Master 音轨约 -17.9dB，完成后 -200dB；是设备运行中的音频总线技术测量，不声称人工听感或正式声画品质。手验工具的播放/静音/低动态正负例由同源自动 runner 覆盖；本轮 GUI 没有重复全部按钮。手验工具的不同根 Control 间键盘遍历未抵达重播按钮，该工具路径保留可用性限制，不记手动重播通过，也不影响游戏公共暂停/恢复已验证结论。

20 次混合播放：completed=20、abort=5、skip=15、readonly replay=15、failed=0；nodes 9→最高22→9，active_audio 0→最高1→0，最终静态内存 51,877,782 bytes，64 个帧样本最大间隔 125,497µs。这是有界技术稳定性，不能当成目标设备最终性能预算或帧率验收。

仍记录的诊断：MapSpace 拒绝负例有预期 warning；home/town 退出 ObjectDB 为 3（旧版2），其他部分 runner 也有退出清理计数增长，资源退出诊断仍1；20次循环运行节点/声音回到基线。导出仍只有受控旧基线 2 ObjectDB / 1 resource 成对诊断。未称 warning-free，长期运行泄漏和最终设备性能仍不由该有界样本推定。

**界限**：本包 PROGRAM_READY 指已定架构/生命周期/合法输入/恢复/资源替换及交付工具已具备可消费实现。未进行最终美术、OPEN-C v2 具体编排、完整 CH1–10 自然连续 GUI 或 Owner 产品品质验收；没有把候选战斗/经济/关系规则实现为正式玩法。后续新布局超过固定地图边界、新媒体技术能力、正式序幕具体接线均按实际需求局部适配并验证，不承诺任意图或任意编排零代码接入。没有合并 main 或发布游戏。

## 最新 Owner 纠偏与双线核对（2026-11-03，以下为过程记录）

最新范围：Owner 明确编排试验不一定进行。当前代码/审查只服务程序准备主线，试验既不运行也不作为完成前置。

最新边界专项：`gv001-map-space-hardening-20261103` home 76/0、town 59/0；独立静态复审关闭三项发现。多边形有限值检查已移到原生几何计算之前。`gv001-readiness-binding-final-20261103` 冷导入和当前共享 binding 均 PASS（2/2）；未继承外部临时修复版的测试结果。

最终独立审查 156b25a6 发现共享暂停的鼠标焦点/手柄业务键穿透 P2，现修复按钮 FOCUS_NONE、模态非鼠标输入拦截，并修正锚点 offsets。新增真实 viewport 鼠标事件、映射的 joypad inventory 和恢复焦点检查。两次失败的鼠标定向测试保留：测试错误使用窗口坐标输入注入本地坐标；改用 `Viewport.push_input(event, true)` 后 `gv001-readiness-pause-input-viewport-20261103` 冷导入及 binding 2/2 PASS。run08 是修复前 156b25a6 冻结快照，不作为最终源码的全链路结果。

### N1 设计→程序实际覆盖核对

N2 实施进展：公共暂停与焦点恢复、回放返回/Abort 语义、绑定事件一致性、纹理尺寸、目标及 NPC 物理遮挡已完成源码修复；home/town 本地 MapSpace 已有两个消费者及资源替换正/负例，独立复审已关闭全部三项 MapSpace 发现。最新 binding 定向验证已通过，正在冻结统一验证；以上尚未进入新冻结包。

新增定向证据：`gv001-stage-leaf-pause-20261103` 六个 Stage 的暂停控件与轨道检查通过；`gv001-npc-los-frm-world-flow-final-20261103` world-flow 311/0；`gv001-opening-map-space-20261103` home 73/0、town 56/0。独立审查曾指出暂停前需先保存焦点，已修；回放 Abort 不能报 replayed，已修并加结果断言。binding runner 的局部变量类型推断失败已显式改为 SaveFileManager，失败日志保留，待最终统一复验。

自动化失败修正：瓶子路线测试从合成的中章新游戏起点出发，先真实步行进入南侧走廊；步进反瞬移检查改用实际经过的 physics frames 计算速度上限，保留超时/超速拒绝及详细日志。固定 2.5 帧假设曾误判较忙运行中的 3 帧/12.5px 合法步进。`gv001-readiness-stepguard-20261103` 独立副本 bottle 36/0、writer 34/0、reader 6/0，通过且未使用瞬移；完整统一回归仍待执行。

源码基点为 bdb3306c（运行时继承 3e9191d8），下列修复在工作树进行，不能套用旧包 PASS。路径均相对 `apps/rpg-godot/`。

| 已读设计 | 实际消费者/实现 | 核对结论与工作 |
|---|---|---|
| S00–03 身份、固定 Canon/Explore、离线基础循环 | `scripts/frm/frm_campaign_state.gd`、NPS approved_event_catalog/outcome ledger、Host bridge | 保留现有权威层；媒体只发语义请求，后期候选数值不进入当前实现 |
| S04/S22 世界空间与合法触发 | `scripts/frm/frm_world_level.gd` 的 interact_target/_nearest_target；`frm_exploration_map.gd` 的实际 collision bodies | 已补共享 LOS，覆盖真实墙体、开放路径、显式目标自身碰撞及 NPC 交谈；world-flow 311/0 |
| S04/S16/S22 地图/美术替换 | home/town/climb 局部 Scene 脚本、FRMWorldGeometry、private art loader | home/town 现消费 MapSpace Resource：锚点、碰撞、脚点/角色拟合及 home 表面层级可替换；验证非法数据回退与旧碰撞清理。当前地图边界固定，新布局超出合同仍需局部 Scene 适配；新美术遮挡品质未验 |
| S05 交互/任务/NPC | world.interact_target、角色交互与 profile、Host bridge | 已有阶段/距离/角色时点门槛；重复结果受 Host 回执约束；本轮修遮挡门槛，不新增任务规则 |
| S06/S08 已定攀行、代表性练习 | `frm_qixuan_climb_trial.gd` 的输入/physics/strain/recovery；opening CH6–9 Stage | 已有真实程序消费者，旧流程用作回归；继续核验暂停冻结媒体和输入，不将 PROPOSED 抓握秒数变成正式参数 |
| S07/S09/S10 后期战斗/经济/关系/AI | 既有 technique、inventory、character 与 bounded Agent 路径 | 当前只保留兼容与依赖边界；未裁决的新机制不纳入本包实现完成率，AI-off 为本体要求 |
| S11/S22 Stage 生命周期和可达暂停 | `scripts/nps/conductor.gd`、`stage.gd`、各真实 Stage | 发现有 pause 方法但缺玩家入口；新增公共 Escape/按钮暂停、模态恢复并修叶子 Stage 音轨/交互冻结 |
| S11/S15 演出版本/媒介替换 | `performance_definition.gd`、paper 两版本、home/departure/assessment Resource | 可替换 Scene/media/稳定 cue，继续消费同一 event/Host；共有媒体 Resource 新增可选纹理尺寸声明，旧档/旧资源零值兼容 |
| S12 可访问性与输入层 | user_prefs、Stage captions、player_rpg_ui、视频低动态/静音 | 已有消费者与旧证据；新增暂停入口用实际 Input.parse_input_event 验证 Escape/Enter 不穿透推进剧情 |
| S13/S22 Save/Replay/合法返回 | SaveFileManager 原子写、checkpoint 回滚、Conductor/Bridge 返回合同 | 发现 marker 版历史回放错误发原事件落地点；修为保持当前世界，真实 Host 回放完成/Skip/Abort 三路检查持久字节不变 |
| S15/S16 输入与交付自动化 | run-regressions / run-program-ready、版本/Hash 资产白名单、原生包验证 | 复用现有管线；独立 performance-binding case 可安全定向执行，writer/reader 组仍整体执行；正式内容批准信息仍由上游版本记录提供 |
| S18–20/S23 实机与产品验收 | 已有 run07 技术包及有界实机证据 | 新源码须新验证；现有技术包不继承本轮修复。GV-AT 艺术/自然玩家验收仍未完成，测试数不等于程序/产品整体完成 |

本轮实际验证：`gv001-readiness-pause-20261103` 定向冷导入+binding 为 2/2 PASS，覆盖新回放返回及公共键盘暂停（该快照早于后续纹理尺寸/Stage叶子修复）。`gv001-readiness-opening-20261103` 的 binding 等前段通过，但 bottle process writer 实际走路未抵达路线，reader 被抑制；该失败保留并诊断，不记完整 Opening PASS。首次定向请求被旧 FULL_ONLY 白名单拒绝，无引擎运行，保留 `gv001-readiness-replay-return-20261103`。

后续 Owner 调整为“先完成程序准备主线，先同步 main”。已实际 fetch，并核对候选对 origin/main 为 ahead 146 / behind 0，远端 main 仍为 cf0cfdc2；无需新 merge，未切换 Owner 主工作区。原有四文档及 capture-game-window.ps1 未提交修改均保留。试验 X1/X2 延后。

本轮源码初查：performance_definition.gd 已有 event/edition、稳定 stage ID、Scene/media、返回策略和检查点合同；frm_campaign_host_bridge.gd 当前仅两类事件注册 edition，家中场景另选专用绑定，marker 返回只查当前世界 Transfers。frm_world_geometry.gd 目前仅公共边界尺寸；frm_world_level.gd 的 interact_target 明确检查目标、距离及阶段条件。上述为实际源码观察，尚不能推出所有地图的遮挡/碰撞/脚点替换、跨场景返回或隔墙交互均已满足新设计，继续列为 N1 待核对项。

Owner 指出先前执行过度集中旧路线补齐/实机，而未先完整核对最上游最新产品设计。随后要求按设计、架构、通用编排方式处理，并询问如何同时推进程序准备与上游新试验。纠偏初期仅只读核对及修订四文档；后续已按本页 N1/N2 执行程序修复及定向验证，未执行编排试验或发送 Slack 消息。

实际读取/核验的输入：

| 输入 | 精确版本与事实 | 证据边界 |
|---|---|---|
| 最新产品设计 | PR #156 已合并；merge `cf0cfdc20390026fe88687f5e3031cd5be01c06f`，北京时间 2026-11-03 06:25:44；已阅读 GDD S00–S23 全文及当前角色路由/SRS 权威说明 | 全书候选并非全获批；本次未完成对全部系统的源码适配审查 |
| 新试验原派工 | [Issue #157](https://github.com/kingwangking/ai-adult-game/issues/157)，[Slack 原线程](https://example.invalid/private-resource)，已读取父消息和两条回复 | Owner 派给 WEB-ART 的低保真预演；明确不负责 Godot 接线，不是给 GAME-I 自动追加正式制作 |
| 试验交付 | [PR #158](https://github.com/kingwangking/ai-adult-game/pull/158)，OPEN，head `e13376275f55f541bb257e57fb249bcefda0046e`；已读 PR、Issue 交付说明及该版 R1-STORYBOARD.md | WEB-ART 报告 R1/R2/R3 可审，Owner 选型待决；本会话未实际播放两份 HTML，也未独立验证其声音/节奏 |
| 试验差异 | B 为家外先可控→主动进门→O01→返回；C 仅增加可调整/可独立 Skip 的短序幕；O01 同一四人/事件结果 | 3.0s/8.0s 首控及 28.5s/33.5s 时长为预演设定，不是游戏或玩家测量 |
| 程序复用资产 | 冻结程序 `3e9191d8260c1afc37c4c07860824e50e4394a31`，候选文档合并后 `bdb3306c9e8b62e2ce2266c18daa81afa00cee27` | 源码/原生媒体/恢复/替换/出包能力可继续审查复用，不据此宣布最新整款设计已适配 |

计划变更：设计/源码核对 N1 已记录，本轮转入 N2 修复和 N3 验证；X1 为可选项；程序共性能力主线持续推进，试验只影响与其有真实依赖的内容/接口。旧 M0–M7 及下方测试记录保留历史与复用价值，不再用其测试计数或旧路线完成率代替全书设计覆盖。

补录先前已存在的技术证据：`D:/Dev/Repos/_verification/gv001-full-20261103-run07/program-ready-result.json` 及 `D:/Dev/Repos/_verification/gv001-independent-review-3e9191d8-20261103/compact.json`；本轮已回读独立审查摘要，记录同源 All 69/69、正常 Save writer 22/0 + fresh reader 19/0、包内 20/20。结论仍为技术流水线通过、最终完整 GUI 未验证；既有有界 GUI 不等于 GV-AT-01–09 或 Owner 内容验收。本次没有重新执行这些测试，下方较早的“待第七轮”是历史时点记录。

当前待闭合：最新源码冻结后的全链路验证与适当实机证据。正式编排、艺术和玩家体验另行验收；可选 X1 不构成本包完成依赖。

## 执行基线与授权（以下为纠偏前实施记录）

Owner在规划后授权：“按这个规划开始执行，程序部分先用旧资产并行完成，做好编排和美术替换接口，持续验证到程序准备完成。”I根集成者负责共享核心；B媒体、C开篇交互、D设置消费者、E流水线四个子Agent已ACK各自写区并实际交付，不涉及Slack派单/新会话/自动化。

原#144工作树`D:/Dev/Repos/_campaign-worktrees/ai-game/local-valley-integration`及Owner main保持原状。新实现位于`D:/Dev/Repos/_campaign-worktrees/ai-game/gv001-program-ready`，分支`codex/gv001-program-ready-20261103`；规划源`a11273853d5cb16a779558b071ec6894157884d0`正常合并main `e0b2aedaae7a75e91ed1c3029e98159c2d76e516`后为`305571f515370fedafc1db9f31068167afe58376`。累计已提交至7fa14c63554379eabf809f215dd646a6e4b82537；后续原生验证修复将统一提交并进行第七轮完整冻结。下述专项证据为明确隔离快照，不等于最终同源包验收。原project.godot、39个UID和私有文件不纳入；两个旧实验进程未操作。

main新增GV-001文档记录的图指纹`0e0ef4cb…`与本会话用户附件`20f593…`不同，已显式提示，未将其冒称同一字节。程序目标依Owner明确的RPG→触发→多模态→返回世界及已批准CH1–10；未生产/批准新艺术。

## 实际实现与专项证据

| 阶段 | 当前证据及范围 |
|---|---|
| M0 | 工具实际可运行：Godot4.7.2、FFmpeg/FFprobe9.0.2含Theora/Vorbis、现有4.7.2 Windows Debug模板；测试均外部冻结副本/隔离profile |
| M1 | 原生Resource绑定及媒体Resource；O02/O06两个真实消费者各technical/replacement edition；Host结果继续受catalog控制 |
| M2 | 正常开篇入口与试装开关解耦，保留legacy兼容；CH10走路踢瓶→拨叶→拾取→三项检查→收好→回房处理脚趾→保存收束；最新专项35/0；源码原生GUI已完整保存→退出→fresh Continue，最终同源包待统一验 |
| M3 | 原生视频、字幕/低动态/静音、失败watchdog与清理；视频专项26/0并经D独立复核；O02/O06设置与稳定拍60/0，既有舞台92/0；实际设置菜单24/0，偏好writer2/0+新进程reader7/0 |
| M4 | 原runner增加Retained/Opening/All；统一冻结→合成fixture→套件→正常Save进程→既有builder→包内回归，脚本解析和自测通过；第六轮All69/69通过，原生专项工具修复后等待第七轮完整调用 |
| M5 | 新Save可选表现检查点、写失败回滚、未知版本安全起点、只读回放；根早期外部快照binding37/0、writer3/0+新进程reader7/0、原NPS smoke22/0，均exit0 |
| M6 | 全链路包、真实Windows GUI/声音与20次混合稳定性检查未闭合 |
| M7 | D正在独立审查I/C/E，B已提出根共享区缺陷并修复；完整定稿diff及全部阻断项尚待最终复核 |

根专项证据：`D:/Dev/Repos/_verification/gv001-program-ready-20261103/checks.json`与同目录日志；视频/设置专项由各外部快照记录，最终完整流水线将统一冻结并重验。独立D设置快照为`D:/Dev/Repos/_verification/gv001-settings-reduced-motion-20261103/rpg-godot`。以上为技术/进程证据，不是实机或正式艺术验收。

## 实质修复与设计取舍

- 初次冷导入发现CH10子类常量/方法命名冲突及Bridge类型推断错误，已修复并重导入；不继承失败前PASS。
- 准备超时用例最初误用未登记的debug catalog事件，改为批准事件后才验证到实际异步超时。
- malformed Host activation之前可能触发Dictionary类型异常；现在fail closed、保留原档，binding负例覆盖。表现快照有深度/字节/纯值约束。
- CH10保存失败曾留下内存已收束状态；现事务回滚Campaign/GameData/Player/NPS数据，旧盘字节保留、允许重试。返回房间强制stowed，不能越过必要检查。
- B视频初版可提前Continue且缺解码进度watchdog，暂停切低动态后恢复可能停播。D独立指出后B修复；D复跑26/0闭合。坏Ogg解码错误日志是预期负例，不当成成功完成。
- E流水线初版Home marker遗漏phase导致假失败，现精确匹配实际输出；删除无实际执行意义的writer/read自测计数。Retained和正常Save子进程显式legacy，防环境污染。
- 两个真实消费者为overlay，返回策略明确preserve_world，不虚构未使用返回标记。确需换点才声明marker；缺标记保持合法位置并提示。
- 视频合成fixture为3秒320×180@24fps Theora+48kHz单声道Vorbis；Ogg serial/CRC规范化后重复SHA为`3755d88e9899b2fbd391f5145d277c66156fe7bf16df80bb2db13dcd4e646536`。只在冻结副本生成，不入Git、不作正式艺术。
- 退出时既有ObjectDB/Resource诊断需随完整包记录；专项不等于warning-free，20次检查须验证无新增节点/活动音轨增长。

## Convergence（历史实施时点，当前结论见顶部）

| Done | 状态 |
|---|---|
| D01 功能可运行 | 实现/专项已交，完整路线与最终包待验 |
| D02 替换可重复 | 两个真实绑定已消费，最终包替换/恢复待验 |
| D03 故障/兼容可恢复 | 专项通过，完整保留套件及CH10新进程待闭合 |
| D04 可重建交付 | 工具已实现，完整冻结调用待跑 |
| D05 实机技术 | NOT_VERIFIED |
| D06 可审可交接 | 示例已落档，最终独立Review未完成 |

正式艺术/演出编排与Owner最终体验为`UPSTREAM_PENDING`，不作为程序缺项的替代解释。当前未合并main、未发布。

## 完整流水线首轮与修复记录

`b62445109429f0e3219ac70a6bf6066a0e237367`以clean源运行统一入口，外部输出`D:/Dev/Repos/_verification/gv001-full-20261103-run01`。前置/冻结/合成媒体重复Hash通过；在Retained回归阶段按FAIL退出1，未进入builder，未产生成功验收包。51项已选结果为failed=9（包含被失败writer阻止的reader）；不是“全部程序通过”。原始summary和完整日志保留。

- 4个旧Stage用例缺被强制读取的ignored旧素材：Li/Wind/Return Home及Caixia试制几何；已找到既有成功私有包的8项精确输入，正在组装validation-only白名单profile。不能跳过断言或伪造Hash，也不把旧素材提交Git。
- World-flow背包输入两个physics帧未等idle路由，C已改为最多4个process帧等待真实页打开，外部303/0。
- Exploration未登记三个同地理开篇场景变体；C增加精确scene→canonical/source范围登记，canonical唯一性与所有场景覆盖仍强制，外部390/0。
- W4旧练习卡布局测试及R4练习writer资源边界采样待修复/复核。失败归因依据实际值，不用“旧问题”跳过。

独立D在b624发现4项损坏存档缺陷，70d840e8修复后独立复核原类型/容器异常、版本转换、观察位绕过及数值fallback均关闭，外部binding55/0。D继续用旧Mist Ferry consumer发现空mandatory receipt仍可结算25XP；a4c6dfce在Ledger解析前验证完整稳定收据，新增空收据/错activation拒绝且合法真实交互仍一次结算。根外部`gv001-receipt-repair-20261103`为binding58/0，其余恢复3+7/0、smoke22/0、设置64/0、舞台92/0；最终独立probe复核中。

独立B在70d840e8复核设置/Stage新恢复守卫、媒体角色拒绝和O02真实音频/字幕用例入套件，外部64/0、55/0、77/0，均exit0，未发现新阻断。根随后把replacement从同Texture换字幕/色调改为真实不同旧Texture输入，最终候选须重验该增量。

Windows探索性GUI已用新隔离profile启动、正常NewGame到CH1、实际Escape暂停/返回。它仅为工作快照，不是最终同源包验收。Computer Use窗口捕获两次超时、鼠标几何不可用；系统截图helper加入进程DPI-aware调用后可正确取图（只在外部副本，不改系统Skill）。Owner已明确批准沿用项目现有scripts/r2r/send-game-key.ps1，只向本轮新启动并核对的窗口发送有界按键。实际已用原有capture-game-window.ps1核对该窗口并记录正常移动和交互；不操作两个旧实验进程。完整实机/声音/包验证仍NOT_VERIFIED。


第二轮前修复已收敛：D练习卡测试改为真实Valley消费者的collapsed/pressed-expanded布局压力样例，根再补re-collapse后Start/Settings仍可见及bounds；原Settings断言未删，合成pressed不冒充OS输入。E的资源恢复测试在Host完成信号边界采样，writer166/0+新进程reader10/0；等待后的Save-vs-live仍精确核对。C独立复核信号顺序及样例范围。8项旧Stage输入从成功旧私有包按白名单核验装配，不删素材断言；3项开篇输入修正为冻结并随ZIP携带，相对包路径读取，source→frozen→extracted hashes/bytes smoke通过。B新增现有视频runner的opt-in manual模式，默认26/0不变，manual只报告实际状态/音频meter，不自动PASS。D正在独立复核这些新工具/手验入口。


## 第五轮冻结前修复（2026-11-03）

前四轮完整调用均保留失败日志，均未越过失败门禁进入出包：run02为68项failed=2（修习章节元数据、持久低动态偏好影响旧音频断言）；run03为dirty source的68项failed=3（另见Caixia浮点边界）；run04为clean 04365295的68项failed=2（修习章节与Caixia边界）。路径为D:/Dev/Repos/_verification/gv001-full-20261103-run01至run04；不得把run03冒称clean 5a14b19f证据。

- 修习场景实际覆盖CH0005–CH0009；恢复脚本相同章节元数据，CH0010继续独立Scene，专项76/0。旧音频runner只在自身RAM隔离normal-motion并恢复原偏好，不写磁盘，77/0。
- Caixia布局实测y=127.999984741，仅两个128.0断言改is_equal_approx；宽度、边界、内容及动画断言保留，外部264/0。不是放宽实际布局。
- 实机探索揭示真实home进入的是frm_opening_family.tscn，旧绑定专项未覆盖此消费者。现Family接入同一媒体、低动态和稳定cue，拍顺序/台词不改；cue语义ID随原行移动。真实World决定home/legacy Scene，与美术试装开关解耦。
- 新增opening-family-technical/replacement.tres，使用稳定stage_id opening_family；Bridge不再覆盖Resource.stages，常规换局部Scene可真实生效。绑定63/0、home71/0、training76/0；最新Bridge和两Resource一致Hash下Family冷导入exit0、375/0，含artflag0/1真实home选择。证据D:/Dev/Repos/_verification/gv001-opening-family-nps-20261103-run05。
- Family runner加入Opening/All与包内suite。实际私有图仍按用途/年龄读取；没有某张可选图时清晰程序占位，不混用别的角色时点。
- 现有私有图加载器在导出模式读取exe旁raw PNG；builder现在只拷贝Git已跟踪local/art_trials平面7项PNG，并核对sourceManifest bytes/SHA和ZIP解压精确集合。未递归装配ignored私人文件。7/7 sidecar smoke通过，证据D:/Dev/Repos/_verification/gv001-repository-art-sidecars-zip-smoke-20261103。

M6/M7仍待第五轮完整冻结、最终同源包GUI/声音和精确HEAD独立Review；此处不宣称PROGRAM_READY。


## 第六轮完整源回归与实机发现

第五轮在cold import阶段因独立Review要求显式7项sidecar白名单主动终止，仅停止本轮已核对的进程树；`gv001-full-20261103-run05/superseded.json`记录事实，不能算PASS。白名单在clean `7fa14c63554379eabf809f215dd646a6e4b82537`提交；独立D精确HEAD复核无阻断发现。

第六轮`D:/Dev/Repos/_verification/gv001-full-20261103-run06`完整冷导入及All套件 **69/69 PASS，failed=0，69项退出码均捕获**。bound-soak实际20次：completed=20、aborted=5、skipped=15、readonly_replays=15、failed=0，nodes 8→max21→8，active_audio 0→max1→0；静态内存51,596,071–52,439,567 bytes，结束51,602,803。帧采样64，interval214–134347μs，process39–142656μs，属于headless工程条件，不是实机FPS验收。代表用例和精确退出码见外部`gv001-run06-review-summary-20261103.md`。

统一流程在normal-save-process启动前失败：CLI的`-SourceTreeDirty False`不能绑定PowerShell `[bool]` 参数，因此writer/reader未启动，builder/包回归NOT_RUN。修复两个工具的参数到受限True/False输入和独立内部bool，保留原Save断言；隔离复现writer20/0、fresh reader19/0均exit0，metadata Source.Dirty为JSON Boolean。该修复快照明确dirty，不冒称clean 7fa。

原生窗口探索已用Owner批准的既有按键脚本正常走完NewGame→家庭演出→青牛镇→竹坡→岩壁休息/续爬→绳索休息/续爬→入门交互→神手谷练习/检查/CH9恢复→CH10踢瓶/拨叶。第十章拾取面板实机出现只有背景无按钮/文字的缺陷，已阻断D01/D05并进入修复；头部状态专项未覆盖可见布局。源码04365295、正常键盘输入、截图和失败范围收录`D:/Dev/Repos/_verification/gv001-gui-rehearsal-20261103/rehearsal-result.json`。仅关闭该轮PID81304，旧PID10708/43392的原启动时间仍不变。


## 最终统一冻结前的原生修复验证

- 标准Godot4.7.2导出模板使用既有`StandardGodot`/`StandardProfile`安装；Mono预备export虽exit0却含.NET工程错误，保留失败诊断。新export专用门禁拒绝该情形；仅按M6范围显式记录既有2 ObjectDB/1resource的精确配对关闭诊断，其余ERROR和parser仍失败。7项门禁自测及源/包receipt类型核对通过。
- 原生官方模板不支持`--scene`，预备手验因此退出；新增Debug-only有限20case入口，普通标题不受影响，未知/重复/Release拒绝。外部标准引擎主入口binding87/0；未知/重复真实进程均exit2。预备Windows包通过同入口实际Video26/0，不能用源测试替代。
- 预备包normalSave writer原18/2，而同source writer20/0reader19/0。现证据显示creek发现已存，但未提交叔父私有Explore；原测试在62px边界仅剩0.388px且只等1physics。B改准备到合法双半径重叠区、清速度并有界等待真实Actor，新增明确范围断言，保留真实Host目标及内存/盘后记忆断言；source22/0reader19/0，原生包复验待本次新export结果，未提前认定根因关闭。
- CH10两面板修复后C外部35/0：640×360、140%高对比，pickup620×150、observation620×167、完成观察620×214、回房620×149；实际Control鼠标/Space派发及必要写失败仍强制。D独立复核精确三文件，无阻断。
- 根原生源码GUI使用未编辑的真实CH9存档，完成鼠标拾瓶/三检查/收纳、键盘走回房/处理/保存/退出，再新进程普通Continue，明确可见CH10已完成住处；保存字节`bc299128f1b24dced85b2fb1837ef452439cc9933cb5ae6c00470f50ee9b983f`恢复后不变。证据`D:/Dev/Repos/_verification/gv001-bottle-native-fix-20261103/native-fix-result.json`。该源码GUI不等于最终包。
- 根预备包原生视频已见运动测试帧和WASAPI IAudioClient3、48000Hz双声道/10ms输出buffer；播放Master=-17.9dB，鼠标暂停在0.667s后多次采样不动、-200dB；静音后恢复stream1.633→2.633且-200dB，自然结束一次last2.967s。手验重播后顶层控件曾被新Stage遮挡，已给手验panel明确z_index100，最终包必须再验。证据`D:/Dev/Repos/_verification/gv001-video-native-entry-20261103/native-av-result.json`，不是主观配音/配乐品质结论。
- 已补正常开篇5种新Scene的存档地点名称，包括住处三语言；修复实机标题上次地点只显示省略号。验证helper增强前台长按失焦取消、窗口PID/启动时间/句柄及截前截后核对，未引入后台按键或修改旧进程。


## 原生导出数据缺陷闭合与第七轮冻结

中点准备后原生writer仍20 pass/2 fail，且新范围断言、30.8058px距离均通过，故空间假设被排除。B对同一PCK实际探针确认：三叔的source_chapters/timepoint_ids/explore_topics及莫大夫的unavailable_chapters在导出资源中被清空；world_reactions、presence、session和Host距离均正常。Source gate9/0，旧PCK gate3/6，明确是资源导出数据缺陷，不能归因为Save。

这与[上游Godot同版缺陷#124452](https://github.com/godotengine/godot/issues/124452)一致。最小修复将7个导出Packed数组的字面量默认换成同类型构造器：Profile4项、既有DialogueResource2项及DialogueLabel1项；保留默认词和字段类型，不改Host/topic校验、不改变schema、不关全局binary conversion、不加入@tool。仅外部@tool实验作为定位对照，不进入产品源。

新隔离constructor技术包`D:/Dev/Repos/_verification/gv001-profile-constructor-export-20261103-run03`：source tree `0a23519c3ca3cb7b6a804984c4fce09c506591058328f06e6e2f7134588f5d77`，ZIP `30c04439cbd8a57f913e441f730f91524edb29571b13ef8926db881b5feaa302`。源/PCK门禁9/0；全部12个角色topics/reaction和vendor数组逐项一致。原生performance-binding95/0、Save writer22/0、fresh reader19/0均exit0；B与D独立复核闭合该阻断。原生writer保留真实creek Host callback、叔父Explore私忆及实际Save，reader恢复并验证只读回放不改字节。该包source commit仍7fa且dirty=true，不冒称最终clean源；最终第七轮须重新统一生成。

导出门禁现8/8自测，额外覆盖只有ObjectDB增长警告、缺配对无ERROR的情况，防止漏记。最后完整冻结后执行All69项、正常Save跨进程、Windows builder与20项包内回归，任一步失败仍非零退出；最终GUI/内容状态不会由自动化伪报。
