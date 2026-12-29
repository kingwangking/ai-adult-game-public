class_name NPSOutcomeLedger
extends RefCounted
## An adapter over the *existing* DataManager / SaveFileManager authority.
## No AI, media, or external caller can grant quest rewards from Stage events.
const SKIP_AND_RESOLVE := "skip_and_resolve"
const SKIP_DISPLAY_ONLY := "skip_display_only"
const NOT_SKIPPABLE := "not_skippable_yet"

var _save_owner: SaveFileManager

func _init(save_owner: SaveFileManager) -> void:
    _save_owner = save_owner

func _file() -> SaveFileManager:
    return _save_owner

func _receipt_error(code: String) -> Dictionary:
    return {"ok": false, "code": code}

func _checkpoint_receipts_valid(id: String, activation: Dictionary) -> bool:
    var allowed: Dictionary = activation.get("allowed_effects", {})
    var checkpoints: Dictionary = activation.get("checkpoints", {})
    for checkpoint_id: Variant in checkpoints:
        var receipt: Dictionary = checkpoints[checkpoint_id]
        if not checkpoint_id is String or not allowed.has(checkpoint_id) \
                or receipt.get("status") != "applied" \
                or receipt.get("checkpoint_id") != checkpoint_id \
                or receipt.get("activation_id") != id \
                or receipt.get("effect_id") != id + ":" + checkpoint_id \
                or receipt.get("effect_type") != allowed[checkpoint_id] \
                or not receipt.get("value") is String or str(receipt.get("value")).is_empty():
            return false
    return true

func _save(staged: Dictionary, previous: Dictionary) -> bool:
    var file: SaveFileManager = _file()
    file.nps_activations = staged
    var error: Error = file.write_save_file()
    if error != OK:
        file.nps_activations = previous
        return false
    return true

func begin_activation(id: String, event_id: String, skip_policy: String, allowed_effects: Dictionary, mandatory: Array = [], business_plan: Dictionary = {}) -> Dictionary:
    if id.is_empty() or event_id.is_empty():
        return _receipt_error("invalid_activation")
    if skip_policy not in [SKIP_AND_RESOLVE, SKIP_DISPLAY_ONLY, NOT_SKIPPABLE]:
        return _receipt_error("invalid_skip_policy")
    # The authoritative event ID, not the presence of a plan, decides contract.
    var definition: Dictionary = NPSApprovedEventCatalog.get_definition(event_id)
    if not definition.is_empty():
        if business_plan.is_empty():
            return _receipt_error("author_plan_required")
        if definition.get("business_plan") != business_plan:
            return _receipt_error("unapproved_reward")
        if definition.get("allowed_effects") != allowed_effects or definition.get("mandatory") != mandatory or definition.get("skip_policy") != skip_policy:
            return _receipt_error("author_plan_contract_mismatch")
    elif not NPSApprovedEventCatalog.allows_unrewarded(event_id):
        return _receipt_error("unknown_event")
    elif not business_plan.is_empty():
        return _receipt_error("unapproved_reward")
    var file := _file()
    var old: Dictionary = file.nps_activations.duplicate(true)
    if old.has(id):
        if not old[id] is Dictionary:
            return _receipt_error("activation_invalid")
        var existing: Dictionary = old[id]
        var problem: String = NPSApprovedEventCatalog.check_activation_contract(existing)
        if not problem.is_empty():
            return _receipt_error(problem)
        if not _checkpoint_receipts_valid(id, existing):
            return _receipt_error("checkpoint_receipt_invalid")
        if existing.get("event_id") == event_id and existing.get("skip_policy") == skip_policy and existing.get("allowed_effects") == allowed_effects and existing.get("mandatory") == mandatory and existing.get("business_plan", {}) == business_plan:
            return {"ok": true, "code": "existing", "activation": existing.duplicate(true)}
        return _receipt_error("activation_conflict")
    # One authored fixed chapter event per Save owner; its stable activation may
    # be retried/replayed but cannot be committed again under a different ID.
    if not definition.is_empty():
        for other_id in old:
            if not old[other_id] is Dictionary:
                return _receipt_error("activation_invalid")
            if (old[other_id] as Dictionary).get("event_id") == event_id:
                return _receipt_error("author_event_already_activated")
    var allowed: Dictionary = {}
    for checkpoint in allowed_effects:
        var effect_type: String = str(allowed_effects[checkpoint])
        if effect_type not in ["inspect", "personal_response"]:
            return _receipt_error("unsupported_effect_type")
        allowed[str(checkpoint)] = effect_type
    for checkpoint in mandatory:
        if not allowed.has(str(checkpoint)):
            return _receipt_error("unknown_mandatory_checkpoint")
    var activation := {
        "event_id": event_id,
        "contract_scope": definition.get("contract_scope", NPSApprovedEventCatalog.DEBUG_SCOPE),
        "contract_version": int(definition.get("contract_version", 0)),
        "skip_policy": skip_policy,
        "allowed_effects": allowed,
        "mandatory": mandatory.duplicate(),
        "business_plan": business_plan.duplicate(true),
        "status": "pending",
        "version": 1,
        "checkpoints": {},
        "outcome": {}
    }
    var staged := old.duplicate(true)
    staged[id] = activation
    if not _save(staged, old):
        return _receipt_error("persist_failed")
    return {"ok": true, "code": "created", "activation": activation.duplicate(true)}

