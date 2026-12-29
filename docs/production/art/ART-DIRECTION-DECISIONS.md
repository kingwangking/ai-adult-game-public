# 美术方向决定与否决台账｜已定原则优先，不用素材代替决策

> **ART-DIRECTION-DECISIONS / HISTORICAL_DECISION_RECOVERY / G1_CHARACTER_STYLE_SCOPED_APPROVED / G1_WORLD_AESTHETIC_CANDIDATE_NEAR_TARGET / PLAYABLE_WORLD_PENDING，更新 2026-11-03。** 本文从现行 SRS、产品决策、历史 #57/#83/#109/#130/#134/#143 与对应**审查结论**提取跨生产者应继承的规则、局部审美裁决和失败反例。是一次**决定事实回收**，不是旧原图/动画/图集的素材验证，也不是给所有艺术方案再次投票。生效的具体产品边界始终以 [SRS](../../product/game-design/REQUIREMENTS.md)、[多媒介表现规范](../../product/game-design/MULTIMODAL-ART-STANDARD.md)、Owner 最新明确决定为准。

## 跨角色顶层产品与艺术总愿景图：GAME-VISION-001

WEB-ART 应 Owner 指示，将原《多模态剧情演出系统·让小说世界真正活起来》统一命名为 **[GAME-VISION-001 / GV-001](../../vision/GAME-VISION-001.md)**，作为 Design + Art 共同的顶层体验/美术图像权威；采用原图 SHA-256 验证跨 Library/本地副本。此为愿景权威，不代替受批 GDD/SRS 的详细执行合同或年龄/版权边界；图片实际运行/世界完整性仍需逐阶段验证。

## 2026-11-02 当期 Owner G1 决定与失败归档（优先阅读）

**[G1 Owner 决策与世界试验失败全记录](G1-20261102-OWNER-DECISIONS-AND-WORLD-FAILURES.md)**：Owner 已选定“符合《凡人修仙传》题材的具象写意国风可玩世界 + 具象精美国风 2D 人物/演出”的**方向**，并已认可一张真实图片的**人物风格参考范围**（不是最终角色 Model Sheet 或全局 Golden）。**俊美人物及仙侠重点镜头须进一步精美**；自然光影必须有，但不转 3D/复杂 2D 模型/重型动态渲染。整体仍以具有完整基础玩法的 2D RPG 世界承载沉浸式演出；#149 限 CH0001–0010。

**2026-11-03 最新 Owner 审美反馈：世界风格的正向候选已基本接近目标。** Owner 重新指定一张“多层转化美术试验板-3”，确认其**精美度、复杂的色彩与构图、写意意象**取得了较好平衡；在其后的试验中刻意加强意象却损失较多精度，收益不足。原图已保存受控 Library（Reference `G1-WORLD-AESTHETIC-BALANCE-V01`，SHA-256 `d2f2b964731930a1b1c1f0317d4844659cbd791132f92cc9d4cabaf7326a9e8a`），详见新文档 §3.1。**审美基本达标 ≠ 可持续行走的 2D RPG 地图、全局世界 Golden 或游戏内验证通过。** 之前明确失败的四类问题仍保留：**WF-01 静态绘景不是连续可走地图；WF-02 没有抓住《太吾绘卷》的题材写意或简化过度；WF-03 堆砌细节缺探索结构；WF-04 小人与已选精美国风人物造型割裂**。反例已保留原图、私有路径与真实 SHA。下一步在不牺牲美感与构图丰富度的前提下，让空间真正可玩；无需重新投票画风。

