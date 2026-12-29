# G06 Stage ↔ Conductor 最小契约（F-G06-01）

> **状态：共同生命周期已在Godot实现；下文保留设计约束，具体API/已验证范围见[程序接入](ProgramReadyIntegration.md)及[工作包证据](../../execution/gv001-program-readiness/Documentation.md)。** 补齐 PR #26 独立 Review 的 **P1 F-G06-01**。本文给出任何艺术 Stage 接入 NPS 必须遵守的**共同外部生命周期**，并不规定书法、音乐、漫画、插画、动画内部应使用相同模板；不要求现在自造 Stage SDK、插件系统、叙事 DSL 或媒体播放器。详见 [Architecture](Architecture.md)、[Host 结果契约](HostOutcomeContract.md)。

## 1. 可扩展性的硬规则

**Conductor 只识别 `PackedScene/StageResource`、共同生命周期方法、共同语义信号和明确的能力声明。它不得根据 `medium == "calligraphy" / "music" / "comic" / "video"` 添加逻辑分支、固定槽位或媒体特定状态。**

- **Stage owner**：一个 Godot 场景（其根脚本可实现薄适配）、内部自己的节点、动画、音轨、互动热点、素材解析、媒体时钟和降级选择。只要保持外部契约，就能自由决定“音乐完全没有画面”“书法可以自由放大”“漫画包含多格探索”“动画有内部运动”。
- **Conductor owner**：实例化作者审核并在 manifest 指定的 Stage Scene、传递**只读**事件上下文、设置输入/可见性、将纯语义事件路由至 UI/Host、按 checkpoint/完成条件推进 Beat、统一清理和恢复玩家操作权。它**不**调用书法的写字方法、音频轨的 seek 或漫画的跳格方法。
- **Godot/插件 owner**：Stage 内部复用 AnimationPlayer、Tween、Control/RichTextLabel、AudioStreamPlayer、实际验证的视频播放器、Dialogue Manager 及其它经过核验的成熟组件。只有具体媒介的 Stage 适配器知道自己的构图、歌词或镜头时钟。
- **Host owner**：授权世界事件、检查点状态及命令结果；不读取/写入字画的样式数据。表达内容与不可变主线事实分开。

## 2. 一个 Stage 的最小调用接口（逻辑签名，不是冻结 GDScript API）

| 方向 | 事件/方法 | 语义与结果 |
| --- | --- | --- |
| Conductor → Stage | `prepare(readonly StageContext, ResourceRef, CheckpointSnapshot) → accepted / not_ready` | 验证该 Stage 需要的本地资源、角色/地点 identity anchor、字幕与 fallback；准备可异步；**只在 Stage 发 `stage_ready` 后能播放** |
| Stage → Conductor | `stage_ready(play_instance_id, beat_id, stage_epoch)` | 当前版本且仍有效的实例已预热，无世界写操作 |
| Conductor → Stage | `play()` | Stage 持有自己的时钟、演出媒体与其声音；发 `stage_started`，并自行决定何时到 cue/checkpoint/正常结束 |
| Conductor → Stage | `pause() / resume()` | 有暂停能力的 Stage 停/继续所有内部可暂停媒体与自身交互计时；不支持精准寻址时明确声明能力、使用逻辑 checkpoint 恢复 |
| Conductor → Stage | `skip() / abort(reason)` | 停止当前媒体及交互，发**有区分的终止通知**；**Stage 不提交章节消费和奖励**。Skip 的主线后果只能由 Host 的事件策略决定 |
| Conductor → Stage | `cleanup()` | 幂等且可重复的 Stage 自有媒体/字幕/连接资源回收；由 Conductor 另行恢复 RPG 的输入、摄像机、音频总线/focus。调用两次不会多发信号或残留音频 |
| Stage → Conductor | `cue_reached(cue_id, payload)` | 自身时间轴关键节点：用 cue ID 作为**语义标记**；不会被 Conductor 解析成书法笔划/视频帧/音符指令 |
| Stage → Conductor | `interaction_requested(checkpoint_id, allowed_kind)` | 到达经作者声明的互动点，**停/保留相应媒体、等待输入**；Conductor 只负责路由与 Host 结果，不自行更新世界 |
| Stage → Conductor | `stage_finished(result)` | 本 Stage 媒体层按声明的结束条件完成，**不代表**玩家已确认或 Host 事件已消费 |
| Stage → Conductor | `stage_failed(reason, fallback_ref?)` | Stage 局部资源/解码/播放失败；由作者预设的本地 fallback Stage/静帧/字幕处理，或把事件留在 Host 未完成状态；不得静默推进 Canon |

所有事件含 `activation_id`、`play_instance_id`、`beat_id`、`stage_epoch` 或等价关联字段；`stage_epoch` 在本地重建/切换实例时递增，**迟到 cue/互动/完成/AI 回调必须被丢弃**。这些是概念标识，具体命名/载体由实现阶段决定。Conductor 只消费作者批准且与当前实例匹配的 Stage 回报，不能接受 Stage 直接请求任意文件、网络 URL 或未声明的任意 Host 命令。

