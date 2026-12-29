# GAME-VISION-001｜游戏产品与艺术总愿景图

> **WEB-ART 应 Owner 指示建立的跨 Agent 统一命名与权威引用记录（2026-11-03）**
>
> 稳定 ID：`GAME-VISION-001`，简称 `GV-001`。
> 版本：`v1.0-original`，原始海报原字节**不可覆盖**；该图是**产品体验 × 美术表现 × 多模态演出**的共同顶层视觉基准，供 Owner、WEB-DESIGN、WEB-ART、GAME-I、DOT、WEB-COORD 跨会话引用。其地位高于单张角色/场景 Art Golden，但**不替代具体获批 GDD/SRS、角色 Canon/年龄/版权和真正的运行验收**。
>
> 状态：`OWNER_SELECTED_VISION_REFERENCE`；不是 `GAME_IMPLEMENTED`、`G2_G5_ACCEPTED`、`ALL_POSTER_ASSETS_LICENSED` 或 `PR_MERGED`。

## 1. 一张图、一种身份，不同访问路径

| 字段 | 唯一标识 / 已验证事实 |
| --- | --- |
| 正式名称 | **游戏产品与艺术总愿景图**（Game Vision Master Reference） |
| 稳定引用 ID | **`GAME-VISION-001` / `GV-001`** |
| 原始图标题 | 《多模态剧情演出系统·让小说世界真正活起来》 |
| 图片版本 | `GV-001/v1.0-original` |
| 原始 PNG | 1536×1024、RGBA，原字节文件，禁止静默重生成或压缩替换 |
| **SHA-256（字节主身份）** | `0e0ef4cbe01c871e0b691a09eb32e7abb5846cee4f43fe7298e137a17df42fc7` |
| Library 原件 | `/AI游戏/美术视觉基线/G1-20261102/owner-references/OWNER-RECOVERED-MULTIMODAL-POSTER-20261103.png` |
| Library ID | `PRIVATE_LIBRARY_ID` |
| 原文件来源 | Owner 在 WEB-ART 会话实际提供的历史设计海报（本次未重作、未声明其各类引用图片可商业复用） |
| 本地 Agent | 可以使用 Owner 已授权/本地确实存在的同原字节副本；**路径应由该 Agent 核对，不得虚构**。对照相同 SHA 后使用同一 `GAME-VISION-001` 名称 |
| GitHub | **本 Markdown 为统一可检索权威索引**；截至本文提交，**原 PNG 尚未实际进入 GitHub 树**，不可声称仓库已托管图像。后续如获 Owner 授权提交原件，回填真实仓库路径并再次校验字节 SHA |
| 关联 G1 与失败记录 | [G1 当前艺术方向与试验审查](../production/art/G1-20261102-OWNER-DECISIONS-AND-WORLD-FAILURES.md) |
| 当前具体产品权威 | [多模态产品方向](../product/multimodal-performance-direction.md)、[多媒介规范](../product/game-design/MULTIMODAL-ART-STANDARD.md)、[首模块演出规格](../product/game-design/GCH-OPEN-01-PERFORMANCE.md) |

**使用规则：** 任何 Agent 只需要报告 `GV-001/v1.0-original + byte SHA256 + 实际可访问路径`，就知道是同一张图。若文件不可读或哈希不符，状态必须是 `VISION_REFERENCE_UNVERIFIED`，不可凭描述/类似效果图宣称看过原图或重新生成“同款”覆盖它。

## 2. Owner 要求此图统领的体验与美术

**游戏产品（Design）**：这是一款有完整基础玩法和世界连续性的 RPG，不是静态小说或连续短片。核心玩家体验为 **RPG 自由探索/交互/必要战斗 → 合法事件触发与场景过渡 → 内容驱动的多媒介剧情演出 → 明确反馈与恢复玩家对世界的控制**。按故事内容选择电影式镜头、精美人物、场景绘景、音乐/音效、动态分镜、卷轴、书法、漫画、书信、梦境、短片等恰当的叙事形式；经作者定稿的内容必须可离线运行。AI 用于内容制作及有界可选运行时增强，而不是替代 RPG 本体。

**美术（Art）**：将图中**世界舞台与剧情演出舞台统一为一个有身份/时点/空间锚点的世界**；正常地图承担玩法与节奏，重要剧情允许切到更精美的人物与其他恰当的艺术媒介。Owner 于本轮 G1 进一步确认：**可玩世界不能看起来像一张扁平的平面贴图，必须有可信的空间体积、纵深、前中后景遮挡、自然光影和人物接地感。** 这可用 Godot 2D 实现，不等同于 3D 模型/复杂动态光照。人物美型需要精美、仙侠气质突出时进一步提升。

**版本优先级与冲突**：
1. **本图是跨专业顶层愿景/体验基准**，Owner 明确要求 WEB-DESIGN 以此为上游改进依据，WEB-ART 不得将其视作只管图片的参考图。
2. Owner 最新声明**全面沿用此前整体方向，包括游戏世界**。因此此前把海报的像素地图表现**自动替换**为另一套复杂高清绘景的建议**不能视为无需再审的权威决定**；游戏世界仍须优先符合 `GV-001` 的可玩、统一、**有立体空间感**的呈现目标。像素、手绘、2.5D 视觉术语与最终制作规格由 Owner 对实际代表性画面和技术证据共同裁决，不能由某条旧提案静默替换。
3. 图中每一处具体 HUD/人物/年龄/剧情素材仅是**历史示例**，不自动改写现行已批准 SRS/GDD/Canon。尤其当期 CH0001–0010 是十岁少年主角阶段；成年关系类示意不准擅自挪到本批，也不因图中存在就获得内容许可或生产 GO。
4. 与具体已批准 SRS/GDD 有冲突时，**先记录冲突并提交 WEB-DESIGN/Owner 裁决**；不要用一张示意海报直接修改玩法或验收目标。Design 修订经 Owner 批准进入主干后，该修订成为本图愿景在具体系统上的执行合同。

## 3. 跨 Agent 使用方式与变更门禁

- **Owner**：最终批准 `GV-001` 的版本、使用范围和任何改版。
- **WEB-DESIGN**：以 `GV-001` 为顶层产品体验视觉输入，对照既有 GDD/SRS，提出可执行玩家流程、镜头演出/交互/验收的变更；当前本文**不代替 Design 实际修改或审批**。
- **WEB-ART**：用它保证世界、角色、界面、演出与跨媒介连续，所有子图片型 Golden 都引用 `GV-001` 并有自己的文件/SHA/批准范围。
- **GAME-I/DOT**：只消费已由对应上游批准的素材与规格；不得因海报出现某种视觉或动作就自动实现、切图或扩大当期 Claim。
- **WEB-COORD/Review**：独立核事实、版本、权限、实际运行与示意的差距，不把 PR 合并、PNG 存在和玩家验收混淆。

**版本变更**：原始 `GV-001/v1.0-original` 永远保留。如果 Design 修订后确需更新总愿景，另建 `GV-001/v1.1` 或经 Owner 决定使用新 ID，记录新实际原图 SHA、所替代版本、原因、Owner 批准链接和受影响的 SRS/GDD/Art/消费方；**绝不以同名覆盖已批准原字节**。

**项目当前事实**：这是 G1 与产品方向协作的共同视觉参照；没有声称整体游戏已达到海报效果。所有 Gate 状态仍按 [当前 G1 文档](../production/art/G1-20261102-OWNER-DECISIONS-AND-WORLD-FAILURES.md) 和 [Issue #149](https://github.com/kingwangking/ai-adult-game/issues/149) 的最新实证独立记录。
