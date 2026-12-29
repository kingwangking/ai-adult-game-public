> **历史 Program 快照（H，2026-10-31 归类）**：下文 2026-10-17～23 的“当前/最新/GO/立即执行/旧 PR Draft”只在原日期有效，**不再授予新批次、子 Agent、工作树或自动生产权限**。今日产品与 Owner 有效决定见 [CH0001–0010 SRS](../product/game-design/REQUIREMENTS.md)；本次任务/Claim/实际状态见 [项目 Context](../../governance/project-context.md)与实时 GitHub。内容保留作为历史方案或经审核的方法参考。

# G08-W3 / W4 Two-Wave Master Program — Full RPG Gameplay + Productization

> **Owner instruction 2026-10-20: Finish COMPLETE planning for the *next* and *next-next* LOCAL CODEX execution waves before dispatching any local work.** This is a **docs-only, two-wave future plan**, NOT approval to merge, publish or overwrite any existing local worktree. This branch and its Draft PR are based on **independently reviewed [PR #49](https://github.com/kingwangking/ai-adult-game/pull/49) exact HEAD `4ae0acf0de40d877ca569724f8fbe173b59c4946`**. Actual local Codex W3 implementation must use the latest re-reviewed #49 runtime source HEAD at its starting time (update source pin if PR #49 moves). It must not start from #48 docs-only or omit W1/W2 game files.
>
> **W2 is already technically complete**: [#49 independent exact-HEAD review](https://github.com/kingwangking/ai-adult-game/pull/49), 40/40 actual clean-copy Godot process cases, 3/3 save + 11/11 fresh-process normal Continue/authored NPS replay + 7/7 invalid save recovery, internal Windows x64 Debug package identity verified. **Human GUI movement/combat/audio, perceptual quality, Owner concentrated play and adaptation/media rights remain OPEN**. This plan must not call W2 “not started,” repeat W2 first-import P1, or report a headless replay test as a human GUI acceptance.
>
> **Runtime novel story frozen through CH0099.** The separate, web-led `kingwangking/book-dissect` Agent-native knowledge/novel game-production pipeline continues independently; **no novel dissection, CH0100+ authoring, Agent knowledge index work or upstream content production task is assigned to local Codex W3/W4**. The game may later switch upstream content access via a versioned, explicitly approved adapter; neither W3 nor W4 waits for it.

## 1. Two complete super-large engineering waves

| Wave | Product objective | Shippable internal candidate / stage exit | Not to be confused with |
| --- | --- | --- | --- |
| **W3: Playable Systems & Deep Core Loop** | Transform W2's separate navigation/discovery, two practice opponents, R counter, W/F skills, NPC prompts and NPS scenes into a **self-explanatory, repeatable and save-aware exploration → encounter → cultivation/gear → NPC/quest feedback loop** across several **already source-valid** areas | Entirely integrated Windows private Debug **W3 candidate**, evidence that player actions matter, attack/avoid/fail/retry and ongoing progression **without falsely granting Canon**, stable quest/gear/explore/local memory and NPS boundaries, reproducible test+Review | Additional CH chapters, inventing main-plot alternative outcomes, a new gameplay engine or full movie-like scene pack |
| **W4: Cohesive Product & Presentation Hardening** | Take the now mature W3 mechanic loop and make it **one consistently legible, visually/audibly coherent game experience**: learning curve, scene transitions, encounter pacing, authored cinematic staging, UI/settings/accessibility, robustness/performance, repeatable Windows packaging and real Owner review | Complete **W4 internal product candidate**, fresh profile and migration checks, clean-import regressions, playable route/pack hashes, explicitly marked GUI/audio evidence, one concentrated Owner test and batch changes where available | Commercial release/installer, arbitrary full-story expansion, automatic “AI character live” provider, rights clearance or W3 source gate skipped |

## 2. Stable gameplay architecture + reusable mature source matrix

**Always reuse code already present and tested; favor thin adoption of engine features over introducing a second system.** Actual #49 source contract (confirmed in GitHub):

| Capability | Established source / mature system | W3 continuation | W4 continuation |
| --- | --- | --- | --- |
| Maps/discoveries/physical obstruction | `scripts/frm/frm_exploration_map.gd` (`FRMExplorationMap`, per-map `MAP_LAYOUTS`, StaticBody2D/Rect2 trails, Host `discovery_requested`) and `frm_map_art.gd` | Clearer large/loop routes, dynamic obstacles & read/revisit; collision-safe player spawns, meaningfully placed encounters | Zone distinctness, camera/scene readability, navigation hinting/minimap/journal mapping |
| Combat and cultivation | Godot project's original `CharacterEntity`/`StateMachine`/`HealthController`/`HurtBox`, `entities/enemies/g08/g08_practice_enemy.gd` (`G08PracticeEnemy`) and `g08_cultivation_combat_adapter.gd` (`G08CultivationCombatAdapter`, W/R/F) | Reuse enemy AI tuning/hitboxes; 2+ *meaningfully different* encounter modes with failure/retry and skill/resource/gear strategy | Combat feel, telegraph clarity, input latency, target/audio/particles/camera pacing and accessibility |
| NPC + context | `scripts/characters/frm_npc_presence_actor.gd`, current Dialogue Manager, Host private Explore memory and chapter/identity/routing gates | Situated behaviors/topics/responses and persistence under exact story-time identity | Readable in-world interaction, predictable prompt focus and scene performance, no later knowledge leakage |
| Performance / story authority | Existing NPS `Conductor`, `Ledger`, `NPSStage`, specific existing `frm_caixia_raid.gd` and other CH≤99 stages | Preserve fixed Canon events while staging gameplay progress; event replay/skip remains idempotent | Meaningful authored scene animation, camera, localized audio cues, subtitles, skip/replay/fallback cleanup |
| Save/menu/UX | `DataManager`, `SaveFileManager`, `FRMCampaignState`, `scripts/start_screen.gd` and W2's exact 3/11/7 fresh-process QA | Persist **only legitimate Host-approved** equipment/resources/local Explore and save old schema | Robust Save→Windows exit/restart→normal Continue and read-only replay; bad-save repair UX without destructive overwrite |
| Quality/run | Godot **4.7.2**; `apps/rpg-godot/tools/test/run-regressions.ps1` native-import then clean-copy 40/40 matrix; existing private Windows Debug embedded-PCK export | Add scoped gameplay tests to existing harness; do not fork runners | Full fresh checkout run, long-session/leak logs, multiple resolutions, native Windows package/manifest/rights matrix |

**External reuse decisions (no automatic dependency import):** Godot built-ins `CharacterBody2D`/collision, `NavigationAgent2D`/`NavigationRegion2D` **only if current top-down scene actually needs navmesh and its tests**, `AnimationPlayer/AnimationTree`, `AudioStreamPlayer2D`/Audio buses, `Theme`/Control focus and `ResourceSaver` are appropriate thin components. Existing repo top-down template is primary code donor; existing Dialogue Manager/NPS/Host are authoritative. ARPG Kit or third-party examples may be inspected **only after concrete source-version/license compatibility review**; do not import a whole plugin or engine. `Godot 4.7.2` actual on machine is pinned baseline; replacing its runtime/plugin versions needs evidence, not guesswork.

## 3. Execution sequence and concurrency without micro-approval

```text
PR #49 exact HEAD, independent W2 Review: runtime BASE ACCEPTED FOR DEVELOPMENT
        |
        +--> W3.0 rapid player-loop inventory, interfaces, ownership and diagnostics
        +--> W3.1 A–F independently owned full-function agent packages (3–5 active)
                  \
                   W3-I only shared-core writer and integrated Windows candidate
                       |
                       +--> W3.2 native cold-copy matrix + Save/Continue/replay
                       +--> W3.3 exact HEAD independent Review/P0-P1 repair
                               |  (Owner GUI pending ≠ coding STOP)
                               +--> W4.0 intake W3 independently reviewed candidate
                                        |
                                        +--> W4.1 staged production / polish lanes
                                                 W4-I single integrated build writer
                                        |
                                        +--> W4.2 long-run/QA and Windows Debug
                                        +--> W4.3 exact HEAD Review, one Owner GUI/AV
                                             consolidated test (if authorized)
```

**W3 source gates W4 runtime integration**: W4's documents can be refined in parallel; W4 implementation uses the fixed exact W3 candidate and its independent source Review, not a stale W2 branch. W3 technical Review can clear development into W4 even if Owner deferred W3 GUI; unverified GUI/AV stays OPEN until actually executed, not retroactively “pass.” P0/P1 source/Host/Save/authorizations block the affected code wave, not the independent upstream web work.

**Ownership:** W3 and W4 each have a **single Integrator**, not two competing integrated worktrees at once. Parallel Agent branches own local modules and tests; shared `project.godot`, `FRMWorldLevel`, `Player`/global input, `DataManager`/`SaveFileManager`, `FRMCampaignState`, HostBridge, NPS Conductor/Ledger/Event Catalog, menu transition are Integrator only. Shared modifications proposed as interface patches, never competing changes.

## 4. Product acceptance and explicit scope safety

Both waves must retain:
1. **CH0099 ceiling and fixed original outcomes**; optional enemy variants/skills/gear practice and map affordances are labelled `GAMEPLAY_ADAPTATION`, not source-authored facts. No secret future-age/realm/NPC knowledge introduced.
2. **One Host authoritative save/Canon and rewards**; NPS/Agent/UI can request actions but cannot write Canon or retroactively spawn story rewards. No duplicate XP/inventory/quest/event on death/reset/restart/replay.
3. **Separate default offline and optional Agent behavior**; no Live LLM proof claimed without actual authorized model calls, no paid/new network dependency.
4. **Rights**: current private nonredistributable internal debug/testing only; no copied book original passages, externally acquired art/audio/fonts without licensable and documented provenance.
5. **Evidence levels**: automated process success vs native Windows packaged responsiveness vs real player GUI audiovisual product proof vs Owner acceptance vs release/rights go are different gates.
6. **Deliverables**: exact implementation source SHA, base SHA, all PRs, independent exact-HEAD source Review, replayable commands and logs, test outcomes and known failures, private ZIP/EXE SHA, explicit proof/NOT VERIFIED list and pack navigation docs. No auto merge/public publishing.

## 5. Files, read order and independent future code prompts

**历史资料实际入口（2026-10-31 核对）**：[W3 Implement](../execution/g08-wave3-gameplay-systems/Implement.md) → [W3 Interfaces](../execution/g08-wave3-gameplay-systems/W3-Interfaces.md) → [W3 Source Pins](../execution/g08-wave3-gameplay-systems/W3-Source-Pins.md)。旧计划列出的 W3 `Spec.md` / `Plan.md` / `Documentation.md` / `LocalCodex-Task.md` 四个路径**并不存在于本次 main 树**，不能当作可访问的现行工作单；需追溯时查历史 PR/具体 Git SHA，不补造假文件。W4 可查其[历史 Spec](../execution/g08-wave4-productization/Spec.md)，同一阶段的 Plan/Implement/Documentation/LocalCodex-Task 仍属于历史工作。另见 [W3/W4 共用验收](../execution/g08-w3-w4-shared/Acceptance-and-Interfaces.md)。

**Current status**: planning-only, W3/W4 feature work not started by this branch. #49 W2 code technically reviewed and baseline eligible for continuing. Owner has not approved GUI acceptance, merges, public adaptation or distribution.
