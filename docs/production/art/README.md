# WEB-ART｜当前美术规范、视觉目标与来源唯一入口

> **ART_CURRENT_ROLE_ROUTE / ART_MEDIA_METADATA_FIRST / PLAY01_ART_G1_FAIL_HOLD**（导航状态核验：2026-11-11）。本页只负责给 Owner、WEB-ART、DOT、GAME-I 和独立 Review 指路，**不重复 GDD/原图 Manifest、不发布新美术批次、不把已关闭的历史 PR 当作在产**。具体已批准范围及版本必须再次核对 Owner 最新指令、[Issue #149](https://github.com/kingwangking/ai-adult-game/issues/149) 与当前 GitHub PR HEAD。

## 先判“谁是权威”，再选择文档或原图

**设计与授权责任链**：[GAME-VISION-001](../../vision/GAME-VISION-001.md) → [SRS/GDD v1.6/PLAY-01](../../product/game-design/README.md#current-role-route) → WEB-ART 完整整屏与音画 → Owner 视觉/G1/G2 审查 → **WEB-ART 或按需 DOT** 向本地共享池交付 → GAME-I 合法 Godot/LFS 消费 → Windows 玩家体验与 Owner 验收。**DOT 不再是所有美术资产直达本地的必经节点**；美术责任和跨角色授权仍按既定角色规范。

- **WEB-DESIGN 负责**：玩家目标、机制、事件、可走/不可走语义、输入/结果与异常规则。原 [DESIGN 历史美术目录](../../product/game-design/art/README.md) 只存早期参考/诊断/灰板，是设计归档，**不是第二条 WEB-ART 生产线或批准 Golden**，不要在其目录新建正式母图。
- **WEB-ART 负责**：在这些已审产品合同下确定人物/环境/UI/完整游戏整屏、媒体选择、镜头、空间遮挡、动作与声画的具体艺术方案；**图片型 Golden 必须经 Owner 对真实图像版本/用途明确批准**。目前仅有[人物风格限定认可、世界审美近目标的有界正向参考](ART-DIRECTION-DECISIONS.md)，**没有 PLAY-01 正式整屏 Golden**。
- **仓库与媒体责任**：**未进入 Godot 的原画/候选/派生以本地 shared 真实字节和 Git 唯一来源/Hash 索引管理；正式进入 Godot 的运行资源由 Git/LFS 指针与 Scene/Resource/Import 管版本，不另造同一运行文件的重复 SHA 字节清单**。唯一完整规则与例外、存量迁移门禁在 [ASSET-HANDOFF §1.5](ASSET-HANDOFF.md#art-media-repository-policy)；不要用图片数量、旧 Git Blob 或网页截图替代艺术验收。

## 按工作问题读取一处权威

| 我现在要做什么 | 唯一应读的主干入口 | 限定用途 |
| --- | --- | --- |
| 找 Owner 已定/否决的视觉方向、真实正反例 | [ART-DIRECTION-DECISIONS.md](ART-DIRECTION-DECISIONS.md) → [G1 历史正反审美和失败原因](G1-20261102-OWNER-DECISIONS-AND-WORLD-FAILURES.md) | 美学原则与有界参考，**不是未获批图片升 Golden** |
| 开启一个获授权的 G1/G2/G3–G5 阶段 | [ART-PRODUCTION-WORKFLOW.md](ART-PRODUCTION-WORKFLOW.md) | 按已批体验单元制作并逐步 Owner 审图，不按母图数量/自动测试数算进度 |
| 查人物/世界 Golden 如何按版本和场景复用 | [VISUAL-BASELINE-AND-VARIANTS.md](VISUAL-BASELINE-AND-VARIANTS.md) | 风格参考、图片型审批和多媒介版本门禁；不要从文字“国风”直接推导已定形象 |
| 选择分层、原画、动画/UI 工具与格式 | [ART-TOOLCHAIN.md](ART-TOOLCHAIN.md) | 以实际可复用结果选工具，工具可用不等于完成艺术 |
| **找图像原件、追踪来源、指定位置/Hash、决定什么能进 Git** | **[ASSET-HANDOFF.md](ASSET-HANDOFF.md#art-media-repository-policy)** | Library/Drive 来源 → 本地 shared 版本可用；Godot 运行媒体按 GAME-I 受控 Git/LFS 正常版本化，来源/许可/Owner批准保留 |
| **查看最新本地 shared / Git-LFS 实现与运行状态** | [GAME-I 本地资产工具与实际版本验证](../../development/local-assets.md) → [PR #174](https://github.com/kingwangking/ai-adult-game/pull/174) | **#174 已合并**，不能再引用 #173 规划里的未实施快照作为新事实；工程数据、端点和备份能力以当前精确验证为准，WEB-ART 不改其实现 |
| 查看本次 media 文件数、重复、路由和迁移前置条件 | [ART-REPOSITORY-AUDIT-20261105.md](ART-REPOSITORY-AUDIT-20261105.md) | 按 `main@d33f7144` 的 dated 核查，不是第二份资产库 |
| 追溯旧候选、失败图、归档 PR 或源码 SHA | [HISTORICAL-ART-SOURCES.md](HISTORICAL-ART-SOURCES.md) → [DESIGN 历史 art](../../product/game-design/art/README.md) | **历史只读**：#143 与 #144 Closed/Unmerged；旧六 PNG 虽在 main 同 Blob，仍不表示获准使用 |
| 查旧 OPEN-B/C 低保真编排研究 | [GV-STG-01 试验与 Owner 选 C 记录](experiments/GV-STG-01/README.md) | 已合并 [#158](https://github.com/kingwangking/ai-adult-game/pull/158)，仅作历史演出对照，不能作为最终 C2 电影成片 |
| 查当前 PLAY-01 画面是否已经正式验收 | [Owner Issue #149](https://github.com/kingwangking/ai-adult-game/issues/149)、[PR #168 G1 FAIL/HOLD](https://github.com/kingwangking/ai-adult-game/pull/168) | 截至本次审计 #168 仅保留失败证据、未批准 G2/Golden 或 DOT/正式 GAME-I 美术消费；下一步需 Owner 明确返工目标 |

## 历史入口、冲突与重复的处理规则

1. **产品旧稿不抢上游权威**：旧 CH1–9、C1 强制正俯、2D/3D 可任选的旧制作单属 `SUPERSEDED`。以主干 SRS/GDD/PLAY-01、当前已批准视觉范围与 Owner 最新决定为准，碰到缺口报 WEB-DESIGN，不把历史 Art 设计稿当新玩法指令。
2. **不维护第二个资产台账**：审批规则在 [视觉基线](VISUAL-BASELINE-AND-VARIANTS.md)，**仓库外**资产的唯一来源/版本/共享位置/真实 SHA/License 在原 Art/Release Handoff，**正式 Godot** 运行文件的字节版本由 Git/LFS OID+场景/导入文本管理；过往 PR/Blob 在 [历史来源](HISTORICAL-ART-SOURCES.md)。`ART-DIRECTION-DECISIONS` 只负责方向和审美决策，**不能用它替代素材 SHA 的实际回读或 G2 消费合同**。
3. **已验证历史不能被“清理”抹掉**：#143 [归档 Tag](https://github.com/kingwangking/ai-adult-game/tree/archive/web-art-pr143-20261105) 保留历史原文/图；`docs/execution/**` 的原 Windows 测试截图保留其证据路径；`apps/rpg-godot/**` 的运行资源由 GAME-I 管理。外置清理要先证实可访问外部备份、Hash、引用/消费者和 Owner 许可，不得大批直接删除或改历史 SHA。
4. **艺术与工程门禁分开**：可播放 HTML/截图，以及**已合并的 [#167](https://github.com/kingwangking/ai-adult-game/pull/167) / [#171](https://github.com/kingwangking/ai-adult-game/pull/171) 程序技术能力**与 [#161](https://github.com/kingwangking/ai-adult-game/pull/161) 的类型能力，都不等于新视觉 Golden 或真实玩家 G3/G4/G5 品质验收。#167 原源 HEAD `e2617a5...` 是 #171 原源 HEAD `46e720e...` 的提交祖先，不能把两个 PR 当作两套独立美术批准。同一体验事件最终必须在 Windows 可操作游戏中与 Owner 批准目标对照。

**当前停止点（此导航不是新生产任务）**：#168 Owner 已否决 G1 视觉质量；在收到新的具体返工范围之前不自动生成 V03、不升级 G2、不派 DOT/正式资源消费、不恢复 #159/B01 定时任务。后续每个真实工作步骤仍以 Owner → 有界任务 → 唯一 Writer/Claim → PR/独立 Review → Owner 审批与最终玩家品质为准。
