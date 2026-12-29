# 实施记录 · WorldLevel 架构解耦

状态：阶段 1 路线、阶段 2 HUD、阶段 3 两组非 U4 章节触发均已实现并分别提交、推送。等待最终 All、Windows 解包及整体验收证据和独立复核交接；PR 仍为 Draft、未合并。

## 输入与授权

- 仓库：`kingwangking/ai-adult-game`
- 受控分支/工作树：`codex/game-i-governance-remediation-20261212` / `D:/Dev/gr26`
- 起点：`b37527f62694f09d14e434e0c377f3ea3b3b85cd`（#178 HEAD；#178 Draft、未合并）
- PR 基线：`51549148509a0c9e492d482ac923734a2bff6dfd`（#177 HEAD）
- 本轮授权范围：依次完成 [Architecture.md](Architecture.md) 第 1 项路线职责、第 2 项 HUD 布局与刷新、第 3 项两组非 U4 章节触发，并按阶段/触发组分别提交和定向验证。不得合并、改产品规则、存档格式、正式素材、Owner 工作树、CI、备份或其他待办。

## Reference targets（实施前声明）

- Fundamental：Alistair Cockburn, [Hexagonal Architecture / Ports and Adapters (2005)](https://alistair.cockburn.us/hexagonal-architecture)。用于校准路线规则和外部事实读取是否通过窄接口依赖，以及是否可脱离 World 节点进行测试；不移植完整架构。
- Platform：Godot 官方 [Scene organization](https://docs.godotengine.org/en/stable/tutorials/best_practices/scene_organization.html) 与 [RefCounted](https://docs.godotengine.org/en/stable/classes/class_refcounted.html)。用于校准 World 保留节点/场景生命周期和连接，轻量规则逻辑使用非节点 helper；不创建 Autoload 或新的场景树节点。

Gate 对照只检查本次路线职责边界，不外推到整个 WorldLevel 或后续 HUD/章节工作。

## 当前职责与消费者（基线检查）

- `apps/rpg-godot/scripts/frm/frm_world_level.gd` 同时承载 `_route_is_open`、`_route_gate_copy`、五类路线进度修改与快照恢复、`_request_route` 的场景/玩家/Transfer/信号接线。
- 同文件 `_host_event_gate_open` 和 `_host_story_event_committed` 读取 Host/Save 激活与已提交事实；这些方法继续由 World 提供为窄回调，规则 helper 不读取 `DataManager`、NPS 节点或整个 World。
- `apps/rpg-godot/scripts/frm/reuse/frm_route_transfer_validation.gd` 已负责目标资源、地图、到达点预检；本次直接复用，不改变路径校验合同。
- 可见消费者包括实际村庄/青牛镇路线及 `frm_world_flow`、`frm_exploration`、开篇村庄路线、U4 路线等测试。测试公开调用的 `_route_is_open` 与失败回调名须保持。

## Stage 1 完成条件

1. 路线开放决策、提示文案、路线进度 staging、五类失败回滚从 World 方法体移至无全局状态的 `RefCounted` 规则模块。
2. helper 仅接收 `FRMCampaignState`、当前 map ID 和用途明确的 Host 回调；不持有/反向查询 World，不复制 Host 事实，不改变 Save 格式。
3. World 继续拥有 Player/Transfer/resource 预检、失败信号连接、练习输入收尾、场景切换和失败后 Save 写入/玩家提示。
4. 验证覆盖村庄与城镇门禁、开放/关闭/未知门、错误目标路径、失败恢复全部路线字段、成功不执行回滚、失败后重试与 busy 输入被拒后再次切换。
5. 原有方法/信号、文案、门禁顺序和 Host/Save 权责不变；无循环依赖和重复规则实现。

## Stage 2 HUD 完成条件

1. HUD 布局计算、应用与显示刷新移至可独立验证的协调组件，组件通过显式控件和显示状态协作，不读取 World、场景树或全局单例。
2. World/场景继续拥有控件节点、viewport 信号生命周期、业务状态计算及场景信号；不改变玩法规则和存档。
3. 在村庄与城镇的实际 World 流程中覆盖窗口尺寸往返、布局边界、交互提示刷新和练习面板显隐。

## Stage 3 非 U4 章节触发完成条件

1. 家庭对话/三叔、绿瓶两组真实章节进度决策移至独立领域组件，分别独立提交；场景保留对话演出、HP/物品/经验等副作用、Host 命令与 Save 接线。
2. 覆盖前置未满足、正常完成、重复触发、对话中断或跳过、存档恢复，并证明不会重复发放奖励或重复结算。
3. 不改 U4、不改存档 schema，不在 World 和组件内保留重复规则实现。

## 实施结果

- 新增 `apps/rpg-godot/scripts/frm/reuse/frm_world_route_progress.gd`。它负责基础路线开放判定、门禁文案、五种特定路线的快照/staging/失败回滚；输入为 `FRMCampaignState` 和 Host 提交状态回调，不获取 World、DataManager、SceneManager 或 NPS 节点。
- `FRMWorldLevel` 的 `_route_is_open`、`_route_gate_copy`、`_route_campaign_rollback_snapshot` 公开/测试入口仍保留并委托新模块。它继续验证目标资源、取 Player/Transfer、连接原有一次性失败信号、收尾练习输入、执行切图，并在回滚后调用原有 Save 写入和反馈。
- 两个原有 Host 状态读取方法留在 World，作为回调注入；Host 的提交事实没有复制到组件，也没有新增全局节点、存档字段、信号或存档格式。
- `home_departure`、开篇瓶子路线、Opening Training 和 Content Map 的路线门禁是消费者自己的 override/resource 决策，继续留在各自消费者。新模块对基础未知门返回 false；已被消费者接受的自定义门仍可生成普通地图回滚快照。
- 路线预检继续复用 `frm_route_transfer_validation.gd`，未经修改。无路线双实现：World 只保留兼容委托入口，业务规则正文仅在新模块；消费者专属门禁仍在其 owner。

## Reference Gate

对照 [Cockburn 2005 Ports and Adapters](https://alistair.cockburn.us/hexagonal-architecture)、Godot 官方 [Scene organization](https://docs.godotengine.org/en/stable/tutorials/best_practices/scene_organization.html) 与 [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html)：

- `MATCHED`：规则组件可独立调用并用测试回调代替 Host 事实提供者；场景 owner 仍管理玩家、Transfer、异步信号和 Save/反馈；组件没有依赖场景树或其父级节点路径。
- `INTENTIONAL DEVIATION`：组件直接使用项目已有 `FRMCampaignState` 数据合同，而不是另建 campaign port 类型。它是当前 Host-backed progression / Save serializer 的实际所有权对象；本次需保持存档格式与现有合法门禁不变，重复定义 DTO 会增加适配层且不能改善事实权归属。
- `MISSING FUNDAMENTAL`：无。

## 验证日志

实现提交：`7fe1569637211786e770b0e7273d8eaec565b0b0`。下表所有最终用例均针对该精确源码提交、Godot 4.7.2，输出和 Godot 用户目录留在 D 盘。D 盘证据根：`D:/Dev/Repos/_verification/game-i-architecture-decoupling-20261213/`。

| 验证 | 当前结果 | 原始证据 |
| --- | --- | --- |
| clean import + `frm-exploration` + `frm-world-flow` | PASS，3/3 用例含原生冷导入；探索 `414/0`，世界/存档流程 `311/0`。覆盖村庄/镇门禁、未知门、五类 staging/全量回滚、Host 更新保留、错误目标拒绝、忙碌输入拒绝、失败后重试、重复往返切换及 Save→Continue | `route-final-retained/summary.txt`；逐项日志 `route-final-retained/logs/` |
| Content Map 消费者及 identity | PASS，3/3 用例含冷导入；Content Map `23/0`，map identity `27/0` | `route-final-opening/summary.txt`；`logs/content-map.stdout.log`、`logs/content-map-identity.stdout.log` |
| 实际开篇村庄 → 青牛镇 | PASS，`76/0`；错误目标在 staging 前拒绝，实际 Transfer 到达青牛镇，正常 Pause Save 写入真实目标地图和抵达位置 | `opening-home-final/result.json`、`opening-home-final/frm-opening-home.stdout.log`、`opening-home-final/frm-opening-home.stderr.log` |

重跑入口：

```powershell
pwsh -NoProfile -Command "& 'D:/Dev/gr26/apps/rpg-godot/tools/test/run-regressions.ps1' -Suite Retained -GodotExe 'D:/Dev/Repos/_verification/g07-w1-gui-20261019/StandardGodot/Godot_v4.7.2-stable_win64_console.exe' -ProjectPath 'D:/Dev/gr26/apps/rpg-godot' -SourceCommit '7fe1569637211786e770b0e7273d8eaec565b0b0' -CaseNames @('frm-exploration','frm-world-flow') -EvidenceRoot 'D:/Dev/Repos/_verification/game-i-architecture-decoupling-20261213/route-final-retained' -OpeningArtRoot 'D:/Dev/Repos/_verification/pr144-program-review-20261102/art-fixture' -LegacyArtRoot 'D:/Dev/Repos/_verification/b01-3b560620-windows-20261028/extracted/internal_art'"

pwsh -NoProfile -Command "& 'D:/Dev/gr26/apps/rpg-godot/tools/test/run-regressions.ps1' -Suite Opening -GodotExe 'D:/Dev/Repos/_verification/g07-w1-gui-20261019/StandardGodot/Godot_v4.7.2-stable_win64_console.exe' -ProjectPath 'D:/Dev/gr26/apps/rpg-godot' -SourceCommit '7fe1569637211786e770b0e7273d8eaec565b0b0' -CaseNames @('content-map','content-map-identity') -EvidenceRoot 'D:/Dev/Repos/_verification/game-i-architecture-decoupling-20261213/route-final-opening' -OpeningArtRoot 'D:/Dev/Repos/_verification/pr144-program-review-20261102/art-fixture'"
```

开篇村庄 runner 使用 `route-final-opening/first-import-project`，Godot 环境变量 `APPDATA`、`LOCALAPPDATA`、`TEMP`、`TMP` 全设到 `opening-home-final/` 子目录；执行场景 `res://tests/prototypes/frm_opening_home_runner.tscn -- phase=single`，结果与退出码保存在 `opening-home-final/result.json`。

路线阶段已按其独立定向矩阵关闭；完整 All、Windows 解包包及整体验收独立复核仍待后续交接，目前没有将其标为通过。

此前迭代里的 runner 参数错误、解析失败和未初始化测试 flag 夹具均已纠正；其日志保留在证据根，不作为通过证据。

## Stage 2 实施与验证 · HUD 布局/刷新

- 实施提交：`37fac3eef31abed48fdad7dff36071a9f352e457`（`refactor: extract world HUD coordination`）。
- 新增/完善 `apps/rpg-godot/scripts/frm/reuse/frm_world_hud_coordinator.gd`：显式接收控件引用和显示状态，负责布局计算/应用、练习面板布局、HUD 与交互提示刷新、实时资源和练习面板显示；不查询 World、场景树或全局单例。
- `FRMWorldLevel` 继续拥有 UI 节点、viewport 信号生命周期与业务状态计算，并根据组件输出发出原有场景信号。未变更玩法、文案合同或存档格式。
- 定向验证：Godot 4.7.2 clean native import、`frm-world-flow`、`frm-exploration`、`frm-u4-world-flow`，4/4 PASS、退出码全部捕获为 0。用例含实际村镇地图 640×360 ↔ 1024×576 ↔ 640×360 尺寸往返、布局/状态边界、提示刷新和练习面板显隐；保留 U4 消费者回归。
- 原始证据摘要：`D:/Dev/Repos/_verification/game-i-stage2-hud-20261213/stage2-final-37fac3e/summary.txt`；原始日志在同目录 `logs/`，冷导入副本位于 `first-import-project/`。Summary 记录测试源码 HEAD 为上述精确实施提交、使用干净导入副本及原生无缓存首次导入。

## Stage 3 实施与验证 · 两组非 U4 触发

### 家庭对话 / 三叔

- 独立实施提交：`b4fba4f490dd84f1f593588c8a2eb822ae52fcd9`（`refactor: extract opening family progression`）。
- 新增 `apps/rpg-godot/scripts/frm/reuse/frm_opening_family_progress.gd`，仅拥有家庭对话及三叔相关 campaign progression 决策；World 保留 DialogueManager/balloon 生命周期、Host `story_beat_requested`、反馈及信号连接。
- 直接组件反例覆盖缺少收集前置、被打断/无关对话、三叔未开放、重复领取；正例覆盖完成、开启和 campaign `receive_data` 恢复。World 流程覆盖真实对话、Host 事件、Save→Continue 和跳过完成。
- 定向验证：native import、`frm-world-flow`、`frm-exploration` 3/3 PASS，退出码全部为 0；世界流程 323/0、探索 435/0。
- 原始证据：`D:/Dev/Repos/_verification/game-i-stage3-chapters-20261213/family-final-b4fba4f/summary.txt`，原始日志在同目录 `logs/`。

### 绿瓶

- 独立实施提交：`c7f43b3e68a3674ba6477c24df22f8bb32434d1e`（`refactor: extract peak bottle progression`）。
- 新增 `apps/rpg-godot/scripts/frm/reuse/frm_peak_bottle_progress.gd`，负责绿瓶发现门禁和一次性章节收据；World 继续按原顺序结算 HP、物品、经验、Host story beat 与提示。发现提交和章节完成分离，保留结算顺序。
- 正例/反例验证前置门禁、重复发现、存档收据；实际 World 流程覆盖原奖励、重复触发不重复奖励及 Save→Continue 后重放不重复结算。
- 定向验证：native import、`frm-world-flow`、`frm-exploration` 3/3 PASS，退出码全部为 0；世界流程 323/0、探索 441/0。
- 原始证据：`D:/Dev/Repos/_verification/game-i-stage3-chapters-20261213/stage3-final-c7f43b3/summary.txt`，原始日志在同目录 `logs/`。

## 推送状态与最终交接

- 上述三个阶段/触发组实施提交已推送到受控分支 `codex/game-i-governance-remediation-20261212`；推送后远端分支精确 SHA 与 `c7f43b3e68a3674ba6477c24df22f8bb32434d1e` 相同。
- PR #178 依赖基线为 `51549148509a0c9e492d482ac923734a2bff6dfd`（#177）；本记录补充后将再单独提交文档记录。PR 保持 Draft/Open、未合并。
- 未执行最终完整 Program Ready All、Windows 解包验证或整体验收独立复核；须由本次限定解耦工作交接后的授权验收完成。未运行中的游戏进程未触碰。
