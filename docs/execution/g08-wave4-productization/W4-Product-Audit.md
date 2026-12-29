# W4 product audit — integrated technical candidate

Date: 2026-10-21

Source: W3 PR #51 head `1794dca1d407f82bfdba72d5d8516cd5356f5b1e`; runtime source reviewed at `472aea6109f57c31059023213c749007f9fa9b39`.

Integrated W4 runtime source: `f48278060f684ec57f5e9eb0fbf00031c49dcf2f`. The implementation and evidence packet are at [W4 validation](evidence/w4-validation-20261021-f482780/README.md). This report is technical triage, not a human usability, accessibility, audio, rights, or release verdict.

This is a baseline audit, not an Owner usability verdict. It uses the W3 source, its committed screenshots, existing scene/UI structure, and current regression coverage. Perceived comfort, combat feel, audio quality, and visual distinction remain unaccepted until actually observed in a running build.

## Verified starting observations

- The game already has distinct source-valid zone IDs and authored map composition for Han Village, Qingniu Town, the Qixuan outer mountain route, Shenshou Valley, and Red Water Peak in `scripts/frm/frm_map_art.gd`.
- Existing exploration routes and collision are implemented separately in `scripts/frm/frm_exploration_map.gd`; W4 visual changes must not move route/discovery IDs without an explicit scene-local compatibility test.
- `Camera2D`, an in-world player HUD, the Host-backed field journal, pause/save/help pages, and source-valid NPS routes already exist. No new menu framework is warranted.
- The committed W3 opening GUI run completed movement, gathering, family interaction, departure NPS, Save, OS-process exit, Continue, and read-only replay. The save stayed byte-identical for that opening-session replay.
- The pause screenshot shows the journal's task and control instructions in one dense panel. The normal gameplay view and late-state W3 Save→restart path were not visually accepted; W3's latest focused GUI attempt only reached CH0001 and capture timed out.
- One W4 intake clean-copy import completed in 15.995 s on the recorded Windows host, exit 0, and created `.godot`; the inherited Dialogue Manager editor startup error and resource warnings mean it was not a clean diagnostic pass. See the captured log packet from the same exact base before any W4 runtime edits.
- Current maps are drawn procedurally with Godot canvas primitives; several zones share the same top-down camera/layout language. W4-A can improve depth, path contrast, landmarks, and camera-safe composition without new raster imports.
- `apps/rpg-godot/tools/test/run-regressions.ps1` is the existing clean-import harness and covers the inherited W2/W3 routes. W4-E must extend it rather than inventing a parallel runner.

## Initial high-value backlog

| Priority | Player-facing issue | Work owner | Objective evidence |
| --- | --- | --- | --- |
| P1 | The map and HUD compete for attention at the small 640×360 design viewport; path, player, objective, and interaction target need a clearer visual order | W4-A + Integrator | Before/after captures at requested sizes; no route/collision drift; zone IDs unchanged |
| P1 | W/R/F availability, resource cost, enemy danger, and action result need to read at the point of combat | W4-B + Integrator | Host state assertions and actual on-screen state; delayed-input/pause/death negative cases |
| P1 | Onboarding and help are present but dense; give first-run players one timely next action and keep optional controls out of the opening's critical path | W4-D + Integrator | Focus order, legibility, current chapter eligibility, keyboard-only runner; no W-as-up hint |
| P2 | Existing story stages need stronger visual rhythm and mute/skip cleanup while preserving their fixed event IDs and Host settlement | W4-C | Two existing CH≤99 stages; cue lifecycle tests; no replay state delta |
| P1 | The inherited Dialogue Manager editor plugin fails on cold import (`DMCodeEdit` nil × float) and reports missing/invalid editor art resources before first import | W4-E + Integrator | Diagnose a local, narrow fix; repeat cold and warm imports and retain warnings/error diff |
| P2 | No reliable GUI startup/frame time/memory or media-node-count baseline exists yet; the initial sampled memory value was implausible | W4-E + Integrator | Record machine, source SHA, method, repetitions, actual samples, limitations |

