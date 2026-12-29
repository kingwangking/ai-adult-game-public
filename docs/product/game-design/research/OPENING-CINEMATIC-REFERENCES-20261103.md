# 世界开篇、电影化叙事与分镜流程｜可核对参考证据（SRC）

> **研究事实层 / WEB-DESIGN / 2026-11-03**。这里只保留原始来源、可核实论点、限制及事实等级。**采用与拒绝某种设计方法的唯一消费规则在 [REF-DISTILL-001](../REFERENCE-TO-DESIGN.md)**，具体的产品分场在 [OPEN-C v2](../OPEN-C-V2-DESIGN.md)。这份研究不是第二套 GDD、不是剪辑素材库、不是第三方 IP 或制作授权。
>
> **证据分级**：`SOURCE_TEXT_CHECKED`＝已检索官方制作方网页或原始制作访谈文字；`OFFICIAL_VIDEO_LISTED_NOT_FRAME_ANALYZED`＝找到制作方官方视频，但没有在本轮逐帧审片/记录精确镜头时间码；`PROJECT_TRANSLATION`＝本项目原创设计推导，不是原作品事实。视频长度、玩家行为、具体秒数、预算/制作成本如未实测必须写 `NOT_VERIFIED`。

| Source ID | 可核对原始发布者/资料 | 来源本身明确支持的事实 | 本项目蒸馏流向；不得推断的内容 |
| --- | --- | --- | --- |
| `SRC-W3-01` | CD PROJEKT RED 2014-10-24 [The Witcher 3: Wild Hunt “The Trail” Opening Cinematic](https://www.cdprojekt.com/en/media/news/watch-the-witcher-3-wild-hunt-the-trail-opening-cinematic/) | 官方明确将其命名为 `opening cinematic`，说明用途是预示主线冒险、建立角色追寻/剧情预期 | [REF-01](../REFERENCE-TO-DESIGN.md) → `N0 / WORLD_OPENING_FILM`：整个故事级片头不同于局部屋檐氛围；**不能据此声称片长、顺序、逐帧结构已核实** |
| `SRC-BG3-01` | Larian Studios 2020-02-27 官方 [Baldur's Gate 3 Opening Cinematic](https://www.youtube.com/watch?v=jNY7AEQ59-8)；官方[产品介绍](https://baldursgate3.game/about) | 官方发布 opening cinematic，产品介绍强调电影化剧情、自由探索和玩家行为 | [REF-02](../REFERENCE-TO-DESIGN.md) → 长片后也必须回到 RPG 操作与玩家身份；不复制开篇角色/寄生虫/剧情，也不声明本轮已从视频记录实看片段时间码 |
| `SRC-TLOU-01` | Naughty Dog 官方 [Building the Last of Us Opening Scene](https://www.naughtydog.com/blog/building_the_last_of_us_opening_scene) | 制作方说明游戏/改编影视开场中，人物、家庭关系、视角、环境光声影响情绪建立的方式 | [REF-03](../REFERENCE-TO-DESIGN.md) → `N0` 宏观世界必须落到少年韩立与家人；`O01` 用动作/反应而非背景旁白；不照搬恐怖灾难或剧情 |
| `SRC-GOW-01` | PlayStation Blog 2018-09-28 [The Art of the Scene: Cinematic Challenges in God of War](https://blog.playstation.com/2018/09/28/the-art-of-the-scene-cinematic-challenges-in-god-of-war/) | 摄影/场景制作公开说明人物动作、光影、门口位置与连贯镜头的影响，也解释高成本跨团队难度 | [REF-04](../REFERENCE-TO-DESIGN.md) → `N0→P0→W0` 与 `W1→O01→R0` 的空间/光/声音桥；不要求一镜到底或 3D 引擎 |
| `SRC-ANIM-01` | Disney Animation [Story](https://disneyanimation.com/process/story/)；Pixar [Story and Art](https://sciencebehindpixar.org/pipeline/story-and-art)；Frame.io [How Wolfwalkers was made in Frame.io](https://blog.frame.io/2021/05/03/made-in-frame-wolfwalkers/) | 官方制作工序与《Wolfwalkers》团队访谈说明草图/故事板/临时音/Animatic 能在正式素材投入前检验叙事和节奏 | [REF-05](../REFERENCE-TO-DESIGN.md) → `设计分场→Owner审查→ART有界Animatic→看实际视频→删/保镜头`；未验证实际制作时长与本项目可用预算 |

## 可推翻和重审的触发条件（非泛化参考清单）

- **设计手法被证据否定**：实际 Owner/玩家观看发现 N0 造成冗长等待、未提供世界信息或信息超出 Canon 时，缩短、剪掉冗余镜头、修改媒介；不能用“成熟 RPG 有长 CG”压过本游戏的实际玩家体验。
- **与来源/角色知识冲突**：任何提议展示修仙体系的具体秘密、成年韩立未来、绿瓶、特定宗门历史、未知角色经历，必须提供经过批准的原著 Canon 来源与时点，否则 `WORLD_LORE_SOURCE_GAP / BLOCKED_BY_DESIGN`。
- **第三方音画/版权**：本文只引证事实和抽象技术，不授予画面、角色、片头音轨、原著原文、游戏电影素材的复用/改编/商业使用权。
- **新的参考证据出现**：先补本文件 `SRC-*` 的原始 URL/来源等级/确认内容 → 提出对 `REF-DISTILL-001` 哪一条的`旧规则→新规则`影响 → 走 Owner 批准的 DESIGN PR。不可让 Agent 每次凭记忆重新“选择一个成熟作品”。
- **阅读顺序**：这个文件只在需要判断参考是否真实、是否适用时打开；**做设计先读已蒸馏 [REF-DISTILL-001](../REFERENCE-TO-DESIGN.md)，不用重读全部研究来重新发明方向**。

**本轮未执行**：原片逐帧拉片、真实玩家评分、预算/片长计时、商用版权许可或外部网站素材下载；上述事实与产品设计推导分别标明，不以引用官方文案当作工程实证。
