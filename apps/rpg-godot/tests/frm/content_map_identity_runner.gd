extends Node
## Real two-map consumer path for explicitly internal, non-canonical content.
## Runs movement, E input, authored Transfers and real Save writes; it does not
## register a title-screen route or create a Host outcome.

const TEST_SAVE_PATH := "user://frm-content-map-identity-runner.tres"
const TEMPLATE_SCENE := "res://scenes/levels/frm_content_map.tscn"
const MAP_A_SCENE := "res://content/production/maps/frm/content-map-a.tscn"
const MAP_B_SCENE := "res://content/production/maps/frm/content-map-b.tscn"
const PROFILE_A_PATH := "res://resources/maps/production/frm/content_map_a.tres"
const PROFILE_B_PATH := "res://resources/maps/production/frm/content_map_b.tres"
const MAP_A_ID: StringName = &"frm_map_content_fixture_a"
const MAP_B_ID: StringName = &"frm_map_content_fixture_b"
const FIRST_LAYER_EVENT := "frm_event_first_layer_recovery"
const FIRST_LAYER_FLAG := "frm.story.first_layer_recovery.completed"
const WALK_RADIUS := 43.0

var passed := 0
var failed: Array[String] = []
var _original_save_path := ""
var _world: FRMContentMap


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")


func _check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("FRM_CONTENT_MAP_IDENTITY_PASS ", label)
	else:
		failed.append(label)
		push_error("FRM_CONTENT_MAP_IDENTITY_FAIL " + label)


func _run() -> void:
	_original_save_path = SaveFileManager.test_save_file_path
	SaveFileManager.test_save_file_path = TEST_SAVE_PATH
	_remove_synthetic_save()
	DataManager.reset_file_data()
	DataManager.get_file_data().game_data = DataGame.new()
	_check(OS.is_debug_build(), "identity integration runner uses a Debug build and isolated Save override")
	_verify_profile_contracts()

	_world = await _attach_map(MAP_A_SCENE)
	if _world == null:
		await _finish()
		return
	var player := Globals.get_player(1) as PlayerEntity
	_check(_world.map_id == MAP_A_ID and _world.source_chapters.to_upper().contains("NOT CANON")
		and _world.map_art.map_id == "frm_map_rural_village"
		and player != null and player.global_position.distance_to(_world.map_profile.anchors[&"player_entry"]) <= 1.0,
		"generated map A has a distinct product identity, explicit old-map art input, and profile-driven player entry")
	_check(_world.map_profile_error(_world.map_profile).is_empty()
		and _world.get_story_replay_event_ids().is_empty()
		and _world.get_node_or_null("ContentMap_WallA") is StaticBody2D
		and _world._target_by_id("event_request_a").get("position") == _world.map_profile.anchors[&"event"],
		"consumer A uses profile collision/target and hides replay for an approved event routed to another map")
	await _verify_real_message_and_host_boundary(_world, "message_a", "event_request_a")
	if not is_instance_valid(_world):
		await _finish()
		return
	await _walk_to_profile_anchor(_world, &"return")
	await _press_e()
	_world = await _wait_for_map(MAP_B_ID)
	if _world == null:
		await _finish()
		return
	player = Globals.get_player(1) as PlayerEntity
	_check(_world.map_profile.map_id == MAP_B_ID and _world.map_profile_error(_world.map_profile).is_empty()
		and _world.get_node_or_null("ContentMap_WallB") is StaticBody2D
		and _world.get_story_replay_event_ids().is_empty()
		and player != null and player.global_position.distance_to(_world.map_profile.anchors[&"arrival"]) <= 1.0,
		"real Transfer loads map B, hides its off-map replay, and moves the player to B's arrival marker")
	await _verify_saved_scene_path(MAP_B_SCENE, "map B")
	await _verify_real_message_and_host_boundary(_world, "message_b", "event_request_b")
	if not is_instance_valid(_world):
		await _finish()
		return
	await _walk_to_profile_anchor(_world, &"return")
	await _press_e()
	_world = await _wait_for_map(MAP_A_ID)
	if _world == null:
		await _finish()
		return
	player = Globals.get_player(1) as PlayerEntity
	_check(player != null and player.global_position.distance_to(_world.map_profile.anchors[&"arrival"]) <= 1.0,
		"reciprocal Transfer returns to map A at its independently authored arrival marker")
	await _verify_saved_scene_path(MAP_A_SCENE, "returned map A")
	await _destroy_level()
	await _verify_invalid_profile_fails_closed()
	await _finish()


