# 美术素材来源、版本与跨端交接｜已确认原则

**状态：Owner 已确定原则；2026-11-06 依 Owner 双层版本架构与已合并 #174 本地共享/LFS 实现更新。** 本文仅规定 WEB-ART 原件、来源/许可和消费交接职责，不扩张 CODEX/GAME-I 代码 Claim，不批准新美术生产或媒体迁移。 来源为 [#90 协作协议](https://github.com/kingwangking/ai-adult-game/blob/82a6fe2da27db9c83a096661d86dca33e7dc0365/docs/production/art/Art-Delivery-and-Consumption-Protocol-20261023.md)、[#83 预览顺序](https://github.com/kingwangking/ai-adult-game/blob/2e3f5abf7716772da5204cd5cb7d1bc51847f8c5/docs/production/art/Art-Stage-Gate-Pilot-20261023.md)；历史的 G08 队列/旧长期任务优先级已失效。完整角色权限、年龄、许可及验收以 [COMMON](../../agents/COMMON.md) 和 [产品交付标准](../../../governance/product-delivery-standard.md) 为准。

## 1. 已确定的资产生命周期事实面（按职责分工，不是串行门禁）

| 事实面 | 正式作用 | 不意味着 |
| --- | --- | --- |
| **受控 Library / 获授权 Google Drive 来源** | 持有 WEB-ART 原始生成文件、主源文件、授权云加工的输入与出处；记录原始字节的来源、权利、版本 | 已通过 Owner 美术审查、能由每个本地 Agent 直接访问，或已进入运行时 |
| **Windows 本地共享池** | `D:/AI-Assets/ai-adult-game/incoming/{web-art,dot}/` 接收已授权真实文件，真实读取 SHA/大小后不可覆盖地发布到 `shared/{original,processed}/<AssetID>/<version>/`；WEB-ART 和 DOT 都可直交 | 目录创建、发布通知、接收 ACK 或本地 bytes verified 等于正式 Godot 消费/玩家品质 PASS |
| **GitHub 原任务、Art/Release Handoff 和来源索引** | 为**仓库外 shared** 版本记录**唯一** AssetID/version/共享相对路径/来源/License/年龄时点/真正字节 SHA/审批与用途；记录跨角色 Claim 和 Review | 已复制二进制到 Git、所有图片获准使用，或者应该为 Godot 已版本化运行文件再建第二份字节清单 |
| **正式 Godot Runtime：Git/LFS + Godot Scene/Resource/Import** | GAME-I 在合法 Claim 内用 Git 指针/LFS OID、持久对象发布、Godot 场景/资源/Import 管已授权运行资产字节版本和消费者；Art 合同继续追溯许可/来源/Owner批准 | LFS 下载成功/游戏技术测试通过等于艺术 G1/G2 通过或新美术生产 GO |

**主干只保存事实和代码，仓库外创作文件不塞入 Git；经批准进入 Godot 的正式运行资源使用受控 Git/LFS，属于同一设计的明确第二版本模式。** 不新增审批中台、全局重复 Hash 台账或强制 WEB-ART→DOT→GAME-I 三段搬运。具体路径、发布对象和恢复是否真正可用须依精确版本测试证据复核，不凭历史快照猜测。

<a id="art-media-repository-policy"></a>
## 1.5. Owner 仓库媒体存储原则（2026-11-05）：**默认清单进 Git，原件不进 Git**

**GitHub 对尚未进入 Godot 的创作/候选/加工资产，默认只记录合同、位置和来源，不保存媒体字节；正式进入 Godot 的运行资源则按 Owner 批准，由 GAME-I 用 Git/LFS 指针和 Godot Scene/Resource/Import 管理版本。** 这条规则适用于私有 GitHub，不能仅以「仓库私有」「已经能预览」「文件不算大」为理由跳过。它**只规定今后提交与安全迁移策略，不自动删除旧 Git 媒体，也不使已跟踪历史图片失效**。

