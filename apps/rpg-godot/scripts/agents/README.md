# Scoped FRM NPC Adapter

This local-only adapter is player-opt-in and defaults off. For the authored CH0030 Mo confession interaction, the Host context must be:

```gdscript
{
    "actor_id": "frm_char_mo_dafu",
    "timepoint_id": "frm_t3_mo_return_confession",
    "source_chapter_number": 30,
    "beat_id": "frm_beat_mo_age_and_formula_revelation",
    "game_chapter_id": "frm_seven_mystic_gate",
    "player_id": "frm_char_han_li",
    "player_age_stage": "child"
}
```

The UI sends player text only. It should use its existing explicit opt-in state and pass the Host-derived context to `FRMScopedAgentAdapter.respond_with_local_fake(context, player_text, FRMDeterministicFakeProvider.new(), Time.get_ticks_msec())`. An empty or mismatched context falls back safely. The CH0030 observation records Han as 14 and Mo's age 37 as Mo's self-report; it includes only claims visible through CH0030. Responses and the existing presentation-only proposal contract cannot write Host or save state. This fake provider is deterministic and offline; live inference is not implemented or tested.
