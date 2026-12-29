# G08 Experience Gap Audit — 2026-10-20

## Baseline inspected

Runtime audit is pinned to PR #45 HEAD `21d47f148720c459cf99645beeaaabaabeb8540e`; PR #46 planning HEAD `644859ccdf3c8e99a19b0b3dbfa190baac19e1ca` is a documentation-only descendant with no `apps/rpg-godot` diff. The current playable story stops at CH0099.

Relevant implementation: `apps/rpg-godot/scripts/frm/frm_world_level.gd` (about 2,008 lines) owns map selection, 10 location layouts, objectives, interaction targets, gates, player skill input, direct training-dummy damage, HUD and most quest-stage actions. `FRMMapArt` draws static code-based landscapes/landmarks. Each location scene instances the existing world base and sets a map ID. Reusable systems include `CharacterEntity`, Player StateMachine/weapon attack, `HealthController`, `HitBox`/`HurtBox`, Inventory, Transfer, Dialogue Manager, `FRMCampaignState`, DataManager/SaveFileManager and NPS Conductor/Host Bridge.

## Player-facing gaps, ordered by impact

1. **Combat is not a map loop.** The repository has a reusable directional weapon attack and hit/hurt box framework, but the FRM maps currently create one straw target. Fireball calls the dummy's `HealthController` directly; no active FRM enemy AI, enemy encounter, tactical defense or defeat/respawn loop is wired into the maps. This makes damage feedback testable but does not give the player a real fight.
2. **Map layouts are illustrations, not spaces.** Ten named locations exist, but `FRMMapArt` uses static drawn rectangles/paths/landmarks. `FRMWorldLevel._build_boundaries()` creates only the outer boundary walls; interiors and route silhouettes are not collision-matched. Most map content is a fixed position target within a single 1024×576 screen, with little route choice, occlusion, discovery or return navigation.
3. **Progression actions are mostly objective clicks.** Existing chapter flags and gated routes reliably advance CH≤99, and W/R/F controls apply Host-side costs/limits for techniques. Outside the dummy's direct damage, skills do not interact with tactical enemies, cover, hazards or target behavior. `W` is also the default up movement key (while movement supports WASD), creating a collision with the wind-art hotkey after training.
4. **NPC presence is a prompt, not a situated world loop.** Existing Dialogue Manager resources and chapter-scoped character IDs support appropriate conversations, but most characters are represented by static labels/points and a Q prompt. There is little location behavior, ambient state, repeat dialogue reaction or player-readable persistent personal feedback.
5. **NPS is safe but visually sparse.** Existing four U4 stages preserve Host-owned fixed outcome/receipt/skip/replay semantics. Their current presentation is predominantly labels, code-drawn cues and procedural local sound; character blocking, camera language, animation layers and input-paced audio are limited. Changes must remain within those existing events.
6. **The interface exposes records more than action.** A real RPG panel already has status, inventory, quest, story/replay, growth, help, pause and local Agent pages, but the map HUD is a small text stack plus nearby target prompt and skill buttons. There is no coherent combat target/telegraph/resource loop or full-screen readable objective/navigation feedback. Existing menu/settings and save infrastructure should be polished, not replaced.
7. **End-to-end confidence is incomplete.** U4 has 33/33 archived process cases and a Windows startup smoke, but real input, audio, sustained play, save after spending resources, fresh-process Continue and unchanged-save replay were not verified. Windows export code exists; G08 needs exact-source package evidence and real input proof where available.

## Product priorities for G08

- Make the player choose routes and discover usable space; match visible terrain to collision and keep every intended route reachable.
- Reuse existing combat/health/weapon systems to make readable, recoverable encounters. Build only optional/non-lethal or gameplay-adaptation encounters that do not change fixed chapter outcomes.
- Make W/R/F cultivation consequential against those encounters while preserving Host-owned resource checks, save and one-time progress.
- Make existing NPCs feel situated and responsive within their already established source timepoints.
- Upgrade at least two existing NPS performances with staged camera, character movement, layered audio/visual cues and safe interruption/skip/replay cleanup, without adding plot beats or events.
- Turn the HUD/guide/menu into a clear player-facing action surface; preserve accessibility, keyboard focus, Save/Continue compatibility and existing page routes.
- Deliver one Windows Debug package from the exact integrated HEAD with logs/hashes and honest GUI status.

## Reuse decision

Reuse the current Godot RPG template systems (CharacterEntity, StateMachine, weapons, HealthController, Inventory, Transfer), existing map base/art, Dialogue Manager, Host + Save, and NPS Conductor/Stages. Extend/adapt isolated gameplay parts and existing source stages. Do not bring in a new engine, second state authority, second dialogue system, second save format, or unreviewed third-party package. Any third-party/adaptation asset rights remain separately unresolved.
