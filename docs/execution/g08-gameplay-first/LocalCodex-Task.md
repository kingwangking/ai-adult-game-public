> **历史执行工作单（H，2026-10-31 归类）**：本文的旧 START/LocalCodex/Plan/Kickoff 只反映当时授权与来源，不是当前可执行的指令。**不得据此启动旧 G07/G08 Wave、Campaign 子 Agent、Worktree 或暂停中的美术/定时任务**。今日任务需先核 [项目 Context](../../../governance/project-context.md)→[已认可 SRS/范围](../../product/game-design/REQUIREMENTS.md)→当前 Owner 指令及 Issue/PR/Claim；旧证据不自动适用于新的游戏包。

# Local Codex Task — G08 游戏体验攻坚（本地仅游戏线）

> **Owner 最新任务边界：本地 Codex 本轮只负责游戏体验研发。不要执行小说拆书、CH0100+ 原著资料批量提取或游戏创作预制作；不要给小说线分配 Agent/运行脚本/创建 PR/设置验收。** 小说整理另有不同执行节奏和独立提示词，可能由网页端持续进行，**本地 Codex 不需要参与或等待**。

1. 在 `kingwangking/ai-adult-game` 核对 [PR #45](https://github.com/kingwangking/ai-adult-game/pull/45) 源码 HEAD `21d47f148720c459cf99645beeaaabaabeb8540e` 及最新 Review；阅读 `AGENTS.md` 2026-10-20 最新 Owner 覆盖、`docs/program/G08-Gameplay-First-Story-Freeze.md`、`docs/execution/g08-gameplay-first/Plan.md`、`Implement.md`。沿当前 Godot 4/Host/Save/NPS 基线展开，别从 main/旧 #44 丢掉 U3/U4。
2. **剧情 Runtime 冻结在 CH0099**。在已有韩立/神手谷/七玄门/彩霞夜战/返乡等区域，使用多 Agent 和单 Integrator 的隔离工作树，按完整大功能包并行开发：**G-A 地图探索；G-B 真实敌人战斗、武器与修炼技能；G-C 本时点 NPC 与世界反馈；G-D 画面/动画/音效/已有 NPS 演出升级；G-E HUD/操作/任务/存档/Windows QA**。不要以小说新增章节、固定剧情摘要或新原著人物代替游戏可玩性提升。
3. **Integrator 单写共享核心**（Godot project、Player/Input、world routing、DataManager/SaveFileManager、FRMCampaignState、NPS Conductor/Catalog/Host）；各功能线自行测试、以 Draft PR 提交可运行完整能力、负例及证据。成熟 Godot/现有模板代码优先复用，禁止重造引擎或第二套 World/Save/NPS。
4. 连续执行 **G0 快速实际体验缺口审计 → G1 五线并行大包 → G2 真实 Windows 可玩整合**。真正的目标是可操纵地图/战斗/修炼/NPC/视听/UI 长流程，包含保存、退出进程、重开 Continue、只读回放不重复结算；旧 33/33 自动矩阵只是基线。按实际代码负例回归、Windows EXE source/hash 和实测证据验证；GUI 没实际做就标 `NOT VERIFIED`，不能把窗口启动当 Owner 验收。
5. 整包源/QA 独立 Review 后处理阻断问题，提交新整合 Draft PR 和 Windows 候选交 Owner 一次集中体验；普通 UI/手感/数值问题在同一大包持续修改，不逐步停工。记录到 `docs/execution/g08-gameplay-first/Implement.md`；保留原著/美术发行许可、付费 Live AI 和自动合并门禁。

**重要：** `docs/production/frm-future/` 只是未来两条线可能交接的数据接口文档，**不代表给你的小说预处理任务**。本次 Codex 交付只包含游戏体验改造源码、测试、Windows 候选及对应 Review/证据。后续 CH0100+ 游戏开发需 Owner 独立解冻。
