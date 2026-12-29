# G08 Gameplay-First — Implement / Evidence Ledger

> **2026-10-20 G0/G1 COMPLETE; G2 INTEGRATION AND FINAL EVIDENCE.** Execution/docs parent is PR #46 exact HEAD `644859ccdf3c8e99a19b0b3dbfa190baac19e1ca`; runtime remains PR #45 exact source `21d47f148720c459cf99645beeaaabaabeb8540e` (no `apps/rpg-godot` difference between those pins). The latest PR #46 review reports no blocking planning findings. The G0 source, gap and interface records are linked below. No CH0100+ source was read or processed; runtime remains frozen at CH0099. This ledger records only local gameplay work, not any separate novel workflow.

## 有证据的起始状态

- 游戏仓库 `kingwangking/ai-adult-game` PR #45 HEAD `21d47f148720c459cf99645beeaaabaabeb8540e`，Draft/Open/Unmerged、基于 PR #44。含《凡人修仙传》韩立 CH0001–CH0099 的可执行摘要/分支、Godot/Host/NPS/Save schema3。
- U4 以治疗、十八岁修炼和御风/罗烟/火弹、彩霞山门冲突、返乡的四段 NPS 场景收束；它们不是 30 个独立可玩原著章节。运行时范围从现在起正式冻结。
- 已记录 Godot 4.7.2 回归 33/33 进程 PASS。上一轮 Reviewer 独立复验 U4 World 23/23、Wind Art 23/23、state migration 24/24；Windows EXE SHA256 `76765B0262123CB967B7B46D38F432B19DD3668BCD342F7136705385C897BAED`、内部 `Run-Internal-Playtest.cmd` 位于 `D:\Dev\Repos\_verification\g07-g08-u4-expansion-4d2882e-20261020\package`。
- **U4 Full GUI movement/combat/Stages/audio/Save→process restart Continue/replay NOT VERIFIED**：两次状态捕获超时，Owner 要求跳过了上一轮 GUI。不得把此历史缺口改写为 PASS；新计划中应尽量形成真实可玩证据，而不是停工逐项请示。
- 原著游戏改编、第三方资产分发权和 Live Agent 仍未解决；书本 raw hash 与 manifest 不一致。**此差异仍 OPEN，但原著全文审计与未来拆书不属于本地 Codex 的 G08 体验攻坚任务**。原文不复制/提交进游戏 Git。
- 上轮独立 Review：https://github.com/kingwangking/ai-adult-game/pull/45#pullrequestreview-5581123010 ，无阻断源码发现、游戏 GUI 体验仍未验证。

## 新计划独立执行结果表（模板；按下方实时账本更新）

| Lane/Wave | 交付内容 | HEAD / Draft PR | 实际测试/GUI | 状态 |
| --- | --- | --- | --- | --- |
| G0 | Experience Gap Audit、复用对照、shared owners、CH>99 runtime freeze | Integrator `0e32f87` | Read-only audit + PR45 regression baseline | COMPLETE |
| G1-A | 连续可探索地图、目标与遭遇 | Integrated | Focused lane and Host regressions recorded below | INTEGRATED |
| G1-B | 敌方行动/受击/伤害、实战修炼与成长 | Integrated; Host wiring is in Integrator branch | Combat runner and U4 Host-flow regression recorded below | INTEGRATED |
| G1-C | NPC 与世界反应、Explore | Integrated | Actor/character lane and world-flow regressions recorded below | INTEGRATED |
| G1-D | 原有剧情视效/音效/动作/镜头/舞台升级 | Integrated | Treatment/raid regressions recorded below | INTEGRATED |
| G1-E | 任务/HUD/操作/设置/存档/Windows QA | Integrated | Input map and UI QA recorded below; Owner GUI remains open | INTEGRATED |
| G2 | 统一实景可玩路线/Windows 内部候选和整合源码 Review | Integrator branch | Full regression, package export and exact-head Review in progress | IN PROGRESS |
| G3 | Owner 集中体验/一次成批修订 | NOT STARTED | NOT RUN | OPEN |
| G4 | CH0100+ 剧情正式游戏制作 | NOT AUTHORIZED | NOT RUN | FROZEN |

> The table above is the planning template only. G0 has now completed; the lane statuses below are the live execution state.

## G0 evidence

- [Source pins](Source-Pins.md): PR #45 reviewed U4 baseline, latest PR #46 planning parent, Godot/runtime/rights boundaries.
- [Experience gap audit](Experience-Gap-Audit.md): code-backed player-facing gaps and reuse decision.
- [Interfaces and owners](Interfaces-and-Owners.md): isolated lane ownership and single-writer contracts.

## Live lane status — 2026-10-20