func _verify_profile_contracts() -> void:
	var profile_a := ResourceLoader.load(PROFILE_A_PATH) as FRMContentMapProfile
	var profile_b := ResourceLoader.load(PROFILE_B_PATH) as FRMContentMapProfile
	_check(profile_a != null and profile_b != null
		and profile_a.validation_error().is_empty() and profile_b.validation_error().is_empty()
		and profile_a.map_id == MAP_A_ID and profile_b.map_id == MAP_B_ID
		and profile_a.anchors != profile_b.anchors and profile_a.collision_rects != profile_b.collision_rects,
		"two production Resources validate as different map identities and layouts")
	if profile_a == null:
		return
	var consumer := FRMContentMap.new()
	_check(consumer.map_profile_error(profile_a).is_empty()
		and consumer.map_profile_error(profile_b).is_empty(),
		"one generic consumer approves both distinct profile identities")

	var bad_scope := profile_a.duplicate(true) as FRMContentMapProfile
	bad_scope.source_scope = ""
	_check(consumer.map_profile_error(bad_scope) == "source_scope_missing",
		"profile contract requires source provenance while leaving content approval to governance")
	var canonical_identity := profile_a.duplicate(true) as FRMContentMapProfile
	canonical_identity.map_id = &"frm_map_shenshou_valley"
	_check(consumer.map_profile_error(canonical_identity) == "map_id_invalid",
		"profile contract confines new IDs to frm_map_content_* and cannot spoof a canonical Host-gated map")
	var bad_identifier_type := profile_a.duplicate(true) as FRMContentMapProfile
	bad_identifier_type.targets[0]["id"] = ["not-an-identifier"]
	_check(consumer.map_profile_error(bad_identifier_type) == "target_identifier_type_or_value_invalid",
		"profile preflight rejects malformed nested target data without a typed-cast exception")
	var overlapping_ids := profile_a.duplicate(true) as FRMContentMapProfile
	overlapping_ids.routes[0]["id"] = "message_a"
	_check(consumer.map_profile_error(overlapping_ids).begins_with("route_id_or_gate_missing:"),
		"profile preflight rejects target/route identifier collisions")
	var blocked_anchor := profile_a.duplicate(true) as FRMContentMapProfile
	blocked_anchor.collision_rects[&"ContentMap_BadBlock"] = Rect2(130, 420, 40, 40)
	_check(consumer.map_profile_error(blocked_anchor) == "anchor_inside_collision:player_entry:ContentMap_BadBlock",
		"profile preflight rejects entry, arrival and interaction anchors inside authored blockers")
	var bad_replay := profile_a.duplicate(true) as FRMContentMapProfile
	bad_replay.targets[0]["event_id"] = [FIRST_LAYER_EVENT]
	_check(consumer.map_profile_error(bad_replay) == "target_event_id_type_invalid:event_request_a",
		"profile preflight rejects non-string Host event identities")
	consumer.free()


