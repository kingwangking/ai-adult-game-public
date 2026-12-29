# RPG 类型级生产引擎完善 — Plan

- Status：`Complete`，版本0.2，2026-11-04；Owner已批准下述固定容量修订。
- [Spec 0.3](Spec.md) · [Implement](Implement.md) · [Documentation](Documentation.md)。
- 本轮授权：Owner已要求从M0持续实施、验证和修复；M0–M5已实施，cdf22425完整流水线与原生技术流程通过，M6/M7收敛完成；原内存超标后，Owner明确批准Spec0.3固定容量例外，重判通过。实际证据见Documentation。
- 文档基线：`acf9f167ab0a23d4bfdd3f666c1ddf1b092bd48b`；程序基线 `e857744d6d0a741e88af11acbb3ff05afd5a8b69`。沿用#161候选，不改变Owner main。

## 1. Current Evidence

本包为Brownfield改造，沿用Spec §0指定的个人库执行模型/协议、平台承载、工程复用及Reference Gate。代码路径除特别说明外均相对 `apps/rpg-godot/`。

| 现状及定位 | 证据状态 | 改动依据 |
|---|---|---|
| tools/content/author-content.gd、rehearse-content.ps1 可生成/校验/演练；完整来源在[旧包记录](../game-i-content-production/Documentation.md) | Observed，旧快照范围见原记录 | 扩展现有入口，避免第二套生成器 |
| scripts/frm/reuse/frm_content_map_profile.gd、frm_content_map.gd 与A/B配置、Scene | Observed | 替换旧表现枚举的耦合；保留身份、Host和物理合同 |
| scripts/nps/performance_score.gd、stages/frm_opening_ch6_9_event.gd 与两份score | Observed | 用不同Scene/轨道组合替代特定角色/构图写死 |
| scripts/frm/frm_opening_training_subset.gd 负责练习输入/阶段和结果请求，实际结果交由Bridge/Host | Observed | B2采用已批准练习，不新设战斗或奖励 |
| addons/dialogue_manager/plugin.cfg 为3.10.1，含编辑/测试/翻译支持 | Observed | 先复用，不重做对话编辑器 |
| tools/test/run-program-ready.ps1 已冻结源码/素材、测试、导出和复验 | Observed | R10以现有本地流水线承载；CI是后续可选适配 |
| 新内容升级兼容、任意新布局/演出、独立操作效率 | Unknown | 不能继承旧fixture PASS，必须本包实测 |

2026-11-04只读环境预检：当前工作站Godot console返回 `4.7.2.stable.official.ed1daf0bf`；旧素材根和export模板目录存在；ffmpeg/ffprobe可定位。这不是所有成员Hash或模板内容已验证。具体路径及重新检查方法见Implement。个人环境索引为高易变信息；未调用模型服务、未检查或输出凭据。

## 2. Target Solution / 一个连贯实施方案

选择 **扩展现有资源合同和局部消费者，建立批次级校验，再把相同操作接到Godot编辑入口**。一个工作包贯穿生成→预检→制作→预览→兼容→交付；内部步骤不拆成审批队列。

### 2.1 明确的接口决策