### 能力声明与媒体进度所有权

Stage 只向外声明 `pause_supported`、`resume_granularity`（beat / checkpoint / media-position，默认 checkpoint）、`requires_focus`、`can_request_interaction`、`fallback_stage_ref` 等最小能力；**不需要**通用化所有视频/音乐/文字属性。Stage 自己维护时间轴、笔画、格位、表演完成信号、资源读写和内部恢复；Conductor 最多保存逻辑 `beat_id/checkpoint_id`，不要求媒体解码器跨重启精确恢复到某一帧。

**异步状态机：**
```text
Detached → Preparing → Ready → Playing ⇄ Paused
                            │         │
                            ├─► WaitingInteraction ─► Playing / Finished
                            └─► Finished / Skipped / Aborted / Failed
                                                │
                                                ▼
                                          Cleanup → Detached
```

- `StageReady` 和 `StageStarted` 是不同事件；preflight 缺素材时 Conductor 优先实例化本地 fallback，而非解锁空 UI。
- 进入 `WaitingInteraction` 后只有当前 `checkpoint_id` 的授权回应能继续；提交 Host 指令前不得据选项改变 Canon。
- 各终态互斥、单次上报；Stage 一旦终结，旧 cue 不能再次派发。
- Skip、Abort、Failure 与 Completed 不等价。Stage 结果和 Host 结算的区别见 [HostOutcomeContract](HostOutcomeContract.md)。

## 3. 四个本质不同的 Stage，必须共享**同一外部协议**

| Stage 内部的独有艺术语言 | 自己如何完成 | 外部共同协议 |
| --- | --- | --- |
| **书法/手札**：准确语义文字 + 字稿/笔触+纸张/卷轴+可放大热点 | 作者配置书法 Scene 决定逐笔、翻页、查看、字体语义层和退出时机；可以等待玩家读完 | 发 `stage_ready/cue_reached/interaction_requested/stage_finished`；无需改 Conductor |
| **纯音乐/声音叙事**：有意不显示画面，以声音/静默和可控倾听节奏推进情绪 | Stage 自己掌握音频轨/小节、音乐 cue、循环等待与字幕/文字回退 | 同一协议；没有视觉图像/人物节点也合法 |
| **插画/漫画/长卷**：多格排版、空间探索、局部特写与画卷滚动 | Stage 自己有多格/热点/镜头、开放读画次序，不要求单一 `background` | 同一协议；Conductor 不识别格子/卷轴内部对象 |
| **动画/视频/动态意象**：内生运动、音画同步、短镜头与分段播控 | Stage 自己管理 AnimationPlayer/视频解码、暂停/短片不可 seek 时 fallback，必要时报告 cue | 同一协议；媒体缺失只影响局部 Stage，不更改 Host 规则 |

**用例可反证**：先运行书法、音乐和漫画三种 Stage，然后让另一个作者**新增第四种动态动画（或完全不同的乐曲图谱/皮影）**。提交应只改新增的 `.tscn`/资源/必要的单独 Stage 适配器、作者的表演配置与素材 manifest；**`Conductor`、Host Canon、RPG game state 源码改动数量必须为 0**。若新增媒介要求修改 Conductor 的 `match medium`，说明设计失败，不能以“现在媒体都能播”认定通过。

## 4. 具体结果验收（设计约束，尚未运行）

1. 书法事件真实显示准确汉字，能放大、查看某个字/印、可阅读文字 fallback；不是把书法当成不可操作的底图。
2. 音乐是**主导事件**：黑屏/极简画面下仍有叙事意义，玩家能主动继续/暂停/重听；没有角色头像或人物台词仍成立。
3. 漫画/插画支持分格、局部探索/阅读次序或热点，不能只替换一张平铺背景。
4. 动画表现**真正内部运动**、音画 cue 同步、暂停/跳过并能在失败时回退；仅透明度闪烁不算完整运动媒介验证。
5. 同一 RPG 世界可进入并返回任何类型 Stage，**关 AI、断网、资源缺失**时不失去固定剧情事实，恢复后没有失焦/黑屏/重复消费剧情。
6. 作者不用先准备“同场景三画风对照板”；以上属于未来 **媒介能力验收**，非提前选美术风格。

## 5. 与成熟工具的边界

一个 Stage 可以是直接 Scene + Godot 动画轨，也可以包装某个经版本验证的成熟插件；它们都只以此**薄的生命周期与语义信号**接入。避免封闭抽象：不发明 `draw_calligraphy`、`music_pitch`、`set_portrait_background` 等中央指令；不造第二套 timeline 或通用编辑器。若外部成熟工具无法满足 Stage 层要求，先评估其作者制片/导入方式，再局部编写媒介特有 Node，而不是膨胀通用 Conductor。
