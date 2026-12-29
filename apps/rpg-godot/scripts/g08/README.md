# G08 temporary practice loadout API

`G08PracticeLoadoutAdapter` is a session-scoped `GAMEPLAY_ADAPTATION` layer for the existing W3-B `G08CultivationCombatAdapter`. The Integrator builds `G08PracticeLoadoutContext` from an authoritative, current Host snapshot, configures the combat adapter from that same snapshot, then calls `bind_session(player, combat_adapter, context)` before exposing training choices.

Available choices:

- `IMPACT_DRILL`: available at any valid CH0001–CH0099 timepoint; costs 6 current stamina and raises only the temporary practice-strike damage by 2.
- `FIREBALL_BREATH`: requires chapter index 74–99, cultivation layer 8+, and Host + combat adapter unlocks for `fireball`; costs 4 mana and lowers this practice adapter's fireball mana cost by 2.
- `STEP_CONDITIONING`: requires chapter index 74–99, layer 8+, and Host + combat adapter unlocks for both `wind_art` and `ro_yan_step`; costs 5 stamina and lowers this practice adapter's step stamina cost by 2 while lengthening its cooldown by 0.15 seconds.

The API returns typed `G08PracticeLoadoutResult` values. It validates resource bounds and the full candidate tuning before atomically charging resources or replacing adapter tuning. Choices cannot be stacked. `clear_loadout()` restores tuning and explicitly clears the selected profile; `end_session()` restores the original shared tuning resource but retains the stable selected ID for the save projection. `restore_profile(id, ...)` reapplies an approved saved profile without charging the selection fee again. Depletion spent on a newly selected drill remains ordinary player resource use. `_exit_tree()` also restores tuning. No `DataWeapon`, inventory entry, XP, Canon outcome, campaign flag, story unlock, or ability is granted or persisted by this package.

## Save / migration proposal for Integrator

Persist only `get_persistence_projection()` as a new, whitelist-validated, non-Canon `DataGame.practice_loadout_id` field owned by Integrator. Migration proposal: add the field in the next DataGame save schema with default `StringName("")` for old saves; accept only the three stable IDs (`impact_drill`, `fireball_breath`, `step_conditioning`) or empty; normalize unknown values to empty; serialize the ID, never an active tuning snapshot or equipment/resource grant. Restore through `restore_profile(id, player, combat, host_context)` after Host and combat unlock snapshots have been restored; a locked or inconsistent profile must fail without charging resources and must not add any ability. Existing `PlayerEntity`/`DataPlayer` mana and stamina fields already persist ordinary selection/use costs. Integrator should end the session when leaving the optional practice encounter so source tuning is restored before unrelated combat. This package intentionally makes no edits to `DataManager`, `SaveFileManager`, `FRMCampaignState`, or `DataPlayer`.
