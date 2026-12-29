# 产品资料路由｜已认可设计、旧决策与研究

**此页仅为外围路由，不改写 WEB-DESIGN 的产品事实。** 主干最新完整设计稿为 [GDD v1.6-review](game-design/GDD.md)，Owner 已采纳部分 GD/DIR 与 R2D 方法；具体产品批准仍须从 [SRS](game-design/REQUIREMENTS.md) 核对 [CH0001–0010 指定审查](game-design/GCH-OPEN-01-DESIGN-REVIEW.html)及后续明确决定。GDD 仍标 `OWNER_FINAL_REVIEW_PENDING`，其 `PROPOSED / NEED_DESIGN` 及后期系统不自动获批；正式视觉、程序内容、完整玩家品质及发布分别验收。

## L4：当前任务实际需要时才读取

| 需求 | 下一跳 | 审查边界 |
| --- | --- | --- |
| 首模块已批准需求与用例 | [当前产品职责路由](game-design/README.md#current-role-route) → [SRS](game-design/REQUIREMENTS.md) → [设计审查](game-design/GCH-OPEN-01-DESIGN-REVIEW.html) | **逐项**读取明确的 Owner 决定；不能把整个草案视为规范 |
| 重要剧情/交互的多媒介表现 | [演出合同](game-design/GCH-OPEN-01-PERFORMANCE.md)、[多媒介制作规范](game-design/MULTIMODAL-ART-STANDARD.md) | 下游完整动态成品与艺术品质单独验收 |
| 原著改编章节、年龄和时点 | [来源选择](game-design/SOURCE-ARC-SELECTION.md)、[原著来源契约](../program/FRM-Source-of-Truth-and-Game-Adaptation.md) | 内部研究与商业改编/发布许可不是一回事 |
| GDD v1.6 中待决的后期系统 | [当前完整设计稿](game-design/GDD.md)、[工作空间](game-design/WORKSPACE.md) | 仅 `OWNER_APPROVED_SCOPED` 范围及 Owner 已采纳决定可作为相应设计依据；`PROPOSED / NEED_DESIGN` 不下发正式美术/代码 |

## 历史产品资料（H/来源侧支，非今日执行顺序）

- [`game-direction.md`](game-direction.md)、[`decision-ledger.md`](decision-ledger.md)、[`open-decisions.md`](open-decisions.md)：记录 10 月旧产品决定及其演变，尤其 Godot、玩家主角、Canon/Explore、视角和题材来源；与当前 SRS 有冲突或不确定时以新的 Owner 决策和明确生效合同为准。
- [`multimodal-performance-direction.md`](multimodal-performance-direction.md)、[`narrative-performance-matrix.md`](narrative-performance-matrix.md)：供现行多媒介标准查来源/表达备选；旧矩阵不是自动要做的素材任务单。
- [`vision.md`](vision.md)、[`requirements-seed.md`](requirements-seed.md)、[`concept-options.md`](concept-options.md)、[`delivery-master-plan.md`](delivery-master-plan.md)、[`character-intelligence-goal.md`](character-intelligence-goal.md)：早期愿景、AI NPC 研究和 L0–L10 成熟流程参考；最新设计不自动由其“CURRENT”“下一步”字段决定。
- [`research/`](research/)：日期型成熟游戏、网文、媒体/功能研究，作为证据与参考，不自动选定玩法、声画或许可。

**角色写权**：`docs/product/game-design/**` 的产品定义由 WEB-DESIGN 原 Writer 负责；本次治理仅更新外围索引，不代替其裁决，也不因历史 PR 状态或本次外围导航整理抢写该目录。发现当前产品路由中需要修订的事实，应附精确来源向 WEB-DESIGN/Owner 反馈，保持一个正式写端。
