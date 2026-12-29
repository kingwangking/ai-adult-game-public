# 程序高质量工程收敛 — Plan

工作包导航：[Spec](Spec.md) · [Plan](Plan.md) · [Implement](Implement.md) · [Documentation](Documentation.md) · [执行目录](../README.md)

- Status: IMPLEMENTED / ACCEPTANCE COMPLETE — M0–M7及D01–D09的有界程序验收完成；Windows固定容量仅按Owner明确批准校准，原失败保留，见Documentation §8；合并/发布决定独立。
- 需求与验收：[Spec R01–R10 / D01–D09](Spec.md)。M0之后按本包持续实施，不以阶段绿灯停止。

## 1. Current Evidence

main `9f2be49f` 已接受六维治理目标；程序仍以 #161 的有界能力为正式基线。#167 的正常入口/媒体序列/多角色组合及显示、Save证据是未合并候选。两者不是同一交付版本。[当前差距表](Documentation.md#2-当前程序与目标差距)保留精确源码、已有消费者与未知。

核心问题可在当前旧资产上复现：home 文件/Hash/尺寸/atlas 常量和 town 独立来源校验，令同类替换仍需 L；World 同时承载地图目标装配、玩家配置、故事处理与 HUD，容易让新内容继续堆分支；工具虽已有预检、升级与复演，尚未完整消费这些旧素材绑定；真实制作成本/人类首次接入没有可比实证。已有源码/包/Save测试是可用资产，应补缺后再验证，不能另起流水线。

## 2. Target Solution 与所有权迁移

```text
获准内容/旧技术输入
  → Resource：素材来源 + SpriteFrames / 空间 + score / edition + batch
  → 现有工作台/CLI：类型、字节、依赖、空间、身份、兼容诊断
  → Scene局部组件：装配/显示/动作/清理
  → World共享机制：输入、碰撞、交互请求、世界返回
  → Host：权限、事实、一次结算 → Save：持久化
```

上图是依赖和数据流，展示组件不因此获得 Host 写权。

### 2.1 素材输入的最小设计

- 新增小型类型化来源 Resource（暂名 `FRMArtSource`）与场景局部绑定（暂名 `FRMActorArtBinding`）；最终名称可在同范围调整。来源记录相对路径/原生资源、Hash、尺寸、用途与版本；atlas与动画继续使用原生 SpriteFrames，不复制一份帧时间轴。
- 扩展/关联 `FRMOpeningMapSpace` 的表面/角色绑定。空间负责放置与显示尺寸，来源负责源尺寸/字节，动画负责帧切片；选一处权威持有 alpha/pivot，并校验相互引用。home/town 迁移同一版合同，旧 .tres 未新增字段时默认读受审旧 Resource，而非保留另一套来源常量。
- 统一加载仍调用现有 `FRMPrivateArtTrialLoader` / `frm_private_art_loader`；仅在真实共用步骤上提取 resolve/validate/bind，不把私有试验原件变成正式发行资产。town 目前 `res://local/...` 与 home 外部根不同，先记录两者用途/路径语义，迁移时显式适配，不全局重写 Loader 的所有 Stage 消费者。
- 换入新资源必须完整验证后替换；失败不留下半安装节点、不隐藏原 sprite。退出/切图/重装恢复原可见性与信号、释放纹理引用；保留旧开关禁用行为。

### 2.2 World 迁移边界

将 `FRMWorldLevel._build_village/_build_town` 中稳定的目标/arrival/route装配描述迁入地图所属的 Resource/Scene 或最小局部装配者，两处消费同一受限装配合同；World 的 `_register/_add_arrival/_add_route` 及既有受控动作实现保留权威。实例到动作的映射由程序白名单完成，不把任意方法名/Callable写进内容。

`frm_opening_home.gd` / `frm_opening_town.gd` 的特殊 HUD 与 art mount 通过现有覆盖/局部组件收敛；HUD只展示现有状态。共享 HUD 的全历史分支、CH后段玩法与Save重写不在本轮拆分范围。必要机制扩展首轮计K/L；**后续**三个同类单元不能再用这些借口修改脚本。旧地图身份、节点路径、Transfer名字、交互半径/顺序和故事回调逐项对照，保持类型地图的 `frm_map_content_*` 限制。

