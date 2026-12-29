# 成熟 RPG × 电影/动画：机制与镜头级深挖案例集（CASE-DEEP-001）

> **WEB-DESIGN / 2026-11-04 / AUTHOR_RESEARCH_DEEP_DIVE / DESIGN_REFERENCES_PROPOSED / NO_OWNER_APPROVAL_IMPLIED**。
>
> **本轮研究目标**：不再列 30 个作品名称，而要拿**开发者明确说过的制作方法、具体动作或摄影实例**，还原它为什么能解决玩家问题，并直接翻译成本项目 CH01–10 的机制、演出、测试。上游 [FULL-GAME 来源总账](FULL-GAME-REFERENCE-EVIDENCE-20261104.md)，下游[全游戏 GD 标准](../GAME-REFERENCE-STANDARD.md)与[导演 DIR 标准](../PERFORMANCE-DIRECTION-STANDARD.md)。
>
> **证据诚实性**：下文 `TEXT-VERIFIED` 表示2026-11-04这轮对官方开发者文字/公开影视分析进行了**具体案例段落阅读与交叉提取**；`SECONDARY-DEV` 表示采访与二手转述中有开发者原话；`STORE-SPEC` 仅为发行商产品说明。**没有亲自对以下游戏进行完整可操作试玩，也没有在本轮逐帧观看商业电影/视频以生成时间码。** 所谓“镜头/场面细读”针对原始制作资料对**实际场面做出的可检查描述**，不是杜撰帧号。所有游戏移植、秒数与测试设计是 `PROJECT_TRANSLATION`，不是官方原作事实。

## CASE-01｜CDPR：任务与关卡先设计“情绪/时间比例”，再做灰盒

