# B1 native NPS rehearsal

Direct Debug preview: `res://scenes/prototypes/opening_departure_preview.tscn`.
Design input: `docs/product/game-design/GCH-OPEN-01-O01-DEPARTURE-SCRIPT.md` at design commit `b4e70cdd2881e71345c22873be4cf6bcdf699507`. Dialogue is original adapted wording, not source prose.

Implemented: distinct initial visit and later farewell; existing NPS lifecycle; player-paced captions; pause; skip with required recap; locked completion. The Debug preview restores its prior save override and debugger key processing when removed. It does not commit Host events, rewards or formal Save state. It is not the normal New Game entry.

## Internal art trial

Set `OPENING_ART_TRIAL=1` and `OPENING_ART_ROOT` to the absolute `docs/product/game-design/art/candidates` directory. The existing private PNG loader validates dimensions and SHA before loading the front-room family composition and month-later farewell composition. Source and inference boundaries are in the adjacent provenance records. These are ART_PROVISIONAL / INTERNAL_DEBUG_TRIAL, not final art approval or distribution rights. Disabled/missing/mismatched assets use the plain-color fallback.

The full composition fits above the caption panel, so scaled captions do not cover the child or family. “查看场景” hides captions without advancing a beat; “返回对白” restores them. The initial composition is never shown as the later farewell. These static compositions still lack animation, camera performance and audio.

## Bounded evidence

Runner: `res://tests/nps/opening_departure_preview_runner.tscn`. On 2026-10-29 its headless and graphical runs exited 0 with no SCRIPT/Parse errors or failed assertions. Checks include pause, recap ordering, single completion, isolated save path and restoration, scene-view toggle, and caption/control bounds at 1.4x/high contrast. Optional `OPENING_PREVIEW_CAPTURE_DIR` captures via `frame_post_draw → get_image → save_png`. Actual rendered images are under `D:/Dev/Repos/_verification/product-opening-20261029/b1-framed-render/`, including default-size dialogue and an unobstructed scene view. These are automated render observations, not physical keyboard/mouse acceptance.

The exit warning (two ObjectDB instances and one `state.gd` resource) also occurs in an empty SceneTree baseline under this Godot 4.7.2 project; it remains unresolved and is not attributed to new preview nodes. Logs: `D:/Dev/Repos/_verification/opening-route-verbose-20261029.log` and `godot-empty-baseline-20261029.log`.

The adjacent `opening_home_preview.tscn` now experiments with actual PlayerEntity movement, optional wood drop, entering the front room, this NPS presentation and return to control. It remains an isolated graybox, not a completed module or normal saved story route.

## Still missing before first-module acceptance

Consistent playable environment and animated characters, scene direction/audio, controllable carriage/travel handoff, the rest of CH1–9 in one continuous experience, normal Host/Save integration and fresh-process Continue, real Windows input and sustained player-quality evaluation. No mature-game quality or module-complete claim is made. Only this first module is in current production; later modules are not the next task.
