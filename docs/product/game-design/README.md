# AI 游戏｜WEB-DESIGN 产品设计唯一入口

> 路由版本：2026-11-04。**本页仅承担文档导航和权威状态解释，不再复制 GDD、研究报告或历史 PR 的正文。** 当前主干已合并 #160、#164、#165 的设计交付及 #161 的类型级程序能力；合并不等于所有设计候选获得 Owner 批准，更不等于游戏已制作完成。

<a id="current-role-route"></a>
## 一、五层清晰路由

| 层次 | 入口 | 负责解决的问题 |
| --- | --- | --- |
| **L0 愿景** | [GAME-VISION-001](../../vision/GAME-VISION-001.md) | Owner 已选的 RPG 世界、多模态演出和玩家始终作为主体的总体目标；海报不是正式可消费美术 |
| **L1 已认可范围** | [SRS / REQUIREMENTS](REQUIREMENTS.md) → [来源与章节边界](SOURCE-ARC-SELECTION.md) → [CH01–10 已认可设计审查](GCH-OPEN-01-DESIGN-REVIEW.html) | 十岁韩立、Canon/年龄/知识、2D、Host/Save、当前章节范围；区分已经认可的范围与未来提案 |
| **L2 唯一完整设计** | **[GDD v1.6](GDD.md)** → [同版 Owner HTML](GDD-OWNER-REVIEW.html) | 全游戏定位、核心循环、系统、CH01–10、GV-001、GD/DIR 与六项实证原则；后期未批准的数值/玩法仍为 PROPOSED |
| **L3 单元消费** | [PLAY-01 完整玩家体验](PLAY-01-PLAYER-EXPERIENCE-SPEC.md) → [PLAY-01～06 顺序](PLAYABLE-CONTENT-PRODUCTION-PLAN-20261104.md) → [O01–09 演出约束](GCH-OPEN-01-PERFORMANCE.md) | 在已定 GDD 基础上完成具体输入、反馈、剧情、异常和验收；不能据此自动派生产批次 |
| **L4 方法与证据** | [GD 成熟游戏设计方法](GAME-REFERENCE-STANDARD.md)、[DIR 电影级演出方法](PERFORMANCE-DIRECTION-STANDARD.md) → [研究](research/README.md) / [证据](evidence/README.md) | 按实际设计缺口追溯来源、反证与实际操作；不在研究记录中另建产品权威 |

**事实和批准的区别：** GV-001/OPEN-C/C2-EMOTION 是 Owner 已选方向；CH01–10 是已认可的特定故事和产品范围；GDD v1.6 因 #165 合并成为最新设计稿，但其中显式标记的后期系统、演出节拍及具体消费仍遵守 Owner 门槛。#161 **已合并 main**，仅表示其有界技术能力已入库，并未自动取得 PLAY-01 内容生产授权。

## 二、按角色进入，不必从头阅读所有历史

| 使用者 | 第一跳 | 第二跳 / 限制 |
| --- | --- | --- |
| **Owner** | [OWNER-REVIEW](OWNER-REVIEW.md) → [GDD HTML v1.6](GDD-OWNER-REVIEW.html) | [PLAY-01](PLAY-01-PLAYER-EXPERIENCE-SPEC.md) 的具体版本、艺术与生产分别裁决；HTML 选择只是本地草稿 |
| **WEB-DESIGN** | SRS → GDD 对应 S/CH/O → PLAY-01 | [工作规则](RESEARCH-TO-DESIGN-WORK-RULES.md)；仅改原设计缺口，不从头重造 GV-001 |
| **WEB-ART** | Owner 已批准的事件与 GDD → [多媒介产品要求](MULTIMODAL-ART-STANDARD.md) | [导演方法](PERFORMANCE-DIRECTION-STANDARD.md) 服务产品目标；具体整屏、造型、镜头及动态美术由 WEB-ART 负责 |
| **GAME-I / DOT** | Owner 指定的消费版本/Claim → PLAY-01 或事件合同 | 对接已批准 Art 与既有 Godot/Host/Save/NPS；设计合并不是程序或素材生产 GO |
| **WEB-REVIEW / COORD** | 本页 → [完整目录与权威表](DOCUMENT-CATALOG.md) → 精确 PR HEAD | 分别检查设计、艺术、技术、真实玩家和 Owner 决定；证据分级见 [evidence](evidence/README.md) |

## 三、专项和历史资料去哪找

- **导演/事件专题**：[OPEN-C v2](OPEN-C-V2-DESIGN.md) 是已选 OPEN-C 方向的产品编排候选；[旧 OPEN-C 灰板](OPEN-C-V2-OWNER-REVIEW.html) 不包含完整正式 N0。C2-EMOTION 的制作精度与具体镜头由后续 Art/Owner 审查。
- **成熟方法已经吸收**：GDD S22.5–S22.8 承接 [GD](GAME-REFERENCE-STANDARD.md)、[DIR](PERFORMANCE-DIRECTION-STANDARD.md) 与 [R2D 来源](RESEARCH-TO-DESIGN-DECISIONS-20261104.md)。不要把已采纳规则再放回“等批准的研究候选”。
- **历史只溯源，不覆盖现行设计**：[Product Restart](PRODUCT-RESTART-DESIGN.md)、[早期 CH1–9 Beat Cards](GCH-OPEN-01-BEAT-CARDS.md)、[O01 旧演出初稿](GCH-OPEN-01-O01-DEPARTURE-SCRIPT.md)、[旧编排比较](GV-001-STAGING-REVIEW-20261103.md) 有历史价值，不再是生产单。
- **原型和素材分流**：[浏览器原型](prototypes/README.md) 不等于 Godot 实现；[设计目录内历史美术候选](art/README.md) 不等于 WEB-ART Golden；[研究](research/README.md) 与 [证据](evidence/README.md) 均非 GDD。
- **逐文件索引**：[DOCUMENT-CATALOG.md](DOCUMENT-CATALOG.md)；工作方式见 [WORKSPACE.md](WORKSPACE.md)。

## 四、交付原则与历史快照

正式责任链仍为 **Owner 定任务 → WEB-DESIGN 完成可执行产品合同 → Owner 审 → WEB-ART 完整美术 → Owner 审 → DOT 加工 → GAME-I 用现有能力制作 → 真实 Windows 玩家验收**。已暂停的自动美术/协调定时任务和撤回的 #159 不因文档整理而恢复。

旧版 README 曾层叠多轮“最新优先”且仍描述 v1.0/22章/设计未启动；其内容通过 [清理前主干固定快照](https://github.com/kingwangking/ai-adult-game/blob/53d280150afcb72408b73d110d9364f9d3e31239/docs/product/game-design/README.md) 保留，**不再作为现行路由**。
