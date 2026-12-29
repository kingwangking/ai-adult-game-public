# BOOK-FRM Opening / Seven Xuan Gate Beat and Cue Map

Status: **internal adaptation worksheet** for the currently integrated playable chapters. Source observations are keyed to the local BOOK-FRM packet; this file intentionally contains no raw novel text. It records player-facing adaptation, not an author-approved production script.

| Chapter / source | Game event or map | Beat / cue | Player-facing form | Host boundary and fallback |
| --- | --- | --- | --- | --- |
| CH0001 | frm_map_rural_village | Home, family needs, gathering | Walk, gather firewood/red berries, speak with family, meet Third Uncle | Chapter flags gate departure. Gathering rewards are explicit gameplay adaptation; no source combat is added. |
| CH0001–CH0002 | frm_event_departure_from_home | home_at_night, gathering_firewood, leaving_home; optional departure_detail_0..2 | Clickable vector tableau, authored Chinese text, inspectable source-time notes, locally synthesized motif with mute toggle | Existing catalog and NPS Host commit the story flag. If audio generation is unavailable, the same stage continues silently; skip/abort stays in existing NPS lifecycle. |
| CH0002 | frm_map_qingniu_town | Inn rest and escort handoff | Walk to inn marker, authored Third Uncle and Wang Hufa dialogue on Q, E for progression | Dialogue Manager writes only the character's private Explore topics. Escort progression remains a separate world action. |
| CH0003–CH0005 | frm_map_caixia_intake_route | Bamboo slope → broken rock → rope → noon cutoff | Traverse landmarks, inspect Yue Tangzhu, receive the source-fixed missed-cutoff/record-pupil outcome | The result is not a player-selectable canon branch. |
| CH0003–CH0005 | frm_event_qixuan_admission_trial | arrive_at_qixuan, begin_cliff_trial, three climb_storyboard_step_* cues, nominal_disciple_placement; optional qixuan_detail_0..2 | Original vector storyboard, inspectable notes, three-input climb interaction, authored Chinese outcome text | Existing catalog commits only the approved placement flag. Climb inputs animate the storyboard and cannot turn the fixed result into a summit win. |
| CH0005–CH0010 | frm_map_shenshou_valley, frm_map_red_water_peak | Medicine work, CH0006 straw practice adaptation, unnamed formula, first layer, CH0010 bottle | Real RPG movement/combat/HealthController, inventory, chapter flags, equipment cleanup, Q character dialogue, E progression | Only authored world actions grant their listed one-time adaptation rewards. Formula and bottle remain unnamed/unexplained where the source leaves them so. |

## Media substitutions and rights

- The two NPS scenes use procedural vector drawing and authored text in existing NPSStage scenes. The departure motif is synthesized from code; there is no recording/sample or network dependency.
- Existing Godot Control, AudioStreamPlayer, Dialogue Manager, Host catalog, conductor and save-backed outcome ledger are reused. This worksheet does not add a renderer, player, save manager, provider or new package dependency.
- Fallbacks are the same local scene with text, silent audio when needed, skip/abort through the existing Stage contract, and the saved story journal's read-only replay.
- All adapted text and code-drawn media are LOCAL_INTERNAL_UNLICENSED until novel adaptation, template media, fonts and distribution rights receive separate review. No generated/commissioned art, voice, or music is included in this candidate; no external asset cost was incurred.

For exact file-level hashes, provenance, license evidence, replacement notes and release eligibility, see Asset-Manifest.csv. Source facts and transformation boundaries are in Source-Packet.md and Source-Game-Mapping.md.
