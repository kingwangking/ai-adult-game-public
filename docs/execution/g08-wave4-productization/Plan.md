> **历史本地 Codex 启动/执行工作单（H，2026-10-31 归类）**：旧 START/LocalCodex/Plan 的命令语气只属于当时的 G08/R2R 项目状态；**不得执行为当前指令，也不得创建 Agent/Worktree、重启暂停的旧任务**。必须以 [项目 Context](../../../governance/project-context.md)→[当前获批准的产品要求](../../product/game-design/REQUIREMENTS.md)→Owner 实时任务/Claim 重新定界，既往 PASS 仅对原 Source/Package 有效。

# G08-W4 Detailed Large-Batch Execution Plan

Parent [Master](../../program/G08-W3-W4-Gameplay-and-Productization.md), [Spec](Spec.md), [Shared interfaces and QA](../g08-w3-w4-shared/Acceptance-and-Interfaces.md). **W4 can be fully planned now; do not execute W4 integration on #49 W2 or the W3 documents.** Runtime begins from the **exact independently source-reviewed W3 candidate** with all P0/P1 remediations, which local Codex will pin at execution time.

## W4.0 — W3 intake, player-fidelity backlog and restricted source inputs

**Execution intake completed 2026-10-21.** The exact base and source-review relationship are recorded in [W4-Source-Pins](W4-Source-Pins.md). The W3 E4 late-state GUI gap remains open and is not represented as a runtime-source blocker; W4 GUI evidence must be collected independently.

1. Verify W3 PR/source commit, Review URL, cold-first-import test, Windows ZIP SHA and player route. Reconcile interface ownership/IDs with existing G08 original World/Host/Save/NPS, preserve CH≤99. If W3 GUI was skipped, its product-quality gaps are **OPEN** but not assumed source blockers; perform UX audit from screenshots/scene/harness safely without claiming actual human feeling.
2. Sample 2–3 source-valid current zones/event routes only, build a **product storyboard + functional UI flow** with state at each stage: title → early onboarding → source-approved mature training/encounter → NPC → existing NPS stage → Continue. Playback never grants later powers/knowledge early; QA checkpoint clearly DEV_ONLY and isolated.
3. Source/audit all proposed visuals/audio/fonts/texture rights: prefer own authored procedural compositions and current project assets; import external media only after actual license/version/source & distribution compatibility. No raw novel text shipping.
4. Measure baseline to set grounded performance targets on representative Windows hardware: Godot 4.7.2 startup, frame timing, memory after map transfer/repeated NPS, audio counts, normal title/Continue. Track provenance/target, no arbitrary global FPS promise.
5. Assign one W4-I shared Integrator; isolate lanes, agree stable map/NPS/Host IDs. Output `W4-Product-Audit.md`, `W4-Storyboards.md`, `W4-Media-Rights-Register.md`, `W4-Perf-Baseline.md`, `W4-Source-Pins.md`, tests and owners.

## W4.1 — large parallel functional packages (not endless loose cosmetics)

**W4-A Environment & camera art**
- Current landscapes/props/character visibility in Valley and battle/route stages: scene-specific atmosphere, depth, readable paths and physical collision. Use `TileMapLayer`/`CanvasItem`/`Camera2D` and project-authorized assets if appropriate, but do not replace tested `FRMExplorationMap` source routing.
- Complete alternate entry and traversal with real 2D on-screen distinction, camera safe zones, no hidden objects behind decorations, deterministic graceful low-spec fallback. Give W4-I narrow scene hook and own scene assets/tests.

**W4-B Combat feel, animation and resource timing**
- Refine `G08PracticeEnemy` telegraph/attack/evade/counter state transitions and `G08CultivationCombatAdapter` animations/AudioStreamPlayer2D with transparent effects, controlled hit pause/screenshake only if accessibility permits. Confirm frame delta under slowdown and save/restart.
- Tests normal/delayed input, focus switching, pause/scene unloading, death and replay, no phantom or duplicated hit, mana/stamina/health match actual Host data. Keep non-Canon training no source story reward.

**W4-C Character/NPS authored staging**
- Upgrade 2–3 selected **existing** treatment/raid/departure or early story NPS scenes (e.g. `frm_caixia_raid.gd`), add character blocking, camera rhythm, subtitle timing, audio layers authored from project-safe assets, independent on/off audio accessibility.
- Reuse `NPSStage`, `NPSConductor`, cue helper and ledger. No new Canon Event; NPS only stages accepted receipt. Skip/abort/readonly replay must never keep audio/tweens/input or trigger additional Host settlement.

