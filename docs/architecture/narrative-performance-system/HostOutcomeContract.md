# G06 事件结算与中断恢复契约（F-G06-02）

> **状态：设计级 Host/NPS 握手 / NOT IMPLEMENTED / 2026-10-17。** 解决 PR #26 独立 Review 的 **P1 F-G06-02**：播放器结果与游戏事实不是同一个事务；跳过、强退、中断、失败或重复观看不得产生双写、丢已确认个人行为或让 AI 成为 Canon。**Host 包含本地离线 RPG 的持久 Game State，不代表必须依赖在线服务或模型**。具体数据库/存档技术选型不在 G06 里冻结。

## 1. Host 持有三个稳定身份与耐久结果

| 逻辑身份 | 谁生成/持有 | 解决的问题 |
| --- | --- | --- |
| `EventActivationId` | **Host**：一次合法“触发剧情事件”的持久身份；可跨关闭/重启/重试保留，适用固定 `event_id/chapter_version` 和玩家存档 | 避免玩家读取存档/重启时变成第二个剧情事件；只有 Host 决定是否生成新 Activation |
| `PlayInstanceId` | Conductor 请求，Host/本机演出会话登记；同一 Activation 可有多次播放尝试，`Replay` 明确为只读观赏会话 | 区分播放器尝试、旧信号/AI 回答、媒体已经结束与世界事件已结算，**不能用它作为奖励去重依据** |
| `CheckpointEffectId` | Host 依据 `activation_id + checkpoint_id + stable_action_key` 生成/校验（或等价稳定持久标识）；每次真实选择/行动有唯一业务身份 | 玩家已点击“检查朱印”但客户端没收到回执又重试时，Host 查得相同结果，不能多记一次好感或多触发任务 |

另有持久 `EventOutcomeReceipt` 与 `CheckpointReceipt`：
- 每条 receipt 至少记录 `activation_id/effect_id`、已验证的行动类型、权限范围、`applied/rejected`、权威效果/结果版本、幂等关联；**先由 Host 提交与落盘，再向 NPS 回确认**。
- `activation.status`、已经确认的 Explore 操作、已完成/未完成的故事任务和奖励资格都应由**Host 持久投影**提供，不能用 Scene 内存、AnimationPlayer 最后一帧、媒体进度或模型建议当成成功来源。
- 玩家可能先提交私人回应、媒体播放一半后退出；**已经持久接受的回应保留**，未获 Host 确认的回应只能重新确认/丢弃，不能“推测应该成功”。

## 2. 两种彼此独立的结果

1. **PresentationOutcome**：Stage/Conductor 已展示/跳过/中断/播放失败哪个段落，以及用户实际发过的合法请求。它是**显示层结果**，不能表示经验、奖励、NPC 历史或主线事件消费。
2. **HostEventOutcome**：Host 根据事件前提、玩家合法命令和该事件的**预设跳过/完成策略**，决定是否把 Activation 变成 `committed`，并使章节、物品、奖励等**一次性**生效。其 receipt 才是唯一结算依据。

**握手时序**：

```text
RPG trigger ─► Host durable activation_id/status=PENDING
              └─► NPS CreatePlayInstance(activation_id, approved_event, read_view)
                   └─► Stage prepare/play / optional CheckpointRequest
                        └─► NPS SubmitEffect(effect_id, allowed command)
                             └─► Host validates + durable checkpoint receipt
                                  └─► NPS accepts receipt / UI reflects accepted effect
             ┌─────────────────────────────────────────────────────────┐
NPS presentation complete/skip → Host ResolveActivation(activation_id,
                                  resolution_intent, expected_host_version)
             └─► Host atomic validation + apply-once story/reward + durable receipt
                  └─► NPS cleanup + world input/camera/audio restored
```

- **NPS 未收到 ACK 不得显示“奖励已持久获得”**。网络/进程中断时查询 Host receipts（即使 Host 是本机存档服务也一样），不能以超时重试生成新的 effect ID。
- `ResolveActivation` 重试必须用**同一个 activation_id 和 resolution intent** 幂等查询/复用结果。不同 outcome intent 竞争时，Host 持久化的最终状态优先；已 `committed` 不允许再次完成，不会再发奖励。
- `CheckpointEffect` 与 `ResolveActivation` 是两个业务事务：已确认的探索检查点独立保留；最终故事推进由另一个 Host 操作提交（可在单一权威存档内实现，不要求分布式事务）。

## 3. Skip/Abort/Replay 的预定义决策，而非播放器自行猜测

每个作者审定的 `ApprovedEvent` 必须声明跳过策略：
- `SKIP_AND_RESOLVE`：玩家可跳过**展示**，Host 仍按固定剧情事件合法完成，显示必要的事实摘要；不能凭跳过伪造需要玩家实际达成的战斗/任务条件。**强制检查点**未完成则 Host 拒绝并引导最小交互/返回相应检查点。
- `SKIP_DISPLAY_ONLY`：只跳过当前舞台/媒体，返回玩家控制或安全检查点；Activation **保持 Pending**，绝不因影片被跳过而自动结束故事。
- `NOT_SKIPPABLE_YET`：事件关键可操作环节暂不可跳，用户仍可以暂停/安全退出；“不可跳”由作者与可访问性策略审视，不能用长影片逼迫无意义等待。

**Outcome transition table**（已 Host 确认的 Explore 效果不因为播放状态回滚）：

