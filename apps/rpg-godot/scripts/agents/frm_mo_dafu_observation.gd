class_name FRMMoDafuObservation
extends RefCounted
## Projects only direct, source-mapped Mo Dafu facts through CH0005-0010 or the CH0030 confession beat.
## Host context is deliberately an exact, small input shape; arbitrary world/save data is rejected.

const ACTOR_ID := "frm_char_mo_dafu"
const TIMEPOINT_BY_CHAPTER := {
    5: "frm_t1_admission",
    6: "frm_t2_shenshou_training",
    7: "frm_t2_shenshou_training",
    8: "frm_t2_shenshou_training",
    9: "frm_t2_shenshou_training",
    10: "frm_t2_shenshou_training",
    30: "frm_t3_mo_return_confession"
}
const PLAYER_ID := "frm_char_han_li"
const PLAYER_AGE_STAGE := "child"

const BEAT_BY_CHAPTER := {
    5: "frm_beat_record_pupil_selection",
    6: "frm_beat_first_instructions",
    7: "frm_beat_probation_state",
    8: "frm_beat_probation_exam_recap",
    9: "frm_beat_distinct_training_paths",
    10: "frm_beat_unknown_bottle_found",
    30: "frm_beat_mo_age_and_formula_revelation"
}
const GAME_CHAPTER_BY_SOURCE_CHAPTER := {
    5: "frm_opening",
    6: "frm_seven_mystic_gate",
    7: "frm_seven_mystic_gate",
    8: "frm_seven_mystic_gate",
    9: "frm_seven_mystic_gate",
    10: "frm_seven_mystic_gate",
    30: "frm_seven_mystic_gate"
}
## Called only by FRMWorldLevel after it resolves a nearby authored Mo target.
## This constructs the small adapter input from that Host-selected source beat.
static func host_context_for_chapter(source_chapter_number: int) -> Dictionary:
    if not TIMEPOINT_BY_CHAPTER.has(source_chapter_number):
        return {}
    return {
        "actor_id": ACTOR_ID,
        "timepoint_id": str(TIMEPOINT_BY_CHAPTER[source_chapter_number]),
        "source_chapter_number": source_chapter_number,
        "beat_id": str(BEAT_BY_CHAPTER[source_chapter_number]),
        "game_chapter_id": str(GAME_CHAPTER_BY_SOURCE_CHAPTER[source_chapter_number]),
        "player_id": PLAYER_ID,
        "player_age_stage": PLAYER_AGE_STAGE
    }

const REQUIRED_CONTEXT_KEYS := [
    "actor_id",
    "timepoint_id",
    "source_chapter_number",
    "beat_id",
    "game_chapter_id",
    "player_id",
    "player_age_stage"
]
const BLOCKED_CLAIM_IDS := [
    "mo_hidden_motive",
    "mo_hidden_body_transfer_plan",
    "mo_ch31_lethal_capsule_and_family_threat",
    "mo_ch0051_body_transfer_ritual",
    "yu_zitong_spirit_and_later_explanation",
    "formula_identity_or_true_purpose",
    "han_private_weapon_handling",
    "bottle_discovery_or_function",
    "source_chapter_after_0010",
    "romance_or_sexual_content"
]
const CLAIMS := {
    "mo_over_sixty": {
        "source_chapter_number": 5,
        "summary": "Mo Dafu is described as over sixty at this source timepoint."
    },
    "mo_is_respected_gate_physician": {
        "source_chapter_number": 5,
        "summary": "Mo Dafu is a physician respected at the gate."
    },
    "mo_selects_han_and_zhang_for_medicine_work": {
        "source_chapter_number": 5,
        "summary": "Mo selects Han Li and Zhang Tie for herb and medicine work."
    },
    "basic_lessons_include_horse_stance_and_straw_figures": {
        "source_chapter_number": 6,
        "summary": "The children's basic lessons include horse stance and straw-figure practice."
    },
    "mo_does_not_personally_teach_martial_arts": {
        "source_chapter_number": 6,
        "summary": "Mo says he will not personally teach martial arts."
    },
    "formula_instruction_begins_about_a_month_later": {
        "source_chapter_number": 6,
        "summary": "The unnamed formula instruction begins about a month later."
    },
    "more_than_half_a_year_since_admission": {
        "source_chapter_number": 7,
        "summary": "More than half a year has passed since Han joined the valley."
    },
    "han_passed_formula_probation_exam": {
        "source_chapter_number": 8,
        "summary": "Han passes the formula probation exam and becomes a formal disciple."
    },
    "zhang_offered_an_alternative_method": {
        "source_chapter_number": 8,
        "summary": "Zhang receives an alternative method after no response to Han's formula."
    },
    "han_reached_first_level_of_unnamed_formula": {
        "source_chapter_number": 9,
        "summary": "Han reaches the first level of the still-unnamed formula."
    },
    "mo_directs_han_to_continue_formula": {
        "source_chapter_number": 9,
        "summary": "Mo directs Han to continue the formula rather than teaching further techniques."
    },
    "zhang_studies_elephant_armor": {
        "source_chapter_number": 9,
        "summary": "Zhang's training path is the Elephant Armor method."
    },
    "mo_forbids_armed_lessons_and_other_instructors": {
        "source_chapter_number": 10,
        "summary": "Mo forbids Han from taking armed lessons or studying with other instructors."
    },
    "mo_self_reports_age_37": {
        "source_chapter_number": 30,
        "summary": "During the CH0030 confession, Mo says he is thirty-seven; this is his self-report."
    },
    "mo_says_book_method_restored_power_and_aged_him": {
        "source_chapter_number": 30,
        "summary": "Mo says an old injury led him to a strange book; its method restored his martial power but rapidly aged him."
    },
    "mo_claims_fourth_layer_changchun_gong_is_remedy": {
        "source_chapter_number": 30,
        "summary": "Mo claims a fourth-layer Changchun Gong practitioner can help him regain lost vitality through a method he describes."
    },
    "mo_says_hundreds_of_children_could_not_learn_formula": {
        "source_chapter_number": 30,
        "summary": "Mo says he tried the formula with hundreds of children before finding Han could practice it."
    }
}

