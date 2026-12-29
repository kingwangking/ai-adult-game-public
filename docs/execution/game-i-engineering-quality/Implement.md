# GAME-I 高质量工程状态 — Implement

工作包导航：[Spec](Spec.md) · [Plan](Plan.md) · [Implement](Implement.md) · [Documentation/当前评估](Documentation.md) · [执行目录](../README.md)

Status: DELIVERED_FOR_REVIEW。工作树D:/Dev/Repos/_campaign-worktrees/ai-game/game-i-engineering-quality；分支codex/game-i-engineering-quality-20261105。M0–M4作者工作已完成；当前工程差距保持开放，不把本次文档交付当P0资源化已经实施。

恢复依次读Spec、Plan、本文件、Documentation，再读[GAME-I](../../agents/GAME-I.md)、[质量标准](../../development/program-engineering-quality.md)与本次实际差距所需源码。主工作树和#167不写；原有进程不操作。

执行顺序：聊天数据→第一手参考→当前事实/目标分离→稳定标准及角色路由→差距优先级→Reference Gate→文档检查→commit/PR。参考打不开时记录错误并改用同项目官网/已验证路径，不凭记忆编造读过的源码。

验证：git diff --check；逐个核对改动Markdown本地目标与片段；git diff --name-only origin/main确认仅允许文档；git diff --exit-code origin/main -- apps/rpg-godot AGENTS.md docs/agents/COMMON.md确认保护范围。对照六维条件检查具体消费者、反馈、兼容、成本与品质是否缺项；不能只给“可配置率”或整体主观分数。

可以自主调整文字、证据路径、事实分类和本岗位执行规则；不能把候选变main事实、提高已有性能预算或生成正式资产。源/包验收沿原执行包，本轮仅读取证据。正常修复无需停问；产品范围、费用、他人写区、合并发布仍按既有权限处理。
