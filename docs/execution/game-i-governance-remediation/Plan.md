# 架构与工程治理整改计划 · 2026-12-12

Owner 委托 LOCAL-REVIEW 记录与复核，GAME-I 实施。状态为待执行候选，未合并、未验收。基线 main c38f773a9d656943b187c2f4628d7d1a0f2b1058，依赖 PR #177 51549148509a0c9e492d482ac923734a2bff6dfd。若主线未含 #177，依赖改动以其精确 HEAD 堆叠交付，保留主线差异。实际进度只记原 PR 与证据。沿用 governance/change-workflow.md，Owner 决定合并。保留 Host 对事实和结算的所有权，NPS 负责演出，Save 负责持久化。

按以下顺序实施，每个编号可独立检查和回退。遇外部阻断保留失败记录并继续无依赖项。每项交付改动、正反例、重跑命令、精确版本和证据。回退按独立提交逆序撤回，保留存档及原始资产。禁止把规划、模拟或技术占位当作正式验收。

## P1 先保护玩家进度与资产

1. 地图初始化失败。frm_world_level.gd 第217、1255行只记错，未向上返回结果。先从场景入口复现，再传播装配失败，阻止残缺场景开放输入和写档，给出可操作的安全返回或恢复。村庄、青牛镇各测合法进入、坏资源、错地图、缺回调及失败后续玩，检查上一有效存档和状态。验证传送回滚与跳过结算不重复。
2. 备份恢复。#177 已阻止静默遗漏，旧冲突留在扫描根会持续阻断。补隔离与回退步骤，保留原件、哈希和回执，隔离副本测试冲突阻断、重新交付、成员完整、损坏拒绝。仅用 D 盘隔离样本。不同物理盘 Create/Restore、恢复后冷导入、打包与读档需另一个获准物理盘，记录耗时和失败项。严禁 C 盘备份或绕过门禁。
3. 基线一致性。Owner 工作树落后且有未跟踪素材。只读核对远端、工作树、Claim、构建清单及证据 SHA，给出保全和同步步骤，不动 Owner 文件、进程和分支。独立验证用冻结源，错版本不得签收。

## P1 再缩小高频修改范围

4. WorldLevel 4963 行，UI 2665 行。先分离路线与传送，再分离交互注册、HUD 协调和章节专用触发。沿用 Godot 现有组件，不重写整场景。每步核对镇村、传送失败、输入恢复、对话、读档及 Host 权责。记录提取前后核心文件变化、消费者和依赖方向。避免只搬代码或引入循环依赖。

## P2 降低新增内容与验证成本

5. 内容装配。分开通用结构与正式地图合同，预检跨地图目的地与实际资源，负例覆盖错配、类型、重复、缺项、不可达。用已有第三个获准场景验证配置复用，记录修改核心文件数，无合适消费者则记录缺口，不新增未批准剧情。
6. 运行配置与交付。检查开发、技术、预览、正式包边界，复用现有 profile，禁止试验标记或占位资源冒充正式包。根目录缺少可见 workflow，外部 CI 未确认。提供轻量 PR 检查及本地同命令，受控 Windows 运行完整回归与解包，交付保留人工 GUI。不得暴露素材、密钥、付费或擅改远端保护规则。
7. 稳定性与治理。验证存档中断、旧档、重复结算、连续切图与演出，采集性能及退出 2 ObjectDB / 1 resource 的可归因证据，区分退出提示与持续增长。记录缺口、负责人、复测条件。规范、架构、任务和证据各保留唯一入口，避免重复状态表。智能 NPC 未来经 Host 校验，当前不扩建平台。

## 独立复核

LOCAL-REVIEW 在最终 base/head 核对全部变更，独立复跑高风险正反例，逐项核对 All、Windows 包内、存档及恢复原始记录，结论分为通过、需修改、外部阻断和未验证。旧 #177 的 94/94、33/33 不代替新版本证据。

## 基线与证据匹配入口

使用 `pwsh -NoProfile -File scripts/Verify-EngineeringEvidence.ps1 -RepositoryRoot <干净工作树> -ExpectedCommit <完整小写 SHA> -ProgramRoot <Program Ready 输出根>`。入口只读工作树和回执，核对 HEAD、干净状态、四份提交身份、源码树摘要、94 项回归摘要、33 项包内结果与实际 ZIP 哈希。输出 `MATCH` 和检查范围，退出非零表示不可签收。GUI 状态保留为未验证。源码树摘要比较依赖既有 Program Ready 清单和回执，独立复核仍应检查冻结源和实际运行日志。

## 地图合同与第三消费者边界

