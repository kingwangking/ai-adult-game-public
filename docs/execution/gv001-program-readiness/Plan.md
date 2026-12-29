# GV-001 程序准备工程 — Plan

- 状态：`PROGRAM_READY`；2026-11-03。
- [Spec](Spec.md)为目标与Done；[Implement](Implement.md)为执行步骤；[Documentation](Documentation.md)记录实际证据。计划改变须显式记录，不能削弱Spec来迁就代码。

## 当前执行顺序 — 设计核对与程序准备主线

**最新任务边界：编排试验为可选任务，不是程序准备依赖，也不预定稍后必须执行。** 当前仅推进已定设计的 N1→N2→N3；下文 X 线保留为历史方案，只有实际后续任务需要时再取用。

**Owner 最新顺序覆盖：先完成程序准备主线。** 2026-11-03 已执行 `git fetch origin main`，远端 main 为 `cf0cfdc20390026fe88687f5e3031cd5be01c06f`；候选 HEAD `bdb3306c9e8b62e2ce2266c18daa81afa00cee27` 相对 origin/main ahead 146 / behind 0，已包含最新主干，无新增合并。下述 X1/X2 暂不执行；先按 N1→N2→N3 收敛程序，保留试验输入作为接口需求参考。

本节优先于下方原 M0–M7 的后续排程。Owner 已暂停旧执行并纠正工作重点；旧实现与测试保留为复用资产，不继续用完整旧路线 GUI 驱动任务选择。当前 N1 核对、N2 共性修复及 N3 同源验证已完成；试验不运行。

| 工作线 | 输入与本轮交付 | 完成依据 / 依赖 |
|---|---|---|
| P 程序准备（持续主线） | GDD/SRS 的已定设计→架构/能力覆盖表→按优先级补齐共性能力；交可替换的程序与接入例子 | 逐项有源码消费者及对应验证；待决玩法只记扩展边界；不等最终美术和 OPEN 选型 |
| X 编排试验（有界支线） | #157 / #158 的 B/C 同事件预演→程序可行性/接口缺口与测量方案→跟随版本反馈 | 当前交程序审查；WEB-ART 保留分镜/预演写权。正式 Godot 试装按明确阶段范围进入，不自动提升试验为生产内容 |

执行步骤与交付顺序：

1. **N0 冻结当前输入并读设计**：记录产品 `cf0cfdc2…`、试验 `e1337627…`、程序 `3e9191d8…` / 文档合并 `bdb3306c…` 的区别；完整阅读 GDD，核对 #157 原任务与交付。该只读步骤本轮已完成。
2. **N1 先交设计到程序的差距表**：在本包 Documentation 中按 GDD 系统分组，列“已定/候选、所需能力、现有源码/真实消费者、可直接复用/需局部适配/缺失/未验证、下一步验证”。先读代码再判断，不能把旧报告整表搬成 PASS。优先覆盖 S03–06、S08 早期练习、S11–13、S15–16、S22–23；S07/S09/S10 等未决系统审依赖而不擅定机制。
3. **N1 并行做 X1 试验程序审查**：B/C 共同验证 Title/NewGame、世界首次交还、门口合法触发、O01 接管/返回、暂停/失焦/重复键、Save/Replay；差异仅 C 前置序幕及独立 Skip。指出哪些合同已有、哪些是缺口，以及后续引擎实测如何取得证据。首控计时与玩家理解/情绪分开记录，不复制 HTML 的设定秒数作实测。
4. **N2 按差距实施 P 线**：优先修会阻碍两种编排或美术替换的共性缺口；复用现有 Stage、Resource、AnimationPlayer、世界层和工具。每项修复跑受影响的正向/失败/兼容路径；只有范围、代码或失败改变才扩大回归。
5. **X2 试验版本变化与收敛**：根据上游/Owner 反馈更新 X1。若进入明确的 Godot 技术试装阶段，仅增加局部 B/C 内容版本及所需窄适配，保持同一 O01/Host 结果；Continue 不重放新游戏序幕，跳序幕不完成 O01，回放不写结果。候选隔离、独立提交；不复制 Host/Save、不覆盖默认正式内容。
6. **N3 程序交接**：差距表、共性修复与受影响验证闭合后再执行必要的同源包技术验收和独立 Review。X 线体验选型未定不阻断不依赖它的 P 线；程序未实现的项目也不能转写为“等待美术”。

