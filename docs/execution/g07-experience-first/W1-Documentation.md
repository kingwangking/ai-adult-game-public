# G07-W1 implementation documentation

## Source map

| Concern | Implementation |
| --- | --- |
| Normal new game / continue | `apps/rpg-godot/scenes/menus/start_screen.tscn` and the existing `StartScreen` script |
| Reused map | `apps/rpg-godot/scenes/levels/mist_ferry_chapter.tscn` inherits `playground_02.tscn` |
| In-world NPC interaction | `StoryTrigger` `Area2D` with `chapter_story_trigger.gd` |
| Objective, health, rewards and save controls | `scripts/mist_ferry_chapter.gd` creates a small HUD and calls the original DataManager save APIs |
| Story presentation | Existing `NPSConductor`; letter, music, comic, motion and personal-choice scenes |
| Authoritative settlement | Existing `NPSApprovedEventCatalog`, `NPSOutcomeLedger`, `NPSGameplaySettlement` and `SaveFileManager` |
| Invalid completed-count guard | `scripts/nps/outcome_ledger.gd`, regression in `tests/nps/p2b_contract_adversarial.gd` |
| End-to-end chapter test | `tests/nps/w1_chapter_flow.gd` via `tests/nps/w1_chapter_flow_runner.tscn` |

## Data and lifecycle

The trigger uses a stable activation ID `mist_ferry_entrance`. It is unavailable until the original enemy's HealthController reaches zero. The letter stage records the required `inspect_seal` checkpoint; the response choice records `personal_reply`. The approved catalog then lets the original Host settlement stage XP, the native `旧钟朱印` ContentItem, quest `mist_ferry_intro` and Lin Tinglan's per-character response. The ledger saves those effects and the committed receipt in the same existing SaveFileManager write.

The chapter HUD reads `DataGame.quest_state`, `DataPlayer.experience` and the original inventory. The existing `DataManager.save_game()` returns the actual write `Error`; the chapter reports success and leaves for the title only when it is `OK`. On failure the current map stays open for retry. Continue reads the persisted scene path. Replaying the completed story reads the existing receipt and cannot issue another reward.

## Verification and limits

Run the native suites listed in [Implement.md](Implement.md) with Godot 4.7.2. The updated W1 test runs with `--headless --path apps/rpg-godot --scene res://tests/nps/w1_chapter_flow_runner.tscn` and passes 28 assertions. It sends movement and physical-key attack events through the existing player, verifies walking west cannot leave the chapter, and observes three actual enemy hits, then exercises failed-save protection and successful title/Continue/replay recovery. Actual Windows input, media, settlement, process restart/Continue and read-only replay were separately executed; see [GUI-Player-Completion-20261019.md](../g07-parallel-execution/evidence/r1/w1-gui-export-20261019/GUI-Player-Completion-20261019.md) for build-specific coverage. New source Review and Owner product acceptance remain separate gates.

For player-facing controls and the intended story sequence, see [W1-Player-Guide.md](W1-Player-Guide.md). The short content decision is recorded in [W1-Design-Note.md](W1-Design-Note.md).
