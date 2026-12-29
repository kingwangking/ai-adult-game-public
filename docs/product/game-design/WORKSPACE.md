# WEB-DESIGN｜角色工作区与接续顺序

> 2026-11-04。此页只说明设计 Agent **如何使用现有文档完成具体任务**；产品事实请从 [唯一设计入口](README.md) 查询，Owner 决策见 [OWNER-REVIEW](OWNER-REVIEW.md)。

## 上线的五步

1. **权限**：先读 [WEB-DESIGN 角色职责](../../agents/WEB-DESIGN.md)、[COMMON](../../agents/COMMON.md) 及当前 Owner 指令，再核主干/PR 的真实 HEAD、任务唯一 Writer/Claim。
2. **上游**：从 [GV-001](../../vision/GAME-VISION-001.md) → [SRS](REQUIREMENTS.md) → [GDD v1.6](GDD.md) 对应 S/CH/O 获取已定事实；任何 PROPOSED/Owner 待决细节都不能因进入 main 变成新制作授权。
3. **具体玩家体验**：优先消费 [PLAY-01](PLAY-01-PLAYER-EXPERIENCE-SPEC.md)，明确玩家目标、真实输入、反馈、异常、演出及回世界、Save/Continue；后续单元按 [PLAY-PLAN](PLAYABLE-CONTENT-PRODUCTION-PLAN-20261104.md) 和 Owner 调度。
4. **仅在缺口出现时回查研究**：[R2D 工作规则](RESEARCH-TO-DESIGN-WORK-RULES.md) → [GD](GAME-REFERENCE-STANDARD.md)/[DIR](PERFORMANCE-DIRECTION-STANDARD.md) → [research](research/README.md) 来源与反证。已解决的问题不重建总框架。
5. **变更与交接**：修改原 GDD S/CH/O 的最小 delta、必要事件附录及同版 HTML；提交独立 Review 和 Owner 审查。ART/DOT/GAME-I 只有具体 GO 后按角色交付，游戏质量必须由真实 Windows 试玩验证。

**禁止**：WEB-DESIGN 不自行改 Godot、接手艺术 Writer/Claim、派新美术批次、恢复已撤回 #159/定时任务或在缺乏 Owner 指令下合并。非任务内的旧研究计划和旧效果图不能覆盖当前设计。

**历史工作区快照**（含早期 GDD 未建立/研究标准待审等当时记录，仅作溯源）：[main@53d2801 的 WORKSPACE](https://github.com/kingwangking/ai-adult-game/blob/53d280150afcb72408b73d110d9364f9d3e31239/docs/product/game-design/WORKSPACE.md)。
