# G08 W5/W6 Shared Acceptance, Integration and Evidence Contract

**Planning and integration contract.** W5 integration uses W4 PR #52's exact independently reviewed runtime HEAD `82427a06bdd6d9766f1a6b51199f26df4f074687`; former planning HEAD `8070d675751ae626c38d0e153350001b2944c2cb` is historical. The isolated W5-D lane started from source-equivalent planning head `3a8fc88bc095281ea2a33c96bdffb035684ce676` and must be cherry-picked onto the reviewed W4 base. W6 code base becomes **W5's later exact independently reviewed runtime HEAD**, not W4 nor a docs branch. Capture SHA and Review URL before integration. **W4 technical implementation ≠ GUI/Owner acceptance.**

## G0 | Before parallel coding

- Integrator records repo root, `git status --short`, actual branch, `git rev-parse HEAD`, PR #52 current head, review findings/status, executable Godot version, inherited baseline regression count, original/candidate save schema, real rights/media inventory. Stop claiming reviewed source if HEAD changes after its Review.
- W5 and W6 each have their **own branch/worktree ownership and manifest**; no agent edits local Codex task branches it does not own. Integrator alone may edit common `project.godot`, global/autoloads, `FRMWorldLevel`, input/shared UI, campaign Host, SaveFileManager/DataManager, NPS Conductor, dependency versions and regression master. Lanes own **new isolated scenes/scripts/tests/media** and send narrow integration adapters; coordinate overlapping names and scene resources early.
- Zero local novel processing; independent web `book-dissect` work is NOT a gate, milestone or input. No new CH0100+ files that the game can load, no future Canon/knowledge; any fixture checkpoint is isolated `DEV_ONLY`, explicitly not a real save or normal user route.

## Real player route evidence grades: record separately

| Grade | What happened | What it proves / what it cannot prove |
| --- | --- | --- |
| `NATIVE_UNIT/HEADLESS` | Godot script/scene test returns expected assertions and process exit, on documented exact SHA | Logic/collision/invariant regression; not a real game-camera frame, human input comfort or perceived audio |
| `PACKAGED_HEADLESS` | Exported EXE process boots and exits automatically | Template startup; **NOT** normal GUI player journey, Save/Continue or narrative |
| `WINDOW_GUI_AUTOMATED` | Actual packaged Windows window driven by real GUI input with screenshots/observable state | Visible play route, focus and UI behavior; nonhuman visual/AV or Owner feel unless explicitly observed |
| `WINDOW_GUI_MANUAL` | Actual person completes actions in exported game and files witnessed screenshots/state/checkpoints | True human GUI experience for the tested segment, not whole-game unless complete |
| `OWNER_PRODUCT` | Owner's consolidated direct player feedback and acceptance | Subjective product gate on specifically tested experiences; not proof of redistribution rights |

For every missing grade write **`NOT RUN / NOT VERIFIED`**, plus actual tool timeouts; never invent screen/video, frame rate, ear-tested audio or Owner sign-off.

## W5 minimum player journeys (one packaged candidate)

1. **Real opening** from a fresh private profile: title New Game → opening village/travel with collision/landmarks → family/NPC interactions → existing departure NPS → normal game menu Save → close game OS process → relaunch same profile via actual Windows launcher → normal Continue → verify map, quest, inventory, resources, local Explore and eligible character state → readonly replay → compare save bytes and Host receipts with no duplicate reward.
2. **Real mature encounter** ONLY from a legitimate approved existing CH≤99 save: eligible valley/route → danger telegraph → meaningful fight with W/R/F only if unlocked (if locked use valid basic actions) → defeat/retry or victory with Host-approved results → NPC conversation → existing treatment/raid NPS → save → OS exit/restart → Continue → read-only replay/anti-double settlement. No Debug "future" state as proof of normal progression. If legitimate save unavailable, mark `NOT RUN`, never force flags.
3. **Negative/invariant:** old schema, malformed save (never overwrite corrupt original), interrupted save, device restart, missing optional audio/font, scene unload/reload, focus/pause during attack, dialog/skills/cutscene overlap, stale/misdated character knowledge, no future map/skill unlock and readonly replay remains byte-identical.

## W6 minimum player journeys

- Three different **source-valid optional replay routes** among existing zones/chapters, showing distinct map objective/encounter approach, training/loadout tactic and NPC local response without changing fixed Canon. Explicitly prove *what is player choice vs fixed authored event*.
- Repeat zone entry/exit, explore/discovery, dialogue choice and local memory through cross-process save. Compare at least three state/result vectors (world, battle/resources, personal NPC/Explore); prevent skill/resource farming, extra XP or invented fixed events.
- Retest inherited W5 opening + mature GUI flows or mark newly uncovered GUI limitations OPEN. Failure of real owner GUI again cannot be replaced by scripted simulations.

