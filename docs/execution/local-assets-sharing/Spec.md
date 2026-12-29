# 本地 Assets 共享系统 — Spec

工作包：[Spec](Spec.md) · [Plan](Plan.md) · [Implement](Implement.md) · [Documentation](Documentation.md) · [执行目录](../README.md)

- Owner 已授权完成本地共享系统。实际验收证据见 [Documentation](Documentation.md)。
- Owner：项目Owner；执行/集成Writer：本对话GAME-I；日期：2026-11-06。
- 方法：个人资产`software-engineering.execution-model`的execution-protocol与四模板；工程复用Skill和agent-reference-gate。个人库版本及实际证据见Documentation。
- 规范：[COMMON](../../agents/COMMON.md)、[GAME-I](../../agents/GAME-I.md)、[Git变更流程](../../../governance/change-workflow.md)。本包承接Owner最新本地共享决定，不授予新美术生产或艺术批准。

## 1. Goal与功能完成边界

建立可实际运行的Windows本地资源共享能力：上游以确定版本交付，接收岗位能查询、下载、校验并保全原件；获准运行资产能进入Godot，以Git/LFS精确检出；两个工作树可同时使用不同版本；在网络不可用、工作缓存丢失、主资产盘不可用时，仍能从明确的发布对象和第二磁盘快照恢复到指定版本，并实际出包运行。

“系统完成”以以上完整路径和故障恢复为准。创建目录、安装LFS、推送指针、复制一个缓存或编写本规划，均不足以声明`LOCAL_ASSET_SHARING_READY`。

## 2. 范围与职责

| 责任 | 权威与写区 | 边界 |
| --- | --- | --- |
| 上游WEB-ART/DOT | 自己的原件、加工配方、原Issue/PR/Manifest及批准依据 | 可直接交本地；DOT不是必经中间人；不转移艺术/产品决定 |
| 常驻接收对话 | `incoming/web-art`、`incoming/dot`与自己领取的`shared`新增版本目录 | 查询、下载副本、字节核验、整理；原件不覆盖；不写游戏仓库或自行集成 |
| 本包GAME-I Writer | 独立分支的四文档、`scripts/assets/`、受控LFS/Import规则、选定旧运行资产；完成验证后有界配置本repo | 只在明确技术范围接入，保持现有游戏行为；不接管接收岗位正在写的批次 |
| Git/本地LFS | Git保存文本与OID指针；发布库保存持久LFS对象；Godot Scene/Resource保存消费关系 | 工作缓存不是发布库，文件可读不等于批准，OID不是许可 |
| Owner/独立审查 | 产品与艺术批准、破坏性变更、新费用和发布；独立审查实际diff/证据；本范围工程合并按Owner条件授权 | 内部M0–M7是自主检查点，不逐段重复请示；独立PASS和必要检查通过后执行者可合并 |

工作区根：`D:/AI-Assets/ai-adult-game`。原件/候选与运行资源采用不同版本载体：shared通过原Handoff唯一索引定位版本、路径、真实SHA；运行资源通过Git/LFS OID与原生资源引用定位，不另造重复SHA总清单。执行回执可以包含Hash，但不是第二份资产权威目录。

## 3. Requirements

| ID | 必须满足的能力 | 主要归属 |
| --- | --- | --- |
| R01 实际入场 | 冻结真实main/候选、Writer、路径、Git common dir、过滤器/Hook/端点、缓存/发布/备份、设备与保护对象；区分已测、推断、未知 | M0 |
| R02 交付接收 | 交付含原任务、授权用途、AssetID/version、来源ID/真实路径、大小/SHA/规格、父资产、许可/年龄和审批；先落incoming，真实读取后原子发布shared新版本 | M1 |
| R03 并发与失败 | 同版本重入幂等；同ID/version异SHA拒绝；并发抢占、写入中断、损坏/缺文件、非法/越界路径、符号链接/重解析点逃逸、同名异字节有明确退出和保全 | M1 M6 |
| R04 发布与检出 | 复用Git LFS 3.3本地file适配器，发布库独立于工作缓存；push/fetch端点均只允许批准的本地库，无GitHub媒体上传或网络失败后的远端回退 | M2 |
| R05 Godot版本化 | LFS只收选定运行二进制；Scene/Resource/GDScript/`.import`保持文本；`.godot/`仍为缓存；指针OID/size与落地字节一致，导入配置随选定资产提交 | M3 |
| R06 多工作树 | 同common dir的两个受控工作树分别检出A/B，再回A；素材、Import与资源引用各自精确，不能共用可覆盖的工作文件或以全局配置切换互相干扰 | M4 |
| R07 离线可复现 | 用Git bundle/受控本地Git源和已发布LFS对象，在全新非共享Git目录、空缓存和网络受限条件恢复；指针残留、对象缺失/损坏必须失败 | M4 M6 |
| R08 第二存储 | 第二物理磁盘保存带完整性标记的版本快照：shared字节/原Handoff版本、所需LFS对象、精确Git refs/bundle、恢复入口及必要获准构建输入；可仅靠可用磁盘恢复，无主资产盘依赖 | M5 |
| R09 游戏验证 | 两处已有实际消费者验证同字节旧资产经LFS/Import恢复后仍正确；冷导入、受影响回归、同源Windows包/GUI与正常存档恢复保持，不借旧包PASS替代新包 | M3 M6 |
| R10 操作与治理 | 接收岗位/非作者从稳定入口完成另一份合法接收和离线恢复；独立Review；配置激活/回退可审；规范/开发/接收导航一致，批准状态独立 | M7 |

