> **架构来源与实际实现边界（L4 / as-of，2026-10-31 整理）**：本文件包含历史概念/候选合同，不等于 `main` 已实现的全部功能或今天的任务顺序。当前模块 As-is 需核 [Project View](../../governance/project-view.md)及 Godot 源码，产品已批准范围核 [SRS](../product/game-design/REQUIREMENTS.md)；旧“引擎待选/PR Draft/下一个开发任务”不再派单。Host/Canon/Save、权利与年龄等实质约束仍须遵守。

# 多模态剧情演出的最小职责边界（Godot / Host / 资产管线）

> **状态：架构候选 / UNDER REVIEW，2026-10-17**。受 [产品演出方向](../product/multimodal-performance-direction.md) 与 [演出矩阵](../product/narrative-performance-matrix.md) 约束。此文**不预设已存在的代码模块、已核验视频格式/性能、已获得商业资产许可或 AI 接入授权**。目标是在成熟 Godot 引擎和插件上用尽量少的新代码表达多模态的艺术内容，避免重新发明视频播放器、时间轴/对白引擎、RPG 核心、在线生成平台。

## 1. 权威与责任划分

```text
           【离线内容制作期（非游戏运行时）】
  固定故事与作者事件 → AI/人工分镜与画风选择
     → 插画 / 书法 / 长卷 / 漫画 / 音乐 / 配音 / 视频
     → 人物一致性、文字校对、权利审查、作者批准
     → media manifest + 可分发的确定性素材包
                         │
                         ▼
                 【Godot 游戏运行时】
玩家控制、任务战斗、存档 ◄─ Game State / Host 权威
          │                    │ 已授权的触发事件/只读投影
          └─────────────► Performance Director（轻量编排器）
                                │
        Godot Scene/AnimationPlayer/Tween/Control/Audio/Video
                                │
              预制内容 + 局部交互检查点 + 回到 RPG
                                ▲
      可选：受限 NPC Agent / 动态表现变体（不写 Canon）
```

| 拥有权 | 负责 | 不负责 |
| --- | --- | --- |
| **游戏 Game State / Host（唯一事实权威）** | 章节 ID、任务门槛、战斗/成长/奖励、玩家/人物有效位置、探索/个人状态、存档、触发判断、已观看/已消费事件状态 | 视频帧、字体笔画、美术特效细节、让 AI 台词自证为真 |
| **Performance Director（薄适配/作者编排配置）** | 根据权威事件 ID+上下文投影选择**已审核**媒体片段、组织媒介/风格切换、允许暂停/交互/恢复、通知“演出展示结束” | 定义或覆盖章节 Canon、执行物品/XP 发放、自己复制一套任务系统 |
| **成熟 Godot + 插件** | 实际绘制/播放、时间线动画、图像/UI/文字/音视频、固定对话与输入 | 生成未授权成人内容或替代整体资产来源/剧情决策 |
| **内容管线与制片人** | 内容取舍、原始脚本、镜头目的、审美风格、素材生成/筛选/混合、角色一致性、商业版权、字稿/字幕/音视频 QA | 直接写入玩家存档或改变实时世界状态 |
| **可选运行时 AI/Agent** | 有界 NPC 角色个性对话、可控的局部呈现建议或经过审批的内容变体 | 必需的离线过场、无审批改变世界事实、随意生成完整不可回退的主线演出 |

## 2. 事件与演出契约（逻辑设计；非冻结 JSON/API）

最小语义集，不强行规定第一版必须使用一个全功能数据语言：

- **StoryEventRef**：`event_id`、`chapter_id`、`scene_id`、`canon_view_version`、`enter_condition`；都由游戏状态与已审核叙事内容决定。
- **PresentationTrack**：可排序的演出段/镜头：`segment_id`、`dominant_medium`、`style_family`、`assets`、`subtitle`、`audio`、`transition`、`duration_or_end_signal`，以及可选角色/空间审美锚点。
- **Checkpoint**：`checkpoint_id`、`interaction_kind`（continue/inspect/reply/choice/safe-skip 等）、`allowed_effect_scope`（none / exploration-personal / validated-game-command）、`resumable`。
- **AssetManifest**：`asset_id`、`source_revision`、`license_and_rights`、`character_or_location_binding`、`asset_file_hash`、`media_encoding`、`language`、`fallback_asset`；不含模型密钥、玩家私密 Prompt。
- **PlaybackResult**：`event_id`、`checkpoint_id`、`status`（completed/skipped/interrupted/failed）、`accepted_player_input` 与有效游戏命令结果；**播放完毕不等于通过剧情门槛，门槛仍由 Game State 判断**。

这一逻辑可以先以 Godot Scene、Resource、AnimationPlayer、Dialogue Manager 和少量可配置文件实现。只有多段内容作者实践证实编辑需求，才引入更强大的可视化工具/时间轴编辑方案；不要为了未来复杂度从零开发叙事脚本语言。

## 3. 界面与播放模式（组合优先，不复制 Godot 功能）

