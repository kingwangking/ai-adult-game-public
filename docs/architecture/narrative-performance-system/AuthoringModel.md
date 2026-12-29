# G06 — NPS Authoring Model：事件语义、导演谱、媒体编排与互动契约

> **状态：下文为设计语义草案；当前可执行Resource/Scene绑定及恢复合同见[程序接入](ProgramReadyIntegration.md)**。依赖 [Architecture.md](Architecture.md)；作者首先继续使用 Godot 编辑器的 Scene/AnimationPlayer/Dialogue Manager，而不是被迫编辑一套从零发明的表演脚本语言。下述字段仅为最小数据契约和跨团队协作语义，**不是已确定的持久 JSON Schema 或 GDScript API**。

## 1. 核心抽象（六种而非 26 类播放器）

| 概念 | 唯一拥有的内容 | 与其它概念关系 |
| --- | --- | --- |
| **Story Event（故事事件）** | `event_id`、参与者、地点/章节/世界时点、已确定事件事实、触发条件和有权发出的命令 | 由 RPG Host/剧情权威拥有；无“水墨”“视频”等渲染属性 |
| **Performance Edition（作者审定的表演方案）** | `performance_id`、适用事件版本、主角叙事视角、所选择的舞台空间、审美意图和艺术身份锚点 | 同一 Event 可以有数个作者审核 Edition；运行时只能在已打包、已授权 Edition 中选择 |
| **Act / Beat（幕/节拍）** | 某段的叙事目的、段落主导媒介、并行 cue、结束条件与下一个节点 | Beat 是“语义连续单元”，不要求固定秒数；每 Beat 可调用多个 Godot Scene/动画/音频轨 |
| **Cue（表演提示点）** | 视觉/声音/文字/Camera/World 的细粒度同步：开始、关键帧、完成、暂停或切换条件 | 优先由 Godot AnimationPlayer key、Marker、信号与音频完成事件承载；**不是自己写 NLE 编码器** |
| **Interaction Checkpoint（参与节点）** | 当玩家可看/听/停/读/查/答/行动、允许结果写入哪个状态分区和下一 Beat | 只在 RPG Host/Exploration ACL 验证后发合法命令；不能让模型/播放器直接写世界事实 |
| **Media & Identity Manifest（素材与人物/空间身份）** | 资源 ID、版本/哈希、版权/来源、艺术风格、人物/环境锚点、语言、fallback、格式 | 每种艺术形式按自己的 Scene/资源表达；manifest 解决发现、替代和权限，不规定唯一视觉模板 |

**不可混淆**：
- 一段歌曲可以占据完整 Beat，即使没有画面；一首诗歌可能自己就是整个 Event 的主体；
- 一部短视频可以占一个 Cue 或 Beat，但绝不天然控制完整事件状态机；
- 多风格的同一 NPC 图像依靠共同 `character_id`、服饰、器物、年龄/体貌、声线锚点识别；
- AI 生成的“演法建议”属于生成/编辑建议，不是新 `ApprovedEvent`。

## 2. 从小说到表演的内容映射

作者可先用自然语言把小说片段标注为：

1. **故事事实**：本章已经发生、谁知道/看见了什么；哪些信息是 NPC 猜测/传言，不是事实；
2. **体验意图**：玩家应感到震撼、困惑、亲近、孤独、兴奋、被注视、认同、压抑等；
3. **叙事位置**：主角此时在哪、看向谁、是否有身体控制，谁与主角交互；
4. **最适合表现的艺术语言**：书写/吟唱/绘画/音乐/动作/镜头/交互及互相支撑的形式；
5. **不可替代的信息**：缺声音时字幕如何表达、缺视频时什么静态序列保留事实；
6. **可变量**：个人关系/表情/口吻/局部风格变体是否允许改变；
7. **制作版本**：谁创作/AI 制作或辅助/工具/版权/可打包状态及人工审校。

这些标注属于**制作期思考工具**。允许诗词手札、影像、声画抽象等艺术形式拥有专用设计稿；不应都被挤进“背景+人物立绘+字幕”统一模板。

## 3. 示例：原创“无字信”的导演谱（说明语义，不是可执行 Schema）