## 4. Done / 验收矩阵

| Done | 可观察出口 | 要求/里程碑 |
| --- | --- | --- |
| D01 | 有完整安全基线；Owner主checkout、未知PNG、四个原Mono进程保全；真实缓存路径与通知中的错误分开记录 | R01 / M0 |
| D02 | 至少WEB-ART直交与DOT直交两种技术输入实际Receive→Verify→Share；重入不覆盖，冲突/损坏/中断/并发与越界负例拒绝 | R02 R03 / M1 |
| D03 | 本地发布库能被空缓存独立clone真正取回至少两份对象；发布前缺对象、错误端点、错误Hash拒绝；所有媒体传输无HTTP/SSH外发 | R04 / M2 |
| D04 | 两个旧游戏消费者的资源以指针版本化；源字节不变，`.import`随选定资产提交；原生文本不进LFS，其他历史资产无批量脏改 | R05 R09 / M3 |
| D05 | A/B/A工作树矩阵通过，版本/字节/Import/资源引用相符；原Owner工作树不被checkout/reset/导入污染 | R06 / M4 |
| D06 | 全新空缓存副本在禁止网络且不读原工作缓存时，从指定发布库/本地Git源正确恢复；缺/坏对象失败，补回合法对象后恢复 | R07 / M4 |
| D07 | C与D为不同物理盘；在D整盘不可用的故障模型下，仅从C快照与C上已核工具，在新C路径恢复同refs、LFS/shared字节和重建输入；半成品/篡改拒绝。无D依赖的演练与实际拔盘分开记录，不停生产盘 | R08 / M5 |
| D08 | 最终源/输入/对象版本下冷导入、相关All、正常Save/真实退出/新进程Continue、Windows Debug出包/包内复验及两消费者可见检查通过；既有诊断与技术债不扩白名单 | R09 / M6 |
| D09 | 非作者从文档入口独立接收另一合法版本、校验并恢复；实际工具/退出/文件证据可审，作者演练不冒称独立操作者 | R10 / M7 |
| D10 | 四文档与稳定运行入口收敛；独立Review阻断关闭；repo级激活和配置恢复演练有记录；交付精确HEAD/可用入口/恢复说明，合并按条件授权，发行批准独立 | R10 / M7 |

全部Done必须有原始证据。无上游新正式素材时，用明确技术用途的获准旧资产复演R02–R09；真实Library/Drive新交付质量、商业发行及艺术验收保持NOT_VERIFIED，不伪造云端下载成功。

## 5. 约束与兼容

