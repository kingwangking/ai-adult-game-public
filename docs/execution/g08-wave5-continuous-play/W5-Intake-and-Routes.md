# G08-W5 Intake and Normal-Player Routes

## Reused implementation and verified facts

W5 begins at the reviewed W4 source pin in [W5-Source-Pins](W5-Source-Pins.md). The project already contains Godot movement/exploration, Host-mediated combat and cultivation, bounded NPC presence, NPS treatments/stages, start screen/journal, and Save/Continue code. Work stays inside those systems; Host remains authoritative for game facts and persistence. No runtime Agent or network service is required.

The W3 real Windows packet [`live-session-20261020`](../g08-wave3-gameplay-systems/evidence/live-session-20261020/README.md) proves an opening route through CH0001–CH0002, Save, OS-process exit, normal Continue and read-only replay. The committed save stayed 6,132 bytes with SHA-256 `BED1057FA42C57E39C52145F1A6BAFDE9CBA467214D5C495FC72600FB74A49C6` across Continue and replay. It does not prove W3 late practice/private Explore persistence.

W4's [Owner playtest guide](../g08-wave4-productization/W4-Owner-Playtest-Guide.md) records opening and later-training GUI routes as OPEN. A later route is valid only when backed by a legitimate player save; developer fixtures and headless scene tests do not count. No eligible later-route save has been identified in the checked-in W3/W4 evidence reviewed for this intake, so later-route human play remains **NOT RUN / NOT VERIFIED** unless one is found during W5.

## Route A — opening play and persistence

Use the W5 private Debug build and a fresh isolated profile. Record build/source SHA, OS version, resolution, input device and timestamps.

1. Launch normally and choose New Game.
2. Use the first-action help and journal to travel the opening map; collide with route boundaries/landmarks and collect available normal-play resources.
3. Complete an available real encounter using legal unlocked actions; record health/resource changes, hit feedback and defeat recovery if it occurs.
4. Approach an in-range NPC, interact, read the current objective/response, and experience the existing authored CH≤99 NPS route through its settled reward.
5. Save through the in-game UI, record the save path/size/SHA, close the OS process, relaunch the same package/profile, choose Continue and compare map, objective, Host receipts and resources.
6. Replay the already settled presentation in read-only mode. Re-check the save bytes and reward receipt count; any durable delta or duplicate reward is a failure.

Capture screenshots/video at title, movement/landmark, combat state changes, NPC response, each NPS media mode, reward settlement, save confirmation, post-restart Continue, replay and final byte comparison. If capture is unavailable, label the affected item `GUI_NOT_VERIFIED`; do not infer GUI success from headless tests.

## Route B — eligible existing later route

Search only documented/owner-provided existing saves. Do not seed CH flags or present a developer checkpoint as normal progression. If a legitimate save qualifies, copy it into a separate isolated profile and verify its chapter, knowledge, equipment, cultivation and receipts before play. Exercise travel, a fair encounter, NPC state, available treatment/raid NPS, then the same Save → OS exit → Continue → read-only replay byte/receipt comparison. If no eligible save is available, report **NOT RUN**.

## Route C — invalid-save recovery

On a disposable isolated profile only, preserve hashes of one malformed and one supported legacy save. Start the normal title, observe Continue/recovery behavior, start a new profile if required, and prove that the original invalid bytes were not overwritten or silently promoted to valid progress. Keep this separate from Route A's player profile.

## Route evidence checklist

| Evidence | Required proof |
| --- | --- |
| Candidate identity | Exact source commit, EXE/package SHA-256, Godot version |
| Normal interaction | Actual input, screen capture and resulting Host/UI state |
| Process persistence | Save hash before close, PID/process exit, same-profile Continue |
| Read-only replay | Same save hash and unchanged reward receipt count |
| Invalid save | Original bytes preserved; recovery is explicit and safe |
| Performance | FPS/frame time and process working set measured with tool/method disclosed, or `NOT MEASURED` |
