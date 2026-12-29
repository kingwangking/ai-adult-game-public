> **来源级产品历史/条件参考（H/L4，2026-10-31 文档整理）**：下文旧“Latest/Current/未合并 PR/下一步”等字样只属于该文的历史日期/决策提案；其真实产品决定有保留价值，但**不可覆盖** [现行 SRS](game-design/REQUIREMENTS.md)和 [CH0001–0010 获认可的特定设计审查](game-design/GCH-OPEN-01-DESIGN-REVIEW.html)。整体 [GDD](game-design/GDD.md)仍 DRAFT，产品与艺术/程序 GO 均需逐项 Owner 确认。此注释不改变原文历史事实，也不授予新任务。

# 游戏决策台账：2026-10-08 → 2026-10-17

> **LATEST OWNER DECISION — 2026-10-19 / TITLE & CONTENT SOURCE:** 当前内部研发直接改编忘语《凡人修仙传》，扮演韩立，以 `D:\Dev\Repos\book-dissect\books\BOOK-FRM` 原著全本、CH 文件、拆书资料为唯一内容事实基线；从原著开篇/七玄门相关章节构建真实 RPG。**覆盖**以往“原著只作研究/正式用原创世界与未选定主角”研发规则，且不影响已定 Godot/NPS/Canon-Explore/Agent 架构。原著商业改编、素材再分发及公开发行权利仍独立 OPEN；见 [原著契约](../program/FRM-Source-of-Truth-and-Game-Adaptation.md)。


**状态：RECOVERED OWNER DECISIONS / 未合并产品文档候选。** “DECIDED”是有 Owner 讨论依据的产品/技术选择，**不代表仓库 `main` 已实现**；“OPEN”是无足够证据宣称已选，“HISTORICAL”是被较新 Owner 决定覆盖的过往候选。

## A. 历史已经决定的事项

