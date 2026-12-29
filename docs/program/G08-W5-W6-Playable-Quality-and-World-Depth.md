> **历史 Program 快照（H，2026-10-31 归类）**：下文 2026-10-17～23 的“当前/最新/GO/立即执行/旧 PR Draft”只在原日期有效，**不再授予新批次、子 Agent、工作树或自动生产权限**。今日产品与 Owner 有效决定见 [CH0001–0010 SRS](../product/game-design/REQUIREMENTS.md)；本次任务/Claim/实际状态见 [项目 Context](../../governance/project-context.md)与实时 GitHub。内容保留作为历史方案或经审核的方法参考。

# G08 W5–W6 · Two Next Mega-Waves After W4

**Planning authority:** Owner request 2026-10-21: W4 implementation completed and currently under independent Review; fully plan the next **two** local-Codex game-experience mega-waves before dispatch. **This document is PLANNING ONLY**, not a Codex command, tested implementation, merged feature, or W4 approval.

**Planning source pin (verify again at kickoff):** [W4 PR #52](https://github.com/kingwangking/ai-adult-game/pull/52), Draft/Open/Unmerged, HEAD `8070d675751ae626c38d0e153350001b2944c2cb`; runtime/source `f48278060f684ec57f5e9eb0fbf00031c49dcf2f`. Its base W3 [PR #51](https://github.com/kingwangking/ai-adult-game/pull/51) HEAD `1794dca1d407f82bfdba72d5d8516cd5356f5b1e`. **The W4 exact-HEAD external Review is ongoing, NOT approved by this plan.** If #52 gets a fix/HEAD change, the W5 Integrator must repin its *new, independently reviewed exact functional HEAD*, not infer that `8070...` remains valid. W6 similarly repins W5's independently reviewed integrated runtime, not this planning branch.

## Non-negotiable current product/architecture boundaries

- Single-player **《凡人修仙传》韩立** Godot 4 game, playable original story cap **CH0001–CH0099**. Existing scenes/Stage/Canon/quest/permissions only; neither wave creates CH0100+ runtime material or invents alternate fixed Canon outcomes. CH≤99 is a source/time ceiling, **not proof of 99 separately completed chapter experiences**.
- **Local Codex is GAME EXPERIENCE ONLY**: movement, maps, combat, cultivation, NPC state/presentation, Godot UI/NPS/media, Save/Continue, Windows QA. No local novel chapter processing, book extraction, future story packs or requests/tasks for the separately operating web-side `book-dissect` upstream. Do not schedule it as a dependency.
- Keep tested **Godot 4.7.2**, existing game project, **Host is the only Canon/resource/XP/reward authority**, original SaveFileManager/FRMCampaignState/DataManager and NPS Conductor/Ledger for author-approved Stage. NPC utterances/intents have *no* authority to rewrite past events, reveal future information or inject arbitrary source knowledge. **AI-off game must remain fully playable**; no paid/live provider by default.
- **Internal Debug development only.** No automatic release/merge/main pushes, no publication of original novel text/third-party media, no claim of licensed adaptation or Owner product GO. When the Owner hasn't observed GUI/audio, write `NOT VERIFIED`; headless tests, normal-renderer crops and packaged headless boot are different evidence grades.
- Parallel large-grain A–F feature lanes and **one** W?-I integrator, with narrow single-writer shared core; every lane has owned paths, interfaces and native negative tests. Independent exact-HEAD Review after integration and fixes. Source quality Review may allow next development wave even when Owner GUI approval is outstanding; product/release gates are **not waived**.

## Where W4 actually ended; prioritize the gap, not repeated polish

W4 #52 delivered **48/48** clean-import native regression processes, **30-minute NPS cleanup soak** (1,727 cycles / 1,800.472s, node/audio counts stable), procedural Valley/mountain map-art crop difference, W/R/F combat/UI refinements and Windows x64 Debug private ZIP (five isolated **headless** package boots, median 1,545ms). This is useful technical progress but **not a complete real GUI product pass**. Remaining W4 and W3 inherited gaps are:

1. A real packaged Windows GUI player's opening route and legitimate mature CH≤99 route, across **two real OS processes**, Save→exit→normal Continue and readonly replay; previous opening-only GUI record doesn't prove later cultivation/Explore state, and subsequent late-state capture attempts timed out. Debug fixture fast-forward is **not** a legitimate player journey.
2. Normal **world-camera** framing/HUD and actual Chinese type legibility, keyboard/focus at 1280×720, 1920×1080 and resized window. W4 camera crop tests explicitly did **not** verify world-camera view. Actual speaker audio, scene rhythm, fight feel, FPS/memory and 20–40 minute comfort lack reliable GUI evidence.
3. Residual UID fallback/empty translation resource notices, 2 ObjectDB + 1 resource-in-use shutdown notices; do not blindly eliminate by suppressing logs. Rights and asset provenance remain unresolved; these are release blockers but should not idle engineering.

See [W4 product audit](../execution/g08-wave4-productization/W4-Product-Audit.md), [W4 Implement](../execution/g08-wave4-productization/Implement.md) and the [W3/W4 shared acceptance](../execution/g08-w3-w4-shared/Acceptance-and-Interfaces.md).

## Two large work waves with sharply different player outcomes

| Wave | Core product milestone | New player-visible gain | Non-substitutable proof |
| --- | --- | --- | --- |
| **W5: Continuous Play & Honest Acceptance** | Turn individually tested W4 features into **one navigable, observable, recoverable packaged game**, with opening + eligible later routes actually playing through Windows | Reliable onboarding, route transitions, battles/gear, in-scene NPC/NPS, readable overlays, meaningful saving/return, trustworthy fallback/error state, coherent art and input | Windows GUI two-route evidence; isolated profile and real Save→OS exit→Continue→readonly replay where genuinely run; actual camera/screens/AV observations separated from scripted/Owner evidence; measured diagnostics and full clean-import suite |
| **W6: World Depth & Replayable Agency** | Within **already existing CH≤99 story and geographic envelope**, expand optional off-mainline gameplay agency, differences between encounters/areas, character/local-world responsiveness and authored offline presentation **without changing Canon** | More distinct location loops, tactics/build choices/defeat-retry, locally persistent non-Canon NPC reactions and activities, richer multi-aesthetic authored performances, consistent UX across repeat/return | At least **three** genuinely different integrated legal gameplay routes across existing maps; true state persistence/anti-farming and knowledge/age gates; repeated revisit/branch/respawn tests, actual Windows candidate and honest GUI/audio status |

**Ordering:** W5 complete independent *source* Review and P0/P1 remediation → W6 source intake; W5 GUI/Owner acceptance outstanding **does not automatically block W6 coding**, but remains explicit product GO/open. Both plans can be finalized now. **W5 is not merely another QA wave:** it contains substantial navigation, encounter, HUD, presentation and error-recovery integration driven by real-player flow. **W6 is not a rewrite:** optional loops reuse original code and pre-existing story objects.

## Mature code reuse / dependency discipline

| Proven starting code to reuse | Primary owner | Intent |
| --- | --- | --- |
| `apps/rpg-godot/scripts/frm/frm_exploration_map.gd`, `frm_map_art.gd`, `FRMWorldLevel`, current collision/spawn/Camera2D | W5/W6-A and Integrator | Routes, legible encounter locations, collision-aware exits, landmark/hinting; do not fork map state |
| `apps/rpg-godot/entities/enemies/g08/g08_practice_enemy.gd`, `G08CultivationCombatAdapter`, existing CharacterEntity/StateMachine/HealthController/HurtBox | W5/W6-B | Action timing, enemy tactics, skill/status/resource feedback and safe training encounters |
| `frm_npc_presence_actor.gd`, existing Dialogue Manager, Host-scoped character/Explore state | W5/W6-C | Legitimate present-time relationships, constrained dialogue and local memory; optional offline scripted simulation only |
| Existing NPS `NPSConductor/NPSStage/Ledger`, `frm_caixia_raid.gd`, treatment/departure stages | W5/W6-D | Authored offline staging/camera, animation/cue/audio layering and readonly replay |
| `DataManager`, `SaveFileManager`, `FRMCampaignState`, `start_screen.gd`, journal, UI theme/prefs | W5/W6-E/I | Normal Save/Continue, old/corrupt-save handling, focus/resolution/UX; only I writes shared Save/Host |
| `apps/rpg-godot/tools/test/run-regressions.ps1` and W4 48-process cold-import harness | W5/W6-F/I | Extend baseline with new negative tests; don't use a parallel green-only runner |

**Reference implementations worth reading, NOT auto-importing:** Godot 4 official [godot-demo-projects](https://github.com/godotengine/godot-demo-projects) for 2D navigation, animation, UI/pause/audio; [GDQuest godot-open-rpg](https://github.com/GDQuest/godot-open-rpg) for encounter/quest modularity (inspect Godot/API version and license before reuse); the **already integrated** Dialogue Manager/NPS for existing authored flow. Prefer native `CharacterBody2D`, `TileMapLayer`, `AnimationPlayer`, `AudioStreamPlayer2D`, Control focus, Canvas/Camera2D and existing scene code. Do not introduce a second dialogue framework, AI orchestration framework, RPG backend or unverified plugin/version drift. External snippets/assets require pinned origin/version/license and exact test, not raw verbatim import by default.

## Execution checkpoints / no false GO

```text
W4 #52 at 8070d675... [Draft / Review in progress / GUI unverified]
    └─ P0/P1 fixes & fresh exact HEAD Review (if any; no assumption of success)
          └─ W5.0 source intake + physical Windows player-path audit
                ├─ W5 A–F full large functional packages (parallel)
                └─ W5-I single writer: actual integrated game + GUI/Windows evidence
                      └─ W5 native/packaging & Review; GUI/Owner acceptance separately recorded
                            └─ W6.0 repin independently reviewed W5 code & W5 limitations
                                  ├─ W6 A–F expanded optional player agency (parallel)
                                  └─ W6-I integrated routes/state/renderer/Windows
                                        └─ W6 fresh Review, genuine GUI/play evidence,
                                           Owner product & rights remain separate gates
```

**历史阅读路线（仅供来源追溯，不是现行启动命令）**：[W5 Spec](../execution/g08-wave5-continuous-play/Spec.md) → [W5 Plan](../execution/g08-wave5-continuous-play/Plan.md) → [W5 当时的 Codex prompt](../execution/g08-wave5-continuous-play/LocalCodex-Task.md)。W6 文件**不在本次 main 目录中**，按已实际验证的 Git 提交固定引用：[W6 Spec@9f2b9c36](https://github.com/kingwangking/ai-adult-game/blob/9f2b9c36a6cc7409bf87f8c6a92b75fcd6c8640d/docs/execution/g08-wave6-world-depth/Spec.md) → [W6 Plan@b8b9012c](https://github.com/kingwangking/ai-adult-game/blob/b8b9012cf8c36997d3606d17a053539b12349776/docs/execution/g08-wave6-world-depth/Plan.md) → [W6 Codex task@b366238b](https://github.com/kingwangking/ai-adult-game/blob/b366238b48dc80748b7dfabcd49b4ef7e4c430a6/docs/execution/g08-wave6-world-depth/LocalCodex-Task.md)。[共用验收矩阵](../execution/g08-w5-w6-shared/Acceptance-and-Interfaces.md)记录的是历史合同。**旧计划不自动派单、不启动本地 Codex。**