func get_activation(id: String) -> Dictionary:
    var value: Variant = _file().nps_activations.get(id, {})
    var a: Dictionary = value if value is Dictionary else {}
    return a.duplicate(true)

func get_checkpoint_receipt(id: String, checkpoint_id: String) -> Dictionary:
    var a: Dictionary = get_activation(id)
    if not NPSApprovedEventCatalog.activation_shape_error(a).is_empty():
        return {}
    if not _checkpoint_receipts_valid(id, a):
        return {}
    return (a.get("checkpoints", {}) as Dictionary).get(checkpoint_id, {}).duplicate(true)

func commit_checkpoint(id: String, checkpoint_id: String, effect_id: String, effect_type: String, value: String) -> Dictionary:
    var old: Dictionary = _file().nps_activations.duplicate(true)
    if not old.has(id):
        return _receipt_error("activation_missing")
    if not old[id] is Dictionary:
        return _receipt_error("activation_invalid")
    var a: Dictionary = old[id]
    var contract_error: String = NPSApprovedEventCatalog.check_activation_contract(a)
    if not contract_error.is_empty():
        return _receipt_error(contract_error)
    if not _checkpoint_receipts_valid(id, a):
        return _receipt_error("checkpoint_receipt_invalid")
    if a.get("status") != "pending":
        return _receipt_error("activation_not_pending")
    if (a.get("allowed_effects", {}) as Dictionary).get(checkpoint_id, "") != effect_type:
        return _receipt_error("checkpoint_not_allowed")
    if value.is_empty():
        return _receipt_error("empty_effect")
    # Same business checkpoint can only commit once; retries use its stable ID.
    var stable_id: String = id + ":" + checkpoint_id
    if effect_id != stable_id:
        return _receipt_error("unstable_effect_id")
    var checkpoints: Dictionary = a.get("checkpoints", {})
    if checkpoints.has(checkpoint_id):
        var receipt: Dictionary = checkpoints[checkpoint_id]
        if receipt.get("effect_id") == effect_id and receipt.get("value") == value:
            return {"ok": true, "code": "already_applied", "receipt": receipt.duplicate(true)}
        return _receipt_error("checkpoint_conflict")
    var staged := old.duplicate(true)
    var changed: Dictionary = staged[id]
    var serial: Dictionary = changed.get("checkpoints", {})
    var receipt := {"effect_id": effect_id, "checkpoint_id": checkpoint_id, "effect_type": effect_type, "value": value, "status": "applied", "activation_id": id}
    serial[checkpoint_id] = receipt
    changed["checkpoints"] = serial
    changed["version"] = int(changed.get("version", 0)) + 1
    staged[id] = changed
    if not _save(staged, old):
        return _receipt_error("persist_failed")
    return {"ok": true, "code": "applied", "receipt": receipt.duplicate(true)}

func resolve_activation(id: String, intent: String, expected_version: int = -1) -> Dictionary:
    if intent not in ["complete", "skip"]:
        return _receipt_error("invalid_intent")
    var old: Dictionary = _file().nps_activations.duplicate(true)
    if not old.has(id):
        return _receipt_error("activation_missing")
    if not old[id] is Dictionary:
        return _receipt_error("activation_invalid")
    var a: Dictionary = old[id]
    var contract_error: String = NPSApprovedEventCatalog.check_activation_contract(a)
    if not contract_error.is_empty():
        return _receipt_error(contract_error)
    if not _checkpoint_receipts_valid(id, a):
        return _receipt_error("checkpoint_receipt_invalid")
    if a.get("status") == "committed":
        return {"ok": true, "code": "already_committed", "receipt": (a.get("outcome", {}) as Dictionary).duplicate(true)}
    if a.get("status") != "pending":
        return _receipt_error("activation_not_pending")
    if expected_version >= 0 and int(a.get("version", 0)) != expected_version:
        return _receipt_error("version_conflict")
    if intent == "skip":
        match a.get("skip_policy"):
            SKIP_DISPLAY_ONLY:
                return {"ok": true, "code": "display_skipped_pending", "activation": a.duplicate(true)}
            NOT_SKIPPABLE:
                return _receipt_error("skip_not_allowed")
    var done: Dictionary = a.get("checkpoints", {})
    for checkpoint in (a.get("mandatory", []) as Array):
        if not done.has(str(checkpoint)):
            return _receipt_error("mandatory_checkpoint_missing")
    var staged := old.duplicate(true)
    var changed: Dictionary = staged[id]
    var settlement: Dictionary = NPSGameplaySettlement.stage(_file(), id, a)
    if not settlement.get("ok", false):
        return _receipt_error(str(settlement.get("code", "business_invalid")))
    var receipt := {"activation_id": id, "event_id": str(changed["event_id"]),
        "status": "committed", "intent": intent, "reward_key": id + ":event_reward_once"}
    if settlement.get("applied", false):
        receipt["business_effects"] = settlement.get("effects", {}).duplicate(true)
    changed["status"] = "committed"
    changed["version"] = int(changed.get("version", 0)) + 1
    changed["outcome"] = receipt
    staged[id] = changed
    # The accepted quest/XP/item/NPC state and the event receipt are serialized
    # into the SAME underlying SaveFileManager Resource write. No 2-phase grant.
    var file: SaveFileManager = _file()
    var before_players: Dictionary[int, DataPlayer] = file.player_data
    var before_world: DataGame = file.game_data
    file.player_data = settlement["players"]
    file.game_data = settlement["world"]
    if not _save(staged, old):
        file.player_data = before_players
        file.game_data = before_world
        return _receipt_error("persist_failed")
    return {"ok": true, "code": "committed", "receipt": receipt.duplicate(true)}