### 2.3 工具和持续验证

沿 `scripts/content/production_preflight.gd`、现有 batch、author-content 与编辑器 dock接入新 Resource；返回统一 resource_path/field/related_id/hint。依赖图能从一份来源找出 home/town/帧/绑定的影响；快照记录字节和版本而非只记录路径。

沿原脚本新增必要的定向 case 和最终包内 case，不另建 runner 平台。工具不存在时先实现并登记，文档中的拟新增入口不得标已可运行。重复校验提成同一 CLI；不自动安装全局 Git hooks，不改 Owner 环境。根目录尚无 GitHub Actions，**本包选择可复现本地自动化而不强制云CI**：私有输入和费用/凭据另有边界，不能把 local PASS 宣称为持续云触发。将来接 CI 复用同一入口，不创建第二套规则。

## 3. 成熟参考和复用选择

| 来源/模式 | 采用 | 有意差异 / 不采用 |
| --- | --- | --- |
| Godot官方 / CONFIGURE + COMPOSE | Resource序列化、场景拥有者接依赖、原生动画、源/缓存分离 | 不换Godot版本、不制造JSON DSL、全局服务定位器或另一编辑器 |
| Wesnoth 固定campaign / 内容单元 | 内容组织、局部机制扩展与受控登记分离 | 不复制WML/Lua或回合制设计 |
| CDDA 固定迁移文档 / VARIANT | 稳定ID、浅层变体、废弃引用与存档迁移显式 | 不用深层配置继承、不复制C++/JSON体系 |
| OpenRA固定manifest / 工具合同 | 可发现字段/默认值、依赖与打包单位、诊断一致 | 不移植RTS Trait架构或大型发布基础设施 |
| 本项目 #161 / DIRECT_USE | 批次、独立地图、Stage组合、clone/compare/snapshot、Save副本、性能仪器 | 其旧PASS只作历史对照；不复制一套类型级平台 |
| 本项目 #167 / 保留原实现 | 正常入口、显示媒体序列、PLAY-01组合、继承地点读取 | 未合并依赖明确标注；最终不能拼接旧92/31与新PASS |
| 私有加载/map-space/Frames / EXTRACT_MINIMAL | 真实home与town共同变化点最小提取；Stage加载者作为兼容回归 | 只有一个业务消费者的bundle不冒充两处复用；不先造通用资产包平台 |