**2026-11-03 Owner 找回旧多模态演出完整结构（已归档）**：用户提供历史《多模态剧情演出系统·让小说世界真正活起来》海报，要求**除了把像素 RPG 地图美术替换为当前具象写意国风 2D 手绘，其余整套“探索/战斗→触发过渡→多媒介多美术演出→返回可玩世界”、媒介形式库、内容选型矩阵和 AI 分层定位完整继承**。旧图经私有 Library 保存并做 SHA256 字节回读，详细的原始图片 ID/来源及逐项保留合同见 [G1 归档 §3.2](G1-20261102-OWNER-DECISIONS-AND-WORLD-FAILURES.md#32-owner-找回旧多模态演出整体方案只替换像素地图风格完整继承体验结构2026-11-03)。这套原则已经有主干产品基线，不需要 WEB-ART 重写 GDD；具体可走手绘地图及各媒介成品仍未通过 G2～G5。海报只是设计意图/内部研究参考，不能越过许可、角色年龄与 Owner 下游生产权限。

**本表历史 H-01～09 继续原样保留其时代与范围；当期判断以上述新记录为准。** 这不授予 #143/#144、DOT/GAME-I 或新生产批次任何许可，G2-S01 FAIL、G3～G5 未验证；所有素材/图片 Golden 的版本化审批仍遵守 [视觉基线](VISUAL-BASELINE-AND-VARIANTS.md)。

## 0. 先区分哪些决定真的成立

| 标记 | 只能表明什么 | 绝不能推成什么 |
| --- | --- | --- |
| `OWNER_DECIDED_PRODUCT` | 已在 main SRS/产品决定表中明确的体验、地图形态与演出原则 | 具体画风、人物美型、相机角度或 Golden Reference 图片已批准 |
| `OWNER_APPROVED_METHOD` | Owner 已要求采用的美术协作方法和图片型视觉基线制度 | 任何既有参考图片自动成为 G1 PASS |
| `OWNER_REJECTED_ART_QUALITY` | Owner 对指定历史画面及审美问题的明确否决；**应保留反例** | 同类所有 UI 或该图片历史私有试装行为都不存在 |
| `REVIEWED_FOR_SCOPED_DIRECTION` | 独立 WEB-COORD 曾认可一个限定新艺术方向，允许继续补状态/审查 | Owner 已终选全项目风格、该版获得新的 Godot 换版/发行许可 |
| `APPROVED_FOR_PRIVATE_SCOPED_TRIAL` | 对**指定文件 SHA、场景与试装用途**曾放行私有调试 | 艺术质量完全通过、全局定稿、正常发行范围批准 |
| `CANDIDATE / HOLD / SUPERSEDED` | 仅是候选、等待审查或旧规则被覆盖；保留来源 | 当前生产指令、可直接重复派单、正式素材或图片型权威 |

**本次复核结论：没有找到可合法标为 `OWNER_APPROVED_GOLDEN_REFERENCE` 的全项目正式图片。** 这不否认历史曾做过真实局部审查、有限度私有试装和有价值的画面。特别注意 **Owner 2026-10-28 已否定此前整体美术生产质量并收回自主调度权**，因此历史的限定审图/消费 GO 不能自动续为 2026-11 的新批次授权。参见 [#134 Owner 实机审美否决](https://github.com/kingwangking/ai-adult-game/pull/134#issuecomment-6451771104)、[主干角色职责](../../agents/WEB-ART.md)和 [#149 当前唯一限定任务](https://github.com/kingwangking/ai-adult-game/issues/149)。

## 1. 已确定的跨场景艺术边界：后续 Agent 必须继承

| ID | 已确定内容 | 等级 / 适用范围 | 原证据 | 不得变更成 |
| --- | --- | --- | --- | --- |
| AD-01 | **正常探索/战斗使用 Godot 2D 高位俯视或斜俯视**，可走地面尺度稳定、没有远近缩小的地平线透视。玩家可操作世界与故事特写是两种画面舞台。 | `OWNER_DECIDED_PRODUCT` / 正常地图 | [SRS VIS-01、VIS-07](../../product/game-design/REQUIREMENTS.md#3-视角技术与表现约束)、[GD-15](../../product/decision-ledger.md) | 3D 透视地图、第一人称/第三人称探索或把某个历史 C1 严格直俯假设当已定相机角度 |
| AD-02 | **故事采用内容驱动的多媒介/多审美演出**：场内互动、特写、书法、分层插画、漫画、动画、声音等按事件功能选择，有角色/时点/地点和返回控制的连续性锚点。 | `OWNER_DECIDED_PRODUCT` / 故事演出 | [SRS VIS-02/VIS-08](../../product/game-design/REQUIREMENTS.md)、[MM-01～08](../../product/game-design/MULTIMODAL-ART-STANDARD.md)、[GD-16](../../product/decision-ledger.md) | 所有画面一个固定滤镜；或者每个事件随机换画风、以静态 CG 代替真实动作/返回地图 |
| AD-03 | **先审完整玩家屏幕，再拆对象与素材**。角色、环境、HUD、输入提示、对白和镜头需同屏协同；UI 不遮挡重要操作。当前 SRS 规定常驻 HUD/目标栏/安全区的**审查目标**，不是已验证的固定像素布局。 | `OWNER_DECIDED_PRODUCT` / S00–S14 | [SRS VIS-04～06/FX-08](../../product/game-design/REQUIREMENTS.md)、[G1–G5 工作规范](ART-PRODUCTION-WORKFLOW.md) | 将单独生成的背景贴上满屏大卡后叫作成熟完整游戏；以像素无溢出等价于商业美术合格 |
| AD-04 | **先形成可复用的视觉世界与人物锚点**：VisualEntity 身份、DesignSet 人物/地点造型、StyleProfile 美学、RenderProfile 精度、ArtAsset 文件和 UsageBinding 消费分别存在、多对多。 | `OWNER_APPROVED_METHOD` / 整项目视觉规划 | [历史 #83 Visual Setting](https://github.com/kingwangking/ai-adult-game/blob/2e3f5abf7716772da5204cd5cb7d1bc51847f8c5/docs/production/art/Visual-Setting-System.md)、[#83 多风格协议](https://github.com/kingwangking/ai-adult-game/blob/2e3f5abf7716772da5204cd5cb7d1bc51847f8c5/docs/production/art/Visual-Variant-Architecture.md)、[主干已收敛基线](VISUAL-BASELINE-AND-VARIANTS.md) | 一角色只有一张母图，一段剧情另起一套不兼容人物，或把高清/低清混成“风格” |
| AD-05 | **视觉标准必须由 Owner 实际看图、按版本和用途批准**；文字+原始标准图片共同控制风格，新 Agent/工具不能重新想象已批准观感。可按媒介建立多套有区别的标准。 | `OWNER_APPROVED_METHOD` / G1；当前**仅一张人物风格参考被 Owner 限定范围认可、尚无整屏/全项目图片 Golden** | [视觉基线制度](VISUAL-BASELINE-AND-VARIANTS.md)、[#151 规范收敛](https://github.com/kingwangking/ai-adult-game/pull/151) | 仅靠“国风、水墨、手绘”等提示词推定一套通用图、以一张旧 Title 锁死地图/人物/演出 |
| AD-06 | 当前**只制作已认可 CH0001–0010**；韩立开篇十岁，未成年角色不得性化或成年化，CH4–5 未登顶但留用，CH7 不强加韩立打斗，CH10 拾瓶打不开且不展示绿液。 | `OWNER_DECIDED_PRODUCT` / 首模块，不是具体画风 | [SRS PR-02/05/06](../../product/game-design/REQUIREMENTS.md)、[GDD S17–S19](../../product/game-design/GDD.md) | 沿旧 CH1–9 画稿跳过 CH10、重绘后续夜开瓶、挪用晚期成年角色美术 |
| AD-07 | WEB-ART 决定最终视觉目标，Owner 决定风格与审批，DOT 处理已授权媒体，GAME-I 负责 Godot 实现；**每步先与 Owner 讨论，交可见成果再审**。 | `OWNER_APPROVED_METHOD` / 责任链 | [WEB-ART](../../agents/WEB-ART.md)、[G1–G5](ART-PRODUCTION-WORKFLOW.md)、[项目交付标准](../../../governance/product-delivery-standard.md) | 让 Codex 自行替美术选择 HUD 构图、把 Slack ACK 当新批次授权、在历史分支恢复定时量产 |

> **边界备注**：AD-01～07 是已经明确的**产品或制作要求**，并不意味着“现在的全球游戏美术必须水墨/工笔/半写实”“十岁韩立最终脸型确定”“确切斜俯角度和贴图笔触已定”。这些关键感官特征仍要由 Owner 通过**图片**来定。生产者不得从单一历史私人场景的风格反推全局批准。

## 2. 具体画风的历史审查与否决：逐项保护不同范围

| ID / 时间 | 具体决定或事实 | 精确等级 | 限定范围、现时效力与证据 |
| --- | --- | --- | --- |
| H-01 / 10-24～25 | Title02 青墨/暮色和宣纸 UI 的某些组件，在历史私有 Godot Windows 画面中真实显示；部分 UI 样式 P1/P2 待改。 | `PARTIAL_PRIVATE_WINDOWS_CONSUMPTION`、**不代表整体风格通过** | [#109 历史 UI 方案](https://github.com/kingwangking/ai-adult-game/pull/109)、[Title02 原生图像证据](https://github.com/kingwangking/ai-adult-game/blob/1b2491f87a7e64a6e473b643337ef6eb991445ca/docs/execution/r2r-campaign-conversations/evidence/20261025-title02-runtime-trial/title-internal-trial.png)、[私人 Title02 消费事实说明](https://github.com/kingwangking/ai-adult-game/blob/c7587e19aba4d8c70bcc04b9ec9a892528f4883a/docs/execution/r2r-campaign-conversations/evidence/20261025-title02-runtime-trial/README.md) |
| H-02 / 10-28 00:31 CST | B01 Title A01-v03r2 经过真实 PNG/Library SHA 复核，允许**指定私有试装**。同时固定了 140HC 字/CTA 净空与“上次地点·”单行省略方案。 | `APPROVED_FOR_PRIVATE_SCOPED_TRIAL`，**不等于审美/发行批准** | [#134 精确 Review](https://github.com/kingwangking/ai-adult-game/pull/134#pullrequestreview-5670736414)，审过的设计提交 `2e2b61d7085b86d2933ea864031c1af7be2ab891`，唯一历史 ZIP SHA256 `9df740ac7ae6958424087ddbcd6e51d6c8a492d4367d6a6bd28dcd5ea7140d32`；当前 **只可作历史技术/设计证据** |
| H-03 / 10-28 03:35 CST | Owner 在真实 Windows Title 截图上否定了 **A01-v03r2“左上大标题卡+右下大菜单卡+粗亮边框”** 的成熟游戏美术质量。问题归属 WEB-ART 上游艺术设计；不能让 GAME-I 靠 padding 修好美术。 | `OWNER_REJECTED_ART_QUALITY / P1_UPSTREAM`。这是**应保留的设计反例**，不应被误写成已批准视觉风格 | [#134 原否决与问题归属](https://github.com/kingwangking/ai-adult-game/pull/134#issuecomment-6451771104)、[Owner 实图对应的历史私有截图](https://example.invalid/private-resource)（Drive 私有访问，非本站资源） |
| H-04 / 10-28 04:14 CST | **A02 山水成为 Title 主视觉**：去双大卡，保持山村/湖面/远山可见；墨楷题字融入上方留白，湖面侧以轻墨晕+细金焦点承载轻菜单。这一重构被 WEB-COORD 实看旧新原图后认可**继续补状态**，不是最终全局美术终选。 | `REVIEWED_FOR_SCOPED_DIRECTION / ACCEPT_FOR_STATE_EXPANSION`；**非 Owner G1 Golden、非新 Godot 换版** | [#134 方向独立审查](https://github.com/kingwangking/ai-adult-game/pull/134#issuecomment-6452500354)。审查时 A02 第一包 5 张原图 / ZIP SHA256 `d6684f2b189ffb375c9105ff5e3a48af464a9d65b941b40243223ef09cd0485b`；原包存在私有 Library，本轮**未重取字节** |
| H-05 / 10-28 04:36 CST | A02 同一方向后续交齐 140HC 焦点轮换、坏档/确认/设置状态及字体来源说明，并提供 11 张状态和比较图；**第二道完整设计 Review 与真实新 Godot After 尚无通过证据**。 | `ART_TARGET_DELIVERED / SECOND_REVIEW_PENDING / RUNTIME_GO_NO` | [#134 增量交付](https://github.com/kingwangking/ai-adult-game/pull/134#issuecomment-6452953150)、[二审目标文档](https://github.com/kingwangking/ai-adult-game/blob/645a5c4472e8429be4aab443801a2cfc37f35c47/docs/execution/studio-r2r-production-20261023/deliveries/web/WEB-B01-TITLE-TARGET-20261027/B01-Art-Direction-A02-Second-Gate-20261028.md)；Library ZIP `PRIVATE_LIBRARY_ID` / SHA256 `4a3f724d686fbcda4a8d8dfbdeb7bbea1d6bbab2ecb4e4ea31213a3aea02d021`（历史作者回执） |
| H-06 / 10-25～28 | 水墨国风 HUD/对话/背包组件有局部“风格可用”反馈，但混入英文错字、过粗边框、静态合成布局或缺按钮状态，**不能作为当前 UI 全套样板**。 | `ART_PROVISIONAL / PARTIAL_UI_QA` | [#109 原 Review](https://github.com/kingwangking/ai-adult-game/blob/cb4308e985266b03aa7508501aa809504a1b100d/docs/execution/studio-r2r-production-20261023/deliveries/web/WEB-UI-INK-SCREENS01/Review.md)、[#109 源 PR](https://github.com/kingwangking/ai-adult-game/pull/109) |
| H-07 / 10-26～27 | 旧神手谷成人阶段“纸本水墨 2D 游戏角色 + 高精剧情绘景”是有质量风险与连续性问题的 **Golden Slice v0.1 提案**，未获 Owner 人物最终美型/玩法风格 YES。特别不能挪成年像素/服饰给十岁阶段。 | `PROPOSED / IDENTITY_AND_STYLE_HOLD` | [#130 方案原文](https://github.com/kingwangking/ai-adult-game/blob/150834ed0702b133e8ba8774caa19016fa30b651/docs/execution/studio-r2r-production-20261023/deliveries/web/WEB-PLAYER18-MOTHER01/Golden-Slice-Art-Direction-20261027.md)、[现行 SRS](../../product/game-design/REQUIREMENTS.md) |
| H-08 / 10-29～11-02 | 新 CH1 家外正常探索曾出现透视纵深而被拒绝；#143 的后续院落/少年风格图仍是候选，最近一次 S01 编辑图角色尺度失败、HUD 仅审图 HTML 覆盖。 | `ART_CANDIDATE / G1_OWNER_PENDING / G2_FAIL` | [SRS §8 历史反证](../../product/game-design/REQUIREMENTS.md)、[#143 当前产线](https://github.com/kingwangking/ai-adult-game/pull/143)、[#143 家外候选图](https://github.com/kingwangking/ai-adult-game/blob/e760241cbf4cf033be7bd1e5bcee783cc9c73dc4/docs/product/game-design/art/candidates/GCH-OPEN-01-B1-yard-house-candidate-a-ART-PROVISIONAL.png)、[#143 A00/S01 试产事实](https://github.com/kingwangking/ai-adult-game/pull/143#issuecomment-6561620737) |
| H-09 / 10-29～11-02 | #143 旧工作制作单限定 CH1–9、将 C1 单一直俯视写为默认、排除 CH10。现行 SRS 规定 CH1–10 和 Godot 2D 正俯/斜俯工作基准。 | `SUPERSEDED_BY_MAIN_SRS` / 旧稿保留但**不再是正式美术权威** | [#143 旧制作单](https://github.com/kingwangking/ai-adult-game/blob/e760241cbf4cf033be7bd1e5bcee783cc9c73dc4/docs/product/game-design/art/GCH-OPEN-01-ART-PRODUCTION-ORDER.md)、[现行 SRS](../../product/game-design/REQUIREMENTS.md) |

### 不变的先后关系

- **旧 A01 私有试装 GO → Owner 后续审美否决 → A02 定向审美继续探索 → A02 整套试装未获新 GO → Owner 总体收回自主美术调度**。这是同一 Title 主题中不同时间、不同权限的准确事实；不能用“审查通过”四字抹掉后续否决，也不能因“Owner 后来否决”删除历史试装结果。
- **A02 局部认可不等于全游戏选定水墨风格**。本轮只确认它是历史上有依据的正向艺术尝试与具体可复用规则，不能自动用于新 CH1 家外人物、攀行、拾瓶等。
- **历史所有源图/图集仍在原有 Claim/Library/Drive/分支**；本次仅把风格规则、裁决、实际示例图入口收敛，不对旧图真实字节/版权/可用性作新一轮审计。正式旧美术素材清点属于后续单独任务。

## 3. Owner 直接可看的真实视觉例证（不是新生成的图片）

**以下两张来自已经进入 `main` 的历史 Godot 画面**，只为了给 Owner 和新 Agent 看到确切的历史风格与真实窗口，**不是 H-04 的 A02 二审原图，也不是任何已冻结 Golden Reference**：

| 历史无美术 Title | 同期 TITLE02 私有候选 |
| --- | --- |
| ![历史程序Title窗口；非正式风格基线](../../execution/r2r-campaign-conversations/evidence/20261025-title02-runtime-trial/title-normal-procedural.png) | ![历史纸面水墨Title02内部试装窗口；非Owner最终批准](../../execution/r2r-campaign-conversations/evidence/20261025-title02-runtime-trial/title-internal-trial.png) |
| [打开原图](../../execution/r2r-campaign-conversations/evidence/20261025-title02-runtime-trial/title-normal-procedural.png) | [打开原图](../../execution/r2r-campaign-conversations/evidence/20261025-title02-runtime-trial/title-internal-trial.png) |

**需要看真实旧新艺术裁决时，不可拿上表替代：**

| 用途 | 实际可追溯来源 | 视图/权限状态 |
| --- | --- | --- |
| **Owner 否决的 B01 A01-v03r2 UI** | [Owner 实机 Before 截图](https://example.invalid/private-resource)、[#134 驳回记录](https://github.com/kingwangking/ai-adult-game/pull/134#issuecomment-6451771104) | 私有 Drive 截图 + 当时 ZIP，**负面反例**；需有权读取后看实图 |
| **A02 新山水主视觉的确切图片** | [A02 五图首审文档](https://github.com/kingwangking/ai-adult-game/blob/645a5c4472e8429be4aab443801a2cfc37f35c47/docs/execution/studio-r2r-production-20261023/deliveries/web/WEB-B01-TITLE-TARGET-20261027/B01-Art-Direction-A02-First-Review-20261028.md)、[Owner/COORD 方向审查记录](https://github.com/kingwangking/ai-adult-game/pull/134#issuecomment-6452500354)，Library 5图ZIP SHA `d6684f2b...0485b` | **方向继续探索范围内认可**；本轮未从受控 Library 实际打开字节，不能假装已独立验图 |
| **A02 完整状态后的设计二审提交** | [A02 二审原文](https://github.com/kingwangking/ai-adult-game/blob/645a5c4472e8429be4aab443801a2cfc37f35c47/docs/execution/studio-r2r-production-20261023/deliveries/web/WEB-B01-TITLE-TARGET-20261027/B01-Art-Direction-A02-Second-Gate-20261028.md)、Library ZIP SHA `4a3f724d...02d021` | 二审请求/待批；**禁止作为获批准新正式画面** |
| **新开篇家外 / S01** | [#143 原候选图](https://github.com/kingwangking/ai-adult-game/blob/e760241cbf4cf033be7bd1e5bcee783cc9c73dc4/docs/product/game-design/art/candidates/GCH-OPEN-01-B1-yard-house-candidate-a-ART-PROVISIONAL.png)、[真实 Godot 原型截图](https://github.com/kingwangking/ai-adult-game/blob/709989d83010ec85ba137d3b228450db2b20dd96/docs/product/game-design/prototypes/opening-native-evidence/20261029/yard-art-start.png)、[本轮 S01 v02 失败审图](https://github.com/kingwangking/ai-adult-game/pull/143#issuecomment-6561620737) | 不同历史版本/用途，仅候选/内部试用，不能作为正面 Golden |

**图片可用性要求**：未来要从中选择正式 Golden Reference，需由有权 Agent 真正读取原件、校验 `file_ref + sha256 + 版本 + license + timepoint + scope`，并由 Owner 对**实际图片**明确签字；暂时无法读取 A02 Library 原图时标 `REFERENCE_IMAGE_ACCESS_NOT_VERIFIED`，不得从此表的文字重新生成一个“近似 A02”当原批准图。

## 4. 仍待 Owner 决定的具体艺术问题（不是方法缺口）

1. **主地图最终笔触/材质/饱和度/轮廓精度及具体镜头**：只有“2D 高位俯视/斜俯视”工作基准，历史水墨和国风插画只是候选；精确镜头角度、跨地图同尺度及整屏效果需实图评审。
2. **十岁韩立与其他人物/建筑/道具的最终形象锚点**：年龄时点和原著事实已受约束；美型、发式、材质、体形比例及第一批标准图尚未签。
3. **Title A02 的具体画面是否作为新的 CH1 Title 方向复用**：保留旧局部审美认可的设计理由，仍须结合新的 Title 内容/交互状态、真实源图与 Owner 本轮独立决定，而非继承过期有限试装许可。
4. **分层演出与各媒介 Golden Reference**：演出可以不同风格，但目前缺少按人物、镜头和合法时点冻结的实际对照图；不强制所有事件套同一水墨滤镜。

## 5. 未来变更与不同 Agent 交接

- 每次 G1 **先查本表**：若有已决定约束，不得重开；若只有 `REVIEWED_FOR_SCOPED_DIRECTION` 或历史 `CANDIDATE`，必须将旧正反例连同证据交给 Owner，讨论是否在新范围复用，而不是凭脑补开始下一轮美术生产。
- 一旦 Owner 批准具体图片，按[视觉基线制度](VISUAL-BASELINE-AND-VARIANTS.md)登记 Golden ID、原图 SHA、批准记录及适用 scope；**本表仅索引决定，不再新建第二套 Golden Reference 数据库**。
- 本表及其引用的旧 Review 不覆盖已合并 SRS/GDD、不修改历史 PR/Claim/素材、不自动给 #143/#144 或 DOT/GAME-I 开生产 GO。