func replay_receipt(id: String) -> Dictionary:
    var a: Dictionary = get_activation(id)
    var contract_error: String = NPSApprovedEventCatalog.check_activation_contract(a)
    if not contract_error.is_empty():
        return _receipt_error(contract_error)
    if not _checkpoint_receipts_valid(id, a):
        return _receipt_error("checkpoint_receipt_invalid")
    if a.get("status") != "committed":
        return _receipt_error("replay_requires_committed")
    return {"ok": true, "code": "readonly_replay", "receipt": (a.get("outcome", {}) as Dictionary).duplicate(true)}

func committed_event_count(id: String) -> int:
    var activation: Dictionary = get_activation(id)
    if activation.get("status") != "committed":
        return 0
    if not NPSApprovedEventCatalog.check_activation_contract(activation).is_empty():
        return 0
    var receipt: Dictionary = activation.get("outcome", {})
    if receipt.get("status") != "committed" or receipt.get("activation_id") != id:
        return 0
    if receipt.get("event_id") != activation.get("event_id") or receipt.get("reward_key") != id + ":event_reward_once":
        return 0
    var definition: Dictionary = NPSApprovedEventCatalog.get_definition(str(activation.get("event_id", "")))
    if definition.is_empty():
        return 1
    var effects: Dictionary = receipt.get("business_effects", {})
    if definition.get("outcome_type", "") == "story_flag":
        var story_flag := str(definition.get("business_plan", {}).get("story_flag", ""))
        var world: DataGame = _file().game_data
        var state: Dictionary = world.quest_state.get(story_flag, {}) if world != null else {}
        if story_flag.is_empty() or effects != {"story_flag": story_flag, "status": "completed"}:
            return 0
        if state.get("status") != "completed" or state.get("activation_id") != id:
            return 0
        return 1
    var checkpoints: Dictionary = activation.get("checkpoints", {})
    var plan: Dictionary = definition["business_plan"]
    var response_checkpoint: String = str(plan["response_checkpoint"])
    var response: Dictionary = checkpoints.get(response_checkpoint, {})
    for checkpoint_id: String in definition["mandatory"]:
        var checkpoint: Dictionary = checkpoints.get(checkpoint_id, {})
        var expected_type: String = str(definition["allowed_effects"].get(checkpoint_id, ""))
        if checkpoint.get("status") != "applied" or checkpoint.get("effect_type") != expected_type:
            return 0
        if checkpoint.get("activation_id") != id or checkpoint.get("effect_id") != id + ":" + checkpoint_id:
            return 0
        if str(checkpoint.get("value", "")).is_empty():
            return 0
    var world: DataGame = _file().game_data
    var quest: Dictionary = world.quest_state.get(str(plan["quest_id"]), {}) if world != null else {}
    if response.get("status") != "applied" or response.get("effect_type") != "personal_response":
        return 0
    if response.get("activation_id") != id or response.get("effect_id") != id + ":" + response_checkpoint:
        return 0
    if str(response.get("value", "")) not in ["ask", "keep", "silent"]:
        return 0
    var expected_effects := {
        "quest_id": str(plan["quest_id"]), "experience": int(plan["experience"]),
        "item_id": str(plan["item_path"]), "item_quantity": int(plan["item_quantity"]),
        "npc_id": str(plan["npc_id"]), "personal_response": str(response["value"])
    }
    if effects != expected_effects:
        return 0
    if quest.get("status") != "completed" or quest.get("activation_id") != id:
        return 0
    return 1
