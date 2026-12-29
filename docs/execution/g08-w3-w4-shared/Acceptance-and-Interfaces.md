# G08-W3 / W4 Shared Agent Contract, QA Evidence & Gate Matrix

**Purpose:** Ensure Codex agents building large, parallel functional packages can navigate real source, keep state/authority safe and deliver a **whole working game**, not 6 screenshots/demos. This is not a novel production task. The historical planning reference was #49 `4ae0acf0de40d877ca569724f8fbe173b59c4946`; W4 runtime intake now pins W3 PR #51 head `1794dca1d407f82bfdba72d5d8516cd5356f5b1e`, whose source was independently reviewed at `472aea6109f57c31059023213c749007f9fa9b39`. W3's late-state GUI Save→restart→Continue remains OPEN / NOT VERIFIED. Current W4 evidence is recorded in `docs/execution/g08-wave4-productization/Implement.md` and its linked evidence packet.

## A. Source-to-task navigation view (static reference pinned at W2)

```mermaid
flowchart TD
    Game[W2 Godot 4.7.2 project] --> World[FRMWorldLevel & global route : Integrator only]
    Game --> Host[Host / FRMCampaignState / DataManager Save : Integrator only]
    Game --> NPS[NPSConductor Ledger Catalog : Integrator only]
    World --> Maps[FRMExplorationMap / map art : A lane]
    World --> Combat[G08PracticeEnemy / G08CultivationCombatAdapter : B lane]
    World --> NPC[FRMNPCPresenceActor / Dialogue Manager : D lane]
    Combat --> Gear[Equip / stats / resource view : C lane]
    NPS --> Media[Existing CH≤99 NPS Stage / cues : E or W4-C]
    World --> UX[HUD menus journal guidance : E or W4-D]
    Host --> QA[Existing native first-import 40/40 + new cases : F lane]
    QA --> Build[Private Windows x64 Debug : Integrator]
```

For source definition and IDs, **inspect actual code** at current HEAD; this is a route map, not exhaustive authoritative code symbol index.

| Owner | Allowed own module/file families (verify real paths before write) | Must request Integrator patch for |
| --- | --- | --- |
| W3-A/W4-A maps | `apps/rpg-godot/scenes/levels/**`, local environment art/collision tests, `scripts/frm/frm_exploration_map.gd` only if exclusive Integrator lease granted | `frm_world_level.gd`, cross-map transfer, Host discovery/state |
| W3-B/W4-B combat | `entities/enemies/g08/**`, enemy AI/tuning/hitboxes, local combat tests | Shared Player/Health/InputMap, Host reward/state and central world scene |
| W3-C cultivation | New local gameplay adaptation equipment/skill config, stats UI contract and tests | DataManager/SaveFileManager, `FRMCampaignState`, globally owned Player/cultivation fields |
| W3-D/W4-C NPC and NPS | `scripts/characters/frm_npc_presence_actor.gd`, typed Dialogue Manager resources and Stage **lane-local** cue scripts, tests; allocate one writer per file | Host private memory, approved events/conductor/ledger, central dialogue router |
| W3-E/W4-D UI+media | Local menu/HUD/Theme/cue components, tests; one owner for `scripts/start_screen.gd` via Integrator if shared | `project.godot` input, autoloads, global menu path, story progression |
| W3-F/W4-E/F QA | New independent QA scenes, one declared owner of `tools/test/run-regressions.ps1`, build manifest/evidence | Core regression scripts shared by Integrator, source branch release coordination |
| W3-I/W4-I | **Sole Integrator**: `project.godot`, `scripts/frm/frm_world_level.gd`, game route/player Input, `DataManager`/`SaveFileManager`, `FRMCampaignState`, NPS Conductor/Catalog/Ledger/HostBridge, shared central menus | Controls adoption of all patches, enforces only one authoritative writer |

**Conflict prevention:** Before agent kickoff Integrator must check existing W2 actual owned paths and claim writes with a file lease. Where two lanes need one cue/component, one lane is elected owner, other supplies typed interface patch. No blind cherry-pick of overwritten shared scene; no two concurrent Integrators. Unmerged Draft lane changes are not treated as integrated until cherry-picked and tested in I.

## B. Task & artifact interface (what every agent reports)

Each major Agent package must return actual:
- `lane_id`, `source_base_sha`, `source_commit_sha`, `changed_paths`, `asset_license_sources`, `schema_or_save_changes`, `new_ids`;
- `player_input` → `visible_feedback` → `state_delta` → `fail_recovery`; input must be possible in normal game or explicitly `DEV_ONLY`;
- `interfaces_emitted` (signal names, JSON Resource schema, event IDs) and `interfaces_required`; no direct data-save access from stage/NPC;
- `focused_test_command/exit/result`, negative cases, failed/skip reason, actual screenshot/audio/performance data **only when captured**;
- `integration_notes`, `known_risks`, `review_finding_status`.
Integrator validates these and records exact source SHA in its `Implement.md`. No synthetic “Test 50/50 PASS” invented from plan prose.

