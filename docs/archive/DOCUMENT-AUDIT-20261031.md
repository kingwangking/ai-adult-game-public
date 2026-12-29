# 文档治理审计与冲突处置｜2026-10-31

**审计来源**：`7e6c22408bcbf929ee54cd7c4897936955b69467` 的完整 Git Tree、现行 [Project Context](../../governance/project-context.md)、实际 PR #142/#143/#144/#145、SRS/GDD 和历史 Program/证据文件。完整 [Markdown/HTML 路径及原 Blob 审计](DOCUMENT-INVENTORY-20261031.md)是一次性可复核快照，**不是新的动态文档数据库**。

## 1. 全库盘点结果

- `docs/` 原有 **3528 个被跟踪文件 / 313 个 Markdown**；`docs/execution/r2r-campaign-conversations/` 占 **2,355 个文件**，大量为历史原始媒体、OS 截图、日志、SHA/验收证据。
- 仓库根、`governance/`、`apps/rpg-godot/`、Skills 和历史研究还存在其他 Markdown。对完整仓库全部 Markdown/HTML 路径进行了按专业事实面或历史/证据路线的分类；分类不证明每个文档内容都有效。
- **策略**：所有旧图片/日志/媒体/原始审查证据、历史 Program/Plan 原始正文保留；只修正**当前入口**与旧工作单的“仍可执行”歧义。旧源码、Asset SHA、Claim 和商业授权不做不可逆迁移。

## 2. 已定位并在本 PR 处理的优先冲突

| 旧问题 | 处置位置 | 处理结论 |
| --- | --- | --- |
| 根 `README.md` 仍称项目是“未合并 Draft 候选”，`main` 无可玩工程 | [根 README](../../README.md)与[原文归档](legacy-entrypoints/ROOT-README-pre-20261031.md) | 更正：`main` 已有 Godot，产品品质和 Windows 实测仍要独立验证 |
| `R2R.md`、“单个 Codex 立即自动派 Wave”与 Owner 停止自调度冲突 | [R2R 现行方法入口](../../R2R.md)、[完整旧原文](legacy-entrypoints/R2R-execution-pre-20261031.md) | 旧指令降为 H；当前 R2R 只按新授权可玩目标适用，不自动启动 |
| `docs/README.md`、`project-map.md` 直接从 #64/神手谷选择当期任务 | [Docs 路由](../README.md)、[地图](../agent/project-map.md)及原文归档 | 改为 L0→L4、View/State/Task 分离，历史测试只作 E |
| `current-state.md` 连续 3 万余字符旧“Current/PR Draft/GO_PENDING” | [简短 State](../status/current-state.md)及[原文](legacy-entrypoints/CURRENT-STATE-pre-20261031.md) | 只维护阶段、显著阻塞和 Owner 决定；单次 HEAD 留 Task/Evidence |
| `bootstrap.md` 与 `skills.md` 仍含“Godot 引擎未选/未安装 Skill”旧快照 | [开发入口](../development/README.md)、[Skill 入口](../agent/skills.md)及归档 | 明确真实 `project.godot` / 可查 Skill；工具可用性须在本地验证 |
| G07/G08/R2R Program、旧 `START-ONE-CODEX` / `LocalCodex-Task` 含“立即开工”命令 | [Program 历史](../program/README.md)、[执行家族](../execution/README.md)、旧文档顶部 H 标识 | 旧时间点方案不再派单；保留内容和原测试 |
| 旧产品研究/决策与当前模块认可的 GDD 混淆 | [产品总索引](../product/README.md)、外围旧产品文件 H/L4 标识 | **仅 CH0001–0010 指定审查按 SRS 获认可**；整体 GDD 仍 DRAFT |
| 旧 Windows 包/Bootstrap 的通过与当下 CH1–10 成品混用 | [执行目录](../execution/README.md)、历史包原 README 顶部 E 标识 | PASS 必须绑定原 Source/Package/OS/操作/日期；不宣称当前游戏 PASS |
| 原 Godot Template README 被当作游戏产品说明 | [开发入口](../development/README.md)、[根 README](../../README.md) | 原上游说明不当本游戏产品文档，不覆盖源码来源 |
| 旧文件迁移易损坏证据相对链接 | [Archive 路由](README.md) | 六份旧入口+Skill 原文按原 Blob 归档；其余保持原路径，仅顶部降权 |

## 2.1 历史 Program 失效链接的定向修复

- 完整链接扫描发现 W3 Program 有 4 条指向主干中不存在的 `Spec/Plan/Documentation/LocalCodex-Task.md`；已替换成实际存在的 W3 Implement/Interfaces/Source-Pins，并明确原路径并非本次主干文件。
- W5/W6 Program 原来 3 条指向本次 `main` 不存在的 W6 文件。逐一通过 GitHub 精确旧 SHA 实际读取后，改为**不可变历史提交**的 Spec/Plan/Codex task 网址，而不是编造主干路径。
- 这七条属于**旧 Program 的预存断链**；修复历史索引不重新激活 W3/W6 生产计划，原演变版本仍可由 Git 追溯。

## 3. 当前有效来源与未获批准范围

- **Norms**：Owner 与 [SRS](../product/game-design/REQUIREMENTS.md)明确的 CH0001–0010 模块设计审查；[GDD](../product/game-design/GDD.md) 仍 `DRAFT FRAMEWORK/NOT OWNER-APPROVED`；艺术终稿、DOT/游戏消费、发行均须单独批准。
- **View**：主干 Godot/Host/Save/Canon/NPS 由 [Project View](../../governance/project-view.md)及真实源代码核实。
- **State**：阶段、关键阻碍在 [当前状态](../status/current-state.md)作日期摘要；真实 Task 使用 GitHub Issue/PR/Claim。
- **Evidence**：旧 PR #137、2026-10-26 Windows 实证属于对应精确版本；新 #143/#144 为 Draft，不能由旧证据直接证明已完成当前 CH1–10 玩家/艺术品质。

## 4. 必须由原 Writer 处理的剩余事项（无擅自抢写）

- **WEB-DESIGN 专属路径 `docs/product/game-design/**`**：`README.md` 的历史正文仍将已合并的 [PR #142](https://github.com/kingwangking/ai-adult-game/pull/142)称为 Draft；`OWNER-REVIEW.md` 某些旧节还写 `OWNER_REVIEW_PENDING`；`WORKSPACE.md` 底部仍用旧神手谷作为建议起点。其文件现行**顶部**已提供有效 SRS/CH1–10 路由，但这些历史字样应由 WEB-DESIGN 在原 Claim 与 Owner 决策下做**最小事实修正**，不能让 WEB-COORD 改写玩法/GDD。
- 游戏与视觉源、`#143/#144` Draft、不在 `main` 的私有资产及其他 Agent 工作树均未触碰；不通过“整理文档”批准产品、美术、生产或发布。
- 具体缺漏只在发现有证据的真正消费者阻碍时继续定向修复，不建另一套文档状态服务或批量改历史 E 的原内容。

## 5. 验收范围

独立 Review 应验证：新旧入口链接可读；历史原文字节/Blob 完整；旧命令不再从当前路由启动；As-is/To-be 与 Owner 批准粒度不混；没有替代源码/原始测试事实/跨 Writer 写权。**本轮是文档治理验收，不是 Godot Windows 玩家测试，也不需要为此新做游戏包。**
