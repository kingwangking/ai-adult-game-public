# 工程 Skill 选择与当前路由

> 2026-10-31 整理。历史 2026-10-08“尚未安装项目 Skill/引擎未定”的完整记录[原文归档](../archive/legacy-entrypoints/SKILLS-SELECTION-pre-20261031.md)，不得将其旧结论视为今日环境事实。

**项目本地可查的复用 Skill**：[`.agents/skills/engineering-reuse/SKILL.md`](../../.agents/skills/engineering-reuse/SKILL.md)（已在本仓库源码树实际存在）。它用于**有真实工程/工具复用需求时**按需选择已有实现，不能自动安装模型、打开外部服务或授予源码/付费权限。具体 Codex 运行时是否发现并成功调用，必须由实际本地执行者核实，不能根据文件存在宣称工具有效。

角色及项目路由：先 [根 AGENTS](../../AGENTS.md) → [项目上下文](../../governance/project-context.md) → [现行任务与具体工程](../development/README.md)。只有当任务需要专业能力且当前工具/权限允许时，才按 [personal-assets 的 Tool/Skill 适用性规则](https://github.com/kingwangking/personal-assets/blob/main/governance/project-skill-selection.md)查具体选型。游戏引擎已经选定 Godot，避免据历史 `engine TBD` 重新选型或无需求批量安装 Skills。
