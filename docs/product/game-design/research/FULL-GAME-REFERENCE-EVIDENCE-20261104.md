# 全项目成熟游戏 × 电影/电视剧/动画参考：可追溯研究证据总账

> **ID:** `REF-EVIDENCE-FULL-001` | **WEB-DESIGN** | 2026-11-04 | `RESEARCH_EVIDENCE / NOT_PRODUCT_APPROVAL / NO_ASSET_LICENSE`。
>
> **任务**：Owner 要求在定稿具体 OPEN-C v2 编排前，对**整款 RPG 的设计、玩法、叙事、镜头、表演、声音和生产**做深入成熟参照，再将结果蒸馏为标准，长期通过项目文档路由消费。本文只保留**可查事实、出版方、证据等级、不适用边界**；采纳规则必须到 [全游戏设计标准](../GAME-REFERENCE-STANDARD.md) 与 [演出导演标准](../PERFORMANCE-DIRECTION-STANDARD.md)，不能由研究层直接发 Art 或改 Canon。
>
> **证据等级**：`A1`＝开发商/官方自述或技术文档已读取；`A2`＝开发者本人采访/GDC 摘要或报告，未看完整讲座；`B1`＝专业出版物/行业组织基于电影作品的评论或采访问答；`S1`＝商店页的开发商产品描述，**不证明本轮实际操作/评价效果**；`X`＝项目从资料推导的**原创设计建议**，不是作品事实。所有本轮参照均 **FILM_NOT_FRAME_BY_FRAME_VIEWED / GAME_NOT_HANDS_ON_TESTED**；未提供看片精确时间码、体验分数、游戏版号测试或制作预算。

## G｜RPG 玩法、关卡、任务、NPC、成长与生产（分题查，不按名气排序）

