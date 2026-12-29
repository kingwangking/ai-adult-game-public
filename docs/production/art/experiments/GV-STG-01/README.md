# GV-STG-01｜OPEN-B/C × O01 低保真演出编排试验 · WEB-ART 交付索引

> `ISSUE_157 / R1_STORYBOARD_DELIVERED / R2_LOW_FI_PREVIEW_READY / R3_SIDE_BY_SIDE_REVIEWABLE / OWNER_SELECTED_OPEN_C_DIRECTION / OPEN_C_V2_NOT_STARTED / STAGING_DETAILS_NOT_FROZEN`
>
> **不是正式 CG、真正可走的 Godot 地图、素材消费许可、Windows 玩家的视觉质量验收或任何已定的具体演出方案。** 本次由 Owner 通过 Issue #157 授权，独立工作路径，不占用既有 #143 / #144 Writer/Claim。

## 最新 Owner 决策（2026-11-03）

**[查看版本化决定：选择 OPEN-C 方向，提升多模态电影级演出](OWNER-DECISION-OPEN-C-20261103.md)**。

Owner 已正式选择 **OPEN-C** 作为 CH01 首次进入/O01 的**下一轮主导编排方向**。理由是完整可玩 RPG 世界构成游戏基础，因此可以在重要节点增加有叙事作用的动态绘景、声音、人物表演和镜头组织，提高《GAME-VISION-001》明确的电影级多模态体验。**OPEN-B 保留对照/低成本备选**，不是本轮的继续精修优先项。

**范围：** 选 C 的**方向**，不等于批准目前低保真 HTML 的具体时长/镜头/临时音效，也不是正式 CG、G2–G5 或游戏内实机验收。OPEN-C v2 的具体强化仍需后续 Owner 明确开启；本次仅落档。下面两份播放器与 ZIP 保留原字节和 SHA，为旧版 R2 试验证据；历史 R3 初稿的“Owner 未选”状态属于**作出本次决定前的快照**。

## Owner 首屏入口（请按此顺序看）

| 用途 | 可视/可读文件 | 独立性 |
| --- | --- | --- |
| **当前 Owner 唯一审查入口（OPEN-C 已选）** | **[GV-STG-01-CURRENT-OWNER-ENTRY.html](GV-STG-01-CURRENT-OWNER-ENTRY.html)** | 首屏明确 C 已选、v2 未制作；指向正式决策及历史播放 |
| 历史 R3 两案对照（决策前） | [GV-STG-01-OWNER-REVIEW.html](GV-STG-01-OWNER-REVIEW.html) | **HISTORICAL_R3_BEFORE_DECISION**：保留旧待选页面及当时数据，不再作为当前第一入口 |
| **OPEN-B 实际逐镜播放器** | [GV-STG-01-OPEN-B.html](GV-STG-01-OPEN-B.html) | **单个 HTML 离线可打开**；脚本/矢量/样式均内嵌 |
| **OPEN-C 实际逐镜播放器** | [GV-STG-01-OPEN-C.html](GV-STG-01-OPEN-C.html) | **单个 HTML 离线可打开**；3–9s 可调短序幕 |
| R1：拍点/动作/声音/Control | [R1-STORYBOARD.md](R1-STORYBOARD.md) | 含统一 O01 各镜起止时间 |
| R3：结论/负例/未测事实 | [OWNER-REVIEW.md](OWNER-REVIEW.md) | Owner 只需要就节奏与事件编排作反馈 |

**当前审阅先打开 `GV-STG-01-CURRENT-OWNER-ENTRY.html`**；旧 R3 对照及 ZIP 保留原字节。若 Owner 使用旧 ZIP 打开 `GV-STG-01-OWNER-REVIEW.html`，页面显示的“B/C 待选”是**历史快照**，不覆盖 Owner 对 C 的新决定。

**如何打开：** 本仓库是私有 GitHub 仓库，HTML 在 GitHub 文件浏览器中通常显示源码而不执行 JavaScript。点击目标 HTML 的 **Raw / Download raw file**，保存成原文件名，再通过 Chrome/Edge **本地打开**；B/C 单文件各自可播放。如果要从单页对照直接进入 B/C，请把三个 HTML 放在**同一目录**。不需要网络、模型、插件、项目后端或 Godot。浏览器可能限制首次声音自动播放；默认静音，用户主动开启可听到非音乐合成提示音。

### 最便捷的 Owner 离线预览包

**历史离线预览包（决策前原版）：[GV-STG-01-OFFLINE-PREVIEW.zip](GV-STG-01-OFFLINE-PREVIEW.zip)**（28,526 bytes；SHA-256 `8a46a4b175b16a679cd03abe7e5888b882e12ca4c5531530e3313aa4f91d685a`；Git Blob `f42f2569ea91082765be911290e279a88e61b800`）。解压后在浏览器**打开 `GV-STG-01-OWNER-REVIEW.html`**，再通过页面按钮分别播放 OPEN-B/C；ZIP 包内仅有三个原始自包含 HTML，所有文件另保留可阅读 GitHub 源码。此 ZIP 经 PowerShell `Compress-Archive` 生成并由 GitHub private contents API 实际上传到本试验分支，**不是独立影片或 Godot 可运行程序**。

## 原件与 SHA-256 Manifest（已按 GitHub 原始文件 UTF-8 字节独立计算）

