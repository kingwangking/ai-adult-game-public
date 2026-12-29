# G06 — Narrative Performance System (NPS)：面向小说 RPG 的多模态叙事导演体系

> **Status:** Architecture Decision Candidate / Owner 已决定直接研究演出体系，**跳过 G05-A1 风格对照前置任务**（2026-10-17）。本文为设计，不是代码已实现或产品美学 PASS。依赖 [产品核心](../../product/multimodal-performance-direction.md)、[演出媒介矩阵](../../product/narrative-performance-matrix.md)、[当前 Godot 技术 ADR（PR #22）](https://github.com/kingwangking/ai-adult-game/pull/22)。Godot 4 已选；原始上游 RPG 工程的实测集成 Gate 仍未关。
>
> **一句话目标**：让作者写定的同一小说事件能以书法、音乐、插画、漫画、动画、视频、抽象视觉、角色交流及可玩的地图行为等最合适的形式表现，并能在一个事件内部编排、同步、停顿、互动、跳过、恢复和安全离线播放；运行时 Agent 作为受限拓展，不拥有剧情事实。

## 1. 核心区分：NPS 不是媒体播放器，也不是另一套 RPG/Agent Runtime

NPS 的对象是**“玩家正在经历的叙事事件”**，不是一串文件。设计必须满足四个独立约束：

1. **内容意义与表演解耦**。故事事件定义何时、何地、何人、发生何事、因果、已确认 Canon；表演定义以何种艺术语言呈现、角色朝向、叙事视点、声音、转场和玩家回应。允许同一事件有不同作者审定版本，但不能凭更换影片改变结果。
2. **真正跨媒介**。一段音乐或沉默也能成为主要演出；书法有文字内容和笔势，漫画有布局和阅读节奏，画卷是可探索的空间，配音与字幕有对白同步，视频是可插拔短镜头而非默认最高等级。
3. **玩家是故事主角且有真实行动权**。在场游戏互动、局部检查/倾听/交谈、主动回应、返回 RPG 与后续任务连贯；不能所有段落都强制锁定控制、长视频不响应交互。
4. **游戏离线完整，AI 有边界**。制作期 AGI 提供丰富内容并经定稿打包；运行时 AI 可提供角色回应和受控表达建议，不操纵 Canon、任务、战斗与游戏货币，也不得成为固定章节演出必要依赖。

因此将 NPS 定位为 **RPG 的表演子系统**。原始 Godot RPG 项目继续拥有地图、战斗、背包、输入上下文与持久游戏状态；NPS 不拥有这些，也不重写 Dialogue Manager、Godot 动画、音频或视频能力。

## 2. 五层架构和所有权

```text
          AUTHORING TIME / 作者工作空间                    GAME RUNTIME / 原生 Godot
 ┌─────────────────────────────────────────┐
 │ 固定剧本：Event Bible / Character Bible   │
 │ 语义目标：地点、角色、情绪、玩家行动       │
 │ 导演方案：Performance Score + Scene/Beat │
 │ 媒体候选与人工确认：图片/视频/音乐/书法    │
 │ Provenance / Locale / Rights / Fallback │
 └─────────────────────┬───────────────────┘
                       │ 审定 + 构建 + 打包
                       ▼
 ┌─────────────────────────────────────────┐       ┌──────────────────────────────┐
 │       NPS Performance Content            │       │    RPG Game State / Host      │
 │ Event ID → Performance Variant → Beats  │◄──────│ Trigger / Canon / Explore   │
 │ Media references / cues / interactions  │       │ combat / save / input       │
 └─────────────────────┬───────────────────┘       └─────────────▲────────────────┘
                       ▼                                        │ validated commands
 ┌─────────────────────────────────────────┐                     │
 │      Thin Performance Conductor         │─────────────────────┘
 │ preflight / stage select / beat flow     │
 │ audio-cue sync / pause / skip / cleanup │
 │ checkpoint / resume / local fallback    │
 └─────────────────────┬───────────────────┘
                       ▼
 ┌────────────────────────────────────────────────────────────────────────────────┐
 │                       Godot Native / Mature Addons                            │
 │ world scene | image/collage/calligraphy | audio / subtitle | animation/video    │
 │ Camera2D + Control/TextureRect/RichTextLabel + AnimationPlayer/Tween/Audio    │
 │ Dialogue Manager 4.1 (fixed dialogue) + video decoder (pin & verify)          │
 └─────────────────────▲──────────────────────────────────────────────────────────┘
                       │ optional approved variant / NPC response
                 ┌─────┴────────────────────────┐
                 │ Bounded AI/Character Runtime │
                 │ Host grants state projection │
                 │ timeout/budget/provenance    │
                 └──────────────────────────────┘
```

**权威规则**：RPG Host/Game State 拥有“发生了什么”；作品资料库决定“已审定该怎样表演”；Conductor 只决定“实际播放与交接”；Agent 只能在权限范围内生成**表达候选**。字幕、动画、视频本身不拥有任务推进权，不产生战斗或物品奖励。客户端镜头或媒体播放完不等于章节已完成。

### 五层具体职责

| 层 | 输入与输出 | 复用 vs. 少量新增 |
| --- | --- | --- |
| Story Semantics | `event_id`、章节/人物/位置、固定事实与可变输入许可 → `ApprovedEvent` | 复用游戏已有剧情/任务与 Host；仅定义所需投影 |
| Direction/Performance Score | 某事件的**作者审定**的表演版本、主导艺术形式、分幕节奏、检查点、风格锚点 → 配置/场景 | 复用 Godot Scenes/Resources/AnimationPlayer；不先开发泛化剧情 DSL |
| Media/Identity Catalog | 视频、图片、书法语义文本、人物声音、音乐、场景锚点、语言、压缩、版权哈希与降级素材 → 可发放的 `AssetRef` | 复用 Godot importer + 文件命名与少量 manifest；不开发资产管理 SaaS |
| Performance Conductor | `ApprovedEvent`+本地作者资料 → 初始化/播放/暂停/等待回应/跳过/回退/交还控制 | 唯一需新建的**薄**流程协调器；不再造 Renderer/Timer/SaveManager |
| Adaptive/Agent Surface | NPC 可知视图、玩家自由问话、允许风格变体名单 → `ExpressionProposal`（验证后呈现） | 复用已有 Host/Character Runtime；可完全禁用；无改变 Canon 权限 |

## 3. 三重编排维度：不是只给视频配一个播放顺序

**A. 故事结构（因果）**：Chapter → Approved Event → Stage/Act → Beat → Checkpoint。可以由玩家选择局部探索/回应分支；所有分支的已确定故事事件仍使用规则权威。一个事件可能仅包含一段音乐，也可能是可操作地图+画卷+人物近景+动画的混合序列。

**B. 时间/并行轨道（感官）**：每一个 Beat 可同时维护：
- World/Actor：游戏地图、站位、NPC 即时动作、控制权；
- Visual/Camera：世界镜头、画卷、插画、角色表情、漫画格、抽象影像/分镜/短视频；
- Text/Calligraphy：语义正确的文字、诗词、手写图像、题字笔划、字幕/阅读历史；
- Audio：音乐主题、环境音、音效、配音、吟诵、静默与跨场景声音桥；
- Interaction：继续、暂停、检查、回答、输入自由问话、动作/返回世界；
- Optional AI：异步局部人物表达/表情/语言变体，绝不阻塞固定剧情。

这些并行轨道由作者设定的 cue/动画标记或媒介完成信号同步。**不能用“每过 3 秒显示下一句”代替字幕与语音的同步**；无配音、语言切换、跳过、失帧时都必须有合理推进条件。

**C. 风格/视点（审美）**：一幕只有一个主要艺术语言，但可以保留其他媒介陪衬。主要媒介可轮流成为“地图操作”“一封书信的文字与笔迹”“一支曲子的情绪”“一张角色精细插画”“一段动作短片”或“完全抽象声画”；不是“3D 角色实时动作+插入 CG”的固定模板。

## 4. 四种舞台空间；同一事件中可混合并切换

| Space Mode | 交互/主角视点 | 适合的文学内容 | Godot 构成 |
| --- | --- | --- | --- |
| **Live World / 内嵌表演** | 仍操作主角，镜头轻微强调 NPC 或环境 | 小事件、自然对白、探索发现、战斗中视觉插入 | RPG Scene + Camera2D + WorldCanvas/Audio |
| **Staged Composition / 平面剧场** | 按事件接管部分输入，保留观察/局部点击/人物选择 | 书法长卷、古籍、人物画、漫画分镜、音乐会、角色关系 | CanvasLayer + 复用组合 Scene 模板 + AnimationPlayer/Tween |
| **Cinematic Sequence / 镜头序列** | 玩家在检查点回应，短镜头间断可互动 | 宏大场面、动作高潮、关键转折、角色亲近与主观镜头 | Godot Scene + 视频短片 + 字幕/声音轨 + Scene 变体 |
| **Subjective / Audio / Abstract / 主观与抽象** | 感知优先，可纯聆听、诗文朗诵、意象动画、梦境交互 | 内心活动、记忆、梦境、修炼意境、诡异悬念 | 声景/动态文字/粒子/Shader/抽象纹样；视频非必需 |

舞台空间与媒介是**正交**的：音乐可以发生在 Live World 或纯声音段；书法可以是 HUD 字效、全屏手札或战斗技能表现；成人关系剧情可以有高精度审定画面，也可由细致声音/文字/人物回应主导（适格成年人物、同意与可跳过优先）。

### 世界与舞台连续性契约

开始演出记录：当前世界位置/场景/人物可见状态、相机/输入/音量/任务投影；作者配置某事件能否中断、是否保留部分操作。退出/跳过/失败统一恢复，且仅由 Host 应用获许可的游戏结果。地图门前进入后应在同一实际场景返回；从一幅画切到另一幅风格也不能悄悄改人物身份或主角知识。

## 5. 表演元素：原子媒介能力，非“每种艺术开发一套游戏引擎”

候选第一批可复用组件（具体选用用作者需求驱动，不要求首版全实现）：

- **WorldCue**：场内表演位置、现有角色动画、镜头交接；
- **IllustrationStage**：全景/肖像/漫画格/分层绘本及局部控制；
- **CalligraphyStage**：真实正确字稿 + 书法图像/笔迹轨/卷轴、缩放检视和文字可读回退；
- **MusicStage**：音乐或吟诵作为主导叙事，分轨/音量桥与事件节点；
- **AnimatedMotifStage**：剪纸、水墨、抽象动态图、粒子与主题音画联动；
- **VideoShotStage**：有界可跳过的已打包短镜头，丢失/不支持时静帧+字幕；
- **ConversationStage**：固定 Dialog Manager 对话/选项，或 Host 受限动态表达的**可选**替身；
- **InteractionCheckpoint**：检查物件、选择个人态度、暂时回到世界或继续阅读。

一个 Scene 模板可以组合多个元素；NPS 不将所有风格参数塞进单一“万能皮肤播放器”，避免对诗文、漫画、音乐造成表达压缩。**通用的是事件/检查点的生命周期契约，不是所有艺术形式的渲染方法。**

### P1 F-G06-01 — 任意艺术 Stage 独立接入的契约

**规范来源：[StageContract.md](StageContract.md)。** Conductor 只识别作者已审核的 Stage Scene/Resource、共同 `prepare/play/pause/resume/skip/abort/cleanup` 生命周期和 `stage_ready/cue_reached/interaction_requested/stage_finished/stage_failed` 等语义信号；每个 Stage 自己拥有书法笔迹、漫画格、音乐小节、动画/影片时钟及本地回退。任何新增媒介都不得迫使 Conductor 增加 `if medium == ...` 或固定 `background/portrait/text/video` 渲染槽位。由 `play_instance_id/beat_id/stage_epoch` 拦截过期事件。首轮运行必测：书法、纯音乐、漫画、动画等本质不同舞台共享外围协议；新增第四媒介时 **Conductor/Host 游戏核心代码改动为 0**。这是**接口约束，不是本 PR 已实现的插件系统**。

## 6. 固定导演与运行时 AI 的两个控制平面

### 默认：Author-Directed / 离线作者编排

制作期可以由 AGI 生成多套艺术资产、音乐、镜头、剪纸动画建议等，**都须经作者验收和权限确认后打包**。运行时根据已经确定的 `event_id`、玩家已获许可的状态与本地配置选用合理变体，完全可复现。关键剧情与大段视频不需要等待模型生成。

### 增强：Bounded AI-Directed / 有界动态编排（未来）

Agent 不能直接任意调用 Godot Node、运行自定义脚本或拼接“播放任何 URL”。只能提出受限 `ExpressionProposal`：
- `actor_id`+知识版本+有效对话轮次；
- 已知 `event_id` 中允许发生的**表达位置**，不能凭空加入主线关键事件；
- `approved_variant_id`、`emotion_tag`、`speech_text`（需审核的自由对话），以及从允许列表中选音乐/画面/镜头；
- 预算、等待上限、请求新鲜度、人工审定的风格/角色身份保护约束；
- validation 失败→固定内容 fallback。任何模型输出都无 world mutation 权限。

“AGI 多样性”的核心是**内容生产**加上**有限智能编排/角色表达**；不是把 Canon 或核心玩法交给没有边界的实时模型。

## 7. 稳定状态模型、暂停/重放/恢复

推荐薄流程状态：`Idle → Preflight → Playing(Beat) → WaitingCheckpoint → Playing / Completing → Restoring → Idle`；旁路 `Skipping / Interrupted / Failed` 均进入同一 `Restoring`。

- **Preflight**：验证授权事件、素材身份/许可证本地列表、资源可读与降级、玩家输入交接；不让先显示 CG 后才发现无法处理主线；
- **Playing**：局部时间轴负责视听同步，不能写 Canon/装备/经济，独立于主线事件消费；
- **WaitingCheckpoint**：允许 player reply/inspect，按**字段和权限**写受许可 Explore 结果或发合法任务命令；NPC free input 可异步失败返回；
- **Skip/Abort**：必须明确停止/恢复镜头、音频、焦点、角色输入；保证章节完成/奖励发放只经 Host 的单次幂等操作，而不是动画最后一帧；
- **Resume**：保存 `event_id`、`performance_revision`、`beat_id`、`checkpoint_id`、可恢复的局部输入；重启时因版本/素材变化降级到已配置安全检查点，不依赖精确视频帧 seek；
- **Replay**：作者允许回看可观看媒体，但不能重复消费剧情、重复发物品/XP，角色关系写入也必须有明确“仅一次”或“重放不改变”规则。

媒体身份与版本要能在存档升级后追踪，不能因更新了画风就让已完成任务重新触发。

### P1 F-G06-02 — 表演结果与 Host 结算的明确分界

**规范来源：[HostOutcomeContract.md](HostOutcomeContract.md)。** Host 持久拥有 `EventActivationId`（一次合法事件触发）、`CheckpointEffectId`（稳定幂等个人操作）、及 outcome/effect receipts；同一事件允许不同 `PlayInstanceId` 媒体重试。Stage/Conductor 的 `PresentationCompleted` 只是媒体完成，**只有 Host `ResolveActivation` 持久化并发回确认才能推进 Canon/奖励**。Skip 根据作者事件声明的策略决定能否由 Host 结算；Abort/Interrupted/Failed 默认 Pending，已获 Host 确认的私有互动持久保留；Replay 只读、无奖励/个人状态重复写入。NPS 丢 ACK 或被强退，必须重新读取 Host 持久 receipts，不得从视频帧或本机 UI 记忆推断事件完成。事故序列/六态矩阵见正式契约。

## 8. 成熟技术优先与替代的判断

**Godot 4.7.2 官方原生：**
- `AnimationPlayer` 可驱动关键帧、音频播放轨和其它动画的播放轨；`Tween` 处理局部平滑过渡，`CanvasLayer/Control/TextureRect/RichTextLabel/Shader/AudioStreamPlayer` 提供画面/文字/音轨组合（官方 Godot 4.7 Animation Track Docs：https://docs.godotengine.org/en/4.7/tutorials/animation/animation_track_types.html）。
- 固定对白**默认保留** `nathanhoad/godot_dialogue_manager` v4.1.0（MIT，Godot >=4.6），其无状态对白编辑器、cue 和 dialogue signals 与“Host 为权威”匹配：https://github.com/nathanhoad/godot_dialogue_manager ；https://store.godotengine.org/asset/nathanhoad/dialogue-manager/ 。
- `dialogic-godot/dialogic` 2.0-alpha-20（MIT，Godot >=4.5）自带可视化 Timeline、背景/角色/音轨及交互：**值得作为成熟导演编辑工具备选**，但目前 alpha 分支自身发布说明承认 breaking changes 与旧存档不兼容，不能未经实际对照就与 Dialogue Manager 双栈叠加或作为最终单一权威：https://github.com/dialogic-godot/dialogic/releases 。
- 视频播放/编解码、字幕、角色立绘分层工具链需在 Godot 精确版本及目标平台实测；只选已审查的插件/转码方式，不承诺默认 MP4 解码和复杂帧精确回退。
- Godot 不自带“覆盖所有艺术形式/互动分支”的完整成熟通用 Timeline Director；`AnimationPlayer` 适合**具体镜头时间线**，分支检查点由薄 Conductor 组织，而不是自行复制所有图形编辑器功能。

**三选一的边界判定**：初版优先 `Dialogue Manager + Godot Scenes/AnimationPlayer`，当真实作者编辑效率不足时可单独评估 Dialogic 作为**替代或拥有单一故事事件区域的插件**；不能提前把两个插件都装进正式 RPG，再用自研适配层解决两种状态机冲突。

## 9. 非目标、验证逻辑与路线

**明确非目标**：定制渲染引擎、从零写通用 NLE/视频编辑软件、统一所有艺术媒介的巨型 DSL、AI 主线自动续写、所有镜头实时视频生成、云端内容服务平台、未授权商业小说改编、完整游戏脱离已有成熟 RPG 基座。

**先完成设计本体而非风格对照**：下一文件 [Authoring Model](AuthoringModel.md) 定义最小 authoring/运行时契约， [Execution Plan](ExecutionPlan.md) 定义从设计到真实 RPG 集成的工作包。G05-A1 原“先出水墨/工笔/厚涂三风格板”的前置门禁被 Owner **取消**；G05 旧样片只保留原型证据，不再以它的具体原创小故事束缚系统架构。审美体验将在真实演出事件的集成验证阶段评价，而非先做风格选型。

**验收层级**：
- **Architecture Gate**：职责唯一、状态安全、媒介自由、作者工具可复用、技术依赖有来源，具体接口待落地；
- **Authoring Gate**：作者无须为每种画风修改 Godot 游戏核心代码，能够在 Scene/资源中替换素材/排轨/声明检查点；
- **Runtime Gate**：含至少纯音乐/书法/人物/动态图不同媒介的真正多轨事件、进入/离开/重放/跳过/离线恢复，游戏状态不双写；
- **AI Gate**：真正可禁用、超时/预算、知识约束、身份与 Canon 隔离，AI-on 附加价值与审核机制独立测量；
- **Aesthetic Gate**：有完整的真实艺术片段供 Owner 审美评判；不预先决定哪种画风最高级、不用 13/13 Smoke 代替。