1. **内容批次**：在现有 `content/production/` 下保存小型Resource清单，包含batch_id、schema_version、用途/来源、入口场景、显式根资源、相关旧版本。它只列依赖根，不复制Host事实和所有资产属性；资源元数据/既有manifest继续拥有Hash和媒体属性。预检输出JSON回执，不新增任务数据库。
2. **关联验证**：从根资源做有界图遍历；已访问集合处理合法循环。输出 `ok/errors/warnings/dependencies`，每项错误含code、resource_path、field、related_id和修复提示。验证Host定义/route/map/Stage/edition与到达标记，不执行游戏动作。对不能静态证明的局部Scene行为给出需运行检查项，不假称完全验证。
3. **Scene检查**：优先PackedScene状态与Resource属性读取，避免预检执行任意游戏逻辑；确需实例化的已有合同在隔离Godot子进程中执行，并受超时、退出码及日志检查。合法A↔B环只遍历一次；缺失边与重复ID是错误，双向边不是错误。
4. **地图表现**：为profile增加可选PackedScene表现入口，由局部Scene承载旧素材/背景/地标。字段缺省走原5种表现适配器；新内容不再加旧枚举。暂保留1024×576既有世界合同，不把R03解释成无限地图或全局视口改变；实体组合通过已有碰撞/目标/Transfer及有限玩法绑定完成。
5. **玩法组合**：先提取CH6–9练习中可重用的“条件读取→交互阶段→请求已批准事件→反馈”接口。参数绑定现有Host事件与有限操作类型，禁止脚本函数字符串、任意状态写入或数据定义奖励。原关卡保持map/event身份。第二消费者是隔离技术练习Scene，使用独立测试存档和显式技术合同；不能冒充新主线内容。
6. **演出组合**：新增可选局部composition Scene，将角色/视觉槽、Camera2D/动画、声音/字幕绑定在Stage内部。Conductor继续只管生命周期。旧score字段默认保留；两个现有事件逐个接入后才考虑退役旧绘制分支，不一次重写所有Stage。
7. **文本绑定**：沿用项目翻译/Dialogue Manager能力，给新增内容稳定text_id；正文作为旧内容兼容回退。配音可按text_id/语言关联已有媒体合同，源文本摘要变化标记待复核，不自动认定旧音频仍正确。测试第二语言用明确合成文本，不生产正式翻译。
8. **兼容差异**：批次版本比较报告ID/Scene路径/edition/stage/cue/文本及资源变化。纯表现改变不触及Host；cue/edition不兼容遵循现有重播/安全退出；地图迁移采用受审显式路径/arrival映射。未知映射保留旧档并拒绝该继续入口，不猜测地点，不清档。
9. **制作入口**：优先小型Godot EditorPlugin dock，选择批次/资源、调用共享校验、打开现有编辑视图、启动隔离预览、跳转错误位置。复杂对话仍用已有Dialogue Manager；不制作时间轴编辑器或另一个桌面程序。CLI与UI校验结果必须一致。
10. **交付**：扩展现有regression suite登记新增runner，既有program-ready入口增加批次预检/报告归档。默认本地自动化，无新服务。导出profile显式排除技术fixture与工具入口进入正式内容；技术包明确标识。

这些是目标设计，不是已存在的API。具体新增类名可在首次实现中选取；一旦测试/文档对外引用，变更需同步，不能用“名字尚未定”跳过功能。

### 2.2 参考取舍

Spec §2.2列出原始资料。采用Solarus的地图属性/实体编辑理念、Flare的有限机制组合、Inky的即时反馈、Yarn的内容与呈现分离、Ren’Py的检查/诊断入口；全部映射到Godot Resource/PackedScene/Node/AnimationPlayer/EditorPlugin。直接消费现有Dialogue Manager与脚本优先于引入外部框架。暂不建设任意脚本DSL、通用编辑器、依赖服务器、增量构建缓存或新的CI平台。依赖图先服务错误定位与影响提示，不冒进自动跳过回归。

## 3. Ownership / 写区与依赖

默认一个GAME-I实施者串行整合，无自动创建Agent树。独立Review在实施冻结后由不同上下文/已有Reviewer承担；若需委派，先遵守当时授权并明确写区，不因这份表自动启动代理。

| 写区 | 主要文件/目录 | 责任及禁止反向依赖 |
|---|---|---|
| 内容工具 | tools/content、tests/nps、资源批次清单 | 读取合同并产回执；不拥有Canon或实时世界状态 |
| 地图局部 | scripts/frm/reuse、frm_content_map.gd、resources/maps、content/production/maps | profile/表现/目标；只向Host请求 |
| 玩法局部 | frm_opening_training_subset.gd及所需最小复用模块 | 原行为与测试保存，不能自行扩张奖励 |
| 演出局部 | scripts/nps/stages、reuse、scores/媒体与新局部Scene | 角色/镜头/声画生命周期；不回写Save真相 |
| 共享整合（仅GAME-I） | Host/Save、Bridge、Conductor、FRMWorldLevel、StartScreen、player_rpg_ui、project.godot | 必须有明确消费者需求才改；不替上游编排/美术定案 |
| 编辑与交付 | 既有addons能力、新小型dock、tools/test/package | 不直接改第三方插件内部，优先调用公开能力；运行时不依赖编辑插件 |

依赖顺序：M0基线→M1批次/预检→M2地图→M3玩法→M4演出/文本→M5跨版本/编辑交付→M6三批次验收→M7收敛/独立Review。R06兼容策略在M1落档并伴随各迁移验证，不能等M5才发现破坏性写入。

## 4. Milestones / 迁移包

