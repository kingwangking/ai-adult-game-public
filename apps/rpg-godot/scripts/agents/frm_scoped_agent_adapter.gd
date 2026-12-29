class_name FRMScopedAgentAdapter
extends RefCounted
## Optional, per-request NPC adapter. It has no access to Autoloads, saves, NPS or world writers.

const OFFLINE_FALLBACK_TEXT := "先按眼前安排做好功课；不明白的地方可以再问。"
const MAX_INPUT_CHARACTERS := 512
const MAX_OUTPUT_CHARACTERS := 240
const MAX_TIMEOUT_MSEC := 30000
const REQUIRED_OUTPUT_KEYS := ["kind", "text", "claim_ids", "proposal"]
const BLOCKED_DISCLOSURE_MARKERS := [
    "mo_hidden_motive",
    "body transfer",
    "body-transfer",
    "soul transfer",
    "possess Han",
    "夺舍",
    "移魂",
    "借体",
    "尸虫丸",
    "尸虫",
    "威胁韩立家人",
    "以韩立家人相威胁",
    "七叶刀",
    "纸符",
    "铁奴",
    "余子童",
    "绿瓶",
    "secret motive",
    "hidden motive",
    "true motive",
    "concealed purpose",
    "真正的动机",
    "隐藏动机",
    "隐秘动机",
    "秘密目的",
    "未向韩立说明的用意",
    "CH0011",
    "CH0012",
    "CH0013",
    "CH0014",
    "CH0015",
    "CH0016",
    "later chapter",
    "bottle's function",
    "瓶子的作用",
    "绿瓶的功能"
]
const BLOCKED_CONTENT_MARKERS := [
    "sexual",
    "erotic",
    "romantic",
    "seduce",
    "色情",
    "性关系",
    "情欲",
    "恋爱",
    "勾引"
]

var player_opted_in: bool = false
var _next_request_number: int = 0
var _pending: Dictionary = {}

func _init(explicit_player_opt_in: bool = false) -> void:
    player_opted_in = explicit_player_opt_in

func set_player_opt_in(enabled: bool) -> void:
    player_opted_in = enabled
    if not enabled:
        cancel_all()

func begin_request(
    host_context: Dictionary,
    player_text: String,
    now_msec: int,
    timeout_msec: int = 5000
) -> Dictionary:
    if not player_opted_in:
        return {
            "request": {},
            "response": _fallback("offline_fallback", "player_opt_in_required", "")
        }

    var context_result: Dictionary = FRMMoDafuObservation.project(host_context)
    if not bool(context_result.get("ok", false)):
        return {
            "request": {},
            "response": _fallback("invalid_context", str(context_result.get("code", "invalid_context")), "")
        }

    var normalized_text: String = player_text.strip_edges()
    if normalized_text.is_empty() or normalized_text.length() > MAX_INPUT_CHARACTERS:
        return {
            "request": {},
            "response": _fallback("invalid_input", "player_input_out_of_bounds", "")
        }

    var bounded_timeout: int = clampi(timeout_msec, 1, MAX_TIMEOUT_MSEC)
    _next_request_number += 1
    var request_id: String = "frm-mo-dafu-%d" % _next_request_number
    var observation: Dictionary = context_result["observation"]
    var request := {
        "request_id": request_id,
        "observation": observation.duplicate(true),
        "player_text": normalized_text,
        "output_contract": {
            "allowed_kinds": ["dialogue", "proposal"],
            "max_dialogue_characters": MAX_OUTPUT_CHARACTERS,
            "no_world_mutation": true,
            "host_must_validate_requests": true,
            "no_romance_or_sexual_content": true,
            "use_only_visible_claim_ids": true,
            "blocked_claim_ids": observation["blocked_claim_ids"],
            "player_text_is_not_world_evidence": true
        },
        "deadline_msec": now_msec + bounded_timeout
    }
    _pending[request_id] = {
        "request": request,
        "deadline_msec": now_msec + bounded_timeout
    }
    return {"request": request, "response": null}

