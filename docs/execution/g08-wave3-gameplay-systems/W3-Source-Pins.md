# W3 Runtime Source Pins and Ownership

## Immutable W3 starting pin

| Item | Pin / state |
| --- | --- |
| Repository | `kingwangking/ai-adult-game` |
| Runtime base PR | #49, Draft/Open/Unmerged |
| Exact W2 runtime base | `4ae0acf0de40d877ca569724f8fbe173b59c4946` |
| W2 reviewed base | PR #47 runtime `f634442ee03db57bf63abe73493a777034768733` |
| W2 code/test/package source | `0cfe4e9b6408d7153fa523b75943fa6a24668daa` |
| W2 planning contract | PR #50 exact planning HEAD `08697bcbcdc76cf5c3173b8c859fd5a617942cf0` (docs only; not a runtime base) |
| Engine | Godot 4.7.2, existing top-down RPG project |
| Story ceiling | CH0099; W3 adds no new authored Canon chapter/event/Stage |
| Branch | `codex/g08-w3-gameplay-systems-20261020`, based directly on W2 source pin |

If PR #49 advances before W3 implementation is finalized, do not silently rebase: verify its exact-HEAD independent review and record a new base decision before adopting source.

## Verified source entry points

- World/exploration: `apps/rpg-godot/scripts/frm/frm_exploration_map.gd`, level scenes, `scripts/frm/frm_world_level.gd` (Integrator only); discovery requests flow to Host.
- Combat: `apps/rpg-godot/entities/enemies/g08/g08_practice_enemy.gd`, `g08_cultivation_combat_adapter.gd`, StateMachine/HealthController/HurtBox/HitBox and existing practice encounter scene.
- NPC context: `apps/rpg-godot/scripts/characters/frm_npc_presence_actor.gd`, character profiles, Dialogue Manager; world routing and persistent private memory are Host-owned.
- Save and UI: `DataManager`, `SaveFileManager`, `FRMCampaignState`, `scripts/start_screen.gd`, global Player/Input and NPS Conductor/Ledger are Integrator-only.
- Regression/build: `apps/rpg-godot/tools/test/run-regressions.ps1`; Godot 4.7.2 Windows Desktop x64 Debug embedded PCK through the repository's packaging Runbook.

## Write lease protocol

| Owner | Lease |
| --- | --- |
| Integrator | project settings, Player/global Input, `frm_world_level.gd`, Host/CampaignState, all save managers/schema/migration, NPS core, central menu transition, central regression harness, integrated Windows exporter/evidence |
| W3-A | exploration map behavior and local level scenes/art; no world router |
| W3-B | G08 enemy/combat behavior, tuning and combat-local tests; no shared Player or Host |
| W3-C | new practice loadout/training component, resources and cultivation-local tests; no Save writer |
| W3-D | NPC actor and character-local profiles/dialogue/tests; no world route or Host memory access |
| W3-E | integrator-owned help/status/HUD adaptation after lane APIs stabilize; no campaign effects |
| W3-F | QA scenarios/evidence; central harness remains Integrator writer |

All packages are integrated by cherry-pick from local isolated worktrees after focused test and interface audit. No lane-only test is treated as integrated pass until the Integrator runs it on the final candidate SHA.
