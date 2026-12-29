# 2026-11-05｜美术侧仓库存储、冲突与导航定向审计

> **事实快照：GitHub `main@d33f71443c1c3df1ea4e601ecd5d3601b24f7325`（#170 已合并）。** 只统计这个主干 Git Tree（`truncated=false`），不代表所有私有 Library/Drive 文件，也不把 Draft #168 的原图算入 main。当前 Owner 授权的是**整理、去重导航和制定存储规则**，不是撤销可运行游戏资产、删除历史证据或重写 Git。
>
> **唯一仓库存储合同**：[ASSET-HANDOFF §1.5](ASSET-HANDOFF.md#art-media-repository-policy)。**本审计只记录当次核验结果，不建立第二个 Manifest、单独资产数据库或新的生产队列。**

## 2026-11-06 后续实施与合同更新（不改写 11-05 审计统计）

- 上表 1,633 个媒体文件/455,400,794B 仍只代表 **`main@d33f7144` 历史 Git Tree 的计数**，不能宣称是 #174 合并后主干的实时文件数；此文并不用于游戏资源 LFS 现行状态查询。
- Owner 纠偏：**WEB-ART/DOT 都能直交** `D:/AI-Assets/ai-adult-game/shared/`，DOT 仅按需加工；未进 Godot 的资产用现有 Art/Release Handoff **单一外部文件来源/Hash 索引**，正式 Godot 运行资源则由 Git/LFS OID 与 Scene/Resource/Import 管字节版本，**不再为运行文件新建第二份 SHA 清单**。完整合同见 [ASSET-HANDOFF](ASSET-HANDOFF.md#art-media-repository-policy)。
- [PR #173](https://github.com/kingwangking/ai-adult-game/pull/173) 仅曾落地规划；[PR #174](https://github.com/kingwangking/ai-adult-game/pull/174) 已实际合并本地资产池/LFS/恢复工具及验收接线，**不是 G1 或艺术正式消费许可**。实现状态以 [GAME-I 当前资产说明](../../development/local-assets.md) 与实时 main 为准。本次 Art Writer 不修改 GAME-I 配置、迁移资产或重新计算 #174 的二进制字节统计。
- 此段只修正“存储/交接生命周期的实时设计”，原统计、同 Blob 去重与历史媒体清理 HOLD 仍作为 11-05 的可复核快照存在。

## 1. 实际媒体树与来源差异

统计口径：按 Git Tree 中 `.png/.jpg/.jpeg/.webp/.gif/.svg/.psd/.kra/.mp4/.mov/.wav/.ogg/.mp3/.flac/.ase/.aseprite` 扩展名统计；包含**测试截图、设计线框、制作候选和 Godot 资源**，因此不是“未批准原画数量”。

| 主干位置（彼此按下面分类无重复） | 条目 | Git 当前 Tree 的文件长度合计（bytes） | 存储身份 / 本轮处置 |
| --- | ---: | ---: | --- |
| `docs/execution/**` | **1,538** | **379,821,185** | 历史 Windows/原生 GUI 测试截图、R2R/G07 等证据；**保留原路径**，属于证据搬迁专案而不是 WEB-ART 母图清理 |
| `docs/product/game-design/art/**` | **19** | **39,448,360** | 旧候选 PNG / SVG 灰板，共 **15 PNG + 4 SVG**；其中 #143 六 PNG 已按同路径/同 Git Blob 存在于 main；未获素材 Golden |
| `docs/product/**` 扣除上述 `art/` | **25** | **25,124,798** | 早期浏览器/Godot 产品原型实际截图；并非当前的最终角色/世界原画 |
| `apps/rpg-godot/**` | **51** | **11,006,451** | 可能参与可运行工程/打包的素材与工程图像；**必须由 GAME-I 判断依赖**，不得由美术治理删除 |
| **以上合计** | **1,633** | **455,400,794** | 主干媒体树的文件尺寸统计，不是仓库压缩包大小或可以直接释放的 Git 历史占用 |

- `docs/production/art/**` 本次媒体扩展名计数为 **0**；但独立保留历史 `GV-STG-01-OFFLINE-PREVIEW.zip`（28,526B，包含低保真 HTML 预览）**未计入以上媒体扩展名口径**。#158 已合并，其低保真比较文件仍为历史研究，不是已批准电影级成片。
- 按 Git Blob SHA 分组，媒体文件存在 **30 组内容相同但多个路径的历史证据**，涉及 **38 条超出每组首路径的额外路径**；这些额外路径在工作树中合计约 **10,199,822 bytes**。**Git 本来就按同一 Blob 去重存储**，删除重复路径并不能等额减少 Git 对象存储，且可能破坏各次原审查的准确链接。本次保持不删。
- 本轮对 **12 份美术及跨角色主要 Markdown** 进行了 Git Tree 相对目标核验：**90 条有效内部链接、0 条缺失**，另有外部 URL/内部锚点类引用；这不是整个仓库全部 Markdown/HTML 链接与实际 UI/图像链接的穷举验证。
- 本轮只核到了 Git 文件路径/Blob/大小；**并未逐项证实所有媒体的外部 Library/Drive 同字节备份、License、当前游戏消费者或文件内部视觉内容**。不可用“列出来了”代替迁移完成。

## 2. 本次确实发现的导航、权威与状态冲突

| 旧问题 | 事实 | 治理位置 / 不做什么 |
| --- | --- | --- |
| `docs/production/art/README.md` 仍称 #143 是当前 Draft、历史材料可能被误读为生产队列 | [#143](https://github.com/kingwangking/ai-adult-game/pull/143) 已 Closed/Unmerged，原 Tag `archive/web-art-pr143-20261105` 固定；[PR #170](https://github.com/kingwangking/ai-adult-game/pull/170) 已并入主干 | 现行 Art README 只路由 **当前 Owner Task → 规范 → 历史**；不把旧 PR 作为当前 Writer |
| `docs/product/game-design/art/README.md` 与 `docs/production/art/README.md` 并存 | 前者为 **WEB-DESIGN 管辖的历史参考/灰板目录**，后者才是 **WEB-ART 正式规范与来源入口** | 在 Art README 明确两层职责并相互指路；**不覆盖 DESIGN Writer 文件，也不复制其旧制作单** |
| 早期 `#143/#144` 与新版 GDD/PLAY-01 规则冲突 | 旧 CH1–9、C1 单一直俯视、旧媒体试装不可覆盖 GDD v1.6 / PLAY-01；#144 已 Closed/Unmerged | 以 GDD/PLAY-01 与现行 G1–G5/Asset Handoff 为准；旧 #143 只在 [历史来源索引](HISTORICAL-ART-SOURCES.md) 查 |
| `#168` 曾产生实际整屏和低保真播放 | Owner 2026-11-05 **G1 视觉品质 FAIL / HOLD**，没有新 Golden / G2 / DOT / 正式程序消费；该 PR 仍 Draft/Open | Art README 标为被拒绝的当期试验，**不得把它与已选的视觉方向混同**；其图片仍只在 Draft 分支，不搬到主干 |
| `#158/GV-STG-01` 旧 B/C 对照与 Owner 已选 C | #158 已合并，B/C 原版仅历史比对；现行产品方向是已选 **OPEN-C/C2-EMOTION**、具体高品质演出仍待按上游与 Owner 审图 | 只保留一条旧试验入口，不重新发布其 HTML/ZIP 或把镜头时长当获批产品规格 |
| 过去文档对媒体位置没有明确的未来 Git 默认规则 | 原协议已有 Library/Drive/Manifest 三事实面，但没有严格写明 Git 默认仅元数据 | 正式明确在 [ASSET-HANDOFF](ASSET-HANDOFF.md) 一处，其他规范只链接，不再复制第二份资产制度 |

**权威路线一条**：[GAME-VISION-001](../../vision/GAME-VISION-001.md) → [SRS/GDD/PLAY-01](../../product/game-design/README.md#current-role-route) → [Art 当前唯一导航](README.md) → [G1–G5](ART-PRODUCTION-WORKFLOW.md)／[视觉基线](VISUAL-BASELINE-AND-VARIANTS.md)／[资源交接](ASSET-HANDOFF.md) → 原 GitHub Issue/PR 的实际 Owner/Claim/Review。历史只读证据不能成为第二份 GDD、第二条 Art 生产队列或新的黄金图标准。

## 3. 现在不删除旧媒体的原因与后续有界迁移条件

| 现有类别 | 原件/位置确认 | 下一步仅在 Owner 对具体路径授权后进行 |
| --- | --- | --- |
| `docs/product/game-design/art/candidates/` 里的历史候选 | 已有主干 Git Blob 与部分 `provenance.md`；**大部分外部同字节原件本轮尚未实核** | 由有权限的 DESIGN/WEB-ART 核对应 File ID、Library/Drive 可访问副本和 SHA-256，再审旧相对链接及消费者；决定是否从主干工作树移出并用清单代替。旧 `#143` Tag 必须继续保留 |
| `docs/product/game-design/art/grayboards/` 线框 | SVG 文本型历史设计示意，可按轻量规格图类别保留 | 只做职责导航；若实际为大体积美术实体而非示意再走外置审核，不一刀切 |
| `docs/execution/**` 的历史截图 | 依赖精确 Package/Review/GUI 证据路径；有少量完全相同 Blob 多命名 | 不在 WEB-ART 当前 Claim 内移动、去重或历史重写；由相应证据 Writer 审核外置、回读、链接、保留期后另行变更 |
| `apps/rpg-godot/**` 当前运行资源 | 实际 Owner 与 GAME-I 消费/构建/离线依赖尚需逐个核 | **运行需要的实体可以经 Owner 明确批准作为 Git 例外保留**，不以“仓库无美术”破坏本地离线打包和 Windows 验收 |
| `#168` Draft FAIL 原图与其他未合并试验 | 非主干、未获 Golden、可留旧 HEAD/原证据 | 在无新返工/迁移授权时维持 HOLD；不得为了清仓将失败截图变成正式资源 |

**本次仓库执行状态**：`ART_METADATA_FIRST_POLICY_ADDED / NAVIGATION_REPAIRED_IN_PR / AUDIT_SNAPSHOT_RECORDED / LEGACY_BYTES_PRESERVED / NO_ASSET_MIGRATION / NO_GIT_HISTORY_REWRITE / NO_GAME_BUILD_CLAIM`。图片实体与可玩消费者的实际迁移必须有独立的任务、真实回读哈希、消费者确认、Review 与 Owner 批准；不得用文件数减少或文档数量作为美术进度。