**材料**：[CDPR 2026 官方关卡设计播客逐字稿](https://www.cdprojektred.com/en/blog/188/paths-and-possibilities-the-art-of-level-design-transcript-included)（`TEXT-VERIFIED`）；[GDC 2023 Paweł Sasko 任务设计演讲概述](https://gdcvault.com/play/1028897/10-Key-Quest-Design-Lessons)。

**原作明确案例**：CDPR 关卡设计师把初期设计称为 **level pitch / paper design**。不是一开始建完地图，而是先沟通玩家幻想、目标情绪、关卡范围与复杂度，并估算各个 beat 的游玩时间。逐字稿给出**酒吧开场约5分钟、仓库段落约30分钟**的说明性例子：审阅节拍比重时，如酒吧占15分钟、实际有趣的仓库只10分钟，应该审视节奏比例。还讨论用初期场景摆件标明仓库用途，哪怕战斗还未开发也能说明意图；引导可靠空间结构、对比、光线、动势及环境音，而不全靠 HUD。**这些数字是 CDPR 访谈里的举例，不是本项目的时长建议。**

**抽取机制**：`任务目的/预期情绪 → 玩家动作与信息密度 → 每段重要性权重/预计时间 → 可读灰盒 → 实际试玩校正`。关卡设计是叙事、玩法、美术的**空间整合岗位**，而非画漂亮地图后把任务塞进去。

**本项目设计取舍**：
- `CH01`：把家外移动/找到家门、O01 四人情感商议、R0 世界恢复分成三个功能拍；**第一操作很重要**，不能让无信息片头挤占全部时间。N0 世界电影另有宏观叙事职责，不与玩家第一次走路抢同一作用。
- `CH04–05`：把“初识山路→真实攀行→失误/稳定恢复→正午结果”按**探索/操作/风险/情绪**分段，优先让玩家真的攀行，不能让最终拍的长 CG 吃掉全部操作体验。
- `CH06–09`：练习段的“首次动作→需要修正→动作确有变化/导师评价”必须通过可玩/可见的节拍区别，不靠 10 个毫无差别的点击。

**落实为生产用卡 `CDPR-BEAT`**：`EventID | Why | PlayerInput | EmotionalState(begin/middle/end) | Scope | TimeEstimate(PRELIMINARY) | WorldAnchor | MinimumBlockout | ActualObservedTime(NOT_RUN) | DoesBeatEarnTime? | Remove/Adjust`。没有 `ActualObservedTime` 时不得称节奏已验收。

**负例**：美术先交 12 张山景→设计才给角色走路；完整序幕花多数时间解释世界却没有主角行动；引导只剩巨大箭头，而世界本身完全不可辨。

## CASE-02｜CDPR Quest：把“重要信息”和“低强度对白”分开

**材料**：[GameDeveloper 对 Paweł Sasko GDC 2023 的具体整理](https://www.gamedeveloper.com/marketing/10-key-takeaways-from-the-quest-design-of-cyberpunk-2077-and-the-witcher-3)（`SECONDARY-DEV`，该文并非完整讲座逐字稿）。

**原作可核例子**：开发者讨论信息 `signal/noise` 的关系：低重要度信息可在走路等非重点时由环境/旁白承担，但重要信息最好在集中注意的场景传达；同一段剧情由多个 NPC 反复复述会增加繁琐。报道还有《Cyberpunk》角色 Panam 在对话中用**把一条腿搭在另一条腿上**这样的细微身体动作加强真实情绪的例子；并强调角色关系不只靠高成本大场面。

**抽取机制**：`信息层级分配＋可见微动作＋省掉重复解释`。不是“把电影台词全部录制得更长”。

**本项目译码**：
- `O01` 三叔提出机会是**核心信号**，因此室内四人场面清晰、字幕可读、地图片段不抢输入；父亲收手/母亲整理衣袖属于能在低成本同镜表现的`角色微动作`；禁止先后让三叔、父亲、母亲三次机械复述同一历史信息。
- `CH02` 旅途中的低重要度地理信息，可由沿路景物/短字幕/同伴一两句提示表达；**涉及合法到达和下一任务目的的重点**再集中展示。
- `O06` 墨大夫抓腕/目光异常是关键信息；应通过真实接触、停顿与反应传达，而不是由未来知道秘密的旁白解释。

**产品检验 `CDPR-SIGNAL`**：每段标 `MustUnderstand | CanNotice | OptionalFlavor | CompetingInput/Movement | WhoProvidesOnce | RepeatRisk`，对重要消息设 `focus window`，而不是机械中止所有游戏/让每句都变 CG。

**反证**：只要玩家看完不清楚是谁提议、为什么去试，新增演出镜头再精美仍不合格；但也不能假装“删重”可删除重要人物的情感反应。

## CASE-03｜Ghost of Tsushima：世界内导航“只给方向，不替玩家寻路”

**材料**：[Sucker Punch 风向问答](https://blog.playstation.com/?p=329947)、[环境制作](https://blog.playstation.com/2020/07/09/crafting-the-world-of-tsushima/)、[VFX 开发者全文](https://blog.playstation.com/2021/01/12/how-stunning-visual-effects-bring-ghost-of-tsushima-to-life/)（`TEXT-VERIFIED`）。

**原作关键机制**：团队最初追求场景中万物随风运动；后来才把它作为导航。开发者明确表示**风向提示直接指向目标而非实时计算绕障碍道路**，留下玩家自己判断怎么走的乐趣。风的方向联动树、草、衣料、烟雾和叶片；他们也记录了粒子沿地形移动时会**穿过不在地形系统里的岩石模型**，必须调整效果与场景数据的兼容。

**抽取机制**：`世界中可信的同向线索 → 玩家仍负责路线选择 → 实际几何/遮挡与表现一致`。即世界在引导，同时保留真正的导航玩法。

**本项目译码**：
- `S01 韩家家门`：沿路磨损、屋门的视觉对比、从房中传出的生活声与门口可达路面构成一组目标线索。首轮不可达时允许文本提示，不强制制造“神奇风向 AI”。
- `S05 山路`：高低落脚点/道旁地形、风向/树叶与声源可以提示方向，却不得把错误坡道装饰成可走；低成本 2D 灯光/粒子必须贴地、遮挡与碰撞合法。
- `S11 瓶子路段`：叶片扰动、脚下反馈可吸引注意，但**必须玩家真实接近、踢碰/拾取**，不能由一条自动播放的光效完成收集。

**验收 `GHOST-WORLD`**：①不看 HUD 也能指出目标大致方向；②玩家仍需自己规划可走路；③反复经过屋檐/石头时前后景与引导效果顺序一致；④提示可用设置关闭/辅助增强。**反证**：一条风叶箭头直接穿墙或地图无法走到门，必须返工世界而非增加箭头数量。

## CASE-04｜Hades：失败回到世界，NPC 回应当前处境，而不是机械刷同一句

**材料**：[对 Supergiant 创意总监 Greg Kasavin 的采访](https://www.tomsguide.com/features/hades-exclusive-interview-supergiant)及[Washington Post 开发者访谈](https://www.washingtonpost.com/video-games/2020/10/13/hades-game-origins/)（`SECONDARY-DEV`，如媒体计费限制则不可冒称完整正文已读取）。

**原作可核机制**：开发者强调每次尝试“有意义”，失败带来不同进度与角色事件；团队在房间/一次回归里对人物互动**刻意限制为少量或一次**，防止玩家无限点出重复同一句而看穿 NPC 内容边界。叙事奖励不是额外菜单，而与玩法结果和回到角色身边的时间相连。

**本项目保留/拒绝**：**采用“情境状态→有界 NPC 反馈→推进后才再有新话题”**，而不是 Roguelike 死亡循环。
- `CH04 山路失败`：韩立从稳定节点重新行动。可见身体/呼吸/脚步变化；NPC 如合法在场只对当前尝试作简短反馈。**正午未登顶的 Canon 不因反复失败/重试而改变**。
- `CH06–09 练习`：同一 NPC 的提示可在首次见、练习阶段转换、合法时间跨越后更新；同一状态在短时间反复 E 时，保持有界同义提示或合理冷却，而不是循环十段随机 AI 话术。
- `O01 已完成后`：重复进门不重新播放同一重大商议或重复 Host 提交，允许只读/阶段相符的生活短反馈。

**微型状态表 `NPC-REACT-1`**：`Character | LegalKnowledge | Phase | PlayerRecentAction | FirstLinePurpose | OncePerStage | Cooldown | AfterState | SafeAIoffLine | ReplayNoCommit`。**反证**：任何信息随时可以无限问到、年幼韩立从 NPC 随机对话获知未来世界或每次回家重复获得剧情奖励。

## CASE-05｜Baldur's Gate 3：镜头 QA 应当测试“真实身体、手、道具与机位”

**材料**：[Larian Patch 3](https://baldursgate3.game/news/patch-3-mac-support-magic-mirror-more_93)、[Patch 7](https://baldursgate3.game/news/patch-7-now-live_121)、[最终 Patch8](https://baldursgate3.game/news/the-final-patch-new-subclasses-photo-mode-and-cross-play_138)（`TEXT-VERIFIED`）。

**原作可核缺陷**：Larian 实际更新记录修复不同身高角色的镜头、dialogue facial expressions、人物/道具 clipping、角色视线方向、手与鲁特琴接触、对话反应镜头转向过晚等。**这些是正式发行后仍发现的真实导演/连续性缺陷**，可用作本项目 QA 负例而不复制其画面和资源。

**本项目镜头/动作测试表 `BG3-CAM-QA`**：
1. `O01`：十岁韩立比成人矮；镜头切回时不要以成年角色头顶为中心导致少年脸被裁，父母目光必须看向**真实身高**，手势和衣袖不能穿透桌面。
2. `O06`：墨大夫手伸向谁、哪只手抓住哪只腕、松手后袖口/脚下站位必须保持；不允许“剪到下一镜人物突然手已抓住”的动作跳跃。
3. `O08`：碰叶→拨叶→手握瓶口→摇晃/拧不开是有先后因果；特写后角色返回原姿态与坐标，道具不能穿过手指/落在地面又无故入包。
4. `R0`：相机角度回位、音场恢复、输入解锁的顺序可明确验证；横向窄屏和字幕扩字时，文字/角色关键动作不被遮住。

**反证优先级**：人物高度错位/手穿模/错误舞台站位即使动画没有 crash，也不能报“电影级品质 PASS”。**不从此推导“需3D动捕”**：2D 分层/多帧/遮罩亦须检查人物动作接触与空间一致。

## CASE-06｜东方修仙/武侠 RPG：有长期深度，但 CH01–10 必须做减法

**材料**：[《觅长生》开发商 Steam 产品资料](https://store.steampowered.com/app/1189490)（`STORE-SPEC`）说明时间消耗、闭关/突破、五行灵气与资源组合；[《太吾绘卷》开发商说明](https://store.steampowered.com/app/838350/The_Scroll_Of_Taiwu/?l=schinese)（`STORE-SPEC`）说明 NPC 关系/技艺/生成世界/经营与庞大系统；[《逸剑风云决》发行方](https://www.spiralupgames.com/zh/projects/wandering-sword)（`STORE-SPEC`）描述 3D 像素画风与武侠故事/关系/战斗交融。

**可确认机制，不是本轮实际玩到的界面**：成长有时间和长期积累；NPC 关系系统与生活/门派机制可以极复杂；二维/像素画面能够承载东方RPG的完整世界，但不意味着应升级游戏技术到 2.5D。

**移植为两层策略**：
- `CH06–09 已认可少年阶段`：玩家通过少量合法练习看见动作质量变化、体态/环境时序、师长对本次状态的有限反馈；**不在此处解锁筑基、丹药、竞技榜、技能海、商业经营**。
- `后续合法阶段`：可研究“时间成本→修行突破决策→选择神通资源搭配→风险/角色关系”，但先按 Owner 决定具体章/成年程度、技能/材料/经济许可范围分别审。
- `制作反证`：大规模太吾式 NPC/社会模拟、随机主线可能在本项目固定 Canon、有限游戏生产里破坏可控性，属于 `SCOPE_COUNTEREXAMPLE` 而非“系统越多越成熟”。

**验证 `CULTIVATE-PROGRESSION`**：玩家不读数值表能否从动作质量/导师反馈看出“成长”；是否必须人为刷几十次毫无差别的训练；跨 Save/Continue 时练习与时序是否保持正确。没有真实 Build 此项为 `NOT_RUN`。

## CASE-07｜《东京物语》：四人家庭戏可用固定空间与克制动作传递情绪

**材料**：[BFI《Tokyo Story: anatomy of a classic》](https://www.bfi.org.uk/features/tokyo-story-anatomy-classic)及[BFI 正式影片说明](https://www.bfi.org.uk/film/65edaa59-6546-57b5-9fa3-9409f93d1383/tokyo-story)（`B1 / WRITTEN_SHOT_DESCRIPTION`）。

**可核具体摄影原则**：BFI 指出小津采用相对固定/低机位、接近正面与室内格线的构图，身体成为家庭空间的一部分；表演、摄影、剪辑都克制且精细规划，不靠不断推拉、转轨或交响配乐引导感情。**并非本轮逐镜复看片段**。

**本项目原创移植（CH01/O01）**：
- `O01-B0`：先确定家门、木桌/板凳、三叔、韩父、韩母与少年韩立的完整空间站位。四人关系要**在一个镜头里能看懂**，不要总是一个“讲话头像”。
- `O01-B1`：三叔提议后，保持同一画面里韩父先看韩立，再看三叔、手收住的动作；如独立切韩父镜，也保留前镜方向（此前 `F-160-DESIGN-01` 即真实合同负例）。
- `O01-B2`：韩母与韩立**可同镜**出现母亲靠近、整理衣袖/看向少年及少年的反应；不要靠字幕写“母亲很牵挂”。
- `O01-B3`：剧情收束后归还世界，室内声过渡家外，不靠无意义黑屏掩盖视觉/空间不连贯。

**有意拒绝**：不把榻榻米机位、50mm真实摄影镜头强硬照搬到 Godot 2D，不要求一切镜头静止。**验收 `O01-FAMILY`**：一名未阅读 GDD 的观看者看无声粗剪能复述“谁推动、谁迟疑、谁牵挂、韩立的情绪”，失败则先返工人物动作与机位，而非增加台词。

## CASE-08｜《七武士》：天气、地形、人物意图是同一套场面调度

**材料**：[BFI 摄影研究《How Akira Kurosawa films command the weather》](https://www.bfi.org.uk/features/how-akira-kurosawa-films-command-weather)（`B1 / WRITTEN_SCENE_ANALYSIS`）。

**可核场景描述**：BFI 列出《七武士》雨中村落临战的不安、人物在雨中的运动与最后雨战的泥泞和可见性；天气不是随便贴粒子，而参与戏剧情绪、动作难度、人物路线与场景一致性。另 BFI 指出黑泽明作品的摄影、构图与地形共同发挥作用。

**本项目 CH04–05 攀行移植**：
- `O04-A`：上山开始，脚下坡/落点清晰，风声/日照/高差让玩家感到路径；**不是强制加入雨天**，原著未规定的天气变化须谨慎，只用合法环境声与视觉线索即可。
- `O04-B`：玩家实际抓边/跨步/失手，地面、动作与角色重心对应；失败先有可读的脚滑/抓扶/稳定点，而不只是进度条扣分。
- `O04-C`：正午与未登顶的既定剧情结论由同一山势/人物劳累/环境声音形成情绪尾声，不能改成胜利获得超规格奖励。

**检查 `MOUNTAIN-STAGING`**：正常/失手路径各录实际玩家片段，天气/声源与地图一致，不让粒子穿墙、不以 CG 替玩家攀爬。**拒绝**直接制造《七武士》战争/大雨/多人混战资产。

## CASE-09｜宫崎骏的“间”与 Disney 声画剪辑：停顿必须有对象

**材料**：[Roger Ebert《Spirited Away》评论里回述其与宫崎骏的访谈](https://www.rogerebert.com/reviews/great-movie-spirited-away-2002)（`B1 / FIRST_PERSON_INTERVIEW_REPORT`），[Disney 官方 Editorial & Sound](https://disneyanimation.com/process/editorial--sound/)（`A1 / OFFICIAL_PRODUCTION_DESCRIPTION`）。

**可核事实**：宫崎骏说明动作之间的“间/ma”是有意放入的时间感；Disney Editorial 则把剪辑、人物对白、临时音乐/拟音、节奏与导演意图从开发阶段就一起迭代，而非全部完成再补音轨。

**本项目采纳**：
- `O01` 韩父收手前/后停顿让玩家理解犹疑；此处静默可**由玩家字幕节奏继续**而非锁定无限等待。
- `O06` 抓腕后给细小的眼神和呼吸间隙，音乐/环境声可以短暂降低，不能用未合法知晓秘密的 VO 把含义讲完。
- `O08` 摇晃小瓶仍**无液体声**，观众通过视觉动作与安静感受不解；不能加魔法音效暗示绿液。
- `N0` 全局世界电影可以有环境声/静默交替，但“留白”必须让观众学到人物处境/时间流动；毫无信息的漫长风景镜只会增大 Skip 压力。

**最低可验 `MA-PAUSE`**：明确在某一停顿中“玩家应注意何处/谁的动作/声音是什么”，若观看者以为冻结、音频故障或等待无意义，则缩短/删去。Disney 音频方法允许原创临时声，不等于商业原声可以使用。

## CASE-10｜Disney Story → Layout → Editorial：分镜不是单张视觉图

**材料**：[Disney 官方 Story](https://www.disneyanimation.com/process/story/)、[Layout](https://www.disneyanimation.com/process/layout/)、[Editorial & Sound](https://disneyanimation.com/process/editorial--sound/)、[Animation](https://www.disneyanimation.com/process/animation/)（均 `A1 / OFFICIAL_PRODUCTION_TEXT`）。

**实际工序与清楚分工**：
1. Story 创作从脚本到 thumbnails/板绘，人物、世界、情绪、时间、构图是一起考虑的。
2. Editorial 在故事板阶段就组成**可观看的故事剪辑**，临时人声/音效/音乐帮助测试节奏。
3. Layout 用场景、角色、道具与虚拟摄影机来**排走位、机位、镜头顺序**，不是等动画全部做完再决定机位。Disney 明确提出是否应**补镜、并镜或删掉不必要镜头**的判断。
4. Animation 负责 anticipation（动作准备）、timing（动作时机）、follow-through/secondary action（动作余韵与次级动作）。这一链条告诉我们：一张角色立绘不是行动的终点。

**项目可消费的四份卡（不另造平台）**：
- `Story Beat Card`：事件/世界/角色/悬念、重要信息与情绪曲线、可删除原因；
- `Blocking/Layout Card`：同一场景四人脚底、桌子、门向、演员目光、相机轴线与动作端点；
- `Editorial/Sound Card`：镜头顺序、临时声音/静默/字幕入点、读屏与玩家输入、两版节拍差异；
- `Animation Action Card`：动作准备→实施→接触→后续反应，所需最少帧/图层/声效与静态低成本替代。

**项目真实生产顺序**：WEB-DESIGN 完成上述`目的/动作/输入/Canon`→Owner对设计审查→获批 WEB-ART 形成可播放样片（允许改变艺术构图但不变剧情事实）→Owner真实看/听样片与低成本版本比较→有授权后生产正式素材/DOT/游戏接线。**不允许先量产美术母图，再用“研究导演手法”补故事。**

## CASE-11｜《Wolfwalkers》：时间轴上的 Animatic 才是可迭代的片子

**材料**：[Frame.io 对 Cartoon Saloon 副导演 Mark Mullery、后期主管 Alan Slattery 的采访](https://blog.frame.io/2021/05/03/made-in-frame-wolfwalkers/)（`A2 / FIRST_PERSON_PRODUCTION_INTERVIEW`）。

**可核实例**：他们明确描述 `script→storyboard→animatic（板绘配临时语音）→多轮剧情/节拍改稿→layout/动画`；团队在正式动画前做过许多版故事剪辑，最后将粗剪作为制作蓝图；森林与城镇分别采取**粗线/结构化线条**等视觉语言区分，表现故事中不同体验。后期通过视频时间点评论协调修订，而不是靠不同 Agent 在 Slack 含糊地说“这个镜头不够电影级”。

**本项目移植**：
- `N0`：既要完整三段“人间→天地→少年”，也要做**完整/紧凑两种有时间轴的可看粗剪**。不是三张 SVG 代表电影已完成。N0 片长 60–120 秒仅为早期试验范围，剪辑反馈可改变。
- `O01`：角色动作和静默的意义须放在完整声画序列里看，不能只分别浏览美丽人物原画/章节卡。
- `O04/O08`：动作影响空间和玩法，Animatic 只能证明视听想法；真实 Godot 玩家操作要另验。
- **评价记录**：`CutVersion | ShotID | TimelineIn/Out | Script/ActorIntent | Media/TempAudioLicense | ReviewTimecode | OwnerComment | ChangeType(ADD/REMOVE/MERGE) | NewPreviewHash | Gate`。

**拒绝**：团队 18 个月/几百人量级的正式生产流程不可照搬成本；只是采用“先剪后做、逐镜有时间码审查”的机制，而不是授权生成整条成熟电影。

## CASE-12｜《卧虎藏龙》：电影级动作从清楚的动作、机位和成本控制来

**材料**：[American Cinematographer：Crouching Tiger, Hidden Dragon — Making an Epic Soar](https://theasc.com/article/crouching-tiger-hidden-dragon-cinematography/)（`B1 / 摄影师采访`）。

**实际案例**：摄影指导 Peter Pau 讨论导演对动作节奏的反复细修、摄影机如何贴近演员，以及实际制作中用少量摄影机、精细的动作/角度设计控制预算。文中也反复强调**事先说明想拍什么**的重要性。可验证的是摄影制作与受访者的叙述，不是本项目应复制武打镜头。

**本项目原创提炼**：重要动作 `起势→过程→接触/失力→余势/反应`。在 CH04 攀行用人物重心、手脚位置、轻响和一两个重点机位，使玩家看懂失败原因；在 O06 用一个可靠的抓腕连续动作和反应，比一堆电影式摄像机乱转有效；在 O08 用手部与小瓶位置准确连贯比单张高精小瓶大图更重要。

**成本拒绝**：不制作威亚、武侠慢动作大战或全 3D 动捕系统；演出风格可以诗意，但无意义升格/越轴不自动提升质量。

## CASE-13｜采用案例优先级与反事实：先让游戏完整，再提高电影感

**真正在本首模块先验的案例链**：

| 模块 | 要先解决的玩家事实 | 对应案例机制 | 最便宜有效原型 | 最容易出现的反证 |
| --- | --- | --- | --- | --- |
| `CH01/O01` | 第一次控制/找门/交互/了解家人/回世界 | CASE-01/02/03/05/07/09/10/11 | 一张可走灰盒＋四人站位／少量表演关键帧＋有声/静音 Animatic | 只播宏大CG不懂玩家要去哪里、父亲镜头删掉动作 |
| `CH04–05/O04` | 玩家自行攀登、失误可恢复、固定结果 | CASE-01/03/04/08/12 | 真正可操作的坡路/稳定点＋动作起止 + 两条录屏 | 美图不可走、风雨遮挡错误、电影替代攀登 |
| `CH06–09` | 练习/时间/反馈可感知、NPC不重复机械说话 | CASE-04/06/09 | 初次/练后两种可见动作、合法时段 NPC语句切换 | 无限重复台词、练习只有进度条 |
| `CH10/O08` | 主动寻找/拾瓶/检查、位置和物件唯一 | CASE-02/03/05/09/10/12 | 地图接地/遮挡＋手部/叶片/瓶子双视角＋Host单结算负例 | 器物浮空/未按拾取就进包、瓶中有水声 |
| `N0 全局电影` | 介绍凡人世界/求道动机/十岁主角起点并交回控制 | CASE-01/09/10/11 + REF-01 | 有声/静态替代的完整三幕故事粗剪，记录压缩版/完整版区别 | 三秒山水冒充世界叙事、Continue强制重放长片 |

**此阶段仍需外部实证的清单（明确未完成）**：`(a)` 真正由本方启动并游玩成熟游戏/记录输入与时间码；`(b)` 取得合法视频进行逐镜编号/时间码；`(c)` 本项目真实 Windows 包的镜头/动作/存档全链；`(d)` Owner/观看者对粗剪的情绪、首控时间与理解的反馈；`(e)` 真实素材预算和商业许可证。本文依据实在的制作资料**完成“案例和机制蒸馏”**，不把它们冒称实机/观众验证。

## 对接标准与审查

- 本研究只有 CASE 事实与`可检验的应用建议`，**具体准则仍由** [GAME-REF-STD-001](../GAME-REFERENCE-STANDARD.md) 的 `GD-01/02/04/06/09/12`、[PERFORMANCE-DIR-STD-001](../PERFORMANCE-DIRECTION-STANDARD.md) 的 `DIR-B/CAMERA/ACTOR/SOUND/EDIT` 和已经认可的 [SRS](../REQUIREMENTS.md) / [GDD](../GDD.md) 决定。旧研究、GH PR 和 Owner最新决策有冲突时以批准范围为准。
- **谁能变更采纳法**：提出 `REF_CHANGE / CASE-ID + Source + OldGD/DIR + NewClaim + Applicable CH/O + Evidence/Cost/Canon + Owner Verdict`，经 Owner/独立 Review 后更新标准；未来 Agent 不靠看一段宣传片就自行切换总方向。
- **真实证据标签**：`SOURCE_TEXT_CASE_VERIFIED / SOURCE_VIDEO_NOT_FRAME_LOGGED / GAME_REFERENCE_NOT_HANDS_ON / PROJECT_APPLICATION_PROPOSED / OWNER_STAGING_REVIEW_PENDING / NO_ART_GO`。有本项目实际玩家证据前，不要写 `PLAYER_VERIFIED`。