一手版本/链接从[稳定标准 §6](../../development/program-engineering-quality.md#6-成熟实践对照与适配依据)进入，原实读记录在[初次评估](../game-i-engineering-quality/Documentation.md#4-成熟参考与复核)。这里声明参考适用范围，不声称本次重新运行或基准测量外部游戏。

## 4. 执行顺序与依赖

```text
M0 基线/输入/依赖与预算冻结
 → M1 来源合同 + home/town迁移
 → M2 地图内容装配职责迁移
 → M3 工作台/诊断/依赖/可重放制作
 → M4 版本/失败/清理与回退
 → M5 机制冻结后的三单元生产 + 独立交接
 → M6 最终同源全套/包/Windows/性能
 → M7 收敛、文档、独立Review与交付
```

一个连续 Campaign、一个实施分支/长期 PR；内部阶段不是逐项人工批准门。#167未决时 M1–M4 的通用工作可在 main基础继续；M5/M6最终候选按Spec依赖合同整合。不可因 formal art未到而暂停程序接口治理。

| 阶段 | 修改范围与具体产物 | 兼容/风险控制 | 必须取得的出口 |
| --- | --- | --- | --- |
| M0 | 本四文档状态；现有工具/输入清单；#161同条件基线；合法旧档/表现检查点副本；#167依赖清单 | 不在Owner checkout导入；不碰旧进程；冻结来源、设备与预算，记录当前FAIL | D01：能复演基线且差距有输入。基线失败先定位；可独立修复的工具继续 |
| M1 | `scripts/frm/reuse/`最小来源/绑定；`frm_opening_map_space.gd`；home/town与`resources/maps/frm/`旧绑定 | 老.tres默认、私有根、开关和真实图像/atlas一致；安装原子化 | D02：home/town+两版输入、缺/错来源/帧负例、移动与退出恢复，实际只改资源替换 |
| M2 | `frm_world_level.gd`触及的两张地图装配；新受限描述/局部组件；原home/town适配 | 不改Host/Save语义，不打开通用canonical白名单；精确节点/调用顺序对照 | D03：原消费者、泛型地图双向Transfer、目标/门禁/结果/Save回归；新增同机制内容不加World分支 |
| M3 | 现有`production_preflight`、author-content、dock、工具README和制作示例 | 单一校验实现；拒覆盖/非法路径/未知动作/版本；不自动注册主线 | D04：两类真实输入、图/快照/影响/错误定位、CLI/Inspector一致，冷预览能消费 |
| M4 | 现有`production_compatibility.gd`、case/fixture、局部解绑/清理修复 | 原档Hash不变；未知差异保守拒绝；新节点/音轨泄漏必须修复 | D05：下述V矩阵覆盖；20次新绑定循环；既有精确退出诊断定位及处置，不扩白名单 |
| M5 | 冻结机制后只在隔离content目录生产U1–U3；复用现有演练脚本，必要时补可重放参数 | 先记首次失败再修；如需修改机制，退回对应阶段重新冻结，先前生产样本不能冒充新机制样本 | D06/D07：三单元K=L=0、真实行为/成本；非作者一次独立接入和修复回执 |
| M6 | 同一最终源码/输入All、Save、四批预检及新素材批次、Windows包/包内case、GUI、成对采样 | 候选依赖明确；验证用资源/原图与发行内容区分；最终改程序后受影响证据重跑 | D08：完整同源链、原始样本、截图、真实退出、Continue，不混历史来源 |
| M7 | 四文档、生产入口/合同/工具/职责导航；原PR Review/Fix | 作者收敛与独立Review分开；剩余阻断不改写Done；Owner决定merge | D09：逐项可核验，给出合并顺序与回退、剩余外部艺术/真人品质未知 |

## 5. 生产样本、负例与兼容矩阵

**实际消费者**：home/town是来源/装配迁移的两个业务消费者，两个单元测试不能替代。再从既有类型地图/Stage模板制作如下技术单元，不挂正式主线、不扩Canon：

- U1：新 `frm_map_content_*` 地图A/B、双向Transfer、已有故事标记技术事件、图文/多角色Stage；替换表面来源与角色脚点配置。
- U2：沿相同模板另建地图C/D，调整锚点/碰撞和可选消息目标；新技术事件/edition；替换角色 SpriteFrames及已有动画轨道，正常/Skip都返回合法世界。
- U3：第三份不同地图/事件/组合，复用 #167 的视频→图文既有媒介组合或已支持的等价Stage组合；更换文本/声音引用和受审路由，静音/低动态/暂停恢复可用。

三者用不同内容输入，使用同一机制与工具。没有合法新图字节时用旧获准文件/其已有合法变体或测试夹具，记录具体来源；不生成未经授权艺术、不把同文件改名三次算三种机制证明。主动工时从实际操作记录；以三个可比单元决定是否能报前后效率，而非先承诺提升百分比。

| 验证ID | 正例/失败路径 | 主要证据 / 对应Done |
| --- | --- | --- |
| V01 来源与用途 | 正确文件/Hash/尺寸；缺文件/错Hash/尺寸；开关关闭；路径越界/绝对路径/错误用途 | 字段诊断、原sprite仍见、无半安装 / D02 D04 |
| V02 空间与帧 | 合法alpha/pivot/显示尺寸/atlas/动画；负数/NaN/越界/缺动画/帧资源与校验图片错配 | 消费者级失败、移动/遮挡/脚点截图 / D02 |
| V03 职责与身份 | home/town旧目标/arrival/回调顺序；A↔B合法新地图；非法canonical ID/未知动作拒绝 | 差异/引用扫描、Host/Save与世界回归 / D03 |
| V04 依赖与工具 | 两种来源/Frames被同一批次识别；单来源变更只影响真实消费者；损坏引用/重复ID/不支持schema | CLI与dock相同错误字段、旧文件Hash不变 / D04 |
| V05 内容升级 | 純素材替换；edition替换/Stage或cue移除重排；地图路径/arrival迁移；未知版本/缺映射 | 旧快照vs新批次、拒绝/重启/合法副本迁移结果、原档Hash / D05 |
| V06 生命周期 | 正常/Skip/取消/缺媒体/超时/场景退出；暂停恢复；20次绑定换入换出 | 输入/纹理引用/节点/音轨/信号恢复；无重复Host结果 / D05 D08 |
| V07 真实生产 | U1–U3冻结后制作；非作者从导航接入；首次错误修复后复验 | 编辑清单、核心及局部Hash、步骤/时间/返工/操作者 / D06 D07 |
| V08 最终交付 | 冷导入、All、Save跨进程、Win Debug导出、抽取包case、原生GUI、性能 | source/input/package/Save/GUI/exit一致 / D08 |

## 6. 验证选择和执行入口

精确参数见 [Implement C0–C6](Implement.md#3-命令与工具复用)。M1覆盖 opening-home、opening-town 和新来源case；当前home/town属FULL_ONLY，沿完整Opening执行，不能用CaseNames拆跑。新增独立来源case登记后可定向；M2加原world/身份/Host和迁移涉及的Retained路径；M3/M4检查类型内容/升级与负例；M5实际复演。最终M6跑All/整包，而非每次改资源都重跑全仓。

现有88/92等数量是历史快照，最终预期case名单按冻结源码枚举，记录实际新增、删除、FOCUSED与FULL_ONLY。writer/reader按原顺序同用户根运行，不能独跑reader造绿灯。最终Source/输入变动后影响分析决定重跑范围；包对应程序变了则重出包与相应GUI。

性能采用Spec既定上界及同负载方法，measure-production跑的是既有bound soak，不自动覆盖新绑定。M4另验新绑定循环，M6同时提供相同负载回归和新增负载记录。基线超界、诊断升级、缺退出码都保留失败并修复。

## 7. 回退、停止与规范更新

| 变化 | 隔离/恢复 | 何时退出旧路径 |
| --- | --- | --- |
| 来源/Frames/空间 | 切回受审旧Resource引用；非法输入保留共享sprite/灰盒 | 所有旧Scene/Resource默认读与两消费者/包验证通过后才删旧常量；不保留双来源真相 |
| World装配 | 按阶段可revert新提交，保留相同map/节点/动作合同 | 两消费者与历史依赖回归通过、无旧引用才移除旧装配；不长期双装配 |
| 内容/edition | 恢复旧引用和受审路由；不删除仍被存档引用的身份 | compare/升级矩阵和原档保护通过，不靠代码可revert承诺档案兼容 |
| 证据/环境 | 独立EvidenceRoot/UserDir；只关本轮自有且核对身份的进程 | 原失败证据保留，不删除他人目录/进程、不强推 |

STOP仅限：需要改变已认可产品/Host/Save契约、越权资产/费用/凭据、破坏性迁移、预算必须放宽、关键环境/输入不可获得且无合法替代、合理修复后仍无法验证。普通编译/测试/链接错误留在修复循环；只暂停依赖该决定的路径。

完成后更新 `docs/development/program-production.md` 的真实能力边界、`ProgramReadyIntegration.md` 的输入/失败/替换合同、`tools/content/README.md` 和 `tools/test/README.md` 的实际命令/consumer、必要的架构职责图，以及本四文档与执行索引。`GAME-I.md` 保持薄规范入口，`current-state.md` 仅在合并带来实质里程碑时更新。不复制实时 PR 状态到多处规范，不重写 #169 历史回执。