```yaml
story_event:
  event_id: mist_ferry_entrance
  canon_version: c1-v1
  fact_owner: game-host
  immutable_facts:
    - "旧钟鸣响"
    - "守卷人与主角见面"
    - "信件出现且朱印可见"
  permitted_explore_effects:
    - "npc.lin_tinglan.personal_response"

performance:
  edition_id: mist_ferry-premade-v1
  based_on_event: mist_ferry_entrance
  offline_fallback_required: true
  player_role: protagonist
  character_anchors: [lin_tinglan-v1]
  space_anchors: [mist_ferry_gate-v1, bell-v1, seal-v1]
  acts:
    - beat: gate_world
      stage: live_world
      focus: "玩家发现钟声"
      cues: [camera:gate, audio:rain-to-bell, text:landmark]
      next: scroll
    - beat: scroll
      stage: staged_composition
      focus: "地点的大地尺度与历史感"
      dominant_medium: long_scroll_calligraphy
      scene: res://performances/mist_ferry/scroll_stage.tscn
      cues: [visual:brush-title, audio:motif-into-silence]
      checkpoint: observe_or_continue
      next: character
    - beat: character
      stage: staged_composition
      focus: "人物第一次看见主角"
      dominant_medium: portrait_and_voice
      scene: res://performances/mist_ferry/portrait_stage.tscn
      cues: [visual:face-and-eye, audio:voice-line-01]
      checkpoint: reply_or_listen
      next: letter
    - beat: letter
      stage: staged_composition
      focus: "主角亲自查看一封手札"
      dominant_medium: calligraphy_and_object
      scene: res://performances/mist_ferry/letter_stage.tscn
      checkpoint: inspect_seal_or_continue
      next: bell
    - beat: bell
      stage: subjective_abstract
      focus: "听觉先于景象的异变"
      dominant_medium: soundscape
      scene: res://performances/mist_ferry/soundscape_stage.tscn
      cues: [audio:bell-sustain, visual:ink-abstract]
      next: response
    - beat: response
      stage: staged_composition
      focus: "角色等待主角决定如何回应"
      scene: res://performances/mist_ferry/response_stage.tscn
      checkpoint: choose_personal_response
      next: back_to_world
  checkpoints:
    choose_personal_response:
      choices: [keep, ask, silent]
      writes: exploration.personal_response
      never_writes: [canon, loot, combat, faction]
      commit_via: validated_host_command
  cleanup:
    restore: [gameplay_input, world_camera, world_music, interaction_focus]
    completed_once: mist_ferry_entrance
```

生产实现不需真的读取这段 YAML：可以用单个 `PerformanceDefinition` Resource 把 Event/Beat/Checkpoint 关系指向作者绘制的 `.tscn`，或在早期直接以一个 Scene 配若干标记构成。选择一种对作者最友好的表示，在第二个不同题材事件证明复用后才抽象；避免任何 DSL 先于实际内容需求成为产品主角。

### P1 F-G06-01：每段以统一 Stage Scene 引用接入

无论是书法、音乐、插画、漫画、动画或其它未知媒介，作者配置的每个 Beat 都必须能引用一个或多个 **Stage Scene/Resource**；`dominant_medium` 只供作者/目录理解，**不是中央 Conductor 的媒体类型 switch-key**。所有 Stage 只通过 [StageContract.md](StageContract.md) 的共同语义生命周期/能力声明连接，内部音轨、画布、笔画、分格和时间轴完全独立。新增媒介不改 Conductor/Host。


## 4. 时间系统：故事顺序、媒体长度、玩家阅读三种时钟

同一 Beat 内的时间不总是影片秒数：

- **Story logical clock**：决定先后、节点、检查点、权威事件结果；不以 30fps 视频帧决定“任务成功”；
- **Media playback clock**：音乐、朗诵、动画、短片、字幕时间码；使用 Godot 现成节点/标记，处理暂停、音频播放完成和 seek 限制；
- **Player reading/agency clock**：玩家停在一幅字画上多少秒、何时回复、是否放慢台词、检查细节/返回世界。不能因为图片背景动画播完就强迫跳下一个段落。

**同步策略优先信号/标记与明确的完成条件**：音频段落以音乐 cue 或人工可继续作结束；字幕由真实台词/译文跟随而非拍脑袋固定秒数；动画可以自由循环直到选择，不能用循环播放状态卡死游戏。

## 5. 版本、变体与多审美的真实自由度

每个 `Performance Edition` 可按条件选用不同 `VariantSet`，条件仅允许读取已批准状态投影（语言/无障碍选项、场景天气、角色已确认个人关系等）。

- **Variant 不是滤镜**：一段故事可以有“水墨长卷讲地理”“木刻版画讲历史”“声景讲幽微感受”等完全不同导演方法。每种版型可引用不同 Scene、媒体与时间轴，而不强求同样槽位/时长。
- **人物/地点 identity anchor**：改变画法时，同一个人必须身份、成年资格、主要标志与可信关系连贯；不同角度地点地标对应真实地图与当前章节时点。
- **资产 Manifest** 的最小必需语义：`asset_id`、`revision`、`media_type`、`style_family`、`character_ids/location_ids`、`source/provenance`、`license_review_state`、`file_hash`、`locale`、`fallback`。此列表是职责约束，不是具体仓库存储格式。
- **人类作者选择权**：多套变体可以是导演对不同人物的固定“出场风格”，也可以是对当前情绪的不同演法；用户在设置里切换部分审美偏好是未来可评估功能，不能默认让 Agent 随机改作者重点镜头。

