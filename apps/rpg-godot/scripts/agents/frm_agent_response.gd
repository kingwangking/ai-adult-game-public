class_name FRMAgentResponse
extends RefCounted
## Result value returned by the optional Mo Dafu adapter.
## It carries no authority to change Canon, quests, XP, inventory or saves.

var status: String = "offline_fallback"
var mode: String = "dialogue"
var text: String = ""
var source_claim_ids: Array[String] = []
var proposal: FRMAgentProposal = null
var request_id: String = ""
var gameplay_blocked: bool = false
var reason: String = ""

static func create(
    result_status: String,
    result_mode: String,
    result_text: String,
    claim_ids: Array,
    result_proposal: FRMAgentProposal,
    owner_request_id: String,
    blocks_gameplay: bool,
    result_reason: String
) -> FRMAgentResponse:
    var result := FRMAgentResponse.new()
    result.status = result_status
    result.mode = result_mode
    result.text = result_text
    for claim_id: Variant in claim_ids:
        result.source_claim_ids.append(str(claim_id))
    result.proposal = result_proposal
    result.request_id = owner_request_id
    result.gameplay_blocked = blocks_gameplay
    result.reason = result_reason
    return result

