# 本地 Assets 共享系统 — Documentation / 事实与证据

## 实施回执

Owner 已启动完整搭建目标。实现基线为已合并 #173 的 `aa44386eea41ec0c748ef110e957064becbcd2a3`。实现分支 `codex/local-assets-sharing-implementation-20261106` 使用较短的独立路径 `D:/Dev/la-impl`。第一次在长路径创建工作树时 Git 无法完成索引检出，改用短路径后成功。下方原规划与审查回执保留为历史证据。

- M0 记录见 `D:/Dev/Repos/_verification/local-assets-sharing-20261106/m0/baseline.json`。记录了真实 refs、Git common dir、原 checkout 与未知 PNG 哈希、四个原进程、工具、缓存、目录、磁盘容量及两个原资产哈希。C 与 D 为不同物理盘。现有 Program Ready 和回归入口的两项 SelfTest 通过。
- M1 技术夹具已分别走 WEB-ART 与 DOT 接收、校验和发布。初轮 `test-pool-01/summary.json` 12/12，包括重复、同版本冲突、坏哈希、越界、活动锁及重解析点。更完整的末轮矩阵继续验证。真实上游交付仍由接收岗位按原合同处理。
- M2 本地 Git LFS 发布库与空缓存读取通过。`m2-01/Publish` 保存第一次读回失败，命令级 `lfs.storage` 也影响 file 适配器。改用独立 Git 目录后，`Publish-02` 与 `Hydrate-02` 校验两对象成功。`test-lfs-01/summary.json` 8/8，覆盖错误端点、对象缺失、损坏及补回。
- M3 `m3-import-01.log` 冷导入实际退出 0，产生两份选定纹理配置。原退出诊断保留。其余编辑器生成文件已保存到 `m3-generated`。暂存区两条指针及工作文件原哈希见 `m3-pointers.json`。后续恢复副本还需完成真实消费和整包验证。
- M4/M5 进入实际多工作树和恢复验收。第一次隔离快照已创建。恢复拒绝了 D 盘的 Git 工具，失败回执在 `C:/la-recovery-evidence-20261106/result.json`。已实现从快照加载已验证的 C 盘 Git 工具链，并隔离 Git 配置、对象来源及文件协议。
- M4 已用实际提交 `443dd281ffe9031c7ff6a07cf948668fba3aff38` 通过 A/B/A。证据 `D:/la-wt-01/worktree-matrix.json` 记录同一 Git common dir、两个 HUD 纹理与 Import 哈希、原生场景引用及 B 切回 A。B 是隔离技术验证版本。
- 接收矩阵补跑 `test-pool-02/summary.json` 13/13，增加失败暂存后重试。真实发布库和两对象读回见 `production-store-init/result.json` 与 `production-publish-01/result.json`，传输端点为受控本地 file 路径。C 盘完整工具及验证输入已备齐，核对了 18 项非 Git 文件，清单见 `C:/la-runtime-inputs-01/preparation.json`。
- 首个完整快照 `runtime-137110ea` 已封存。其恢复入口在 C 盘找到 Git 和 LFS，但 Git 检出以 128 退出。当前 PowerShell/.NET 会将传入的空值转成空字符串，导致空的 `GIT_WORK_TREE` 仍被 Git 解释为路径。修复后的入口在子进程环境中删除继承的 Git 变量，并将临时目录绑定到 C 盘。原快照和失败回执保留，修复后的版本另行封存和复验。
- 冻结 `9280e10d4b496260ea363e4ffa4fbaaa7062165c` 的实际发布见 `full-publish-02/result.json`。指针推送回执 `github-ref-push-01.json` 及日志记录 GitHub ref 推送退出 0、本机 LFS 端点和 LFS 传输 0 B。实施交付见 [PR #174](https://github.com/kingwangking/ai-adult-game/pull/174)。
- `full-snapshot-02/result.json` 记录 C 盘快照 `runtime-9280e10d` 封存 6,135 个文件、1,284,646,049 B，包含恢复工具、Git/LFS、Godot、导出模板、音视频工具及已授权旧输入。`C:/la-runtime-restore-log-02/result.json` 记录同一提交和两个对象从快照恢复，恢复仓库、共享池及输入均在 C 盘。`snapshot-negative-summary.json` 记录未封存和单字节篡改两种失败。D 盘保持在线，演练按全 C 输入与输出隔离。
- 在恢复工作目录首次调用整包入口时，预检拒绝 detached HEAD，回执在 `C:/la-program-ready-02/program-ready-result.json`。将恢复仓库切至已有 `recovery` 分支后核对 HEAD 仍为原提交，再开始同源整包复验。操作指南和实施配方已补上这一前置步骤。
- 本库配置回退先用隔离 Git 仓库实测，`config-rehearsal-01/result.json` 记录逐键前后值、有效本机端点、四个 Hook 哈希和精确回退。`config-activation-preflight-01/result.json` 核对本库配置和受保护现场。正式激活走 M7。
- 非作者首轮接收与恢复见 `D:/Dev/Repos/_verification/local-review/d09/9280e10d4b496260ea363e4ffa4fbaaa7062165c/round-01/D09-Review.md`。接收合同的 `spec.format` 首次误填 `.png`；首个合法隔离 file 配置的快照恢复也失败。第二份使用正式默认端点与隔离本地覆盖的夹具全 C 恢复通过，原发现仍成立。`d180c0b6d140926defea5d490bcec699477549b1` 补齐示例，封存时核验所选提交的来源端点，恢复保持原跟踪配置、实际走 C 盘端点。已发出新精确提交的独立复演请求。
- 复核游戏现有工具时发现冻结源码、冷导入回归和 Windows Debug 打包会排除所有 `.import`。现统一复用候选源码工具保留受控 PNG 的导入设置，纳入清单哈希，并在 Godot 前拒绝残留指针或缺配置。现有候选源码测试扩为 4 项且全部通过，Program Ready 和回归入口 SelfTest 均通过。受影响的真实游戏流水线仍需同源重跑。
- 非作者第二轮确认隔离快照已能恢复，但恢复后的普通 Verify 仍拒绝隔离来源端点。`1ff57c465a384ed285af8954a23106cbd2a7c88a` 将经封存的来源身份限定在恢复提交上，第三轮独立复演通过。生产快照 `runtime-1ff57c46` 从 C 盘完成恢复及普通 Verify。回执见 `C:/la-runtime-restore-log-05/result.json`、`C:/la-runtime-restore-verify-05/result.json` 与 `D:/la-recovery-test-04/summary.json`，后者 17/17。
- 整链隔离演练在有 Git alternates 的生产者上发现 `clone --shared` 会暴露 LFS 引用缓存，并可能使 LFS 对象扫描失败。失败保存在 `D:/la-e2e-05/publish/result.json`。`49609550e8cd182fb565ff10bbe3c0584d87c83e` 用全新 Git 目录从本机只取目标提交，并拒绝任何外部 LFS 缓存引用。
- `C:/la-program-gui-04/consumer-import-receipt.json` 记录两份检出和冻结 `.import` 的实际哈希。Godot 冷导入后仅将 CRLF 转成 LF。`00-consumers.png` 记录恢复源码 `9675a503ef54c1489496bfc966c9c8fca332fd92` 的现有 `playground_02` 关卡真实显示玩家与心形 HUD。该进程正常退出 0，保留与原基线相同的两项 Godot 关闭诊断。两处视觉消费通过 Windows 上的恢复 Godot 工程核对，导出模板禁用命令行场景覆盖。

### 实施验收汇总

实施证据根为 `D:/Dev/Repos/_verification/local-assets-sharing-20261106`。最新工具冻结为 `49609550e8cd182fb565ff10bbe3c0584d87c83e`，运行验收冻结为 `9675a503ef54c1489496bfc966c9c8fca332fd92`。两者的 Godot 工程树、LFS 属性与跟踪端点完全一致，工具增量只影响资源恢复和 LFS 读回。最终审查与合并结果以 [PR #174](https://github.com/kingwangking/ai-adult-game/pull/174) 上绑定精确提交的记录为准。

| 验收 | 状态 | 原始证据 |
| --- | --- | --- |
| D01 现场 | PASS | `m0/baseline.json` 记录初始磁盘、refs、缓存、工作树、未知 PNG 和四个原进程。激活回执逐项复核。 |
| D02 接收 | PASS | `test-pool-02/summary.json` 13/13。`D:/la-e2e-06/result.json` 同一冻结下复演 WEB-ART 与 DOT 的技术输入，接收、共享、读取和恢复字节一致。 |
| D03 发布 | PASS | `D:/la-e2e-06/publish/result.json` 从无引用目录的空 LFS 缓存读回两对象。`D:/la-recovery-test-05/summary.json` 覆盖错误端点、缺工作缓存、坏字节。GitHub 保存源码和指针，LFS 媒体留在本机端点。 |
| D04 Godot 版本化 | PASS | `runtime-import-contract-04.json` 检查 593 个原生文本文件和两个 LFS 指针。`C:/la-program-gui-04/consumer-import-receipt.json` 记录导入配置保留。候选源码测试 4/4，包括缺配置和未 hydrate。 |
| D05 工作树 | PASS | `D:/la-wt-01/worktree-matrix.json` 保存 A/B/A 的提交、对象、Import 哈希和原生 HUD 引用。两个旧消费者的资产与导入文件在后续提交中未改变。 |
| D06 独立检出 | PASS | `D:/la-recovery-test-05/summary.json` 17/17，包括新 Git 目录、空缓存、缺对象、损坏和补回。独立增量复核确认读回没有 Git alternates 或 LFS 引用目录。 |
| D07 独立盘恢复 | PASS | 完整运行快照 `full-snapshot-04/result.json` 及 `C:/la-runtime-restore-log-04/result.json`。`D:/la-e2e-06/result.json` 以最新工具核对 C 盘恢复的两份 shared 交付、LFS 对象和 Git 提交。半成品和篡改拒绝。 |
| D08 游戏 | PASS | `C:/la-program-driver-04/result.json` 原生退出 0。冷导入、All 88/88、正常存档与新进程、Windows Debug 出包、包内 27/27、两个消费者实际可见及实机 Save/Continue 全部通过。 |
| D09 独立操作 | PASS | `D:/Dev/Repos/_verification/local-review/d09/1ff57c465a384ed285af8954a23106cbd2a7c88a/round-03/D09-Review.md` 通过新版本接收、独立 C 盘恢复及恢复后常规 Verify。`D:/Dev/Repos/_verification/local-review/d09/49609550e8cd182fb565ff10bbe3c0584d87c83e/incremental-01/D09-Incremental-Review.md` 复核读回增量。 |
| D10 激活与签收 | 激活 PASS，最终 Review 及合并见 PR | `config-rehearsal-01/result.json` 验证回退，`config-activation-01/result.json` 核对 14 个工作树的 HEAD、工作区状态及有效端点，四个原 Hook 内容一致，受保护 PNG 和进程身份保持一致。`config-activation-verify-01/result.json` 在真实端点再次通过。 |

Windows ZIP SHA-256 为 `9C26D2B39F5F32BDCF886B84DCCEBA503E908B140F1DEDBFB93B9FC7CAC8C846`，路径为 `C:/la-program-ready-04/windows-debug-candidate/GV001-Program-Ready-Internal-Candidate.zip`。实机回执 `C:/la-program-gui-04/journey-result.json` 记录两次启动的 PID、退出码、截图与存档哈希。保存、退出、新进程继续后再保存的文件字节完全一致。可见消费者用同源恢复工程的已有技术关卡验证。产品、正式艺术和发布审批走各自出口。

实际部署沿用本机 Git LFS file 适配器、Git bundle 与 Godot 原生导入。适用范围是单台 Windows 工作站和独立物理盘，恢复演练全程只用 C 盘工具和输入，D 盘保持在线。稳定入口见 [本地资源共享操作](../../development/local-assets.md) 和 [脚本入口](../../../scripts/assets/README.md)。

工作包：[Spec](Spec.md) · [Plan](Plan.md) · [Implement](Implement.md) · [Documentation](Documentation.md) · [执行目录](../README.md)

## 规划阶段历史

- Status: PLANNING COMPLETE / IMPLEMENTATION NOT STARTED。
- 日期：2026-11-06；Writer：本对话GAME-I。
- 当前：详细规划；最后已证：实际环境查询与隔离file适配器能力探针，不是M0–M7整体验收。
- 分支：`codex/local-assets-sharing-spec-20261106`；工作树`D:/Dev/Repos/_campaign-worktrees/ai-game/local-assets-sharing`；base=`d33f71443c1c3df1ea4e601ecd5d3601b24f7325`；交付[PR #173](https://github.com/kingwangking/ai-adult-game/pull/173)，初始规划提交8f0c62d5d4db795628426d5e440e0c68cc9ce90b。
- 规划证据根：`D:/Dev/Repos/_verification/local-assets-sharing-planning-20261106`。实施另用新run，不覆盖本根既有结果。

## 1. Owner目标与个人资产适用

Owner要求继续完成整个本地assets共享系统搭建，先按个人知识库Spec规范形成详细执行规划。沿个人库AGENTS→ASSETS→`projects/ai-adult-game.yaml`的软件项目绑定，选择`software-engineering.execution-model`的execution-protocol与四模板、functional-campaign、agent-reference-gate及personal-environment。个人库当前HEAD=`d313f7825f2e785ed2fa33a9773ebe76e0ba39a8`；这些跨项目方法不替代本项目批准/Claim。

本包恰好四个控制文档；Spec冻结目标/Done，Plan负责Current→Target/迁移，Implement为命令与修复Runbook，本文件存实际事实。没有添加第二套任务数据库或素材总台账。项目engineering-reuse Skill v1.0.0用于复用Git/LFS/Godot/现有验收工具，未新建HTTP服务或引擎平台。

## 2. 规划时已核事实

| 事项 | 实测/来源 | 结论与限制 |
| --- | --- | --- |
| Git版本面 | fetch origin/main=d33f7144；Owner checkout仍04cdb851；有根未跟踪`GCH-OPEN-01-B1-yard-house-candidate-a-ART-PROVISIONAL.png` | 未切Owner分支，未知PNG保全；本包另建工作树 |
| 当前程序候选 | #171交付652ac107、程序冻结952；#167原候选e2617a5a；均不自动成为main | 本规划从main开始；后续实时重核，不复用候选包作为新系统证据 |
| Art治理候选 | GitHub #172 Open/Ready、未合并，HEAD4940db6b6646821b35e526a0f82399a12c0ee522 | Art目录Writer仍在原PR；不覆盖ASSET-HANDOFF或.gitignore的他人修改 |
| 最新传输方式 | [ASSETS-LOCAL 2026-11-06 03:08](https://example.invalid/private-resource)；旧两频道03:09已引用新路由 | 本地共享为中心；WEB-ART/DOT可直交；#168 HOLD不变 |
| 共享目录 | incoming/web-art、incoming/dot、shared/original、shared/processed均存在，文件数0 | 只是目录准备，不是共享链路已验证 |
| 常驻接收岗位 | 对话`01a1ad23-b937-7fb3-b8b0-4c0294498bc2`，标题“GAME-I｜上游资源接收与整理”；首次执行已完成 | 查询协议、旧渠道与Drive，无新可接收批次，下载0文件/0字节；未改仓库和资产池 |
| LFS | git-lfs/3.3.0；Endpoint=https://github.com/kingwangking/ai-adult-game.git/info/lfs；smudge含--skip | 未配置本地持久发布端点，不宣称已经离线可用 |
| common/cache | Owner与quality-convergence工作树均指向`D:/Dev/Repos/ai-adult-game/.git`；LocalMediaDir为其`lfs/objects` | Slack描述的`D:/Dev/Repos/ai-adult-game.git`不是实测路径；发布库另建 |
| Godot版本控制 | main根无.gitattributes/.lfsconfig；app .gitignore忽略*.import；跟踪.import=0 | 存在运行资产/Import版本缺口；采取精确路径渐进迁移 |
| 磁盘 | C=Disk1/Partition3，NTFS，空闲118416580608B；D=Disk0/Partition2，NTFS，空闲427265335296B | 查询时可作为跨物理盘第二存储；容量/设备变化须M0重核 |
| Hook | 查询core.hooksPath未设置；主.git/hooks无非sample文件 | 新Hook仍需实施时再核，不据此覆盖后来出现的Hook |

## 3. 成熟方案能力探针（不是系统完成）

先查Git LFS v3.3.0官方file适配器与配置原文；该客户端已内建file URL传输。用既有项目`icon.png`和HUD `heart.png`做隔离技术探针：producer、Git裸远端、LFS裸发布库、consumer均在规划EvidenceRoot的`file-adapter-01`，未写真实共享池/项目common配置。

`probe-local-lfs.ps1`通过独立`pwsh -NoProfile -File`执行，真实退出0。实际Git/LFS各条命令的退出码与日志保存在`file-adapter-01/result.json`及git-00…日志：producer commit→push本地file对象→全新`--no-local --no-checkout`clone→空LFS缓存→显式pull→fsck；发布库有2个对象，取回字节Hash一致。

| 旧技术输入 | bytes | SHA256 |
| --- | ---: | --- |
| icon.png | 24436 | 66B9CD36875B8CFFC5E43E20C6F9662FECD401B769EAF968020C06B4F98A9D2B |
| heart.png | 5748 | B372B2820F479B490BCC5296756A9ECB3F57F7D5A9482C95DCB0D5654E2CA68E |

这是`PASS_ISOLATED_FILE_ADAPTER_PROBE_ONLY`，仅证明当前客户端的本地传输可用。没有验收真实shared接收、并发/坏输入、Godot实际消费者、A/B工作树、第二盘备份、恢复或Windows包；不把两份文件计成两个真实生产消费者。后续M2/M3仍需完整实施和验证。

## 4. 规划签收时的 Milestone / Done 状态

| 阶段 | 当前真实状态 | 证据/下一出口 |
| --- | --- | --- |
| 规划 | 四文档与导航完成；链接、PowerShell配方/接口、diff检查通过 | 本四文档、environment.json、probe、navigation.json、runbook.json |
| M0 | NOT_STARTED（仅完成部分规划前置调查） | 冻结完整安全/输入/游戏基线，D01 |
| M1 | NOT_STARTED | 两来源接收/并发/失败/版本整理，D02 |
| M2 | NOT_STARTED（隔离能力probe不能替代） | 持久库/发布/空缓存/端点负例，D03 |
| M3 | NOT_STARTED | 两实际旧消费者LFS与Import，D04 |
| M4 | NOT_STARTED | 多树A/B/A与离线空缓存，D05/D06 |
| M5 | NOT_STARTED | 第二物理盘完整快照/故障/恢复，D07 |
| M6 | NOT_STARTED | 最终同源整链/回归/包/Windows，D08 |
| M7 | NOT_STARTED | 非作者、独立Review、可逆激活/规范收敛，D09/D10 |

D01–D10全部Pending。不得把完成执行规划写成系统READY，或把未来可执行命令写成现有工具。

## 5. 规划决定与Reference Gate

| 类别 | 结论 |
| --- | --- |
| Matched | Git LFS原生file对象发布与指针；Git原生worktree/bundle；Godot导入配置/缓存分离；真实字节与Owner批准分离 |
| Intentional Deviation | 单机file发布库代替HTTP服务；旧媒体精确路径前向迁移，不做全仓历史重写；第二盘快照非异地备份；skip-smudge配显式hydrate |
| Unexplained Deviation | 规划未发现必须另建协议/服务的理由；真实Windows路径优先级、并发/故障和实际恢复尚需实施验证，保持Pending，不据probe假报通过 |
| Missing Fundamental | 计划已覆盖接收、身份/授权、对象持久发布、Import、版本隔离、离线检出、跨盘恢复、真实消费、失败回退和独立操作；实现证据目前缺失，按Done补齐 |

官方参考的适用范围为基础设施/版本化能力，不把Git/LFS提升成游戏逻辑/审批权威。最终还要用实际实现重复Reference Gate。无量化效率或恢复耗时结论；后续记录真实数值，不编造预算。

## 6. 验证与安全回执

- Build/游戏：本轮未改程序、未启动Godot/导出/玩家验证，NOT_RUN。
- 工具实现：本轮未添加scripts/assets、.gitattributes/.lfsconfig或真实备份；所有拟新增接口标PLANNED。
- 当前探针：隔离Git/LFS传输实际退出0、2文件Hash匹配；没有项目媒体上传GitHub。
- Docs/Links/命令与diff：11份Markdown、188条本地链接、7个片段、7个入口与16条四文档互链通过；5个PowerShell代码块解析通过，2处现有脚本调用核实际参数、5处拟新增调用核PLANNED接口，零失败。检查配方/结果为规划EvidenceRoot的check-navigation.cjs/navigation.json、check-runbook.ps1/runbook.json；是本次审查配方，不是已安装的系统工具。首次导航发现程序生产入口没有到新包的路线，补薄链接后复查通过。
- 安全：无秘密/带凭据URL入档；Owner未知PNG、其他工作树、旧进程/暂停任务保持原状。本轮未发Slack消息、未新建自动化、未向接收对话派发额外写入任务；新增常驻Review按下述Owner明确授权建立。

原始环境另存environment.json，包含精确base/common/cache、四个保护进程的PID/创建时间/路径、卷/物理盘和四目录实况。file-adapter-01/result.json的SHA256为`FB672571F0818E093720E3FF263D421F3E5ABE3AC3DE9C364F99D69144ECCC96`；17条Git/LFS命令均实际退出0；两处实际消费者在main的player.tscn/player_hud.tscn中确实引用对应旧PNG。源码、真实端点/Hook配置、shared目录未改。

初始规划8f0c62d5与#171精确HEAD652ac107的`git merge-tree --write-tree`退出0，无冲突，预合并tree为956a2c4e2edd63378eb9a761bb7f8db11ed5e2c3；仅验证本轮薄导航不会直接冲突，没有将候选代码整合进本工作树。最终文档回执提交后仍需以真实PR HEAD/base为准。

## 7. Independent Review与Handoff

Owner 2026-11-06原话：“再在本地创建一个常驻的review对话，这样可以自动调用而维持长时间执行，不再因为依赖web-review而暂停，review pass即可自行合并。”这是本包及GAME-I已获授权工程任务的持续条件调用/合并授权，不扩大产品、美术、费用、破坏性动作或发布权限。共同原则留COMMON/change-workflow；岗位规则留GAME-I及新增LOCAL-REVIEW，根AGENTS/角色导航只加入口。

已创建本地常驻对话“LOCAL-REVIEW｜本地独立审查”，ID=`01a1ad3b-d903-78b3-95b1-7ee19bb89f8b`，host=`local`。本岗位只读实现，独立审查精确版本及原始证据，写目标PR Review与自己的审查证据；由主执行者按PASS与必要门禁执行合并。主执行者在活跃工作中发送审查/复审请求并读取结果，不新增定时巡检或后台调度。

提交本轮审查前的快照：作者自检完成，独立审查待提交最终SHA；之后的实际请求/结果以原PR精确版本Review为准，避免为复制审查结论反复改变已审SHA。规划PASS只允许合并该规划/Review机制，不将M0–M7或D01–D10改成已实现。系统最终独立Review与非作者恢复演练仍按M7执行。

常驻Review初始化已完成：Git/GitHub CLI可读取项目与PR，尚未审查未提交的规则变化；Godot不在其当前PATH，未来运行审查须按具体工具位置核验。新增规则导航审计为15份Markdown、208条本地链接、11片段、7入口/16互链，零失败，回执navigation-local-review.json；原5个PowerShell块/2现有调用/5拟新增调用检查仍通过。代码、真实资产与生产配置仍未修改。

首轮独立Review（head e6eb8a0a/base d33f7144）真实返回CHANGES_REQUIRED并记录于#173：P1是D盘失效目标与D盘恢复示例冲突，P2是M7旧“Owner合并独立”措辞。已修复为全C闭包（快照启动工具、恢复目标、所需工具/输入/输出），明确原路径失效与整盘故障模型、无物理断盘，统一条件合并规则。两项均提交新精确版本复核；不覆盖首轮阻断，也不把规划修复冒充实际恢复PASS。

修复后作者重验：导航15份/208链接/11片段零失败；Runbook 6个PowerShell块、2现有调用/5拟新增调用零失败，检查快照Restore不接收RepositoryRoot/AssetRoot。新回执为runbook-recovery-review.json；首轮回执保留。

下一执行点M0：先核最新main/候选/接收岗位实际Claim和新到货，再按Plan从隔离资产池与LFS库开始，依序验证到M7。接收岗位继续负责查询/下载/自己版本整理；系统Writer负责工具、持久发布、Import、恢复及集成，不能互相覆盖批次。正式艺术、实际云新文件接收和发布仍需其原始证据，不由本包代签；本范围合并按上述Owner持续条件授权执行。