1. 工作分支从实时main开始，#171/#167代码不自动并入；若验证消费者需要候选能力，先核依赖，不能拼接不同HEAD的包/测试。main仍可独立使用既有旧消费者。
2. 不重写历史、不`git lfs migrate import`、不批量重新add所有媒体；选定两个旧运行文件的前向LFS提交不改变其原始字节。旧分支仍能使用历史普通Git blob。
3. 首期LFS范围为新`apps/rpg-godot/assets/runtime/`下允许的二进制扩展名，加两处经过核实的旧消费者文件精确路径；不把整个app或仓库所有PNG纳入规则。见Plan的迁移边界。
4. `shared`版本不可覆盖；发布对象不可修改/原地修补；不同工作树素材不是同一个可写链接。没有迁移/清理授权不删原件、LFS对象、备份或原传输试验。
5. 新工具只写显式允许根，处理路径大小写、空格、UNC/盘符、`..`与重解析点；所有递归复制/恢复先验证绝对目标包含关系。覆盖恢复仅在全新隔离目录完成。
6. GitHub只接收代码、合同和指针；媒体不得上传其默认LFS端点。用户/系统Git配置不改；repo common配置的有界激活必须快照、验证影响和可恢复，保留旧Hook与过滤器。
7. 单机本地file端点不是云服务、不是异机容灾；C盘独立磁盘备份也不是异地备份。禁止用“自建服务已上线”描述本地文件适配器。
8. 原件、许可证和年龄限制沿原合同；拒收/HOLD资产可独立保全，但不进入正式Godot消费。#168、#159及原暂停自动化不恢复。
9. 本地共享指同机对话/工作树间的受控文件消费，不默认开放SMB、远程端口、匿名链接或扩大NTFS访问权限；新访问主体仍需其明确授权。

## 6. 成本、性能和证据

- 免费复用已装Git/LFS/PowerShell/Godot，无新云付费、守护进程、数据库、Web后台或自定义LFS协议。
- M0测量可用空间、预计复制/打包字节和临时空间；不靠删旧文件腾空间，不把硬链接当第二份独立备份。不虚构吞吐/RTO/RPO预算：记录真实耗时/字节；本期RPO是“最后一份验证完成的快照”，每批可显式触发，不宣称已定时备份。
- 游戏性能与清理沿实际消费者既定预算；#171获批的Windows固定容量仅适用其相同负载，不向本包的新负载自动套用或增加预算。
- 每步保存源码/dirty、Git refs、输入与LFS OID/size、实际文件Hash、Import/配方、进程真实退出/超时、日志、网络排除条件及恢复前后摘要。仅marker不足以证明进程成功。
- 核心证据在隔离EvidenceRoot；公开PR不上传私有大图、个人Save、带凭据链接或机器访问密钥。

## 7. Reference Targets

| 参照 | 本包消费的职责 | 差异边界 |
| --- | --- | --- |
| [Git LFS 3.3 file适配器](https://github.com/git-lfs/git-lfs/blob/v3.3.0/docs/man/git-lfs-standalone-file.adoc)、[配置](https://github.com/git-lfs/git-lfs/blob/v3.3.0/docs/man/git-lfs-config.adoc) | 本地file端点、配置优先级、对象发布与检出；已有客户端原生能力 | 不另建HTTP服务；端点/对象库必须分开于缓存 |
| [Git worktree](https://git-scm.com/docs/git-worktree)、[bundle](https://git-scm.com/docs/git-bundle) | 共享common dir与独立工作目录；Git对象/refs的离线携带 | bundle不携带LFS对象或shared原件，备份必须另外包含它们 |
| [Godot Import](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/import_process.html)、[版本控制](https://docs.godotengine.org/en/stable/tutorials/best_practices/version_control_systems.html) | 原图/Import配置/缓存分离，原生场景资源与实际包消费 | 分批迁移Import与LFS范围，不全仓重新格式化/历史迁移 |
| 最新Owner [ASSETS-LOCAL协议](https://example.invalid/private-resource) | 本地共享、直交、真实字节与状态分离 | 旧双边频道仅作加工/历史交接，GitHub仍为正式Task/合同 |

## 8. 人工决定与Non-goals

范围内诊断、工具实现、隔离验证和修复自主推进。新费用/依赖或常驻服务、向外部披露私有媒体、覆盖/清理或历史重写、艺术/产品改变、他人Claim、备份盘不可用导致容灾边界改变、授权范围外的合并和发布，回到原权威决定。只暂停受影响路径。

Owner 2026-11-06进一步明确“再在本地创建一个常驻的review对话……review pass即可自行合并”。据此，本包及GAME-I已获授权工程任务可调用本地常驻独立Review；最终精确版本PASS、所需检查/仓库门禁通过且无未决依赖时，由GAME-I执行合并，不再重复索取Owner决定。上段合并门禁以此项持续条件授权执行，发布等其他边界不变；授权原话、实际对话ID与首轮审查记录见Documentation。

不做全资产迁移、全公司DAM、统一审批平台、素材生成或自动加工、云电脑/网络共享服务部署；不把资源接收对话变成后台无人值守自动化。规则/独立Review是既有流程，不增加逐阶段审批。
