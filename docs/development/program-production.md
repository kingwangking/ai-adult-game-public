# 程序生产入口

有限类型生产能力已通过 #161 合入 main；具体内容消费仍按 Owner 授权和各自证据验收。职责来自 [GAME-I](../agents/GAME-I.md)；首次工具治理见 [执行记录](../execution/game-i-production-capability/Documentation.md)，事件/地图/演出实操见 [内容生产记录](../execution/game-i-content-production/Documentation.md)。

类型级完善入口：[Spec](../execution/game-i-type-production-engine/Spec.md) · [Plan](../execution/game-i-type-production-engine/Plan.md) · [执行手册](../execution/game-i-type-production-engine/Implement.md) · [状态/证据](../execution/game-i-type-production-engine/Documentation.md)。M0–M5已实施；冻结程序 `cdf22425` 的完整流水线（All 88项、包内27项）及两条Windows实机流程通过。三批独立Agent制作通过，143核心脚本零修改；Owner已批准固定容量增量并核验通过，M0–M7与D01–D06收敛完成，达到本Spec定义的TYPE_PRODUCTION_READY。技术能力不等同正式艺术或发布验收。

新增制作合同与可复制操作见[内容工作台](../../apps/rpg-godot/tools/content/README.md#类型级制作接口)。地图可绑定独立表现Scene；演出可组合角色节点、局部镜头/动画、稳定文本ID及语言/声音；练习组件复用有限阶段并通过既有World请求Host。批次预检、影响图、兼容差异和复制迁移均有现成入口。新机制仍按真实消费者需求扩展程序；新增同类内容不应再增加共享核心分支。

## 按交付选择现有路径

资源本地接收、共享池、Git/LFS版本化与恢复的建设按[本地Assets共享执行包](../execution/local-assets-sharing/Spec.md)及其[真实状态](../execution/local-assets-sharing/Documentation.md)进行；当前规划不替代原素材许可、艺术批准和消费者合同。

| 要生产什么 | 复用入口 | 实际消费者 / 边界 |
|---|---|---|
| 同机制新事件与播放路由 | resources/story/approved_story_events.tres、resources/performances/presentation-routes.tres | Host故事标记与表现路由独立；固定资源由集成者审查登记，不让演出自行决定结果 |
| 新分段镜头内容 | scripts/nps/performance_score.gd、resources/performances/scores | assessment / first-layer-recovery 真实消费；可配cue/文本/构图/已有visual/镜头参数/返回文案，新视觉机制仍需局部Stage扩展 |
| 同事件的新演出版本 | [接入合同](../architecture/narrative-performance-system/ProgramReadyIntegration.md)、apps/rpg-godot/resources/performances | departure / assessment 与 opening-family；保持 Host 结果，替换 edition/Scene/media。新事件须先有批准的结果合同 |
| 同山路的新可交互布局 | resources/maps/frm/frm_opening_bottle_space.tres、scripts/frm/reuse/frm_map_anchor_profile.gd | CH10实际入口、瓶/落叶/交互触发和返程点；消费者独立校验必需锚点、地图身份与边界 |
| 独立新地图与连接 | scenes/levels/frm_content_map.tscn、resources/maps/production/frm | A/B 两个新身份实际消费；配置旧表现源、碰撞、消息/事件目标及双向Transfer；当前限内部技术内容、frm_map_content_*，不能冒用 canonical 地图 |
| 日记与Continue地点名 | presentation registry 的 journal 元数据、map_profile.map_title | 正常菜单回看和读档标题随资源接入，不再新增对应UI分支；Host与当前地图路由仍校验 |
| 同地图的美术空间调整 | apps/rpg-godot/resources/maps/frm、scripts/frm/frm_opening_map_space.gd | home / town 两个消费者；锚点、碰撞与脚点配置，固定世界边界；不是图片自动生成地图 |
| 私有素材加载 | scripts/frm/reuse/frm_private_art_trial_loader.gd | home、opening training、climb、多个 Stage 使用；校验与回退不代替艺术/权利批准 |
| 来源、角色帧与普通Scene替换 | resources/art_bindings、FRMArtSource/FRMArtFrames、opening map-space.presentation_scene | 本轮候选home/town消除来源常量，尺寸单一权威、校验与回退。私有组件仅Debug；原生Scene/Texture/Frames承载后续获批正式资源，不将技术通过当艺术批准 |
| 旧地图装配 | resources/maps/frm/{village,town}-assembly.tres、FRMWorldMapAssembly | 本轮候选两处装配共用受限合同，保留节点/原回调/门禁/Save；同类内容不增加World剧情分支 |
| 素材包加载 | scripts/frm/reuse/frm_private_art_bundle_loader.gd | frm_map_art.gd；另有专用测试，但不能将测试算第二业务消费者 |
| 常规舞台控件 | scripts/nps/reuse/nps_stage_control_factory.gd | mo_transfer_aftermath / return_home；仅已抽取公共控件，不是完整可视编排器 |
| 世界→演出→恢复 | scripts/nps/conductor.gd、frm_campaign_host_bridge.gd | 复用生命周期/输入所有权/返回与检查点；Stage 自己负责媒体轨道冻结清理 |
| 验证与内部交付 | tools/test/run-program-ready.ps1 | 冻结/预检/回归/跨进程Save/Windows包/包内复验；详见工具帮助及接入合同 |
| 内容生成、预检与接入演练 | [内容工作台](../../apps/rpg-godot/tools/content/README.md) | Resource/Scene候选、父源/产物Hash、隔离新事件实操、跨进程读档和共享脚本Hash比较；不自动注册正式内容 |

未带 apps/rpg-godot 前缀的代码路径均相对该目录。工具配置和定向命令见 [工具 README](../../apps/rpg-godot/tools/test/README.md)。复用级别依赖真实消费者和精确证据；后续新艺术、新媒体及新布局应做受影响验证，不能继承旧技术包的艺术验收。

## 制作步骤与交接

制作与复用须按[程序高质量工程标准](program-engineering-quality.md)判断变化应进入配置、组合还是机制扩展；当前差距与证据从该标准进入原Task/Evidence。本页继续提供实际消费者与工具入口。

1. 取得已批准的事件/玩法与资产用途；保留 source/edition/version/Hash，不修改 Host 业务规则来迁就媒体。
2. 从上表真实消费者复制局部 Resource/Scene，变更限定于已声明的内容/空间合同；新能力先写小设计说明。
3. 在隔离副本预览并运行受影响定向检查；检查错误字段、缺资源、取消、恢复与替换。
4. 需要内部交付时运行现有完整流水线，交源码/输入清单/包 Hash 与实际 GUI 证据；技术PASS、艺术验收和发布分别记录。
5. 在原任务记录接入耗时、手动步骤、共享核心改动和返工；未测量标 UNKNOWN，不推算效率提升。

## 已知生产债务与责任

| 优先级 | 事实 / 当前处置 | 责任与后续验证 |
|---|---|---|
| P1 工具移交 | 本轮完成环境变量配置、参数帮助及独立接入说明；绑定146/0，缺输入负例正确失败 | GAME-I；异机与新成员实际接入效率仍未验证，保留历史默认路径兼容 |
| P1 预览操作 | 本轮完成跨根控件焦点环及结束后重播焦点；键盘13项和视频26/0通过，原生窗口复核重播/暂停 | GAME-I；仅手验工具改动，新验证见本轮记录，旧技术包不包含此修复 |
| P2 架构维护 | FRMWorldLevel 约4966行，既有剧情分支仍集中；内容登记已移出Bridge，新增同类内容改受审资源 | GAME-I；新玩法机制/主线前置仍由Host/局部程序处理，不能用资源绕过；下一真实改动继续有界提取 |
| P2 内容规模 | 已有旧消费者与隔离新事件生产闭环，尚无多批异构正式内容及新成员接入效率数据 | GAME-I配合上游；记录实际成本，无需凭测试数宣称类型引擎成熟 |
| P2 稳定性 | 旧runner退出ObjectDB/Resource告警，20次循环回基线不证明长期无泄漏 | GAME-I；下一相关变更定位对象归属，长期样本与退出诊断分开 |
| P2 历史来源 | #143与#161有19个重叠路径，其中4处文本不同；未视为美术批准 | GAME-I维护下游消费回执，WEB-ART维护上游来源；合并前逐项处理，不能任意删除候选 |
| 待验证 | 新成员独立接入、正式素材批次、完整自然试玩和最终性能 | 对应实际生产/验收任务记录；本轮不虚报已完成 |

## PLAY-01 的配置生产消费

本轮获Owner授权用旧资产消费GDD v1.6 / PLAY-01，执行映射、真实程序闭环及配置式生产评估见[执行包](../execution/play01-configurable-production/Documentation.md)。此工作在独立候选分支，不代表正式美术或玩家品质通过。

冻结程序b45160d8已通过源码92项、包内31项和同一Windows包的正常开场/门E/六功能拍/世界可见移动/正常Save→真实退出→新进程Continue；140%字体、高对比及静音字幕可读。可交接输入、坐标与音视频边界见[PLAY-01消费清单](../architecture/narrative-performance-system/ProgramReadyIntegration.md#play-01-旧资产技术消费与上游输入清单)。Draft #167尚待独立Review和Owner决定。

- Title：继承既有StartScreen，在Inspector配置start_scene（PackedScene）与new_game_teaser；旧start_level仍兼容。Continue地点读取继承map_profile或已有世界的Scene继承身份，不为每份新场景增加地点名分支。
- 首次序列：play01_entry.tscn配置stages、presentation_id、map_id、destination（PackedScene）；可选media数组为空或与stages一一对应。已有VideoStage需对应NPSVideoStageMedia，包含来源/哈希/时长/字幕；普通Stage可留null。复用原Conductor，完全不提交Host事件。入口只在New Game消费，Continue直接读取保存世界。
- O01：play01/family-score.tres、family-composition.tscn与technical/replacement edition；稳定cue、文本、镜头、四角色动画、媒体和世界变体通过Resource/Scene编辑。世界路由仍须受审登记。
- 校验：用既有Invoke-ContentAuthor的validate-batch指向res://resources/performances/play01/batch.tres，再用run-regressions的type-play01-normal/type-play01-skip/type-play01-reader检查真实消费。reader需与skip writer同调用有序执行。归档副本必须明确传SourceCommit。

配置式承诺限已实现机制；新交互规则、Canon或新媒体行为仍可能需要有界程序工作。首次入口/预检接口开发与后续零核心资源替换分别记录，不能合称任意游戏都无需编程。

仍存在具体接入债务：旧home的试验原图文件/Hash、固定背向atlas来源在局部脚本中，map_space只负责其空间/脚点配置。沿此旧试验路径换正式源仍需局部适配，后续优先迁入既有资源合同。不能将本轮NPS配置替换和155核心Hash零变化，泛化为整个正式美术接入链已近乎全配置；正式批次、新成员/异机制作效率及长期负载尚待实证。