func _verify_real_message_and_host_boundary(world: FRMContentMap, message_id: String, event_target_id: String) -> void:
	var player := Globals.get_player(1) as PlayerEntity
	if player == null:
		_check(false, "normal PlayerEntity is present for world input")
		return
	var start := player.global_position
	var message_anchor: Vector2 = world.map_profile.anchors[&"message"]
	await _walk_to(world, message_anchor)
	_check(player.global_position.distance_to(start) > 20.0
		and player.global_position.distance_to(world.to_global(message_anchor)) <= WALK_RADIUS,
		"real movement input reaches %s interaction range" % message_id)
	var nearest := world._nearest_target(true)
	_check(str(nearest.get("id", "")) == message_id,
		"nearby authored target is selected through the normal proximity/occlusion query")
	await _press_e()
	_check(world.message_time > 0.0,
		"physical E event reaches the normal world interaction for %s" % message_id)

	var prior_activation_count: int = DataManager.get_file_data().nps_activations.size()
	var prior_story_flag := world.campaign.has_flag(FIRST_LAYER_FLAG)
	var emitted: Array[String] = []
	world.story_beat_requested.connect(func(event_id: String, emitted_map: String) -> void:
		if emitted_map == str(world.map_id):
			emitted.append(event_id))
	var event_anchor: Vector2 = world.map_profile.anchors[&"event"]
	await _walk_to(world, event_anchor)
	var event_nearest := world._nearest_target(true)
	_check(str(event_nearest.get("id", "")) == event_target_id,
		"%s becomes the selected Host-event request target at player proximity" % event_target_id)
	await _press_e()
	_check(emitted == [FIRST_LAYER_EVENT]
		and DataManager.get_file_data().nps_activations.size() == prior_activation_count
		and world.campaign.has_flag(FIRST_LAYER_FLAG) == prior_story_flag
		and not world.get_node("NPSConductor").active,
		"E emits only the catalog event request; Bridge rejects the non-route map and Host state remains unchanged")


func _walk_to_profile_anchor(world: FRMContentMap, anchor_id: StringName) -> void:
	await _walk_to(world, world.map_profile.anchors[anchor_id])


func _walk_to(world: FRMContentMap, local_position: Vector2) -> void:
	var player := Globals.get_player(1) as PlayerEntity
	if player == null:
		return
	var destination := world.to_global(local_position)
	for axis_index in range(2):
		var difference := destination.x - player.global_position.x if axis_index == 0 else destination.y - player.global_position.y
		if absf(difference) <= WALK_RADIUS * 0.35:
			continue
		var action: StringName
		if axis_index == 0:
			action = &"move_right" if difference > 0.0 else &"move_left"
		else:
			action = &"move_down" if difference > 0.0 else &"move_up"
		Input.action_press(action)
		for _frame in range(600):
			await get_tree().physics_frame
			if not is_instance_valid(player):
				break
			difference = destination.x - player.global_position.x if axis_index == 0 else destination.y - player.global_position.y
			if absf(difference) <= WALK_RADIUS * 0.25:
				break
		Input.action_release(action)
		for _stop_frame in range(3):
			await get_tree().physics_frame


func _press_e() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_E
	event.physical_keycode = KEY_E
	event.pressed = true
	event.echo = false
	Input.parse_input_event(event)
	await get_tree().process_frame
	event = InputEventKey.new()
	event.keycode = KEY_E
	event.physical_keycode = KEY_E
	event.pressed = false
	Input.parse_input_event(event)
	await get_tree().process_frame


func _attach_map(scene_path: String) -> FRMContentMap:
	if not ResourceLoader.exists(scene_path):
		_check(false, "generated content map scene exists: " + scene_path)
		return null
	var packed := ResourceLoader.load(scene_path) as PackedScene
	var world := packed.instantiate() as FRMContentMap if packed != null else null
	if world == null:
		_check(false, "generated scene instantiates the FRMContentMap consumer: " + scene_path)
		return null
	world.name = "Level"
	get_tree().root.add_child(world)
	for _frame in range(180):
		if Globals.get_player(1) != null:
			break
		await get_tree().process_frame
	if Globals.get_player(1) != null:
		await world.init_scene()
	for _frame in range(180):
		if world._campaign_world_initialized:
			break
		await get_tree().process_frame
	_check(world._campaign_world_initialized and Globals.get_current_level() == world,
		"native FRMWorldLevel initialization and Save/Host scene lifecycle complete")
	return world


