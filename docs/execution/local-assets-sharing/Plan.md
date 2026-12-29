# 本地 Assets 共享系统 — Plan

工作包：[Spec](Spec.md) · [Plan](Plan.md) · [Implement](Implement.md) · [Documentation](Documentation.md) · [执行目录](../README.md)

- 目标按 [Spec](Spec.md) 冻结，实施状态和实际证据以 [Documentation](Documentation.md) 为准。
- 类型：brownfield配置/消费者迁移＋新增小型本地操作工具。一个受控分支/PR贯穿实现、修复和验收。

## 1. Current及缺口

| 当前事实（2026-11-06） | 目标与差距 |
| --- | --- |
| origin/main=d33f71443c1c3df1ea4e601ecd5d3601b24f7325；Owner本地main=04cdb851并有未知PNG | 不切Owner checkout；独立分支从远端main工作 |
| 四个incoming/shared目录存在且为空；接收对话首次核查下载0文件/0字节 | 尚无新正式批次；以合法旧文件做技术接收演练，不伪造上游实交 |
| Git LFS 3.3已装；common dir为`D:/Dev/Repos/ai-adult-game/.git`，缓存为其`lfs/objects` | 必须新增持久发布库；Slack中的`ai-adult-game.git`路径不代表现存真实库 |
| Endpoint还是GitHub，smudge含`--skip`；无根`.gitattributes` | 端点隔离、范围规则、显式hydrate和对象先发布门禁缺失 |
| Godot `.gitignore`忽略`*.import`，main跟踪的`.import`为0 | LFS运行资产对应Import尚未版本化，需有界例外规则 |
| 无本系统备份/恢复工具；C=Disk1、D=Disk0，NTFS | 可利用已有第二物理盘，需实际快照/恢复；不能只复制工作缓存 |
| #171 Ready候选冻结952，#167 Draft；#172美术治理Ready但未合并 | 不把候选当main；与Art合同写区分开，避免#172互相覆盖 |
| 隔离file适配器探针已将2个旧PNG发布到本地裸库，从空缓存clone取回且Hash一致 | 可选定原生file方案；这不是正式共享系统或恢复验收 |

数字、原始路径/命令与限定状态在Documentation维护；此表为规划快照，M0必须重核。

## 2. Target：责任与部署

```text
WEB-ART / DOT / 其他获授权来源
   ↓ 明确交付与真实原件
接收常驻对话 → incoming/<source>/<batch>/<attempt>
   ↓ 全字节核验 + 原Handoff版本/用途 + 并发锁/原子发布
shared/original/<asset>/<version>/  或 shared/processed/<asset>/<version>/
   ↓ GAME-I选择获准范围；复制为独立工作文件
Git commit = Scene/Resource/Import文本 + LFS指针
   ↓ git-lfs内建file传输（先持久对象，后Git引用）
D盘 lfs-store.git（持久发布对象，非工作缓存）
   ↓ A/B工作树或全新clone显式hydrate
Godot冷导入 → 回归 → Windows包与实际操作

shared + 所需LFS对象 + 原Handoff/refs/bundle + 快照完整性
   ↓ 有界复制、校验与完成标记
C盘版本快照 → 全新C盘隔离目录恢复（不依赖D盘）→ 再hydrate/导入
```

### 2.1 路径与持久性

| 位置 | 用途与生命周期 | 写权 |
| --- | --- | --- |
| `D:/AI-Assets/ai-adult-game/incoming/{web-art,dot}/` | 每批全新attempt；未完成/错误不冒充shared | 接收岗位按批次Claim |
| `D:/AI-Assets/ai-adult-game/shared/{original,processed}/<asset>/<version>/` | 版本不可覆盖；已校验文件，不直接当可写工作树素材 | 同版本一位Writer |
| `D:/AI-Assets/ai-adult-game/lfs-store.git` | 拟新增裸库，Git LFS内置file适配器持久对象端点 | 本系统发布工具；拒绝已有非空未归属目录 |
| `<git-common-dir>/lfs/objects` | Git LFS客户端共享缓存，可从发布库重建 | Git LFS管理；不能当发布/备份 |
| `C:/Users/LOCAL_USER/AI-Assets-Backup/ai-adult-game/<snapshot>/` | 拟新增第二物理盘版本快照，成功后才出现完成标记 | 备份工具；不mirror删除旧快照 |
| `C:/Users/LOCAL_USER/AI-Assets-Recovery/ai-adult-game/<run>/` | 主D盘不可用时的全新恢复目标与演练日志，独立于备份目录 | 本包Writer；只创建新run，不覆盖快照 |
| `D:/Dev/Repos/_verification/local-assets-sharing-20261106/<run>/` | 正常实施和原路径失效类演练的原始证据；不承载D盘失效演练的任何必要输入 | 本包Writer；不复用已有非空run |