## UI design note for this wave

Keep the existing high-contrast charcoal canvas for legibility. Use a restrained Han-family travel-ledger vocabulary: warm paper-white for copy, weathered brass for focused/primary state, muted mountain green for safe/available state, and cinnabar as the single warning/selection accent. The memorable device is one small seal-like marker attached to the active chapter/objective; avoid decorative scrollwork around every control. Use the project's existing font fallback until a bundled font's source and distribution terms are verified. Do not copy the full reference novel into interface strings.

## Open audit questions

- W3 late-state Save→OS-process exit→Continue remains **OPEN / NOT VERIFIED**. On 2026-10-21, the owner brought the prior Windows game window forward, but the Computer Use screenshot timed out twice before yielding a frame; no input was sent. See [the attempt record](evidence/w3-late-save-continue-20261021/README.md).

- Actual GUI readability at 1280×720, 1920×1080, and resized window: **NOT VERIFIED**.
- Keyboard-only full player journey and menu focus behavior: **NOT VERIFIED**.
- Perceived combat timing, stage sound quality, and 20–40 minute route comfort: **NOT VERIFIED**.
- Current candidate's package/media redistribution status: **NOT CLEARED**.

## W4 technical disposition

| Area | Integrated change and automated evidence | Remaining human/product gate |
| --- | --- | --- |
| Environment | Procedural distinction added to existing Shenshou Valley and Qixuan route; isolated normal-renderer art-crop capture/difference runner 6/6 at 640×360; exploration routes/collision 132/132. The crop runner does not instantiate the world camera. Before/after map-art crops are under `evidence/w4a-art-20261021/`. | Actual game-camera framing, full gameplay composition with HUD/player, 1280×720 and 1920×1080 readability, resized window, and Owner judgment remain unverified. |
| Combat | W4 enemy windup/impact and movement-skill feedback tightened; unsafe/duplicate inputs rejected. Combat patterns 37/0; cultivation/combat 61/0. | Real input latency, perceived fairness, animation legibility and sound on the exported GUI remain unverified. |
| NPC/NPS | Existing treatment and Caixia raid staging/audio revised in place; treatment runner 58/0; raid runner 150/0. The repeated-stage short test reports nodes 7→7 and audio nodes 0→0. | Speaker output, mix, subtitle timing at actual display sizes, and long-route comfort remain unverified. |
| UI/onboarding | Existing field journal now reflects objective, controls, technique unlock/resource state, focus-safe help and accessibility preferences. `ui-flow` 57/0; focused accessibility 17/0 across 640×360–1920×1080 viewport bounds. | Headless bounds are not visual acceptance. Real-window keyboard-only route, Chinese typography and controller/focus behavior remain unverified. |
| Native reliability | W4 cold import fix remains in place. PR #52 P1 `F-G08-52-01` was nullable exit-code coercion; commit `72e478f` uses direct process exit capture, preserves the per-case watchdog, rejects missing codes, and adds real exit-7/null negatives. A fresh clean-import matrix reports 48/48 passes with 48/48 explicit exit=0 values. | New exact-HEAD independent review is pending; residual invalid-UID fallbacks, empty translation CSV, and exit-time ObjectDB/resource notices remain recorded. |
| Windows candidate | Windows x64 Debug EXE and isolated-profile one-click ZIP created and hash-pinned. The final ZIP was extracted; the exported process passed five headless starts, median 1.545 s. | No actual exported GUI play, packaged Save/Continue, visual/audio acceptance or Owner sign-off is claimed. |

W3 late-state GUI Save→exit→Continue is separately **OPEN / NOT VERIFIED**. A fresh Windows capture on 2026-10-21 timed out twice before a frame; no input was sent. Evidence is [here](evidence/w3-late-save-continue-20261021/README.md).