协作规则：GAME-I 单写共享核心；试验内容与共性修复分开提交。上游只改变镜头/节奏/资源时走内容版本；若触及新的通用能力，先用实际需求证明后交 GAME-I 集成；若改变玩法/Canon，反馈原设计 Writer。每次交接同时列 P 线已证/缺口和 X 线版本/反馈/待决，避免互相冒充完成。

## Planning Baseline — 历史输入

本表记录开工前审查，当前实现与失败/修复以[Documentation](Documentation.md)为准。

| 事实 | 已知证据 / 影响 |
|---|---|
| 现有代码 | #144 `8bd8d6c2`，运行时`599e753e`；主干`43bcbb59`最新3份视觉规则已只读消费 |
| 技术能力 | RPG/Host/Save/NPS已有真实消费者；信件、音乐、漫画、动态舞台可切换；新HUD字号和CH8/9镜头暂停已修复 |
| 本轮审查回归 | 7组305/0及冷导入退出0，见[审查回执](../gv001-program-audit-20261103/checks.json)；不是本包新实现证据 |
| 已知差距 | 普通入口耦合试装开关、CH10未连通、无视频Stage、恢复从首幕开始、低动态缺失、专项测试/出包未贯通；详见[审查G-01–G-07](../gv001-program-audit-20261103.md) |
| 工作区保护 | 原project.godot修改、39个UID、私有内容和两个运行实验保持原状；不能直接在脏工作区导出“纯提交候选” |
| 本地工具 | 本次只读确认现有Godot console路径、FFmpeg/FFprobe、PowerShell 7、gh可定位；可执行存在不代表编码器、模板或精确行为已验证 |
| 上游 | 新美术、正式编排在生产中；本包用旧资源/合成fixture先验证程序，最终内容到货走增量替换 |

## Target Solution

```mermaid
flowchart LR
    Bind[本地内容绑定与技术edition] --> Stage[NPS Stage Scene与原生媒体节点]
    World[RPG世界与玩家输入] --> Bridge[现有Host Bridge]
    Bridge --> Conductor[现有NPS Conductor]
    Conductor --> Stage
    Stage -->|语义检查点与结果| Conductor
    Conductor --> Ledger[现有Host Ledger与Save]
    Ledger -->|确认结果| World
    Check[输入预检与回归] --> Package[冻结源Windows候选与包验证]
```

依赖方向：Stage只处理表现和提交白名单语义请求；Conductor只管生命周期/恢复与结果路由；Host决定事实；绑定引用已批准event_id，不能把任意奖励计划塞入表现资源。工具读取同一冻结输入，不反向改产品规则。

### 最小接入合同（本包技术设计，非上游产品编排）

| 对象 | 最小字段 / 责任 |
|---|---|
| Event binding | `event_id, edition_id, contract_version, approved_scope_ref, stage_ids/stages, media, fallback_stages, return_policy/return_marker_id`；复用现有目录/Resource，Host计划继续在受控catalog中 |
| Stage / beat | 稳定`stage_id/beat_id`、Scene/媒体Resource、cue/交互ID、结束策略、逻辑恢复点、准备时限和fallback引用；内部轨道由Scene/AnimationPlayer等承载 |
| Asset usage | `asset_id, revision, sha256, usage_id, resource_ref, source_scope, role_timepoint, dimensions_or_duration, fallback_ref`及已有来源/许可记录；不复制母图库 |
| 表现恢复快照 | event/edition/contract版本、stage/checkpoint稳定ID、必要的表现局部值；不持久化Godot节点、绝对私有路径、AI回复或媒体解码器内部状态 |
| 运行结果 | `READY/FAILED/CANCELLED`等明确状态及reason、源/edition/usage关联；终态只上报一次，失败不伪装完成 |
| 候选回执 | source SHA与内容摘要、引擎/模板、资源profile、已测用例/退出码、包Hash、Windows条件、未测项和接收方 |

当前实现选择：O02/O06为overlay演出，`return_policy=preserve_world`保持原世界合法坐标；需要移动时显式`marker`并声明标记，缺标记不猜坐标。入场条件和Host结果仍由原Bridge/catalog掌控。下表的资产规格是交接要求，不表示所有字段都复制到一个新Resource。

