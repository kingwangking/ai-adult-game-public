# 内容接入工作台

## 类型级制作接口

### 来源、帧与普通Scene替换

| 内容 | 模板 / 编辑字段 | 实际合同 |
| --- | --- | --- |
| PNG来源 | `resources/art_bindings/*-source.tres` / FRMArtSource | file_name、Hash、source_size、受控根与版本；仅显式内部Debug试验，资源文字不授予批准 |
| 角色帧 | `home-walk-frames.tres`、`town-idle-frames.tres` / FRMArtFrames | 原生SpriteFrames/Atlas配方、默认/方向动画/镜像、逻辑帧尺寸；输出全帧重绑同一校验图 |
| 几何/脚点 | FRMOpeningMapSpace | 新actor_art_fits编辑alpha/pivot/display_height，尺寸由来源/帧派生；无类型绑定的旧资源兼容legacy source_size |
| 普通地图表现 | map-space.presentation_scene；原生Scene/Texture2D/SpriteFrames | home/town可配置Scene替换表现；正式资源仍按Owner/来源合同，私有试验路径不自动进入发行 |
| 局部表现 | FRMArtSurface / FRMArtActor | 校验过的图像/帧、摆放、脚点与清理；不持有碰撞、输入、Host/Save |
| 旧地图装配 | `resources/maps/frm/{village,town}-assembly.tres` | 目标/arrival/route参数化，动作白名单仍在程序；不扩大canonical或技术地图身份范围 |

先在已导入隔离工程设置获准的 `OPENING_ART_ROOT`，来源元数据可沿原CLI自动提取：

```powershell
& ./tools/content/Invoke-ContentAuthor.ps1 -GodotExe $env:GODOT_EXE -ProjectPath 'D:/verification/imported-project' `
  -EvidenceRoot 'D:/verification/art-source-001' -Arguments @('action=clone',
  'source=res://resources/art_bindings/home-yard-source.tres',
  'output=res://content/production/my-batch/surface-source.tres','identity=my_batch_surface',
  'file_name=GCH-OPEN-01-B1-yard-house-candidate-a-ART-PROVISIONAL.png','refresh_source=true')
```

这只在模板受控根内读取PNG并填写Hash/尺寸，不批准文件、不覆盖旧输出。将新来源绑到map-space或Scene组件，再编辑空间/Frames。`quality-bindings.tres`是两开篇来源与旧装配的批次；report.asset_sources、依赖图、字段诊断和快照均沿同一合同。来源/帧/空间未知schema拒绝；来源几何变化明确要求重验。

演出追加段落：`clone`的`append_stage`、`append_stage_id`、`append_media`必须成组，复制合法PerformanceDefinition并在保存后重载校验；不用手拼资源文本。`clone scene=...`也适用于内容地图profile与opening map-space的原生表现Scene，之后绑定实际场景、再整批预检。

`rehearse-content.ps1 -Variant 1|2|3`在不同副本生产不同技术event/map/来源/几何/角色帧及演出组合，通过物理移动/E、双向Transfer、只读回看与跨进程Save；0保留旧配方。它是作者脚本演练，不是非作者/真人验收。核心Hash同时统计scripts和scenes的.gd，步骤elapsed不算人工提效。

以下为类型级候选新增能力，路径相对 `apps/rpg-godot/`。先在隔离工程中制作，批次通过不等于批准安装到主线。已有生成命令见下文；Godot Inspector/Scene 编辑器承载结构编辑，没有另一个时间轴或脚本DSL。

| 内容 | 从哪里复制 | 可以只改内容完成的操作 |
|---|---|---|
| B1 独立地图 | `content/production/type-engine/map-{a,b}.{tres,tscn}` 及 `presentation/` | 复制到新的生产子目录，修改map_id/title、双向route路径、anchors/collision_rects、表现Scene节点位置/旧纹理。两个profile的presentation_scene分别引用独立Node2D Scene。保留World的Player/Transfer/Save子节点。 |
| B2 有限练习 | `content/production/type-engine/practice-station.tscn`、完整`practice-world.tscn` | Inspector改profile的breath_count/beat_center/beat_tolerance/beat_timeout；实例放进已有合法World，world_path指向该World（完整例为../..，或调用bind_world）。组件不写剧情结果；Host仍检查真实map/event权限。独立打开时只显示练习，未绑定Host则拒绝结果请求。 |
| B3 局部演出 | `resources/performances/compositions/{assessment,recovery}.tscn`、对应scores与edition | 复制Scene，在局部节点中编辑角色位置、Camera2D与AnimationPlayer轨道；score.composition_scene引用新Scene，role_nodes/cue_roles/cue_animations使用真实节点和clip。stage-variant绑定新score，clone生成新edition，再修改受审路由。 |

为新批次复制 `content/production/type-engine/b1.tres`，修改batch_id、content_version、roots、entry_scenes。候选新事件使用显式event_definitions与route_registry；预检读取它们，但不会修改正式Host登记。批次只检查声明依赖，不通过扫描目录自动上线。

```powershell
& ./tools/content/Invoke-ContentAuthor.ps1 -GodotExe $env:GODOT_EXE -ProjectPath 'D:/verification/imported-project' `
  -Action validate-batch -Source 'res://content/production/type-engine/b1.tres' `
  -EvidenceRoot 'D:/verification/batch-preflight-001'
