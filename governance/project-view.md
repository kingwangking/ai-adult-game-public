# 项目真实视图｜Godot / Host / Save / Canon / NPS

**As-is 路由校核**：2026-11-11 基于 Owner 指定的 `main@c38f773a9d656943b187c2f4628d7d1a0f2b1058` 与完整 Git Tree。它是**已合并结构导航**，不是当前运行结果、工作树同步 ACK 或游戏完成率；具体 PR、Claim、玩家/艺术品质以实际证据为准。

## 项目与目标边界

本项目是实际可玩的 **Godot 2D RPG**，当前已认可的产品设计入口为 [CH0001–0010 的 SRS/设计](../docs/product/game-design/README.md#current-role-route)，以正常地图交互、多媒介演出、返回世界、Save/Continue 的完整玩家体验为交付目标。已有 CH0001–0099 的代码/素材属于可复用的历史技术资产，不意味着已批准重启旧生产或当前首模块已经合格。私有小说改编研究不等于商业/公开发行授权。

## 当前主干结构（As-is，不是 To-be）

| 业务/实现定位 | 已核实的 main 代码或文档入口 | 责任与证据边界 |
| --- | --- | --- |
| Godot 游戏工程与场景 | [`apps/rpg-godot/project.godot`](../apps/rpg-godot/project.godot)、[`scenes/`](../apps/rpg-godot/scenes/)、[工程 README](../apps/rpg-godot/README.md) | GAME-I 负责真实 Godot 集成/Windows 出包；目录存在不证明完成可玩验收 |
| 世界地图、输入与玩家 | [`scripts/frm/frm_world_level.gd`](../apps/rpg-godot/scripts/frm/frm_world_level.gd)、[`frm_exploration_map.gd`](../apps/rpg-godot/scripts/frm/frm_exploration_map.gd)、[`start_screen.gd`](../apps/rpg-godot/scripts/start_screen.gd) | 玩法规则以 SRS 明确获批的模块及具体 Owner 决定为准；整体 GDD 仍为候选，代码也不能反向决定玩法 |
| Host/Canon/Save | [`frm_campaign_state.gd`](../apps/rpg-godot/scripts/frm/frm_campaign_state.gd)、[`SaveFileManager.gd`](../apps/rpg-godot/scripts/SaveFileManager.gd)、[`nps/outcome_ledger.gd`](../apps/rpg-godot/scripts/nps/outcome_ledger.gd) | Host 拥有最终状态/结算；Save/只读回放需真实跨进程证据 |
| 叙事与多媒介演出 | [`nps/conductor.gd`](../apps/rpg-godot/scripts/nps/conductor.gd)、[`nps/stages/`](../apps/rpg-godot/scripts/nps/stages/)、[演出架构](../docs/architecture/narrative-performance-system/) | WEB-DESIGN/WEB-ART 提供获批体验和整屏/动态规格；GAME-I 实施 |
| 资源与可选智能 | [`content/`](../apps/rpg-godot/content/)、[`resources/`](../apps/rpg-godot/resources/)、[`tilesets/`](../apps/rpg-godot/tilesets/)、[`scripts/agents/`](../apps/rpg-godot/scripts/agents/) | 原图/Manifest/加工/消费分属 WEB-ART、DOT、GAME-I；Agent 不能覆盖 Host 权威 |
| 内容绑定和地图装配 | [`resources/art_bindings/`](../apps/rpg-godot/resources/art_bindings/)、[`resources/maps/frm/`](../apps/rpg-godot/resources/maps/frm/)、[程序生产入口](../docs/development/program-production.md) | #167 的 PLAY-01 技术消费随 #171 祖先链入主干；#171 增强 Source/Frames/Scene 和地图装配配置，仅在有界旧资产验证范围成立 |
| 本地资产、Git/LFS 与恢复 | [`scripts/assets/`](../scripts/assets/README.md)、[资产操作入口](../docs/development/local-assets.md) | #174 已合入共享池、受控 LFS/恢复工具与两旧纹理的验证；正式新美术交付/许可与消费者验收仍独立 |
| 定向测试与实际证据 | [`tests/`](../apps/rpg-godot/tests/)、[`tools/`](../apps/rpg-godot/tools/)、[`docs/execution/`](../docs/execution/) | 仅说明可定位测试、工具与历史材料，PASS 绑定测试时源/包 |

**To-be（按审批粒度区分）**：[REQUIREMENTS.md](../docs/product/game-design/REQUIREMENTS.md) 记录 Owner 对 [CH0001–0010 指定设计审查](../docs/product/game-design/GCH-OPEN-01-DESIGN-REVIEW.html)的认可及其他明确要求；[多媒介与演出规格](../docs/product/game-design/GCH-OPEN-01-PERFORMANCE.md)须逐项遵照其生效范围。[整体 GDD v1.6-review](../docs/product/game-design/GDD.md)已作为最新完整设计稿进入主干，但仍有 **`OWNER_FINAL_REVIEW_PENDING`、`PROPOSED / NEED_DESIGN`** 的未决范围；不能将部分设计审查或方法采纳升级为整份 GDD 获批。产品设计认可也不代表整屏美术、技术加工、游戏实现、Owner 试玩、年龄/版权/发布已经批准。

结构/权威/工程入口发生实质变化时由相关 Writer/集成者在 PR 提醒本视图维护者更新；单次 Commit、PR 数量或新截图不要求重画视图。旧 [project-map](../docs/agent/project-map.md)保留历史快照，但不再直接派旧 #64/神手谷任务。
