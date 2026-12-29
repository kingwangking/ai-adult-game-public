# 当前项目状态｜AI 游戏

> **2026-11-11 状态快照；Owner 指定整理基线：`main@c38f773a9d656943b187c2f4628d7d1a0f2b1058`。** 这是本轮仓库治理的固定源版本，不代表 WEB-ART、DOT、GAME-I 的本地工作树已逐一同步，也不代表 Owner 批准新美术、生产批次或发布。实时变更先核 [GitHub main](https://github.com/kingwangking/ai-adult-game/tree/main)、[Issues](https://github.com/kingwangking/ai-adult-game/issues) 与 [PRs](https://github.com/kingwangking/ai-adult-game/pulls)。

## 一、已合并能力与正式批准的区别

| 领域 | 当前已证事实 | 未获证实或仍有门禁 |
| --- | --- | --- |
| 产品设计 | [SRS](../product/game-design/REQUIREMENTS.md) 中 CH0001–0010 指定模块审查获 Owner 限域认可；[GDD v1.6-review](../product/game-design/GDD.md) 与 [PLAY-01](../product/game-design/PLAY-01-PLAYER-EXPERIENCE-SPEC.md) 已随 #165 入 main，Owner 已采纳限定 GD/DIR 与 R2D 方法 | GDD 仍标 `OWNER_FINAL_REVIEW_PENDING`；后期 `PROPOSED / NEED_DESIGN`、数值/镜头/制作与商业许可不自动批准 |
| 程序与内容技术 | [#161](https://github.com/kingwangking/ai-adult-game/pull/161) 的有限类型能力、[#171](https://github.com/kingwangking/ai-adult-game/pull/171) 的 Source/Frames/Scene 与地图装配收敛已合并；[#167](https://github.com/kingwangking/ai-adult-game/pull/167) 的 PLAY-01 接入属于 #171 的真实祖先链，不能重复计为另一条交付。#171 最终 HEAD `46e720e475498631e208742743719e251e6af866` 有独立 Review PASS，原始有界 All 94/94、Windows 包内 33/33、Save→进程退出→Continue 证据见原 PR | 旧资产验证、配置式接入与 Windows 技术 PASS **不等于**正式美术、自然玩家或整体垂直切片品质 PASS |
| 本地资产与工程恢复 | [#173](https://github.com/kingwangking/ai-adult-game/pull/173) 规划和 [#174](https://github.com/kingwangking/ai-adult-game/pull/174) 实现已合并：Windows 共享池、不可覆盖版本、受控 Git/LFS/备份恢复及两张旧运行纹理的有界实证；操作入口见 [local-assets](../development/local-assets.md) | 本地系统能力不代表新一批 ART/DOT 原件已发布、获准使用或被 Godot 消费；各 Agent 实际同步与资产接收须独立 ACK |
| 美术规范与来源 | [#170](https://github.com/kingwangking/ai-adult-game/pull/170) 历史索引、[#172](https://github.com/kingwangking/ai-adult-game/pull/172) 美术导航与双层资源存储治理已合并；[WEB-ART 唯一入口](../production/art/README.md) 清楚区分原件、shared、正式 Godot 运行媒体 | 规范合并、历史截图与 Git Blob 不是艺术 Golden、版权或消费者通过 |
| 正式 PLAY-01 美术 | [#168](https://github.com/kingwangking/ai-adult-game/pull/168) 是唯一未关闭 PR（本快照时），Owner 已判 **G1 FAIL / HOLD**，保留失败样本和来源 | **NO_GOLDEN / NO_G2_GO / NO_NEW_ART_PRODUCTION_GO**；下一轮需 Owner 指定返工目标与验收，不能自动重用失败画面 |
| 游戏与发行 | 主干确有 Godot 工程、已有技术包及实际局部 Windows 运行证据 | 尚无以 Owner 批准的完整正式美术、动态声画、交互、Save/Continue 为同一来源的 PLAY-01 自然玩家体验和 Owner 最终品质验收；版权、年龄、商业发行另行门禁 |

## 二、当前合并与协作基线

- **GitHub 正式合并的代码基线：** `c38f773a9d656943b187c2f4628d7d1a0f2b1058`（[#171 merge](https://github.com/kingwangking/ai-adult-game/pull/171)；#167 由同一祖先链包含，不计双份）。本 SHA 为 Owner 2026-11-11 指定的本轮整理输入；新合规 PR 进入 main 后须重新核对精确 HEAD。
- **开放任务不等于生产 GO：** [#149](https://github.com/kingwangking/ai-adult-game/issues/149) 保留艺术总任务及历史，当前 #168 G1 否决优先；[#157](https://github.com/kingwangking/ai-adult-game/issues/157) 是旧低保真试验上下文；[#138](https://github.com/kingwangking/ai-adult-game/issues/138)、[#139](https://github.com/kingwangking/ai-adult-game/issues/139) 与 [#80](https://github.com/kingwangking/ai-adult-game/issues/80) 保全历史差异/来源/交接，不据其标题自动重启 Wave。
- **跨 Agent 同步状态：** 在本次整理中未核得 WEB-ART、DOT、GAME-I 各自对上述 SHA 的真实本地工作树、Claim 与交付消费 ACK，统一仓库源基线 **已由 Owner 指定**，人员与工作树同步状态仍为 `NOT_VERIFIED`。
- **角色与现有边界：** Owner 决定下一正式美术批次、验收和最终合并；WEB-COORD 只整理协调事实，不修改其他专业 Writer 的设计、美术、Godot 与独占索引；原 B01/巡检自动化继续暂停。

## 三、从一个入口继续工作

- **规范、角色与权威**：[根 AGENTS](../../AGENTS.md) → [Project Context](../../governance/project-context.md) → [Docs 总导航](../README.md)。
- **产品**：[WEB-DESIGN 唯一入口](../product/game-design/README.md#current-role-route) → SRS → GDD v1.6 → PLAY-01；不要从旧 `docs/product/` 提案重新选择游戏目标。
- **美术与资源**：[WEB-ART 入口](../production/art/README.md) → [Asset Handoff](../production/art/ASSET-HANDOFF.md#art-media-repository-policy) → [本地共享操作](../development/local-assets.md)；旧图只按来源与许可追溯。
- **程序与真实验证**：[工程入口](../development/README.md) → [程序生产入口](../development/program-production.md) → [原始执行证据](../execution/README.md)；旧测试 PASS 只绑定当时精确 Source/包。
- **历史**：[归档导航](../archive/README.md)，原始内容留在 Git 历史和原证据目录，不删素材、不重写提交历史。

## 四、更新规则

State 只在 Owner 方向、真实阶段、主要质量风险或合并的重大能力发生变化时由获授权维护者更新。**PR/HEAD/Claim/测试明细归原 GitHub Task/Evidence，产品规则归 WEB-DESIGN，视觉决策归 WEB-ART，工程使用说明归 GAME-I。** 不把同一份事实复制到多个 README；检索时仍以最新 GitHub main/Issue/PR 和相应 Owner 决定为准。
