# 历史资料与来源恢复索引（H，非执行入口）

本索引不是项目 `State` 或 Agent 调度器，2026-10-31 对 [`main@7e6c224...`](https://github.com/kingwangking/ai-adult-game/tree/7e6c22408bcbf929ee54cd7c4897936955b69467)文档树的**日期化盘点**。新 Agent 默认读 [docs 现行导航](../README.md)、[Project Context](../../governance/project-context.md)及自己当前任务，而不是历史档案。

## 本轮全量审计

[文档问题、权威冲突与处置报告](DOCUMENT-AUDIT-20261031.md) · [原始 Markdown/HTML 路径清单](DOCUMENT-INVENTORY-20261031.md)（只读日期快照，不是新的实时注册中心）。

## 整理时全库事实

- `docs/` 共有 **3,528 个被追踪文件，其中 313 个 Markdown**；大多数是历史原始运行截图、日志、媒体或测试输出。`docs/execution/r2r-campaign-conversations/` 单独包含 **2,355 个文件**。这一规模是**归档量，不是游戏实现或真实体验完成度**。
- **保留全部旧源码/证据原路径**，特别是 `docs/execution/**/evidence/` 及图片/日志/ZIP 来源；不对历史包的 PASS、错误、日期和真实 SHA 做批量替换，避免损坏审计链。
- 首次整理先从现行导航中剥离六份过期的超长入口，原文完整归档于 [legacy-entrypoints](legacy-entrypoints/README.md)；过时 G07/G08 文档仍原路径保留并统一标为历史 Program 或执行工作单。
- GitHub 中已合并的 PR/Commit、过去关闭的 Issue 仍可按**当时的 exact SHA**核实；原历史记录中 `Open`、`GO_PENDING` 等不会自动更新为今天的状态。

## 资料分类（只在追溯时加载）

| 来源类型 | 用途 | 当前阅读规则 |
| --- | --- | --- |
| [原版入口快照](legacy-entrypoints/README.md) | 还原原 README / R2R / docs 索引 / 项目地图 / 状态 / Bootstrap | 先看原 exact SHA；不得执行内部旧 `START` |
| [Program 历史](../program/README.md) | G07/G08/Wave/R2R 规划、技术取舍与旧执行方法 | 只能当历史或在新 Owner 任务中按范围复用 |
| [Campaign 与验收包](../execution/README.md) | 旧计划、Spec/Plan/Implement/Documentation、Windows 源包测试、素材证据 | 测试效力只属于被实际验证的源码/包/OS/情景 |
| [早期产品研究](../product/README.md) | 原先的产品候选、角色研究、剧情/IP 决策的来源 | 当前已批准范围先看 SRS/Owner，而不是旧 `Candidate` |
| [旧 Agent 规则全文](../agents/history/README.md) | 2026-10-30 前 AGENTS.md 角色/任务史 | 不再自动派工；现行从根 AGENTS 进入 |
| [旧工程 Bootstrap](../development/bootstrap.md) | 初期未选引擎的情况 | 当前工具与可运行工程从开发入口读取 |

## 为什么不移动全部历史文档

旧 Markdown、截图和原产物之间可能存在相对链接、固定目录、Hash、脚本输入和受限访问约定；整体搬迁会破坏其历史上下文。**归档在本项目首先是清晰降权及定向路由，而不是为了目录美观批量移动**。遇到真正需要复用的来源，先检查 GitHub 精确提交、许可证、年龄、资产 Claim 与当次消费者要求，必要时在新授权 PR 中提取最小合适增量。