未知edition/删除checkpoint：查当前事件的兼容映射或回到声明的稳定起点，保留原档并提示；不能跳到未来Canon。当前小型事件不强制拆成大量Resource，只提取已被两个消费者需要的变化点。

### 占位与正式资源profile

- `technical-placeholder`：现有合法旧素材、明确标识的测试字幕/时长及合成短片/音轨；允许离线完成全程序路径，包界面标明技术预览。
- `approved-content`：只引用指定版本的正式编排和获批可消费资源；同一接口、相同Host事件和存档规则，技术fixture不可静默回落到正式包。
- profile不是第二套游戏/事实模型；缺正式输入只阻止该内容profile验收，不阻止程序包开发和测试。
- 正式编排可重排、插入/移除表现拍：只更新内容绑定/局部Scene；若改变必要玩法或Canon，应返回产品Writer/Owner处理，不能由配置偷偷授权。

## Mature / Reference Comparison

| 参考 | 采用 | 有意不采用 / 限制 |
|---|---|---|
| 现有Stage/Conductor/Host/Save | 外部统一协议、token/epoch隔离、Host幂等、原存档/回放 | 不造第二个调度器、结算系统或Save |
| Godot [Resource](https://docs.godotengine.org/en/stable/tutorials/scripting/resources.html) | 原生可序列化数据、PackedScene与编辑器消费，优先现有`.tres/.tscn` | 不引入自定义剧情DSL、可视化编排平台或新插件依赖 |
| Godot [VideoStreamPlayer](https://docs.godotengine.org/en/stable/classes/class_videostreamplayer.html) | 原生视频节点的暂停、完成信号、音频bus和本地资源接入 | 官方stable参考列内建Ogg Theora；不承诺MP4原生支持或任意帧无损恢复。本机精确版本、导出/seek实际行为由合成片验证 |
| 既有测试/出包/进程捕获脚本 | 参数化组合、超时/退出码、隔离profile、source与ZIP摘要 | 不重写公共runner，不强制云CI，不用启动PASS代替功能/实机PASS |
| 项目显示交接规则@43bcbb59 | Target→Godot→Windows After；区分逻辑坐标、窗口和源图尺寸 | 不以640限制母图，不擅改全局视口或把1920审图画布当发行规格 |

官方文档于2026-11-03通过read-docs读取；stable页返回的缓存日期分别为2026-11-01（Resource）及2026-10-31（视频），视频参考标4.7。它们支持方案选择，不是本机4.7.2验证结论。实现开始前对照精确版本及实际fixture重验。参考比较结果：职责与复用方向一致；运行兼容性与独立Review保持待验证。

## Workstreams / Ownership

Owner后续明确授权并行实施。实际执行为I根集成者、B媒体、C开篇、D设置、E流水线四个有界子Agent；均已ACK文件分区，未建立新会话/定时器/Slack派单。共享源码树仅协作写入，测试一律在外部快照。

| 线 | 交付 | 主路径范围（实施前固定具体文件） | 共享区规则 |
|---|---|---|---|
| A 内容/资源接入 | 本地绑定、技术edition、预检、两个接入范例 | `resources/`、局部内容Resource类、对应tests/reuse | 不改Host结果目录；字段变更先由I统一 |
| B 舞台/媒体 | 原生视频、现有媒体组合、字幕/音轨、生命周期负例 | `scripts/nps/stages/`、新局部Stage及专用tests/nps | 不直接改Conductor或Save；交最小适配需求 |
| C 世界/交互 | 普通入口、合法CH1–10程序闭环、O08/09占位交互 | 局部opening level/subset/scene与对应tests | StartScreen/World/Campaign共享接线交I |
| D 设置/显示 | 低动态、字号/焦点/窗口/热点适配、声音替代 | 局部UI/Stage设置消费者与tests | UserPrefs、全局设置和共享UI由I落地 |
| E 验证/构建 | 套件登记、fixture重建、统一候选命令、进程/包回执 | `tools/test/`、`tools/package/`、专用fixture与tests | 复用process-capture，不能修改产品规则 |
| I 集成/恢复 | 合同版本、Host/Save/Conductor恢复、总接线与收敛 | `stage.gd/conductor.gd/frm_campaign_host_bridge.gd`、Save/Campaign/World/StartScreen/project.godot | 唯一共享Writer；其他线只提交变更需求/窄补丁，I按精确SHA接入 |

所有路径位于`apps/rpg-godot/`。上游WEB-DESIGN/WEB-ART/DOT保持自己的Writer与交付责任，本包不进入其独占文件生产。

## Milestones / Dependencies

```text
M0 冻结与基线 → M1 最小接入合同
                    ├→ M2 世界流程/交互占位实现（C）
                    ├→ M3 多媒体/生命周期/设置（B+D）
                    └→ M4 输入预检/测试/候选串联（A+E）
M2+M3+M4 → M5 I统一恢复与双事件替换 → M6 Windows程序验收/收敛 → M7独立Review/交接
上游正式输入到货 → 内容替换与受影响回归（可在M2后局部穿插，不改变M0–M7程序Done）
```

| 阶段 | 具体输出与影响路径 | 验证 / 出口 | 依赖 |
|---|---|---|---|
| M0 | 精确main/PR/源码/脏文件快照；选择提交源码隔离副本或新隔离集成工作树；确认引擎、模板、FFmpeg Theora编码器和旧素材可读；基线失败逐项归因 | 无覆盖原工作区；现有305项对应基线可追溯；缺工具有复用处理路径，未虚报可用 | 不依赖上游 |
| M1 | 一套最小binding/edition/checkpoint合同、字段默认/版本与读旧接口；选择O02离乡（frm_event_departure_from_home）与O06检查（frm_event_formula_assessment）为两处真实事件消费者，O08作必要操作负例；固定共享Writer | 旧调用保持可运行；两消费者需求确实使用字段；技术编排明确非终选；schema/引用/不合法Host计划被拒绝 | M0 |
| M2 | 新旧路线/试装解耦；已批准的探索→攀登→练习→O06/07→O08→O09程序接线；以占位资源实现拾取/检查/回房和保存出口 | 正常/取消/失误/重复进入；必要拾取不可Skip、无绿液/未来事件；旧路线/旧档回归 | M1；不等新编排 |
| M3 | 接入视频和复用旧Stage的组合；准备超时/取消/迟到回调/清理；全活动轨暂停；低动态/静音/文字/焦点 | 合成片在源码与导出包均真播放；音乐/动态与不同输入正常；无声/低动态仍可理解；重复清理和回调不双终结 | M1；与M2并行 |
| M4 | 资源/媒体预检、可复建fixture和当前opening套件；候选入口组合既有runner/builder/包检查，错误不产验收成功 | 正向/缺fixture/坏Hash/坏媒体/超时/非零退出/错误版本回执；顺序组不被拆开；必检失败中止 | M1；先框架后收M2/3用例 |
| M5 | I统一集成；稳定拍快照及旧档兼容；O02/O06分别替换技术edition/资源，Host结果不变；O08不可跳过；对齐全部Spec需求 | 写入失败保留原档；未知edition/beat安全恢复；fresh process恢复；两事件替换无共享核心修改；读回放存档不变 | M2+M3+M4 |
| M6 | 一个同源Windows占位验收包、实际GUI/声音技术验证、窗口/设置矩阵、反复进出和运行时测量；修复新回归 | 实际输入→演出→返回→Save→退出→Continue；无残留节点/音轨/控制锁；记录性能基线与差异；D01–D05证据闭合 | M5 |
| M7 | Spec/Plan/diff/证据/规范收敛，独立Review及修复，接入说明和上游到货清单 | 阻断Finding关闭，D06成立后才标PROGRAM_READY；Owner合并/发布另行决定 | M6 |

### 各阶段不得提前声明的完成

M1合同不等于媒体可用；M3合成片不等于正式演出；M4工具PASS不等于M6实机；M6占位GUI不等于GV-001艺术验收。上游缺失项保持`UPSTREAM_PENDING`，本包缺实现/测试项保持`TODO/FAIL/NOT_VERIFIED`，二者分开。

## Verification / Traceability

| 验证组 | 必测的正向/负向/兼容路径 | 覆盖需求 / Done | 主要阶段 |
|---|---|---|---|
| V01 接入与替换 | 稳定ID/版本/Hash；坏引用/错误角色时点/未经授权profile拒绝；O02/O06两次真实替换 | R02/R12/R14 → D02/D06 | M1/M4/M5 |
| V02 生命周期与媒体 | 准备/播放/等互动/暂停/恢复/完成/Skip/abort/失败/重复cleanup；迟到回调、视频/声音/字幕中断 | R03–R06/R09 → D01/D03 | M3/M5 |
| V03 玩法与结果 | 正常入口、攀行/练习/拾瓶检查/回房；固定结果、必要输入、无重复结算和只读回放 | R01/R08/R13 → D01/D03 | M2/M5 |
| V04 Save/恢复 | 老存档、现格式、无档/损坏/写失败；媒体中断后新进程Continue；版型更换和无效检查点 | R07/R08 → D03 | M5/M6 |
| V05 UI/显示/声音 | 100%/140%与普通/高对比、低动态/静音、键鼠焦点；默认窗口及实际可用的放大/不同宽高比窗口，记录尺寸和DPI | R04/R10/R11 → D01/D05 | M3/M6 |
| V06 自动化/包 | 原生冷导入、保留回归+opening套件、真退出码/超时；纯冻结源、拒绝缺输入、包Hash/解压/启动及fresh-process检查 | R15/R16 → D04 | M4–M6 |
| V07 实机与稳定性 | 实际操作完整占位路线、两事件替换后复测、连续20次舞台进出/取消/Skip/回放的节点/活动音轨/内存及帧时对比 | R14/R17 → D05 | M6 |
| V08 边界与交接 | AI-off/离线不挡本体，旧玩法不回归；四文档/例子/回执/独立Review | R18及全部约束 → D06 | M0–M7 |

V07的20次是本包有界工程应力样例，不代表长期稳定性或既定性能SLA；数字可在实际测量后说明理由调整，不可删除失败证据。性能预算先记录同源基线和硬件/窗口条件，再处置新增回归；不编造FPS或工时提升百分比。具体可执行命令与现有/拟新增区分见Implement。

## Upstream Handoff / Replacement

| 上游到货输入 | 程序先准备 | 到货后动作与退出条件 |
|---|---|---|
| 已批准事件/镜头编排：稳定ID、顺序、cue、动作起止、互动/等待/Skip/返回规则 | M1/M3合同和占位演出；验证插入/重排/恢复 | 对照已批准版本替换edition/局部Scene；差异验证V01–V04，不擅改玩法 |
| WEB-ART整屏Target、人物/空间/风格锚点及正常/设置异常图 | M2/M3的布局/相机/热点/遮挡接口与窗口测试 | 按新Target做局部适配，给真实Windows After；画质目标变更交Owner |
| DOT资产版本/Hash、父源、alpha/尺寸/轴心/帧率/音轨/编码/许可/用途 | M4预检与Resource/profile装配、缺失回退 | 输入通过后替换，运行受影响媒体/显示/包回归；失败回退前一明确版型 |
| 正式动态/音频和fallback | 合成媒体验证播放器/轨道与中断行为 | 真片导出后验证停/续/Skip/静音/低动态；不得用合成片PASS替代 |
| Owner正式内容/体验认可 | 程序验收包、已测/未测与差异说明 | CONTENT_ACCEPTED独立记录；不自动发布 |

发现新需求超出现有合同，不整包推倒：定位是新表现能力、资源规格还是玩法/Canon变化，提交最小差异、保留原edition及测试路径，再由对应责任方处理。

## Rollback / Containment / STOP

- 冻结源隔离运行，输出、profile、存档、日志在仓库外；合成fixture与占位/正式profile隔离。原脏工作区不reset/clean，两个实验进程不终止。
- 兼容旧入口和已读存档；局部内容替换可回前一edition；Save迁移失败不覆盖原件。共享重构按窄提交，必要时正常revert本包提交，不强推。
- 普通编译/用例失败在本包修复循环内处理，不设微审批。仅在产品/Canon/已批准视觉改变、破坏性Save迁移、重大架构/全局渲染改变、新依赖/费用/秘密/其他Writer权限或不可恢复真实数据风险时升级；上游美术未到不属于整体STOP。

## Canonical Docs to Update

实现后按实际差异更新`docs/development/README.md`、NPS的StageContract/AuthoringModel和接入范例；结构实变再更新项目View。架构文件中的旧“NOT IMPLEMENTED”必须按具体已证范围修订，不能全页改PASS。产品SRS、正式编排、美术规范由原Writer维护，GAME-I只反馈差异。普通提交/测试结果留本包和#144，不复制到多套状态台账。
