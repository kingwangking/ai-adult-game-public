> **2026-11-02 / HISTORICAL DEVELOPMENT PROTOTYPES**：本目录是开发原型，不是正式开场或最新产品规格。本轮保留脚本/场景供定向复用，未批准临时美术或宣称玩家验收。正式规则从根 AGENTS 与需求规格进入。

# Opening route feasibility scene

Launch directly in a separate Godot Debug process with `--path apps/rpg-godot res://scenes/prototypes/opening_route.tscn`. Do not enter from an existing game session: this scene disables the process-local Debugger input and redirects the existing test-only save path to `user://opening-route-prototype/save.tres`. It intentionally provides no save action. Release builds exit without opening the trial.

This reuses the existing Player scene, movement state and body collision (mask 7) with a small geometric route. Arrow keys move; R restarts the route. Ordered circles are spatial landing targets. There is no Canon, age-specific character, reward, real climb, fatigue, grip/fall recovery, story or finished environment art. This is not the first module, and not evidence that its quality target is met.

2026-10-29 checks: Godot 4.7.2 editor import and direct headless startup exited 0. The input-list assignment initially caused a typed-array runtime error; corrected to `Array[InputAction]`, and rerun showed no script errors. Exit still reports two ObjectDB instances and one resource in use; this remains unresolved. Independent source review identified global F1 save risk and ineffective action-listener process disabling; current scene disables Debugger input, redirects saves using the existing seam, and replaces the instance action list. No live player's slot was intentionally read or written.

Windows native launch created a window, but `sky` screenshot capture failed with `FrameArrived timed out`, then `window capture timed out` after one reselect/activation retry. No gameplay keys were sent. GUI layout, movement, collision and timing remain **NOT_VERIFIED**. Headless startup is not player acceptance. Continue with actual traversal design and bounded GUI recovery; do not expand later modules or replace this uncertainty with a PASS claim.
