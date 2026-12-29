# PR #27 — Independent Review repair evidence (2026-10-17)

> State: author-side remediation on current Draft PR branch; independent exact-HEAD re-review still required. No merge or Function Complete claim.

## P1 F-G06-27-01: Host rejection cannot masquerade as successful story completion

Original exact HEAD `66124e02dd0469e236b6e19130bf3675c50d49e5` incorrectly emitted `ended(event_id, "completed")` after `ResolveActivation` returned `mandatory_checkpoint_missing` and dropped the required interaction. The independent reviewer reproduced it in a fresh Godot 4.7.2 checkout.

**New contract enforced by conductor.gd:**

- `ended("completed")` / `ended("skipped")` for Host-backed activation only follows durable Host receipt with `status=committed`, matching `activation_id`, and matching actual SaveOwner state; visual `stage_finished` is never enough.
- `mandatory_checkpoint_missing`: do not drop the activation, do not signal successful end, retain world pause/input scope, reenter first playable Stage containing the mandatory seal inspection, and show `NPSRecoveryBanner` with retry and return-to-clue actions.
- Save failure / version conflict: same activation and effect id retained, explicit retry; no invented award or world Canon. `SKIP_DISPLAY_ONLY` explicitly returns `display_skipped_pending` (non-committing) and can reenter the same activation. Replay uses terminal `replayed`, never a second commit.
- This P2 implementation reenters the **first Stage** for recoverable rejection; general authored checkpoint-to-stage routing remains for later work. No change to media-specific Stage rendering and no second SaveManager.

## New actual Godot regression coverage

- `tests/nps/p2_rejection.gd`: **30/30 passed** in Windows native Godot 4.7.2, exit 0. This uses original Level, actual Conductor, real stage buttons and original DataManager/SaveFileManager.
- Includes **Completed** denial after all four media stages without inspecting the letter; **Skipped** denial before mandatory interaction; visible interactive recovery without misleading `ended` signal; persistent pending status; retry only after inspection; injected bad `user://` save path -> `persist_failed` -> restoration and same-activation success.
- Additional test deliberately disconnects `host_resolution` UI notification subscriber before Host commits, then reads durable receipt, denies duplicate begin, and allows only read-only Replay. **This simulates a missed local UI notification, not an actual network Host ACK loss**; the Host implementation is currently local synchronous.
- `tests/nps/p2_integration.gd` changed its previously incorrect assertion: rejected Skip MUST leave visible actionable Stage and world paused. Existing **17/17** checks passed with the correction.

## P2 F-G06-27-02: exact upstream source correction

- Source: `stesproject/godot-2d-topdown-template` SHA `ea95789514fe28532d4ed444bdd06a9d4cddad31`, 369 tracked files in source.
- Current project retains **368** source paths, omitting only upstream temporary scratch file `scenes/levels/lev5F7E.tmp`; of 368 present files, **3** adapted for integration and **365** retain identical Git blob IDs, as established by independent reviewer.
- Root MIT license and Dialogue Manager MIT license remain. Third-party sprites, tile sets, icons, fonts and other artwork rights are **NOT CLEARED for release/commercial use**.

## Inherited Editor/plugin quality problems remain OPEN

Independent exact-source reviewer confirmed invalid UID and failed image resources for `addons/dialogue_manager/assets/icon.svg`, `update.svg`, `banner.png` and editor runtime **`SCRIPT ERROR: Invalid operands 'Nil' and 'float' in operator '*'`** at `addons/dialogue_manager/components/code_edit.gd:28`, plus exit resource leaks. These affect upstream-identical files. Godot editor import exiting 0 and no newly introduced GDScript parse errors are NOT proof that editor startup is clean. Do not call commercial release or GUI authoring readiness passed.

## Still outside this remediation

Real Quest/XP/Inventory rewards, personal relationship effects, full 5–10 minute user GUI test, mature authoring tool efficiency measurement, AGI artistic media and running Character Agent integration, complete rights review and normal-field acceptance are NOT DONE. Do not automatically merge PR.
