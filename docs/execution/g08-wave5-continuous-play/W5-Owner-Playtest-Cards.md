# G08-W5 Consolidated Owner Playtest Cards

**State: OPEN / NOT RUN.** These cards are for one concentrated review of the finished internal candidate. Do not fill them from automated tests or agent observations.

## Candidate handling

- Use the exact Draft PR source SHA and private Debug package SHA recorded by Integrator.
- Extract to a new writable folder with its own `profile/`; preserve the owner’s normal Godot profile.
- Capture display size, input device, OS, package/executable hash and timestamps before starting.
- Keep the package internal. Asset/adaptation distribution rights remain unresolved.

## Card A — opening route

1. Launch the package normally and choose New Game.
2. Follow the first objective through movement and landmarks; inspect the map edge and any connected-zone return.
3. Fight the first eligible enemy using the visible legal controls. Check windup, hit/evade feedback, resources, health and defeat/retry clarity.
4. Interact with the current NPC. Check range, focus, displayed response and journal objective.
5. Complete one existing CH≤99 NPS event; inspect subtitle fit, visual composition, audio volume, mute and skip. Settle it once.
6. Save in-game, close the OS process, relaunch this same package/profile, Continue and compare state/receipts.
7. Read-only replay the settled event. Confirm the save bytes and reward receipts did not change.

## Card B — later eligible route

Use only a legitimately reached existing save. Before play, record its chapter, map, unlocked actions, equipment/resources and receipt count. Repeat the available travel/combat/NPC/NPS loop, then Save → OS exit → Continue → read-only replay. If no eligible player save exists, record **NOT RUN**; a DEV_ONLY fixture is not a substitute.

## Card C — invalid save

Use a disposable copy of malformed and supported legacy saves. Confirm Continue/recovery is explicit, damaged bytes remain preserved and a fresh profile can be created without replacing the original file.

## Observation worksheet

| Area | Owner observation |
| --- | --- |
| Resolution, window resizing, Chinese glyphs/wrapping | |
| First objective and control clarity | |
| Landmark visibility, collision, exits and camera | |
| Combat timing, cost, danger and defeat recovery | |
| NPC range/focus/response and journal agreement | |
| Subtitle pacing, visual legibility, audible balance, mute/skip | |
| Save → OS exit → Continue | |
| Read-only replay and no duplicate receipt | |
| Invalid-save recovery | |
| Highest priority changes for one batch | |

Owner disposition: **OPEN / NOT PROVIDED**. This worksheet does not authorize merge, public release or asset distribution.