第二盘不可用时保留既有数据，D07保持Pending；不把同盘第二目录或硬链接降格替代。快照是本机容灾，异地备份另议。

### 2.2 版本与状态合同

沿已有Art/Release Handoff读取`AssetID,version,source_id,filename,bytes,sha256,spec,derived_from,license,age/use,approval,task/owner_scope`。本地传输交付文件只是该权威记录的可验证投影，必须引用原版本/URL；不新增审核库。

接收岗位用已授权Library/Drive工具完成远端查询/下载并保留真实file ID与下载结果；Pool脚本从已下载的明确本地源接收，不能执行交付文本中的任意命令、凭据URL或自动安装下载器。AssetID/version采用可验证安全标识，拒绝Windows保留名、末尾点/空格、分隔符与大小写折叠冲突；原始中文文件名保存在合同并按LiteralPath处理，不靠静默改名覆盖冲突。

1. 下载先到同一incoming批次的临时文件，结束/关闭后验证全字节及大小/格式；预览、云请求ID和“下载已开始”不是文件。
2. Hash/许可/用途缺失则保留受控incoming并报HOLD，不能进入正式消费；候选研究接收必须明确研究用途，shared状态保持候选。
3. Share先锁`asset+version`，验证源与目标实路径均在批准根内；源不能是可逃逸链接。复制并核对目标字节后同卷原子发布，失败不出现完成版本。
4. 同版本同字节重入返回已验证现有版本；同版本异字节或文件集合变化拒绝。读者只能读完成版本，锁中断/陈旧锁先核Writer，不能随意删锁。
5. 运行资产选择正式或有明确范围的技术试装批准。其完整性权威为Git指针OID/size和实际字节；原许可/父源/批准仍在原合同。
6. 状态为ACK、BYTES_VERIFIED、SHARED、GODOT_LFS_COMMITTED、WINDOWS_VERIFIED、OWNER_ACCEPTED，互不推导。接收岗位本轮不发送Slack；在本地对话提供可审回执。

### 2.3 LFS端点、发布与Hook

复用Git LFS内建file adapter；拟定本机默认`file:///PRIVATE_LOCAL_PATH`。`.lfsconfig`提供无凭据本地默认，其他机器须先绑定自己的批准根；库不存在则明确失败，不回退GitHub。

M2先在完全隔离Git仓库实施并验证，M7才显式激活本项目common配置。检查`.lfsconfig`、repo/local、remote专用push/fetch配置、环境与命令覆盖后的**实际端点**，只允许批准的file路径；HTTP、SSH、其他盘/UNC未经批准均拒绝。配置优先级不能只看一个`lfs.url`。

发布顺序：检查指针集合/本地对象 → 实际LFS上传到本地发布库 → 从独立空缓存读回每个新OID并核对 → 更新本地备份的可恢复对象/精确候选ref → 再允许Git分支推送。上传完成与Git推送成功分开记录；对象缺失时不得只推指针。

保留当前skip-smudge，以`git lfs pull/checkout`显式完成准备；不改全局过滤器。官方repo级pre-push Hook可以接入，但先保全原Hook/`core.hooksPath`，不能覆盖他人脚本或通过`--no-verify`绕过。系统入口在Git操作前做端点/发布检查，普通Git LFS Hook仍按实际本地配置工作。最后恢复配置时逐键恢复原值/不存在状态，不覆盖整个common config。

### 2.4 Godot迁移最小边界

首期两处真实旧消费者候选为`entities/player/chara-hero.png`与`scenes/hud/heart.png`，M0核实当前场景确实引用；若实际消费路径不同，记录事实后选择同类已获准旧消费者，不能拿无消费者文件充数。仅这两个精确旧路径前向重新add为LFS指针，工作树像素字节不变。

新资源统一在`apps/rpg-godot/assets/runtime/`下按有限扩展名选择PNG/JPEG/WebP、OGG/WAV、字体等实际所需二进制；每种只在有真实输入时加入。禁止`assets/runtime/**`无扩展名地吞掉所有文本；`.tscn/.tres/.gd/.import/.json`不进LFS，SVG等可审文本保持普通Git。根`.gitattributes`不全仓规范化行尾。

Godot `.gitignore`为上述受控运行路径的`.import`增加精确白名单，保留其他旧忽略与`.godot/`缓存规则。只提交所选运行资产的Import配置，记录UID、导入参数与路径；不顺带纳入全工程新生成Import或私有`internal_art`。未迁移的历史媒体仍是普通Git，属于显式渐进边界，不声称已经全仓LFS化。

不改Host/Save/Canon、故事/交互逻辑、视口或美术。两种字节版本A/B只在隔离技术副本中检验，同一源码可有技术资源提交；正式消费者仍用获准旧字节，B不冒充Owner艺术批准。