`FRMWorldAssemblyStructure` 承担条目 ID、重复和坐标检查，`FRMWorldMapAssembly` 保留镇村的 Host 动作、路线及到达身份合同。内容预检对合法合同解析实际目标场景，并复用运行时目的地检查确认目标场景能够构建所需到达点。错误路由、缺失场景及到达点继续拒绝，预检不受当前是否正在切图影响。

彩霞山入门试路是第三个既有获准场景，本次从其真实 `_build_map` 交互条目消费通用结构检查并验证重复 ID 负例，未修改该场景或制作新剧情。该场景仍手工装配，尚无获准的第三张配置式地图消费者，不能将结构检查称为第三份配置式生产接入。实现涉及四个生产脚本，其中三个是对既有模块的合同拆分或预检接线，一个是通用结构组件。

## 运行配置与轻量 PR 检查

本地运行 `pwsh -NoProfile -File scripts/Test-EngineeringPrGate.ps1 -Purpose Technical`，预览环境可选 `Preview`。该入口核对现有三文件技术占位 profile、Windows Debug 候选的内部命名和配置边界，并运行资源工具、回归驱动、打包名称及导出日志自检。`Release` 对当前占位 profile 返回非零，不能作为正式包批准或正式构建入口。

仓库 `.github/workflows/engineering-pr-gate.yml` 在同仓库 PR 上调用相同命令，使用 `self-hosted, Windows, game-engineering-gate` 标签，不创建付费 runner 或改变分支保护。2026-12-12 查询仓库自托管 runner 列表为空，因此云端执行及 PR 强制门禁为 `NOT_VERIFIED`，需要有权管理者配置隔离的专用 runner 并确认仓库权限。外部 fork PR 不交给本机 runner。轻量检查不含私有素材、Godot 全量回归、Windows 导出和人工 GUI，这些仍需在受控 Windows 环境执行。

## 稳定性与性能复测记录

GAME-I 于 2026-12-12 对干净源码 `92acc655cf4c6db7f2a4d09ac875e85a060ac65e` 使用 Godot 4.7.2、旧技术素材和 D 盘隔离配置复测。原始证据根为 `D:/Dev/Repos/_verification/game-i-governance-remediation-20261212`。本节后续提交只增加证据审计脚本与本记录，未改变游戏源码或输入；完整运行源、文件清单和包哈希以 `m7-program/program-ready-input-manifest.json`、`m7-program/program-ready-result.json` 和包回执为准。

- `m7-program/regressions/summary.txt` 记录 All 94/94，实际退出码全部捕获。硬终止于效果后与提交后两个阶段的旧 NPS 用例及恢复验证通过；`p2-crash-verify.stdout.log` 显示两次终止后回执和结果稳定、重复 resolve 返回相同回执、提交后写入被拒绝。旧档 Continue 1/1，演出跨进程恢复 reader 7/7，PLAY-01 reader 14/14。探索回归 391/391，包含失败切图、控制信号平衡与五次往返。正常保存 writer/reader 退出码均为 0。
- 同源 Windows Debug 包通过，ZIP SHA-256 `7125c295e0a20be06025327f6e658ae22cfddcb408f66a5cb6b4fbf547107a3e`，解包回归 33/33。人工 GUI 为 `NOT_VERIFIED`。
- 同一既有 bound 工作负载的候选各三轮、每轮 20 次：headless frame/process P95 最大 79215/95692 μs、内存峰值 53847697 B；Windows 97576/116109 μs、59075110 B。全部低于 Spec §6 的适用上界。六轮节点 9→9、活动音轨 0→0，各含 5 abort、15 skip、15 只读 replay。原始样本、P95 算法及 stdout/stderr 在 `m7-performance-headless/`、`m7-performance-native/`。本次未同时重跑 M0 三轮，不构成新一轮成对基线比较。新增 World 组件的独立 20 轮成本和真实玩家表现未单独采样。
- `m7-verbose-soak.log` 的实际退出码 0，20 轮节点和音轨回到基线；verbose 报告一个 `GDScriptNativeClass`、一个 `GDScript` 引用及 `res://scripts/state_machine/states/state.gd` 资源，保留 2 ObjectDB / 1 resource 退出诊断。该有界循环没有观测到节点或音轨累积，此次未证明所有对象零增长，也未根除退出债务。责任人 GAME-I，后续在拥有状态机修改权时用同负载和原始日志复现、修复并重验，不扩大错误白名单。

可执行审计 `pwsh -NoProfile -File scripts/Test-StabilityEvidence.ps1 -EvidenceRoot <上述证据根> -ExpectedCommit 92acc655cf4c6db7f2a4d09ac875e85a060ac65e` 会核对来源、94 项摘要、三轮原始采样重算和既定上界、20 轮清理标记。错 SHA 必须失败。审计结果不能代替 Windows 人工 GUI、同条件 M0 成对重测、跨物理盘恢复或独立 Review。
