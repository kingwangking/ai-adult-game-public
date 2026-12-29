# Wind Art Training Stage Integration — 2026-10-20

Integrated U4 NPS Stage for BOOK-FRM CH0074–CH0075. It uses only code-drawn valley art, generated local wind audio, original short Chinese copy, and local UI controls. No external assets or runtime dependencies were added. This remains an internal, unlicensed adaptation candidate; story framing is a compact summary of the source time jump and practice.

## Integrator contract

- The Integrator registers this Stage as `frm_event_wind_art_training` in the Host catalog and binds it to `frm_map_shenshou_valley`. The campaign context supplies the CH0074 age-eighteen timepoint and eighth-layer prerequisite. Host-owned completion target: `frm.story.wind_art_training.completed`.
- `prepare` requires `token`, the matching event ID and map ID, and `changchun_gong_layer` as an integer at least 8. Missing or lower values emit `stage_failed` and leave controls locked. CH0074 places the training at Han Li's age of eighteen; the route owner should preserve that story timepoint.
- Stage-local requests use the existing `NPSStage.interaction_requested(checkpoint_id, value, token)` signal:
  - `frm.training.wind_art`: `hold_started` / `hold_ended`, bracketing continuous 御风诀 presentation. The Host owns elapsed-time simulation, mana validation and any tuned cost.
  - `frm.training.luo_yan_step`: `short_step`, requesting a short 罗烟步 attempt. The Host owns range, collision, stamina validation and movement.
  - `frm.training.fireball`: `near_contact_candidate`, only for the close target. The Host owns range validation and any world outcome. Selecting the far target emits only `cue_reached("frm_fireball_far_target_blocked", token)`; it emits no interaction and launches no projectile.
- `cue_reached` carries presentation cues only. `presentation_finished` reports `completed`, `skipped`, or `aborted`; it is not a save or settlement. The integrated bridge applies the approved story flag through Host-owned idempotent event settlement. Use `skip_and_resolve` so a skipped presentation resolves the fixed chapter outcome once; replay must not reapply it.
- The Stage does not invent canonical resource values, mutate character/world state, grant XP/items, or set the story flag. The current Host world adapter validates mana, stamina, contact distance and obstacles for playable ability controls. Those resource costs and movement tuning are game balance values, not novel values.

## Source and verification

Source anchors: read-only `D:\Dev\Repos\book-dissect\books\BOOK-FRM\02_chapters\CH0074.txt` and `CH0075.txt`; normalized mapping is documented in `../content/Source-Game-Mapping-CH0070-CH0099-20261020.md`. CH0074 supports the age/eighth-layer gate and sustained mana-consuming travel; CH0075 distinguishes short stamina-consuming Luo Yan Step and the close-range hand-held fire use.

Run the dedicated headless regression with the project's Godot 4.7.2 console executable:

```powershell
D:\Dev\Repos\_verification\g07-w1-gui-20261019\StandardGodot\Godot_v4.7.2-stable_win64_console.exe --headless --path apps/rpg-godot --scene res://tests/nps/frm_wind_art_training_runner.tscn
```

Current integrated evidence: the full wrapper passes 33/33 process cases, including the training runner and `frm_world_u4_flow_runner` (23/23). That is headless evidence only. Movement and ability use in the Windows candidate still need GUI confirmation; see [U4 evidence](../evidence/u4-expansion-20261020/README.md).
