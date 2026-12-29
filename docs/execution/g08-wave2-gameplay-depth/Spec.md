# G08-W2 Full Gameplay Depth — Spec

**Owner intent**: after G08 #47's P1 clean-import fix is reviewed, continue one more **large, cohesive** gameplay experience iteration inside existing CH0001–CH0099. No story extension, no book-dissection work in local Codex, no new Host/Save/NPS runtime architecture. Source baseline will be **exact remediated #47 HEAD, not current failing SHA `3e6e84f4`**.

## Must work as one game

1. Real navigable level/world interactions with collision and visible navigation, not illustration-only markers.
2. Real repeatable enemy combat using current player HurtBox/HitBox, W/R/F spells, gear/health/resources with transparent telegraph/retry/defeat.
3. Situated NPCs whose location, identity, timepoint and private Explore data remain bounded and persisted.
4. Quality existing events in sound, animation, camera/scene, skip/replay/pause with safe resource fallback.
5. Usable menu/in-world map/HUD/journal/equipment/settings/audio controls and Save/Continue.
6. A real Windows internal packaged build with reproducible *fresh-checkout FIRST Godot import*; no **new game-script parser errors**.

## Hard validation

- #47 P1 F-G08-47-01 **closed by new exact-head independent re-review before launch**. If local fix is still ongoing, do not start a separate Codex Integrator from old head.
- All source pin/borrowed media license checks. No new CH0100+ Story Event/Stage/Quest; no legacy save loss or duplicated Canon rewards.
- Test real hit/attack/death, collisions, resources, item equipment persistence, map transitions, NPC availability and replay state.
- Existing 35 regression processes are baseline, not guaranteed to pass until first clean import is repaired; independently validate first editor import and complete new expanded suite.
- GUI, real audio, process-restart Continue and Owner usability must be **NOT VERIFIED** unless really executed; Godot headless and Windows title startup are insufficient.
- Candidate only stays Draft/internal, no merge/public game release/paid online models.

## Deliverables

W2-A/B/C/D/E multi-agent full-function changes and W2-I integration; exact SHA + tests + Windows private Debug package/launch + artifact hashes; an Owner-concentrated playable walkthrough and known unverified list; Draft PR and independent source Review.

**Separate upstream knowledge route**: [book-dissect PR #12](https://github.com/kingwangking/book-dissect/pull/12) keeps operating. It is not a local Codex work package, source dependency, review gate or request to read future novel materials.