| 事件段 | Godot 建议机制 | 明确限制 |
| --- | --- | --- |
| RPG 场景上的细节/反应 | 现成场景 NPC、Camera2D、Sprite2D、CanvasLayer、状态动画 | 不将每次 NPC 交谈都切走到全屏大影片 |
| 卷轴/书法/文字/古籍 | Control + RichTextLabel/Label/TextureRect、字体渲染、Tween/AnimationPlayer/Shader；需要可复制/无障碍的语义文字层 | 图像书法里的汉字不得出现乱码/无意义假字；字体及模型素材许可要可审查 |
| 人物插画/漫画/背景 CG | 纹理、分层画面、动画轨、局部变形/遮罩、输入热点 | 保持人设/服饰/主角可见视角、空间与角色位置锚点 |
| 音乐主导/环境音/配音 | AudioStreamPlayer、音频总线、动态音量/淡入淡出；单独字幕轨 | 不能拿语音作为唯一关键信息通道，不假设运行时生成音乐零成本 |
| 影视镜头/短片 | 版本可验证的视频扩展/官方支持播放方式，按短段切片和互动检查点编排，必要时离线转码 | **格式与编解码器必须在选定 Godot 版本实机验证**；不能假设任何 MP4 在所有平台都可直接播放；长影片不可作唯一断点恢复单位 |
| 固定剧情对白 | Dialogue Manager 与原生 UI；事件 ID 与 Host 状态分离 | 固定剧情不允许模型把“未发生”事件写成已发生 |
| 运行时 AI NPC | 外部有界服务/Host 调用，异步/可取消/超时/禁用/缓存 | 未授权不联网，不接入主线演出关键路径，提示词只可读取权限内人物视图 |

## 4. 演出与游戏状态的正确时序

1. Game State 根据位置、章节和玩家合法行动发出 **approved event ID**。
2. Presentation 从已打包 manifest 读取媒体与作者定稿顺序，检查身份/时空锚点和可用的本地降级路径。
3. Player Control 根据该事件的显式互动模式转入演出、有限动作或继续控制；不允许任意剧情片覆盖游戏状态。
4. 每段音视频/书法/动画播放后遇到 checkpoint：允许继续、查看、跳过、回应；检查点输入如确有世界行动影响，向 Host 发送**受验证命令**，而不是让演出模块直接改存档。
5. 演出完成、跳过、异常或玩家退出时，将状态/检查点交给 Game State；**事件只消费一次、奖励仅规则层发放一次**，重新打开/读档按已定义规则回放/续播。
6. 返回同一可操控世界；摄像机/音乐/位置交接连续，失败也能从静态插画+字幕+音频继续，不要求在线模型补救。

### AI-on 双路径

- **预生成（主线默认）**：制作期可能使用模型，但在发行包里内容确定、离线可播；无需动态生成服务器。
- **运行时变体（可选、独立验收）**：模型只为许可情景提供局部文本、表情/画面/音乐变体或 NPC 角色回复；必须满足人物认知、请求新鲜度、明确调用额度、内容和版权审核、落盘规则与延迟预算。重要故事事实和人物身份不能被替换。
- **失败退路**：关闭 AI、超时、断网、提供商政策限制、图片/视频失败时，全程使用本地预制内容，无黑屏、空对白或主线卡死；不得为玩家私有生成内容暗自联网。

## 5. 最小实施优先级及 Gate

1. 先在 Godot 原始 RPG 上游场景证明**一个场景入口 → 一个多媒体事件 → 一次互动检查点 → 返回同一地图**，状态权威仍由 RPG 提供；停止无必要的 Player/Save/Inventory 自制框架扩张。
2. 做一个跨媒介组合：卷轴/书法/音乐 + 人物精细 CG/配音 + 动态/短片 + NPC 对话，确保均使用成熟控件、单一事件 ID、完整本地 fallback。
3. **确定性/安全 Gate**：打包后断网且无 Key 可体验；视频损坏或文件缺失有可读可听回退；跳过/进程重启事件不会双触发、发放两次；只有 Host 能修改任务/关系授权字段；生成资产缺 provenance/权利审查不进入正式包。
4. **审美/制作 Gate**：实际制作至少两种表达风格明显不同的事件，测出人工修图/转码/审校、角色一致性、实际播放、可交互/可跳过和开发者成本；**Owner 亲自判断代入感、视听连贯性与审美价值**。
5. **Agent Gate（后续单独）**：在上述同一可玩场景中启用/禁用一个真正的 NPC Agent，比较回复身份适配、玩家体验、延迟、授权、合规与成本；不因这个测试晚开展而减损离线演出的产品优先级。

## 6. 状态说明

本文件的接口字段只是设计语言，不是“已实现的协议”。视频解码、字幕/字体、音频混音、动画、素材管线和 AI 模型供应商都需各自依赖与许可验证。当前 PR #24 只落档产品方向和最小工程职责，不建播放器或真实剧情资产，不运行付费推理，不宣称已获商业发行业务许可。
