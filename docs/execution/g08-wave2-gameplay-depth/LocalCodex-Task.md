> **历史本地 Codex 启动/执行工作单（H，2026-10-31 归类）**：旧 START/LocalCodex/Plan 的命令语气只属于当时的 G08/R2R 项目状态；**不得执行为当前指令，也不得创建 Agent/Worktree、重启暂停的旧任务**。必须以 [项目 Context](../../../governance/project-context.md)→[当前获批准的产品要求](../../product/game-design/REQUIREMENTS.md)→Owner 实时任务/Claim 重新定界，既往 PASS 仅对原 Source/Package 有效。

# 本地 Codex — G08-W2 下一轮超大粒度游戏体验开发任务

> **W2 启动条件已满足。** PR #47 最新源 HEAD `f634442ee03db57bf63abe73493a777034768733` 的独立 Review 关闭 P1 `F-G08-47-01`，并报告无阻断发现；以该精确 HEAD 启动本地线。非阻断 P2 `F-G08-47-02`（矩阵先导入副本、后续测试误跑未导入源）纳入 W2.0，不应倒退到 P1 修复前基线。

1. 在 `kingwangking/ai-adult-game` 阅读 [G08-W2 总规划](../../program/G08-Wave2-Gameplay-Depth.md)、[Spec](Spec.md)、[Plan](Plan.md)、[Implement](Implement.md)、最新 `AGENTS.md`，以及**修复后** PR #47 的实际源码/Review；从修复并验证的集成 HEAD 构建下一轮工作树，不从纯 docs PR #46 开始而丢掉 G08 已实现玩法。
2. **剧情继续冻结 CH0099**。用 Codex 多 Agent 大粒度包继续强化真实地图导航/探索、多样敌人战斗、装备修炼和 W/R/F 技能、在场 NPC 和私人记忆、已有 NPS/画面声音、UI/任务/存档。重点从“已有基础机制能运行”进入“连贯、好玩、可靠”的游戏体验，避免简单增加更多演示按钮、概述式剧情、同质敌人和缺少碰撞的地图。
3. 单一 Integrator 写 shared Player/world/Host/Save/NPS/Input，其余 Agent 在隔离目录/分支并行形成完整功能包、自动负例与 Draft PR；优先复用成熟 Godot 模板/插件，禁止第二套世界权威、存档或引擎。不进行任何小说拆书、原著 CH0100+ 预制片或内容批量处理工作。
4. 统一整合后必须包含**干净全新检出第一次 Godot 导入**、完整 Godot 回归与正确失败检测、Windows 内部可玩包，覆盖真实战斗、资源/装备/地图/NPC 保存、退出进程重开 Continue、只读 replay 不重复发奖等可复现负例；没有实际 GUI 验证的环节标 NOT VERIFIED。
5. 连续实现、集成、测试、批量修复，完成一整个明显提升体验的候选后提交 Draft PR、来源 SHA、包/测试证据、独立 exact-HEAD Review，停在 Owner 集中试玩，不逐个小功能停工。不得擅自合并、公开发行或接通付费/Live NPC。

**上游网页端知识路由线独立推进；本地无需等待，也不要参与其任务。**