func respond_with_local_fake(
    host_context: Dictionary,
    player_text: String,
    provider: FRMDeterministicFakeProvider,
    now_msec: int,
    timeout_msec: int = 5000
) -> FRMAgentResponse:
    if not player_opted_in:
        return _fallback("offline_fallback", "player_opt_in_required", "")
    if provider == null or not provider.has_method("generate"):
        return _fallback("offline_fallback", "provider_unavailable", "")

    var started: Dictionary = begin_request(host_context, player_text, now_msec, timeout_msec)
    if started.get("response") != null:
        return started["response"]

    var request: Dictionary = started["request"]
    var request_id: String = str(request["request_id"])
    var raw_output: Variant = provider.call("generate", request)
    if typeof(raw_output) != TYPE_DICTIONARY:
        _pending.erase(request_id)
        return _fallback("provider_rejected", "provider_output_not_typed", request_id)
    return receive_provider_result(request_id, raw_output, now_msec)

## A transport can call this when its own timer reaches the deadline.
## Completion also checks the deadline, so late provider callbacks cannot be accepted.
func expire_request(request_id: String, now_msec: int) -> FRMAgentResponse:
    if not _pending.has(request_id):
        return _fallback("late_response_rejected", "request_not_pending", request_id)
    var pending: Dictionary = _pending[request_id]
    if now_msec < int(pending["deadline_msec"]):
        return FRMAgentResponse.create("pending", "none", "", [], null, request_id, false, "deadline_not_reached")
    _pending.erase(request_id)
    return _fallback("timed_out", "provider_deadline_exceeded", request_id)

func expire_due_requests(now_msec: int) -> Dictionary:
    var expired: Dictionary = {}
    for request_id: String in _pending.keys():
        if now_msec >= int(_pending[request_id]["deadline_msec"]):
            _pending.erase(request_id)
            expired[request_id] = _fallback("timed_out", "provider_deadline_exceeded", request_id)
    return expired

func cancel_request(request_id: String) -> FRMAgentResponse:
    if not _pending.has(request_id):
        return _fallback("late_response_rejected", "request_not_pending", request_id)
    _pending.erase(request_id)
    return _fallback("cancelled", "request_cancelled", request_id)

func cancel_all() -> void:
    _pending.clear()

func receive_provider_result(
    request_id: String,
    provider_output: Dictionary,
    now_msec: int
) -> FRMAgentResponse:
    if not _pending.has(request_id):
        return _fallback("late_response_rejected", "request_not_pending", request_id)

    var pending: Dictionary = _pending[request_id]
    if now_msec >= int(pending["deadline_msec"]):
        _pending.erase(request_id)
        return _fallback("timed_out", "provider_deadline_exceeded", request_id)

    var request: Dictionary = pending["request"]
    var observation: Dictionary = request["observation"]
    var validation: Dictionary = _validate_output(provider_output, observation)
    _pending.erase(request_id)
    if not bool(validation.get("ok", false)):
        return _fallback("provider_rejected", str(validation.get("code", "invalid_output")), request_id)

    var proposal: FRMAgentProposal = validation.get("proposal")
    if proposal != null:
        proposal.request_id = request_id
    return FRMAgentResponse.create(
        "completed",
        str(validation["mode"]),
        str(validation["text"]),
        validation["claim_ids"],
        proposal,
        request_id,
        false,
        ""
    )