```

在Godot底部/侧边的 Content Production dock选择批次，Validate调用同一入口；错误含resource_path/field/related_id/hint，可跳转资源，依赖影响列表用于选择受影响回归。Preview使用独立用户目录且有时限；Stop preview或卸载插件结束本插件拥有的预览树。实际场景仍由Godot原有编辑器编辑。

B2完整变体：在隔离工程把practice-station.tscn复制到新的生产子目录，修改两项节拍参数；复制practice-world.tscn，将Station的外部Scene路径指向该新文件；保留world_path及原World身份。新批次entry_scenes指向完整world，roots指向新station。先validate-batch，再通过正常标题的start_level或现有World入口加载；GUI预览用于查看局部布局，真实Host验证用type-practice-host同一标题/世界路径，不能向新地图冒用原剧情授权。

旧版本快照可直接运行 `Invoke-ContentAuthor.ps1 -Action snapshot-batch -Source <batch.tres> -Output res://content/production/snapshots/<新文件>.tres`（另传GodotExe/ProjectPath/EvidenceRoot），工具校验后保存不可覆盖的frozen_snapshot。之后compare-batch以该文件为Source、新批次为Target。从git archive制作演练时给rehearse-content.ps1传完整 `-SourceCommit <40位SHA>`，避免依赖工作副本含.git。

**文本与配音**：beat的text_id跨版本保持稳定，body为回退正文；text_bindings.entries按ID记录source_sha256、translations与voices（AudioStream）。改body后保留旧摘要直到人工复核译文/声音；摘要不符会回退正文及静音。文本ID相同而正文冲突是批次错误。字幕跟随 TranslationServer 当前语言（resolve 的 locale 参数可用于显式解析）；text_bindings.voice_locale 可独立选择配音（缺省沿用字幕语言）；缺声音时保持字幕并静音。正式翻译和配音由上游交付，本轮只验证旧素材/合成文本。

**升级**：compare-batch的Source必须携带旧版frozen_snapshot，或旧资源仍保留在独立路径；把同一套新资源比较两次不能证明兼容旧包。改变cue/Stage或edition后按报告执行表现重启，使用新的edition_id；不得复用旧身份强行续播不兼容检查点。地图迁移调用ContentProductionCompatibility.migrate_copy，显式给出旧路径→新路径/arrival，仅写新的user://content-upgrades副本；未知映射拒绝且原档不变。

**验收入口**：`tools/test/run-regressions.ps1 -Suite Opening` 包括原消费者和type-*；type-practice-host验证第二练习的真实Bridge/Conductor/Host及只读回放。`rehearse-content.ps1`从冻结模板产生新事件/地图/演出并测核心Hash；`run-program-ready.ps1`执行完整All、Save、批次预检、Windows包及包内复验。一次运行通过只覆盖其冻结源码和输入；最终状态见项目执行包Documentation。

沿用 Godot Resource/PackedScene、Host 与 NPS。适用本项目 2D 探索/交互 RPG 的同机制事件、地图布局和分段演出；不生成新玩法、艺术或 Canon 批准。生产总入口见 [程序生产入口](../../../../docs/development/program-production.md)。

## 从真实旧消费者开始

