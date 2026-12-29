> **历史本地 Codex 启动/执行工作单（H，2026-10-31 归类）**：旧 START/LocalCodex/Plan 的命令语气只属于当时的 G08/R2R 项目状态；**不得执行为当前指令，也不得创建 Agent/Worktree、重启暂停的旧任务**。必须以 [项目 Context](../../../governance/project-context.md)→[当前获批准的产品要求](../../product/game-design/REQUIREMENTS.md)→Owner 实时任务/Claim 重新定界，既往 PASS 仅对原 Source/Package 有效。

# G08-W5 Plan — One Mega-Batch for Genuine Continuous Gameplay

[Spec](Spec.md) · [Master](../../program/G08-W5-W6-Playable-Quality-and-World-Depth.md) · [Shared QA](../g08-w5-w6-shared/Acceptance-and-Interfaces.md) · [Codex Task](LocalCodex-Task.md). This plan is **ready to hand to local Codex after W4's source Review**, not executed by the web planning agent.

## W5.0 — One rapid real-facts intake (Integrator; no implementation until source accepted)

1. Inspect W4 [PR #52](https://github.com/kingwangking/ai-adult-game/pull/52), its newest exact HEAD, full independent Review findings/status, changes from known runtime `f482780...`, Review fix evidence and native/package SHA. If P0/P1 pending, defer coding against outdated state (docs can be prepared). Source Review closed `#52` is an **implementation source gate**, not an invented Owner GUI GO. Unmerged ancestry means local Codex uses branch/worktree from W4 reviewed exact commit; do not treat `main` as containing all W4 features.
2. Read W3 late Save→OS exit→Continue gap and W4 integrated evidence, Owner Playtest Guide, the native 48-case harness. Map which actual user route sections were visibly tested, which only automated, and which are **OPEN / NOT VERIFIED**. Sample existing opening and mature content only inside CH≤99.
3. Trace actual `project.godot`, `FRMWorldLevel`, `frm_exploration_map.gd`, `frm_map_art.gd`, `g08_practice_enemy.gd`, `G08CultivationCombatAdapter`, `frm_npc_presence_actor.gd`, NPS treatment/raid/departure scripts, `start_screen.gd`, journal, `DataManager`, `SaveFileManager`, test master. Record authorship/asset provenance, current map exit/quest/Canon IDs, Save schema, per-actor timepoint.
4. Draft two **real normal-player route cards** with actions/expected screenshots/state and one negative corrupted-save route. Identify legitimately accessible later save/checkpoint if available; if none, separate DEV_ONLY fixture tests from human route. Measure present input/render/perf baseline before setting numerical improvements. Agree lane-owned paths, I-only shared files, integration contracts.

**Output:** `W5-Intake-and-Routes.md`, `W5-Source-Pins.md`, `W5-Owner-Playtest-Cards.md`, `W5-Media-Rights.md`, `W5-Perf-Baseline.md`, existing evidence delta and native test list. All are to be created during execution; planning has not completed them.

## W5.1 — Six substantial parallel features, NOT six cosmetic patches

### W5-A | World pathfinding and legitimate exploration
Deliver two connected existing-zone normal play routes, scene-safe exit markers, collision-based usable landmarks, objective target presentation, camera-safe boundaries and return to map without softlock. Refactor only *owned* `FRMExplorationMap`/art child scripts/scenes; keep Host map transfer in I. Test direct movement collision, wrong-edge blocked, return spawn offset, obstructed E target and scene resumption after Save→Continue. Reuse native Godot 2D collision / Camera2D / TileMapLayer where proven compatible; no new nav plugin.

### W5-B | Real combat loop, feel and recovery
Build a balanced **source-permitted** encounter chain: obvious windup, real hit/evade/counter costs, health/danger/status feedback, fair death/retry, enemy reset after zone reload. W/R/F and practice loadouts come from existing Host-approved character state; no arbitrary grant. Test attack buffering under bad frametime/pause, duplicate hitbox events, method-forbidden technique, mobile movement into collision, defeat/retry leading to normal play. Own enemy/encounter scripts and focused runner; I handles authoritative Host transactions.

### W5-C | NPC visibility, response and personal progression
Place/use valid existing NPCs in normal route with interaction indicator, actor state and scope-valid dialogue, bounded local Explore outcome and reversible UI feedback. Offline scripted dialogue path is mandatory; no model API dependencies. Test present/missing/late state, map position/range, focus changes, stale state, re-entry, saved private memory, no Canon rewrite, repeated interaction/reread rewards. Reuse existing Dialogue Manager and scoped NPC presence.

### W5-D | NPS choreography, accessible sound and subtitles
Improve only the existing departure (CH0001–CH0002), Li Chang treatment (CH0070–CH0073), and Caixia raid (CH0076–CH0095) stage-local presentations. Use the existing illustrated/drawn beat compositions, short `AnimationPlayer` subtitle entrances, saved text-scale/high-contrast preferences, and the existing Music/SFX buses. Keep cue/event IDs and story outcomes fixed. Stop and clear local audio, subtitle motion/text, and cinematic presentation on completion, skip, abort, cleanup, and reprepare; pause/resume preserves the active beat and freezes/resumes its local motion. Keep NPSConductor/Ledger and shared input/player restoration I-owned. Run the three focused runner scenes for large text/contrast, audio routing, pause, terminal cleanup, and read-only same-instance replay. Headless runners do not count as GUI/audio/Owner evidence; capture actual screenshots/audio only when available. Reuse Godot `AnimationPlayer` and existing buses, not another video/NPS engine.

### W5-E | Coherent UI and Windows Save/Continue
Deliver contextual first-action prompts, journal objective/outcome, skill lock/resource/gear visibility, keyboard focus and pause menu, Chinese glyph/wrap and legitimate Save/Continue UX including invalid save recovery. Keep existing control map; W is a technique, **not** an up-direction instruction. Test real keyboard-only path, dialog/menu input eating, scaling and window resizing; use existing Godot Control/Theme and Save logic through I.

### W5-F | Quality instrumentation and player packaging
Extend (not replace) existing `run-regressions.ps1`: clean first import regression suite, integrated actual-action runner, explicit two OS process Save/normal Continue/readonly replay, negative malformed/old save and OS package startup. Windows private Debug ZIP with source SHA, ZIP sha, authorized asset audit and isolated profile. Try real exported GUI session(s) with evidence/screens; record unresolved capture timeout rather than automating a fake PASS. Collect same-hardware frame-time/memory/scene cycles with reproducibility; investigate W4 ObjectDB notices and UID fallback before triage. Focused soak and clean shutdown tests.

### W5-I | Single-writer source integrator
Integrate lane packages only after owned tests. I alone patches `FRMWorldLevel`, SaveFileManager/DataManager, Host approval/bounds, NPS Conductor/Ledger, `project.godot`, common input, start screen/global theme, root scenes and master regression. Resolve shared change via narrow adapter. Run incremental integration smoke after each lane, then the **entire** clean-copy harness; keep one definitive runtime commit and package manifest. Review failures are fed back to the owning lane as a batch.

## W5.2 — One actual integrated Windows game, not disconnected demonstrations

**Matrix:** baseline W4 clean-cache **48 native process cases** + all W5 focused cases under same source/import; Windows Debug build/relaunch; opening + eligible later player state; old/corrupt saves and interrupted write; character age/knowledge/skill locks; movement focus and GUI route; NPS Stage skip/readonly replay; inspect OS exit codes and actual differences, no duplicate earned receipts.

**GUI/AV labels:** Save→OS process exit→Continue must actually use the packaged window and same isolated profile if claiming GUI PASS. The exported template may reject `--scene`; do not extrapolate `--scene` test success into the EXE. Use legitimate in-game UI and record screenshots/time/sha; if Windows automation screenshot repeatedly times out, stop unsafe input and mark NOT VERIFIED. W5 code completion is never a silent Owner GUI verdict.

**Performance/rights:** Per exact candidate machine/method record wall time, Godot FPS frame sampling in playable map, process working set/private bytes (reject implausible values), input delays/audio/timer/node count over 20–40min/30min soak if actually executed, original and third-party licensed media list, leftover warnings and artifact hash. Do not quote unsupported “60fps PASS”.

## W5.3 — Review and handoff into W6

1. Submit one W5 Draft implementation PR, exact functional source SHA/pack hash; independent Review of changed source, tested code identity and safety. Fix all blocking P0/P1 with exact-HEAD recheck. Keep W4 Review status separate.
2. Preserve a consolidated owner game feedback worksheet, two route cards, actual screenshots/logs and truthfully OPEN fields. Only Owner can provide aesthetic/comfort/product GO; no auto PR merge or media publishing.
3. W6 may start on **latest independently reviewed W5 runtime source after P0/P1 remediation**, even if Owner GUI wasn't available; W6 intake must explicitly carry the unverified player issues without repeating W5's mistakes. Don't reassign book upstream as a W6 dependency.

## Completion and no-go

Deliver real source+tests for A–F and I, rigorous exact SHA evidence, normal player routes when physically run, private Debug app, ready-to-review PR, unresolved defects list and a W6 source pin. Do **not** call W5 `OWNER_ACCEPTED` or `RELEASE_GO` absent real evidence/permission. If final source Review blocked, do not integrate W6 code on that candidate.
