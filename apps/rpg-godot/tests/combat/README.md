# G08 G-B Combat and Cultivation Package

This package is optional, non-canonical practice gameplay scoped through CH0099. Every new combat balance number/pattern is labeled `GAMEPLAY_ADAPTATION`; no action updates story flags, awards a reward, writes a save, or creates a canonical win/kill outcome. Enemy/encounter signals are requests for the Host to observe. Host owns player restoration, progression, rewards, and persistence.

The rusher commits to a visible rectangular sweep before its collision-backed strike. The skirmisher commits to a visible aim cone and launches a three-shot fan that can be sidestepped. Both tells permit a collision-checked 罗烟步 to evade the committed footprint and open one target-locked counter window. Ranged target acquisition uses the existing world-block physics layer for line of sight.

When 火弹术 is Host-unlocked, the player can spend mana on F during that target's counter window for a stronger, target-locked fireball counter. Free A remains the close-range alternative.

The advanced optional sparring now carries a two-step objective: counter and defeat the melee rusher first, then counter and defeat the ranged skirmisher. The ranged opponent joins after the first landed melee counter, giving the player a safe opening before real two-target pressure; the melee target must still be defeated first, and defeating the ranged opponent early still fails the order challenge. Each stage accepts an A weapon or unarmed hit only during that target's live counter window, or an unlocked F counter. The objective names the player's current A attack. Existing Host-approved practice loadouts change the relevant combat costs, so the player's training choice carries into the second target without creating rewards, progression, or Canon outcomes.

In the advanced bout, the ranged skirmisher alternates its three-shot fan with a narrow single-shot lane. Each pattern gets its own warning footprint and dodge instruction, so the player switches between clearing the fan and stepping across the focused shot. The CH0006 starter bout keeps its original fan-only opponent.

When the Host has unlocked 火弹术, the second stage offers an optional Fireball-counter drill. It completes only after a real, target-locked Fireball counter damages the ranged opponent; the session card reports the result without changing the required counter/order challenge or granting progression.

The live stage objective lists the player's Host-unlocked counter routes: A is always shown, and F 火弹术 with its mana cost appears when the player's combat adapter confirms that technique is unlocked. During a counter window, the target cue reports whether F is ready, cooling down, short on mana, out of contact range, or misdirected while keeping the free A counter visible.

The optional priority-sparring card reports the live player HP alongside its counter/order goal. At 25% HP or lower it labels the danger state and turns the card border red; this is read-only feedback and never changes Host-owned health or retry behavior.

After each sparring round, the card also shows that attempt's elapsed time and damage taken. These session-only stats reset on a fresh round or Host-approved retry and do not grant rewards or progression.

The debrief also counts effective hits and offers a next-round practice focus based on the result: after taking damage it suggests practicing a side-step before attacking; a no-damage round suggests trying a faster clear. This feedback uses encounter-local data and does not write Save or Canon state.

After the CH0006 straw-dummy practice, the starter optional sparring now places the existing melee sweeper and ranged fan-volley opponent in the same accessible bout. The player chooses which to engage first. Both retain the starter 8-HP cap, 1-damage attacks, and longer tells; the challenge uses only ordinary movement and A attacks, without granting the later R/F techniques. The targets and result remain encounter-local.

On the later CH0010 Red Water Peak map, an optional scree course turns the marked ridge hazard into a roughly two-minute, four-stage movement challenge. Press the interaction key at the practice marker to start or retry; each of the 36 warnings marks a safe lane, and the player must remain clear until impact. The stages change the warning shape and escape rule: leave a ring, cross a transverse sweep, clear its echo impact, then sidestep the paired wing falls. The warning tightens from 2.6 to 1.7 seconds, with a short breather and progress callout between stages. Escape cancels the current run without damage. Missing an impact ends the course immediately and requests at most 1 HP through the Host, with a floor of 1 HP. Stage results, attempt counters, elapsed time, and the best clear for the current scene instance are ephemeral; leaving the map clears them. The course never changes Canon, XP, inventory, or Save schema.

Each course attempt now draws a fresh safe-lane order. Every four hazards cover all four directions, so the 36 cues stay balanced and avoid immediate repeats while mastered attempts remain reactive. The warning arrow and route guidance expose the lane for the current hazard; no fixed direction sequence is required.

The practice card also offers a separate optional no-damage clear goal. A completed round records its fastest no-damage clear for the current loaded session, even if the counter/order challenge was missed; this record resets when the scene closes and has no reward or progression effect.

When the staged counter/order challenge is missed, the debrief identifies an early follow-up defeat or the stage whose target fell before a counter landed.

