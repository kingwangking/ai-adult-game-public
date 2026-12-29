# 历史美术来源索引｜回收而非重新启用

**本索引原始统计为 2026-11-02 的 GitHub PR 快照；2026-11-05 对 #143 归档和 #144 状态做定向事实更新。** 不将原历史 PR 数量快照冒称当日完整最新 PR 数量。本文保存能追溯已发生过的美术设计、母图、DOT 加工和试装证据的入口，**不构成 Owner 图片风格批准、素材商业许可、可玩体验完成或旧自动化生产授权**。原历史 PR、原来源 JSON/Manifest/图片原件和使用时点仍为证据权威；本表不是重复资产数据库。旧 PR 被关闭、未合并不等于其中成果无效，也不等于全部通过。

艺术方向的**批准/否决/正反图例**另见[美术方向决策台账](ART-DIRECTION-DECISIONS.md)；本表主要是历史 PR/母图/加工**来源导航**，不是历史艺术审批台账，也不表示旧素材已经逐一重新核验。

## 1. 当前必须明确区分

- [#150](https://github.com/kingwangking/ai-adult-game/pull/150) **Closed / Unmerged / SUPERSEDED_BY_151**：其 G1–G5 与工具链已由 [#151](https://github.com/kingwangking/ai-adult-game/pull/151) 定向吸收并合并 main；原 PR 的 `Claim.md` 不迁移为新权限。
- [#143](https://github.com/kingwangking/ai-adult-game/pull/143) **Closed / Unmerged / HISTORICAL_SOURCE_ONLY（2026-11-05 Owner 授权归档）**：精确 HEAD [`5cf59019fb6bfc9756b104e6a6879e1fc9d63e7c`](https://github.com/kingwangking/ai-adult-game/commit/5cf59019fb6bfc9756b104e6a6879e1fc9d63e7c) 已由独立 [归档 Tag `archive/web-art-pr143-20261105`](https://github.com/kingwangking/ai-adult-game/tree/archive/web-art-pr143-20261105) 固定并实际验证 Tag→同一 HEAD；原分支 `codex/local-valley-art-20261029` 未删除。**历史基线说明**：#143 相对其当时的 `main@eee3f6195da4c6d510d29e6602cf8e032b4558a3` 有 **22 项新增路径**，不能把它们称为相对**当前 main 独有**。独立 Review 在 `main@9f2be49f945f8e95f18f9018de09b698d9f45a6e` 对照归档 HEAD 后确认：**15 项路径和 Git Blob 相同（含全部 6 张 PNG），5 项同路径但 Blob 版本不同，仅 2 项文件路径不存在于该 main**（旧 A00/S01 的 `A00-S01-SCREEN-REVIEW.html`、`A00-S01-TRIAL-REPORT.md`）。归档 Tag 用于锁定原分支的完整历史版本及未入 main 的试产证据，**不是六张图片唯一的保存位置，更不代表其已获主干美术批准**。旧 CH1–9、强制 C1 正俯视/排除 CH10 的制作单被现行 SRS/GDD/PLAY-01 取代；A00 S01 G2 FAIL、G3–G5 未验证、无本 PR 图片 Golden / 无 DOT/GAME-I 正式消费 GO。**不得整支 merge/rebase 或把历史像素文件作为当期正式原画；未来需要单件合法复用时独立验证源字节 SHA-256、许可/角色时点、比例/坐标与 Owner 批准。** [正式归档执行回执](https://github.com/kingwangking/ai-adult-game/pull/143#issuecomment-6638751175)。
- [#144](https://github.com/kingwangking/ai-adult-game/pull/144) **Closed / Unmerged（已由 #161 后续类型能力取代；非整支代码合并）**：原 Draft/Open 为 2026-11-02 历史快照。该 PR 现标题为 `[Superseded by #161] CH1–10 opening gameplay candidate`，原 HEAD `a11273853d5cb16a779558b071ec6894157884d0` 仍可追溯；其早期 Godot/HTML 候选与 #143 的旧资源消费记录不代表现行美术质量或正式使用许可。**#161 的主干类型能力不能推定 #144 全部分支源码、资产、剧情与玩家质量已经合并或验收**。旧 GDD/AGENTS/代码不得反向覆盖现行 SRS/GDD/PLAY-01 或 GAME-I 的独立 Claim。
- [#83](https://github.com/kingwangking/ai-adult-game/pull/83)：视觉世界、DesignSet/StyleProfile 多对多、分阶段试装。主干[视觉基线文件](VISUAL-BASELINE-AND-VARIANTS.md)保留稳定模型，不恢复旧自动化/神手谷生产优先级。
- [#90](https://github.com/kingwangking/ai-adult-game/pull/90)：受控 Library → 私有 Drive → Codex、Manifest/SHA/消费者合同。主干[交接文件](ASSET-HANDOFF.md)保留稳定规则，不复制历史 READY 队列和旧 Claim。
- [#130](https://github.com/kingwangking/ai-adult-game/pull/130)、[#134](https://github.com/kingwangking/ai-adult-game/pull/134)：曾有 Golden Slice 研究与 Title 受限私人试装，**不是全项目获准 Golden References**。

### #143 独立历史图像清单（2026-11-05 Git Tree 事实）

此项是对上述 #143 来源的路径/Blob 索引，**不是资产验收或新 Manifest**。完整文件路径均在归档 Tag 的 `docs/product/game-design/art/candidates/` 下；**六张 PNG 在 `main@9f2be49f945f8e95f18f9018de09b698d9f45a6e` 相同路径、相同 Git Blob 已存在**，因此既可在主干找到，也可通过 Tag 回读历史原件。六个 Git Blob 已由独立 Review 对 Git Tree 核实（6/6），**以下不把 Git Blob SHA 当作独立计算的 PNG SHA-256，也不把 main 字节存在当作 Owner Golden / 版权 / 游戏消费 GO**：

| 原始文件名（均为 Git 存在的独立 PNG） | Git Blob SHA |
| --- | --- |
| `20261029-proto-exploration-environment.png` | `808954063d3e5fc1d450b1bbddebd51ba7c1dd94` |
| `GCH-OPEN-01-B1-01-front-room-ART-PROVISIONAL.png` | `c27df3c2fbe992bf3611afb112d73d76f939d59c` |
| `GCH-OPEN-01-B1-01-front-room-with-family-ART-PROVISIONAL.png` | `04ada747892c3c24a957290fc583ee90eb4e93db` |
| `GCH-OPEN-01-B1-01-HANLI-AGE10-rear-idle-candidate-a-ART-PROVISIONAL.png` | `5c593159a2fefb353e7daad6a32fa9b4e248d985` |
| `GCH-OPEN-01-B1-02-month-later-farewell-ART-PROVISIONAL.png` | `0c19faef9e0d27d689bf42647930891b6f40bbd4` |
| `GCH-OPEN-01-B1-yard-house-candidate-a-ART-PROVISIONAL.png` | `59dde0a29223b59294ac1234992afacf1591526c` |

固定 SHA 才是源身份，Tag 是便于查找的名字，不能通过后续移动 Tag 改写本条记录。旧分支可保留，但不再承担当前 Writer 生产线。归档 Tag 保留的独立价值，是可精确回看不同 Blob 版本，以及截至上述 main 比较点未入库的两份失败试验文档；**六张 PNG 已入 main ≠ 视觉质量通过、已获许可或可供 DOT/GAME-I 正式消费**。当前任务按 [Issue #149](https://github.com/kingwangking/ai-adult-game/issues/149) 的最新 Owner 授权执行：PLAY-01 #168 本轮 G1 候选已被 Owner 否决、仍处于 G1 FAIL/HOLD；归档旧 #143 不构成任何新美术、程序或媒体加工 GO。

## 2. 已关闭但未直接合并的美术 PR（50 项）

> GitHub 取数范围：目前可访问的所有 PR；筛选标题以 `art(...)`、`art:`、`docs(art)`、`feat(art)`、`fix(art)` 开头，保留创建的提交 SHA。**只做历史可发现性索引，不据此决定复用授权。** 不同范围的 UI、人物、2D 地图、NPS、声音与 DOT 可以有重叠视觉版本，必须按精确来源、年龄、版权、消费者检查。

| 历史 PR | 成果名称（原题） | 历史 HEAD | 判定 |
| --- | --- | --- | --- |
| [#134](https://github.com/kingwangking/ai-adult-game/pull/134) | art(web B01): 已审唯一Title视觉A01-v03r2｜PRIVATE_SCOPED_TRIAL试装中 | `645a5c4472e8429be4aab443801a2cfc37f35c47` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#130](https://github.com/kingwangking/ai-adult-game/pull/130) | art(web age18): claimed runtime Han Li character mother for late EU | `150834ed0702b133e8ba8774caa19016fa30b651` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#129](https://github.com/kingwangking/ai-adult-game/pull/129) | art(web mother): CH0062–64 墨大夫香囊遗书与破碎石门四用途视觉母图 | `1ee57eebe9795d6d6378960498c786a067f79576` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#128](https://github.com/kingwangking/ai-adult-game/pull/128) | art(web prop): 厉飞雨借阅武功手册同一物件三用途高清母图 | `684cfd411f427b5fabb509d2454e964c86e29578` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#127](https://github.com/kingwangking/ai-adult-game/pull/127) | art(web cinematic): CH0015–16 四年后药尽／墨大夫离谷／隐崖群战四镜母图 | `f27ab33e9fe58f73831696ff2daea703152ebf36` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#126](https://github.com/kingwangking/ai-adult-game/pull/126) | art(web gameplay): CH0010 赤水峰秋径／落叶／瀑布地表四用途母图 | `e904cc4335ad64794c56053d01ca5a793b1c070a` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#125](https://github.com/kingwangking/ai-adult-game/pull/125) | art(web NPS): CH0076–95 彩霞夜袭落日峰十段高清演出母图 | `b8ac7c789e3a788c19cc5ebe2d03d093b6fcdf42` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#124](https://github.com/kingwangking/ai-adult-game/pull/124) | art(web NPS): CH0074–75 御风诀与罗烟步五镜头及可复用风纹母图 | `35d4d425474d07a5a64c5a4a2e8170f5d42b30cc` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#123](https://github.com/kingwangking/ai-adult-game/pull/123) | art(web NPS): CH0057 墨大夫石屋三 Cue 共用空景母图（Claim-first） | `9bae6f0a30a574a74a5ded50fbb57fddf67a8ac3` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#122](https://github.com/kingwangking/ai-adult-game/pull/122) | art(web map): 隐秘山泉与荆棘沟两张完整地图环境母图（坐标回退合同） | `240625274ee2aaded8303de30bd64ce7134791d8` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#121](https://github.com/kingwangking/ai-adult-game/pull/121) | art(web NPS): CH0070–0073 李长老救治八 Cue 高清母图 | `2477daf38b87ac30f769fb8cf3e4dbbabcab4a08` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#120](https://github.com/kingwangking/ai-adult-game/pull/120) | art(web NPS): CH0096–0099 返乡七 Cue 高清演出母图持续生产 | `3d8440146314c345de35f02a2556b60c9caa8a03` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#119](https://github.com/kingwangking/ai-adult-game/pull/119) | art(web UI): 九张原生界面状态高清母图持续量产（UI Wave02） | `4a103baaa631f5ab23ed787aed272adb6b7d4b06` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#118](https://github.com/kingwangking/ai-adult-game/pull/118) | art(web NPS): 夜观第八日同瓶开口/内颈局部高清母图 | `4524ac85d71718784965350709ef1a6007bb597e` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#117](https://github.com/kingwangking/ai-adult-game/pull/117) | art(web gameplay): 韩家村七树锚点水墨树冠与林下植被母图 | `2e05e736047ae8df85c4c320cd8993e3cb380394` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#116](https://github.com/kingwangking/ai-adult-game/pull/116) | art(web gameplay): 韩家村三间房固定位置水墨皮肤母图 | `955ee62494efa473db0be0957fc7993c7770e436` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#114](https://github.com/kingwangking/ai-adult-game/pull/114) | art(web gameplay): 早期韩立四方向水墨玩家精灵母图，替换黄色模板候选 | `527fcd856efd7dde3c3d2d660707385904fc206f` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#113](https://github.com/kingwangking/ai-adult-game/pull/113) | art(web): 四地图草地/泥路/山岩统一水墨基层材质母图 | `edb28a89d2b83eccec01b0aee6adefb5a548c862` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#112](https://github.com/kingwangking/ai-adult-game/pull/112) | art(web NPS): 厉飞雨溪边施救六镜头高清母图（CH0020–21） | `1865261fa6455f97d8555bef09125555ff8fec90` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#111](https://github.com/kingwangking/ai-adult-game/pull/111) | art(web NPS): 七玄门入门考核六镜头高清候选（Claim-first） | `5a5a2a89ace8efd4653fa889644df4c1012bcb29` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#110](https://github.com/kingwangking/ai-adult-game/pull/110) | art(web NPS): CH0001–0002 离村五镜头高清叙事母图（Claim-first） | `c1bfc7f4bdd9a18b186a26801ad4f2a1bc3365ac` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#109](https://github.com/kingwangking/ai-adult-game/pull/109) | art(web UI): 水墨国风 Title/HUD/对话/背包四屏与组件母图第一套 | `cb4308e985266b03aa7508501aa809504a1b100d` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#108](https://github.com/kingwangking/ai-adult-game/pull/108) | art(web mother): 第八日开瓶一滴绿液，同瓶视觉状态候选 | `5775e4674fec752a5c9b5072481622f4639b5299` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#107](https://github.com/kingwangking/ai-adult-game/pull/107) | art(web): 密封神秘小瓶高清母图（EU02 / Claim-first） | `64e07fcded49616be6a2d955da9efbbafb65db7e` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#106](https://github.com/kingwangking/ai-adult-game/pull/106) | art(web mother): 舞岩十三岁入门全身与试炼动作两张独立母图 | `d14aaba4de1e9208b650b5d66e11bc496fcbbbd1` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#105](https://github.com/kingwangking/ai-adult-game/pull/105) | art(web mother): ink-wash Shenshou straw target mother for actual playable valley Debug | `330d1f53a7e4969ef19aceea84ffa765ae5248b1` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#104](https://github.com/kingwangking/ai-adult-game/pull/104) | art(web mother): 岳堂主红脸老者独立原画与考核动作试产 | `361182a921f1a9566e8098d7488035e7556a61de` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#103](https://github.com/kingwangking/ai-adult-game/pull/103) | art(web mother): 王护法清瘦护送者独立原画与动态试产 | `afc58e516c5fb20d8687343b017b870a3261eaff` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#102](https://github.com/kingwangking/ai-adult-game/pull/102) | art(web mother): Han third uncle adult merchant fullbody and innkeeping Firefly originals | `a9c6d4ae6f5826e5d974de3492ba1f0975c2ec12` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#101](https://github.com/kingwangking/ai-adult-game/pull/101) | art(web mother): early Han Li two source-grounded Firefly originals for DOT processing | `52621597a488bbeb5f86166cdd7dca9b302c5537` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#100](https://github.com/kingwangking/ai-adult-game/pull/100) | art(web): Shenshou 1024x576 alternate pixel-map candidate, DOT modules primary | `ef65ef16d1d9441f7a22f5e9c1230c85a2b03dd8` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#99](https://github.com/kingwangking/ai-adult-game/pull/99) | art(web runtime): early Han Li 600x200 60-frame native sprite for playable Valley Debug | `c407b906385f2832c9e7210800e10d15c4915029` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#97](https://github.com/kingwangking/ai-adult-game/pull/97) | art(gameplay WEB02): two 120-frame pixel battle-role atlases verified in Library and Drive | `f1406b71504b444f476cd8de3c68f0caceebf0ac` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#96](https://github.com/kingwangking/ai-adult-game/pull/96) | art(dot): gameplay-first small assets, Library deduplicated | `265e7caa4c7953b197486c7a60ad3d58090b897f` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#95](https://github.com/kingwangking/ai-adult-game/pull/95) | art(gameplay WEB01): Godot 40×50 NPC 四方向精灵与 64px 玩法道具图标 | `873b4e04776e2172a4c07f5aae10c3e793ca15b9` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#94](https://github.com/kingwangking/ai-adult-game/pull/94) | art(dot): W06 medicine case and W07 stone mortar actual originals | `570b156c97d6ea2a2f731ad3d69f7f17f816b2be` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#93](https://github.com/kingwangking/ai-adult-game/pull/93) | art(web11): 王大胖少年武者独立水墨原画试产与来源/质量门禁 | `825224624073c431d302c2b1cab3d1349fd140c5` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#90](https://github.com/kingwangking/ai-adult-game/pull/90) | docs(art): 统一 WEB/瓦力产销协作与 Google Drive → Codex 交付 | `82a6fe2da27db9c83a096661d86dca33e7dc0365` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#87](https://github.com/kingwangking/ai-adult-game/pull/87) | art(web): EU01 Godot作者预览消费卡、真实素材核验与 EU02 复用试产 | `c17dfe65dcd628ef161ba8c0d35397ccc3e34408` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#84](https://github.com/kingwangking/ai-adult-game/pull/84) | art(web10): 张铁少年学徒两张独立原画候选与来源/归档门禁 | `319d9d6a06bd26cfc292230013d5c3322f104291` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#83](https://github.com/kingwangking/ai-adult-game/pull/83) | docs(art): 修正量产顺序，先代表性 Godot 预览再扩产（WEB/Codex/dot） | `2e3f5abf7716772da5204cd5cb7d1bc51847f8c5` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#82](https://github.com/kingwangking/ai-adult-game/pull/82) | art(dot): D01 EU01 two verified Library usage derivatives | `984cb4b8839de62f3ee4652931aebf414b5a023d` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#73](https://github.com/kingwangking/ai-adult-game/pull/73) | art(wally): W04/W05 bounded environment pilots and private-original QA | `9aa62e0d2e28921b3284827b0af015ef80b6d0c7` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#72](https://github.com/kingwangking/ai-adult-game/pull/72) | art(web09): source-ground Li Feiyu youth saber identity and raised-guard art candidates | `1f6295301fd2b6733cc26009dc7fee00d4769910` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#70](https://github.com/kingwangking/ai-adult-game/pull/70) | art(web08): Mo Dafu source-bound aged doctor concept and independent work scene | `292544a18b960fc312f1c7d8b2bf117d49dda33b` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#69](https://github.com/kingwangking/ai-adult-game/pull/69) | docs(art): Wally authorized continuous handoffs, W02/W03 evidence and archive receipts | `f73f9605971684d5c9e1e52da4ede25b335830ef` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#65](https://github.com/kingwangking/ai-adult-game/pull/65) | art(web07): CH0065–66 16–17-year-old healer art stage and two independent image candidates | `7f551bed720accc1f1b4f28d2089da747a3ab540` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#60](https://github.com/kingwangking/ai-adult-game/pull/60) | art(web05): source-verified age-14 appearance constraints, ink-style preservation and rejected v3 trial | `7fedbb95fd5f2a30c9e560ed39c2c389618bb130` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#58](https://github.com/kingwangking/ai-adult-game/pull/58) | feat(art): pin, verify, cache and stage art packages | `e346a01718e21ccd8835e62d9e8c60914023a526` | CLOSED / UNMERGED / SOURCE_ONLY |
| [#57](https://github.com/kingwangking/ai-adult-game/pull/57) | art(g08): multistyle independent Firefly scene & portrait variants with Library staging ledger | `fa32868f3a11b98d613592392c7bfd5d62a09162` | CLOSED / UNMERGED / SOURCE_ONLY |

## 3. 去重与复用检查的最短路径

1. 对新的 `S/CH/O/shot/usage`，先查已获批的产品 SRS/Design 与真正的 Owner 图片 Golden Reference（如无则明确 `PENDING`）。
2. 用本表找到旧版 `source/Manifest/Claim`，检查原图可访问、真实字节 Hash、人物年龄/时点、许可、设计/风格版本和真实 Godot Consumer。
3. **同需求/同 Hash 优先复用已知合法原件**；若已证明不符合现行视觉标准，保留失败原因并只重新制作确有缺口的部分。不把两个旧版“final”自动合并为一个新正式版。
4. 已在 `main` 的既有 Godot 资源/执行证据可能已经间接消费了这些资产；若要宣称相同内容已进游戏，必须逐项比对 Source/Package/Asset SHA 和正常 GUI 截图，**不是以旧 PR 合并状态推断**。
5. 原历史分支、PR、附件和受控 Library/Drive 不进行删除或强推；**此回收仅把稳定方法和可发现性带回 main**。历史原图如在私有仓库之外，须后续按原授权核真，不凭 URL 伪造归档。
