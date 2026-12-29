# W4 player-flow storyboards

Story range: existing CH0001–CH0099 only. These are experience/integration routes, not new canon or dialogue. QA-only state injection is marked `DEV_ONLY`; it is not presented as normal gameplay.

## V1 — opening, Han family village

| Beat | Player action | Required visible state | Recovery / negative case |
| --- | --- | --- | --- |
| Title | Choose New Game or Continue | New Game available; Continue status matches a valid save | Invalid save stays intact and gives a plain recovery explanation |
| First map | Move with arrows; identify the immediate story goal | Player, objective, and safe walking path are visually distinct; prompt uses arrow keys and A/E/Q | Pause/help returns to play without clearing input focus |
| Village task | Gather or inspect the current available object | Interaction range and result are visible; journal reflects only accepted Host result | Out-of-range and repeated interaction do not fabricate a receipt |
| Character | Approach a currently present family NPC and use E/Q as supported | Correct portrait/name, short dialogue focus, visible close/continue action | No duplicate settlement or hidden future knowledge |
| Existing departure stage | Enter the already approved CH0001/CH0002 event through normal route | Existing event ID, subtitle/media rhythm, skip/abort control | Skip/abort leaves no audio, tween, or movement lock; replay is read-only |
| Durability | Save, return to title, exit process, relaunch Continue | Same map/objective/resources and interaction state | Save failure does not claim success or destroy prior valid save |

## V2 — current later-scenario skill practice

| Beat | Player action | Required visible state | Recovery / negative case |
| --- | --- | --- | --- |
| Legal entry | Continue a legitimate CH≤99 save with unlocked skill state | Age, chapter and techniques match Host save; no debug label in player UI | Late chapter loaded without prerequisites is rejected |
| Explore | Travel the existing Shenshou Valley or Qixuan route | Path, obstacle, enemy, NPC and stage landmarks have readable silhouettes | Visual layer never changes collision or route IDs |
| Combat | Observe telegraph, evade/counter, attack with an unlocked technique | Enemy intent, health, mana/stamina costs and action result are readable | Focus loss, pause, delayed input or defeat cannot duplicate a hit or soft-lock |
| NPC/NPS | Interact with an existing in-period NPC, then play an approved stage | NPC identity/time, subtitles, cues, and allowed response are clear | Skip/abort/replay creates no extra Host award; muted mode remains understandable |
| Reopen | Save, exit OS process, relaunch, Continue, replay the existing stage | Same gear/resources/Explore fields; replay receipt remains read-only | Corrupt-save path preserves original bytes and offers a usable new session |

`DEV_ONLY`: for test runs that begin at a later chapter without a legitimate route, injection must live in the isolated test runner/profile and never appear in the portable player save.