| 阶段 | 目标与需求 | 兼容/隔离与退出条件 | 验证入口 |
|---|---|---|---|
| M0 基线冻结 | 复核工作树、最新规范、输入、现有工具；获取旧档、原行为及性能基线 | 不改运行代码；记录真实源码/输入Hash及预检；已有失败先分类修复，不用其掩盖新回归 | Implement C0–C2；原相关回归/演练；性能采样规则§6 |
| M1 关联预检 | R01/R02/R09基础；新增批次合同、图校验、聚合错误及影响清单 | 原单资源validate保留；新增batch模式无登记副作用；缺目标/arrival/冲突/跨图路由均拒绝，合法环通过 | C3；新增type-content-preflight；旧presentation-routes/content-map保持 |
| M2 地图表达 | R03；A/B独立表现Scene，保留旧renderer适配 | 原CH10与旧地图不变；A/B真实移动、碰撞、Transfer、保存；撤回新profile即可退回原表现 | C3 type-map-composition、content-map/identity；C2 Opening；B1初验 |
| M3 玩法组合 | R04；迁移既有CH6–9练习，隔离第二消费者 | 原练习与第二消费者结果/拒绝行为对比；同一请求仅一条结算路径；旧实现删除须无引用且相应回归通过 | C3 type-gameplay-composition；C2 Opening、frm-story-host定向；B2初验 |
| M4 演出与文本 | R05/R08；assessment与first-layer旧消费者迁移，组合Scene/文本ID/媒体 | event/map结果不变；逐一edition接入；旧文本和Stage适配继续可用，未迁移消费者不受影响 | C3 type-stage-composition/type-text-bindings；旧score/routes；C2 Opening；B3初验 |
| M5 升级与制作 | R06/R07/R09/R10/R11；旧档差异、编辑dock、依赖/诊断及流水线归档 | 存档副本双版本验证；UI调用同一合同；无插件运行时仍可玩；本地命令不依赖CI | C3 type-content-upgrade；C4；编辑器人工操作与CLI结果对照 |
| M6 生产复证 | R12及V01–V11；B1–B3最终不同内容接入，独立操作者 | 工具/机制冻结后再计每批核心差异；源/输入冻结，完整相关验收与包内原生流程通过 | C5最终All+Save+包；同源GUI/性能；独立交接 |
| M7 收敛Review | D01–D06；维护权威入口/兼容说明 | Spec/Plan/实际diff/证据逐项比对；独立Review关闭阻断，修复后受影响验证与最终收敛 | C6文档/差异；Review记录；不自动merge/release |

## 5. 三批次与旧版兼容样本

- **B1**：使用现有 `resources/maps/production/frm/content_map_{a,b}.tres` 与 `content/production/maps/frm/content-map-{a,b}.tscn`；制作两个独立表现Scene，沿用合法旧素材，不再通过art_source_map_id增加分支。最终分别从已冻结模板重新生成，真实E、碰撞、Transfer/arrival、Save→新进程恢复。
- **B2**：第一消费者为 `frm_opening_training_subset.gd` 的CH6–9练习及原formula-assessment/first-layer请求；第二为隔离技术练习Scene，复用相同阶段/条件接口，设置不同已有输入参数。技术事件仅在隔离profile登记；主线事件不重新授权到新地图。验证阶段完成与故事标记是不同事实，失败/重复/回放均不伪造结算。
- **B3**：以 `frm_formula_assessment.tscn` / `frm_first_layer_recovery.tscn` 及现有technical/replacement edition为原消费者；在隔离B1地图配置技术事件副本，构造两种不同角色/镜头/媒体组合和明确的世界返回/跨地图Transfer。原剧情台词仅作旧技术输入，媒体/时点必须合法；不新增正式剧情或奖励。

旧版样本在M0通过基线源码的正常输入/现有验证入口生成，保存到证据目录，不取Owner私人进度。至少包含：世界地图内、合法演出检查点、已完成事件、只读回放后四种存档。M5新增六种内容差异样本：纯素材/文本、cue删除/改名、Stage重排、edition替换、地图路径/arrival变更、未知版本/缺依赖。读取与运行先用副本；每次前后Hash、结果状态、恢复方式和写入目标记录。未授权破坏性迁移只报告/安全拒绝，不自动设计新产品语义。

## 6. Verification / 可测量门禁

命令完整形式见Implement C0–C6。M1–M5的六个type-* runner已实现并登记到现有run-regressions；实际运行回执见Documentation。M6另登记了生产地图writer/reader。

| 需求 | 主实施阶段 | 最少验证与结果证据 |
|---|---|---|
| R01/R02 | M1 | type-content-preflight；V01/V08负例、合法环、候选文件前后Hash |
| R03 | M2 | type-map-composition、content-map-identity；V02，B1实机 |
| R04 | M3 | type-gameplay-composition；V03，原练习流程与隔离消费者 |
| R05 | M4 | type-stage-composition、Opening suite；V04/V11，原生音视频 |
| R06 | M1策略/M5完整 | type-content-upgrade；V05–V08跨版本/跨进程及原档Hash |
| R07 | M5/M6 | 编辑器打开/定位/预览人工记录，CLI结果对照及独立操作者 |
| R08 | M4 | type-text-bindings；V09源文本变化、缺译、缺音与语言回退 |
| R09 | M1/M5 | 依赖/影响回执，单素材两消费者及无关素材负例；V01/V05/V07 |
| R10 | M5/M6 | run-program-ready含批次检查；全套退出码/标记/包/输入Hash |
| R11 | M0基线/M5/M6 | 诊断字段、20次播放/返回与资源采样、连续GUI流程 |
| R12 | M6 | 三批次工时/改动/返工、独立交接、完整相关门禁 |

