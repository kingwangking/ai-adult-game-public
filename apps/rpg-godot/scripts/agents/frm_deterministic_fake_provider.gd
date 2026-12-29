class_name FRMDeterministicFakeProvider
extends RefCounted
## Local deterministic test provider. No network, key, filesystem, clock or game-state access.

var call_count: int = 0
## Tests may set a malformed response to prove the adapter rejects it.
var test_override_output: Dictionary = {}

func generate(request: Dictionary) -> Dictionary:
    call_count += 1
    if not test_override_output.is_empty():
        return test_override_output.duplicate(true)

    var observation: Dictionary = request.get("observation", {})
    var player_text: String = str(request.get("player_text", ""))
    var chapter_number: int = int(observation.get("source_chapter_number", 0))
    var beat_id: String = str(observation.get("beat_id", ""))

    if chapter_number == 30 and beat_id == "frm_beat_mo_age_and_formula_revelation":
        return {
            "kind": "dialogue",
            "text": "我是墨居仁，今年三十七岁。早年受暗算后，我查到的办法，是请练成第四层长春功的人，以长春气助我恢复精元。此前试过数百名孩子，只有你能修习这口诀。",
            "claim_ids": [
                "mo_self_reports_age_37",
                "mo_claims_fourth_layer_changchun_gong_is_remedy",
                "mo_says_hundreds_of_children_could_not_learn_formula"
            ],
            "proposal": {}
        }

    if chapter_number == 6 and beat_id == "frm_beat_first_instructions" \
            and (player_text.contains("草人") or player_text.contains("练习") or player_text.contains("功课")):
        return {
            "kind": "proposal",
            "text": "草人基础练习由其他师傅教授；我不亲自教武艺。",
            "claim_ids": ["basic_lessons_include_horse_stance_and_straw_figures"],
            "proposal": {
                "action_id": FRMAgentProposal.ALLOWED_ACTION_ID,
                "target_id": FRMAgentProposal.ALLOWED_TARGET_ID,
                "beat_id": FRMAgentProposal.ALLOWED_BEAT_ID,
                "effect_scope": FRMAgentProposal.ALLOWED_EFFECT_SCOPE,
                "payload": {}
            }
        }

    var claims: Array = observation.get("visible_claim_ids", [])
    if "mo_is_respected_gate_physician" in claims:
        return {
            "kind": "dialogue",
            "text": "我是墨大夫，医药功课由我安排。",
            "claim_ids": ["mo_is_respected_gate_physician", "mo_selects_han_and_zhang_for_medicine_work"],
            "proposal": {}
        }

    return {
        "kind": "dialogue",
        "text": "先按眼前安排做好功课；不明白的地方可以再问。",
        "claim_ids": [],
        "proposal": {}
    }



