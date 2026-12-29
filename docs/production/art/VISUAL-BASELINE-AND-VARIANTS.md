# 视觉基线与多风格版本规范｜Art Bible / Golden References

**状态：已确认的视觉建模与审批方法；当前没有任何 `OWNER_APPROVED_GOLDEN_REFERENCE` 图片。** 本规范从历史 [#83 视觉设定](https://github.com/kingwangking/ai-adult-game/blob/2e3f5abf7716772da5204cd5cb7d1bc51847f8c5/docs/production/art/Visual-Setting-System.md)、[#83 多风格变体协议](https://github.com/kingwangking/ai-adult-game/blob/2e3f5abf7716772da5204cd5cb7d1bc51847f8c5/docs/production/art/Visual-Variant-Architecture.md) 中提取 Owner 已明确纠偏的稳定原则，并落实本次 Owner 要求的**实际图片锁定**。本文件不迁移旧 G08/C00–C15 批次及旧选择器实现，不批准任何既有候选。

历史**确实已决/已否决/仅局部试装**的美术方向，先到[美术方向决策台账](ART-DIRECTION-DECISIONS.md)核对对应证据与审批范围；不要把旧审美 Review 与具体图片型 Golden Reference 批准混淆。

## 1. 规则：文字定义边界，批准图片定义实际观感

- 产品 SRS/GDD 决定游戏、角色年龄/时点、玩法、场景和剧情事实；[多媒介标准](../../product/game-design/MULTIMODAL-ART-STANDARD.md)决定哪些表达方式合法；**Owner 批准的实际视觉标准图**决定获批适用范围内的真实形体、色彩、笔触、材质、灯光、UI和镜头观感。
- “国风、2D、水墨、手绘”等文字不足以冻结画风。新 Agent、模型、工具或流程不能凭类似形容词替代旧参考图，也不能因 PR 更换而重开既有艺术批准。
- **目前尚未找到 Owner 终选的图片级 Golden Reference**：旧 [#134 私有 Title 试装](https://github.com/kingwangking/ai-adult-game/pull/134)、[#130 神手谷 Golden Slice 设计草案](https://github.com/kingwangking/ai-adult-game/pull/130)、[#143 家外试样](https://github.com/kingwangking/ai-adult-game/pull/143)均不应默认为全局画风权威。旧失败图保留证据，不能静默升格。
- 同一游戏世界允许**明确艺术导演意图下的多媒介/多风格**：玩法地图的稳定可读语法与电影式演出的高精绘景可以不同；人物身份、衣着锚点、场景空间、时间、知识边界、声音和 UI 操作语义仍保持连续性。不同场景/风格有不同的已批准 Golden References，不能用一张地图图锁死全部剧情表现。

## 2. 保留的五种概念及多对多关系（#83 已有成果）

| 概念 | 稳定含义 | 不能混同 |
| --- | --- | --- |
| `VisualEntity` | 真实角色/地点/物件的语义身份及来源、年龄时点 | 不等于一张唯一母图 |
| `DesignSet / AnchorSet` | 同一实体与时间点下可并行存在的设计方案，含人物/地点多视图、服装与形体锚点 | 不是自动获批的角色 Canon |
| `StyleProfile` | 独立艺术风格及适用条件；一个场景或镜头可明确采用不同风格 | 不等于清晰度或文件格式 |
| `RenderProfile` | `GAME_2D_SIMPLE`、`CINEMATIC_HD` 等使用精度与渲染约束 | 不是审美风格 |
| `ArtAsset + UsageBinding` | 有版本、来源、许可的实际文件，及某场景/镜头/图层的受控消费者绑定 | 拥有文件不等于 Owner 批准或 Godot 已消费 |

**一实体多设计、多素材；一素材可含多个实体；每个具体 use 有受控版本。** 不按“一章一张CG”生产，不从低清像素图倒推高清人物造型；先在代表性真实画面验证，再扩成可复用母版族与派生。保留这套语义而非迁入当年的临时 registry/selector 代码或旧生产队列。

## 3. 真正可冻结的 Golden Reference

在原美术 Issue/PR 审查记录中，为每个**实际批准**的参考图明确以下数据（无真实值时保持 `UNKNOWN / NOT_VERIFIED`，不能占位伪造）：

| 字段 | 作用 |
| --- | --- |
| `reference_id / reference_version` | 永久稳定 ID 与不可覆盖的版本，例如世界场景、角色时点、HUD、剧情媒介各自一组 |
| `reference_kind + use_scope` | **整屏标准图、角色/材质/UI参考板、明确的正反例**；适用哪张地图、角色时期、镜头/媒介 |
| `owner_decision + decision_link` | Owner 明确批准的原审查记录/决定范围及时间，不从“PR merged”猜测 |
| `file_ref + byte_sha256 + format/dimensions` | 实际可访问的受控 Library/Drive 原始字节，Hash 经真实回读；受限原图不自动复制进 Git |
| `source + rights + age/timepoint` | 来源、身份、时点和使用/公开授权，不能用已批准画风推断商业许可 |
| `visual_rules + negative_examples` | 同标准图配套的比例、镜头、颜色/笔触/光影规则和禁止偏差图片 |
| `supersedes + affected_usage_ids` | 新版改变哪些已 Pin 的消费者，旧版保留、通知受影响角色 |

**Gate G1**：Owner 先看同一体验单元的真实整屏，必要时看少量确实不同的风格对照；选定并对参考图的字节/版本/用途签署决定后，才能标为 `OWNER_APPROVED_GOLDEN_REFERENCE`。未过 G1 不得将后续母图标为该风格终选。参考图的存在**不代表** G2 整屏、G3 Godot、G4 实机或 G5 品质已通过。

**跨 Agent 复用**：新 Agent 首先实际看到并核对已批准图像及其 Hash/版本，不得只看文字、缩略图或另一 AI 的描述。如果图像不可读取，应报 `REFERENCE_UNAVAILABLE` 并停在对应制作决策上；不重新解释画风。风格变更需要 Owner 作为显式变更，原图和已消费版本不可被“更新最新版”静默覆盖。

## 4. 与当前美术流程的关系

采用 [G1–G5 工作规范](ART-PRODUCTION-WORKFLOW.md)，每一步先和 Owner 讨论，明确本步决定和可见成果，真实图与文字一起审。主干只保留规范及版本化、许可允许的引用；原始大媒体仍留有权 Library/Drive，实际单写 Claim/Manifest 与游戏消费者状态保留在原任务/PR。当前 A00/CH1–10 事实到 [Issue #149](https://github.com/kingwangking/ai-adult-game/issues/149) 及 [PR #143](https://github.com/kingwangking/ai-adult-game/pull/143) 查看，不在此文件复制实时生产状态。