func _wait_for_map(expected_map_id: StringName) -> FRMContentMap:
	for _frame in range(360):
		await get_tree().process_frame
		var current := Globals.get_current_level() as FRMContentMap
		if current != null and current.map_id == expected_map_id and not SceneManager._loading_in_progress:
			for _ready_frame in range(4):
				await get_tree().process_frame
			return current
	_check(false, "actual Transfer reaches expected content map identity: " + String(expected_map_id))
	return null


func _verify_saved_scene_path(expected_scene: String, label: String) -> void:
	var save_result: Error = DataManager.save_game()
	var current_file := DataManager.get_file_data() as SaveFileManager
	var loaded := SaveFileManager.load_save_file() as SaveFileManager
	_check(save_result == OK and current_file != null and current_file.game_data != null
		and current_file.game_data.level == expected_scene and loaded != null
		and loaded.game_data != null and loaded.game_data.level == expected_scene
		and ResourceLoader.exists(loaded.game_data.level),
		"real Save write and Resource reload route Continue to %s (%s)" % [label, expected_scene])


func _verify_invalid_profile_fails_closed() -> void:
	var packed := ResourceLoader.load(TEMPLATE_SCENE) as PackedScene
	var invalid_world := packed.instantiate() as FRMContentMap if packed != null else null
	if invalid_world == null:
		_check(false, "template scene loads for fail-closed profile test")
		return
	var invalid_profile := (ResourceLoader.load(PROFILE_A_PATH) as FRMContentMapProfile).duplicate(true) as FRMContentMapProfile
	invalid_profile.world_bounds = Rect2(Vector2.ZERO, Vector2(400, 576))
	invalid_world.map_profile = invalid_profile
	invalid_world.name = "Level"
	get_tree().root.add_child(invalid_world)
	for _frame in range(180):
		if Globals.get_player(1) != null:
			break
		await get_tree().process_frame
	var player := Globals.get_player(1) as PlayerEntity
	var before := player.global_position if player != null else Vector2.ZERO
	Input.action_press(&"move_right")
	for _frame in range(8):
		await get_tree().physics_frame
	Input.action_release(&"move_right")
	_check(invalid_world.map_id.is_empty() and invalid_world.targets.is_empty()
		and invalid_world.map_art != null and not invalid_world.map_art.visible
		and invalid_world.transfers.get_child_count() == 0
		and not invalid_world._route_is_open("content_return_b")
		and player != null and not player.input_enabled and player.global_position.distance_to(before) < 0.1,
		"an invalid Resource fails closed: no wrong backdrop, movement, targets, routes or Host effects")
	if is_instance_valid(invalid_world):
		invalid_world.queue_free()
	await get_tree().process_frame


func _destroy_level() -> void:
	if is_instance_valid(_world):
		_world.queue_free()
		_world = null
	for _frame in range(4):
		await get_tree().process_frame


func _remove_synthetic_save() -> void:
	var path := ProjectSettings.globalize_path(TEST_SAVE_PATH)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	var pending := path.get_basename() + ".pending." + path.get_extension()
	if FileAccess.file_exists(pending):
		DirAccess.remove_absolute(pending)


func _finish() -> void:
	for action: StringName in [&"move_left", &"move_right", &"move_up", &"move_down"]:
		Input.action_release(action)
	if is_instance_valid(_world):
		_world.queue_free()
		_world = null
	await get_tree().process_frame
	DataManager.reset_file_data()
	SaveFileManager.test_save_file_path = _original_save_path
	_remove_synthetic_save()
	print("FRM_CONTENT_MAP_IDENTITY_RESULT passed=%d failed=%d map_a=%s map_b=%s canon=unchanged" % [passed, failed.size(), MAP_A_ID, MAP_B_ID])
	get_tree().quit(1 if not failed.is_empty() else 0)
