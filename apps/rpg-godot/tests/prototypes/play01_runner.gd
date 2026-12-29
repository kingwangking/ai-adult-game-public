extends "res://tests/prototypes/frm_opening_home_runner.gd"
## Reuses the existing real input/walk/pause-save helpers. Isolated technical
## flow evidence, never final story/art/human-player quality acceptance.
var flow := "normal"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("flow="): flow = arg.trim_prefix("flow=")
	_execute.call_deferred()

func _open_title() -> Node:
	var title := (load("res://scenes/menus/play01_start_screen.tscn") as PackedScene).instantiate()
	add_child(title)
	await _wait_frames(2)
	_check(title.call("_new_journey_teaser") == "从家乡启程。走到家门，按 E 进屋见三叔。", "Title consumes configured first objective instead of legacy collection chores")
	return title

func _find_home() -> FRMWorldLevel:
	for node in get_tree().root.get_children():
		if node is FRMWorldLevel and node.scene_file_path == "res://scenes/levels/play01_home.tscn": return node
	return null

func _execute() -> void:
	SaveFileManager.test_save_file_path = SAVE_PATH
	Debugger.set_process_unhandled_key_input(false)
	_check(OS.get_environment("GV001_OPENING_FLOW") == "play01", "explicit PLAY-01 input profile")
	var entry_scene := load("res://scenes/nps/play01_entry.tscn") as PackedScene
	var destination: PackedScene = SceneContractRead.root_property(entry_scene, &"destination")
	var sequence: Array = SceneContractRead.root_property(entry_scene, &"stages")
	_check(NPSOpeningEntry.configuration_error([], destination, "play01_world_opening", "frm_map_rural_village") == "opening_stages_missing", "missing N0 sequence rejected without running it")
	_check(NPSOpeningEntry.configuration_error(sequence, null, "play01_world_opening", "frm_map_rural_village") == "opening_destination_invalid", "missing destination rejected before world handoff")
	_check(NPSOpeningEntry.configuration_error(sequence, destination, "wrong_event", "frm_map_rural_village") == "opening_stage_context_mismatch", "mismatched Stage identity rejected")
	var report := ContentProductionPreflight.new().validate(load("res://resources/performances/play01/batch.tres"))
	_check(report.ok, "actual PLAY-01 batch validates dependency and entry contracts")
	var rejected: Array[String] = []
	var invalid_entry := NPSOpeningEntry.new()
	invalid_entry.presentation_id = "play01_world_opening"
	invalid_entry.map_id = "frm_map_rural_village"
	invalid_entry.opening_failed.connect(func(reason: String): rejected.append(reason))
	add_child(invalid_entry)
	await _wait_frames(3)
	_check(rejected == ["opening_destination_invalid"] and invalid_entry.find_children("*", "Button", true, false).size() == 1, "invalid opening offers an explicit return-to-title recovery without starting Host")
	invalid_entry.queue_free()
	await _wait_frames(2)
	if flow == "reader":
		var title := await _open_title()
		_check(title.call("_saved_route_display_name", "res://scenes/levels/play01_home.tscn") == title.tr("route_han_village"), "inherited World variant resolves its existing localized Continue location without a new path branch")
		_check(title.call("_saved_route_display_name", "res://scenes/nps/video_stage.tscn") == "", "unrelated Scene cannot invent a saved location")
		await _continue_from_title(title)
		var world := _find_home()
		_check(world != null, "fresh-process Continue restores same saved World without N0")
		if world != null:
			_check(world._departure_receipt_committed(), "fresh-process Host receipt restored")
			_check(not (world.get_node("NPSConductor") as NPSConductor).active, "Continue does not replay O01")
			await _walk_after(world)
		await _done()
		return
	DataManager.reset_file_data()
	var owner := DataManager.get_file_data() as SaveFileManager
	owner.game_data = DataGame.new()
	var prior_save_hash := FileAccess.get_sha256(SAVE_PATH) if FileAccess.file_exists(SAVE_PATH) else ""
	var title := await _open_title()
	title.call("_start_new_game")
	await SceneManager.load_complete
	await _wait_frames(4)
	var entry := get_tree().root.get_node_or_null("Play01Entry")
	_check(entry != null, "real Title New Game consumes configured entry")
	if entry == null:
		await _done()
		return
	var intro := entry.get_node("NPSConductor") as NPSConductor
	_check(intro.active and intro.current != null, "N0 uses existing display-only conductor")
	_check((DataManager.get_file_data() as SaveFileManager).nps_activations.is_empty(), "N0 creates no Host activation")
	_check((FileAccess.get_sha256(SAVE_PATH) if FileAccess.file_exists(SAVE_PATH) else "") == prior_save_hash, "N0 preserves the previous durable Save or leaves the empty slot empty")
	intro.pause_presentation()
	_check(intro.current.state == "paused", "N0 pause freezes Stage")
	intro.resume_presentation()
	if flow == "skip":
		intro.skip_all()
	else:
		await _send_key(KEY_ENTER)
		await _send_key(KEY_ENTER)
		await _send_key(KEY_ENTER)
	await SceneManager.load_complete
	await _wait_frames(5)
	var world := _find_home()
	_check(world != null, "N0 normal/Skip returns to same legal World")
	if world == null:
		await _done()
		return
	_check(not world._departure_receipt_committed(), "N0 cannot complete family event")
	var conductor := world.get_node("NPSConductor") as NPSConductor
	await _send_key(KEY_E)
	_check(not conductor.active, "out-of-range E cannot trigger family")
	var player := Globals.get_player(1) as PlayerEntity
	_check(await _walk_to(player, world.to_global(world.map_space.anchors[&"enter_home"]), 36.0), "real movement reaches door without gathering")
	await _send_key(KEY_E)
	await _wait_frames(4)
	_check(conductor.active and conductor.current != null, "legal door E starts O01")
	if conductor.current == null:
		await _done()
		return
	_check(conductor.current.get("score").beats.size() == 6, "O01 consumes six configured functional beats")
	var token := conductor.current.token
	await _send_key(KEY_E)
	_check(conductor.current.token == token, "repeated E does not create a second activation")
	conductor.pause_presentation()
	_check(conductor.current.state == "paused", "family Stage pauses")
	conductor.resume_presentation()
	for index in range(6): await _send_key(KEY_ENTER)
	await _wait_frames(8)
	_check(not conductor.active and world._departure_receipt_committed(), "R0 restores world after existing Host commits once")
	await _walk_after(world)
	_check(await _save_through_pause(world), "normal pause Save persists actual slot")
	var hash_before := FileAccess.get_sha256(SAVE_PATH)
	var bridge := world.get_node("FRMCampaignHostBridge")
	bridge.call("_on_story_replay_requested", EVENT_ID)
	await _wait_frames(4)
	conductor.skip_all()
	await _wait_frames(6)
	_check(FileAccess.get_sha256(SAVE_PATH) == hash_before, "read-only Replay leaves Save bytes unchanged")
	await _done()

func _walk_after(world: FRMWorldLevel) -> void:
	var player := Globals.get_player(1) as PlayerEntity
	var before := player.global_position
	Input.action_press("move_down")
	await _wait_physics(12)
	Input.action_release("move_down")
	_check(player.input_enabled and player.global_position.distance_to(before) > 2, "world input restored and player actually moves")

func _done() -> void:
	_release_movement()
	print("PLAY01_RESULT flow=%s passed=%d failed=%d" % [flow, checks - failures.size(), failures.size()])
	get_tree().quit(0 if failures.is_empty() else 2)
