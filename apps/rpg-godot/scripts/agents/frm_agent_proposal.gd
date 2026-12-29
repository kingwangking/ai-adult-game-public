class_name FRMAgentProposal
extends RefCounted
## A proposal is a typed request for a presentation-only Host check.
## It is never an accepted action and cannot write world/save state.

const ALLOWED_ACTION_ID := "frm_request.show_straw_figure_prompt"
const ALLOWED_TARGET_ID := "frm_char_han_li"
const ALLOWED_BEAT_ID := "frm_beat_first_instructions"
const ALLOWED_EFFECT_SCOPE := "presentation_only"

var request_id: String = ""
var action_id: String = ""
var target_id: String = ""
var beat_id: String = ""
var effect_scope: String = ""
var mutates_world: bool = false
var requires_host_validation: bool = true

static func from_payload(payload: Dictionary, owner_request_id: String) -> FRMAgentProposal:
    var proposal := FRMAgentProposal.new()
    proposal.request_id = owner_request_id
    proposal.action_id = str(payload.get("action_id", ""))
    proposal.target_id = str(payload.get("target_id", ""))
    proposal.beat_id = str(payload.get("beat_id", ""))
    proposal.effect_scope = str(payload.get("effect_scope", ""))
    return proposal

func is_bounded_for(source_chapter_number: int, current_beat_id: String) -> bool:
    return action_id == ALLOWED_ACTION_ID \
        and target_id == ALLOWED_TARGET_ID \
        and beat_id == ALLOWED_BEAT_ID \
        and current_beat_id == ALLOWED_BEAT_ID \
        and source_chapter_number == 6 \
        and effect_scope == ALLOWED_EFFECT_SCOPE \
        and not mutates_world \
        and requires_host_validation