| Lane | Deliverable | Branch / PR | Tests / GUI | Status |
| --- | --- | --- | --- | --- |
| G0 | Source pins, gameplay gap audit, interfaces/owners | Integrator commit `0e32f87`; source pinned to #45 | Read-only code/doc audit; PR45 Windows regression baseline passed | COMPLETE |
| G1-A | Connected navigable spaces/discovery | Lane `fc625be`; integrated `078a6df` | Lane 79/79; integrated world route/discovery/Continue checks | INTEGRATED |
| G1-B | Tactical enemy combat/cultivation | Lane `1996f26`; integrated `4d8046d` + Host binding `7b49b78` | Lane runner 45/45; U4 Host-flow retry regression now asserts restored movement state | INTEGRATED |
| G1-C | Existing-timepoint NPC reactions | Lane `4be733e`; Host integration `dc8fd26` | Actor 42/42; character 147/147; integrated world flow 103/103 | INTEGRATED |
| G1-D | Existing NPS visual/audio upgrade | Lane `30dba41`; integrated `704c7f0` | Treatment 51/51; Caixia raid 133/133 | INTEGRATED |
| G1-E | UI/action/help/save QA and Windows evidence | Lane `a58f822`; integrated `58eb147` | UI QA 57/57; Windows internal candidate exported; GUI unverified | INTEGRATED |
| G2 | Full integration, regression, Windows internal package | Integrator source `017d0f583e0821c662e67844a04e4a196c1c7931`; PR #47 review fix in progress | Original candidate matrix 35/35; clean-first-import fix and full regression re-run recorded below; Windows GUI remains Owner-open | AWAITING NEW EXACT-HEAD REVIEW |
| G3 | Owner consolidated play/feedback iteration | Open gate | NOT RUN | OPEN |
| G4 | CH0100+ Runtime chapters | Unauthorized | NOT RUN | FROZEN |

每轮证据写明精确输入 SHA、PR/Integrator、玩家可见变化、QA 是否真实 GUI、Godot run exits/assertions、存档隔离/兼容/重放、Windows EXE SHA、素材源/rights、**只按游戏源码已有 CH≤99 人物与剧情一致性做源证据核对；不采集、不生产、不考核 CH0100+ 小说批次工单**。代码合并/公开发行/Live NPC/外部付费仍需独立许可。

## Integrator cross-lane note

- Existing PR45 regression baseline was run on Godot 4.7.2 Windows console from isolated temp profiles: every configured case passed before G08 gameplay edits. Summary: `%TEMP%\g07-g08-ui-qa-ai-adult-game\20261020-143415\summary.txt`.
- The first shared input adjustment removes physical `W` from `ui_up`; FRMWorldLevel already consumes physical `W` for Wind Art, while movement uses the arrow-only `move_*` actions. `Interfaces-and-Owners.md` is the contract; a focused G08 InputMap runner will protect it, and UI help should match it.
- G08 control/map runner passed 3/3; revised UI runner passed 57/57, including W/R/F guidance, live cultivation resources and accessible lower actions. The first combined test exposed the FRM world message panel overlapping the taller UI strip; the Integrator now positions feedback from the live strip bounds, and the integrated world-flow runner passes 103/103. GUI remains unverified; the Windows package is pending.
- G-A exploration persists accepted finds in `DataGame.map_exploration_state` schema 1; the FRM Host rechecks map, authored ID, pending request, and player proximity before saving and rehydrates markers on Continue. The new integrated world-flow runner passes 103/103, covering durable discovery, rejection/duplicate handling, source-routed live NPC dialogue, Host-validated private Explore memory, saved memory hydration, movement, combat dummy progression, and native Continue/replay. Godot shutdown still emits the project's existing non-fatal resource/ObjectDB warnings.
- G-D adds local illustrated cue atlases and camera/focus/audio accents only inside the two existing U4 stages; tests preserve their existing cue IDs and Host settlement boundary. Whole-candidate visual QA remains pending.
- G-B adds a pair of optional CH0099-bounded practice opponents and Host-mounted W/R/F techniques. In the integrated Valley ring, A uses an ephemeral front-facing hitbox while Han has no weapon equipped; the Host handles local retry only. The CH0070–0099 integration runner verifies actual hitbox damage and that practice start/finish/retry do not change campaign, XP, quest, NPC memory or exploration saves.
- Final review found that HP recovery alone could leave a player in the native `death` StateMachine state after a practice defeat. The Host retry now exits to `move`, waits for the existing asynchronous death-state enable/disable callbacks to settle, then explicitly restores player input and clears hurt feedback. The U4 integration runner now causes a real health-controller death and asserts HP/opponent reset, preserved campaign/XP, `move` state, enabled input and cleared hurt state. Current retry-fix result: **29 passed / 0 failed**; full post-fix regression and package evidence are recorded below before the campaign gate.
- The focused exploration audit then caught the optional ring entrance overlapping the existing Valley spring-runoff survey marker (78/79). The Host target and encounter were moved together to a clear lower-right practice area; after that adjustment exploration passed **79/79** and U4 remained **29/29**.