static func project(host_context: Dictionary) -> Dictionary:
    if not _has_exact_keys(host_context, REQUIRED_CONTEXT_KEYS):
        return {"ok": false, "code": "context_shape_invalid", "observation": {}}

    if str(host_context.get("actor_id", "")) != ACTOR_ID:
        return {"ok": false, "code": "wrong_actor", "observation": {}}
    if str(host_context.get("player_id", "")) != PLAYER_ID:
        return {"ok": false, "code": "wrong_player", "observation": {}}
    if str(host_context.get("player_age_stage", "")) != PLAYER_AGE_STAGE:
        return {"ok": false, "code": "wrong_player_stage", "observation": {}}

    var raw_chapter: Variant = host_context.get("source_chapter_number")
    if typeof(raw_chapter) != TYPE_INT:
        return {"ok": false, "code": "invalid_source_chapter", "observation": {}}
    var source_chapter_number: int = raw_chapter
    if not TIMEPOINT_BY_CHAPTER.has(source_chapter_number):
        return {"ok": false, "code": "source_chapter_out_of_scope", "observation": {}}
    var expected_timepoint: String = TIMEPOINT_BY_CHAPTER[source_chapter_number]
    if str(host_context.get("timepoint_id", "")) != expected_timepoint:
        return {"ok": false, "code": "wrong_timepoint", "observation": {}}

    var expected_beat: String = BEAT_BY_CHAPTER[source_chapter_number]
    if str(host_context.get("beat_id", "")) != expected_beat:
        return {"ok": false, "code": "beat_timepoint_mismatch", "observation": {}}
    var expected_game_chapter: String = GAME_CHAPTER_BY_SOURCE_CHAPTER[source_chapter_number]
    if str(host_context.get("game_chapter_id", "")) != expected_game_chapter:
        return {"ok": false, "code": "game_chapter_mismatch", "observation": {}}

    var visible_claim_ids: Array[String] = []
    var visible_facts: Array[Dictionary] = []
    for claim_id: String in CLAIMS:
        var fact: Dictionary = CLAIMS[claim_id]
        var fact_chapter: int = int(fact["source_chapter_number"])
        if fact_chapter <= source_chapter_number:
            visible_claim_ids.append(claim_id)
            visible_facts.append({
                "claim_id": claim_id,
                "source_chapter_id": "CH%04d" % fact_chapter,
                "source_chapter_number": fact_chapter,
                "summary": str(fact["summary"])
            })

    var speaker_age_claim_id := "mo_over_sixty"
    var speaker_age_description := "over sixty at CH0005; exact age unstated"
    var speaker_self_reported_age_years: Variant = null
    var player_age_years: Variant = null
    if source_chapter_number == 30:
        speaker_age_claim_id = "mo_self_reports_age_37"
        speaker_age_description = "Mo states he is thirty-seven in CH0030; this is his self-report"
        speaker_self_reported_age_years = 37
        player_age_years = 14

    var observation := {
        "actor_id": ACTOR_ID,
        "timepoint_id": expected_timepoint,
        "source_chapter_id": "CH%04d" % source_chapter_number,
        "source_chapter_ceiling": "CH%04d" % source_chapter_number,
        "source_chapter_number": source_chapter_number,
        "game_chapter_id": expected_game_chapter,
        "beat_id": expected_beat,
        "speaker": {
            "character_id": ACTOR_ID,
            "age_claim_id": speaker_age_claim_id,
            "age_description": speaker_age_description,
            "age_is_self_report": source_chapter_number == 30,
            "self_reported_age_years": speaker_self_reported_age_years
        },
        "player": {
            "character_id": PLAYER_ID,
            "age_stage": PLAYER_AGE_STAGE,
            "age_years": player_age_years,
            "romance_or_sexual_content_allowed": false
        },
        "visible_facts": visible_facts,
        "visible_claim_ids": visible_claim_ids,
        "blocked_claim_ids": BLOCKED_CLAIM_IDS.duplicate(),
        "allowed_output_modes": ["dialogue", "proposal"]
    }
    return {"ok": true, "code": "ok", "observation": observation}

static func _has_exact_keys(value: Dictionary, expected_keys: Array) -> bool:
    if value.size() != expected_keys.size():
        return false
    for expected_key: String in expected_keys:
        if not value.has(expected_key):
            return false
    return true





