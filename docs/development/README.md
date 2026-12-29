# 游戏开发/运行导航｜真实 Godot 源与验证

[返回文档总导航](../README.md)

现有 `main` 已有 [Godot 工程](../../apps/rpg-godot/project.godot)，不再是 2026-10-08 的 “engine TBD”。[旧 Bootstrap](bootstrap.md)只留原始历史。项目级逻辑与权威参见 [As-is 模块视图](../../governance/project-view.md)、[SRS](../product/game-design/REQUIREMENTS.md)和 [AGENTS/角色](../../AGENTS.md)。

**GV-001 程序准备工程**：[Spec](../execution/gv001-program-readiness/Spec.md) → [Plan](../execution/gv001-program-readiness/Plan.md) → [Implement](../execution/gv001-program-readiness/Implement.md) → [实际证据](../execution/gv001-program-readiness/Documentation.md)。程序用旧资产与技术占位并行准备；正式美术/编排到货后按同一接入合同替换。当前状态与具体授权以该工作包和原PR为准，Owner已授权实施，当前验证状态以实际证据为准。

程序制作与复用从 [程序生产入口](program-production.md) 开始：按消费者选择模块、按交付选择工具，并核对已知债务。

本地资源接收、共享、Godot/LFS 版本化与离线恢复从[操作指南](local-assets.md)进入。[实施工作包](../execution/local-assets-sharing/Spec.md)和[验收证据](../execution/local-assets-sharing/Documentation.md)记录当前能力。

程序领域的持续质量目标与工作准则见[高质量工程状态](program-engineering-quality.md)：用稳定核心、内容表达、受控变化与实际成本评价生产能力；当前main/候选/未知及成熟项目对照结果见其链接的Task/Evidence。

程序现状与治理目标的差距收敛：[Spec](../execution/game-i-quality-convergence/Spec.md) → [Plan](../execution/game-i-quality-convergence/Plan.md) → [执行手册](../execution/game-i-quality-convergence/Implement.md) → [当前差距/实际证据](../execution/game-i-quality-convergence/Documentation.md)。先治理旧素材输入与地图装配，再验证工具、兼容和真实生产；规划不代表实施已完成。

## 实际源码入口

| 目的 | 已存在的入口 |
| --- | --- |
| Godot 项目文件 | [`apps/rpg-godot/project.godot`](../../apps/rpg-godot/project.godot) |
| 场景、玩家输入和地图 | [`scenes/`](../../apps/rpg-godot/scenes/)、[`scripts/start_screen.gd`](../../apps/rpg-godot/scripts/start_screen.gd)、[`scripts/frm/frm_world_level.gd`](../../apps/rpg-godot/scripts/frm/frm_world_level.gd) |
| Host/存档/Canon | [`scripts/frm/frm_campaign_state.gd`](../../apps/rpg-godot/scripts/frm/frm_campaign_state.gd)、[`scripts/SaveFileManager.gd`](../../apps/rpg-godot/scripts/SaveFileManager.gd) |
| NPS/演出回放 | [`scripts/nps/conductor.gd`](../../apps/rpg-godot/scripts/nps/conductor.gd) 与 [Stage 源](../../apps/rpg-godot/scripts/nps/stages/) |
| Windows Export/内部包工具 | [`tools/package/build-windows-debug-candidate.ps1`](../../apps/rpg-godot/tools/package/build-windows-debug-candidate.ps1)、[`tools/build/export-internal-windows-debug.ps1`](../../apps/rpg-godot/tools/build/export-internal-windows-debug.ps1) |
| 正常存档流程/回归 | [`tools/test/run-normal-save-process.ps1`](../../apps/rpg-godot/tools/test/run-normal-save-process.ps1)、[`tools/test/run-regressions.ps1`](../../apps/rpg-godot/tools/test/run-regressions.ps1)、[`tests/`](../../apps/rpg-godot/tests/) |

编排/资源接入请从[可执行接入示例](../architecture/narrative-performance-system/ProgramReadyIntegration.md)开始；两处实际消费者为O02离乡及O06检查，技术edition不改变Host结果。

## 正确执行与回执

- 先确认 Owner 具体授权、独占 Writer/worktree、当前分支与 `main` 精确 HEAD、所有未提交改动；**不得**从 [旧 G07/G08 工作单](../execution/README.md)自动重新创建 Campaign。
- 引擎与工具版本应以本次执行环境核实。历史证据中存在 Godot 4.7.2 调试运行，但**不代表当前本机仍具有相同安装状态**。在真实授权 Windows 环境中打开工程、确认 Export 模板/参数，先看脚本参数及实际任务要求再调用；网页端仅能核对源码和报告，不冒充已本地运行。
- 执行与游戏可玩验收分别记录：源 HEAD、实际命令、整数退出码、目标平台、调试包 Hash、真实 GUI、保存→退出进程→Continue，以及失败/未测试项。历史 Runner 通过不等于现行全屏画面或玩家体验通过。
- `apps/rpg-godot/README.md` 是引入的**上游 Godot 2D Template 使用说明**，并非本项目的 GDD、当前产品验收或正式发布说明；实际产品身份以根 [README](../../README.md)和 [SRS](../product/game-design/REQUIREMENTS.md)为准。
- 复用代码/工具前可按需读取已有 [engineering-reuse Skill](../../.agents/skills/engineering-reuse/SKILL.md)及[项目 Skill 状态](../agent/skills.md)；文件存在不等于已经在当前会话可用。