| 用户/媒体结局 | Play Instance 的表示 | Activation / Canon/奖励 | 已确认的 Checkpoint 效果 | 未确认的用户输入 / 播放缓存 | 恢复/回放 |
| --- | --- | --- | --- | --- | --- |
| **Completed（自然完整播放）** | `PresentationCompleted`，仅报告 Stage 已展示完 | NPS 请求 `ResolveActivation(COMPLETE)`；**只有 Host COMMITTED receipt** 才推进、发一次奖励；否则保持 Pending | 永久保留 Host receipt | 未 ACK 不推断成功；允许询问/重新提交相同稳定 Effect ID | ACK 后安全返回 RPG；下一次重试查 receipt |
| **Skipped（主动跳过）** | `PresentationSkipped` 与具体位置 | `SKIP_AND_RESOLVE` 由 Host 检查条件后可以 COMMITTED；`SKIP_DISPLAY_ONLY` 保持 Pending；不能默认跳过就完成 | 保留已确认行动；未访问的可选检查点**不自动发生** | 未提交/未确认行动不被编造 | 显示必要故事摘要/最小检查点或回主世界；Host receipt 优先 |
| **Aborted（主动安全退出/中止）** | `PresentationAborted`，释放 Stage/镜头/输入 | 默认 Pending，不提交新 Canon/奖励；特殊退出政策必须在 Event 明示并由 Host 判定 | 已确认的探索/私人回应保留 | 放弃未提交 UI 草稿；已提交但 ACK 未知则查询 receipt | 再次进入从 Host 允许的 checkpoint 恢复 |
| **Interrupted（崩溃/强制退出/断电）** | 可能**没有**终态回报；Conductor 内存丢失 | Host 最近一次**持久** activation/任务状态是真相；提交后崩溃仍是 COMMITTED，提交前仍 Pending | 按 Host receipt 保留 | 不能从媒体播放百分比推断成功 | 重启用 durable activation/receipts 和 approved version 决定恢复/安全 fallback |
| **Failed（素材丢失/解码或 Stage 失败）** | `PresentationFailed`，要求本地 fallback | 若本地备援保持关键事实/必要互动，可继续走正常完成/跳过规则；否则 Pending，绝不能失败自动解锁奖励 | 已确认的效果保留 | 未确认指令不推断生效 | 静帧+文本+字幕/音效等本地 fallback；不能联机生成救场 |
| **Replay（回看已知媒体）** | `PresentationReplay`，只读演出会话 | 激活为**历史只读**；不调用新 ResolveActivation 或重放任务/奖励，Canon 保持 | 原 receipts 只展示，不再次写入 | 新的私人输入不提交世界写入；如需新互动，需另启由 Host 明确授权的**新个人交互事件** | 可重播媒体和字幕，不重复消费剧情 |

**区分 Abort 与 Skip**：Abort 不自动推进故事；Skip 是否推进必须受 ApprovedEvent 策略和 Host 校验。**区分“视频最后一帧已经出现”与“Host 事实已经落盘”**：失去后者不能声称章节完成。**区分 Replay 与新探索会话**：重复观看不能重复获得状态写权。

## 4. 事故序列（设计约束，需要后续精确源码 Gate）

| 故障注入点 | 必须成立的耐久结果 |
| --- | --- |
| **已经 InspectEvidence 获 ACK，随后按 Skip 并重启** | 同一 `CheckpointEffectId` 可查到已应用一次的发现；跳过是否最终消费 Activation 由 event skip policy + Host 决定；绝不能重复发现/领道具 |
| **个人回应 Host 已确认，播放中途进程强退** | 私人响应 receipt 保留并在重启场景/角色视图中可见；未完成主线依旧 Pending；Conductor 的 UI 记忆丢失不影响 receipt |
| **播放到最后一帧但 ResolveActivation 尚未被 Host 提交即崩溃** | 事件仍 Pending，没有奖励；重启恢复到安全 checkpoint/说明处并可重试**同一 Activation** |
| **Host 已 COMMITTED 和发奖，NPS 未收到 ACK 即崩溃** | 重启查询 Host 原 receipt，**绝不**二次应用奖励/章节进度；新 NPS 只恢复 UI/世界控制 |
| **已经完成的剧情从回放列表打开** | Replay 只读，不允许请求 `ApplyCheckpoint`/新 ResolveActivation；如需自由问 NPC，创建独立个人互动 Activation |
| **离线模型返回过期候选台词 / 视频损坏** | 过期结果舍弃或展示已审定 fallback；Host 状态只由合法玩家行动/剧情命令更新；坏素材不能变成“直接通过” |
| **用户连续点击同一回应 / 断网时重复提交** | 基于同一 activation+effect 关联键幂等读回原 receipt；并发/过期提交拒绝或统一归并，无重复个人状态增量 |

## 5. 不要求从零实现数据库，但需要后续真实验收

现有 RPG Save/Host 是唯一事实拥有者；设计期仅确定**身份、幂等、提交/确认、状态恢复**语义，不预先选择 SQL、事件存储、文件格式或在线账户架构。真正落地时用持久存档和可注入崩溃/重启的完整路径验收以上事故序列，明确确认/文件写入的可靠性，而不能只用普通单进程 Unit Test 或 Mock `completed=true`。

**分层检查**：Stage 自身只知道如何停止视觉、音轨、文本与媒体；Conductor 只知道回到玩家控制与提交 Host 请求；Host 独自决定业务结果。任何 `stage_finished` 对应的自动任务推进或“播放结束必发奖”都应当被禁止。