| 要生产的内容 | 模板 | 需要编辑的内容 |
|---|---|---|
| 同类一次性故事标记事件 | resources/story/approved_story_events.tres | 受审 event_id→story flag；这份数据属于 Host，不属于舞台 |
| 事件播放路由 | resources/performances/presentation-routes.tres | event、map、Scene、两个 edition、可选世界场景变体 |
| 分段镜头演出 | resources/performances/scores/first-layer-recovery.tres、formula-assessment.tres | stable cue、文本、已有 visual、focus/zoom、composition、返回文案 |
| 媒体/版本替换 | resources/performances/first-layer-recovery-{technical,replacement}.tres | edition ID、Scene、media；无 Host 奖励字段 |
| 可交互地图布局 | resources/maps/frm/frm_opening_bottle_space.tres | player_entry、bottle、return_route；地图身份和世界尺寸必须符合消费者 |
| 新地图身份与连接 | scenes/levels/frm_content_map.tscn、resources/maps/production/frm | map_id、旧地图表现源、命名锚点、矩形碰撞、消息/事件目标、双向Transfer；使用现有World与Save，不挂正式入口 |

以上路径相对 apps/rpg-godot。角色/镜头/动画组合优先使用上文composition Scene；新任务结算类型、新地形机制仍需要局部程序扩展。瓶子地图模板只允许同地点的新布局；FRMContentMap模板允许 `frm_map_content_*` 新map_id与场景互连，不能冒用既有canonical身份，source_scope必须填写来源。本轮样本明确标注NOT CANON；工具不把这个样本标记当成永久业务规则，后续正式内容仍须走项目批准与登记。它们都不会自动批准新地理剧情或挂入主线。日记条目来自路由元数据，且只展示当前地图匹配事件；Continue地点名从map_profile.map_title读取。

## 一次完整的技术生产演练

在仓库根目录用已有 Godot 和旧素材运行：

```powershell
$env:GODOT_EXE = 'D:/tools/Godot_v4.7.2-stable_win64_console.exe'
$env:GV001_OPENING_ART_ROOT = 'D:/inputs/opening-art'
& ./apps/rpg-godot/tools/content/rehearse-content.ps1 `
  -EvidenceRoot 'D:/verification/content-rehearsal-001'
```

该命令复用现有回归器创建隔离副本、冷导入及绑定基线，然后生成独立技术事件、新map_id及锚点配置、地图 Scene、score、Stage、两版 edition 和路由/回看条目。只在该新副本安装技术事件与路由数据，运行地图目标→事件→暂停→返回→菜单只读回放→Save→新进程读档；对共享 scripts 的前后 Hash 作比较。源码工作树与正常游戏不注册 `frm_event_production_rehearsal`。旧剧情片段仅作技术模板复制，不是新事件内容批准。

结果位于 rehearsal.json、各步骤 result.json 和 journey 日志。elapsed_seconds 是本次机器操作耗时，不是人员接入效率或性能提升比例。原生窗口预览可在此副本运行 `--scene res://tests/nps/content_journey_runner.tscn -- mode=manual`；先在地图目标附近按E进入，再用现有舞台控件推进、暂停、结束，地图恢复后可移动。该入口使用专用测试存档，不能用于正常进度。

## 独立资源工具

批次预检和snapshot会从FRMArtSource既有受控根实际读取PNG，使用同一缓冲计算Hash、解码和核对尺寸；不导入/显示，也不授予素材批准。缺输入、Hash/尺寸不符均失败，报告resource_path/field/恢复提示，asset_sources.observed记录已验证字节身份。运行CLI或Editor前设置实际OPENING_ART_ROOT（必要时OPENING_WALK_ART_ROOT）；PROJECT_LOCAL沿项目local/art_trials或Debug包旁同目录读取。只拥有元数据不能得到生产就绪PASS。任何素材身份/字节/用途/版本变化均要求revalidate_art_bindings，不能凭同尺寸跳过校验。

演练参数-Variant 1/2/3分别替换表面、town-idle原生SpriteFrames与动画、home-walk帧及两段Stage。rehearsal.json还记录全部配置写入/隔离登记步骤、逐文件C0/C1/C2和前后Hash，生产scripts与scenes下.gd的K/L分开计数。主动人工时间仍为UNKNOWN；脚本等待耗时不等于人工节时。

在已冷导入的隔离项目上使用 wrapper；它复用现有进程捕获、独立用户目录和超时，必须同时满足 exit 0、唯一成功回执和无脚本/解析错误：