| 内容 | 默认保存面 | GitHub 的定位 / 准入 |
| --- | --- | --- |
| **尚未纳入 Godot 的母图、PSD/KRA/ORA、绘景候选、精灵加工中间物、动画/音视频/压缩包/字体等** | **Library / 授权来源 → Windows 本地受控共享池 `D:/AI-Assets/ai-adult-game/shared/{original,processed}/<AssetID>/<version>/`**；可经 `incoming/{web-art,dot}` 校验后发布 | **不向 Git 提交这些实体字节**。现有 Art/Release Handoff 为该类资产保存**唯一** AssetID+版本+共享池相对路径+真实 SHA-256+来源/许可/授权/用途，不另造第二套字节索引。WEB-ART **可直交本地**，DOT 仅按需加工；不以缩略图或失效 URL 当原件。原始来源可在 Library/Drive，须分别记真实可读取路径。不得借 ZIP/data URI 绕过规则，也不分发字体文件 |
| **游戏设计、艺术决策、完整效果目标的描述、分镜/动作表、尺寸/坐标/层级、轻量线框、Manifest、Source/Handoff、Review、真实验证结果** | **GitHub** 的 Owner/角色合法目录 | 优先提交可读可审的 Markdown/JSON/CSV/轻量 HTML/SVG 线框及指向**已获授权外部媒体**的受控引用；Hash 不得凭猜测 |
| **正式进入 Godot 的已授权运行资源**（Sprite/atlas/获准音频/字体等） | **`apps/rpg-godot/**` 中合法路径的 Git/LFS 指针＋受控本地 LFS 持久对象库＋Godot Scene/Resource 与 `.import` 文本** | 这是**正式版本载体，不是禁止的例外**。LFS OID/size 与真正取回的字节负责运行资源的字节版本，**不为同一文件再造第二套 SHA-256 字节清单**；原 Art/Usage 合同继续保存来源、许可、人物时点、Owner 批准和衍生关系。`.godot/` 只是缓存。由 GAME-I 在其 Claim 内完成发布/恢复/冷导入/Windows 检验，WEB-ART 不接管 LFS 配置 |
| **少量必需的原生 UI/Windows 验收截图或可读的历史诊断快照** | 优先受控证据目录并在 GitHub 记索引；已有历史证据保持原位 | 仅在复核必须离线直接访问时按**最少量、可追溯、明确任务范围**例外提交；不能把数百张重复截图充当艺术母图，也不能清理后切断旧 Review 的路径 |
| **生成短链、外部参考、历史 Git Blob** | 保存真实来源/精确原始提交的记录 | 短链会过期，Git Blob SHA 不是文件 SHA-256；不能替代已回读的 Library/Drive 原件或许可/发行证明 |

**仅针对仓库外 shared 创作/加工资产的唯一最低来源合同（记在原 Art/Release Handoff，不新建第二资料库）**：

`asset_id / usage_id / source_design_SHA / version / type / shared_relative_path / canonical_Library_id_or_authorized_Drive_path / file_name / real_SHA256 / actual_format_dimensions_bytes / derived_from / license_rights_age_timepoint / owner_approval_scope / expected_consumer / actual_use_status / fallback / next_owner`。

仅填已真实核实的字段；不可访问时明确 `LOCATION_UNVERIFIED`、未读取字节时 `SHA_NOT_VERIFIED`、未获得许可时 `RIGHTS_HOLD`，不为“清单完整”伪造。**同一实际字节 SHA 可以被多个 Usage 消费，不要为相同母图再复制一个实体或第二套权威记录**。跨端路径要给能够解析的授权位置；仅有某 Agent 本机 `C:\...` 路径不是团队可用备份。

### 当前已合并技术事实与完成状态（2026-11-06）