## W5-D | Stage-local NPS audiovisual acceptance

- Scope is the existing departure CH0001–CH0002, Li Chang treatment CH0070–CH0073, and Caixia raid CH0076–CH0095 stages. Preserve existing story/cue/event IDs and outcomes; do not edit NPS Conductor/Ledger, Host/Save, shared input, story events, or rights records.
- Subtitle entry motion is owned by each stage's existing Godot `AnimationPlayer`/presentation. Captions honor saved text scale and high-contrast preferences. Existing ambient/music and cue/feedback audio route through the project's Music and SFX buses; mute remains legible through captions.
- Pause freezes stage-local subtitle/camera/audio motion; resume continues the same authored beat. Completion, skip, abort, cleanup, scene unload, and same-instance reprepare clear local text, animation, sound playback/pause state, and cinematic overlays. Read-only replay emits only the existing stage outcome and creates no Host checkpoint or reward.
- Focused `NATIVE_UNIT/HEADLESS` commands, run on the integrated exact source:
  - `Godot_v4.7.2-stable_win64_console.exe --headless --path apps/rpg-godot --scene res://tests/nps/frm_performance_runner.tscn`
  - `Godot_v4.7.2-stable_win64_console.exe --headless --path apps/rpg-godot --scene res://tests/nps/frm_li_chang_treatment_runner.tscn`
  - `Godot_v4.7.2-stable_win64_console.exe --headless --path apps/rpg-godot --scene res://tests/nps/frm_caixia_raid_runner.tscn`
- These runners verify scene logic and local lifecycle only. They are not GUI screenshots, an audible mix check, rights review, or Owner audiovisual acceptance.

## Stability/security/product gates

- Clean first import from cache-free copy of **new exact source**; W4 baseline **48/48** regression process cases + every new W5/W6 suite on one imported copy; all exit codes and expected assertions; no ignored parser errors or truthy-only smoke.
- Native tests: collision blocked/unblocked, enemy pattern fairness/death retry, Host resource/equipment authority, NPC identity/time/chapter awareness, read-only NPS idempotency, preferences persistence and target UI focus; state invariant diff before/after playback.
- Windows x64 Debug private export ZIP and executable: exact runtime source SHA, engine/template version, file/package SHA256, isolated saves, profile ownership; compare package tests with source tests without labeling headless as GUI.
- Quantitative measurements where possible: real GUI resolution screenshots 1280×720, 1920×1080, resized-window; measured scene transitions, warmup, p50/p95 frame duration under specified hardware and player path, real Windows working set/private bytes, CPU/objects/timer/audio counts after 30+ min; don't invent FPS or benchmark samples.
- Asset/legal ledger lists provenance, modification license, redistribution caveats for existing and new media; no text-dump of novel, no commercial release/publish. No default online/paid model. AI-off path works with no network or keys.
- Full exact-HEAD independent Review with reproducible evidence; P0/P1 repair and re-Review. Owner GUI/audio product verdict and public rights/merge separate explicit gates.

## Interface and shared-writer rules

- **A owned:** `frm_exploration_map.gd`, new world map art/decors, collision/zone-local props only via Integrator-owned shared scene adapter; no Host direct writes.
- **B owned:** `g08_practice_enemy.gd`-derived specialized enemy/encounter scripts, skills presentation/adapters and focused combat runners; combat transactions remain Host-owned.
- **C owned:** NPC presentation/dialogue options and optional/private Explore reaction adapters at current scene time; Host validates access and writes persistent memory only when authorized.
- **D owned:** stage-local visual/subtitle/audio tracks in existing CH≤99 departure, treatment, and raid stages; focused runner scenes only. No new story events/media, Conductor/Ledger/Host settlement edits, or rights claims.
- **E owned:** local UI components, menus, in-scene goal/skills, focus/theme/rules testing; global theme, start screen and Save menu integration through I.
- **F owned:** independent verification scripts, player-flow harness additions, export/soak/perf/rights evidence, no optimistic replacement of baseline scripts.
- **I owned:** all shared world/Host/NPS/Save/global UI/main test harness integration, native Windows Debug build, technical evidence/PR, final Review request, blocker remediation.

When a lane needs a shared file, submit a narrow tested patch/interface proposal rather than concurrently writing it. Reject undocumented new schema keys or source/scene IDs.

## Stop conditions

A wave is **source-implementation complete** only after its integrated Godot app, tests/evidence and exact-HEAD review show no blocking P0/P1. Product GUI, subjective audiovisual quality, provenance and rights are individually tracked, not silently declared complete. W6 can start from W5 reviewed source while Owner GUI remains unresolved, but both PRs must explicitly carry unresolved inherited gates until genuinely proven.