During the loaded practice session, a successful challenge records the fastest clear time and associated damage taken. A faster time, or lower damage at the same time, updates the local record; leaving the scene clears it.

On successful rematches in the same loaded session, the debrief says whether the clear beat, tied, or missed the current best, so the player can see progress between attempts without adding persistent rewards or progression.

Record comparisons use the same tenth-second precision as the displayed time. A same-time lower-damage record names the damage improvement, while deltas below one displayed tenth use “同档” wording instead of showing a misleading `0.0秒` difference.

## Player and world integration contract

1. Instance `res://entities/enemies/g08/g08_optional_practice_encounter.tscn` only in a clearly optional practice area within an already available location. Set its `position` or parent it under the selected location. Do not attach it to fixed CH0076–0095 story encounters.
2. Instance `res://entities/enemies/g08/g08_cultivation_combat_adapter.tscn` under the world scene (not as a child of the player) and call `configure(player, host_layer, unlocked_techniques)` after both nodes enter the tree. Pass Host-owned unlock IDs from existing state, such as `&"wind_art"`, `&"ro_yan_step"`, and `&"fireball"`. The adapter never decides or persists unlocks.
3. Call `handle_technique_action(action, aim_direction)` for the existing `wind_art`, `ro_yan_step`, and `fireball` actions. Aim is optional for Wind Art and fireball; 罗烟步 uses it as its direction and falls back to current movement/facing. Results include `ok`, `code`, `action`, resource deltas, and requested/resolved movement details. The adapter applies costs and Wind Art drain directly to the passed `PlayerEntity` mana/stamina fields; consume returned deltas for UI/telemetry and do not apply the same cost again. `technique_result`, `step_resolved`, and `practice_hit_requested` are presentation/debug hooks; only Host code may settle authoritative player status, progression, or rewards.
4. Connect encounter signals for optional HUD prompts. On `practice_retry_requested`, Host restores HP, position, controls and the `move` state, then calls `acknowledge_host_recovery(retry_id)` only after all readiness checks pass; `retry_after_host_respawn(retry_id, resume_round)` accepts only that acknowledged retry and revalidates readiness. The normal FRM map passes `false`: enemies reset and remain locked, `practice_ended` emits `&"defeated"`, and Host restores and closes temporary tuning/resource state. The player returns to READY and chooses Start/E to begin again. Standalone callers that omit the optional argument retain immediate retry (`true`). `practice_retry_completed(retry_id)` acknowledges recovery in either mode, not victory. `practice_resolution_requested` reports practice-round completion and explicitly requests no story progression or reward. `practice_ended(encounter_id, reason)` fires once per session for resolution (`&"resolved"`), recovered defeat (`&"defeated"`), recovery failure, or scene exit (`&"scene_exit"`). Use this end signal to restore any temporarily scoped Host combat tuning/loadout.

5. During 罗烟步, the adapter temporarily disables the player's existing HurtBox monitoring and restores its previous value when the collision-checked step resolves. A melee counter window opens only when the player dodges an enemy that was already in its strike phase or whose closing telegraph commits during the step. The next in-range A practice strike consumes that window, applies a tuned bonus only to the marked enemy, then returns to the normal strike. `counter_window_opened` and the resolved-step `counter_opened` field are presentation hooks; they do not request progression or rewards.

The integrated FRM optional ring keeps the practice strike ephemeral: when Han has no weapon equipped, A runs a short front-facing hitbox attack with a local cooldown. It does not add an inventory item or change the serialized weapon. A player who already has a weapon continues to use the native character attack.

`PlayerEntity` remains the current mana/stamina owner in this package. The Host keeps its existing save and campaign ownership; this adapter does not write campaign state or saves.

## Input proposal

Keep the established physical W mapping for Wind Art. Map movement to the arrow keys, keep A for the practice strike, R for 罗烟步 and F for close-contact 火弹术. W was also present in `ui_up`, so it should be removed from that movement action at the shared InputMap seam. This package deliberately exposes action handlers and does not read keys or edit `project.godot`; the integrator can connect the existing InputMap actions without embedding duplicate input ownership here.

## Focused verification

From `apps/rpg-godot`, run the G-B suite with Godot 4.7.2:

```powershell
& 'D:\path\to\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --scene res://tests/combat/g08_combat_cultivation_runner.tscn
```

This runner is independent of the shared 33-case harness. Run the pattern/collision, pause, line-of-sight, defeat, and retry negatives as a second focused scene:

```powershell
& 'D:\path\to\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --scene res://tests/combat/g08_combat_patterns_runner.tscn
```