```powershell
& ./apps/rpg-godot/tools/content/Invoke-ContentAuthor.ps1 `
  -GodotExe $env:GODOT_EXE -ProjectPath 'D:/verification/imported-project' `
  -EvidenceRoot 'D:/verification/content-check-001' `
  -Arguments @('action=validate','source=res://resources/performances/presentation-routes.tres')
```

| action | 其他参数 | 行为 |
|---|---|---|
| validate | source | 校验资源、媒体、路由及地图消费者合同 |
| clone | source, output；可选 identity / event / map / scene / return_label / patch / title / route_scene / route_marker | 复制 Resource；仅适用对象接受对应字段。地图 patch 为已有 anchor→[x,y] 的 JSON，未知键拒绝；通用地图event参数绑定一个受控content_story目标。route_scene 与 route_marker 必须一起提供，仅适用恰有一条 Transfer 的地图 profile；多出口地图用 Inspector 编辑各条路由。新内容仍须通过整批预检，不能继承负例模板出口 |
| event-add | source, output, event, flag | 新建 Host 事件数据候选，拒绝已存在 ID；只支持现有 story-flag 机制 |
| route-add | source, output, event, map, scene, technical, replacement；可选 title / source_label / button_name | 在副本登记合法事件路由和回看条目；缺依赖或版本错误拒绝 |
| map-variant | source, profile, output | 原 Scene + 新 map_profile；调用实际地图的 map_profile_error，由消费者决定允许新身份还是仅同地点布局，不能绕过其边界/必需锚点 |
| stage-variant | source, score, output | 原 Scene + 新 score；复用播放、暂停、检查点和绘制机制 |

输出只允许新 `res://content/production/<内容目录>/*.tres` 或 `*.tscn`，拒绝覆盖。保存到临时文件后重新加载校验，再发布目标文件，回执含父源/产物 SHA。正常调用不会安装候选、修改 Host/Bridge 或扫描目录自动批准内容。先审查生成物，再由程序集成者更新已登记资源。每个内容批次保留 event/edition/cue 身份和批准用途，修改恢复语义时明确版本兼容。

底层入口必须使用 `--scene res://tools/content/author-content.tscn`，不要用 `--script`：Stage 依赖项目 autoload，错误启动顺序曾出现 exit 0 但脚本编译报错，wrapper 会拒绝这类假成功。Wrapper 同时拒绝任何 ObjectDB 泄漏 warning 与资源退出 error，包括历史上记录的 2/1 组合；旧历史日志仅描述当时观察，不构成当前门禁例外。

### PLAY-01 首次序列与家庭戏消费

受Owner授权的旧资产程序消费入口为scenes/menus/play01_start_screen.tscn：继承Title，通过start_scene引用scenes/nps/play01_entry.tscn，new_game_teaser配置真实首个目标。入口Scene的stages/目的World均为PackedScene依赖；N0/P0不注册Host，Continue不重走它。O01仍经真实门E及原Host一次结算。

新World变体的Continue地点会读取继承的map_profile.map_title；若是已有世界的继承Scene，则沿Scene继承链复用已有本地化地点名。无需将每个变体路径加进Title常量表；解析只读PackedScene，不实例化World。独立地图身份与map_profile仍遵循原内容合同。

具体内容在resources/performances/play01/：score、composition、AnimationPlayer、edition与batch。用Godot复制/编辑Resource或Scene后，沿既有validate-batch和回归入口验证；不需要为文案、镜头、媒体、角色位置新增Conductor/Host分支。第一次使用的新行为仍按真实缺口扩展程序。该样例不是正式艺术分镜或Golden。完整映射/实操证据见[PLAY-01执行记录](../../../../docs/execution/play01-configurable-production/Documentation.md)。

接入已有视频播放器时，将stages对应项设为scenes/nps/video_stage.tscn，media同索引引用有效NPSVideoStageMedia .tres；media非空时数量必须等于stages，其他无媒体Stage位置可为null。Resource需按原媒体合同填写usage_id/revision/source_path/sha256/expected_duration_seconds/caption和来源范围，不能将合成夹具标成获批影片。入口序列化保存后，批次必须纳入该入口Scene，才能预检完整依赖。type-play01-video已用现成合成Theora夹具实际保存/重载.tres和.tscn，再验证正常解码、暂停恢复、低动态、Skip及世界返回；正式影片另按实际格式、时长和品质验收。Host绑定演出仍使用其PerformanceDefinition.media，此display-only接口不能覆盖它。