## C. Objective regression test matrix (cumulative)

| Test scenario (W2 baseline → new W3/W4) | Engine/process assertions | Manual GUI/product evidence |
| --- | --- | --- |
| **Cold checkout import** | No `.godot` cache pre-import, Godot 4.7.2 editor import once, cache created, no NEW game parse/load errors, full suite runs on that same imported copy | Not GUI evidence |
| **Maps / transitions** | Collision geometry and trail point validity, intended route reachable, Home/Valley/raid/return/hidden ravine boundaries, discovery requests Host accepted once | Real mouse/keyboard pathfinding/landmark readability |
| **Enemy combat** | Real PlayerEntity and HurtBox/HitBox damage, telegraph→attack timings, line of sight, evasion/counter consumes a window, defeat and retry, no ghost/duplicate hits, no unearned reward | Telegraph readability, skill timing feel, encounter variety |
| **Cultivation / gear** | CH timepoint unlock guards, wind/step/fire cost/range/cooldown, equipment/practice-source distinction, stats persist via approved owner; no mana/HP underflow | Controls make sense, gear/resources visible |
| **NPC / time** | Presence exactly at allowed map/chapter, Q proximity, authored private Explore persists; wrong actor/location/time/future knowledge refused; no Canon write | Dialogue feels consistent and readable |
| **NPS / scene media** | Conductor stage enter→finish/skip/abort/replay; no second receipt/XP; audio/tweens/input clean, media-missing fallback | Real camera/character/subtitle/audio quality |
| **Save → real OS process → normal Continue** | Valid/legacy/invalid save preserved as appropriate, map/resources/gear/npc state and one settlement unchanged; `readonly_replay` no durable byte delta | Actual human GUI Save→Quit→Continue separately required |
| **Build / resource rights** | Correct source pin/hash & asset manifest, Windows x64 Debug with embedded PCK, startup, no copied novel body or private keys | Windowed launch responsive, controls/audio confirmed only if driven |
| **Long-run/resolutions** | Repeat scenes/retries/save and NPS cycles; emit actual CPU/RAM/frametime and errors | Capture 1280×720, 1920×1080 and resized window content; NOT VERIFIED if no captures |

**Counts:** W2 **40/40 independently passed** at W2 HEAD. W3/W4 actual total unknown until implemented; require at least the pre-existing 40 regression cases continue meaningful and passing. Test-marker-only results are not valid substitutes for native state/touch/collision assertions. One inherited Windows symlink issue on separate upstream `book-dissect` has no relevance to this Godot project.

## D. Evidence levels — cannot convert one into another

| Level | Valid evidence | What it does NOT prove |
| --- | --- | --- |
| E0 — planning | Program/Spec/Plan/ownership/reuse/gates | Implemented gameplay |
| E1 — source/unit | Exact SHA, pure logic tests, code Review | Running engine interaction |
| E2 — real engine/process | Godot imported cold runtime, native scenes/input/states/test processes, separate OS saves and NPS | Perceived GUI/audio polish |
| E3 — native Windows package | Real Debug export, EXE/ZIP hash, isolated title/window startup | Human game feel or owner approval |
| E4 — actual GUI/audio operation | Recorded player actions/screen/audible outputs + environment/time/real process | Adaptation rights/public release approval |
| E5 — Owner product Review | Owner-play observations, accepted/open issues and decision | Automatic rights clearance, main merge |

A positive E2 cannot set E4/E5 as PASS; a skipped GUI remains **NOT VERIFIED**, not a no-op complete. Owner can request ongoing engineering while E4/E5 open. Full hidden-knowledge/rights and Host state gates apply regardless of grade.

## E. Known cross-wave risks & decisions

- **R1 Canon vs Explore:** W3/W4 optional training/enemies/loot must be marked `GAMEPLAY_ADAPTATION`; game Host is sole story authority. No new CH0100+ content.
- **R2 Story time & role:** W3/W4 operate across early young Han vs later 18+ state; new dialogue/skill/gear visibility must enforce current age/realm/timepoint, no agent false knowledge or premature relationship state.
- **R3 Save versioning:** When adding training or UI settings, use existing schema extension by Integrator, include old save migration, fallback, atomic writes and tests; exclude transient practice into Canon/rewards.
- **R4 Asset quality/rights:** Original licensed art/media/fonts prohibited for public shipping without review; existing resources only internal candidate until provenance resolved. Generated graphical/audio material must have correct source and usage record; no unlicensed third-party copy.
- **R5 NPC agent capability:** Offline deterministic default, bounded existing Explore allowed. Separate upstream routing service is **NOT installed or consumed by W3/W4**; no live paid model/caller identity bypass.
- **R6 Single writer:** Multi-Agent large ownership boundaries enforced; platform core changes single Integrator; no merge/force-push without Owner approval.
- **R7 W4 baseline pin:** W4 may pre-plan visuals/storyboards now but code integration waits independently reviewed W3 source, never checkout stale W2 docs branch.
