# G08-W5 Spec — Continuous Windows Player Experience & Honest GUI Acceptance

**Status: EXECUTING from the exact reviewed W4 source; integrated campaign, GUI/Owner acceptance, rights review, and final source Review remain OPEN.** W4 [PR #52](https://github.com/kingwangking/ai-adult-game/pull/52) is Draft/Open/Unmerged at reviewed runtime HEAD `82427a06bdd6d9766f1a6b51199f26df4f074687`; its latest exact-head technical review closes P1 F-G08-52-01 with no blocking source findings. W5 integration starts from `a0557a9b4eecb9de5ec82275cd003f27e54dc548`, which has that reviewed runtime as ancestor with W5 plans layered on top. Lane D's isolated planning-based branch used source equivalent to the reviewed W4 runtime; see [W5 Implement Ledger](Implement.md) for progress and open gates. This source gate does not grant Owner GUI/product acceptance or merge/release authority.

[Two-wave master](../../program/G08-W5-W6-Playable-Quality-and-World-Depth.md) · [shared evidence](../g08-w5-w6-shared/Acceptance-and-Interfaces.md) · [W5 Plan](Plan.md).

## Product outcome

Make existing CH0001–CH0099-scope Godot RPG into a connected, understandable, actually navigable **Windows game session** instead of a bundle of headless passing route scripts. **Two coherent legitimate play flows**: opening from New Game and later eligible training/NPC/NPS; player should reach goals without developer console, understand target, threat, W/R/F unlock/resource cost, and continue/replay safely across a true Windows process restart.

**Do not claim all 99 chapters individually playable:** this extends *already implemented selected CH≤99 zones/events*. Player is 韩立, existing Canon preserved; do not import novel content or create CH0100+.

## W5 major systems (all player-facing and testable)

| Lane | Scope and game artifact | Critical behavior / acceptance |
| --- | --- | --- |
| **A / Continuous navigable world** | Revise existing Valley, road, village/town exit presentation and collision via current `FRMExplorationMap`, `frm_map_art`, `Camera2D`; explicit in-world landmark, visible usable exit, safe spawn and route objective; return paths | Full real input from start to meaningful travel; neither decorative art nor camera occludes target/exit, no one-way softlock; exact route IDs unchanged; capture actual camera viewport, not just crop |
| **B / Combat+training player flow** | One approachable on-route real encounter and one existing valid mature practice/raid challenge with differentiated telegraph/evade/counter, controlled resource drain, hit/defeat/restart feedback | Frame/pause/focus or OS process boundaries don't duplicate damage, resources, XP or quest receipt; no early W/R/F / later-state capability injection; real danger communicated |
| **C / Situated NPC participation** | In-world readable E/range/focus interaction and current-time NPC reaction, offline personal Explore memory visible after legitimate saved return; existing Dialogue Manager, `FRMNPCPresenceActor` | No future knowledge/omniscience, no NPC writing Canon, repeated interaction doesn't duplicate reward, NPC remains available at valid map/time, AI-off path complete |
| **D / Authored NPS and offline audiovisual flow** | Existing departure CH0001–CH0002, Li Chang treatment CH0070–CH0073 and Caixia raid CH0076–CH0095: stage-owned subtitle entry motion, accessible caption presentation, existing Music/SFX routing, and terminal/replay cleanup; no new story events | Captions respect saved text scale and high contrast; pause freezes subtitle/camera/audio motion and resume continues the same beat; mute, skip, abort, unload, and same-instance prepare/readonly replay leave no ghost audio, stale caption, or active local animation; existing NPS lifecycle and Host outcomes stay unchanged; source-trace media rights |
| **E / Playable UX and persistence** | Title→objective→map/journal→skill/gear→NPC/story→pause/settings→Save→Continue journey with keyboard-only accessible focus, Chinese text + multiple resolutions and explicit invalid save recovery | Never overwrite damaged save, never show Continue on invalid-only save, controls match real input (W=skill, not move-up if project uses that), settings survive process exit |
| **F / Authentic Windows QA, telemetry, packaging** | One coherent clean-import regression; actual packaged Debug launcher with isolated profile; screenshots/screen state, separate process replay, import/resource error and shutdown investigation, measured UI/FPS/memory/soak where available | Real GUI/manual/Owner grade accurately separate from headless. W4 inherited 48/48 baseline + new cases; preserve errors, full exit codes + test SHA, no invented FPS or screenshot |
| **I / Single integrator** | Only writer to Host/Save/Conductor, shared Player/World/UI input/autoloads, final scene routing and build manifest | Single functional source HEAD; no lane races; separate Review after P0/P1 repairs, Windows x64 Debug internal only |

### Critical design decisions

- **The correct fix for W4 GUI gap is to attempt and evidence a real session**, not suppress status or simulate user input only in a unit test. If OS/GUI capture unavailable, mark `NOT VERIFIED` with attempted commands and limits. W5 may finish engineering independently; **product GO stays OPEN**.
- **Two scenarios are not synthetic teleport demos**. A mature-route DEV_ONLY save may test mechanics but doesn't count as a legitimate player progression. Record whether an actual existing qualifying saved game is available.
- **Gameplay first, not just QA:** new navigation landmarks, in-context controls and encounter pacing must make the game materially easier to play. At least two specific before/after player tasks compared on actual rendering if GUI evidence is obtained.
- **No new authority model:** Host validates all unlocks/costs/receipts; NPS renders accepted events only; NPC offline memory never becomes a privileged API; Save remains source of state; multi-process readonly replay can produce no duplicate effect.

## Acceptance / neg tests

**G5-SOURCE:** verified W4 exact HEAD Review, no blocking P0/P1, owned branch path, visible inherited W3/W4 GUI/rights limitation ledger.

**G5-FUNCTION:** integrated connected normal player flow using existing accessible routes, collision/path and on-screen objectives; combat patterns/skill lock/defeat-retry/Host delta; NPC present-time response/private Explore; NPS muting/skip/read-only replay with no state delta; robust focus/resolution/old+corrupt save controls. Repeat stability and re-entry.

**G5-NATIVE:** W4 baseline 48/48 clean-first-import **re-executed** + new W5 cases; exact assertions per case and OS exit code; Windows Debug ZIP/exe hash and isolated profile. A test counted only if it actually ran against current exact source. Don't make up new counts.

**G5-NPS-D:** run the owned departure, treatment and raid focused scene runners on the integrated exact source. Cover large-text/high-contrast captions, stage-owned subtitle motion and pause/resume, existing Music/SFX buses, muted audio, skip/abort/unload cleanup, and read-only same-instance replay. These are `NATIVE_UNIT/HEADLESS` checks; they do not prove a visible GUI layout, audible mix, or Owner audiovisual acceptance.

**G5-GUI:** attempt actual exported GUI in two screen sizes and resized; genuine user input New Game/Save/reopen; mature valid saved route if available; source/hash/profile before/after, show actual screenshot/audible human observation or `NOT VERIFIED`; no cropped simulated world-camera proof.

**G5-REVIEW:** precise source commit, independent Review with P0/P1 closure; product Owner GUI/AV and rights remain separate. A failing or skipped test cannot be called passed. W6 planning/parallel non-shared R&D may proceed while W5 Owner feedback is pending, but W6 game integration requires W5 independent source Review.

## Forbidden shortcuts

No rewrite of Godot UI/Host/NPS/Save; no new chapters, future NPC knowledge, paid online LLM, backend/RAG import, raw novel prose, invented novel adaptation license or automatic main merge. No developer console future flags counted as player-earned skill; no `process --headless` counted as GUI. No upstream `book-dissect` tasks for local Codex.
