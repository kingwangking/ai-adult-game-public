# 美术生产工具链 V1｜工具选择、使用边界与交付合同

**状态：OWNER_DIRECTED_RECOMMENDED_TOOLCHAIN / TOOLS_NOT_ALL_VERIFIED（2026-11-02 收敛）。** 工具选择作为工作默认建议纳入主干，**不代表软件已安装、端到端打通、获得付费/商业许可或 Owner 批准了任何图片。** 原始候选来自 [PR #150](https://github.com/kingwangking/ai-adult-game/pull/150)。配套[轻量流程规范](ART-PRODUCTION-WORKFLOW.md)使用，解决“有 G1–G5，但实际谁用什么软件、产什么文件、怎么交接”的问题。**不代表工具已全部安装或编辑链已跑通；不新增美术生产授权/订阅/软件安装。**

> **2026-11-05 路由/时点澄清**：本文件中“本轮未进行 Firefly 新生成”专指 **2026-11-02 工具链收敛时点**；后来 [#168](https://github.com/kingwangking/ai-adult-game/pull/168) 实际生成了新 G1 候选，但被 Owner 判为 **G1 画质 FAIL/HOLD**，不能由此推定 Firefly 出图达到产品标准或任一正式消费门禁。**所有媒体原件默认存受控 Library/Drive，Git 只记清单/来源/位置/Hash；具体例外和历史迁移条件请统一查 [ASSET-HANDOFF](ASSET-HANDOFF.md#art-media-repository-policy)**，不要在工具清单另建存储制度。

## 一、少量默认工具，不建立另一个平台

| 阶段 / 责任人 | 本项目建议默认工具 | 具体用途与原样交付 | 使用状态 / 备选 |
| --- | --- | --- | --- |
| **美术参考、风格探索 / WEB-ART** | ChatGPT **ImageGen**；需要Firefly风格参照/原图局部编辑时用 **Adobe Firefly** | 只针对明确GDD场景生成少量构图/角色/环境候选，保留完整源图、参考来源、审图PNG；不得把提示词/一张AI图当可玩地图 | ChatGPT生图已在旧项目使用，Adobe连接+既有素材检索本轮已验证；**本轮未进行 Firefly 新生成或商用许可验收** |
| **完整画面精修、可编辑母稿 / WEB-ART** | **Krita**（首选免费分层主稿，格式 `.kra`），若已有合规桌面授权与实际环境，则可用 **Adobe Photoshop `.psd`** | 环境、人物、前后景、互动道具、文字参考层分开；局部修图、遮挡、明暗/色彩统一；导出一张完整可审 `preview.png` | **尚未验证本机可运行 Krita/Photoshop桌面版**。Adobe ChatGPT连接已有局部编辑/调整工具，但**不等于可完整替代桌面分层PSD作者工作**。只有完成一次分层保存→重开→导出试验才标READY；安装/购买需另获Owner许可 |
| **UI / WEB-ART** | **Figma**（编辑式布局、控件 Variant、Focus/Hover/Disabled、大字号） | 标注玩家整屏的HUD/字幕/按钮尺寸、控件状态、焦点层；输出可查看设计链接和 `SVG/PNG` 参考/图层，**真实文字/焦点交给Godot原生Control** | 本轮 Figma `whoami` 实测成功，Starter团队Full seat；**项目UI文件创建、图层导出、Godot对照尚未端到端验证**。不要求每幅地图都进Figma |
| **2D场景与镜头 / GAME-I（WEB-ART给目标）** | **Godot已有项目**：Camera2D、TileMapLayer/TileSet、Sprite2D、AnimationPlayer、CanvasLayer/Control | 游戏真实可走地图、遮挡、地形/碰撞、人物比例、HUD、演出入场与世界返回；返回同源码Windows实机截图 | 既有Godot工程已在项目使用；当前源码工作树及版本须由GAME-I独立核实。**不允许为适配图片让程序擅改玩法或2D相机路线** |
| **动作、图集、音画加工 / DOT** | 原有获授权图像/动画/音频处理工具；简单序列可从Krita输出PNG帧，最终以Godot SpriteFrames/AnimationPlayer/Tween消费 | 抠图、透明PNG、图集或帧序列、音频轨、尺寸/轴心、前后景遮挡、源SHA/导出合同 | 技术加工以DOT既有能力与经实际试验的工具为准。**不强制 Blender / Aseprite / After Effects / 新DAW**；特殊动作必要时单独选择工具、先试一个样本 |
| **原件保留 / WEB-ART + DOT** | **受控Library / 既有Drive交换目录** | 原生成图、可编辑母稿、按设计导出PNG/SVG、动画帧、审图母版、来源Hash/License，统一父画面/批次ID | 旧项目已使用Library/Drive；大媒体不放公开Git或使用付费Git LFS；上传后至少读取一次回验证据 |
| **规则与Owner评审 / 全员** | **GitHub Issue/PR + Slack原线程 + Owner现有离线HTML审图页** | GDD/SRS版本、Claim、每批唯一Target、1–3项合并返工意见、精准消费许可、Windows验证链接 | 已在用；**不再另建一套Canva看板、Figma管理台、任务数据库或PR/PNG流水线** |

**当前不作为主链的工具**：Canva/Adobe Express 可选做公开汇报、审图展板或展示文档，但**不是完整游戏原画/可编辑分层主稿**。本轮 Canva 连接检索成功、项目同名设计0项；Figma已认证、Adobe已能搜旧资产，**皆不意味着已制作出本项目新美术**。Blender用于必要的3D/2.5D专案，Aseprite用于确有像素美术时；本开篇手绘2D不因其流行而强制使用。

**历史差异裁决（#83 → #150）**：可编辑分层整屏主稿是需要持续构图、遮挡、UI和派生消费时的交付目标，需真实保存→重开→透明导出验证；**单张独立 AI 概念/风格候选不强制制作 KRA/PSD**，但只可标 `ART_CANDIDATE`，不得把单PNG或提示词充当完整分层工程文件。只有确定消费者时才进行必要裁切/图集与技术派生，不为流程本身扩产。

## 二、不同类型内容怎么用（不强迫每个资源走全套）

| 产品内容 | 最短可行制作路线 | 禁止事项 |
| --- | --- | --- |
| **家外可走地图 S01** | GAME-I给真实地图/Camera2D/可走边界 → WEB-ART同一几何灰盒或参考画面上做风格候选 → Krita/Photoshop分层地面、建筑、遮挡、人物与HUD整屏 → Owner G1/G2 → DOT最小地形层、Godot G3 | 用有地平线的CG冒充地形；先生成完整大图再移动碰撞来迁就；只交漂亮背景不交入口/角色/UI |
| **室内人物对白 S02/O01** | WEB-ART ImageGen/Firefly取得人物/房间候选 → 画面分层精修、四人站位和十岁韩立时点一致 → UI版式可在Figma做控件状态 → 场内动作/近景/对白/返回分镜 → DOT适配、Godot播放 | 静止大头像+一行字幕冒充沉浸式演出；少年成人化；把动态字幕烘焙到背景 |
| **攀行 S05/O04** | Godot真实稳定点/可抓点灰盒先行 → WEB-ART设计竹林、岩壁/绳索可读表面和抓握/失手姿态 → DOT做动作帧/轴心/遮挡 → GAME-I实际操作与声音/疲劳反馈验证 | 电影镜头代替攀行玩法；假装登顶；纯QTE或进度条冒充抓握 |
| **拾瓶 S12/O08** | 可走秋山地图触发 → 手/树枝/叶片/密封瓶分层 → 主观检查三个动作（查看、摇晃、试开失败）关键帧和声音Cue → 返回地图；只在该叙事时点使用 | 展示绿液、瓶内神光、已打开瓶盖或未来解释；不能用旧夜观开瓶资产直接复用 |
| **Title、HUD、Settings、对话** | WEB-DESIGN签功能状态 → WEB-ART在Figma标布局/组件变体并与场景整屏合成 → 输出原生Control状态和有合法字体的UI纹理 → GAME-I在Godot复建/测140HC | 将含文字的整屏PNG贴成不可操作UI；复制GDD HTML CSS当游戏最终美术 |

## 三、统一资源格式：**原稿可以不同，消费接口必须清楚**

- **整屏审图**：`SCREEN_ID/target-vXX.png`，首模块审图基准1920×1080；同屏角色、环境、HUD、提示/对白/动作和安全区。720p/原Godot640×360及100/140HC缩屏检查是**单独验证**，不等于图片重采样后即可发布。
- **可编辑原稿**：`SCREEN_ID/master.kra`（Krita）或`master.psd`（实际用Photoshop时）；如须跨编辑器交换且技术测试成功，才另出`.ora`。不得以不可恢复的扁平PNG或AI prompt冒充分层母稿。
- **给DOT的加工源**：只在Owner批准目标/授权消费后交透明PNG或分层源及**parent screen ID、layer名、原图宽高、alpha、BBox、pivot/脚底点、遮挡前后、动作帧/时序、音画Cue**；无需求不提前批量切图。
- **给GAME-I的资源**：按实际需求导出`*.png`、`*.svg`（Godot导入前验证）、逐帧PNG/atlas、实际许可字体和音频`WAV/OGG`，并带动作名/方向/轴心/尺寸/状态。Godot导入、压缩、控制逻辑由GAME-I负责。
- **美术证据/版本**：在原Issue/PR或每批一个轻量Manifest里记**源场景/时点/产品SHA、文件名/尺寸/真正可访问的Library路径、SHA256（只在拿到字节时）、许可/年龄状态、当前Review结果、下一消费者**。不新建全局审批数据库，不给未验证的文件填虚假Hash。
- **字体/版权**：UI多语字体用依法取得并可发布的字库；静态书法Logo需要单独来源及授权。审图可使用替代文字，但程序不能把未授权系统字体复制进游戏；未成年人物全部非性化。AI工具输出不自动代表原著改编或商业素材发行许可。

## 四、工具链是否真的可用：只做一次最小技术通路试验

这不是新增G6门禁。**在实际批量生产前，按 Owner 逐步授权用旧合法候选做以下非正式资源样本，不创造新剧情/母图：**

1. **分层作者通路**：在拟定的Krita或Photoshop桌面环境打开一个合法旧候选，建立至少地形/人物/UI参考3独立层，保存KRA/PSD、关闭后重新打开，导出全屏PNG与单独透明层；核像素尺寸/透明度/文件可读。**本轮尚未实际完成，状态 TOOLCHAIN_UNVERIFIED。**
2. **Figma UI通路**：建立一个临时按钮Normal/Focus/Disabled及100/140%字号变体，验证组件/文字仍可编辑、导出PNG/SVG与Godot原生Control的关系；**目前只验证登录，未完成实际导出**。
3. **DOT → Godot通路**：用一张已批准或授权的无敏感旧贴图，DOT导出一组帧/遮挡/轴心数据，GAME-I在隔离Godot场景导入并截图，检查地面走路、遮挡及焦点可用；如无授权，只做文档核对不调用下游写权限。
4. **证据回路**：将同一最小样本的源稿、预览、来源SHA和审图意见放入当前Library/PR；确认 Owner 能在原有审图页看到并返工，而不需新建账号、服务器或管理系统。

**试验只测工具可行，不是美术风格/游戏品质通过；通过后不必每批重做。失败记录具体工具、输入、输出、权限/格式问题，再选择一个备选工具，不因个别连接器不可用停止全部美术设计。**

## 五、2026-11-01 本轮实际探测记录（限定环境，不泛化）

- **Adobe**：当前ChatGPT Adobe连接初始化成功；CCAsset真实检索到多项2026-10既有Firefly生成资产；可用工具列出ImageGen、局部修图/背景抠除/效果/矢量化等。**未用此连接完成本批新的像素编辑或PSD分层可编辑回写**。不据此宣称Photoshop桌面已安装或Adobe Stock已买许可。
- **Figma**：`whoami`成功，Starter团队Full席位，`code_layers_enabled=false`；可用设计与组件相关工具入口，但尚未实际创建本项目编辑文件/导入资源/导出到Godot。不要求安装桌面客户端才能作网页UI设计，但需实际试一份组件。
- **Canva**：连接`search_designs`可用，按`ai-adult-game`搜索未找到既有设计；暂不作为游戏资产源。
- **远程Windows**：Desktop Commander只读探测显示授权设备在线；常规`PATH`、C:\Program Files常用安装路径及Windows卸载登记中**未找到**Krita/Photoshop/Blender/Aseprite/Godot/FFmpeg等相关程序。**这不代表它们在其它目录或另一台美术机器不存在**，亦未调用安装、付费或修改本机状态。要把Krita/PSD设为正式母稿，需要Owner明确使用的艺术工作机并完成工具通路试验；不得给GAME-I的Godot工位强装无关工具。
- **真正项目运用情况**：旧A02标题示意曾用离线合成；本轮**没有**据此认定存在可编辑PSD/KRA或Figma游戏UI文件。旧生产成果只作候选复用，要按最新GDD重新审核。

## 六、采购与自动化纪律

**本轮需要决定的不是十款软件，而是一个分层母稿编辑工作位能否就绪。** 推荐先采用免费Krita作为正式层稿工具（同等已有Photoshop授权可直接替代），Figma负责UI，ImageGen/Adobe负责概念/局部精修，DOT负责加工，Godot负责实机；没有必要一开始采购After Effects、Blender、Aseprite或新资产平台。新软件安装、费用和更换游戏引擎须由Owner明确许可。

**状态：TOOLCHAIN_SELECTION_BASELINE / HISTORICAL_CONNECTION_CHECK_ONLY / LAYERED_MASTER_SMOKE_PENDING / NO_NEW_ART_BATCH_GO / NO_AUTOMATION_RESTART / NO_DOT_GAME_I_NEW_DISPATCH。** 2026-11-01 探测是历史快照，未来实际执行时须重新核验当前设备和授权。

### 官方能力参考（链接不是项目已通过证据）
[Godot 2D TileMapLayer](https://docs.godotengine.org/en/4.5/tutorials/2d/using_tilemaps.html) · [Godot SpriteFrames/AnimatedSprite2D](https://docs.godotengine.org/en/4.5/tutorials/2d/2d_sprite_animation.html) · [Figma互动组件/Variants](https://help.figma.com/hc/en-us/articles/360061175334-Create-interactive-components-with-variants) · [Krita动画PNG序列](https://docs.krita.org/en/reference_manual/render_animation.html) · [Adobe for ChatGPT](https://helpx.adobe.com/creative-cloud/apps/integration-with-other-apps/adobe-connectors/adobe-for-chatgpt.html)
