# W3.0 Player-Loop Gap Delta

**Source pin:** PR #49 exact runtime HEAD `4ae0acf0de40d877ca569724f8fbe173b59c4946`; latest PR #49 remains Draft/Open/Unmerged and its independent exact-HEAD review is no-blocking. **Planning contract:** PR #50 HEAD `08697bcbcdc76cf5c3173b8c859fd5a617942cf0`, independently reviewed planning-only. No W4 runtime work begins in W3.

## Current player-facing baseline

W2 has two alternate collision-backed routes and persistent local discovery requests on its existing CH<=99 maps; an optional Shen Shou Valley practice encounter with melee/ranged profiles; collision-checked R evade and one-use counter; W/R/F cultivation actions gated by Host-loaded progression; source-timepoint NPC presence and private Explore prompts; authored NPS cues; validated title Continue; and a scripted separate-process Save/Continue/NPS read-only replay. The W2 40-case cold-import matrix, 3/11/7 process phases and internal Windows Debug package remain W2 evidence, not W3 evidence.

## W3 gap to close

| Player step | W2 baseline | W3 acceptance delta |
| --- | --- | --- |
| Read/explore | Route overlays and discovery markers are present; landmarks have little gameplay feedback | In 2–3 already-authored areas, collision and visible landmarks tell the same story; at least one optional clue/return path feeds a Host-accepted non-Canon discovery and can be revisited after travel/save |
| Encounter | Two practice profiles exist but the normal loop is a separated optional demo | A real attack telegraph/hit/dodge/counter/death/retry loop works repeatedly against meaningfully distinct profiles, with no Canon/reward write |
| Train/equip | W/R/F exercise existing resources; no isolated practice choice clearly changes the encounter | A source-timepoint-legal training/loadout choice measurably changes practice combat or resource feedback and persists only in Host-approved, non-Canon state |
| NPC feedback | Correctly situated characters can open source-bounded dialogue and record a selected private topic | Current map/chapter NPC visibly reacts to permitted exploration/practice context; private memory survives legitimate reload and never promotes to Canon or future knowledge |
| Understand/progress | Input and state exist across several demos | One normal route shows objective, discovery, encounter outcome, skill/resource cost and return state legibly; keyboard hints reflect arrows for movement and W/R/F for techniques |
| Continue/replay | W2 process Continue restores current saved map and authored NPS replay remains read-only | Extend process proof for any new legitimate loadout/Explore fields; no fixture state appears in the player's profile and old/invalid save bytes are preserved |

## Bounded vertical slice selection

- **Primary loop:** Shen Shou Valley ↔ existing hidden ravine. A route clue and optional training encounter are gameplay adaptations, not source-authored Canon rewards.
- **Secondary context:** Red Water Peak only behind its existing Host progression/transfer. Do not add a direct unlock or bypass an existing chapter/time prerequisite.
- QA-only fixtures must use isolated profiles and carry a `DEV_ONLY` marker. Normal game progression remains Host-owned.

## Lane boundaries and integration requirements

| Lane | Owned paths in W3 branch | Output to Integrator |
| --- | --- | --- |
| A World/Nav | `scripts/frm/frm_exploration_map.gd`, local level scenes and `tests/frm/world/**` | map/discovery IDs, collision/reachability runner and normal progression prerequisites |
| B Combat | `entities/enemies/g08/**`, `tests/combat/**` (combat-owned files only) | enemy profile IDs and transient `EncounterLocalOutcome`; no campaign reward write |
| C Cultivation/gear | new `scripts/g08/**`, optional `resources/g08/**`, cultivation-specific tests | typed temporary `PracticeLoadout` contract; migration request only, no Save writer |
| D NPC/world | `scripts/characters/frm_npc_presence_actor.gd`, character-local profiles/dialogue and `tests/frm/characters/**` | source-timepoint/map/proximity-validated reaction and private Explore request |
| E UI/presentation | Integrator-owned local HUD/help components and tests; shared menu/input route only Integrator | objective/controls/status visible for the selected loop; no Canon mutation |
| F QA/delivery | Integrator owns `tools/test/run-regressions.ps1` and integration runners | cold import, full process matrix, negative-case and private build evidence |
| I Shared core | sole Integrator: `project.godot`, `frm_world_level.gd`, global Player/Input, Host/CampaignState, DataManager/SaveFileManager, NPS core and shared route | explicit file leases; only Host may validate/apply state effects |

## Baseline checks reused without relabeling

- W2 full clean-copy first import and matrix: 40/40 at code/test source `0cfe4e9b6408d7153fa523b75943fa6a24668daa`; detailed source inputs in `evidence/w2-integration-20261020/`.
- W2 process route: save 3/3; actual normal Continue + authored NPS Stage replay 11/11; invalid-save recovery 7/7. A new W3 run must report its own results separately.
- W2 package is private only; its rights manifest did not grant redistribution rights. W3 starts with no new external dependencies/assets.

## Open risks, not assumptions

- Existing keyboard mapping gives movement to arrows and techniques to W/R/F. The UI must explain this rather than silently remap saved/global input.
- Existing GUI/audiovisual perception and Owner product acceptance remain open; headless checks and startup smoke cannot close them.
- Existing Save schema and Host API may need an additive migration for practice loadout/local memory. Integrator will only persist fields after validating ownership, legacy migration and negative tests.
- Novel adaptation and inherited template/media rights remain unresolved; internal test package only.