**W4-D UI/Onboarding**
- Build in-game guide/onboarding without inventing a new stage, context tooltips anchored to real W/R/F unlocks, current target/Journal/gear/quest feedback, focus-safe dialogue and large-font/Chinese-friendly controls. Clarify arrow movement/A/E/Q/W/R/F with pause/help, no W-as-up instruction.
- Test resolutions, focus/tab order, menu keyboard-only complete normal journey, invalid Continue preserved recoverably, settings/audio mute persistence and no hints to skip required player mechanic.

**W4-E Native test/perf/save operations**
- Extend **existing** `run-regressions.ps1` after clean import, with end-to-end schema migration, representative automated input loops, death/respawn, world, NPC, NPS skip/replay and 30m tech soak if technically feasible. Evidence should identify actual uptime and counters rather than assert "all stable" from headless done flags.
- Native Windows embedded-PCK internal build from exact final source; separate AppData/saves, startup and packaging hashes. Include optional screenshot/audio/video evidence only if actually captured; tool timeouts/skip = NOT VERIFIED.

**W4-F Product QA + Owner feedback staging**
- Prepare 2 honest playable walkthroughs: beginning and existing later skill practice/raid, with shortcuts marked developer-only. Owner's one consolidated GUI/AV session yields actionable top usability/perceptual issues. If no human test, present limitations honestly without inventing play-session ratings.
- Batch prioritize accessibility, control, readability, multimedia effect, 10–30% quality-perceptual improvements as *measurable observed differences* only when evidence; no per-button Owner review.

**W4-I Integrator owns all shared core**
- Only I edits `project.godot`, global theme/input if shared, `FRMWorldLevel`, Player global systems, Save/Host/CampaignState, NPS Conductor, menus/scene routing, release manifest/evidence. Accept reviewed lane PRs/commits with tests, small adapters, no new framework.
- Maintain two cumulative play routes and a shared no-future-story/no-duplicate-reward regression. Track issue cause and exact commit as P0/P1 vs product P2/visual P3.

## W4.2 — full integrated technical validation (one candidate, not scattered demos)

- Full clean first Godot import with no hidden `.godot` cache. Run **all W2 40 existing processes + added W3 + W4** on exactly that imported copy; record true count, statuses and exit codes. Avoid counting tests with no native path/assertions as hard proof.
- Re-run W3 route/world/combat/cultivation/NPC tests against realistic operating state, content time gates and collision. Check export integrity and no use of key/resource not unlocked.
- Run Save/OS process exit/normal Continue, old/current schema/corrupt-file recovery, authorized character knowledge, NPS read-only replay unchanged durable bytes. **Scripted process test ≠ manually operated GUI save/reopen**, keep both fields.
- Stress stage transitions, repeated NPS skip/replay, respawn and paused menu: no leaked timers/audio/node counts across repeat; record actual memory and FPS profile when possible with environment and measurement.
- Build private Windows Debug ZIP/EXE, log compiler/parser warnings, source and SHA checks; release/rights gates separate from Windows technical gate. PR Draft/Open/Unmerged and exact HEAD source Review after batch fixes.

## W4.3 — Owner one-stage concentrated player/AV acceptance and batch feedback

- Present Windows internal packaged candidate, starter route and later encounter/scene route, controls/expected state, known unverified list, evidence and process reproducibility. **Ask for one concentrated product experience, not micro-approval of each hotkey**.
- If Owner GUI time unavailable or tools timeout, do not claim graphics, audio, long game comfort and usability accepted; product gate stays **OPEN**, report `GUI_NOT_VERIFIED`, `AUDIO_NOT_VERIFIED`, etc. Engineering work may continue, no forced freeze.
- Fix P0/P1 independently with exact HEAD re-review; group performance, UI, presentation and gameplay balancing feedback into 1–2 larger iterations without rewrites. Owner product GO and main merge/public publication/right clearance are separate explicit decisions.

## W4 output contract

`W4-Product-Audit` and before/after art/UX evidence if captured, storyboard and rights register, exact source+Godot+asset commits, source/role/age/story-range evidence, native regression table/process exits, real gameplay trace where allowed, Windows build manifests/hash, issue ledger and code Review. No CH0100+ content or local Codex novel-data work.

**W4 status (2026-10-21):** PR #52 independent review found P1 `F-G08-52-01` in nullable process-exit capture. The harness fix is committed as `72e478f`; a real marker+exit-7 process and a missing-exit predicate case both fail as required. The corrected runner then completed a fresh no-cache 48-case matrix: 48/48 pass, 48/48 exit codes explicitly captured as 0. W4 gameplay source is unchanged. New exact-HEAD independent review is pending. GUI/Owner acceptance, exported-package Save/Continue, and distribution rights remain open; W4 remains an internal candidate. See [Implement](Implement.md) and the [P1 remediation evidence](evidence/p1-exit-capture-20261021/README.md).