| 证据ID/级别 | 源与可核事实 | 本项目相关问题与不适用边界 |
| --- | --- | --- |
| `G01 A2` | [GDC 2023：CDPR Paweł Sasko 10 Key Quest Design Lessons](https://gdcvault.com/play/1028897/10-Key-Quest-Design-Lessons) 和 [GameDeveloper 基于演讲的笔记](https://www.gamedeveloper.com/marketing/10-key-takeaways-from-the-quest-design-of-cyberpunk-2077-and-the-witcher-3)：把叙事动机、简洁表达、情绪、选择/后果与制作成本共同考虑 | `RPG-QUEST`：剧情目的驱动任务/关卡。**不把《巫师3》开放结局照搬**进 CH1–10 固定 Canon，不承诺 AAA 支线量 |
| `G02 A1` | [CDPR 2026-07-02 关卡设计师播客逐字稿](https://www.cdprojektred.com/en/blog/188/paths-and-possibilities-the-art-of-level-design-transcript-included)：Quest 给节奏/情绪/玩家幻想奠基，Level、Gameplay、Environment Art 共同完成体验 | `RPG-WORLD/QUEST`：先确定任务与玩家行为再画地图；不把“世界大”当目标 |
| `G03 A2` | [GDC 2022：Cyberpunk 2077 Player-as-an-Actor](https://www.gdcvault.com/play/1027889/FPP-Storytelling-and-Player-as)：开发者说明把玩家纳入实时情节而非隔离的被动观众 | `RPG-AGENCY/DRV`：演出设计必须注明哪些输入仍属于玩家；**不移植第一人称/3D系统** |
| `G04 A1` | [CDPR：《The Witcher 3》The Trail Opening Cinematic](https://www.cdprojekt.com/en/media/news/watch-the-witcher-3-wild-hunt-the-trail-opening-cinematic/) 官方指出是主线故事预示/开篇电影 | `RPG-ENTRY/DRV-OPEN`：N0 全局叙事开篇不可降为 3 秒氛围；该页面**不证明本游戏要照抄具体秒数** |
| `G05 A1` | [Larian《BG3》2020-09 Cinematics 设计说明](https://baldursgate3.game/news/community-update-6-multiplayer-cinematics_5)：把镜头从高位带入戏剧行动，人物镜头要考虑参与者的实际位置 | `DRV-POV/AGENCY`：2D地图↔人物镜头独立处理，仍有可合法继续的玩家交互；不复制 BG3 体量/动捕 |
| `G06 A1` | [Larian《BG3》Patch 7 cinematics](https://baldursgate3.game/news/patch-7-now-live_121)：实际修正镜头、站位、身高、眼神、动作、字幕与 clipping | `DRV-CONT/QA`：跨镜人物/视线/遮挡质量必须真机审；**不是任何当前 Godot 已经具备的证明** |
| `G07 A1` | [Sucker Punch《Ghost of Tsushima》环境设计](https://blog.playstation.com/2020/07/09/crafting-the-world-of-tsushima/) 与[风向引导 Q&A](https://blog.playstation.com/?p=329947)：将动态风/场景元素与探索指引整合 | `RPG-WORLD/UI`：使用光、道路、建筑门框、局部风叶/灯光等 2D 可见线索引导，不抄其开放世界规模/风物资产 |
| `G08 A1` | [Sucker Punch 交互 VFX](https://blog.playstation.com/2021/01/12/how-stunning-visual-effects-bring-ghost-of-tsushima-to-life/)：风向/地形/人物运动数据让粒子与世界互动 | `RPG-SPACE/ART`：脚底/遮挡/光影与玩家运动对应；**不要求高成本全局天气粒子平台** |
| `G09 A2` | [Supergiant《Hades》叙事循环访谈](https://www.gamedeveloper.com/design/how-supergiant-weaves-narrative-rewards-into-i-hades-i-cycle-of-perpetual-death)及 [GDC音频叙事议程](https://gdconf.com/article/dive-into-the-dialogue-of-hades-at-gdc-2021/)：重复尝试与不同情境对话让玩家感觉世界在回应 | `RPG-NPC/LOOP`：练习、考核失败、时日变化后给**有限、上下文相关**的新反馈；**不把 CH1–10 改 Rogue 死亡重开** |
| `G10 A1` | [《觅长生》Steam 开发者简介](https://store.steampowered.com/app/1189490)：时间消耗、闭关、境界突破、五行灵气与流派组合 | `RPG-GROWTH/ECON`：成长要感受到时间和能力变化，深系统保留长期合法时点；**CH1–10 不得提前神通大战** |
| `G11 S1` | [《鬼谷八荒》Steam 官方简介](https://store.steampowered.com/app/1468810)：神话修仙开放世界、选择、探索与成长 | `RPG-WORLD/REL`：用探索的发现与关系反馈激励；**不复制随机沙盒的高自由度世界推进** |
| `G12 S1` | [《太吾绘卷》Steam 开发者简介](https://store.steampowered.com/app/838350/The_Scroll_Of_Taiwu/?l=schinese)：NPC关系、门派、技艺、生活、经营与随机世界叠加的系统范围 | `RPG-NPC/ECON`：借可见关系和角色日常；**其系统数量是成本/范围反证，不据此制造千NPC或经营平台** |
| `G13 S1` | [《逸剑风云决》Steam 开发者简介](https://store.steampowered.com/app/1876890/Wandering_Sword/)：2.5D 画面、武侠探索、故事与回合战斗 | `RPG-VIS`：东方美学与小团队 RPG 制作的可比较视听语言；**不改现有 Godot 2D 视角为 2.5D / 回合制** |
| `G14 A1` | [Larian《BG3》2023 Cinematic breadth](https://baldursgate3.game/news/community-update-21-forging-your-legacy_77)：大量镜头与反应对应庞大分支数，是制片投入的典型反证 | `RPG-SCOPE/PROD`：固定 Canon 不应照搬其海量动捕镜头和选择树，优先把少数核心事件演好 |
| `G15 A1` | [Godot 4 AnimationPlayer 文档](https://docs.godotengine.org/en/stable/classes/class_animationplayer.html)：适用于复杂时序动画，轻量 Tween 可承载简单属性变化 | `PROD-TECH`：先复用现有动画/相机/NPS能力，不为多媒介演出建新引擎；**没有检查本游戏实际已接好的节点** |

## F｜电影／电视剧／动画叙事语言与制作技术

| 证据ID/级别 | 可查来源与事实 | 本项目采纳方向/拒绝 |
| --- | --- | --- |
| `F01 A1` | [Naughty Dog《The Last of Us》开场制作与 HBO 剧集比较](https://www.naughtydog.com/blog/building_the_last_of_us_opening_scene)：团队讨论家庭关系、儿童视角、声源与空间光线以及游戏与影视版本差异 | `DRV-ACTOR/OPEN`：用少年韩立当前知识和家人日常动作建立情绪；拒绝照搬灾难、死亡或角色切换 |
| `F02 A1` | [Santa Monica《God of War》虚拟摄影与动作排练](https://blog.playstation.com/2018/09/28/the-art-of-the-scene-cinematic-challenges-in-god-of-war/)：规划跨尺度镜头与动作位置以维持连续 | `DRV-CAMERA/SPACE`：地图→近景→世界的空间/方向/动作连续；拒绝昂贵的一镜到底要求 |
| `F03 B1` | [BFI《东京物语》摄影与家庭调度解析](https://www.bfi.org.uk/features/tokyo-story-anatomy-classic)：室内构图、平视/静态镜头、细微表演、节制剪辑共同作用于家庭叙事 | `DRV-FAMILY`：O01 首先建立四人空间轴线，靠目光/手/停顿表达纠结；**不机械移植榻榻米机位** |
| `F04 B1` | [American Cinematographer《卧虎藏龙》摄影采访](https://theasc.com/article/crouching-tiger-hidden-dragon-cinematography/)：水墨气质、分段色彩、诗性舞蹈化运动、具体预算与复杂调度 | `DRV-ACTION/COLOR`：重要动作的轻重/起止/景别与色彩叙事分层；拒绝复制武打或大成本威亚、替少年加战斗 |
| `F05 B1` | [BFI《七武士》](https://www.bfi.org.uk/lists/10-great-samurai-films)及[天气调度](https://www.bfi.org.uk/features/how-akira-kurosawa-films-command-weather)：地形、天气、人物目的强化动作与戏剧关系 | `DRV-BLOCK/SPACE`：CH4 攀行/挫折由山路、视线、姿态和环境声呈现；**不得改成韩立参战** |
| `F06 B1` | [BFI《英雄》彩色叙事讨论](https://www.bfi.org.uk/lists/10-great-wuxia-swordplay-films)：色彩分段与叙述立场配合 | `DRV-MEDIA/COLOR`：媒介和色彩变化需要叙事视角理由；**不复制同一色彩密码、混淆原著 Canon** |
| `F07 A2` | [Roger Ebert 对宫崎骏的采访](https://www.rogerebert.com/interviews/drawing-on-spirited-world)：宫崎骏说明有意使用 `ma`（停顿/空白）以让人感到时间与处境 | `DRV-RHYTHM`：家庭犹疑、墨大夫异样、拾瓶静默可以用少量“不做事”的镜头；不让静默变冗长强制过场 |
| `F08 A1` | [Disney Animation Story](https://www.disneyanimation.com/process/story/)：故事板从文字变为人物/世界/情绪/时间/构图的预视 | `PROD-STORY`：文稿/节拍→镜头目的→粗画→可审分镜，禁用只有 CG 概念图的假完成 |
| `F09 A1` | [Disney Layout & Final Layout](https://www.disneyanimation.com/process/layout/)：角色、道具、摄影机、走位与剪辑先粗排，再反复调整镜头 | `DRV-BLOCK/CAMERA`：每镜要给站位、视线轴、动作端点与上/下镜接法；不把视听导演责任全推 ART 临场决定 |
| `F10 A1` | [Disney Editorial & Sound](https://disneyanimation.com/process/editorial--sound/)：对白、临时声效/音乐与剪辑一起迭代形成连贯节奏 | `DRV-SOUND/EDIT`：声音先于/晚于切镜的桥接与停顿作为戏剧设计，未确认授权不得直接复用商用曲 |
| `F11 A1` | [Disney Animation 原则](https://www.disneyanimation.com/process/animation/)：预备动作、时机、跟随动作、次要动作帮助表演具有重量与情绪 | `DRV-ACTOR/MOTION`：三叔指路/韩父收手/少年拾瓶有动作起止与重心，不能只让一张精美立绘平移 |
| `F12 A2` | [《Wolfwalkers》制作访谈](https://blog.frame.io/2021/05/03/made-in-frame-wolfwalkers/)：故事板配临时对白形成 Animatic，反复剪辑再进昂贵动画 | `PROD-ITERATION`：先两个有差异的剪辑版本收反馈，再制作正式镜头；不照搬其周期、预算或原画 |
| `F13 B1` | [BFI 电影/东方武侠文脉](https://www.bfi.org.uk/lists/10-great-wuxia-swordplay-films)：武侠电影重动作气质、诗性、哲学与人物戏的结合，而非只有打斗 | `DRV-TONE`：自然/诗意/凡人情感与修仙向往一体，少年模块不需为了展示武侠风格插入战斗 |

## U｜体验完整性、辅助功能、权限与状态

| ID/级别 | 官方标准 | 项目应用 |
| --- | --- | --- |
| `U01 A1` | [Microsoft Xbox Accessibility Guidelines v3.2](https://learn.microsoft.com/en-us/gaming/accessibility/guidelines)：文字可读、字幕、输入、焦点、无障碍与视觉运动设置应按游戏全流程设计/测试 | `UX/QA`：Title→N0→Game→演出→Continue 各段有字幕/静音/低动态/焦点/错误保护，不由正式 CG 旁路 |
| `U02 A1` | [XAG 104：Subtitles and Captions](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/104)：过场/非语音关键声音也需可理解的字幕/提示，在首段前能配置 | `DRV-SOUND/UX`：人物与关键声源有字幕或文本等价，不把“必须有声才能理解剧情”当品质 |

## 研究边界、负例和验收

## 第二轮深度案例的独立核对入口（2026-11-04）

**源证据的“数量”不足以代表调研完成。** 本轮针对其中具备足够公开制作信息的案例进一步实读了具体段落，形成 [CASE-DEEP-001｜13 个机制和导演手法案例](CASE-STUDIES-MECHANICS-AND-CINEMATIC-20261104.md)，包括可追溯的 CDPR 关卡 pitch/预估时间/情绪节拍例、Ghost of Tsushima 目标直指而非自动寻路和粒子穿岩石负例、Hades 每次回归有限 NPC 交谈、BG3 角色身高/接触修补、BFI 室内镜头与天气场面细读、Disney Story/Layout/Editorial 的顺序以及《Wolfwalkers》实际 Animatic 多版本粗剪。

**深挖的准确证据级别**：官方或专业材料对真实案例的**书面说明/开发者访谈核实**（`SOURCE_TEXT_CASE_VERIFIED`），本轮并**没有在本机安装并实玩上述商业游戏，也没有合法可重复的影片源进行逐镜计时**（`GAME_NOT_HANDS_ON / FILM_NOT_FRAME_BY_FRAME_VIEWED`）。CASE 是研究到 [GD §12](../GAME-REFERENCE-STANDARD.md)／[DIR §14](../PERFORMANCE-DIRECTION-STANDARD.md) 的中间桥，而不是新一层审批主权。具体拍法/数值仍需 Owner 审查。



- **不冒充亲自实看/实玩**：GDC 页面摘要、Steam 营销介绍、BFI 评论、原厂开发访谈都属于相应的证据层。具体剪辑时间码、角色触发/碰撞、视频片长、玩家理解率、制作工时、2026 游戏机制变动如没有本轮实际验证应标 `NOT_MEASURED` 或 `SOURCE_TEXT_ONLY`。
- **从经验到标准**：每一条研究必须有归属 `G/F/U ID` → [全游戏标准的 `GD-*`](../GAME-REFERENCE-STANDARD.md)或[导演标准的 `DIR-*`](../PERFORMANCE-DIRECTION-STANDARD.md) → 对应 GDD S节/O事件 → 可观察验收动作及明确反例。没有消费 ID 的链接是候选，不是采纳。
- **禁止“成熟作品的大而全功能”自动升级产品**：`SRS` 与 `CH01–10` 是最高有效剧情约束；强如《太吾》《BG3》《巫师3》的内容规模、开放分支、动态关系和成年内容，也不能通过参考研究变更少年韩立事件、已认可的 Godot 2D、Host/Save、AI-off、资源与许可证。
- **反证触发**：玩家无法解释任务目标、世界图像不可走、N0 太长导致大量跳过、同镜反应看不懂、电影与地图方向错位、NPC重复台词、成长只能刷表格、Skip/Continue 改写 Canon → 现行设计必须收缩/返工而不是扩大效果图/测试数。
- **后续补强**：如果 Owner 要求更高精度的影视拉片，须对**合法可访问片段**补 `timestamp/shot index/viewpoint/action/cut/sound/what changed`；本研究目前只基于上列公开资料，未精确标影视时间码。外部片段不得未经许可复制至项目仓库。

**消费入口**：[全游戏设计标准](../GAME-REFERENCE-STANDARD.md) → [电影级演出导演标准](../PERFORMANCE-DIRECTION-STANDARD.md) → [设计应用路由](../REFERENCE-TO-DESIGN.md) → [现行 GDD](../GDD.md) / [OPEN-C v2](../OPEN-C-V2-DESIGN.md)。本证据账本不发 Art GO。
