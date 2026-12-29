# G07–G08 Shared Interfaces and File Ownership

Status: **U0 coordination contract with Host contracts implemented; U2 scene/menu wiring remains pending**. Stable IDs and schemas are reserved by the Integrator; lane-owned content can use adapters/stubs until the shared implementation exists, but must label them as candidates. Host and saved game state remain authoritative.

## Content identity and chronology

| Type | Initial reserved/candidate IDs | Source boundary |
| --- | --- | --- |
| Book | `BOOK-FRM` | Local owner-provided 《凡人修仙传》 source; raw prose stays outside this repository. |
| Game chapter 1 | `frm_opening` (candidate, A-confirmed) | `CH0001`–`CH0005`: village, Qingniu Town, Caixia Mountain intake, Han's probationary/record-pupil result and move to Shen Shou Valley. Preserve that he misses the cutoff. |
| Game chapter 2 | `frm_seven_mystic_gate` (candidate, A-confirmed) | `CH0006`–`CH0010`: basic instruction/dummy practice, medicine/formula instruction, exam chronology, distinct training paths, sealed bottle discovery. Place CH0008's exam before CH0007's post-exam state; do not duplicate the recap. |
| Source beats | `frm_beat_village_departure`, `frm_beat_qingniu_handoff`, `frm_beat_admission_travel`, `frm_beat_admission_climb`, `frm_beat_record_pupil_selection`, `frm_beat_first_instructions`, `frm_beat_probation_state`, `frm_beat_probation_exam_recap`, `frm_beat_distinct_training_paths`, `frm_beat_unknown_bottle_found` | Candidate authoring identifiers from D's mapping. Verify exact spelling and chronology against `content/Source-Game-Mapping.md` before runtime use. |
| Maps / people | `frm_map_rural_village`, `frm_map_qingniu_town`, `frm_map_caixia_intake_route`, `frm_map_shenshou_valley`, `frm_map_red_water_peak`; `frm_char_han_li`, `frm_char_zhang_tie`, `frm_char_han_third_uncle`, `frm_char_mo_dafu`, `frm_char_wu_yan`, `frm_char_wang_hufa`, `frm_char_yue_tangzhu` | Candidate IDs. A confirmed the five map IDs and corresponding scenes `frm_han_village`, `frm_qingniu_town`, `frm_caixia_intake_route`, `frm_shenshou_valley`, and `frm_red_water_peak`. Each runtime record must carry source chapter IDs, timepoint, age certainty, knowledge scope, and `local_internal_unlicensed` or equivalent rights metadata. A map's mention does not itself authorize a new traversable connection. |
| NPS events | `frm_event_departure_from_home`, `frm_event_qixuan_admission_trial`; Host flags `frm.story.departure.completed`, `frm.story.qixuan_named_disciple.placed` | Integrator-owned catalog and settlement now commit these zero-reward chapter flags atomically with the NPS receipt into `DataGame.quest_state`. Both events use the existing `skip_and_resolve` policy, stable activation identity, duplicate rejection, and read-only receipt replay. Level/map triggers and scene-level replay controls remain part of U2 wiring. Stage/Agent cannot invent or authorize rewards. |

Any added combat interaction is `GAMEPLAY_ADAPTATION`, not a new `SOURCE_FAITHFUL` event. The source packet directly establishes CH0006's basic training/dummy practice, CH0010's weapon-practice restriction, and CH0012's time-uncertain recollection of one childhood group fight with a fixed loss. Through CH0030, no dated post-restriction event establishes that Mo rescinded the restriction, taught Han weapons, or sanctioned Han sparring. Keep any training/player-control adaptation within those boundaries and do not invent its chronology or use it to change Canon progression.

## Shared runtime contracts

- **World/Host authority:** chapter gates, movement outcomes, enemy defeat, item/equipment, quest state, experience, and event effects are validated by the Godot game/Host. UI, NPS stages, character memory and Agent responses are projections or requests.
- **Save compatibility:** A/C/E/F may propose fields, but the Integrator alone changes `DataManager`, `Globals`, `SceneManager`, `SaveFileManager`, shared `DataPlayer`/`DataGame` schema, and global menu entry. New persistent state must be serializable, default safely for old saves, and covered by migration/Continue tests.
- **NPS boundary:** B owns authored `NPSStage` scenes/scripts and cue assets; the Integrator alone changes conductor, approved event catalog, settlement, or ledger. Stable event/action/effect IDs and their idempotency/replay rules must be reviewed before integration.
- **AI boundary:** E gets an explicit, timepoint-limited read projection and can return a bounded dialogue/request. AI-off is the baseline; a mock cannot update Canon, award rewards, write arbitrary files, or call an unapproved provider.
- **Media boundary:** D records source/provenance/license/cost/fallback per asset. F validates visible/readable/audio behavior in Windows. Unknown or uncleared assets remain internal-only.

## Lane ownership / exclusive shared files

| Owner | Exclusive content paths | Integrator-only shared paths |
| --- | --- | --- |
| A — World/growth | `apps/rpg-godot/scenes/levels/frm_*`, `entities/frm_*`, chapter-specific `scripts/frm/`, `resources/gameplay/frm/`, `tests/frm/world/` | No global save/Host/menu entry edits. |
| B — NPS/media | `apps/rpg-godot/scenes/nps/frm_*`, `scripts/nps/stages/frm_*`, owned stage tests and authored cue data | No `conductor`, `outcome_ledger`, `approved_event_catalog`, or `gameplay_settlement` edits. |
| C — Characters/Explore | `apps/rpg-godot/content/characters/frm_*`, `dialogues/frm_*`, `scripts/characters/frm_*`, owned tests | No shared save schema or global knowledge/relationship service edits. |
| D — Source/content production | `docs/execution/g07-mega-implementation/content/`, `apps/rpg-godot/content/frm/`, `assets/frm/` only where real content is required | Does not modify local `BOOK-FRM` or global runtime. |
| E — Scoped NPC Agent | `apps/rpg-godot/scripts/agents/frm_*`, `tests/agents/frm_*` | No provider call by default; no save/Canon writer. |
| F — UI/QA/build | `apps/rpg-godot/scenes/ui/`, `scripts/ui/`, `tests/ui/`, `tools/build/`, owned verification manifests | No project settings, menu root, or global save schema edits. |
| Integrator | Global menu/start route, `project.godot`, autoloads, shared save/data, base cross-map transition, NPS authority, integration docs, U2 packaging and GUI operation | Single-writer for all files named in Plan §C. |