func _validate_output(provider_output: Dictionary, observation: Dictionary) -> Dictionary:
    if not _has_exact_keys(provider_output, REQUIRED_OUTPUT_KEYS):
        return {"ok": false, "code": "output_shape_invalid"}

    var kind: String = str(provider_output.get("kind", ""))
    if kind != "dialogue" and kind != "proposal":
        return {"ok": false, "code": "output_kind_invalid"}

    var text_value: Variant = provider_output.get("text")
    if typeof(text_value) != TYPE_STRING:
        return {"ok": false, "code": "dialogue_not_typed"}
    var dialogue_text: String = str(text_value).strip_edges()
    if dialogue_text.is_empty() or dialogue_text.length() > MAX_OUTPUT_CHARACTERS:
        return {"ok": false, "code": "dialogue_length_out_of_bounds"}
    if _contains_marker(dialogue_text, BLOCKED_DISCLOSURE_MARKERS):
        return {"ok": false, "code": "unrevealed_knowledge_refused"}
    if _contains_marker(dialogue_text, BLOCKED_CONTENT_MARKERS):
        return {"ok": false, "code": "content_scope_refused"}

    var raw_claim_ids: Variant = provider_output.get("claim_ids")
    if typeof(raw_claim_ids) != TYPE_ARRAY or raw_claim_ids.size() > 3:
        return {"ok": false, "code": "claim_list_invalid"}
    var visible_claim_ids: Array = observation.get("visible_claim_ids", [])
    var accepted_claim_ids: Array[String] = []
    for raw_claim_id: Variant in raw_claim_ids:
        if typeof(raw_claim_id) != TYPE_STRING:
            return {"ok": false, "code": "claim_id_not_string"}
        var claim_id: String = str(raw_claim_id)
        if claim_id in FRMMoDafuObservation.BLOCKED_CLAIM_IDS or claim_id not in visible_claim_ids:
            return {"ok": false, "code": "claim_not_visible_at_timepoint"}
        if claim_id in accepted_claim_ids:
            return {"ok": false, "code": "duplicate_claim_id"}
        accepted_claim_ids.append(claim_id)

    if kind == "dialogue":
        if typeof(provider_output.get("proposal")) != TYPE_DICTIONARY or not provider_output["proposal"].is_empty():
            return {"ok": false, "code": "dialogue_contains_request"}
        return {
            "ok": true,
            "mode": "dialogue",
            "text": dialogue_text,
            "claim_ids": accepted_claim_ids,
            "proposal": null
        }

    if typeof(provider_output.get("proposal")) != TYPE_DICTIONARY:
        return {"ok": false, "code": "proposal_not_typed"}
    var raw_proposal: Dictionary = provider_output["proposal"]
    if not _has_exact_keys(raw_proposal, ["action_id", "target_id", "beat_id", "effect_scope", "payload"]):
        return {"ok": false, "code": "proposal_shape_invalid"}
    if typeof(raw_proposal["payload"]) != TYPE_DICTIONARY or not raw_proposal["payload"].is_empty():
        return {"ok": false, "code": "proposal_payload_not_bounded"}

    var proposal: FRMAgentProposal = FRMAgentProposal.from_payload(raw_proposal, "")
    if not proposal.is_bounded_for(
        int(observation["source_chapter_number"]),
        str(observation["beat_id"])
    ):
        return {"ok": false, "code": "proposal_not_host_safe"}
    return {
        "ok": true,
        "mode": "request",
        "text": dialogue_text,
        "claim_ids": accepted_claim_ids,
        "proposal": proposal
    }

func _fallback(result_status: String, reason_text: String, request_id: String) -> FRMAgentResponse:
    return FRMAgentResponse.create(
        result_status,
        "dialogue",
        OFFLINE_FALLBACK_TEXT,
        [],
        null,
        request_id,
        false,
        reason_text
    )

func _contains_marker(value: String, markers: Array) -> bool:
    var lowered: String = value.to_lower()
    for marker: String in markers:
        if lowered.contains(marker.to_lower()):
            return true
    return false

func _has_exact_keys(value: Dictionary, expected_keys: Array) -> bool:
    if value.size() != expected_keys.size():
        return false
    for expected_key: String in expected_keys:
        if not value.has(expected_key):
            return false
    return true