- **[PR #173](https://github.com/kingwangking/ai-adult-game/pull/173)** 已合并四文档 Spec/Plan/Implement/Documentation 与 LOCAL-REVIEW 机制，**只是一份规划/审查组织交付**，不能将其历史“尚未实施”引用为今天现状。
- **[PR #174](https://github.com/kingwangking/ai-adult-game/pull/174)** 已实际合并本地 shared 版本、受控 Git/LFS 发布/恢复工具与 Godot 相关入口，合并基线 `main@7af9bc8ec5d51c69b0bc6fe8bdf0c4ff14ac9970`。其技术 Review/工具验证**不等于新 G1/Golden/素材版权或正式美术生产批准**。具体实现和恢复状态以 [GAME-I 本地资产文档](../../development/local-assets.md)及同一精确 HEAD 的执行证据为准；本 Art 规范不重复软件实现细节。
- **实际共享池路径**：`D:/AI-Assets/ai-adult-game/incoming/{web-art,dot}/` 是待接收空间，`shared/{original,processed}/<AssetID>/<version>/` 是校验后不可覆盖的共享位置。仅“有目录/发消息”不构成 `BYTES_VERIFIED` 或 `SHARED`；使用原任务的真实 Source/字节/授权状态。沟通走 [assets-local 协作频道](https://example.invalid/private-resource)，按需要才进入 [art-dot](https://example.invalid/private-resource)。
- **两种字节版本不得重复管理**：仓库外 shared 用现有 Art/Release Handoff 唯一文件来源/Hash 索引；纳入 Godot 后由 Git/LFS＋Scene/Resource/Import 统一运行版本。保留美术来源/许可/批准事实，但不为同一运行文件额外复制 SHA 清单、也不将上传/接收 ACK 当作成功游戏集成。

### 旧实体处理与例外门禁（非立即清理命令）

1. **先分组而非盲删**：历史 `docs/product/game-design/art/candidates/` 实体属于已跟踪的 `ART_PROVISIONAL` 证据；`docs/execution/` 大量图片属历史测试/审查证据；`apps/rpg-godot/` 下媒体可能是必要的可运行依赖。三组的迁移、清理与真正消费者都不同；真实基线与范围见 [2026-11-05 美术仓库审计](ART-REPOSITORY-AUDIT-20261105.md)。
2. **迁移前四项必备证据**：对每个候选确认原 Git Path/Blob 与真正的原始文件 SHA-256；验证 Library/Drive 中**可回读的同字节**备份及访问授权；检查 Markdown/HTML/PR/Manifest/程序/打包消费者和时点；获得 Owner 对**具体文件路径、删除/替代、回退**的许可并经过独立 Review。任一条件不足，**保持在 Git 并标 `MIGRATION_HOLD`**。
3. **Git 历史不可随意改写**：未来即使经过授权从当前树移走媒体，旧提交/Tag 仍保有历史 Blob；`.gitignore` 对已跟踪文件不生效。不得私自 `git filter-repo` / `push --force` / 重写历史或宣称已实际缩减仓库体积；这属于另一个需 Owner 单独批准的高风险事项。
4. **按真实用途控制新例外**：已批准正式 Godot 运行资产通过 GAME-I 的受控 Git/LFS 与 Import 常规版本机制（不是普通美术母图 Git 禁令的例外）；极少量确须进入仓库的审查截图由 Owner 按用途批准，并记 `WHY_GIT_BYTES_REQUIRED / SOURCE_SHA / CONSUMER / LIMIT / REMOVAL_PLAN`；GAME-I/DOT 只在各自合法 Claim 内实施。不因本仓储规则擅自放宽年龄、版权、隐私与发行限制。

**执行与沟通**：WEB-ART 负责美术源/版本与艺术目标，DOT 只加工获批实体，GAME-I 决定受控构建消费与真实运行，WEB-DESIGN 保留产品事实，Owner 裁决例外、迁移批次及最终授权。**这条规则本身不启动迁移、删除、生产或正式消费**。

## 2. 不丢失的实体与资产合同

- **语义身份**：`visual_entity_id / design_set_id / style_id / render_profile / usage_id` 与 [视觉基线](VISUAL-BASELINE-AND-VARIANTS.md) 对齐；身份、设计、风格、实际资产、消费者是不同概念。
- **真实资产版本**：`asset_id + version + SHA-256`，以及原生成工具/处理配方、父素材 `derived_from_asset_ids[]`、原始尺寸/格式、年龄时点、许可和用途。只有真正读取文件字节才填 SHA，不用 AI requestId 或生成短链冒充。
- **作者与下游**：WEB-ART 确认画面设计及视觉结果；DOT 以获批/授权对象做透明、分层、atlas、帧/音频派生，回传尺寸/轴心/遮挡/来源 SHA；GAME-I 用真实 Godot consumer、包/GUI 截图确认接入。各方只写自己的 Claim 路径。
- **指定消费**：一个 Usage Binding 明确 `scene/shot/layer、角色时点、DesignSet/Style、输入资产版本/Hash、fallback、允许范围和游戏消费者`；不同名字但同 Hash 优先去重，同名新 Hash 必须视为新版本。缺 Hash、许可或实际文件就保持 `NOT_VERIFIED / HOLD`。
- **状态分别记录**：`CANDIDATE`、`OWNER_ART_APPROVED_FOR_SCOPE`、`ASSET_BYTES_VERIFIED`、`DOT_CONSUMABLE`、`GAME_INTEGRATED`、`PLAYER_VERIFIED` 不互相冒充。少量经 Owner 明确范围授权的私有 debug 试装，可与正式视觉批准分开，但**不能**因为“可读/可下载/可渲染”就提升为正式游戏品质或发行许可。

## 3. 视觉画质与逻辑视口的交接合同

**上游目标画面、工程布局坐标、原件像素尺寸是三个不同的概念。** 当前 [Godot `project.godot`](../../../apps/rpg-godot/project.godot) 以 `640×360` 为基础视口、`1024×576` 为窗口覆盖尺寸，`canvas_items/fractional` 负责 2D 缩放适配；它们属于**现有工程事实**，不等于最终画质、发行分辨率或源图像素上限。[SRS VIS-06](../../product/game-design/REQUIREMENTS.md) 的 `1920×1080` 仅是 Owner **整屏审查参考画布**，也不要求每张纹理、精灵或 UI 图层都做成这个大小。统一决策见[项目级交付标准](../../../governance/product-delivery-standard.md)。

沿用原 Issue/PR 的最小 Handoff，写明以下对应关系，不建第二套状态库：

| 角色 | 必备输入/交付及异常反馈 |
| --- | --- |
| **WEB-ART（上游）** | `screen_id / approved_SRS_GDD_SHA / target_version / owner_scope`，真实整屏 Target、参考显示窗口/画布、人物/世界/脚点与路径尺度、相机和 UI/字幕焦点及安全区、正常/140%高对比与关键异常画面；实际原件分层/alpha/图层、合理的源素材尺寸/版本、来源与许可。G1 未通过时只能标 `CANDIDATE`，**不把 `640×360` 当母图或审图画质上限**。 |
| **DOT（技术美术）** | 限已授权用途，记录父图和导出图的真实 SHA、尺寸/像素密度、透明/裁切、锚点、图集/帧和导出设置，报告过度压缩、模糊、透明边及性能风险。不得为了匹配 640×360 擅自统一降采样；也不盲目把每个小图都制作成高清全屏。 |
| **GAME-I（程序）** | `consumer_scene / project_settings / Camera2D / Control / texture_import / target_window / source_SHA / build_SHA`；按现有项目设置尝试实现 Target，反馈实际场景/角色/碰撞/遮挡、字体与焦点、清晰度、窗口缩放及性能。交付**目标画面 vs 同源 Windows 实屏 After**、条件、PASS/FAIL/NOT_VERIFIED 与可回退技术建议；不凭历史视口限制要求上游降低视觉完成度，不擅改设计/相机技术或全局参数。 |
| **Owner（裁决）** | 如真实验证证明需要改已批画面、现有基础视口、渲染方式或多消费者坐标，比较视觉效果、可行性、成本和兼容/回退影响，明确批准的版本及范围后再指派合法 Writer 实现。未经独立批准，工程建议不能变更 SRS/GDD、Host/Save/Canon。 |

**职责不是固定 WEB-ART→DOT→GAME-I 三段传递链。** 产品规格 → WEB-ART 完整目标 / Owner 艺术批准 → **WEB-ART 或确需加工的 DOT 均可直交本地 shared** → GAME-I 依合法用途选择并纳入 Godot Git/LFS → Godot/Windows 真实验证；遇到产品、艺术、技术差异依对应负责人和 Owner 复核。不得以高清效果图替代真实可玩性，也不得以低基础视口替代最终艺术标准。所有未得到正式批准的候选、历史私有试装继续按原状态记录，不产生新 DOT/GAME-I 生产 GO。

## 4. 最小交接与避免重复

只在原 Issue/PR/Manifest 记录 `体验单元/画面ID、已批准产品与 Golden Reference 版本、输入资产精确 ID/SHA、原件/派生关系、Library/Drive真实位置、消费规格、许可/年龄时点、目标 Godot 场景、实测状态与下一负责人`。先查旧素材和同 SHA/同用途消费者，不重复生成已可复用的角色、环境、HUD；技术加工与程序集成不得代替 WEB-ART 最终设计。到真实窗口对照完整画面，不以母图、图数或跑通脚本宣布玩家体验完成。

**旧授权保留真实历史，不恢复旧执行命令。** 本文不会自动启动旧 B01、G08、DOT/GAME-I，或为新的生产批次授予任一工具、费用和发布权限。
