# DIRECT-OBS-001｜真实游戏输入与合法影视片段直接观察（第一批）

> WEB-DESIGN · 2026-11-04 · **DIRECT_OBSERVATION_PARTIAL** · **DESIGN_PROPOSAL_ONLY** · **OWNER_REVIEW_REQUIRED** · **NO_DOWNSTREAM_GO**。
>
> 本文件独立补充 [PR #160](https://github.com/kingwangking/ai-adult-game/pull/160) 的制作资料/文字案例研究；不替换 GDD/SRS，不表示 PR #160 已合并或获批准，不表示全量游戏试玩、整片逐镜分析或自然玩家验收已完成。
>
> 证据等级严格区分：`SOURCE/LICENSE_VERIFIED`、`DIRECT_FRAME_SAMPLED`、`INPUT_EXECUTED`、`IN_GAME_SCENE_OBSERVED`、`NOT_RUN`。**程序向浏览器发送输入不等于人类玩家理解或具有可玩性，也不等于该输入已被剧情/移动系统消费。**

## A. 样本与合法来源（首次记录；R5/FILM-SPR-02 已更新部分结论）

| 证据 ID | 对象/版本 | 来源及权利边界 | 本次直接观察范围 |
|---|---|---|---|
| GM-CC-01 | **CrossCode** 官方 HTML5 `v0.7.1 BETA DEMO`（画面版本标签） | 开发商 [Radical Fish Games](https://www.radicalfishgames.com/crosscode/en/home) / [免费 Demo 入口](https://www.radicalfishgames.com/crosscode/en/start)；仅在提供方网站运行，不抓取/上传付费资源；该旧 Demo **不代表零售完整版** | Windows Chrome/headless，真实键鼠事件、截图、菜单→剧情场景；第五轮已直接确认方向键移动及暂停菜单；尚未实测世界交互/战斗/存档 |
| FILM-SPR-01 | **Spring**（2019；导演 Andy Goralczyk；Blender Animation Studio） | [Blender Studio 官方作品与授权](https://studio.blender.org/projects/spring/pages/about/) 指明 **CC BY 4.0**，署名 **© Blender Foundation \| cloud.blender.org/spring**；本次观看文件来自 [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Spring_-_Blender_Open_Movie.webm)，按授权留来源 | 原文件 **0–约 60 s** 的真实解码抽帧；**非整片**；未听辨声音；不在本 PR 上传视频/截帧 |

## B. GM-CC-01：历史 R1～R4 受阻观测（SUPERSEDED by R5；非真人验收）

**执行环境**：授权 Windows 设备 `DESKTOP-4OTMTLP`；Chrome，无界面 Chromium 自动化；访问官方 `/crosscode/en/start` 返回 HTTP 200；实测单 canvas `1136×640`。使用临时独立目录 `D:\Dev\Temp\web-design-crosscode-20261104\`，游戏仓库未安装额外依赖或写入游戏代码。初版 CC-R1～R4 的受阻描述保留为历史观察，后续 CC-R5 才明确验证移动。

**检查点与实际截图所见**：

| 阶段/证据 | 真实输入 | 客观观察 | 结论 |
|---|---|---|---|
| CC-R1 / `trial.json` | click、Enter×2、ArrowDown、Enter、Right/Up 按住、Escape | 成功显示 `CrossCode DEMO` 主菜单、New Game、灰化 Continue、Options；改变选项焦点后依旧停留菜单 | `TITLE_INPUT_OBSERVED`；**不是地图移动** |
| CC-R2 / `trial2.json` | 点击 New Game 区、Enter、Space、Enter，随后 Right/Down 按住 | 曾出现 `German Language option added!` 模态提示；后截图从标题转入剧情场景、`Initializing avatar` 过渡、桥上的小比例场景角色及右下人物立绘/对白界面 | `NEW_GAME_TO_SCENE_OBSERVED` |
| CC-R3 / `trial3.json` | 从 New Game 入场，自动发送 Enter×28，再按住 Right 2.6 s、Down 2.2 s | 实际截图出现黑场/加载、人物位于桥上、左右人物对白框（含 `Shizuka`），但最终方向键前后截图仍是对话构图，**未证实位置改变** | `STORY_PRESENTATION_OBSERVED`；`PLAYER_MOVEMENT_NOT_VERIFIED` |
| CC-R4 / `trial4.json` | 再尝试 Escape、点击及方向键 | 截图证实该回合仍受标题/语言通知阻隔，未进入可核对的暂停/跳过场景 | `CUTSCENE_SKIP_NOT_VERIFIED`；不可声称 Skip 已测试 |

**可复查本地证据**（仅在连接此授权设备时可读取；不作为仓库内可移植附件）：`D:\Dev\Temp\web-design-crosscode-20261104\trial.json`、`trial2.json`、`trial3.json`、`trial4.json`、对应 `play-cc.js`/`play2.js`/`play3.js`/`play4.js` 以及各 `*.png`；JSON 逐张保存实际截图 SHA-256 和输入次序。代表性截图 SHA-256：R2 `second-04-after-confirm.png`=`bf02baa4d2c0e72508382f4b4f3e26f4f1aede953a2fdb709c7cfc5efb4ad335`；R3 `third-dialog-28.png`=`5d182c3874ab396586ba6b4a0d9d71d4cc860c875dcef2b001ca8b69ab1464d7`、`third-final-right.png`=`d202118b8dad867e7630932e352a60facfb046da419325418033ca96d097c59f`。

**限制**：浏览器控制台曾报告一次自动播放音频因未先交互而失败（`play() failed because the user didn't interact...`）；不代表游戏声桥已听验，亦不据此断言其所有音频有缺陷。该 Demo 较旧；没有完成自由行走、NPC E 互动、战斗、死亡/失败恢复、存档 Continue、情绪认知或真正的人类玩家测试。截图是**真实运行画面**，但脚本执行通过 **不等于** 产品验收通过。

### CC-R5｜从剧情真正交回控制权：新增直接操作证据

**本轮实证进展（2026-11-04）**：在同一官方旧 Demo 的 Windows Chrome 无界面浏览器中，实际执行标题确认→点击 New Game→连续点击推进剧情（65 次测试点击，**不代表原游戏必需65次有效确认**），到达 `Press W A S D to move around` 的可控提示界面。脚本真实按住 `ArrowRight` **2.5 秒**后，截图从角色居于桥中央转为角色进入右侧树丛/小径，摄影机跟随移动；随后 `ArrowDown` **2.5 秒**导致场景继续向下滚动，前景树冠遮挡角色。这里的**画面与人物位置变化**发生在输入之后，足以确认此 Demo 的实际玩家移动反馈；不以脚本发送动作本身充数。

按 `Escape`，游戏显示真实暂停菜单 `Resume Game / Options / Save Game（灰显）/ Return to Title`。故 `PAUSE_MENU_OBSERVED`，**但 Save Game 当前不可用不等于我们已测试存档功能/无法存档的成因**，也没有测试电影 Skip 或任务失败恢复。角色穿越树冠时部分被遮挡是实际截图观察，尚需跟踪合法碰撞和玩家读图效果。

- 原始轨迹：`D:\\Dev\\Temp\\web-design-crosscode-20261104\\trial5.json` 与 `play5.js`，各检查点保存输入次序、UTC 时间和 SHA-256；本地截图仅用于内部核验，不复制商用游戏资产到仓库。
- `fifth-click-65.png` SHA `53f9cea5ce3b90e266372391574b69acbad0d569f23f38c26d694ecec992769b`（已显示 WASD 移动提示、桥中角色）。
- `fifth-after-right.png` SHA `e48c4e8b5b4fbfea85f1fc67c2d247b32a363b3de91c8e765295e6913a14bce0`（角色离开桥、地图/相机运动）。
- `fifth-after-down.png` SHA `21e5573e1b498e65159c8595749e5925b9563fcc2fb126495b5f40228683288d`（进一步移动、树冠遮挡）。
- `fifth-esc.png` SHA `969c642ac5c8f7390130c1c2d6dc589ac01bf7b4c69347725dbc092f9acc58f8`（暂停菜单、存档当前灰显）。

**结论修订**：`GM-CC-01 = GAMEPLAY_MOVEMENT_VERIFIED (bounded) + PAUSE_OBSERVED`；`COMBAT / INTERACT / SKIP / SAVE_CONTINUE / REAL_PLAYER = NOT_RUN`。这里只是对官方旧 Demo 的输入→场景反馈的直接操作验证；**不等同于本项目 Godot 品质、原游戏零售版本或真人可玩性验收**。

## C. FILM-SPR-01：历史首轮 60 秒片段（SUPERSEDED by FILM-SPR-02 完整低清视觉扫片）

- 官方时长 **约 7:44**，作品无对白；本次仅对原片开头获得部分合法文件数据并解码抽帧。源视频容器声明 `464.141 s`、VP9 `2048×858`、24 fps、Opus 双声道；**不能用容器声明误称已看完整片**。
- 获取方式：HTTP Range `bytes=0-12582911`，成功保存在隔离临时目录 `D:\Dev\Temp\web-design-spring-20261104\clip-12m.webm`，**12,582,912 字节部分文件**；SHA-256 `EE125B220D6211014DC5E2B23BF928D2C7CB08B94522F3F54D867042AEC6D432`。最初整片获取中断，因此该证据不声称整片可用。
- FFmpeg 解码开头 60 s，2 s 间隔视觉抽帧合成当地联系表 `contact-0-60.png`；SHA-256 `249509F21357E7905EC7D157857847616E88EEE841B9F3CE022509CC9867AD8B`。此内部工作图未随 PR 分发。

| 序号 | 粗区间（非精确剪点） | 在源片抽帧实际看到什么 | 可验证的叙事/视线功能（研究者解释，而非作者原话） |
|---|---|---|---|
| F-A | 00:00–约 00:12 | 暗色树林、树干/菌状枝干、窄范围光线 | 先以环境造情绪与未知感；对象尚未是人物 |
| F-B | 约 00:12–00:23 | 黑场/片头及过渡 | 用过渡将环境开场与主场景分节 |
| F-C | 约 00:23–00:43 | 雪山与山谷、云雾、山坡的宽景变化 | 交代世界规模/空间方向，尚非游戏操作 |
| F-D | 约 00:43–00:53 | 地表草地与小狗进入/移动 | 从广袤世界转为可识别的生命动作和视线目标 |
| F-E | 约 00:53–01:00 | 女孩与狗的近景互动及正反应 | 用有方向的身体动作引入关系 |

**剪点机器候选**：以 `ffmpeg select=gt(scene,0.15),showinfo` 获取高画面变化候选时间码 `7.007,12.007,15.632,16.882,22.965,29.757,42.924,48.257,52.340,57.174 s`。本算法也可能把转场/强运动/明暗变化误判为剪点；**尚未人工逐帧确认镜头 IN/OUT，不能将其记为严格逐镜完成**。音效、声桥、音乐起止、导演原意和剩余 6 分多钟均保持 `NOT_OBSERVED`；此时只批准写下视觉观察与有待验证的假设。

### FILM-SPR-02｜完整版合法转码已验证，前 77 秒两侧镜头审阅（新增）

在原 12MB 高分辨率片段研究之后，本次成功下载并验证**完整 240p 合法转码版**：`14,866,921 bytes / SHA256 6ca3c688cece8ec54b566d8d19373e830ca52c249aca56132f6febe925491687`，FFprobe 时长 `464.134s`。已按每 5s 一帧检查覆盖全片的四张联系表，并在前77秒对13个机器候选点做前后 `±0.35s` 实际帧对照，能够区分开头部分的明显镜头转换与淡入/淡出。**没有人工逐帧确定精确首尾帧、没有直接听音**；全片 74 个机器候选绝不能当作 74 个确切剪点。详见 [FILM-SPR-01 全片视觉扫片与开场连续镜头校对](SPRING-SHOT-OBSERVATION-20261104.md)。

因此：`FULL_FILM_VISUAL_SAMPLED` 和 `OPENING_CUT_PAIR_REVIEWED` 已有直接证据；`FRAME_EXACT / AUDIO_DIRECTLY_VERIFIED / HUMAN_AUDIENCE` 继续 `NOT_RUN`。以上**更新了旧节 C 的历史“只看到前60秒”状态**，原部分片段证据仍保留便于复核。

## D. 从证据向本游戏设计翻译（尚待 Owner 审批）

| 候选 ID | OBSERVED → WHY | 项目建议 / 避免误用 | 目标与检验 |
|---|---|---|---|
| H-01 WORLD→PERSON | Spring 开场从环境尺度收至动物、人物关系；**具体视觉事实**，节拍解释只是推论 | OPEN-C/N0 不以长风景替代主角行动；世界镜头必须在有效叙事位置将注意力落到韩立/家庭；不照搬雪山或原片秒数 | DIR-N01、O01；审核时说明每镜信息目的，删镜反证 |
| H-02 ENTRY MODAL | CrossCode 标题→额外语言模态→ New Game→剧情过渡有多种输入状态 | CH01 的 New Game / 开场可跳过 / 世界初次可控要分别明示，焦点/确认控件稳定；如有首启提示必须不阻断或误导玩家 | GD-ENTRY、DIR-INPUT；从冷启动真实记录每次输入、首次操控点 |
| H-03 STAGE↔WORLD | CrossCode 在同一游戏运行过程中展示地图小角色、角色立绘及对话（至少视觉层级可直观区分） | O01/O06 允许 2D 游戏场景＋立绘的经济演出，但角色所在场景位置、面对关系和输入恢复必须一致；不可从截图推断其实现技术 | DIR-BLOCK/DIR-MEDIA；镜头前后位置/对白焦点/恢复点核对 |
| H-04 AGENCY TEST | CC-R3 早期发送方向键仍在对白界面，**当时没有确认移动**；后来 CC-R5 已真实确认移动 | 明确验证顺序：`Title → Story Started → Dialogue Advance → First Controllable Input → Movement Response → Interact → Skip/Restore → Save/Continue`；任何环节未证实均不能写 PASS | GD-AT、DIR-AT：PLAYER_INPUT_CONSUMED 为独立验收项 |
| H-05 SOUND EVIDENCE | Film 本次未核听，CrossCode 发生浏览器自动播放阻断日志 | 对声音必须另用真实听音/可审起止；不可拿音频流存在或“电影配乐”文字当作声画同步已验 | DIR-SOUND / NPS：待真正听验 |

**优先使用成熟路径**：上述建议是设计方案与可验证实验，而非宣布美术/代码已经具备。不能借用商业游戏音画资源作为项目素材，也不能复制 Spring 的具体人物构图来替代本项目原创方案。

## E. 缺口 / 下一门槛

1. `NOT_RUN`：CrossCode Demo **进入可自由移动状态后的移动已直接验证**；尚缺 NPC 互动、战斗、失败/恢复、Save/Continue 与玩家认知；《原神》等其他商业游戏没有亲自运行，不计入样本；我方最新 Godot Windows 游戏真实实操尚未执行，本地仓库基线过旧不得冒充当前验收。
2. `NOT_RUN`：Spring **全片低清视觉抽帧及开头77秒剪点两侧核对已执行**，但逐帧精确 IN/OUT、连续正常速度观看/声音听辨、其他合法电影/动画样本仍未完成。
3. `NOT_RUN`：两个或更多真人玩家的理解/情绪验证、对照组和反例；本轮独立 Owner HTML 作为**待审候选**已提交但不代表 GDD 正式升级；独立 Review 已出 P2 需修，新 HEAD 仍待复核及 Owner 审批。
4. 研究输出只可作为 **`DESIGN_PROPOSAL`** 经 Owner 裁定进入 [GAME-REFERENCE-STANDARD](../GAME-REFERENCE-STANDARD.md)、[PERFORMANCE-DIRECTION-STANDARD](../PERFORMANCE-DIRECTION-STANDARD.md)、GDD；**不得向 WEB-ART、DOT、GAME-I 派工，不得合并为正式规范**。

## F. 审查要求

请 WEB-REVIEW/Owner 以本 PR 精确 HEAD 检查：版权署名、时间码与算法区分、运行截图哈希/输入事实、零售版与旧 Demo 区分、设计译码是否越界、所有 `NOT_RUN` 是否未被夸大。审查通过也只是研究证据质量通过，不是游戏产品质量通过。
