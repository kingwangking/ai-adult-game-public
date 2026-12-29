# 执行工作包与精确证据目录（Task / Evidence / History）

**这是可追溯的工作记录，不是当前自动调度队列。** 2026-10-31 清理保留原始 Spec/Plan/Implement/Documentation、日志、测试、截图与素材的路径和 SHA。遇到旧 `LocalCodex-Task`、`START-ONE-CODEX` 或“下一阶段立即启动”，只能作为当时的命令记录；当前任务必须由 Owner/实时 GitHub Issue/PR/Claim 和已批准 SRS 再次授权。

本地Assets共享系统执行包：[Spec](local-assets-sharing/Spec.md) → [Plan](local-assets-sharing/Plan.md) → [Implement](local-assets-sharing/Implement.md) → [Documentation](local-assets-sharing/Documentation.md)。承接本地共享池、Godot/LFS版本化与恢复目标；当前实施/验证状态只由该工作包及原PR的实际证据说明。

## 主题工作包入口

| 查阅内容 | 入口及权威边界 |
| --- | --- |
| 程序现状对治理目标的差距收敛与完整执行规划 | [Spec](game-i-quality-convergence/Spec.md) · [Plan](game-i-quality-convergence/Plan.md) · [执行手册](game-i-quality-convergence/Implement.md) · [差距/证据](game-i-quality-convergence/Documentation.md)；承接#169标准，程序实施状态以本包与原PR为准 |
| State 自引用导出数组退出残留修复与验证 | [Spec](game-i-exit06-state-lifetime/Spec.md) · [Plan](game-i-exit06-state-lifetime/Plan.md) · [实施](game-i-exit06-state-lifetime/Implement.md) · [验证/复现](game-i-exit06-state-lifetime/Documentation.md)；本轮未合并状态以其 Draft PR 与 D 盘证据为准 |
| 程序高质量工程目标、当前差距与成熟项目对照 | [评估/证据及四文档导航](game-i-engineering-quality/Documentation.md)；稳定目标在[开发规范](../development/program-engineering-quality.md)，任务状态看原PR。规范落档不代表工程缺口已修复 |
| WorldLevel 架构解耦（本轮仅启动路线阶段；HUD 与章节待单独交接） | [架构计划](game-i-architecture-decoupling-20261213/Architecture.md) · [待办顺序](game-i-architecture-decoupling-20261213/Backlog.md) · [执行记录](game-i-architecture-decoupling-20261213/Implement.md)；当前状态以 #178 精确 HEAD 和本包证据为准 |

此处只提供导航，不复制实时状态或自动授权后续工作；其它主题沿[开发导航](../development/README.md)和[文档总导航](../README.md)定向进入。

## 按时期读取：原路径保留

| 历史交付家族 | 所属事实（H=历史计划；E=不可变证据） |
| --- | --- |
| [C00](c00-program-and-onboarding/)、[C01](c01-product-discovery/) | 初始工程/产品发现与可追溯归档，非今天重新选题/选引擎 |
| [G06 P1](g06-p1-native-nps/)、[G06 P2B](g06-p2b-approved-gameplay-outcome/) | Host/NPS/结算历史开发；具体设计与现行源码保持区别 |
| [G07 W1](g07-experience-first/)、[G07 Mega](g07-mega-implementation/)、[G07 并行](g07-parallel-execution/) | 2026-10-17～20 大规模功能开发计划、旧限域验收与来源 |
| [G08 Gameplay First](g08-gameplay-first/)、[G08 Wave2](g08-wave2-gameplay-depth/)、[G08 W3](g08-wave3-gameplay-systems/)、[W3/W4 共用](g08-w3-w4-shared/)、[G08 W4](g08-wave4-productization/)、[G08 W5](g08-wave5-continuous-play/)、[W5/W6 共用](g08-w5-w6-shared/) | 2026-10-20～22 的游戏开发/工程产品化历史，含源测试与 Windows 包，旧阶段 Gate 不再命令当前角色 |
| [旧 R2R Campaign 与大量原始证据](r2r-campaign-conversations/README.md) | 2026-10-22～27 主要真实 Windows GUI、Save/Continue、媒体试验记录；本家族含大量大文件，严格源/包作用域 |
| [Bootstrap playable v0](bootstrap-playable-v0/README.md) | 2026-10-26 #131 历史私有技术候选/151份审计来源，已通过后续集成进入主干 |
| [Owner PR Convergence](owner-pr-convergence-20261028/README.md) | #137 将 #64+#131 合入 main 的冲突解决、准确源/界面/ZIP 证据，及 DPI 误报纠正 |

### 验证与来源规则

- **H 的旧计划不能代替新的 Task**：例如 10/22 “启动单一 Codex 总控+自动子 Agent”“120 Slice”已经被 Owner 新的产品设计/分工收回；旧脚本只在明确授权的历史取证或技术参考中按需读取。
- **E 的实际证据不搬迁**：任何截图/视频/日志/Hash/旧测试报告都只支持当时精确 HEAD、包、OS、配置、操作和权利范围。新源码、新艺术、新 Windows 包重新验证，不能合并旧 PASS 文字冒充完成。
- **任务与 Writer 实时**：GitHub Issue/PR/Claim 是谁负责和下一步的权威；历史 PR 已关闭不意味着分叉功能/美术已消费。旧未合并差异通过 [#138](https://github.com/kingwangking/ai-adult-game/issues/138)，美术来源及 Claim 通过 [#139](https://github.com/kingwangking/ai-adult-game/issues/139)查阅。
- **实际玩家交付**：[制作标准](../../governance/product-delivery-standard.md)区分 DESIGNED、PRODUCED、CONSUMABLE、INTEGRATED、PLAYER_VERIFIED、OWNER_ACCEPTED。不以旧母图、Runner 数和 Review 数计算游戏进度。

如需查阅一项历史工作，按 `日期→目录→源HEAD→产物SHA→实际 Review/GUI 范围`筛选，不整盘加载几千个证据文件；新的工作仍按 [文档总路由](../README.md)进入。
