extends Node
## Bounded Host checks for the two CH6–9 outcomes; no presentation/GUI claim.

const EVENTS := ["frm_event_formula_assessment", "frm_event_first_layer_recovery"]
const FLAGS := ["frm.story.formula_assessment.completed", "frm.story.first_layer_recovery.completed"]
var passed := 0
var failures: Array[String] = []

func _ready() -> void:
	_run.call_deferred()

func check(label: String, valid: bool) -> void:
	if valid:
		passed += 1
		print("OPENING_HOST_PASS ", label)
	else:
		failures.append(label)
		push_error("OPENING_HOST_FAIL " + label)

func _commit(ledger: NPSOutcomeLedger, event_id: String) -> Dictionary:
	var definition := NPSApprovedEventCatalog.get_definition(event_id)
	var begun := ledger.begin_activation(event_id, event_id, definition.skip_policy,
		definition.allowed_effects, definition.mandatory, definition.business_plan)
	if not begun.get("ok", false):
		return begun
	return ledger.resolve_activation(event_id, "complete")

func _run() -> void:
	var previous_path := SaveFileManager.test_save_file_path
	SaveFileManager.test_save_file_path = "user://frm-opening-outcomes-runner.tres"
	DataManager.reset_file_data()
	var owner: SaveFileManager = DataManager.get_file_data()
	owner.game_data = DataGame.new()
	owner.player_data[1] = DataPlayer.new()
	var ledger := NPSOutcomeLedger.new(owner)
	var world := FRMWorldLevel.new()
	var bridge: Node = load("res://scripts/nps/frm_campaign_host_bridge.gd").new()
	bridge.world = world
	check("assessment cannot precede Host admission", not bridge._opening_story_prerequisite_verified(EVENTS[0]))
	check("recovery cannot precede Host assessment", not bridge._opening_story_prerequisite_verified(EVENTS[1]))
	owner.game_data.quest_state["frm.story.qixuan_named_disciple.placed"] = {"status": "completed", "activation_id": "frm_event_qixuan_admission_trial"}
	check("a flag without its Host receipt cannot unlock assessment", not bridge._opening_story_prerequisite_verified(EVENTS[0]))
	owner.game_data.quest_state.erase("frm.story.qixuan_named_disciple.placed")
	check("existing admission commits", _commit(ledger, "frm_event_qixuan_admission_trial").get("code") == "committed")
	check("Host admission unlocks assessment", bridge._opening_story_prerequisite_verified(EVENTS[0]))
	for index in EVENTS.size():
		var event_id: String = EVENTS[index]
		var definition := NPSApprovedEventCatalog.get_definition(event_id)
		check("story-only fixed plan " + event_id, definition.business_plan == {"story_flag": FLAGS[index]}
			and definition.allowed_effects.is_empty() and definition.mandatory.is_empty())
		check("exact authored map " + event_id, bridge._event_map_matches(event_id, "frm_map_shenshou_valley")
			and not bridge._event_map_matches(event_id, "frm_map_rural_village"))
		check("settles once " + event_id, _commit(ledger, event_id).get("code") == "committed"
			and ledger.committed_event_count(event_id) == 1)
		check("retry does not duplicate " + event_id, ledger.resolve_activation(event_id, "complete").get("code") == "already_committed")
		check("flag and receipt agree " + event_id, world._host_story_event_committed(event_id, FLAGS[index]))
		if index == 0:
			check("Host assessment unlocks recovery", bridge._opening_story_prerequisite_verified(EVENTS[1]))
	var loaded := SaveFileManager.load_save_file() as SaveFileManager
	check("both outcomes survive durable reload", loaded != null
		and NPSOutcomeLedger.new(loaded).committed_event_count(EVENTS[0]) == 1
		and NPSOutcomeLedger.new(loaded).committed_event_count(EVENTS[1]) == 1)
	var before := FileAccess.get_sha256(SaveFileManager.get_save_file_path())
	check("replay is read-only", NPSOutcomeLedger.new(loaded).replay_receipt(EVENTS[1]).get("code") == "readonly_replay"
		and FileAccess.get_sha256(SaveFileManager.get_save_file_path()) == before)
	bridge.free()
	world.free()
	SaveFileManager.test_save_file_path = previous_path
	print("OPENING_HOST_RESULT passed=", passed, " failed=", failures.size())
	get_tree().quit(0 if failures.is_empty() else 2)