## G2 verification and candidate evidence

- Godot **4.7.2.stable.official.ed1daf0bf**, Windows console, isolated temporary user profile. Final-source legacy regression harness on `017d0f583e0821c662e67844a04e4a196c1c7931`: **35 cases passed / 0 failed**, exact summary `C:\Users\LOCAL_USER\AppData\Local\Temp\g07-g08-ui-qa-ai-adult-game\20261020-151431\summary.txt`. This includes native import, input map, Host/save/NPS, world flow **103/103**, U4 flow **29/29**, UI **57/57**, and the existing CH0001 W1 regression.
- Focused results: G08 combat/cultivation **45/45**; exploration navigation/discovery **79/79**; U4 Host flow **29/29**; NPS performance, Mo transfer aftermath, and mysterious-bottle flows **PASS**. Logs are under `D:\Dev\Repos\_verification\g08-gameplay-first-20261020\targeted\logs`.
- The Integrator audit caught two concrete integration issues before PR review: death retry could leave input disabled, and the optional Valley ring obscured a survey marker. Both are fixed and have focused regression assertions. The Owner elected to skip stalled desktop validation, so no full GUI play, screenshots, captured audio proof, or save→process-restart→Continue session is claimed here; these remain at the Owner gate.
- Windows Debug export from source commit `017d0f583e0821c662e67844a04e4a196c1c7931`: Godot import exit **0**, export exit **0**, embedded PCK, exported runtime headless startup smoke **PASS** (`--headless --quit-after 120`). Desktop GUI startup and full GUI play are explicitly **SKIPPED_BY_OWNER_REQUEST**; no GUI GO is claimed. Package: `D:\Dev\Repos\_verification\g08-gameplay-first-20261020\windows-export\package\G07-G08-Internal-Playtest.exe`; SHA-256 `7bbef94cb5453acf924a1d4c19e9abe0bcc32841cecb9d4dafaf87a7852aa434`. Console wrapper SHA-256 `dc8bfc5f745ccae66462e0e3109d91ea5a75409e37c7817cdc9b209c9e8910eb`. Debug ZIP: `D:\Dev\Repos\_verification\g08-gameplay-first-20261020\windows-export\G07-G08-Internal-Playtest-Windows-x64-Debug.zip`; SHA-256 `e71edcb5bfe2f4292ace4ed501a0f30e11f1b1f819808b43918ed155081315cd`. Manifest marks `INTERNAL_ONLY_NOT_CLEARED_FOR_REDISTRIBUTION` and GUI skipped. Package classification remains private technical validation only; third-party asset distribution rights are unresolved and no public release is authorized.

## PR #47 independent-review remediation — F-G08-47-01

- Review disposition on exact HEAD `3e6e84f4a29a6665343d7ddbec85ffcb9716e1b5`: **CHANGES REQUIRED**, P1 `F-G08-47-01`. A static GDScript preload of `chara-forest.png` failed during a pristine first editor import, before Godot had registered the imported PNG resource.
- Removed the image preload and scene-level atlas reference. `FRMNPCPresenceActor` resolves the source image at runtime after editor import; if the file is unavailable or too small for the four authored frames, it creates an 80×200 four-direction fallback sheet. `frm_npc_presence_test.gd` verifies the missing-image fallback is assigned to the left-facing atlas frame.
- Updated `run-regressions.ps1` so `native-import` copies the project into a new temporary directory while excluding every `.godot` and `.git` directory, verifies the copy starts without `.godot`, performs a real first `--editor --import --quit`, checks the existing parser/load-error contract, and verifies Godot created its import cache. This preserves all 35 matrix cases and does not rely on a warm cache or only the Godot exit code.
- Godot 4.7.2 run at `2026-10-20 15:47:25` local workstation time: **35/35 cases passed**, overall exit 0. The first-import case exited 0, had `parser_error=False`, began with no `.godot` cache, and created one after import. NPC-presence assertions are now **43/43**, including the missing-art fallback. Summary: `%TEMP%\g07-g08-ui-qa-ai-adult-game\20261020-154725\summary.txt`; first-import logs are in that run's `logs/native-import.{stdout,stderr}.log`.
- The clean import still prints the inherited Dialogue Manager editor-plugin `Nil` × float diagnostic; the exact log contains no G08 actor parse/load failure. This pre-existing plugin diagnostic is outside finding F-G08-47-01 and is not hidden by the regression runner. No desktop GUI or Owner play acceptance was performed in this remediation.
- Rebuilt the Windows x64 Debug internal candidate from source commit `ecc946b00f892c2d8f0e72db5832acf180aa8cc2`: import **0**, export **0**, embedded PCK, packaged headless 120-frame startup **PASS**. Per Owner direction GUI startup remains **SKIPPED_BY_OWNER_REQUEST**. EXE: `D:\Dev\Repos\_verification\g08-gameplay-first-review-fix-20261020\package\G07-G08-Internal-Playtest.exe`, SHA-256 `780d5c50cf5cbc3871877d164d339bb14c2185926aed199b0aa61a7542581130`; Debug ZIP: `D:\Dev\Repos\_verification\g08-gameplay-first-review-fix-20261020\G07-G08-Internal-Playtest-Windows-x64-Debug.zip`, SHA-256 `4331586a446ab7f66bac90d502f387df462b94e545f3e011439dee5d9a2ec782`. The package remains internal only; asset distribution rights remain unresolved.
- F-G08-47-01 is implemented on PR #47 and requires a new exact-HEAD independent review. The PR remains Draft/Open/Unmerged; no GO, merge, or distribution is claimed.