### 2.5 备份与恢复

每次快照冻结输入：shared完成版本集合、原Handoff版本/存档文本、Git refs/实际bundle、该ref可达LFS OID集合、配方/Import和端点设置。另将恢复入口与模块保存到`restore-tools/`，绑定可核Hash；M0核定在C可用的Git/LFS/PowerShell及获准的最小Godot/导出工具链，必要时按Hash复制受控便携工具、模板和运行/验证输入，快照只引用C可用版本。核C盘同时容纳快照、恢复副本、导入/出包临时空间的容量。拷贝期间新批次可以到incoming，但不并入已冻结快照；source写入中/Hash变化则本快照失败。

快照先写`<snapshot>.partial`，记录所有成员Hash/字节和必要refs，重新读取第二盘文件后才原子改名/写完成标记。备份校验清单只是快照的完整性记录，不是第二素材索引。记录bundle校验与OID闭包，不把`git bundle`当LFS备份。无需管理员、计划任务或网络服务；不自动删除旧版本。

恢复要求新空目录；从已校验的C盘恢复入口启动，不需要原RepositoryRoot/AssetRoot。验证全部成员/完成标记后建立独立Git与C盘LFS库，先绑定实际C端点、关闭网络及缓存回退，再恢复精确ref、hydrate和逐字节/Import检查，最后用C可用工具导入及运行。旧`.lfsconfig`里的D默认端点不得参与恢复。

区分两种演练：原路径失效可在D的隔离副本验证；**D整盘不可用模型必须用全C闭包**：工作目录、恢复工具、Git/bundle/LFS/缓存、shared、旧验证输入、Godot/模板、用户根、日志与输出均在C，清除D来源环境变量/alternates，校验实际解析后的绝对路径并拒绝D作为输入/回退；结合子进程命令、端点与路径日志复核。只给恢复进程C数据，故障只注入隔离复制件，不物理断盘或删/改生产库。该演练证明不依赖D，明确不冒称实际拔盘。两种故障分别记结果；C盘同时失效/整机损毁不在本期容灾承诺。

## 3. 复用与成熟方案选择

| 候选 | 决定 | 证据/原因 |
| --- | --- | --- |
| Git LFS内建file适配器 | DIRECT_USE + CONFIGURE | v3.3原文与隔离双PNG空缓存probe均通过；不用自写服务/transfer协议 |
| Git worktree / bundle / native pointer | DIRECT_USE | 同库版本隔离和Git refs离线携带；补上LFS闭包与shared快照，不另造版本系统 |
| 已有PowerShell命令/Hash/原子文件操作 | COMPOSE | 小工具编排，统一退出/路径/证据，不建DAM/新runner平台 |
| 现有`run-regressions`、`run-program-ready`、包工具与Save | REPLAY_RECIPE | 复用现有游戏验收，不复制第二条Godot流水线；按实际源码重新运行 |
| 原Art合同/接收对话 | CONSUME | 来源/权利/审批各留原权威；接收岗位实操与系统集成分写区 |
| GitHub LFS、HTTP自建服务、云同步为唯一备份 | 不采用 | 费用/媒体外传边界；当前单机file路径已足够；将来异机访问另定 |

## 4. 迁移阶段

| 阶段 | 目标/主要受影响资产 | 兼容、验证和出口 | 回退/保全 |
| --- | --- | --- | --- |
| M0 基线 | 四文档、现存目录/配置、精确Git/消费者/工具、磁盘、旧进程与未知PNG | R01/D01；原始环境JSON、refs/Hash、现有游戏/包入口基线；核实old Art合法用途 | 只读盘点；不改root main/common配置 |
| M1 接收与shared | 拟新增Pool小工具/公共路径与证据函数；两种来源输入技术演练 | R02/R03 D02；真实复制/Hash/格式、幂等、冲突/并发/中断/越界/坏字节；接口对接接收岗位 | 全新批次/版本路径；不覆盖，失败保留incoming |
| M2 持久LFS | 拟新增本地LFS操作工具；隔离裸发布库/.lfsconfig/Hook | R04 D03；发布与独立空缓存pull、坏端点/缺对象失败；媒体网络0 | 仅隔离repo；实际主库尚未激活 |
| M3 Godot接线 | 受控`.gitattributes/.lfsconfig/.gitignore`；两旧消费者指针和对应Import | R05/R09 D04；同字节/UID/原生文本、冷导入/资源消费；source freeze后证据绑定 | 普通Git旧提交可复用；不全仓renormalize |
| M4 多树与离线 | 新受控A/B工作树、全新独立clone、空缓存 | R06/R07 D05/D06；A/B/A、无网络且原缓存不可见的fetch、缺/坏对象及修复 | 只隔离副本注入；不用真实库的删除/重命名来模拟失效 |
| M5 第二盘恢复 | 拟新增Backup工具、C盘完整快照、独立恢复根 | R08 D07；bundle+OID+shared一致、半成品/篡改拒绝、跨盘全恢复/重导入 | 不mirror删除；无完整标记不能替换旧可用快照 |
| M6 整条链/游戏 | 两批新技术版本→shared→LFS→工作树→快照→恢复→Godot/包/Windows | R02–R09 D08；完整相关回归、正常Save/Continue、两旧消费者可见；保留修复前失败 | 程序改动后重跑受影响链；不复用不同source旧包PASS |
| M7 交接与收敛 | 稳定运行文档/接收入口；非作者演练；repo激活/回退；本地独立Review/PR | R10 D09/D10；原规则vs计划vs实际diffvs证据一致；最终PASS与必要检查通过后按Owner条件授权合并 | 配置逐键回退、Hook原样恢复、原refs和Owner工作树保全 |

