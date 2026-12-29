# GV-001 程序侧编排与资源接入

本页描述当前Godot实现；验收状态以[工作包证据](../../execution/gv001-program-readiness/Documentation.md)为准。所有样例均为旧资产技术预览，正式艺术/编排仍待上游交付。

程序质量收敛候选的来源/帧/地图装配输入及状态见[本轮执行证据](../../execution/game-i-quality-convergence/Documentation.md)。`FRMArtSource`仅经营原私有PNG试验，不能用scope字符串授予正式批准；普通获批素材沿原生Scene/Texture2D/SpriteFrames输入，home/town的map-space.presentation_scene与原有内容地图的同名接口均可配置。玩家素材可沿原Player Scene的AnimatedSprite2D/Frames和既有动画状态配置替换，不需将私有Debug路径改成正式加载器。

几何/碰撞、输入、事件路由、Host/Save与表现分离；来源维度由Source、逻辑帧维度由Frames提供，脚点与显示高度属于空间输入。缺图/错Hash/尺寸/atlas/版本有字段与恢复反馈，不先隐藏原角色；PNG Hash与解码使用同一字节缓冲。完整操作从[内容工作台](../../../apps/rpg-godot/tools/content/README.md#来源帧与普通scene替换)进入，实际运行/同源包与正式艺术验收分开。

## 两处实际消费者

`apps/rpg-godot/resources/performances/`中的`departure-technical.tres`与`assessment-technical.tres`分别绑定现有O02离乡、O06公式检查。对应`*-replacement.tres`使用相同event和Host合同，实际将旧SVG衬底换成旧`particles/smoke.png`中性粒子纹理（SHA `1000349d…ee3c32`），同时替换色调及明确的技术字幕。这是有意可辨识的技术输入替换，不是正式纸面美术选择。Debug环境`GV001_EDITION=replacement`选择替换版；普通版本默认technical。不改变必要操作、Canon或奖励。

正常开篇home的O02实际消费者是`frm_opening_family.tscn`，通过`opening-family-technical.tres`和`opening-family-replacement.tres`绑定；上述departure绑定继续服务legacy村庄。Bridge按实际World的Scene选择，和美术开关解耦；Resource中的PackedScene引用不会被Bridge覆盖。Family的稳定cue使用语义ID，不依赖拍的数组序号。

入口是 `resources/performances/presentation-routes.tres` 的受审路由资源；`frm_campaign_host_bridge.gd` 解析 event/map/world-scene 变体后调用 `NPSConductor.begin_bound_catalog_presentation(definition)`。已提交事件调用 `replay_bound_catalog_presentation`，只读回放不写存档。原12条路由和home的特殊表现已迁出Bridge常量表；新同类路由/edition无需改Bridge。Host一次性故事标记登记独立位于 `resources/story/approved_story_events.tres`，运行时使用分离的只读快照；它不是演出资源。必要玩法或Canon变化仍由产品/Host审查。

O07 first-layer-recovery 已有 technical/replacement 两个实际消费版本。它与 assessment 共用 `NPSStageScore` 和现有 Stage，通过 `resources/performances/scores/*.tres` 配置稳定cue、原有文本、构图、镜头参数与返回文案。可生成/预检路径与实操见 [内容工作台](../../../apps/rpg-godot/tools/content/README.md)；新艺术语汇仍使用局部Scene，不将所有媒介塞进通用DSL。

## Resource字段与默认值

已登记的演出版本若缺失、校验失败或 `event_id` 与触发事件不符，Bridge 明确拒绝并保持进度；不静默走旧场景，也不把另一个合法事件当成本次事件。未登记版本的既有旧事件继续使用原场景路径。

地图替换使用 `resources/maps/frm/frm_opening_home_space.tres` / `frm_opening_town_space.tres` 的局部 `FRMOpeningMapSpace`：相应 Scene 读取命名锚点、阻挡、地表显示区域和角色脚点适配。更换同地图的资源不改 Host/Save；旧图文件及来源检查仍由原局部加载器处理。跨地图、缺少必需锚点或非法适配数据回到有效默认输入；地图绘制和实际空间仍需到货后共同验证，不承诺任意整屏图自动生成可走地图。

MapSpace 接入字段（坐标均为地图局部坐标，不是源图像素）：

| 字段 | 消费与拒绝条件 |
|---|---|
| `map_id` / `world_bounds` | 必须匹配所挂 Scene；当前边界固定 `Rect2(0,0,1024,576)`，扩大地图需要局部代码适配 |
| `anchors` | Home 必需 player_start/firewood/enter_home/leave_home；Town 以默认 Resource 的命名键为契约。位置必须有限、在界内且不落入障碍；柴堆锚点须与自身碰撞中心一致 |
| `collision_rects` / `collision_polygons` | 使用对应 OpeningHome / OpeningTown 命名前缀；矩形需正面积且在界内；Town 多边形需有限、可三角化、非退化且不自交；ID 不得跨两类重复 |
| `art_surface_rects` / `art_surface_z_indices` | Home yard_surface 的矩形和层级；层级限 -4096…4096。Town 地表仍由其局部 Scene 控制，并非所有导出字段都被两个消费者读取 |
| `actor_art_fits` | 使用默认资源的角色键和字段，source_size / foot_pivot / alpha_bounds 是源图坐标，display_height 是世界高度；类型、有限值及正尺寸在安装前检查 |

替换步骤：复制对应默认 Resource，保持命名键 → 填入新资产的空间/脚点数据 → 在场景 `map_space` 指向新 Resource → 运行 opening-home / opening-town 正负例与实际地图走位。无效数据整份回退默认；旧图 Hash/尺寸验证继续由原加载器负责，正式换图也需更新获批的局部输入规格。碰撞重建只处理该消费者生成组，不清理 Host/NPS 节点。跨事件、世界尺寸改变及新的媒体能力不是本 Resource 的职责。
交互使用世界实体碰撞层的视线判定；目标自身实体必须通过目标字典显式 `collision_body: NodePath` 关联，且命中对象/RID及锚点一致才允许。普通墙体与人物对话也遵循该门槛，资源不得据此改变事件前置或 Host 结果。

| Resource | 实际合同 |
|---|---|
| `NPSPerformanceDefinition` | `event_id`必须在受控catalog；`edition_id`和`approved_scope_ref`非空；`contract_version=1`；`stage_ids`稳定且唯一，与`stages:Array[PackedScene]`一一对应；可选`media`和`fallback_stages`为空或同长度 |
| 返回/准备/恢复 | `return_policy=preserve_world`默认保持overlay前的合法世界坐标；显式`marker`需合法`return_marker_id`，Bridge找不到标记时保持原位置并提示；`prepare_timeout_seconds=8`，运行时限幅；`resume_at_checkpoints=true` |
| `NPSStageMedia` | `usage_id/revision`非空；`source_scope`只能technical-placeholder或approved-content；可选`edition_caption/accent/texture/sha256`；`texture_role=paper_overlay`仅作非角色纸面衬底，默认none；高对比可省略衬底 |
| `NPSVideoStageMedia` | 继承媒体身份；本地`stream`或`source_path`，原生Theora Ogg；`expected_duration_seconds`、字幕/失败与低动态替代文字、`audio_bus=Master`、`audio_enabled=true`；Hash对实际源文件校验 |

文件来源、许可、角色时点、尺寸/帧率/音轨与DOT清单继续使用上游既有交接记录，不把任意图片当成已批准角色资产。导入后的Texture在PCK中可能重映射，源字节Hash须在冻结输入/出包前验证；包的PCK摘要提供产物一致性。视频实际文件及Hash仍由Stage校验。

## Stage生命周期与检查点

类型级局部组合新增两项可选score绑定：`composition_scene: PackedScene` 与 `text_bindings: NPSStageTextBindings`。缺省仍走原表现。组合Scene以 `NPSStageComposition` 为根，声明role_nodes、cue_roles、camera_path、animation_path和cue_animations；批次预检检查节点类型、角色引用及动画clip，不运行Scene的_ready。运行时挂在Stage专属SubViewport，镜头不影响World Camera，字幕控件保留在原Stage。两个实际消费者为assessment与first-layer-recovery；本轮图像为旧技术占位。

稳定text_id属于内容身份，body是回退文本。source_sha256绑定译文和声音的审核版本；正文变化时旧译文/音频回退，不静默继续播放旧配音。暂停、低动态、Skip、失败返回、结束清理同时作用于局部动画、镜头与声音。Conductor继续只管Stage生命周期，Host继续独占结果。

批次差异会把cue/Stage结构变化标为restart_presentation；集成者必须给不兼容编排使用新的edition_id，旧edition身份不应复用。已提交事件仍以只读方式回放；新艺术/编排版本不能再次结算。未知版本或缺依赖拒绝启动，原档保留。制作命令和局部字段样板见[内容工作台](../../../apps/rpg-godot/tools/content/README.md)。

当前程序补充：Conductor 提供共享“暂停 · Esc”入口及模态继续，Escape 暂停，Escape/Enter 恢复且按键不推进当前剧情。Stage 仍须在 pause_stage/resume_stage 冻结/恢复自己持有的音轨、Tween、视频与时钟；公共层冻结 Stage 的处理和输入，叶子媒体职责不转移到中央媒介 switch。历史 Replay 不执行 authored return marker，始终留在玩家当前世界；正常剧情完成仍按声明返回。

纹理输入可在 NPSStageMedia 声明 `expected_texture_size`；`Vector2i.ZERO` 兼容原有未指定资源，非零时必须双轴正值并匹配导入后的实际 Texture2D 尺寸。paper_overlay 必须存在 texture 依赖。现有 paper/alternative 分别声明 640×360 / 71×60，是旧技术素材的实际尺寸，不是未来艺术画布限制。

实际API在`stage.gd`：`prepare(context, media, checkpoint)`、`play_stage/pause_stage/resume_stage/skip_stage/abort_stage/cleanup_stage`；信号为`ready_for_play/cue_reached/interaction_requested/presentation_finished/stage_failed/presentation_checkpoint`，均关联当前token。Conductor只在Ready后Play，准备超时/媒体失败最多尝试一次已声明fallback，否则留Host事件pending并交还控制。迟到或重复终态回调被丢弃。

Stage内部自行管理Tween、VideoStreamPlayer、音频、字幕和热点。不得向Conductor增加按媒介类型分支。O02/O06通过`apply_presentation_preferences`消费`UserPrefs.reduced_motion=false`默认值；设置变更向`nps_accessibility_stage`广播。视频低动态显示可读替代，普通播放中不能提前用Continue冒充完成；有显式Skip路径。

需要稳定拍恢复时实现`capture_presentation_checkpoint/restore_presentation_checkpoint`并在合法稳定点发`presentation_checkpoint`。现有两消费者保存cue稳定ID；未知cue回合法首拍。Save的可选`nps_presentations={}`保存event/edition/合同版本/stage及纯数据snapshot，兼容旧档缺字段；不保存Node、媒体解码器或任意视频帧。合同/edition/stage不匹配安全重启当前事件。序列化值深度最多8、上限4096字节；写失败回滚内存并提示，不伪报已保存。Host activation与表现快照分开。

## 运行与替换验证

```powershell
# 在隔离快照和独立profile执行；不在Owner脏工作树直接导入。
$env:GODOT_EXE = 'D:/tools/Godot_v4.7.2-stable_win64_console.exe'
$env:GODOT_EXPORT_TEMPLATES_ROOT = 'D:/tools/Godot/export_templates'
$env:GV001_OPENING_ART_ROOT = 'D:/inputs/opening-art'
$env:GV001_LEGACY_ART_ROOT = 'D:/inputs/legacy/internal_art'
pwsh -NoProfile -File apps/rpg-godot/tools/test/run-program-ready.ps1 `
  -OutputRoot D:/verification/gv001-new-run -ContentProfile technical-placeholder

# ListCases 仍检查 Godot/Opening 输入并创建隔离副本，但不启动场景。
pwsh -NoProfile -File apps/rpg-godot/tools/test/run-regressions.ps1 -Suite Opening -ListCases
# SelfTest 只验证脚本自身，不等同于完整程序验收。
pwsh -NoProfile -File apps/rpg-godot/tools/test/run-program-ready.ps1 -SelfTest
```

将示例目录替换为实际输入；环境变量、参数优先级和素材清单见 [工具接入说明](../../../apps/rpg-godot/tools/test/README.md)。

统一入口默认复用已有标准Godot 4.7.2（本项目为GDScript）及匹配Windows Debug模板、FFmpeg/FFprobe和三张指定旧fixture PNG；Mono工具须指定匹配的4.7.2.stable.mono目录，缺.NET solution的export错误不会因exit0而放行。完整Retained还要求`tools/test/legacy-art-validation-profile.json`登记的8张旧Stage验证图。`-OpeningArtRoot`、`-LegacyArtRoot/-LegacyArtManifest`可显式指定来源。三张开篇图按`tools/package/opening-art-runtime-profile.json`先冻结并逐项核对，随ZIP放入`technical-assets/opening`，launcher和包回归都读取包内副本；8张旧Stage图只装配到隔离验证项目，作为validation-only输入记录Hash，不随运行时包带入。现有加载器需要的7张Git已跟踪`local/art_trials/*.png`作为raw sidecar复制到包内同名路径，清单记录bytes/SHA并在解压时核对精确集合，不复制ignored文件夹。

先冻结源码，再用`create-program-media-fixture.ps1`生成无角色合成音视频并验证重复Hash，然后跑保留/开篇套件、正常Save跨进程、既有出包器和解压包回归。一处必检失败即非零退出；自动化回执不会宣称GUI、最终艺术、Owner验收或PROGRAM_READY。

正式输入到货：保留旧edition → 核对批准版本/用途/Hash/规格 → 更新本地Resource或局部Scene → 跑绑定、故障、跨进程恢复、受影响Stage与Windows包检查 → 给Target/Windows After及声音实机证据。正式profile不能静默使用合成fixture兜底。


Windows包的真实视频技术检查可用以下入口；它提供相同合成片、Stage原有播放/暂停/静音/Skip控件、低动态与重播，并记录播放位置和实际Master音频峰值。Tab/Shift+Tab与Enter/Space可操作，Esc退出清理。自然完成保留结果，不自动输出PASS；实机证据仍须人工观察/记录。

```powershell
& ./GV001-Program-Ready.exe -- gv001_case=video-stage mode=manual
```


官方4.7.2导出模板禁用命令行Scene路径覆盖。Debug技术包因此由原有StartScreen一次性处理`gv001_case=<固定case名>`，仅允许`gv001_package_entry.gd`当前登记的固定runner；未知、重复及Release请求拒绝，正常无参数启动不改变。统一入口自动使用这个有界路由，且Save runner内部再次实例化StartScreen时不递归路由。它是验证工具入口，不接受任意Scene、Host动作或内容路径。

导出专用日志门禁核对exit、ERROR/parser与ObjectDB退出warning。历史上观察到的`2 ObjectDB / 1 Resource`关闭诊断曾被单独记为baseline；State 自引用导出数组修复后，当前门禁不再放行该组合，也不放行单独ObjectDB warning或资源错误。错误计数与成功标记不能覆盖退出诊断。Native实际游戏稳定性仍另测。

实机输入沿用Owner批准的`scripts/r2r/send-game-key.ps1`与`capture-game-window.ps1`，仅传本轮启动并核对的PID/HWND。按住期间20ms检查前台，失焦立即释放/报错；捕图在必要时短暂附加输入队列以激活窗口并finally拆离，截图前后核对PID、启动时间、HWND与前台，发生变化不保存图片。两个旧实验进程不参与。


本地Godot4.7.2导出验证曾发现角色元数据Packed数组丢失（[上游同版issue](https://github.com/godotengine/godot/issues/124452)）。新导出字段使用相同Packed类型的显式构造器默认，避免`Packed*Array = []`字面量；既有7字段已修。绑定runner同时在source/PCK检查角色资料、合法话题及既有缺席章节，不能靠放宽Host校验修复资源丢失。该工作包含既有DialogueManager的3行声明修正，不升级依赖或改对话语义。

## PLAY-01 旧资产技术消费与上游输入清单

适用于GAME-I本轮候选，批准范围、源码/包和实际证据见[执行记录](../../execution/play01-configurable-production/Documentation.md)。以下为当前接口事实，既有试验图的尺寸/构图不是新艺术设计要求；正式媒介、片长、逐镜及G1/G2批准仍由上游与Owner决定。对应[WEB-DESIGN对齐回执](https://github.com/kingwangking/ai-adult-game/pull/167#issuecomment-6636349802)，未重新派工或授权DOT提前加工。

代码/资源路径下表均相对apps/rpg-godot。

|单元|当前承载及可替换字段|消费条件/实际边界|
|---|---|---|
|Title|scenes/menus/play01_start_screen.tscn；start_scene/new_game_teaser|继承原Title；PackedScene显式依赖。Continue直接读Save，地点读继承map_profile/既有Scene身份，不重播N0|
|N0/P0|scenes/nps/play01_entry.tscn；stages/media/presentation_id/map_id/destination|media为空或与stages等长，每段独立；VideoStage需NPSVideoStageMedia。图文段可留null媒体。身份、StageScore及目的World地图一致；不生成Host激活|
|N0现有图文技术样例|resources/performances/play01/intro-score.tres、intro-composition.tscn|三类信息cue world_daily/world_distance/world_home；可配文本、角色节点、动画与局部镜头。当前像素角色只作技术槽位，不能作为正式世界叙事成片|
|W0/W1/R0空间|scenes/levels/play01_home.tscn继承旧home；resources/maps/frm/frm_opening_home_space.tres|当前world_bounds=1024×576；起点(314,432)，门E热点(579.2,232)，离家锚点(579.2,270.4)，camera zoom=(0.625,0.625)。这是世界坐标，不是新图像素坐标；碰撞、脚点、遮挡随实际新图重验。门口热区可在房外触发，不要求走进遮挡区|
|O01|play01/family-score.tres、family-composition.tscn、family-{technical,replacement}.tres、presentation-routes.tres世界变体|六功能cue family_arrive/offer/father/mother/hanli/decision；role_nodes=hanli/father/mother/uncle，cue_roles/cue_animations及AnimationPlayer可配。六功能拍不限定成片镜头数。角色年龄/事件结果不由Scene修改|
|字幕/配音|StageScore稳定cue/text_id及既有TextBindings合同；当前样例body为技术文本|字幕语言与voice_locale分开，正文摘要变化使旧声音回退；Pause/Skip/清理随Stage合同。正式台词、配音及音乐还未消费，不以静音通过证明声音品质|
|视频|scenes/nps/video_stage.tscn + NPSVideoStageMedia|当前原生Theora Ogg .ogv，usage_id/revision/source_scope/source_path或stream/sha256/expected_duration_seconds/caption/替代文案/audio_bus/audio_enabled；支持真正解码、暂停、静音、减动态与Skip。其他编解码格式需DOT在获批后适配，不能直接承诺MP4可播；正式时长/清晰度/同步另验|
|旧home原图/角色试验源|frm_opening_home.gd私有加载器 + map_space.actor_art_fits|当前院落试验1672×941、角色源1024×1536、alpha_bounds=(233,149,567,1110)、foot_pivot=(516,1257)、显示高48世界单位；旧背向walk为4帧、逻辑帧318×699。几何/脚点可配置，但文件/Hash/固定atlas来源仍有局部脚本常量，不能把它称为已完成的全配置美术入口；新源需明确迁移适配，不要求上游照抄旧规格|

NPS display-only入口使用start_presentation(name, stages, media=[])；Host绑定演出仍独占PerformanceDefinition.media，外部数组不能覆盖它。接口错误/缺媒体在批次预检中报告；开场入口失败提供返回标题，并保持旧Save/O01。不要用替代播放提交尚未实际完成的玩法或新的Canon。

交接顺序：获批设计/艺术及用途 → 对应来源/版本/Hash与实际尺寸/alpha/atlas/pivot/音视频信息 → Resource/Scene/动画及受审edition/路由接入 → validate-batch/差异/预览 → 受影响回归与同包Windows/Save重启。近乎配置生产的结论限已实现模板和NPS机制；旧home媒体来源迁移、新机制、新成员效率及正式批次品质仍列为实际差距。