**不允许**未审核的网络 URL/未清关美术进入发行 manifest，不允许在运行时凭一条模型回复破坏固定剧情角色身份。

## 6. 互动与游戏规则之间的契约

| 输入 | NPS 可以做 | 必须委托给游戏 Host |
| --- | --- | --- |
| 继续、暂停、跳过、字幕、放大书法 | 调度媒体、调节自身声音/镜头、转场 | 若需改变章节消费，仅由 Host 判定 |
| 检查密信朱印 | 展示获授权图片/描述、标记玩家已观察此展示节点 | 提交 `InspectEvidence` 合法命令，写入 Explore/已发现知识 |
| 回答人物或沉默 | 记录经确认的选项，更新表现形式/请求受限对话 | `ReplyToCharacter` 经权限验证写角色个人认识 |
| 战斗释放技能触发 CG | 播放已授权艺术镜头与音效 | 判定技能命中/冷却/资源消耗、经验物品奖励 |
| AI NPC 主动回应 | 展示验证过的表达文本和局部表情/声音变体 | 提供角色可知上下文、审查动作建议、保存个人历史 |
| 主线剧情播放结束 | 发 `PresentationCompleted`、恢复输入 | 应用幂等事件推进、记录已消费奖励/必要位置 |

**skip 不等于漏发合法剧情结果，replay 不等于允许重复拿奖励，abort 不等于保留黑屏/锁住输入**。所有检查点必须明确：可重放？可再次影响个人状态？重启落在哪里？它是纯展示还是合法的游戏指令？

### P1 F-G06-02：展示回报≠权威业务结果

`Completed / Skipped / Aborted / Interrupted / Failed / Replay` 的完整 Host-owned 转移矩阵见 [HostOutcomeContract.md](HostOutcomeContract.md)。检查点写入依 `EventActivationId/CheckpointEffectId` 幂等确认；本地 UI 未得到 ACK 就查询原 effect receipt，不得重新生成另一个可收费/可加好感请求；**已确认个人探索效果在中断/跳过后仍保留**。Skip 只跳媒介，能否推进取决于事件预设跳过策略与 Host 验证；Abort/Failed/Interrupted 默认 pending；Replay 只读。播放最后一帧本身不代表 Canon 已提交。

## 7. 资源与安全配置（第一版只选必要项）

- 首版作者编排数据应靠 Godot-native Resource/Scene + AnimationPlayer，固定对话靠一个实际已锁定的 Dialogue Manager 版本。保留 Resource UID/场景路径/字幕 ID 对应性，不自建跨引擎数据库。
- 音画素材本地化/权限/体积需提前评估：长篇若每章很多长片，安装包、内存、磁盘 I/O 会快速扩大；短镜头、可复用人物声音/主题音乐和事件局部渲染应作为默认策略，不预设用 CDN/生成服务器解决。
- 长片与动态资源断点恢复只保证从逻辑 Beat/Checkpoint 恢复；不会在本版承诺准确恢复到某一视频帧。
- 需要实际对照有字幕/无声音、减少动效、低分辨率、低性能或视频缺失的回退表现，不能把一套声音/画面当成玩家唯一能理解的线索。
- 制作期记录合规/版权/角色设定的来源，不保存模型密钥/用户私有对话到公共 manifest。

## 8. 制作工作流与两种角色

**作者/导演**：写清剧情事实与玩家体验意图 → 从 26 类矩阵挑媒介（非强制分类）→ 选舞台空间和风格/人物标识 → 设计 Beat 和检查点 → 让 AI/人工生产并人工筛选素材 → 在 Godot Scene/AnimationPlayer/Dialogue Manager 中编排 → 一键局部预览/修错字/调音画 → 加入游戏事件 → 真机验收。

**工程/Agent**：维护可复用 Scene 模板、验证 manifest/资源与版权状态、游戏世界触发/退出/存档连接、错误回退和构建；Agent 可提供演法方案候选，但**默认最终媒体与片段节奏由作者确认**。故事事件的意图和“玩家此刻感到什么”优先于工程技术优雅。

## 9. 不应通过“风格对照板”来判断架构是否成立

Owner 已取消先做水墨/工笔/厚涂三版本对照作为开工前置。G06 要证明的**首先是作者能在一个工程里编排各类表现、自由组合并保留交互与可恢复性**，而不是哪套视觉风格“获胜”。**美学判断仍需发生，但在有实际内容的演出实例形成后进行**。

详见 [Architecture](Architecture.md)、[Execution Plan](ExecutionPlan.md)。
