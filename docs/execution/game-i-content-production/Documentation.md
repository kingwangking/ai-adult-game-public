# Documentation

状态：本轮内容生产闭环已实现并验证，待 PR 审阅；未合并、未发布。基线为 main 31c3b130 + #161 HEAD 941a71e8，本轮验证包含其上未提交实现，不能把基线 SHA 当作最终源码 Hash。旧捕图脚本的已有修改不属于本轮。

## 实际生产结果

用旧资产生成新技术事件 `frm_event_production_rehearsal`、独立地图 `frm_map_content_production_rehearsal`、新 score/Stage、两版 edition、播放路由和日记条目。实际运行地图目标→Host 请求→演出→暂停/恢复→返回→正常菜单只读回放→Save→新进程读档；Continue 地图名称也读取资源。演练的共享 `scripts/*.gd` 前后 Hash 无变化。

“零核心改动”限定为工具建好后的这次同机制内容接入；本轮建立能力本身修改了程序。人工仍须编写内容/布局、选择模板、审查与登记 Host 事件及路由。工具仅在隔离副本自动执行这两项明确登记，不扫描目录批准剧情；正式源中的原有 12 个 story event→flag 映射保持不变。

| 原接入摩擦 | 本轮复用能力 | 实际消费者 |
|---|---|---|
| Host 故事标记写死在分支 | 受审 story event Resource，Host 读取独立只读快照 | 原 12 事件 + 隔离技术事件 |
| Bridge 三张表及 home 特例，UI 另有一张表 | presentation registry：地图、Stage、edition、场景变体、回看元数据 | 原 12 路由 + 隔离新路由 |
| 舞台两份固定拍表 | NPSStageScore；文本/cue/构图/已有 visual/镜头/返回文案 | assessment、first-layer-recovery + 新技术 Stage |
| 新布局须改地图脚本 | 锚点资源；新地图 profile 配置 ID、旧表现源、碰撞、目标与 Transfer | 原 CH10 瓶子地图、独立 A/B 地图 + 演练地图 |
| Continue 新地点须加代码标题表 | 从 production PackedScene 根 map_profile 读取名称 | 新技术地图读档检查 |
| 手动复制、登记遗漏、无统一失败回执 | author-content + wrapper + rehearsal；重载验证、拒绝覆盖、来源/产物 Hash、独立用户目录、严格退出码与日志 | 9 个生成/预检步骤与跨进程实操 |

## 证据与范围

本机证据根 `D:/Dev/Repos/_verification/`，无私有素材入库：

- `game-i-content-all-20261104-run01`：All 71/71。覆盖早期本轮 Host/路由/score/瓶子地图实现；早于后续 generic map、UI journal 和 StartScreen 改动，不能称最终全量通过。
- `gv001-journal-routes-20261104-run2`：conductor、UI flow、accessibility 通过；run3：路由 71/0。score 25/0、原 CH6–9 Stage 92/0；瓶子地图合同 23/0。
- `game-i-content-rehearsal-20261104-run07`：9 步完成，journey 15/0、新进程 reader 3/0、核心脚本无变化。包含新地图 ID、菜单回看、真实保存及地图标题。最终 replay allowlist 修复后 run08 再次 PASS：15/0 + 3/0、核心脚本无变化。
- `game-i-content-final-20261104-run01` 中 UI、路由、identity、score 通过；scanner 失败后修复并定向复验 391/0（gv001-content-map-id-20261104-c-exploration-run03/runner.log）。run02 的冷导入及 identity 回归均 PASS。按变更范围组合验证，未重复宣称最终 All 73/73。
- `gv001-content-map-id-20261104-c-identity-final03/runner.log`：27/0；真实输入移动/E，A↔B 双向 Transfer 与 arrival、两张地图 Save/重载、错误地图事件拒绝、不改变 Canon；包含新命名空间与跨地图回看过滤。
- `game-i-content-negative-20261104/results.json`：6 种输入按预期拒绝，包括重用 Host ID、未批准事件、覆盖文件、路径越界、score/event 不一致、无效参数。
- `game-i-content-native-final-20261104`：run07 隔离源码项目原生窗口，E 进入新 Stage、Esc 暂停、恢复/结束、回到新地图并向右移动，5 张截图和 outcome.json。核对 PID/启动时间/窗口后正常关闭新进程 63780；未操作受保护旧进程。不是导出包或完整自然试玩。

回归矩阵已登记 `presentation-routes`、`performance-score`、`content-map`、`content-map-identity`。中途失败证据保留：作者工具最初的类型/启动顺序问题、严格退出诊断误匹配、地图实际碰撞挡路，以及 final-run01 的 scanner 换行解析错误均被捕获并修复，不能从验证记录删除失败或把该次 suite 写成 PASS。

独立审查关闭两项发现：新地图不得冒用 canonical map ID（仅 `frm_map_content_*`）；回看只显示当前地图匹配的已批准路由。最后源码复核无新增阻断。原有成对 2 ObjectDB / 1 Resource 退出诊断单独记录；不容忍额外 ERROR，不声称长期无泄漏。

## 类型级能力与尚需程序的位置

当前形成 **2D 探索/交互 RPG + 离线多模态分段演出** 的可运行生产骨架：世界/Host/存档、内容合同、可复用消费者、生产命令和验证回执已贯通。新同机制内容可以主要通过 Resource/Scene 接入。

尚不能宣称成熟的完整类型引擎：generic map 当前验证消费者均为内部技术内容，固定世界尺寸与旧地图表现源；角色组合、新战斗/任务结算、新地形、新镜头机制仍需有界局部扩展。profile 要求非空来源，样本标注 NOT CANON；批准由项目治理负责，不要求未来正式内容也伪标为技术样本。原 FRMWorldLevel 仍集中旧剧情分支，不能一次无需求抽空；没有可视编排编辑器、多批正式内容吞吐、新成员独立操作成本或最终性能数据。上游新编排/艺术应沿既有合同替换，再按实际批次验证；本轮不制作新艺术、不进行 OPEN-C、不批准新 Canon。

下一真实内容批次继续记录：哪些只改资源、哪些必须新增机制、接入人工步骤、返工与实际用时；只有已有多个消费者的机制才进一步抽取。使用入口：[内容工作台](../../../apps/rpg-godot/tools/content/README.md)、[程序生产入口](../../development/program-production.md)。