| 路径/版本 | SHA-256 (实际文件内容) | Git blob SHA | UTF-8 字节 |
| --- | --- | --- | ---: |
| `GV-STG-01-OPEN-B.html / r1` | `8b390b9f65e02312e330455d4aaebfd853c200cd9cb2bde2d1d03289bf77a6d7` | `1c61beacf057f1d50c082695e5c4605608bfd889` | 30,320 |
| `GV-STG-01-OPEN-C.html / r1` | `91b9208d92fbaa02e7bf10d1331b0bb652f3f578934ea55c1daa6cf24dfa3dfe` | `a92ba4a4852390d3d826421d0829286a017a8e24` | 30,644 |

- **SHA 方法：** 从 GitHub private contents API 读取 UTF-8 文件内容，对真实 UTF-8 字节实现 SHA-256；SHA-256 算法用 `abc` 标准测试向量核对。Git blob SHA 来自 GitHub 实际回读，不是伪造的素材 SHA。
- **原件版本：** 当前分支这两份 `r1` HTML；如后续修改需更新此 Manifest、所有相关 SHA 和审图版本，旧 Review 只对应旧 SHA。
- **权利与来源：** 所有 SVG 造型、静态场景、人物简化形态、动作强调、字幕语义及动态演示代码均由 WEB-ART 为本次内部试验原创；提示声仅浏览器 Web Audio 合成短音，不使用第三方音轨/影片/角色原画；`GV-001` 是已批准顶层视觉意图，但其海报原件没有被直接复制到预览里。历史《凡人修仙传》IP 商业改编权另有门禁，本批只限内部制作研究。
- **人物：** 十岁韩立 / 韩父 / 韩母 / 三叔，灰模非最终 Model Sheet；字幕为**演出情绪和剧情语义示意**，不是小说原文也不是已批准台词。
- **正式剧情：** CH01 O01 固定离家机会的 Canon 不可由 Skip、重看或占位输入改变；真实 Host/Save 未被 HTML 调用。

## R1 → R2 → R3 进度与真实浏览器检查

| 步骤 | 真实结果 | 不得宣称 |
| --- | --- | --- |
| R1 分镜/节拍 | 完整 B、C 两个版本与同一组 6 个 O01 镜头，动作、声音/静默、控制权和时长字段齐全 | 未获 Owner 对任一镜头的成片批准 |
| R2 HTML 文件 | B/C 两份自包含 HTML 已提交、GitHub 回读 SHA & 字节；逐镜 SVG、时间轴、暂停、Skip、模拟门 E、WASD、低动态、默认静音、C 时长滑杆 | 不是真实 2D RPG 关卡；不提供最终动画和正式音轨 |
| **Windows Chrome headless 只读浏览器冒烟** | 从 GitHub API 获取**同一份 HTML 字节**至隔离临时目录；**B、C 均已成功初始化 JS、SVG、时间码**；两案点击按钮后均成功通过 `S01-01 → O01-01 → S01-R`。C 另行验证序幕 Skip 后到同一 S01-01。 | 不声称**自动实时播放时长**已在真人/持续完整浏览器会话中测量；无真实听觉品质测试、用户情绪评分、Godot/Windows 打包运行 |
| R3 对照与结论 | 同镜头/同事件结果对照、负例、工时**定性假设**、First Control 设计时间轴和待 Owner 选择项已提交 | 不是实测演员情绪、自然玩家操作用时、下一批正式开工 GO |

**重要实验数据解释：** B 预演时间轴设定长 `28.5s`、第一可控镜头在 `3.0s`；C 初始 `33.5s`、第一可控镜头在 `8.0s`，调参首控范围 `6–12s`。这些是明确记录的 **ANIMATIC_TIMELINE_CONFIG / NOT_PLAYER_MEASURED**，实际玩家操作停留由玩家决定，不能算成 5 秒的真实探索。

**真实测试细节：** 在隔离的 Windows 临时目录（**不是**项目工作树）执行 Chromium/Chrome `--headless` 页面初始化/DOM 控件模拟测试，无前台占用；浏览器运行后确实生成了 SVG、镜头号和文本。进一步的无界面虚拟时间“播放自动推进”检查未能得到可靠的时间戳变化证据，因此本项记 `NOT_VERIFIED`，**不作为 FAIL/PLAYER_PASS 乱填**，须由 Owner 真人打开 B/C 完整试看节奏。

## 本次下游与验收边界

- Issue [#157](https://github.com/kingwangking/ai-adult-game/issues/157) 是 #149 下受 Owner 授权的**唯一小范围试验**。不触碰旧美术 Writer #143、Godot 实现 #144、GDD/SRS、GV-001 原图版本或历史资产 Manifest。
- **Owner 决定：** 对 OPEN-B / OPEN-C（或要求返工）按 `GV-OD-01` 作唯一变体裁决。WEB-DESIGN 可复核事件和输入规则；WEB-ART 的阶段结果只到 `SIDE_BY_SIDE_REVIEWABLE`。
- **未授权事项：** 正式高精人设/CG、DOT 加工、GAME-I 接线、O02–O09 量产、CH11+、商业传播和成人/未成年混淆。

**审查入口纠偏（F-158-DESIGN-01 / P2）：** 当前 Owner 页面已新增只读导航；B/C r1、历史 R3 HTML、历史 ZIP 内容及其 SHA 均不修改，防止证据失配。当前入口仅表明 Owner 已选 C 的**方向**，不表明 C v2 已产出或原 5 秒被批准。

**下一检查点：** 在 Owner 后续明确授权后，以 **OPEN-C v2** 对序幕情绪、O01 人物动作/视线、声画桥与返回世界进行定向精修；**当前仍未开始制作 v2**，其具体镜头/时长需再审，不自动生成大量母图。