内部顺序M0→M1→M2→M3→M4→M5→M6→M7；代码/工具验证失败自主修复，不拆成八轮审批。接收岗位可以继续查询和在自己批次接收，不与本包测试/备份争抢同一版本写权。

## 5. 测试与验收矩阵

| 检查 | 正向 | 反向/恢复 | 证据 |
| --- | --- | --- | --- |
| V01接收 | WEB-ART/DOT各一份旧文件，Receive/Share与重入 | 缺/坏SHA、同版本异内容、重复文件名、两个Writer、中断、`..`/重解析点逃逸 | 实际输入/字节、锁/目录状态、退出码；D02 |
| V02发布 | 两对象本地publish→独立空缓存pull | push/fetch端点被更高优先级改成GitHub、缺对象/错误OID；不发生远程媒体传输 | 解析后的端点、进程命令/退出与对象读回；D03 |
| V03Godot | 两旧消费者原像素不变、Import参数/UID在Git | 未hydrate指针被启动前拒绝、遗漏Import/意外文本LFS拒绝；修复后通过 | pointer、blob、字节、Import、日志；D04 |
| V04版本 | 两工作树A/B/A；多个版本同时存在 | B或其缺对象不污染A；旧普通Git提交仍能工作 | refs/OID/文件Hash/资源引用，D05 |
| V05离线 | 本地Git/bundle+发布库，独立Git目录空缓存 | 无原缓存/无网络、缺对象/损坏失败；补回合法版本 | 传输配置/进程与排除源日志；D06 |
| V06容灾 | C盘快照→新C目录恢复refs/对象/shared/重建输入；原路径失效与全C无D依赖分别实测 | 模拟D整盘不可用、半成品、快照或对象单字节篡改、无效目标；旧快照仍可读 | 成员摘要、实际路径/端点/退出、独立恢复与导入；D07 |
| V07游戏 | 冷导入→All→Save writer退出→reader→Win包→包内case→可见Player/HUD | missingLFS在Godot前拒绝；原诊断单列不扩白名单 | 最终source/输入/包SHA、真实退出与GUI；D08 |
| V08交接 | 非作者制作另一版本并恢复，独立Review | 原入口不依赖作者口头说明，缺项修复后复演 | 操作者回执、Review finding/fix；D09/D10 |

不强制重跑无关内容的全部性能探索；若资产字节与行为不变，验证聚焦恢复正确性/运行回归。若实测发现加载成本改变，按原消费者预算做受影响采样，不上调上界。确切命令见Implement，拟新增入口执行前必须已存在且SelfTest/负例通过。

## 6. 配置/源码回退与STOP

规划阶段不改真实端点、过滤器、Hook、素材。实施回退优先回退当前分支的前向提交或在隔离副本重新checkout已冻结旧ref；不用`reset --hard`/`clean`碰Owner目录。激活失败先恢复本次修改的repo键/Hook，保留已发布对象和有效快照，重新验证其他worktree仍按原状态工作。

需改变file方案到HTTP/服务/跨机网络、迁移全部旧媒体、清理/覆盖资产、泄露/新增付费、艺术或产品变化、他人Claim冲突、C/D不再独立造成恢复承诺改变时按Spec止步受影响路径。普通工具/链接/导入失败走修复循环。

## 7. 最终知识落点

稳定入口为 [本地资源共享操作](../../development/local-assets.md) 和 [脚本入口](../../../scripts/assets/README.md)。接收岗位引用原 Handoff 字段，开发、制作与执行导航共用同一操作指南。Art 合同由原 Writer 按最新 Owner 决定对齐，差异交回原 PR。COMMON/GAME-I 保持职责入口，合并产生实质里程碑后更新 current-state。