**工程性能门禁（不是新产品帧率目标）**：M0在同机、相同Godot/窗口/旧资产/输入路径下做3次相同采样，每次预热后20次播放/返回。记录frame/process P95、峰值内存、最终节点/活动音轨。选用现有soak runner采样；没有所需分位数则先从原始样本计算并记录方法，不能估算。

M0把3次基线最大P95、最大峰值内存和合法返回节点/音轨数写入Documentation，作为**同输入非退化上界**，之后不得为通过而上调。新代码同样采样3次；超界先排查后台干扰并成对重跑基线/候选，仍超界则修复或显式记录预算变更理由，不宣称性能通过。新场景没有可比旧输入时用对应旧能力组合构建可比技术负载；无法建立时报告缺口，不能用少量空场景替代。产品最终帧率与艺术资产预算仍单独验收。

硬门禁：无遗留输入锁/活跃音轨，循环结束资源回到已解释基线，Host不重复写结果，无未解释单调增长或新ERROR。现有精确成对退出诊断单列，不视为新异常豁免；对新增退出诊断必须定位。

**Owner批准的容量例外（Spec0.3）**：仅本轮新增组合内容，headless MEMORY_STATIC上限54,011,792 bytes，Windows上限59,307,125 bytes（原M0分别+1MiB/+0.5MiB）。原基线及原FAIL结果不改写；frame/process P95仍分别为headless 134,328/164,600us、Windows 135,987/208,433us，节点/音轨和错误门禁不变。成对18轮记录可直接按已批准上限核验，无代码/输入变化时不必重复测量。禁止未经后续明确决定继续加宽上限。

最终M6从同一冻结源码/输入运行All（含新增用例）、normal Save、升级矩阵、Windows导出/包内测试和原生流程。GUI覆盖B1–B3及设置、暂停/返回、保存退出Continue；记录技术占位限制。纯文档变化不重复无关运行测试。

## 7. Rollback / 兼容路径退出

本地隔离副本、专用用户目录、证据根与正式注册分离。机制变更按里程碑提交；失败保留源码/输入/日志，不reset他人修改或清理旧工作树。源代码回退使用新修复提交或明确的revert，不force push。

| 变更 | 回退/隔离方式 | 退出旧路径条件 |
|---|---|---|
| 预检/编辑入口 | 原validate/CLI保持，撤回新增入口绑定 | 新旧入口消费同一合同且所有已登记消费者通过 |
| 地图/Stage | 恢复受审旧profile/edition引用；只切换表现，不变Host | 旧引用扫描为空、消费者回归/兼容矩阵通过，才删除该旧分支 |
| 玩法 | 保留原消费者的等价基线，切回旧适配；只启一条写入路径 | 前置/结果/幂等对照与两个实际消费者通过 |
| 存档 | 只操作副本；未知版本拒绝写入；旧档保留 | 不以“代码可revert”代替存档回滚，写入兼容单独证实 |
| 包/输入 | 每次新证据目录，保留上一完整包及输入清单 | 新包通过并获相应接受前不替换既有可用交付 |

## 8. STOP / 决策边界

普通编译失败、测试失败、导入错误、文档漂移按修复循环推进。只有获批产品/架构需实质改变、关键Current事实被证伪、必需真实环境事实无法获得、破坏性迁移/外部兼容超界、新依赖/费用/凭据/披露、验证合理修复后仍无可信路径才升级。独立操作者尚未安排可先做无依赖实现；不能因此把R12删除。

若#161已合并，下一实施先检查main包含关系，在独立后续分支承接；不得继续把已合并PR当交付入口。禁止动Owner main和已有脏捕图脚本；旧PID不可仅凭编号结束，任何新验证进程都须核对路径/启动时间/窗口身份后正常退出。

## 9. Canonical Docs / 交接

随真实变化更新 `docs/development/program-production.md`、`docs/architecture/narrative-performance-system/ProgramReadyIntegration.md`、内容/测试工具README及受影响资源合同；这里只记录任务证据。仅合并引起重要里程碑/优先级/风险变化时更新current-state，不把每次测试复制到全局状态。

独立Review输入四文档、最终diff、冻结输入/包、失败与修复记录；Review不得仅相信实现者摘要。包内结果与Spec D01–D06全部映射，临时兼容路径有退出/保留理由，完成收敛后才交Owner处理合并/发布。