## 工作流边界：2026-10-20 最新 Owner 修订

- **本地 Codex G08:** 仅 G0、G1-A/B/C/D/E + G-I、G2、G3 的游戏体验研发/集成/证据。不能领取 G-P/Novel Preproduction 工单，不能使用本计划分配 Agent 提取后续原著数据，不能用小说生产进度决定 Gameplay GO。
- **小说拆书→游戏创作准备:** 可另由网页端持续开展，但需要独立任务/提示词/执行节奏/资料入口；现在**未在此创建或启动**。不与游戏侧共用 PR 交付门禁或执行账本；未来只有在 Owner 再授权时，游戏侧才接收其标准化资产。
- **剧情游戏开发:** 仍冻结 CH0100+ Runtime，直到 Owner 新明确决定。

## G08-W3 gameplay continuation — 2026-10-20

W3 uses the separately reviewed PR #49 runtime base `4ae0acf0de40d877ca569724f8fbe173b59c4946` and PR #50 planning pin `08697bcbcdc76cf5c3173b8c859fd5a617942cf0`; it is a continuation and does not rewrite the historical G0/G1 evidence above. Integrated candidate source commit: `3f6e2a3cf6aca87e63fed6aa7ca571a44b6be7c8` on `codex/g08-w3-gameplay-systems-20261020`, stacked on PR #49. Draft PR [#51](https://github.com/kingwangking/ai-adult-game/pull/51) is Open/Unmerged and awaits independent exact-head review and Owner acceptance.

- W3 A/B/C/D lanes and E/F/I integration are implemented; lane source/integrator commits and exact evidence are listed in [W3 execution ledger](../g08-wave3-gameplay-systems/Implement.md) and [W3 evidence](../g08-wave3-gameplay-systems/evidence/w3-integration-20261020/README.md).
- Godot 4.7.2 clean-cache first import and regression matrix: **44/44 process cases pass**. Integrated assertions include exploration 132, world flow 109, NPC presence 57, combat patterns 30, practice loadout 23 and U4 player flow 35; W3 legacy migration write/Continue 4 and 1 assertions pass.
- Private Windows x64 Debug embedded-PCK candidate: import/export exit 0, responsive startup smoke, EXE SHA-256 `8bc556d0a4bc87aaae2b955c27323bbdc51fcdb151718b1e0d82278e0fdcccb2`, ZIP SHA-256 `e5b7938d9ee542fcf5572a62f9eb950ec508a8e51eb231cab7a21a04b2427297`. This is technical runnability evidence only.
- Full human GUI/audio and end-to-end Owner play are **NOT VERIFIED**. A dedicated process Save→Continue plus read-only NPS replay/save-byte comparison remains an open acceptance item. Independent exact-head review is pending. PR remains Draft/Open/Unmerged; CH0100+ frozen; no GO, merge, public distribution or rights clearance is claimed.

### PR #51 review fix update — 2026-10-20

The exact-head Review's P1 practice death/retry finding is addressed in source commit `d88b2e254ea978e676fb0980bad0ae7f69323c84`. Host recovery now has a retry ID and explicit stable-player acknowledgement; delayed player-disable calls are latest-request-wins, with bounded waiting and scene-exit cancellation. Three new clean-import 44-case matrices passed, each U4 flow 43/43; three isolated-profile U4 retry stress runs also passed 43/43. The current private Windows package was rebuilt from the fix source. Detailed logs and hashes are in [review-fix evidence](../g08-wave3-gameplay-systems/evidence/review-fix-20261020/README.md). The evidence log copies were normalized for trailing whitespace only, fixing the Review's `git diff --check` finding. Fresh independent Review and Owner GUI/audio/save-reopen/replay acceptance remain open.
