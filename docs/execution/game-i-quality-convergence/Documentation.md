# 程序高质量工程收敛 — Documentation / 当前差距与证据

工作包导航：[Spec](Spec.md) · [Plan](Plan.md) · [Implement](Implement.md) · [Documentation](Documentation.md) · [执行目录](../README.md)

- Status: IMPLEMENTED / ACCEPTANCE COMPLETE — PROGRAM_QUALITY_CONVERGENCE_READY（本包有界程序能力）；Windows固定容量按Owner明确批准校准，原失败保留；合并/发布决定独立。
- 日期：2026-11-05；身份：本对话 GAME-I / Codex。
- Current milestone：M0–M7完成；程序冻结95249d62747ba6459c5ed5b2f44e0bf0616e39b7；All94/0、包33/0、GUI与U1–U4完成，独立Review无源码阻断；D08按获批上限59726555B通过，其他门槛不变。
- 分支：`codex/game-i-quality-convergence-spec-20261105`；工作树：`D:/Dev/Repos/_campaign-worktrees/ai-game/game-i-quality-convergence`。
- 交付：[PR #171](https://github.com/kingwangking/ai-adult-game/pull/171)；完整规划提交 `9e50a62d4025cf16acd66c7ba9ef87ecc2589038`，最终程序源码冻结95249d62；获批预算与当前验收结论见§8。
- 输入main：`9f2be49f945f8e95f18f9018de09b698d9f45a6e`；Owner主checkout仍保留 `main@04cdb85102cb9ccca1ce65971445790f53cbe4ab`，本任务未切换/覆盖。

## 1. 实际核对与权威

Owner本次要求“#169已经完成，对比当前程序部分的状态和治理目标的差距，形成完整spec执行规划”。GitHub实读 #169 closed/merged，merge `9f2be49f`；本地fetch后的origin/main一致。#167实读Open/Draft、未合并，HEAD `e2617a5a046ebc255a1e15d48a64e51c0e70ee62`，base `dea9752abc73706995200b4088668146028832f7`；GitHub的merge_commit_sha在未合并时是候选合并对象，**不作为已合并证据**。#168正文明确Owner拒收/G1_QUALITY_FAIL/G2_HOLD/NO_DOWNSTREAM_ART_GO。

沿个人资产AGENTS→ASSETS→项目绑定→software-engineering执行模型读取协议与四模板；工程复用Skill、Reference Gate及Functional Campaign用于限定方案/复用/内部阶段，不构造额外调度平台或自动派Agent。采用 #169 已实读并版本固定的成熟参考，不把聊天理念和外部成熟项目当成本工程运行事实。

主干源码定位包括：home/town、FRMOpeningMapSpace、FRMWorldLevel、FRMContentMap/Profile、私有加载器、ContentProductionBatch、预检/兼容/工作台README、回归/出包/测量脚本。纯规划没有启动Godot、生成正式资产、重跑92项或更新任何运行PASS。

## 2. 当前程序与目标差距

本表是本次main审查结果；#167仅注明候选补充，来源从[初次质量评估](../game-i-engineering-quality/Documentation.md)与[类型级原验收](../game-i-type-production-engine/Documentation.md)进入。文件行号是 `main@9f2be49f` 定位线索，不能当后续版本恒定接口。

| 差距 / 六维 | 当前实物和已具备能力 | 与治理目标的实际差距 | 责任/本包出口 |
| --- | --- | --- | --- |
| G01 来源绑定 / Q2 Q3 | `frm_opening_home.gd:10–21` 固定yard/player/walk的文件、Hash、尺寸、动画/帧规格；map-space已有脚点和几何 | 换素材仍要改L脚本；固定校验会把另一合法规格挡在外面；空间资源化未覆盖来源 | GAME-I；R01/R02→M1/D02，两消费者和两版真实输入 |
| G02 重复素材装配 / Q2 Q5 | `frm_opening_town.gd:9–15`固定路径/Hash/Frames/四向动画，自己做SHA/atlas/安装/恢复；home另有加载/重绑 | 两处存在可提取共同合同，路径语义不同；不能为“统一”破坏私有外部根与res缓存绑定关系 | GAME-I；M1先显式迁移，再M4清理/失败矩阵 |
| G03 World职责集中 / Q2 | `frm_world_level.gd`4966行；`_build_map:1141`按map分支，`_build_village:1243/_build_town:1254`写目标/route；`_configure_player:2964`、`_refresh_hud:4030`、`_objective_copy:4729`混合运行和历史内容 | 行数并非缺陷本身；内容装配和机制紧连造成新增内容容易动共享脚本，局部HUD还会反复隐藏旧覆盖 | GAME-I；R03/M2两处真实装配迁移，保留后段故事范围，不机械拆类 |
| G04 有界配置能力 / Q3 | FRMContentMap/Profile已能新技术地图、presentation_scene、碰撞/目标/双向Transfer；batch/score/edition/组合/练习/文本工具已存在 | 不应再“补一个新通用引擎”；问题是旧真实消费者未完整消费这些边界，预测变化的L成本被遗漏 | GAME-I；R04/M5冻结后U1–U3 K=L=0，首轮机制成本单计 |
| G05 入口与多媒体 / Q1 Q3 | main有 #161 类型能力；#167另补正常新游戏/N0/组合演出/可见移动/Save和视频序列、继承地点 | #167未合并；不能据候选把main说成完整PLAY-01，也不能再实现一套相同功能 | GAME-I+Owner原PR决定；M0定依赖、M6同源验证，不以等待阻塞无依赖工作 |
| G06 工具覆盖 / Q4 Q5 | 现有clone/validate-batch/compare/snapshot/preview、dock错误字段与依赖图；脚本可参数化 | 新来源绑定尚未进入同一依赖/快照/兼容合同；操作人员仍需知道源码里的来源常量 | GAME-I；R05/M3两类输入、故障定位、双入口一致 |
| G07 版本与恢复 / Q1 Q5 | 既有Host一次结算、Replay只读、Save副本迁移、旧版本快照和edition策略 | 新输入迁移须覆盖旧.tres默认、未知来源版本、帧/图不一致、路径变更和缺依赖；旧通过不自动覆盖新代码 | GAME-I；R06/M4 V01–V06及原档Hash |
| G08 验证触发与来源 / Q5 | run-regressions/run-program-ready/measure-production已存在；main无根`.github/workflows`，Godot子树的release模板不触发仓库CI | 本地自动化可消费，但不能宣称持续云CI；新case/包检查和同源manifest必须同步接入 | GAME-I；R08/M3–M6复用原入口；有意采用本地自动化，CI未启用事实保留 |
| G09 性能与清理 / Q1 Q6 | #161有相同负载成对采样、Owner固定容量预算及20循环清理；#167有局部生命周期证据 | 新素材绑定/新负载没有现行源实证；既有精确2 ObjectDB/1 resource退出诊断未根除，不可扩白名单 | GAME-I；R09/M0/M4/M6固定预算、新绑定循环/对象归属及负载区分 |
| G10 成本与独立使用 / Q4 Q6 | #161三批独立Agent；#167资源替换/核心Hash与脚本elapsed证据 | 主动制作时间、可比前后成本、人类/异机独立使用UNKNOWN；仅scripts Hash会漏scenes/*.gd L变更 | GAME-I；R07/M5双脚本清单/步骤/时间/返工/非作者回执；不得伪造效率 |
| G11 产品完整品质 / Q1 Q6 | GV-001/SRS与获批方向明确，技术旧资产流程能复用 | 正式艺术/首次无攻略理解/完整动态品质尚缺，#168已拒收，不能用工具数字抵消 | 上游/Owner外部验收；接口现在完成，艺术不擅自接入；最终整体品质仍Pending |
| G12 导航事实 / Q4 | #169已建立规则→开发→评估→执行互链；program-production仍有“#161候选”旧开头，修正在#167候选中 | 稳定规范和历史回执不能一直冒充实时状态；新执行包需要明确入口和返回路线 | 本包导航现在补齐；旧生产入口导语随#167整合消除，M7再核查，不另复制全局台账 |

结论：**已有可复用的类型生产骨架，局部配置式生产成立；距离治理目标仍有明确的输入、职责、工具覆盖与证据缺口。** 不给虚构完成率/行业等级。当前六维均不能由某一份旧测试报告整体宣告通过；G11外部产品品质与本包程序Done分别判断。

## 3. 规划覆盖与实施状态

下表及§5的检查数字保留规划交付快照；Owner授权后的运行进度、失败与修复见§7，不以该旧表取代实际状态。

| 需求 | 当前规划覆盖 | 程序实施 / 验收 |
| --- | --- | --- |
| R01/R02 | 来源/空间/Frames权威、原子安装、用途和失败合同；home/town两消费者 | NOT_STARTED；D02 Pending |
| R03 | World两处装配迁移、受限动作、节点顺序与Host/Save不变 | NOT_STARTED；D03 Pending |
| R04/R07 | U1–U3、K/L双清单、成本/非作者使用、机制重新冻结规则 | NOT_STARTED；D06/D07 Pending |
| R05 | 工作台/CLI/preflight/图/快照/预览共用合同及负例 | NOT_STARTED；D04 Pending |
| R06 | 旧默认/edition/地图/未知版本矩阵、副本与原档保护 | NOT_STARTED；D05 Pending |
| R08/R09 | 原验证器、同源冻结/All/包/GUI、固定预算/20次新路径 | NOT_STARTED；D01/D08 Pending |
| R10 | 稳定入口/合同更新、Reference Gate、独立Review和Owner决定分开 | 规划导航可检查；实施D09 Pending |

四文档职责完整：Spec冻结目标/Done/边界；Plan给Current→Target/迁移/兼容/验证/回退；Implement给现成命令与拟新增命令区别、修复循环和恢复；本文件记录事实和未知。详细阶段出口按Plan M0–M7执行。不得把完成本规划标为M0运行基线已通过。

## 4. Reference Gate：本执行方案

比较层次为程序内容生产/集成子系统，不拿成熟游戏的整个引擎和公司流程给本包认证。目标在写方案前沿#169稳定规范声明，复用其2026-11-05实读的一手版本。

| 分类 | 本方案复核 |
| --- | --- |
| Matched | Godot原生Resource/Scene/拥有者依赖；内容与机制分离；字节/类型/用途/身份校验；CDDA式兼容/废弃边界；manifest/工具字段可发现；实际消费者、失败与成本验证均有出口 |
| Intentional Deviation | 不移植WML/MiniYaml/其他引擎，不建设新平台；本轮World只迁两个已有共同变化点；私有素材/艺术/Owner权威不变；采用本地原流水线、不强制云CI；未测人工/长期负载不报效率或整体品质 |
| Unexplained Deviation | 作者对本规划复核未发现未处理项；后续Review新发现必须修订，不能用作者自述盖过源码证据 |
| Missing Fundamental | 本规划未发现漏掉的来源/所有权/版本/失败/恢复/验证/成本基本职责；这不代表源码已经实现，G01–G12仍按上表状态 |
| Gate | 规划可以提交独立审查；不是实施Gate通过、不是独立Review，也不是Owner已接受本方案 |

## 5. 本次文档验证与交付

仅进行四文档/导航/本地路径及锚点、需求到阶段/Done覆盖、参数与已有脚本合同、diff范围检查。未运行游戏或出包；app源码、根AGENTS/COMMON、#167工作树和原进程均不修改。

| 本次检查 | 实际结果 |
| --- | --- |
| 导航/链接 | 12份相关Markdown、212个本地链接、16个片段存在；6个根/角色/开发/生产/执行入口可抵达本包，四文档16条直接互链和返回文档总入口均通过 |
| 运行手册静态检查 | 8个PowerShell代码块解析通过；7处现有脚本调用的文件和具名参数均与当前main声明相符；未执行代码块 |
| case语义复核 | 发现home/town/outcomes不在FOCUSED白名单；已将配方修正为完整Opening，另列可定向的类型用例，不调用不存在的拟新增case |
| 覆盖与边界 | G01–G12→R01–R10→M0–M7→D01–D09/V01–V08有明确出口；#167未合并依赖、原预算、旧档保护、独立操作者/Review及正式艺术边界均显式 |
| 修改范围 | 仅8份文档：四新文件+四导航/状态说明；相对origin/main的apps/rpg-godot、根AGENTS与COMMON零差异，Owner与#167工作树均干净 |
| Git/远端复核 | diff空白检查通过；交付前ls-remote确认main仍9f2be49f、#167仍e2617a5a；未合并/发布 |

检查配方位于本机证据根 `D:/Dev/Repos/_verification/game-i-quality-convergence-planning-20261105` 的 `check-navigation.cjs` 与 `check-runbook.ps1`；它们仅为本次文档审查，不是已安装的产品流水线，也不新增任务状态面。

完整规划提交9e50a62d与#167精确HEAD e2617a5a的 `git merge-tree --write-tree` 退出0、无冲突，预合并tree `de52ebab972af4b265d4b18b1e4d5142864b5339`。仅建立可比合并对象，没有实际整合源码或改动#167；内容仍需未来M0依赖核对与实际同源验证。分支已推送，PR保持Draft，独立Review与Owner决定待办。

### Review 与下一执行点

- 作者规划审查：按Spec→Plan→Implement→Documentation及源码差距回看；独立Review尚未执行。
- 实施验收D01–D09：全部Pending；历史88/92/31/25等不算本任务新结果。
- 下一执行点：M0，先核对最新main/#167和合法输入/预算，随后在原范围持续到M7；不等待新正式美术才治理旧来源接口。
- Owner仍掌握产品/艺术/预算例外、#167取舍、合并与发布；普通阶段和修复不新增请示点。

## 6. Material Decisions / Unknowns / Handoff

### Owner实施授权与M0（2026-11-05）

Owner明确“按#171从M0开始，用旧资产持续验证修复直到程序生产能力验收”。沿原分支/PR实施；main仍9f2be49f，#167仍Draft/e2617a5a。M0程序冻结源1a9f2bca，证据根 `D:/Dev/Repos/_verification/game-i-quality-convergence-20261105/m0`。

现有回归/出包工具SelfTest均PASS；Opening 38/0，全部实际整数退出码、冷导入和有序Save/恢复组通过。`opening-01`保留隔离工程/日志/各专用存档，不取Owner档。Godot实测4.7.2；ffmpeg/ffprobe位于已安装的 `D:/Program Files/FFmpeg/bin`。原有四个Godot进程的PID/创建时间/路径记录在environment.json，均未操作。

相同既有负载各3轮20循环：headless峰值53809788B、frame/process P95最大124525/138328μs；Windows59037201B、113934/139236μs，均低于原批准上界。原精确退出诊断仍见baseline标识，不能因此声称零诊断。原始samples/仪器Hash在metrics-headless-01与metrics-native-01。本次不加宽预算；新绑定负载之后单独验。

M1设计细化：新增最小FRMArtSource/FRMArtFrames输入，保留原PNG Loader；原生SpriteFrames作为不带私有PNG硬引用的atlas配方，运行时所有帧重绑到校验过的同一图像，避免校验A显示B。town源图1536×1024与320×960逻辑帧是不同合同；map-space的fit描述逻辑画布/脚点，不充当原图字节真相。home/town各自保留正常/禁用/缺失回退。

1. #169的历史评估不重写成新事实；本包承接缺口。规范已合并的状态与历史“待审”并列解释，并加最新规划导航。
2. #167候选保留，不因本包main起分支而遗漏已做能力。未合并时允许隔离整合验证，主干落地保留原决定，不能代替Owner合并。
3. 私有输入来源/用途必须实际可获得；town/home路径语义不同，M0冻结后显式迁移。未获准的新艺术、#168候选均不用来填输入缺口。
4. 未知：新实现准确代码/耗时/性能、独立Review、首次真人/异机、新艺术、长周期实际负载与可比前后主动工时。没有证据时保持UNKNOWN；这些不同层次不能互相冒充。
5. 本规划按个人落地协议四文件组织，无第五份任务状态表、后台自动化或新Agent调度。以后实施将本节与各阶段证据填实，稳定知识回到原开发/工具合同；不依赖本次聊天记忆。

## 7. 实施进度与修复回执

| 阶段/Source | 实际结果 | 证据（同一验证根下） |
| --- | --- | --- |
| M1 / 271dc945 | 冷导入与原preflight、新来源/帧负例3/0；原Hash/尺寸/帧来源从home/town脚本迁到Resource；纹理配方不再硬引用私有PNG | m1-focused-01 |
| M2 / 38655e6c | 冷导入、新来源/旧消费者资源替换、village/town两处实际装配、原preflight/map组合5/0；节点/回调保持原合同 | m2-focused-01 |
| M3 / 4d39adc7 | 完整Opening 40项中39通过、1失败：新增quality batch_id用了连字符，违反既有batch ID规则；保留原FAIL | m3-opening-01 |
| M3修复 / f5c96c26 | batch_id改为quality_art_and_world_bindings，来源/装配/升级定向4/0；CLI quality-bindings预检PASS，4份外部字节描述、来源/Frames与Scene依赖/字段错误/兼容快照可读 | m3-focused-02、m3-batch-01 |
| M4配方探针 / 59e7c4bd | 新元数据clone参数被重复维护的旧全局参数白名单拒绝，未写输出；修复为单一ACTION_ARGUMENTS权威，同时保留按action拒绝不适用参数 | m4-recipe-probe-u1-01及01a-source/result.json |
| M4继续 / 1a4d6444 | 新节点空间/脚点预检、Windows尾空格/点路径拒绝、单缓冲Hash+PNG解码、运行时字段/恢复反馈；配方探针复验中 | m4-recipe-probe-u1-02 |

额外局部组件FRMArtSurface/FRMArtActor服务同一Resource来源与Frames的原生Scene组合；没有另造引擎/DSL/编辑器，不持有碰撞、输入或Host写权。预检与运行调用同一个输入校验。新地图演练已参数化为三个不同单元（独立event/map/旧图来源、几何、角色帧/两段Stage），仍只在隔离副本安装技术事件；统计scripts和scenes两处生产脚本Hash，作者自动化与非作者接入分别记录。

该段初次M3回执时，U1–U3、最终Windows/包与预算复验、非作者及独立Review尚未完成。后续状态以本节最新回执为准，不将作者脚本演练记成独立操作者；#167不自动合并到main。

### M4深化、依赖整合与重新冻结

- 旧town原始PNG只复制到本轮隔离副本，Hash为7e0d8b62…e215c0；f5c96c26的原town运行用例实际安装新绑定且退出0、marker通过，见m4-extra-01/result.json，原Owner文件不改。
- verbose退出检查定位既有2 ObjectDB/1 resource到`res://scripts/state_machine/states/state.gd`（GDScript与NativeClass各1），不是新增节点/音轨增长。隔离提取内部StateTimer仍复现，见m4-state-timer-experiment；该实验未移入程序、不改状态机公共契约、不扩白名单。原有限脚本资源退出债务保留。
- 第二次配方探针被预检正确拒绝：嵌套Scene节点未序列化的默认display_rect未被读取；另误用了包含负例story target的旧peer模板。修复SceneContractRead的嵌套默认读取，改用#161已验收的message-only peer模板，原FAIL保留在m4-recipe-probe-u1-02。U1-03通过。
- #167精确e2617a5a以正常merge保留历史，整合提交d5e52d3e；三处冲突仅合并双方预检与验证登记，保留PLAY-01及本包检查。没有改原#167工作树或合入main。126e2371整合定向5/0；2b062ab0原生Scene/来源/装配/升级定向4/0。
- 收敛接口时补上普通原生Scene替换槽，home/town实际消费且不依赖私有图开关；正式资源批准仍未发生。尺寸由Source或Frames单一派生，移除新默认fit中的重复source_size，旧无绑定Resource仍兼容。Frames/space/assembly未知版本均拒绝。
- 两段演出配方最初假设ResourceSaver必写load_steps，实际可省略，原探针失败。改为同一原生author工具的typed append_stage/append_stage_id/append_media，不再手拼序列文本。
- 物理移动/E后返回位置探针最初取点过早；改在Conductor.started捕获真实交接，诊断02曾delta=0。三单元复证又捕获3.27777像素偶发漂移，entry_velocity=196.6667；这是暂停树保存了剩余速度，56d224ae在已有RPG Bridge.started点停止本世界PlayerEntity，不改Host/Save或通用Conductor。原FAIL保留m5-u1-01；修复后U1/U2/U3均通过，160份scripts+scenes生产脚本零改，正常/回看/双向物理Transfer/跨进程读档退出0。
- 最后负例复核补齐unknown space/assembly的运行时拒绝，最终冻结3013e1bb8958ee69a5c99f49648b2bd033db2c5c。M5重新从该源跑三批，m6-package-03从该源完整All/出包；旧m6-package-01/-02标SUPERSEDED并停止核对过的本轮子进程，原四个Mono进程不动，旧结果不冒充最终通过。
- 7ae333ea对M0四份实际world/纯Host合法旧档副本的读/写新副本验证4/0，原Hash不变，见m4-baseline-saves-03。此前把三个缺player_data的NPS专用探针误当完整world样本，检查正确拒绝（m4-baseline-saves-02）；未删除失败或放松完整world条件。NPS检查点/版本升级另沿原有序恢复与type-content-upgrade矩阵验证。

当前这些是作者技术证据，不是最终程序完成、独立Review、首次真人或艺术批准。Source3013e1bb之后如有程序变化，按原Plan修复并复验，不拼接不同候选PASS。

### 最终冻结源生产回执与独立验收（进行中）

冻结源为`3013e1bb8958ee69a5c99f49648b2bd033db2c5c`。同源`m5-u1-03`、`m5-u2-03`、`m5-u3-03`的rehearsal.json均为ok=true；分别13/13/17个生成步骤，journey与独立新进程reader退出0，scripts与scenes下160份生产脚本Hash均未变化。每个单元实际验证移动/E、两张地图双向Transfer、演出正常完成/只读回看、Host事实和跨进程存档。配置制作K=L=0；首次机制开发及上文返工单独记录，不抹去原失败。

这些回执标识为SCRIPTED_AUTHOR_REHEARSAL_NOT_INDEPENDENT_OPERATOR，active_operator_minutes=null。工具耗时逐步骤保留；未采集可比人工前后工时，不报告效率百分比。

Owner已明确允许独立子Agent在隔离副本执行接入与审查。D07由quality_independent_consumer从稳定入口制作第四份不同内容；D09由quality_independent_review只读核查冻结程序、diff与证据，两者尚未给出完成回执。D07首次clone遇到Windows路径长度失败，独立执行者仅在自己的副本调整长路径/缩短路径并保留返工，未改Owner checkout或全局Git配置。

`m6-package-03/program-ready-input-manifest.json`已记录source_commit=3013e1bb…、source_tree_dirty=false；完整流水线运行中。此前两个被替代候选不计最终PASS。最终GUI准备脚本位于m6-gui-03，状态PREPARED_NOT_RUN；性能三轮成对复验未执行。以上Pending不得用历史或中间源结果替代。

### 独立Review驱动修复（重新冻结前）

独立审查发现生产预检只验证素材声明，缺图/错Hash可能通过；以及同尺寸Hash/文件名变化未要求绑定复验。两项均是本包阻断：沿既有PNG Loader抽出只读inspect_png，预检读取/Hash/解码同一缓冲，快照记录observed实测身份，缺输入失败；asset_sources任何差异均要求revalidate_art_bindings，增加缺图/错Hash/尺寸及同尺寸替换负例。CLI的scene参数存在但非PackedScene原先可能静默变null，也改为输出前拒绝。

另纠正D06覆盖：旧U2只改表面却仍引用home-walk帧，不足以证明计划的另一套帧/动画替换；新U2显式引用town-idle原生帧并以实际actor绑定/动画断言验收。脚本内Scene/anchors/batch写入及测试事件/路由安装现在计入步骤与时间，逐文件C0/C1/C2和K/L双脚本账本一并输出，未采集主动人工时间仍UNKNOWN。这些修复要求新冻结源重跑U1–U3及最终All/包，原3013结果保留但不充最终验收。

279b0121再修复同一父文件内多个嵌入Source覆盖快照、同Owner重复ID漏检，以及asset_sources新增/删除策略漏分支：采用原生已保存subresource路径稳定区分，未保存来源提示先保存；来源增删改均要求重验。m7-review-focused-03冷导入/预检/真实生命周期/升级4/0，独立Review确认上述阻断关闭。CLI非PackedScene实际负例退出1且没有输出文件，见m7-review-cli-negative-01。

20次新负载已升级为真实FRMArtSurface/Actor组件对装卸，以及20次交替home/town装配、原sprite恢复、退出。节点/音轨逐次回7/0、world/player失效，表示信号所有者已释放。旧采样数组本身每条保留约916B，已改为流式采样，不靠保留日志的测量器宣称内存稳定。

279的m5-u1/2/3-05均通过，18/18/22步骤；逐文件C0/C1/C2分别10/4/2、10/4/2、13/5/2，160份生产脚本Hash不变、K=L=0。主动工时UNKNOWN。随后Review指出继承的OPENING_WALK_ART_ROOT可能绕过冻结路径；95249d62在整包、Opening回归、演练/作者CLI和测量入口均明确设置/恢复，manifest记录art_source_roots。两个SelfTest通过，最终m6-package-05和m5-u1/2/3-06在该源重跑，并故意给父环境传入无效WALK根验证隔离。

3013的m6-package-03完整94/0、包内33/0、五批预检及出包通过，但因之后的Review修复而被替代；不得作为952验收结果。279的m6-package-04被WALK修复取代，仅停止身份核对过的本轮进程，结果文件因此显示FAIL/子进程-1，同时superseded.json保留原因与进程记录；它不等于一个未解释的游戏失败，也不计最终通过。

### 新生命周期内存归属调查（不改预算）

无留存样本的60轮诊断仍见静态内存阶梯增长，但Objects/Resources/Orphans在首次两地图加载后保持稳定，Nodes/Audio回基线。进一步分离：单纯PackedScene实例化/释放、原生Node2D循环近乎持平；实际旧World（禁用新绑定）、禁用Bridge UI的World、完全不运行项目UI/演出代码的64个原生Button循环均复现相同HashSet容量式阶梯，Button固定命名和自动命名结果一致。证据m7-lifecycle-diagnostic-01/02、m7-lifecycle-isolation-01/02、m7-native-control-capacity-01；这些是诊断副本，不进入程序或混充正式基准。

官方[Godot issue #124439](https://github.com/godotengine/godot/issues/124439)及[上游修复 #124453](https://github.com/godotengine/godot/pull/124453)与现象吻合：4.7.2在无屏幕阅读器支持时会累积accessibility更新队列里的已释放节点ID；它不是安全的固定缓存。实读[4.7.2 SceneTree源码](https://github.com/godotengine/godot/blob/4.7.2-stable/scene/main/scene_tree.cpp)和[Node退出路径](https://github.com/godotengine/godot/blob/4.7.2-stable/scene/main/node.cpp)，与本机二进制版本对应；原始源码/Hash存m7-engine-accessibility-source-01。

正在对M0原程序与当前候选做相同World循环的headless/Windows对照，核查该既有引擎缺陷的实际支持条件及Windows是否清理。此项在归属与影响闭合前保持Pending，不扩大运行时ERROR白名单，不改原性能预算、不升级引擎；正式All/包/GUI/三轮性能仍独立必需。

后续实测已闭合归属：m7-engine-baseline-comparison-01（M0源1a9f2bca）和m7-engine-candidate-comparison-01（95249d62），均使用同一最小World仪器、60轮。headless双方accessibility_supported=false并复现同型增长；Windows双方为Windows/true，首次home/town热载后进入平台：M0第1/59轮81970315/81971455B，候选82234391/82235915B，Object/Resource/Orphan稳定。独立Review确认这是既有headless引擎缺陷，不是新增Art绑定保留，不需预算或Spec例外；仍如实保留真正引擎泄漏及将来回补/引擎升级需另行验证的处置，不称安全缓存或零泄漏。

最终952的m6-new-bindings-native-01另跑真实新增负载：20组组件+20次home/town安装/恢复/退出，exit0、节点/音轨7/0；World首次热载后第1/19轮83052802/83054086B，Resource按home/town交替461/463而不递增，Orphan=0。这是不同于原bound soak的完整World负载，不拿其内存与原Stage负载混算。原固定预算三轮仍待最终独立完成。

### 952最终证据收集中

- m5-u1/2/3-06均通过，source=95249d62、160份生产脚本零变化；18/18/22步骤与逐文件C0/C1/C2、K=L=0已记录，主动人工时间UNKNOWN。
- m6-config-gui-06的U1/U2/U3均以该源各自隔离配置实机打开：不同表面/帧可见，真实Right/E进入Stage，返回后Down可见移动；U1暂停恢复、U2实际点击Skip、U3第一/第二段checkpoint与返回均有截图/Save副本。三进程正常关闭、整数exit0、无unexpected errors。visual-result.json含截图Hash与按键顺序；作者OS操作不等于首次真人理解或美术批准。
- m6-baseline-saves-01在该源读取四份具名M0旧档并写新副本，4/0、原档Hash不变。
- m6-package-05的All已完整94/0，94个退出码均捕获；出包/包内复验仍在进行。父WALK根故意设为无效路径，隔离入口必须使用本轮冻结输入。GUI整包正常流程、固定预算三轮、独立U4与最终Review尚未全部完成，不提前签D08/D09。
- 交付前fetch发现main推进到d33f71443c1c3df1ea4e601ecd5d3601b24f7325，仅#170一份历史美术来源文档、程序零差异；正常同步该文档，不把旧文件索引当新美术批准。Owner checkout仍main@04cdb851，出现一份来源未归属的根目录未跟踪PNG；本任务保全不移动/删除，不能继续称Owner工作树干净。

## 8. 最终验收映射与获批预算回执

以下证据统一基于程序冻结`95249d62747ba6459c5ed5b2f44e0bf0616e39b7`，原始证据根`D:/Dev/Repos/_verification/game-i-quality-convergence-20261105`。后续main同步/交付提交只变文档，`git diff 95249d62 HEAD -- apps/rpg-godot`为零；不将文档HEAD假报为重跑过的程序SHA。

| Done / 要求 | 结果与边界 | 可复核原始证据 |
| --- | --- | --- |
| D01 / R06 R08 R09 | PASS；M0原源/输入/设备/预算与已知退出债务冻结，后续失败/被替代候选保留 | m0/environment.json、opening-01、metrics-*；本节性能对照 |
| D02 / R01 R02 | PASS；home/town真实消费Source/Frames；合法第二版本与普通Scene槽不改生产脚本；失败保持旧sprite | m6-package-05/regressions/logs/type-art-bindings.*、包内同名case；m6-new-bindings-native-01；GUI home/town active日志 |
| D03 / R03 | PASS；village/town装配数据迁出，受限动作/原回调/节点/身份/Save保持；新地图沿原消费者 | All中的type-world-assembly、map身份/组合及旧World矩阵；包内同名case；M5物理双向Transfer |
| D04 / R02 R05 | PASS；实际PNG字节/尺寸/Hash、Frames、嵌入资源身份、字段错误和兼容快照覆盖；CLI与dock共用实现 | 五批content-batches；type-art-bindings正负/内嵌快照；m7-review-cli-negative-01；独立U4一字节坏图拒绝/恢复 |
| D05 / R06 | PASS；旧默认/未知版本/edition、stage、cue、material、missing矩阵与副本迁移；原档保护 | 同源All/包的type-content-upgrade与六种type-upgrade-*；m6-baseline-saves-01四份M0档4/0、原Hash不变 |
| D06 / R04 R07 | PASS；U1/U2/U3各18/18/22步骤、逐文件Hash、160份生产脚本零变、K=L=0；机制首轮与失败另计 | m5-u1/2/3-06/rehearsal.json及journey/reader原日志；m6-config-gui-06三单元可见验证。C文件分类是机器辅助记录，不能换算人工效率 |
| D07 / R07 R10 | PASS（独立Agent、同机）；第四份唯一U4自制内容，正/负/恢复预检、旅程22/0、新进程reader3/0；160生产脚本Hash不变，测试probe单列 | independent-consumer-01/receipt.md、receipt.json及evidence/source-952-u4-01；主动人工分钟UNKNOWN，不是Human/异机/首次玩家验收 |
| D08 / R08 R09 | **PASS（Owner明确批准Windows固定容量校准）**；同源自动化、旧档/正常保存、包、GUI、节点/音轨、帧时和其余原门槛通过 | m6-package-05、m6-gui-05/gui-result.json、m6-new-bindings-native-01、m6-performance-budget-approved-01.json；原m6-performance-budget-result.json的FAIL保留，详细数值见下 |
| D09 / R10 | PASS（治理与独立审查范围）；本包D01–D09完成，Owner合并决定仍独立 | independent-review-01/Review.md；文档/导航/Runbook检查与批准后增量复核见本节末 |

### 独立接入与成本

非作者从onboarding→执行目录→四文档→内容工作台制作唯一`_u4`事件/两张地图/两段Stage，改锚点、碰撞、素材来源、脚点和演出参数。只在副本登记Host事件/路由；测试probe放开variant4单列，不混入K/L生产统计。错PNG由最终预检exit1拒绝，恢复后exit0，实际旅程22/0、fresh reader3/0，存档writer/reader Hash相同；unexpected errors=0，原2 ObjectDB/1 resource及wrong_map故障注入warning单列。原3013预检误放行被独立重现并用952闭合。

步骤、文件、参数/组合/受控登记类别、等待和首次失败/返工均在独立回执；主动制作分钟未计时则UNKNOWN，不报告节时百分比。Windows长路径、EvidenceRoot必须全新、PowerShell版本/JSON后处理错误均保留；下一操作者可复用原入口与修复经验，不依赖作者口头操作。

### 同源整包与Windows实际操作

`m6-package-05/program-ready-result.json`为TECHNICAL_PIPELINE_PASS_GUI_NOT_VERIFIED：Source952、dirty=false，6阶段均PASS；All94/0、退出码94/94；b1/b2/b3/quality-bindings/play01五批预检、正式预设排除测试/技术样本检查、正常Save有序writer/新进程reader、Windows Debug导出、ZIP解压校验与包内33/0全部通过。未把自动化的GUI未验字段改写。

外层调用另有作者driver错误：本轮用了`& run-program-ready.ps1; exit LASTEXITCODE`，而成功的PS脚本不显式exit，残留robocopy的1使外层真实退出1。该1保留在orchestrator-driver-result.json，不改写为0；它出现在六阶段完成之后，不是Godot/导出/回归子进程退出1，也不能据成功marker忽略真正子进程非零。公共README一直使用pwsh -File；本Runbook已统一此调用，由独立Review核查已有完整子进程回执能否保留，不以修正文档冒充重跑整条流水线。

独立Review已核定：完整子阶段、包和GUI的原始退出码/Hash证据可保留，不因作者外层追加命令误报码而重跑All/包；外层1继续如实存在，不宣称顶层driver退出0。修正的公开pwsh -File调用已以SelfTest实际退出0验证，独立Review没有借此接受Windows内存超界。U3两个技术Stage使用相同旧文本/视觉，仅以第一/第二stage_id检查点、实际生命周期证明序列能力，不声称两段画面内容不同。

独立GUI回执`m6-gui-05/gui-result.json`绑定同一ZIP `EA38973A49B5D2187EFF758767B1678E994414128BD9C3C1759E0161EEB0D3EE`：31张截图带Hash，正常/Continue/Skip三个不同进程均真实exit0且无unexpected errors。正常标题→设置静音/140%/高对比→N0 Pause/Resume→home可见移动、门外E拒绝、连续Up在墙前两截图Hash相同→门E家庭六拍Pause/Resume/完成→下一次Enter走既有出发路线到town→可见typed旧角色、下一目标→低动态设置→暂停菜单保存→正常退出→新进程Continue标题地点town、恢复位置并继续Right移动。Continue前后激活账本与偏好Hash相同，无重结算。

Skip用独立用户根，从N0实际点击Skip回home，再物理门E/家庭Skip，返回后Down可见移动；不覆盖正常验收档。一次刚抵门的E被拒，稳定后再E进入，负例截图保留；一次黑帧是随后可见town的正常转场，未冒充永久黑屏修复。作者OS操作不是首次真人理解，旧占位并不代表艺术品质。

### 固定性能门槛：Owner获批校准后通过，原失败保留

同引擎4.7.2、相同原bound soak仪器Hash `326BD4A9…1554DD`、每display三轮/每轮20循环/64样本。节点/活动音轨每轮回9/0，正常/Abort/Skip/只读Replay计数与Host合同通过；精确旧退出诊断不扩白名单。新绑定World负载在前节单列，不混作轻负载。

| 模式/来源 | frame P95最大μs | process P95最大μs | 静态内存峰值B | 原上限B / 结果 |
| --- | ---: | ---: | ---: | --- |
| M0初测 headless | 124525 | 138328 | 53809788 | 54011792 / PASS |
| 952 headless-02 | 84622 | 109602 | 53843324 | 54011792 / PASS |
| M0初测 Windows | 113934 | 139236 | 59037201 | 59307125 / PASS |
| 同条件M0复测 native-m0-paired-01 | 95205 | 115092 | 59429161 | 59307125 / FAIL +122036 |
| 原版M0工具/原输入再核 native-m0-original-wrapper-01 | 90239 | 98456 | 59429241 | 59307125 / FAIL +122116 |
| 952 native-01 | 98026 | 144738 | 59462617 | 59307125 / **FAIL +155492** |

上表最后一列保留批准前原门槛的历史判定。Owner明确批准后的同一952 native-01按新Windows上限59726555B为**PASS，余量263938B**；headless仍按54011792B，余量168468B。两模式帧时与全部生命周期/错误门槛未变。

帧时原门槛仍分别134328/164600与135987/208433μs，两模式均通过。当前native候选比同条件M0峰值仅多33456B；同一M0自身较初测多约391960B，在三轮峰值一致，不是候选源码回归的全部增量。逐样本受阶段采样时间影响并非每点恒定偏移；本结论只按三轮峰值与原始波形，不擅称已定位到具体原生子系统。环境探针记录Windows/OpenGL/NVIDIA1050Ti、DPI120、locale zh_CN、Audio48000Hz、screen_reader_active=0，不能据此声称AccessKit已激活造成增量。

Owner于2026-11-05在本次Codex对话中，对`call_07853bf27b2d40fb8ed70dc33d859a5f`明确答复：**“批准这项明确的 Windows 固定容量校准”**。据此仅将相同bound workload的Windows上限由59307125B校准为59726555B（最多+0.4MiB，整数增量419430B），其余门槛不变；Spec §6同步记录例外来源，不把本次决定推广到其他负载或未来增量。

原严格失败文件`m6-performance-budget-result.json`及旧预算历史保持原样；新增`m6-performance-budget-approved-01.json`绑定Owner答复、原FAIL的Hash、六轮原始样本/stdout/stderr、仪器Hash和实际进程退出回执，结果PASS。审计配方`check-approved-performance-budget.py`从原始64样本重算每轮nearest-rank P95/峰值，核对20循环、Abort/Skip/只读Replay、节点9→9、音轨0→0、精确原退出诊断与无新增错误。此次仅变批准条件，源码/输入/仪器未变，复用已有完整运行证据，没有谎称重新运行游戏。

### Reference Gate与处置

- Matched：Godot Resource/Scene/SpriteFrames/AnimationPlayer；两个真实旧消费者；有限World白名单；实际字节与身份/版本校验；原工具/负例/恢复/独立接入与Review均消费到。
- Intentional Deviation：不造DSL/编辑器/全游戏通用引擎；本轮仅两个旧World装配；本地可复现自动化，未启用云CI；headless 4.7.2上游无障碍队列缺陷明确保留，Windows同条件60轮已验证平台；不把人工工时未知、正式美术/首次真人/长周期生产未知写成已验收。
- Unexplained Deviation：本机原生共同固定差额的具体子系统仍未证实；原上限FAIL如实保留。Owner看过成对实测后明确批准上述有界固定容量校准，当前验收按获批上限通过，不将批准写成根因已定位。headless上游队列缺陷与state.gd退出债务继续按既有边界保留。
- Missing Fundamental：独立源码Review修复项均关闭，当前未发现另一个未处理的职责基本缺口；不代表所有未来机制可零代码或整款游戏完成。

合并顺序仍由Owner决定：候选正常merge保留了#167精确e2617a5a历史，#167原PR取舍未授权自动代办；#171不能绕过其依赖决定，未合并/发布。保全原Owner checkout/未跟踪PNG和四个旧Mono进程；本轮全部GUI已正常退出。独立Review已核D01–D07和D09，未发现源码阻断，接受保留完整子阶段证据而如实保留driver外层1；其批准前D08 FAIL结论作为历史保留，批准后的预算与增量复核另附。本包PROGRAM_QUALITY_CONVERGENCE_READY仅表示约定程序生产能力可交审，不代表正式美术、首次真人理解、整款游戏或main已经验收。

批准前的最终文档复验快照：19份Markdown、229条本地链接、21个片段、6个入口与16条四文档互链全部通过；8个PowerShell代码块解析、7处脚本调用文件与具名参数核对通过（含pwsh -File实际入口）。diff空白检查通过；main d33f7144已正常同步，程序树与952零差异；当时#167实读仍Open/Draft/e2617a5a，#171仍Draft。四个原Mono进程的PID/创建时间/路径与M0一致，本轮无操作。独立操作者核对自身日志后也未归属Owner根目录新PNG，按未知他人输入保全。

原始入口/导航回执已补存：m7-public-cli-selftest-01/result.json及两入口stdout/stderr，用真正独立pwsh -File捕获两个SelfTest退出0、无超时、脚本Hash；navigation-final.json、runbook-final.json可复核上述数字。独立Review已关闭先前只见文字、缺原始SelfTest回执的记录缺口，不将此SelfTest冒充完整流水线重跑。

### 批准后的独立复核与完成回执

quality_independent_review沿原D09授权追加独立增量审查至`independent-review-01/Review.md`，保留批准前FAIL结论。复核419430B预算数学、六轮原始P95/峰值/soak/实际退出、23项证据文件Hash与未变的其他门槛，确认D08按获批上限PASS，D01–D07既有结论不变，无新增阻断；仅改变Owner批准条件，无需重跑runtime，也未运行Godot。D09完成，M0–M7及本包D01–D09有界程序验收全部闭合，可交审。

- 独立Review SHA256：`AE616C97B6B6728341532C0906DF2E1B36CFDD1393B013750A9561DB8CF8F79A`。
- 获批预算回执SHA256：`D1FDD6C218A8B269F5C44417D27C786269DEADF7E1C714A4322F2BCDA601EC96`；审计配方SHA256：`281253EC1A55EEBEFA9B881ECB0C119CFBAEA199504265164333067CD0F35DFB`。原FAIL及全部原始样本未修改。
- 批准后文档复验：19份Markdown、230条本地链接、22个片段、6个入口、16条四文档互链无失败；8个PowerShell代码块与7处脚本调用无失败，回执为`navigation-approved-01.json`、`runbook-approved-01.json`。diff空白检查通过。
- 交付仍沿#171，程序树冻结952、main同步d33、#167依赖e2617a5a；仅四文档记录本次批准/完成。Ready交审不授予合并/发布，也不授予#167依赖取舍或新美术消费。后续获批输入沿现有合同接入，并针对实际输入/行为复验；新机制与不同性能负载另行有界评估。

## 9. 2026-11-07 主线同步与验收入口

按 Owner 当前指令，#171 从 `652ac107cb8362822c4ca6b03e7799977d38e20d` 无冲突合入最新主干 `1a57923350bf6322b56121054198922cb29b2948`，首轮验证提交为 `73835d5d46f86cfb5a96c47b9c8f15e7f10911c3`。#167 的 `e2617a5a046ebc255a1e15d48a64e51c0e70ee62` 已是 #171 的祖先，沿 #171 单路径晋级。最终独立审查通过并满足仓库门禁后，执行者按本次 Owner 授权合并。实际结论与合并版本见 [PR #171](https://github.com/kingwangking/ai-adult-game/pull/171)。

同步保留 #174 的本机 LFS、受控 `.import` 和冷导入、Windows 打包接线，并保留 #171 的质量装配与 PLAY-01 回归入口。#172 的 Art Handoff、忽略规则及主干资源治理完整保留。候选相对最新主干没有新增媒体字节。相对原验证冻结 `95249d62747ba6459c5ed5b2f44e0bf0616e39b7`，运行代码和内容资源没有变化。两个旧纹理的 LFS OID 与原运行字节一致，冷导入生成的设置与旧验证副本逐字节一致。冻结副本保留 `.import` 的原文，换行符规范化后与冷导入设置一致。原性能批准仅沿用相同工作负载，原始失败和审批记录按 §8 保留。

本次原始证据根为 `D:/Dev/Repos/_verification/game-i-171-main-sync-20261107`。`Hydrate/result.json`、`Verify/result.json` 和 `impact.json` 记录本机端点、字节、导入配置与变更范围。`entrypoint-tests.json` 记录受影响的脚本入口检查。首轮 `program-driver.json`、`program-ready.log` 和 `C:/q171-sync-01` 保留回归 93/94 与真实退出 1。失败项是 `frm-world-flow` 对攻击超距即时提示的断言。同一测试在 `D:/q171-focus-01` 单独重跑通过。

首个测试修复冻结在 `fc312b1155405767ea3456e5514f5552425150b4`。测试先派发缓冲的原生 A 键事件，再核对同步反馈，并保留原先的总物理帧等待与后续无伤害、无音效断言。`D:/q171-focus-02` 和第二轮 `D:/q171-sync-02` 的该用例均通过。第二轮的 `opening-home` 记录首控 6511 ms 与停步动画断言失败，`program-driver-02.json` 保留真实退出 1。使用原冷导入副本和独立用户目录直接复演，同 D 盘工程首控 2982 ms，同 C 盘旧验证工程 3111 ms，两者 76/76，见 `opening-direct-comparison.json`。6 秒门槛和运行逻辑保持原样。停步断言保留物理帧上限，在核对动画前让节点完成一次 `_process`。最终复验入口为 `D:/q171-sync-03`、`program-driver-03.json` 与原 PR 的最终 HEAD 独立 Review。