| ID | 时间 | 状态 | 决定 | 主要证据与边界 |
| --- | --- | --- | --- | --- |
| GD-01 | 10/08–09 | DECIDED | 成人向**真正的可玩游戏**，不能把 AI 聊天框当成游戏 | [Vision](vision.md)、[C01 种子](requirements-seed.md)，实际成人呈现尺度未定 |
| GD-02 | 10/09 | DECIDED | 优先参考**长篇中国网文世界、成长体系、连续人物和章节**，短剧只参考局部事件 | [网文研究](research/2026-10-09-long-form-webnovel-game-reference.md)；未选定修仙/IP |
| GD-03 | 10/09 | DECIDED | 大多数符合条件的成年 NPC 可有关系/攻略入口；人物意愿、区别与拒绝有效 | [低耦合个人玩法](research/2026-10-09-broad-romance-low-coupling.md)，未承诺人人有独立长剧情 |
| GD-04 | 10/09 | DECIDED | V0 攻略/个人关系不改变核心任务、主线、战斗、资源、阵营/经济；无关系玩法仍可通关 | [同上](research/2026-10-09-broad-romance-low-coupling.md)，允许个人关系/事件历史改变 |
| GD-05 | 10/10 | DECIDED | NPC 有身份、局部知识、人格、认知/能力差异、记忆，非万能 AI | [Character Intelligence Goal](character-intelligence-goal.md)；该日先做单 NPC 是研究优先级，不是整个产品 |
| GD-06 | 10/11 | DECIDED | 固定章节剧情 Canon 与可变世界/角色 Exploration 两轨，探索不改剧情，许可字段可跨章保留 | [PR #17 游戏玩法](https://github.com/kingwangking/ai-adult-game/blob/d46d6db7fc3846a0136490d940ad6e45cfcc03f4/docs/product/canon-exploration-gameplay.md)，**未合并** |
| GD-07 | 10/11 | DECIDED | 探索允许短期脱离既定位置、编辑部分角色内在属性/关系、局部与主线不一致；仍有时序/年龄/授权边界 | [PR #17](https://github.com/kingwangking/ai-adult-game/pull/17)；locked/evolve 精确界面仍需设计 |
| GD-08 | **10/12**，10/14 再确认 | **DECIDED / 角色视角** | **玩家扮演并操控故事主角、亲历剧情**，不是观察者、游戏导演；关闭 10/11 “主角或独立身份”旧待定 | Owner 对话与 [PR #19 G02 Spec](https://github.com/kingwangking/ai-adult-game/blob/dc3a20685eea19615ca6386606a5aab3d5d5c474/docs/execution/g02-rpg-playable-slice/Spec.md)；**没有**因此选定物理第一人称相机 |
| GD-09 | 10/12–14 | DECIDED | 传统可玩 RPG：场景自由探索、NPC 互动、敌人战斗、练级、成长、技能与道具 | Owner 对话与 G02 S01–03；不是只读小说、纯 VN 或全自动文本游戏 |
| GD-10 | 10/12–14 | DECIDED | 主线是**连续章节/阶段任务**，玩家可暂停探索练级，自选时机推进，允许等级/任务门禁 | G02 S02–03；每章卡级不是规定 |
| GD-11 | 10/12–14 | DECIDED | 人物入场、动作、事件与镜头节奏形成**持续的剧情演出体验** | G02 S10；非纯字幕页面 |
| GD-12 | 10/14–15 | DECIDED | AI NPC 是真实 RPG 的增益，模型知识受限，关闭 AI 仍可完整玩；游戏不能为在线 API 所绑架 | [G02 Spec](https://github.com/kingwangking/ai-adult-game/blob/dc3a20685eea19615ca6386606a5aab3d5d5c474/docs/execution/g02-rpg-playable-slice/Spec.md)、[Vision](vision.md) |
| GD-13 | 10/16 | **DECIDED / 技术** | Godot 4、原始 Godot RPG 开源母工程优先 + ARPG 组件/成熟对话插件；Flare 不整体移植 | [PR #22 技术 ADR](https://github.com/kingwangking/ai-adult-game/blob/68c11c64303e32fa53fc19ba7da435edb9a7acf2/docs/product/research/2026-10-16-godot-rpg-foundation-decision.md)，**未合并**，运行/素材许可待检验 |
| GD-14 | 10/16 | DECIDED / 执行优先级 | 当前先确定/使用成熟 RPG 项目并推动游戏内容，避免原型—Review—修复的无尽循环 | Owner 对话；不撤销未来玩家存档/安全缺陷的产品验收要求 |
| GD-15 | 10/16 | DECIDED / 演出方案 | 探索与战斗以 Godot **2D 斜俯视/俯视工作基准**开始；剧情用主观/电影式自由镜头、插画、音乐、书法、视频等，**不以实时 3D 人物模型为必需** | Owner 10/16 认可的方案；具体物理摄像机/美术规格待实测 |
| GD-16 | **10/17** | **DECIDED / 核心产品能力** | **多模态、多艺术风格、内容适配的小说剧情演出**为游戏本体核心；书法、音乐、插画、漫画、动画、动态分镜、音效/配音、短片、抽象艺术等，各自容纳不同审美风格 | [演出方向](multimodal-performance-direction.md)、[演出矩阵](narrative-performance-matrix.md)；不是随机混合 |
| GD-17 | **10/17** | **DECIDED / AI 双层核心** | 关闭运行时 AI 仍有**成熟 RPG + 作者已定稿丰富演出**；AI/AGI 在**制作期多媒体内容多样性**和**运行时智能 NPC/受控动态内容增强**两层均是项目验证方向 | 离线打包的 AI 生成作品≠游戏运行时必须调用模型；运行时 AI 需独立授权、费用和质量 Gate |
| GD-18 | **10/17** | **DECIDED / 当前推进顺序** | **跳过 G05-A1 三画风对照前置**，先设计“事件语义→导演谱→多媒介节拍/互动检查点→Godot 原生演出”，将可复用演出体系作为当前设计重点。真实艺术价值仍在后续实装时进行审美评价 | [G06 NPS Architecture](../architecture/narrative-performance-system/Architecture.md)、[Execution Plan](../architecture/narrative-performance-system/ExecutionPlan.md)；这是架构设计候选，不是运行时完成 |
| GD-19 | **10/17** | **DECIDED / 游戏体验优先与落档执行** | G06 技术体系达到受限验证后，**先把完整阶段计划、执行包与 Gate 落档**，从 G07-W1 真正可玩短章开始，W2/W3 多媒介/AGI 制片、W4 真实 NPC Agent、W5 Owner 实玩，之后 G08/G09 规模化游戏与发行；**每步独立 Review、真实 GUI、Owner 验收后停一次** | [G07 Master Plan](../program/G07-Experience-First-Master-Plan.md)、[G07 Execution](../execution/g07-experience-first/Plan.md)、[W0 Evidence](../execution/g07-experience-first/Implement.md)；未授权合并不构成已上线产品 |

## B. 历史材料的替代规则

| 曾经的说法/问题 | 现行结论 |
| --- | --- |
| C01 的 A 社区沙盒、B 场馆经营、C 动作探索、D 互动悬疑都仍可选 | **历史研究**：10/12–14 后来选择“主角亲历的章节剧情 RPG”；具体题材仍开放 |
| 10/11 双轨文档“到底扮演原著主角还是独立身份？” | **已闭合角色定位：扮演故事主角**；商用主角身份/IP 未定 |
| 10/10 首个价值测试集中于一名可信 NPC 的自由对话 | **智能 NPC 是游戏的差异化质量要求**，不能退回到只有聊天而没有完整 RPG |
| Flare 的 G02 实验意味着必须最终使用/移植 Flare | **错误**：10/16 选定 Godot 原生方案，Flare 保留行为对照 |
| Godot W1 原型已运行，所以临时 game_host 就是正式 RPG 框架 | **错误**：PR #23 是实验；主工程优先维护中的原始 Godot 开源底座，避免再造轮子 |
| “从主角视角体验”因此固定第一人称摄像机或 2D 俯视 | **不成立**：已定主角角色视角；摄像机摄影技术未找到明确最终 Owner 证据 |

## C. 真正未决定的问题

| ID | 状态 | 未选定事项 |
| --- | --- | --- |
| GO-01 | PARTLY DECIDED | Godot 2D 斜俯视/俯视探索是**工作基准**；多种媒介/多种审美的内容导向演出为核心已定。**精确镜头、地图/人物艺术风格、分镜与音画生产规格**仍待实际评价 |
| GO-02 | OPEN | 首发具体原创/获许可世界、主角名字、具体长篇剧情及商业 IP 权利 |
| GO-03 | OPEN | 主线每章门槛与平衡、技能/装备表、场景数量、生产体量 |
| GO-04 | OPEN | NPC 可编辑探索属性白名单、locked/evolve 产品界面、跨章字段继承策略 |
| GO-05 | OPEN | 成人内容尺度、合法素材/模型内容政策与支付、目标平台/地区、商业化 |
| GO-06 | OPEN / ENGINEERING GATE | Godot 上游确切版本运行、全部引入的资产与依赖清关、长期母工程集成 |
| GO-07 | OPEN / EXPERIENCE GATE | 大量人物时 AI-on 是否真实增加沉浸感，预算、成本、角色知识边界质量 |

## D. 状态、来源与分支的治理事实

- `main` 的 C01 产品研究、Vision 和角色认知目标属于**历史材料**，以前的 “genre/engine OPEN” 反映当时而非 10/16 最新 Owner 意图。
- [PR #17](https://github.com/kingwangking/ai-adult-game/pull/17) 双轨设计、[PR #19](https://github.com/kingwangking/ai-adult-game/pull/19) G02 章节式 RPG、[PR #22](https://github.com/kingwangking/ai-adult-game/pull/22) Godot ADR、[PR #23](https://github.com/kingwangking/ai-adult-game/pull/23) Godot 原型，均为**独立 Draft / 尚未合并**的来源；引用设计不表示代码、资产和测试已经在主线完成。
- **Owner 决定高于早期候选假设**。收敛文档经独立 Review/许可合并后，成为新的阅读入口。历史研究原文保留并用“已被更新决定覆盖”的 banner 标注，不重写旧研究结论伪造当时状态。
- 后续若 Owner 改变已定方向，更新本台账的 ID/日期/替代关系，不允许 Codex 根据自己实现出来的镜头/游戏代码静默改写产品方向。

详见统一执行依据 [game-direction.md](game-direction.md)，真正剩余开放项 [open-decisions.md](open-decisions.md)。
