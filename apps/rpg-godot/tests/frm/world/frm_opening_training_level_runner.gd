extends Node
## Focused integration guard for the isolated CH0005–CH0010 opening route.

const SAVE_PATH := "user://frm-opening-training-level-runner.tres"
const LEVEL_SCENE := "res://scenes/levels/frm_opening_training_level.tscn"
const CLIMB_SCENE := "res://scenes/levels/frm_qixuan_climb_trial.tscn"
const OPENING_LEVEL_SCRIPT := preload("res://scripts/frm/frm_opening_training_level.gd")
const OPENING_SUBSET_SCRIPT := preload("res://scripts/frm/frm_opening_training_subset.gd")
const BOTTLE_ROUTE_SCENE := "res://scenes/levels/frm_opening_bottle_route.tscn"
const BOTTLE_ROOM_SCENE := "res://scenes/levels/frm_opening_bottle_return_room.tscn"
const BOTTLE_ROUTE_SCRIPT := preload("res://scripts/frm/frm_opening_bottle_route.gd")
const BOTTLE_ROOM_SCRIPT := preload("res://scripts/frm/frm_opening_bottle_return_room.gd")
const CAPTURE_ENV := "FRM_OPENING_TRAINING_CAPTURE_DIR"
const ART_TRIAL_ENV := "FRM_OPENING_TRAINING_ART_TRIAL"
const HANLI_ART_TRIAL_ENV := "OPENING_ART_TRIAL"
const HANLI_ART_IMAGE_PATH := "res://local/art_trials/20261029-hanli-early-youth-town-static-turnaround-candidate-a-ART-PROVISIONAL.png"
const HANLI_ART_FRAMES_PATH := "res://resources/art_trials/hanli-early-youth-town-static-turnaround-candidate-a-ART-PROVISIONAL.tres"
const HANLI_ART_EXPECTED_SHA256 := "7e0d8b62b35ae2b4df2f9f85fb9d83a476068bad5df8d8e53b12d27939e215c0"
const HANLI_ART_TRIAL_SCRIPT := preload("res://scripts/frm/frm_opening_training_hanli_art_trial.gd")
const MO_ART_TRIAL_ENV := "FRM_EU01_ART_TRIAL"
const MO_ART_IMAGE_PATH := "res://internal_art/web01/g08_gp_web01_mo_dafu_npc_80x200.png"
const MO_ART_EXPECTED_SHA256 := "47f164fa2d5f7b4477cca1b7d0e6a330301dcb28b1b1c5c8ae10166c82f4f687"
const ALLOWED_TARGETS := ["mo_intro", "formula_instruction", "formula_session", "visit_red_water_peak"]
const EXPECTED_ENTRY := "ValleyFromTrial"
const ART_TRIAL_ENTRY_POSITION := Vector2(190.0, 455.0)
const WALK_WAYPOINT_TOLERANCE := 36.0

var checks := 0
var failures: Array[String] = []
var _phase := "check"
var _original_save_path := ""
var _original_debug_input := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_original_save_path = SaveFileManager.test_save_file_path
	_original_debug_input = Debugger.is_processing_unhandled_key_input()
	_phase = _requested_phase()
	if _phase in ["writer", "reader", "bottle", "bottle-writer", "bottle-reader", "bottle_writer", "bottle_reader"]:
		SaveFileManager.test_save_file_path = SAVE_PATH
	print("FRM_OPENING_TRAINING_PHASE phase=%s save=%s evidence=%s" % [_phase, SAVE_PATH, _evidence_scope()])
	_run_phase.call_deferred()


func _requested_phase() -> String:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("phase="):
			return argument.trim_prefix("phase=")
	return "check"


func _run_phase() -> void:
	match _phase:
		"writer":
			await _run_process_writer()
		"reader":
			await _run_process_reader()
		"bottle":
			await _run_bottle_phase()
		"bottle-writer", "bottle_writer":
			await _run_bottle_workflow(true)
		"bottle-reader", "bottle_reader":
			await _run_bottle_process_reader()
		_:
			await _run()


func _check(condition: bool, label: String) -> void:
	checks += 1
	print("PASS " if condition else "FAIL ", label)
	if not condition:
		failures.append(label)


func _panel_layout_is_readable(panel: Control, controls: Array[Control],
		viewport_rect: Rect2, maximum_height_ratio: float = 0.65) -> bool:
	if panel == null or not panel.visible or not panel.is_visible_in_tree():
		return false
	var panel_rect := panel.get_global_rect()
	if panel_rect.size.x <= 0.0 or panel_rect.size.y <= 0.0 \
		or panel_rect.position.x < viewport_rect.position.x \
		or panel_rect.position.y < viewport_rect.position.y \
		or panel_rect.end.x > viewport_rect.end.x \
		or panel_rect.end.y > viewport_rect.end.y \
		or panel_rect.size.y > viewport_rect.size.y * maximum_height_ratio:
		return false
	for control: Control in controls:
		if control == null:
			return false
		if not control.visible:
			continue
		if not control.is_visible_in_tree() or not panel_rect.encloses(control.get_global_rect()):
			return false
	return true


func _click_control_with_mouse(control: Control) -> bool:
	if control == null or not control.is_visible_in_tree():
		return false
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.position = control.get_global_rect().get_center()
	mouse.global_position = mouse.position
	mouse.pressed = true
	get_viewport().push_input(mouse, true)
	await get_tree().process_frame
	mouse.pressed = false
	get_viewport().push_input(mouse, true)
	await get_tree().process_frame
	return true


func _press_gui_key(keycode: int) -> void:
	var key := InputEventKey.new()
	key.keycode = keycode
	key.physical_keycode = keycode
	key.pressed = true
	Input.parse_input_event(key)
	await get_tree().process_frame
	key.pressed = false
	Input.parse_input_event(key)
	await get_tree().process_frame


func check(label: String, condition: bool) -> void:
	# Match the normal Save runner's label-first convention in process phases.
	_check(condition, label)


func _wait_frames(count: int = 3) -> void:
	for _frame in range(count):
		await get_tree().process_frame


func _capture_native_frame(filename: String) -> void:
	var capture_dir := OS.get_environment(CAPTURE_ENV).strip_edges()
	if capture_dir.is_empty() or DisplayServer.get_name().to_lower() == "headless":
		return
	var directory := ProjectSettings.globalize_path(capture_dir)
	var mkdir_result := DirAccess.make_dir_recursive_absolute(directory)
	_check(mkdir_result == OK or mkdir_result == ERR_ALREADY_EXISTS,
		"native frame capture directory is available")
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var texture := get_viewport().get_texture()
	var image := texture.get_image() if texture != null else null
	var path := directory.path_join(filename)
	_check(image != null and not image.is_empty() and image.save_png(path) == OK,
		"native game frame captured: " + filename)
	print("FRM_OPENING_TRAINING_CAPTURE ", path)


func _run() -> void:
	var previous_save_path := SaveFileManager.test_save_file_path
	var previous_debug_input := Debugger.is_processing_unhandled_key_input()
	SaveFileManager.test_save_file_path = SAVE_PATH
	var default_map_art := FRMMapArt.new()
	_check(default_map_art.show_valley_title,
		"shared Valley map titles remain enabled for other consumers by default")
	default_map_art.free()
	var isolated_save_path := ProjectSettings.globalize_path(SAVE_PATH)
	if FileAccess.file_exists(isolated_save_path):
		_check(DirAccess.remove_absolute(isolated_save_path) == OK,
			"check phase clears only its dedicated synthetic save slot")
	else:
		_check(true, "check phase begins with a fresh dedicated synthetic save slot")
	var title := await _open_start_screen()
	_check(title != null, "check phase begins at the production StartScreen")
	if title == null:
		_finish(previous_save_path, previous_debug_input)
		return
	title.start_level = CLIMB_SCENE
	var new_game_transition: Dictionary = await _invoke_title_callback(title, "_on_new_game_button_up")
	var climb_level := new_game_transition.get("scene") as FRMWorldLevel
	_check(climb_level != null and climb_level.scene_file_path == CLIMB_SCENE,
		"normal New Game initializes the existing Qixuan route scene before the Valley transfer")
	if climb_level == null:
		_finish(previous_save_path, previous_debug_input)
		return
	var climb_ready := await _wait_for_campaign_initialization(climb_level)
	var climb_player := Globals.get_player(1) as PlayerEntity
	var climb_ready_predicate: Callable = func() -> bool:
		var player := Globals.get_player(1) as PlayerEntity
		return climb_ready and player != null and player.is_inside_tree()
	var climb_player_ready := await _wait_for(climb_ready_predicate, 20000)
	_check(climb_player_ready and climb_player != null,
		"normal Level setup creates its Player before the authored Transfer")
	if not climb_player_ready or climb_player == null:
		_finish(previous_save_path, previous_debug_input)
		return
	var climb_campaign := climb_level.get_node_or_null("FRMCampaignState") as FRMCampaignState
	var climb_owner := DataManager.get_file_data() as SaveFileManager
	if climb_owner != null and climb_owner.game_data == null:
		climb_owner.game_data = DataGame.new()
	var route := climb_level.get_node_or_null("Transfers/Route_move_to_shenshou_valley") as Transfer
	_check(climb_campaign != null and route != null and route.level_path == LEVEL_SCENE
		and route.destination_name == EXPECTED_ENTRY,
		"the normal climb scene maps its exit to the bounded Level and its authored Valley marker")
	if climb_campaign == null or route == null:
		_finish(previous_save_path, previous_debug_input)
		return
	# The route runner seeds only the approved prior CH0005 admission result in
	# this isolated test slot. It does not claim that the player cleared the climb.
	climb_campaign.set_flag("frm_record_disciple")
	_check(climb_owner != null and _commit_approved_story_event(climb_owner,
		"frm_event_qixuan_admission_trial"),
		"isolated route fixture supplies the approved prior admission receipt")
	_check(climb_level._route_is_open("record_disciple"),
		"the real route gate consumes its matching campaign flag and Host receipt")
	var transfer_started := climb_level._request_route("move_to_shenshou_valley", "record_disciple")
	_check(transfer_started,
		"the real Level route validation and Transfer start the Valley scene transition")
	if not transfer_started:
		_finish(previous_save_path, previous_debug_input)
		return
	var level := await _wait_for_level_scene(LEVEL_SCENE, 20000)
	_check(level != null and level.get_script() == OPENING_LEVEL_SCRIPT,
		"SceneManager lands on the bounded training Level through the authored route")
	if level == null:
		_finish(previous_save_path, previous_debug_input)
		return
	var level_ready := await _wait_for_campaign_initialization(level)
	var transfer_ready := await _wait_for(func() -> bool:
		var local_player := _player_owned_by_level(level)
		return level_ready and local_player != null and local_player.input_enabled \
			and Globals.get_current_level() == level \
			and not get_tree().paused and not SceneManager._loading_in_progress
	, 15000)
	_check(transfer_ready,
		"the authored arrival finishes its transfer transition before handing player control back")
	await _wait_frames(3)
	var arrived_player := _player_owned_by_level(level)

	_check(level.map_id == "frm_map_shenshou_valley"
		and level.source_chapters.contains("CH0005") and level.source_chapters.contains("CH0009"),
		"the consumer keeps the existing Valley map ID and a bounded CH0005–CH0009 source span")
	_check(level.campaign != null and level.campaign.is_in_group("save")
		and level.has_node("NPSConductor") and level.has_node("FRMCampaignHostBridge"),
		"the existing Campaign Save node, NPSConductor, and Host bridge remain mounted")
	var player := _player_owned_by_level(level)
	await _settle_player_input(player)
	await _verify_hanli_art_trial(level, player)
	var house_blocker := level.get_node_or_null("OpeningTrainingHouseCollision") as StaticBody2D
	var spring_blocker := level.get_node_or_null("OpeningTrainingSpringCollision") as StaticBody2D
	var private_art_trial_active := house_blocker != null and spring_blocker != null
	_check(level_ready and player != null and player.is_in_group("save"),
		"the arrived PlayerEntity remains part of the normal Save contract")
	_check(player != null and Globals.get_player(1) == player
		and Globals.get_current_level() == level,
		"the active global Player lookup agrees with the Player owned by the arrived Level")
	_check(level.get_node_or_null("Transfers/" + EXPECTED_ENTRY) is Marker2D,
		"the authored ValleyFromTrial arrival remains available to the climb Transfer")
	var expected_entry_position := Vector2(84.0, 455.0)
	if private_art_trial_active:
		expected_entry_position = ART_TRIAL_ENTRY_POSITION
	var entry_marker := level.get_node_or_null("Transfers/" + EXPECTED_ENTRY) as Marker2D
	_check(entry_marker != null and entry_marker.position.distance_to(expected_entry_position) <= 0.1
		and player != null and player.global_position.distance_to(expected_entry_position) <= 2.0,
		"the normal Transfer places the Player at the mode-appropriate authored arrival point")
	_check(level.map_art != null and not level.map_art.show_valley_title,
		"the training Level suppresses the overlapping legacy map title while other maps keep the default")
	var peak_route := level.get_node_or_null("Transfers/Route_visit_red_water_peak") as Transfer
	_check(level.transfers.get_child_count() == 2 and peak_route != null
		and peak_route.level_path == BOTTLE_ROUTE_SCENE,
		"the only added transfer points to the isolated CH10 route while unrelated exits stay absent")
	_check(level.exploration_map == null,
		"the full-Valley discovery overlay is not mounted in the bounded opening Level")
	var player_ui := level.get_node_or_null("FRMPlayerRpgUi") as CanvasLayer
	var action_bar := player_ui.find_child("ActionBar", true, false) as Control if player_ui != null else null
	var interaction_panel := player_ui.find_child("InteractionPanel", true, false) as Control if player_ui != null else null
	_check(level.find_child("OpeningTrainingGoalPanel", true, false) != null
		and not level.hud_layer.visible,
		"the bounded Valley view uses its compact objective card instead of the inherited status HUD")
	_check(player_ui != null and action_bar != null and not action_bar.visible
		and interaction_panel != null and not interaction_panel.visible
		and player_ui.has_method("open_page"),
		"legacy numeric/footer overlays collapse while PlayerRpgUI stays mounted for Pause and Save")
	_check(level.dummy == null and level.get_node_or_null("Entities/FRMStrawPracticeDummy") == null,
		"the CH0006–CH0009 sequence has no straw-dummy combat gate")
	var found_targets: Array[String] = []
	for target: Dictionary in level.targets:
		found_targets.append(str(target.get("id", "")))
	_check(found_targets.size() == ALLOWED_TARGETS.size()
		and found_targets.all(func(target_id: String) -> bool: return target_id in ALLOWED_TARGETS),
		"only the opening Mo/formula actions and the gated CH10 mountain route are authored")
	var forbidden_target_ids := [
		"herbs", "medicine_study", "dummy_practice", "formula_exam", "after_exam_state",
		"first_layer", "bottle_night", "four_year_passage",
		"u4_wind_training", "hidden_pool", "answer_poisoned_elder_bell"
	]
	var no_later_targets := true
	for target_id: String in forbidden_target_ids:
		no_later_targets = no_later_targets and level._target_by_id(target_id).is_empty()
	_check(no_later_targets, "late chapter and legacy chores have no target nodes in the opening Level")
	_check(not level._target_is_ready("visit_red_water_peak"),
		"the CH10 route exists but stays closed until the CH9 Host recovery receipt")
	_check(level._objective_target_id() == "mo_intro",
		"the first objective is grounded in the existing CH0006 Mo introduction")
	_check(not level._target_is_ready("formula_instruction") and not level._target_is_ready("formula_session"),
		"later local actions stay closed until their existing campaign prerequisites are met")
	await _verify_distant_mo_presence(level, player)
	await _capture_native_frame("01-level-entered.png")
	_check((house_blocker == null) == (spring_blocker == null),
		"the optional private art trial mounts both house and spring blockers together")
	if private_art_trial_active and player != null:
		var spring_probe := await _probe_blocker(player, "move_right", 110, "OpeningTrainingSpringCollision")
		var spring_contact: Vector2 = spring_probe.get("contact_position", Vector2.ZERO)
		_check(spring_contact.x < 321.0
			and bool(spring_probe.get("collided", false)),
			"real movement input collides with the spring instead of crossing its painted boundary")
		var moved_west := await _walk_axis_to(player, Vector2(60.0, 455.0), "x")
		var moved_north := await _walk_axis_to(player, Vector2(60.0, 250.0), "y")
		_check(moved_west and moved_north,
			"the player can reach the west-side corridor before testing the house boundary")
		var house_probe := await _probe_blocker(player, "move_right", 32, "OpeningTrainingHouseCollision")
		var house_contact: Vector2 = house_probe.get("contact_position", Vector2.ZERO)
		_check(house_contact.x < 100.0
			and bool(house_probe.get("collided", false)),
			"real movement input collides with the house instead of entering its painted footprint")
	else:
		_check(OS.get_environment(ART_TRIAL_ENV) != "1" or house_blocker == null,
			"missing or disabled private artwork keeps the original marker and code-drawn fallback")
	if private_art_trial_active:
		var reached_mo := await _walk_route_to_target(level, player, "mo_intro", [
			Vector2(60.0, 130.0), Vector2(400.0, 130.0), Vector2(424.0, 276.0)
		])
		_check(reached_mo,
			"from the real Transfer entry, input and physics movement follow the west corridor around the house to Mo")
		if reached_mo:
			await _verify_mo_presence(level, "mo_intro", 5)
	else:
		_check(level._character_dialogue_spec(level._target_by_id("mo_intro")).get("chapter", 0) == 5
			and level._character_dialogue_spec(level._target_by_id("formula_instruction")).is_empty(),
			"before the existing medicine-instruction flag, only the source-valid CH5 Mo route is eligible")

	if level.campaign != null:
		level.campaign.set_flag("frm_mo_medicine_instruction")
	_check(level._character_dialogue_spec(level._target_by_id("mo_intro")).is_empty()
		and level._character_dialogue_spec(level._target_by_id("formula_instruction")).get("chapter", 0) == 6,
		"the existing medicine-instruction flag retires CH5 Mo and opens only the source-valid CH6 actor route")
	if private_art_trial_active:
		var reached_instruction := await _walk_route_to_target(level, player,
			"formula_instruction", [Vector2(412.0, 218.0)])
		_check(reached_instruction,
			"after the existing Mo instruction prerequisite, the player can walk to the formula instruction target")
		if reached_instruction:
			await _verify_mo_presence(level, "formula_instruction", 6)
	var formula_world_action: Callable = level._target_by_id("formula_instruction").get("action", Callable())
	_check(formula_world_action.is_valid() and formula_world_action.get_object() == level
		and formula_world_action.get_method() == "_begin_formula"
		and InputMap.has_action("interact") and InputMap.has_action("character_talk"),
		"E keeps the existing formula world action while the separate Q actor route remains distinct")
	var xp_before: int = player.get_data().experience if player != null and player.get_data() != null else -1
	_check(level._begin_formula(), "Mo can teach the formula without a dummy fight prerequisite")
	level.call("_sync_npc_presence")
	var retired_mo_actor := level.get_node_or_null("Entities/FRMActiveWorldNPC") as FRMNPCPresenceActor
	_check(level._character_dialogue_spec(level._target_by_id("formula_instruction")).is_empty()
		and (retired_mo_actor == null or not retired_mo_actor.is_present()),
		"the existing formula-completion flag retires the CH6 Mo actor route without adding a second interaction")
	_check(level.campaign.has_flag("frm_formula_instruction")
		and level._objective_target_id() == "formula_session",
		"formula instruction advances only the existing campaign flag and local objective")
	if private_art_trial_active:
		var reached_session := await _walk_route_to_target(level, player,
			"formula_session", [Vector2(551.0, 224.0)])
		_check(reached_session,
			"after the existing formula flag, the player can walk along the open north side of the beds to practice")
	var xp_after: int = player.get_data().experience if player != null and player.get_data() != null else -1
	_check(xp_before == xp_after,
		"the opening training setup does not award legacy dummy/herb XP")
	await _wait_frames(3)
	var practice_action: Callable = level._target_by_id("formula_session").get("action", Callable())
	var subset := level.get_node_or_null("OpeningTrainingSubset")
	var subset_bound := await _wait_for(func() -> bool:
		var bound_player: Variant = subset.get("_player") if subset != null else null
		return subset != null and bound_player == player \
			and bound_player is PlayerEntity and level.is_ancestor_of(bound_player) \
			and Globals.get_current_level() == level and not SceneManager._loading_in_progress
	, 12000)
	_check(practice_action.is_valid() and practice_action.get_object() == subset
		and practice_action.get_method() == "_interact",
		"the existing formula target is replaced by the CH6–CH9 training component")
	_check(subset_bound,
		"the subset binds only the input-ready PlayerEntity owned by the initialized current Level")
	if subset != null and subset.has_method("_open_ch9_time_passage"):
		var conductor := level.get_node("NPSConductor") as NPSConductor
		subset.call("_open_first_practice_moment")
		await _capture_native_frame("02-practice-open.png")
		var practice_card := subset.get("_panel") as PanelContainer
		var first_practice_ok := (
			not player.input_enabled and str(subset.get("_title").text) == "练习口诀 · 调整气息"
			and practice_card != null
			and practice_card.custom_minimum_size.x <= get_viewport().get_visible_rect().size.x * 0.7)
		_check(first_practice_ok,
			"the first authored practice is playable, pauses movement, and keeps most of the scene visible")
		await _verify_visible_accessibility(level, subset)
		subset.call("_record_breath", true)
		subset.call("_record_breath", true)
		subset.call("_record_breath", true)
		_check(str(subset.get("_title").text) == "数月后 · 练习节奏"
			and str(subset.get("_prompt").text).contains("3 / 3"),
			"three local breath actions produce immediate rhythm feedback")
		subset.call("_on_button_b")
		_check(str(subset.get("_title").text) == "约半年后 · 考校前"
			and str(subset.get("_copy").text).contains("休息后呼吸放缓"),
			"the rest choice is consumed in the next beat as visible recovery feedback")
		subset.call("_on_button_b")
		_check(str(subset.get("_title").text) == "一旁的练习"
			and str(subset.get("_copy").text).contains("张铁"),
			"an optional glance shows Zhang's distinct response without changing fixed outcomes")
		subset.call("_on_button_a")
		_check(not level.campaign.has_flag("frm_formula_exam_passed") and not conductor.active,
			"the local practice and observation do not grant the fixed assessment result")
		subset.call("_close_local_moment")
		await _wait_frames(2)
		subset.call("_open_ch9_time_passage")
		var passage_input_ok := (
			not player.input_enabled and bool(subset.get("_panel").visible)
			and not conductor.active)
		_check(passage_input_ok,
			"the CH8-to-CH9 local transition takes control without starting or settling a Host event")
		subset.call("_process", 2.5)
		_check(str(subset.get("_title").text) == "石室静坐",
			"the short time passage flows into a playable breath moment")
		subset.call("_record_ch9_breath", true)
		_check(str(subset.get("_title").text) == "双腿发麻"
			and str(subset.get("_button_a").text) == "揉按小腿并起身",
			"the breath action changes the immediate CH9 feedback")
		subset.call("_on_button_a")
		var recovery_tween: Tween = subset.get("_recovery_tween")
		var recovery_started_ok := (
			recovery_tween != null and bool(subset.get("_button_a").disabled)
			and not player.input_enabled and not level._host_story_event_committed(
				"frm_event_first_layer_recovery", "frm.story.first_layer_recovery.completed"
			))
		_check(recovery_started_ok,
			"one clear recovery action starts brief visual feedback while movement remains paused and canon untouched")
		subset.call("_record_leg_rub")
		_check(subset.get("_recovery_tween") == recovery_tween,
			"repeated input cannot restart or extend the one-shot recovery action")
		await get_tree().create_timer(1.55).timeout
		var completed_button := subset.get("_button_a") as Button
		var progress_bar := subset.get("_pulse") as ProgressBar
		var button_row := subset.get("_buttons") as HBoxContainer
		_check(str(subset.get("_title").text) == "站稳了"
			and not conductor.active
			and completed_button != null and completed_button.visible and not completed_button.disabled
			and completed_button.text == "继续修习"
			and progress_bar != null and not progress_bar.visible
			and button_row != null and not (subset.get("_button_b") as Button).visible
			and not (subset.get("_button_c") as Button).visible
			and not level._host_story_event_committed(
				"frm_event_first_layer_recovery", "frm.story.first_layer_recovery.completed"
			),
			"recovery ends in a clear continue state without stale controls or inventing a Host result")
		await _capture_native_frame("03-recovery-complete.png")
		subset.call("_close_local_moment")
		await _wait_frames(2)
		_check(player.input_enabled and not conductor.active,
			"leaving the local recovery moment restores normal player control")
		subset.call("_open_first_practice_moment")
		_check(not player.input_enabled and subset.get("_player") == player,
			"the active Level-owned Player is locked before subset teardown")
		subset.queue_free()
		await _wait_frames(2)
		_check(player.input_enabled and Globals.get_player(1) == player,
			"subset teardown restores only its bound Level-owned Player and leaves the active Player instance intact")
	else:
		_check(false, "the normal Level binds the CH6–CH9 local training component")
	await _cleanup_hanli_art_trial(level, player)
	_check(SaveFileManager.test_save_file_path == SAVE_PATH
		and Debugger.is_processing_unhandled_key_input() == previous_debug_input,
		"the Level leaves the runner-owned Save override and Debug/F1 input handling intact")

	level.queue_free()
	await _wait_frames(2)
	_finish(previous_save_path, previous_debug_input)


func _probe_blocker(player: PlayerEntity, action: String, frames: int,
		expected_collider_name: String) -> Dictionary:
	var collided := false
	var before := player.global_position
	var contact_position := Vector2.ZERO
	Input.action_press(action)
	for _frame in range(frames):
		await get_tree().physics_frame
		await get_tree().process_frame
		for collision_index in range(player.get_slide_collision_count()):
			var collision := player.get_slide_collision(collision_index)
			var collider := collision.get_collider() as Node
			if collider != null and collider.name == expected_collider_name:
				collided = true
				contact_position = player.global_position
				break
		if collided:
			break
	Input.action_release(action)
	await _settle_player_input(player)
	var result_position := player.global_position
	print("FRM_OPENING_TRAINING_BLOCKER_PROBE collider=%s from=%s contact=%s to=%s collided=%s" % [
		expected_collider_name, str(before), str(contact_position), str(result_position), str(collided)])
	return {"position": result_position, "contact_position": contact_position, "collided": collided}


func _walk_route_to_target(level: FRMOpeningTrainingLevel, player: PlayerEntity,
		target_id: String, waypoints: Array[Vector2]) -> bool:
	if level == null or player == null or not player.input_enabled:
		return false
	var path_ok := true
	for waypoint in waypoints:
		if not await _walk_axis_to(player, waypoint, "x"):
			path_ok = false
			break
		if not await _walk_axis_to(player, waypoint, "y"):
			path_ok = false
			break
	if not path_ok:
		print("FRM_OPENING_TRAINING_ROUTE_BLOCKED target=%s position=%s" % [target_id, str(player.global_position)])
		return false
	var target := level._target_by_id(target_id)
	if target.is_empty():
		return false
	var target_position: Vector2 = level.to_global(target.position)
	var in_range := player.global_position.distance_to(target_position) <= level.INTERACT_RANGE
	var nearest_target := level._nearest_target(true)
	var correctly_selected := str(nearest_target.get("id", "")) == target_id
	print("FRM_OPENING_TRAINING_ROUTE target=%s position=%s distance=%.1f selected=%s" % [
		target_id, str(player.global_position), player.global_position.distance_to(target_position),
		str(nearest_target.get("id", ""))])
	return in_range and correctly_selected


func _walk_axis_to(player: PlayerEntity, destination: Vector2, axis: String) -> bool:
	if player == null or not player.is_inside_tree() or not player.input_enabled:
		return false
	var value := player.global_position.x if axis == "x" else player.global_position.y
	var goal := destination.x if axis == "x" else destination.y
	var delta := goal - value
	if absf(delta) <= WALK_WAYPOINT_TOLERANCE:
		return true
	var positive_action := "move_right" if axis == "x" else "move_down"
	var negative_action := "move_left" if axis == "x" else "move_up"
	var action := positive_action if delta > 0.0 else negative_action
	var tick_rate := maxi(1, int(ProjectSettings.get_setting("physics/common/physics_ticks_per_second", 60)))
	var travel_frames := ceili(absf(delta) / maxf(player.max_speed, 1.0) * float(tick_rate))
	var frame_limit := clampi(travel_frames + tick_rate * 2, tick_rate * 2, tick_rate * 16)
	var moved_without_teleport := true
	var step_count := 0
	var physics_frames_total := 0
	var max_step_physics_frames := 0
	var max_observed_step_distance := 0.0
	var max_allowed_step_distance := 0.0
	Input.action_press(action)
	for _frame in range(frame_limit):
		var physics_frames_before := Engine.get_physics_frames()
		var previous_position := player.global_position
		await get_tree().physics_frame
		await get_tree().process_frame
		var physics_frames_after := Engine.get_physics_frames()
		var physics_frames_elapsed := maxi(1, physics_frames_after - physics_frames_before)
		var step_distance := previous_position.distance_to(player.global_position)
		var effective_speed_limit := maxf(absf(player.max_speed * player.speed_multiplier), 1.0)
		var allowed_step_distance := effective_speed_limit * float(physics_frames_elapsed) / float(tick_rate) + 4.0
		step_count += 1
		physics_frames_total += physics_frames_elapsed
		max_step_physics_frames = maxi(max_step_physics_frames, physics_frames_elapsed)
		max_observed_step_distance = maxf(max_observed_step_distance, step_distance)
		max_allowed_step_distance = maxf(max_allowed_step_distance, allowed_step_distance)
		if step_distance > allowed_step_distance:
			moved_without_teleport = false
			print("FRM_OPENING_TRAINING_MOVE_GUARD axis=%s step=%d physics_frames=%d distance=%.3f allowed=%.3f speed_limit=%.3f" % [
				axis, step_count, physics_frames_elapsed, step_distance, allowed_step_distance, effective_speed_limit])
			break
		value = player.global_position.x if axis == "x" else player.global_position.y
		if absf(goal - value) <= 12.0:
			break
	Input.action_release(action)
	await _settle_player_input(player)
	value = player.global_position.x if axis == "x" else player.global_position.y
	var reached := absf(goal - value) <= WALK_WAYPOINT_TOLERANCE
	print("FRM_OPENING_TRAINING_WALK axis=%s goal=%.1f actual=%.1f steps=%d physics_frames=%d max_step_frames=%d max_step_distance=%.3f max_allowed_step=%.3f reached=%s" % [
		axis, goal, value, step_count, physics_frames_total, max_step_physics_frames,
		max_observed_step_distance, max_allowed_step_distance, str(reached and moved_without_teleport)])
	return reached and moved_without_teleport


func _settle_player_input(player: PlayerEntity = null) -> void:
	for action in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(action)
	if player == null or not is_instance_valid(player):
		return
	var initial_velocity := player.velocity
	for _frame in range(24):
		await get_tree().physics_frame
		await get_tree().process_frame
		if player.velocity.length() <= 5.0:
			if initial_velocity.length() > 5.0:
				print("FRM_OPENING_TRAINING_SETTLE velocity=%s->%s" % [str(initial_velocity), str(player.velocity)])
			return
	print("FRM_OPENING_TRAINING_SETTLE_TIMEOUT velocity=%s->%s actions=(%s,%s,%s,%s)" % [
		str(initial_velocity), str(player.velocity),
		str(Input.is_action_pressed("move_left")), str(Input.is_action_pressed("move_right")),
		str(Input.is_action_pressed("move_up")), str(Input.is_action_pressed("move_down"))])


func _run_process_writer() -> void:
	var save_path := SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(save_path):
		check("writer clears only its dedicated synthetic save slot", DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path)) == OK)
	else:
		check("writer begins with a fresh dedicated synthetic slot", true)
	check("writer does not use the personal save slot", save_path == SAVE_PATH)
	DataManager.reset_file_data()
	var title := await _open_start_screen()
	check("writer starts through the production StartScreen", title != null)
	if title == null:
		_finish_process_phase(false)
		return
	title.start_level = LEVEL_SCENE
	var transition: Dictionary = await _invoke_title_callback(title, "_on_new_game_button_up")
	var level := transition.get("scene") as FRMWorldLevel
	check("production New Game callback enters the dedicated CH0005–CH0009 Valley Level",
		level != null and level.scene_file_path == LEVEL_SCENE
		and level.get_script() == OPENING_LEVEL_SCRIPT and level.map_id == "frm_map_shenshou_valley")
	if level == null:
		_finish_process_phase(false)
		return
	var campaign_ready := await _wait_for_campaign_initialization(level)
	var player_ready_predicate: Callable = func() -> bool:
		var live_player := Globals.get_player(1) as PlayerEntity
		return (
			campaign_ready and live_player != null and live_player.is_inside_tree()
			and level.get_node_or_null("FRMPlayerRpgUi") != null
			and level.get_node_or_null("NPSConductor") != null
			and level.get_node_or_null("FRMCampaignHostBridge") != null
		)
	var player_ready := await _wait_for(player_ready_predicate, 20000)
	var player := Globals.get_player(1) as PlayerEntity
	var campaign := level.get_node_or_null("FRMCampaignState") as FRMCampaignState
	var player_ui := level.get_node_or_null("FRMPlayerRpgUi") as CanvasLayer
	var conductor := level.get_node_or_null("NPSConductor") as NPSConductor
	check("normal level initialization restores the existing Player, Save nodes, UI, and Host bridge",
		campaign_ready and player_ready and player != null and player.is_in_group("save")
		and campaign != null and campaign.is_in_group("save") and player_ui != null and conductor != null)
	await _verify_hanli_art_trial(level, player)
	check("actual Valley arrival and closed CH10 transfer are preserved without later exits",
		level.get_node_or_null("Transfers/ValleyFromTrial") is Marker2D
		and level.transfers.get_child_count() == 2
		and level.get_node_or_null("Transfers/Route_visit_red_water_peak") is Transfer
		and not level._target_is_ready("visit_red_water_peak")
		and level.exploration_map == null
		and level._target_by_id("bottle_night").is_empty())
	if not campaign_ready or not player_ready or player == null or campaign == null or player_ui == null or conductor == null:
		_finish_process_phase(false)
		return

	# Synthetic test prefix only: create the approved, story-only admission Host
	# receipt that production CH8 correctly requires; never writes the real save.
	var owner := DataManager.get_file_data() as SaveFileManager
	if owner.game_data == null:
		owner.game_data = DataGame.new()
	if not _commit_approved_story_event(owner, "frm_event_qixuan_admission_trial"):
		check("synthetic fixture seeds one valid approved admission receipt for the CH8 prerequisite", false)
		_finish_process_phase(false)
		return
	check("synthetic fixture seeds a contract-valid admission Host receipt, not a loose quest flag",
		NPSOutcomeLedger.new(owner).committed_event_count("frm_event_qixuan_admission_trial") == 1
		and level._host_story_event_committed("frm_event_qixuan_admission_trial", "frm.story.qixuan_named_disciple.placed"))
	campaign.set_flag("frm_mo_medicine_instruction")
	check("the existing Mo instruction gate accepts the authoring handoff without XP or a dummy fight",
		level._begin_formula() and campaign.has_flag("frm_formula_instruction")
		and player.get_data().experience == 0)
	await _wait_frames(3)
	var subset := level.get_node_or_null("OpeningTrainingSubset")
	check("the normal Level binds its existing CH6–CH9 subset to the formula target",
		subset != null and subset.get_script() == OPENING_SUBSET_SCRIPT
		and level._target_by_id("formula_session").get("action", Callable()).get_object() == subset)
	if subset == null:
		_finish_process_phase(false)
		return

	subset.call("_open_first_practice_moment")
	subset.call("_record_breath", true)
	subset.call("_record_breath", true)
	subset.call("_record_breath", true)
	subset.call("_on_button_b")
	subset.call("_on_button_a")
	var formula_started := await _wait_for(func() -> bool:
		return conductor.active and conductor.event_id == "frm_event_formula_assessment", 15000)
	check("CH8 fixed assessment enters through its normal Valley Host bridge and NPS scene", formula_started)
	var formula_committed := await _finish_story_event(level, conductor,
		"frm_event_formula_assessment", "frm.story.formula_assessment.completed")
	check("CH8 completion is represented by one durable Host receipt and its matching story flag",
		formula_committed and campaign.has_flag("frm_formula_instruction")
		and NPSOutcomeLedger.new(DataManager.get_file_data()).committed_event_count("frm_event_formula_assessment") == 1)
	if not formula_committed:
		_finish_process_phase(false)
		return

	await _wait_frames(3)
	check("post-assessment local objective exposes CH9 after the Host receipt",
		level._objective_target_id() == "formula_session"
		and level._host_story_event_committed("frm_event_formula_assessment", "frm.story.formula_assessment.completed"))
	check("the CH10 transfer is present but closed before the CH9 recovery receipt", level.transfers.get_child_count() == 2
		and not level._target_is_ready("visit_red_water_peak")
		and level._target_by_id("bottle_night").is_empty()
		and level._target_by_id("u4_wind_training").is_empty())
	check("CH9 local interaction opens its authored passage only after CH8", bool(subset.call("_interact")))
	await get_tree().create_timer(2.55).timeout
	subset.call("_record_ch9_breath", true)
	check("CH9 breath reaches the single explicit recovery interaction", str(subset.get("_button_a").text) == "揉按小腿并起身")
	subset.call("_on_button_a")
	check("one CH9 interaction produces timed stand-up feedback without premature Host state",
		is_instance_valid(subset.get("_recovery_tween")) and bool(subset.get("_button_a").disabled)
		and not level._host_story_event_committed("frm_event_first_layer_recovery", "frm.story.first_layer_recovery.completed"))
	var recovery_ready_predicate: Callable = func() -> bool:
		return str(subset.get("_title").text) == "站稳了" \
			and subset.get("_recovery_tween") == null
	var recovery_ready := await _wait_for(recovery_ready_predicate, 4000)
	var recovery_continue := subset.get("_button_a") as Button
	check("CH9 recovery presents one valid continue action after the stand-up feedback",
		recovery_ready and recovery_continue != null and recovery_continue.visible
		and not recovery_continue.disabled and recovery_continue.text == "继续修习"
		and not (subset.get("_pulse") as ProgressBar).visible)
	if recovery_ready and recovery_continue != null:
		recovery_continue.pressed.emit()
		recovery_continue.pressed.emit()
	var recovery_committed := await _finish_story_event(level, conductor,
		"frm_event_first_layer_recovery", "frm.story.first_layer_recovery.completed", 8000)
	check("one explicit continue enters the existing approved CH9 Host presentation exactly once",
		recovery_committed and campaign.has_flag("frm_formula_instruction"))
	if not recovery_committed:
		_finish_process_phase(false)
		return
	check("CH9 Host result unlocks only the approved CH10 route",
		NPSOutcomeLedger.new(DataManager.get_file_data()).committed_event_count("frm_event_first_layer_recovery") == 1
		and level.transfers.get_child_count() == 2
		and level._target_is_ready("visit_red_water_peak")
		and (level.get_node_or_null("Transfers/Route_visit_red_water_peak") as Transfer).level_path == BOTTLE_ROUTE_SCENE
		and level._target_by_id("bottle_night").is_empty()
		and level._target_by_id("answer_poisoned_elder_bell").is_empty())

	var opened_pause := bool(player_ui.call("open_page", "pause"))
	var save_button := player_ui.find_child("PausePageSaveButton", true, false) as Button
	var saved_signals: Array[int] = []
	var saved_callable: Callable = func() -> void: saved_signals.append(1)
	DataManager.game_saved.connect(saved_callable, CONNECT_ONE_SHOT)
	check("writer opens the normal Pause page and locates its actual Save button",
		opened_pause and get_tree().paused and save_button != null)
	if save_button != null:
		save_button.pressed.emit()
	var persisted := SaveFileManager.load_save_file() as SaveFileManager
	check("actual Pause Save writes the training Level and both canonical CH8/CH9 receipts",
		saved_signals.size() == 1 and FileAccess.file_exists(save_path)
		and persisted != null and persisted.game_data != null and persisted.game_data.level == LEVEL_SCENE
		and NPSOutcomeLedger.new(persisted).committed_event_count("frm_event_formula_assessment") == 1
		and NPSOutcomeLedger.new(persisted).committed_event_count("frm_event_first_layer_recovery") == 1
		and persisted.game_data.quest_state.get("frm.story.formula_assessment.completed", {}).get("status", "") == "completed"
		and persisted.game_data.quest_state.get("frm.story.first_layer_recovery.completed", {}).get("status", "") == "completed")
	player_ui.call("close_page")
	check("writer is unpaused and ready for the harness to record this process exit", not get_tree().paused)
	await _cleanup_hanli_art_trial(level, player)
	_finish_process_phase(false)


func _run_process_reader() -> void:
	var save_path := SaveFileManager.get_save_file_path()
	check("reader process sees only the writer's isolated test save", save_path == SAVE_PATH and FileAccess.file_exists(save_path))
	var persisted := SaveFileManager.load_save_file() as SaveFileManager
	var ledger := NPSOutcomeLedger.new(persisted) if persisted != null else null
	check("new process reloads CH8 and CH9 map destination plus one Host receipt each",
		persisted != null and persisted.game_data != null and persisted.game_data.level == LEVEL_SCENE
		and ledger != null and ledger.committed_event_count("frm_event_formula_assessment") == 1
		and ledger.committed_event_count("frm_event_first_layer_recovery") == 1
		and persisted.game_data.quest_state.get("frm.story.formula_assessment.completed", {}).get("status", "") == "completed"
		and persisted.game_data.quest_state.get("frm.story.first_layer_recovery.completed", {}).get("status", "") == "completed")
	if persisted == null or persisted.game_data == null or ledger == null:
		_finish_process_phase(true)
		return
	var title := await _open_start_screen()
	check("reader starts at the production title screen with Continue enabled", title != null
		and title.continue_button.visible and not title.continue_button.disabled)
	if title == null:
		_finish_process_phase(true)
		return
	var transition: Dictionary = await _invoke_title_callback(title, "_on_continue_button_up")
	var level := transition.get("scene") as FRMWorldLevel
	check("the real Continue callback opens the saved Valley training Level",
		level != null and level.scene_file_path == LEVEL_SCENE
		and level.get_script() == OPENING_LEVEL_SCRIPT and level.map_id == "frm_map_shenshou_valley")
	if level == null:
		_finish_process_phase(true)
		return
	var campaign_ready := await _wait_for_campaign_initialization(level)
	var restored_predicate: Callable = func() -> bool:
		var player := Globals.get_player(1) as PlayerEntity
		return (
			campaign_ready and player != null and player.is_inside_tree() and player.inventory != null
			and level.get_node_or_null("FRMPlayerRpgUi") != null
			and level.get_node_or_null("NPSConductor") != null
		)
	var restored := await _wait_for(restored_predicate, 20000)
	var campaign := level.get_node_or_null("FRMCampaignState") as FRMCampaignState
	var player_ui := level.get_node_or_null("FRMPlayerRpgUi") as CanvasLayer
	var player := Globals.get_player(1) as PlayerEntity
	var live_ledger := NPSOutcomeLedger.new(DataManager.get_file_data())
	await _verify_hanli_art_trial(level, player)
	check("Continue restores the existing Valley map, Player, and CH8/CH9 Host markers",
		restored and campaign != null and player != null and player_ui != null
		and level.map_id == "frm_map_shenshou_valley"
		and campaign.has_flag("frm_formula_instruction")
		and live_ledger.committed_event_count("frm_event_formula_assessment") == 1
		and live_ledger.committed_event_count("frm_event_first_layer_recovery") == 1
		and level._host_story_event_committed("frm_event_formula_assessment", "frm.story.formula_assessment.completed")
		and level._host_story_event_committed("frm_event_first_layer_recovery", "frm.story.first_layer_recovery.completed"))
	check("Continue restores the closed CH10 transfer and no later chapter interactions",
		level.transfers.get_child_count() == 2
		and level._target_is_ready("visit_red_water_peak")
		and level._target_by_id("bottle_night").is_empty()
		and level._target_by_id("answer_poisoned_elder_bell").is_empty())
	if not restored or player_ui == null or campaign == null or player == null:
		_finish_process_phase(true)
		return

	var save_bytes_before := FileAccess.get_file_as_bytes(save_path)
	var receipt_assessment := live_ledger.get_activation("frm_event_formula_assessment").duplicate(true)
	var receipt_recovery := live_ledger.get_activation("frm_event_first_layer_recovery").duplicate(true)
	var xp_before: int = int(player.get_data().experience)
	var items_before := _inventory_snapshot(player.inventory.items)
	var formula_button := player_ui.find_child("ReplayFormulaAssessmentButton", true, false) as Button
	var recovery_button := player_ui.find_child("ReplayFirstLayerRecoveryButton", true, false) as Button
	var story_opened := bool(player_ui.call("open_page", "story"))
	var legacy_later_replay := player_ui.find_child("ReplayBottleSealedButton", true, false) as Button
	check("normal journal exposes both authored CH8/CH9 replay actions after Continue",
		story_opened and formula_button != null and recovery_button != null
		and not formula_button.disabled and not recovery_button.disabled
		and legacy_later_replay == null)
	if formula_button != null and recovery_button != null:
		var formula_replayed := await _replay_from_journal(level, "frm_event_formula_assessment", formula_button)
		var recovery_replayed := await _replay_from_journal(level, "frm_event_first_layer_recovery", recovery_button)
		check("both approved scenes replay through normal journal and return read-only Host receipts",
			formula_replayed and recovery_replayed)
	var live_owner := DataManager.get_file_data() as SaveFileManager
	var persisted_after := SaveFileManager.load_save_file() as SaveFileManager
	check("two journal replays leave durable CH8/CH9 receipts and saved CH8/CH9 map unchanged",
		FileAccess.get_file_as_bytes(save_path) == save_bytes_before
		and persisted_after != null and persisted_after.game_data != null
		and persisted_after.game_data.level == LEVEL_SCENE
		and persisted_after.nps_activations.get("frm_event_formula_assessment", {}) == receipt_assessment
		and persisted_after.nps_activations.get("frm_event_first_layer_recovery", {}) == receipt_recovery
		and live_owner.nps_activations.get("frm_event_formula_assessment", {}) == receipt_assessment
		and live_owner.nps_activations.get("frm_event_first_layer_recovery", {}) == receipt_recovery
		and player.get_data().experience == xp_before
		and _inventory_snapshot(player.inventory.items) == items_before)
	await _cleanup_hanli_art_trial(level, player)
	_finish_process_phase(true)


func _run_bottle_phase() -> void:
	await _run_bottle_workflow(false)


func _run_bottle_workflow(process_writer: bool) -> void:
	var previous_save_path := _original_save_path
	var previous_debug_input := _original_debug_input
	var save_path := SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(save_path):
		_check(DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path)) == OK,
			"bottle phase clears only its dedicated synthetic save slot")
	DataManager.reset_file_data()
	var title := await _open_start_screen()
	_check(title != null, "bottle phase starts through the production title scene")
	if title == null:
		_finish_bottle_workflow(process_writer, previous_save_path, previous_debug_input)
		return
	title.start_level = LEVEL_SCENE
	var transition: Dictionary = await _invoke_title_callback(title, "_on_new_game_button_up")
	var level := transition.get("scene") as FRMOpeningTrainingLevel
	_check(level != null and level.scene_file_path == LEVEL_SCENE,
		"bottle phase enters the normal CH5–CH10 opening Level")
	if level == null:
		_finish_bottle_workflow(process_writer, previous_save_path, previous_debug_input)
		return
	var ready := await _wait_for_campaign_initialization(level)
	var player := Globals.get_player(1) as PlayerEntity
	var campaign := level.get_node_or_null("FRMCampaignState") as FRMCampaignState
	var owner := DataManager.get_file_data() as SaveFileManager
	if owner != null and owner.game_data == null:
		owner.game_data = DataGame.new()
	_check(ready and player != null and campaign != null and owner != null,
		"normal campaign, Player, and native Save owner are initialized")
	if not ready or player == null or campaign == null or owner == null:
		_finish_bottle_workflow(process_writer, previous_save_path, previous_debug_input)
		return
	campaign.set_flag("frm_shenshou_arrival")
	_check(not level._route_is_open("red_water_peak")
		and not level._target_is_ready("visit_red_water_peak"),
		"the route stays closed before the CH9 Host recovery receipt")
	var recovery_seeded := _commit_approved_story_event(owner, "frm_event_first_layer_recovery")
	campaign.set_flag("frm_formula_instruction")
	_check(recovery_seeded and level._host_story_event_committed(
		"frm_event_first_layer_recovery", "frm.story.first_layer_recovery.completed"),
		"synthetic prefix contains the approved CH9 Host receipt, not a loose completion flag")
	var baseline_save_result: Error = DataManager.save_game()
	_check(baseline_save_result == OK and FileAccess.file_exists(save_path),
		"synthetic CH9 prefix establishes the prior Save whose bytes must survive a failed final write")
	var valley_route := level.get_node_or_null("Transfers/Route_visit_red_water_peak") as Transfer
	_check(level._route_is_open("red_water_peak") and level._target_is_ready("visit_red_water_peak")
		and valley_route != null and valley_route.level_path == BOTTLE_ROUTE_SCENE,
		"the CH9 Host receipt opens only the bound CH10 route without old first-layer/four-year flags")
	if valley_route == null or not level._target_is_ready("visit_red_water_peak"):
		_finish_bottle_workflow(process_writer, previous_save_path, previous_debug_input)
		return
	# This synthetic mid-chapter New Game may start at the base Level spawn,
	# rather than the authored ValleyFromTrial arrival. Reach the open southern
	# corridor vertically before walking east; crossing the north wall at y~11
	# is not a valid route. Keep real input, collision and no-teleport checks.
	print("FRM_OPENING_BOTTLE_START position=%s" % str(player.global_position))
	var reached_corridor := await _walk_axis_to(player, Vector2(player.global_position.x, 455.0), "y")
	_check(reached_corridor, "synthetic mid-chapter start walks to the open southern corridor")
	var reached_valley_exit := reached_corridor and await _walk_route_to_target(level, player,
		"visit_red_water_peak", [Vector2(785.0, 455.0), Vector2(884.0, 372.0)])
	_check(reached_valley_exit,
		"the Player walks to the real Valley route transfer before entering CH10")
	var route_started := reached_valley_exit and level.interact_target("visit_red_water_peak")
	var peak: FRMOpeningBottleRoute
	if route_started:
		var peak_level := await _wait_for_level_scene(BOTTLE_ROUTE_SCENE, 20000)
		peak = peak_level as FRMOpeningBottleRoute
	_check(peak != null and peak.get_script() == BOTTLE_ROUTE_SCRIPT
		and peak.map_id == "frm_map_red_water_peak",
		"the authored transfer enters the isolated CH10 Red Water Peak consumer")
	if peak == null:
		_finish_bottle_workflow(process_writer, previous_save_path, previous_debug_input)
		return
	ready = await _wait_for_campaign_initialization(peak)
	player = Globals.get_player(1) as PlayerEntity
	campaign = peak.get_node_or_null("FRMCampaignState") as FRMCampaignState
	_check(ready and player != null and campaign != null
		and peak.get_node_or_null("Transfers/PeakFromValley") is Marker2D
		and peak.get_node_or_null("Transfers/Route_opening_ch10_return_room") is Transfer
		and peak._target_by_id("green_bottle").is_empty()
		and peak._target_by_id("bottle_night").is_empty()
		and peak._target_by_id("four_year_return").is_empty(),
		"the peak scene retains its arrival and bounded return only, with no green/legacy bottle or later chapter targets")
	var return_transfer := peak.get_node_or_null("Transfers/Route_opening_ch10_return_room") as Transfer
	_check(peak._bottle_state() == "none"
		and not peak._target_is_ready("opening_ch10_bottle")
		and not peak._target_is_ready("opening_ch10_return_room")
		and not peak._route_is_open("return_to_valley")
		and return_transfer != null and return_transfer.get_node_or_null("InteractionArea") == null
		and not peak._return_to_room(),
		"kick, pickup, and return cannot be skipped; the Transfer has no automatic collision exit")
	var inventory_before := _inventory_snapshot(player.inventory.items) if player.inventory != null else []
	var reached_bottle_x := await _walk_axis_to(player, Vector2(850.0, 450.0), "x")
	var reached_bottle_y := await _walk_axis_to(player, Vector2(850.0, 405.0), "y")
	_check(reached_bottle_x and reached_bottle_y and peak._bottle_state() == "kicked",
		"real walking into the leaf-covered object triggers the one-shot foot kick")
	peak.call("_take_bottle")
	_check(peak._bottle_state() == "kicked",
		"the pickup action cannot run before leaves are opened and the pickup panel is shown")
	var leaves_opened := peak.interact_target("opening_ch10_bottle")
	var leaves_settled := await _wait_for(func() -> bool:
		return not bool(peak.get("_leaf_motion_active")), 2500)
	_check(leaves_opened and leaves_settled and bool(peak.get("_leaves_opened"))
		and peak._bottle_state() == "kicked",
		"the player must explicitly clear the leaves before the bottle can be picked up")
	var pickup_panel_opened := peak.interact_target("opening_ch10_bottle")
	var pickup_button := peak.get("_pickup_button") as Button
	_check(pickup_panel_opened and pickup_button != null and pickup_button.visible,
		"the leaf-clearing action presents a distinct mandatory pickup choice")
	var original_text_scale := Globals.user_prefs.ui_text_scale if Globals.user_prefs != null else 1.0
	var original_high_contrast := Globals.user_prefs.high_contrast_ui if Globals.user_prefs != null else false
	peak.apply_accessibility_preferences(1.4, true)
	await _wait_frames(3)
	var pickup_panel := peak.get("_panel") as PanelContainer
	var pickup_title := peak.get("_panel_title") as Label
	var pickup_copy := peak.get("_panel_copy") as Label
	var pickup_close := peak.get("_close_button") as Button
	var viewport_rect := get_viewport().get_visible_rect()
	var pickup_panel_rect := pickup_panel.get_global_rect() if pickup_panel != null else Rect2()
	print("OPENING_BOTTLE_PANEL_LAYOUT mode=pickup viewport=", viewport_rect,
		" panel=", pickup_panel_rect,
		" title=", pickup_title.get_global_rect() if pickup_title != null else Rect2(),
		" copy=", pickup_copy.get_global_rect() if pickup_copy != null else Rect2(),
		" pickup=", pickup_button.get_global_rect() if pickup_button != null else Rect2(),
		" close=", pickup_close.get_global_rect() if pickup_close != null else Rect2())
	var pickup_controls: Array[Control] = [pickup_title, pickup_copy, pickup_button, pickup_close]
	var pickup_layout_ok := _panel_layout_is_readable(pickup_panel, pickup_controls, viewport_rect)
	print("OPENING_BOTTLE_PANEL_ACCESS mode=pickup readable=%s font=%s color=%s title_visible=%s copy_visible=%s button_visible=%s close_visible=%s" % [
		pickup_layout_ok,
		pickup_button.get_theme_font_size("font_size") if pickup_button != null else -1,
		pickup_button.get_theme_color("font_color") if pickup_button != null else Color.TRANSPARENT,
		pickup_title.is_visible_in_tree() if pickup_title != null else false,
		pickup_copy.is_visible_in_tree() if pickup_copy != null else false,
		pickup_button.is_visible_in_tree() if pickup_button != null else false,
		pickup_close.is_visible_in_tree() if pickup_close != null else false,
	])
	_check(viewport_rect.size == Vector2(640.0, 360.0)
		and pickup_layout_ok
		and pickup_title != null and pickup_title.text == "落叶下的小瓶"
		and pickup_copy != null and pickup_copy.visible
		and pickup_button != null and pickup_button.get_theme_font_size("font_size") == 22
		and pickup_button.get_theme_color("font_color") == Color("fffdf3"),
		"140-percent high-contrast pickup panel and its visible controls fit the native 640x360 viewport")
	var pickup_clicked := await _click_control_with_mouse(pickup_button)
	await _wait_frames(3)
	_check(pickup_clicked and peak._bottle_state() == "picked"
		and campaign.get("opening_ch10_observations") == {},
		"real mouse input reaches the pickup Control and persists the item before inspection")
	var observation_title := peak.get("_panel_title") as Label
	var observation_copy := peak.get("_panel_copy") as Label
	var inspect_button := peak.get("_inspect_button") as Button
	var shake_button := peak.get("_shake_button") as Button
	var cap_button := peak.get("_cap_button") as Button
	var stow_button := peak.get("_stow_button") as Button
	var close_button := peak.get("_observation_close_button") as Button
	var observation_controls: Array[Control] = [observation_title, observation_copy,
		inspect_button, shake_button, cap_button, stow_button, close_button]
	var observation_panel_rect := pickup_panel.get_global_rect() if pickup_panel != null else Rect2()
	print("OPENING_BOTTLE_PANEL_LAYOUT mode=observation viewport=", viewport_rect,
		" panel=", observation_panel_rect,
		" title=", observation_title.get_global_rect() if observation_title != null else Rect2(),
		" copy=", observation_copy.get_global_rect() if observation_copy != null else Rect2(),
		" inspect=", inspect_button.get_global_rect() if inspect_button != null else Rect2(),
		" shake=", shake_button.get_global_rect() if shake_button != null else Rect2(),
		" cap=", cap_button.get_global_rect() if cap_button != null else Rect2(),
		" stow=", stow_button.get_global_rect() if stow_button != null else Rect2(),
		" close=", close_button.get_global_rect() if close_button != null else Rect2())
	_check(peak.get("_panel_mode") == FRMOpeningBottleRoute.PanelMode.OBSERVATION
		and _panel_layout_is_readable(pickup_panel, observation_controls, viewport_rect)
		and inspect_button != null and inspect_button.visible
		and shake_button != null and shake_button.visible
		and cap_button != null and cap_button.visible
		and close_button != null and close_button.visible,
		"140-percent high-contrast observation controls remain visible and inside the native viewport")
	peak.call("_stow_bottle")
	_check(peak._bottle_state() == "picked" and stow_button != null and not stow_button.visible,
		"stowing remains blocked until all three required observations are made")
	var inspect_clicked := await _click_control_with_mouse(inspect_button)
	if shake_button != null:
		shake_button.grab_focus()
	await _press_gui_key(KEY_SPACE)
	var shake_recorded_by_keyboard := bool((campaign.get("opening_ch10_observations") as Dictionary).get("shake", false))
	var cap_clicked := await _click_control_with_mouse(cap_button)
	await _wait_frames(3)
	var observations := campaign.get("opening_ch10_observations") as Dictionary
	var complete_observation_layout_ok := _panel_layout_is_readable(pickup_panel,
		observation_controls, viewport_rect)
	print("OPENING_BOTTLE_PANEL_LAYOUT mode=observed viewport=%s panel=%s stow=%s close=%s fits=%s observations=%s" % [
		viewport_rect, pickup_panel.get_global_rect(), stow_button.get_global_rect(),
		close_button.get_global_rect(), complete_observation_layout_ok, observations
	])
	_check(inspect_clicked and shake_recorded_by_keyboard and cap_button != null and cap_clicked
		and observations.get("inspect", false) and observations.get("shake", false)
		and observations.get("cap", false) and peak._bottle_state() == "examined"
		and stow_button.visible and complete_observation_layout_ok,
		"mouse and keyboard input reach observation Controls; all three observations persist before stow")
	peak.apply_accessibility_preferences(original_text_scale, original_high_contrast)
	await _wait_frames(2)
	var stow_clicked := await _click_control_with_mouse(stow_button)
	_check(peak._bottle_state() == "stowed"
		and stow_clicked
		and peak._target_is_ready("opening_ch10_return_room")
		and peak._route_is_open("return_to_valley")
		and not peak._target_is_ready("opening_ch10_bottle")
		and player.inventory != null and _inventory_snapshot(player.inventory.items) == inventory_before,
		"stow advances once, retires the pickup target, and opens the return route")
	peak.call("_take_bottle")
	_check(peak._bottle_state() == "stowed" and campaign.get("opening_ch10_observations") == observations,
		"replaying the pickup callback after stow creates no second item or state change")
	var reached_return_x := await _walk_axis_to(player, Vector2(164.0, 405.0), "x")
	var reached_return_y := await _walk_axis_to(player, Vector2(164.0, 480.0), "y")
	var returned := reached_return_x and reached_return_y \
		and peak.interact_target("opening_ch10_return_room")
	var room: FRMOpeningBottleReturnRoom
	if returned:
		var room_level := await _wait_for_level_scene(BOTTLE_ROOM_SCENE, 20000)
		room = room_level as FRMOpeningBottleReturnRoom
	_check(room != null and room.get_script() == BOTTLE_ROOM_SCRIPT
		and room.map_id == "frm_map_shenshou_valley",
		"the player walks back through the authored transfer into the dedicated room scene")
	if room == null:
		_finish_bottle_workflow(process_writer, previous_save_path, previous_debug_input)
		return
	ready = await _wait_for_campaign_initialization(room)
	player = Globals.get_player(1) as PlayerEntity
	campaign = room.get_node_or_null("FRMCampaignState") as FRMCampaignState
	var room_x := await _walk_axis_to(player, Vector2(493.0, 412.0), "x")
	var room_y := await _walk_axis_to(player, Vector2(493.0, 350.0), "y")
	var room_interacted := ready and room_x and room_y \
		and room.interact_target("opening_ch10_treat_foot_and_close")
	_check(room_interacted and room._bottle_state() == "stowed",
		"the return room accepts the stowed Explore state and exposes the foot-treatment action")
	var room_panel := room.get("_panel") as PanelContainer
	var room_title := room.get("_title") as Label
	var room_copy := room.get("_copy") as Label
	var treatment_button := room.get("_treat_button") as Button
	var save_button := room.get("_save_button") as Button
	var room_close_button := room.get("_close_button") as Button
	var room_viewport_rect := get_viewport().get_visible_rect()
	room.apply_accessibility_preferences(1.4, true)
	await _wait_frames(3)
	var room_panel_controls: Array[Control] = [room_title, room_copy, treatment_button, room_close_button]
	print("OPENING_BOTTLE_PANEL_LAYOUT mode=return-room viewport=", room_viewport_rect,
		" panel=", room_panel.get_global_rect() if room_panel != null else Rect2(),
		" title=", room_title.get_global_rect() if room_title != null else Rect2(),
		" copy=", room_copy.get_global_rect() if room_copy != null else Rect2(),
		" treat=", treatment_button.get_global_rect() if treatment_button != null else Rect2(),
		" close=", room_close_button.get_global_rect() if room_close_button != null else Rect2())
	_check(room_viewport_rect.size == Vector2(640.0, 360.0)
		and _panel_layout_is_readable(room_panel, room_panel_controls, room_viewport_rect)
		and room_title != null and room_title.visible and room_copy != null and room_copy.visible
		and treatment_button != null and treatment_button.visible
		and treatment_button.get_theme_font_size("font_size") == 22
		and treatment_button.get_theme_color("font_color") == Color("fffdf3"),
		"140-percent high-contrast return-room panel and treatment controls fit native 640x360")
	if not room_interacted:
		_finish_bottle_workflow(process_writer, previous_save_path, previous_debug_input)
		return
	var player_xp_before_closure: int = int(player.get_data().experience)
	var player_inventory_before_closure: Array[Dictionary] = _inventory_snapshot(player.inventory.items) if player.inventory != null else []
	var legacy_bottle_flag_was_set := campaign.has_flag("frm_bottle_sealed")
	var old_save_bytes := FileAccess.get_file_as_bytes(save_path) if FileAccess.file_exists(save_path) else PackedByteArray()
	room.call("_save_and_close_module")
	_check(room._bottle_state() == "stowed" and FileAccess.get_file_as_bytes(save_path) == old_save_bytes,
		"module closure cannot bypass the required in-room treatment or change the existing Save")
	var treatment_clicked := await _click_control_with_mouse(treatment_button)
	await _wait_frames(3)
	room_panel_controls = [room_title, room_copy, save_button, room_close_button]
	_check(treatment_clicked and bool(room.get("_treatment_done")) and save_button != null and save_button.visible
		and _panel_layout_is_readable(room_panel, room_panel_controls, room_viewport_rect)
		and room._bottle_state() == "stowed",
		"foot treatment reveals a visible in-bounds Save action before final closure")
	room.apply_accessibility_preferences(original_text_scale, original_high_contrast)
	await _wait_frames(2)
	var state_before_failure := campaign.opening_ch10_bottle_state
	var revision_before_failure := campaign.revision
	var owner_before_failure := owner.duplicate(true) as SaveFileManager
	var failure_save_path := "user://gv001-bottle-write-failure-%d/missing/save.tres" % Time.get_ticks_usec()
	var save_signal_count := [0]
	var save_signal_callable: Callable = func() -> void: save_signal_count[0] += 1
	DataManager.game_saved.connect(save_signal_callable)
	SaveFileManager.test_save_file_path = failure_save_path
	var failure_override_active := SaveFileManager.get_save_file_path() == failure_save_path
	var failure_parent_missing := not DirAccess.dir_exists_absolute(
		ProjectSettings.globalize_path(failure_save_path.get_base_dir()))
	var save_retry_clicked := await _click_control_with_mouse(save_button)
	var owner_after_failure := DataManager.get_file_data() as SaveFileManager
	var rollback_ok := _save_manager_snapshot_matches(owner_after_failure, owner_before_failure)
	SaveFileManager.test_save_file_path = SAVE_PATH
	_check(room._bottle_state() == state_before_failure and state_before_failure == "stowed"
		and campaign.revision == revision_before_failure and rollback_ok
		and save_retry_clicked
		and failure_override_active and failure_parent_missing
		and FileAccess.get_file_as_bytes(save_path) == old_save_bytes
		and not FileAccess.file_exists(failure_save_path)
		and save_signal_count[0] == 0 and Globals.get_current_level() == room
		and str(room.get("_copy").text).contains("存档失败")
		and not str(room.get("_copy").text).contains("已写入"),
		"missing-directory Save failure restores CampaignState/revision and DataManager memory, preserves old bytes, and shows no success")
	var saved_count := save_signal_count
	var save_clicked := await _click_control_with_mouse(save_button)
	var saved := await _wait_for(func() -> bool: return saved_count[0] == 1, 20000)
	var returned_to_title := await _wait_for(func() -> bool:
		return get_tree().root.get_node_or_null("StartScreen") is StartScreen, 15000)
	var persisted := SaveFileManager.load_save_file() as SaveFileManager
	var persisted_campaign: Dictionary = persisted.nodes_data.get("/root/Level/FRMCampaignState", {}) if persisted != null else {}
	_check(save_clicked and saved and returned_to_title and persisted != null and persisted.game_data != null
		and persisted.game_data.level == BOTTLE_ROOM_SCENE
		and persisted_campaign.get("opening_ch10_bottle_state", "") == "closed"
		and persisted_campaign.get("opening_ch10_observations", {}) == observations,
		"only successful native Save closes CH10 and persists the scene plus bounded bottle state")
	_check(persisted != null and NPSOutcomeLedger.new(persisted).committed_event_count("frm_event_first_layer_recovery") == 1
		and not persisted.nps_activations.has("frm_event_mysterious_bottle_sealed")
		and not legacy_bottle_flag_was_set,
		"the bottle route adds no Canon receipt and does not reuse legacy sealed-bottle flags")
	var persisted_player: DataPlayer = persisted.player_data.get(1) as DataPlayer if persisted != null else null
	_check(persisted_player != null and persisted_player.experience == player_xp_before_closure
		and _inventory_snapshot(persisted_player.inventory) == player_inventory_before_closure,
		"native closure preserves the Player inventory and grants no XP or duplicate bottle reward")
	_check(persisted != null and persisted.nps_activations == owner.nps_activations
		and persisted.nps_activations.size() == owner.nps_activations.size()
		and not persisted.nps_activations.has("frm_event_mysterious_bottle_sealed"),
		"the bottle module writes no additional Host outcome or hidden activation")
	var title_after := get_tree().root.get_node_or_null("StartScreen") as StartScreen if returned_to_title else null
	if returned_to_title:
		_check(title_after != null and title_after.continue_button.visible
			and not title_after.continue_button.disabled,
			"successful module closure enables normal Continue from the saved room")
	if process_writer:
		if DataManager.game_saved.is_connected(save_signal_callable):
			DataManager.game_saved.disconnect(save_signal_callable)
		_finish_bottle_process("writer", previous_save_path, previous_debug_input)
		return
	if title_after != null:
		var transition_settled := await _wait_for(func() -> bool:
			return not SceneManager._loading_in_progress, 20000)
		_check(transition_settled, "the title transition settles before Continue is invoked")
		if transition_settled:
			var continued: Dictionary = await _invoke_title_callback(title_after, "_on_continue_button_up")
			var resumed := continued.get("scene") as FRMOpeningBottleReturnRoom
			var resume_ready := await _wait_for_campaign_initialization(resumed) if resumed != null else false
			_check(resume_ready and resumed != null and resumed.scene_file_path == BOTTLE_ROOM_SCENE
				and resumed.get_script() == BOTTLE_ROOM_SCRIPT
				and resumed._bottle_state() == "closed"
				and resumed._observations_complete(),
				"normal Continue restores the completed room and all three observations")
	if DataManager.game_saved.is_connected(save_signal_callable):
		DataManager.game_saved.disconnect(save_signal_callable)
	_finish(previous_save_path, previous_debug_input)


func _run_bottle_process_reader() -> void:
	var previous_save_path := _original_save_path
	var previous_debug_input := _original_debug_input
	var save_path := SaveFileManager.get_save_file_path()
	_check(save_path == SAVE_PATH and FileAccess.file_exists(save_path),
		"fresh reader process sees the writer's isolated bottle save without clearing it")
	var save_bytes_before := FileAccess.get_file_as_bytes(save_path) if FileAccess.file_exists(save_path) else PackedByteArray()
	var persisted := SaveFileManager.load_save_file() as SaveFileManager
	var saved_campaign: Dictionary = persisted.nodes_data.get("/root/Level/FRMCampaignState", {}) if persisted != null else {}
	var observations: Dictionary = saved_campaign.get("opening_ch10_observations", {})
	var saved_ledger := NPSOutcomeLedger.new(persisted) if persisted != null else null
	var saved_player: DataPlayer = persisted.player_data.get(1) as DataPlayer if persisted != null else null
	var saved_xp := saved_player.experience if saved_player != null else -1
	var saved_inventory := _inventory_snapshot(saved_player.inventory) if saved_player != null else []
	var saved_activations: Dictionary = persisted.nps_activations.duplicate(true) if persisted != null else {}
	var saved_flags_value: Variant = saved_campaign.get("flags", {})
	var saved_flags: Dictionary = saved_flags_value.duplicate(true) if saved_flags_value is Dictionary else {}
	var known_future_bottle_flags_clear := true
	for forbidden_flag in ["frm_bottle_sealed_examined", "frm_bottle_green_drop_seen", "frm_four_years_later", "frm_green_bottle_found", "frm_chapter_two_complete"]:
		if bool(saved_flags.get(forbidden_flag, false)):
			known_future_bottle_flags_clear = false
	_check(persisted != null and persisted.game_data != null and saved_player != null
		and persisted.game_data.level == BOTTLE_ROOM_SCENE
		and saved_campaign.get("opening_ch10_bottle_state", "") == "closed"
		and observations.get("inspect", false) and observations.get("shake", false) and observations.get("cap", false)
		and observations.size() == 3 and known_future_bottle_flags_clear
		and int(saved_campaign.get("bottle_nights_observed", -1)) == 0
		and saved_ledger != null and saved_ledger.committed_event_count("frm_event_first_layer_recovery") == 1
		and not saved_activations.has("frm_event_mysterious_bottle_sealed")
		and save_bytes_before.size() > 0,
		"fresh reader loads the closed room, three observations, one prior CH9 receipt, no future bottle state, and the untouched writer file")
	if persisted == null or persisted.game_data == null or saved_player == null or saved_ledger == null:
		_finish_bottle_process("read", previous_save_path, previous_debug_input)
		return
	var title := await _open_start_screen()
	_check(title != null and title.continue_button.visible and not title.continue_button.disabled,
		"fresh reader opens the production title and enables Continue from the saved room")
	if title == null:
		_finish_bottle_process("read", previous_save_path, previous_debug_input)
		return
	var transition: Dictionary = await _invoke_title_callback(title, "_on_continue_button_up")
	var room := transition.get("scene") as FRMOpeningBottleReturnRoom
	_check(room != null and room.scene_file_path == BOTTLE_ROOM_SCENE
		and room.get_script() == BOTTLE_ROOM_SCRIPT,
		"normal production Continue enters the saved CH10 return-room scene")
	if room == null:
		_finish_bottle_process("read", previous_save_path, previous_debug_input)
		return
	var room_ready := await _wait_for_campaign_initialization(room)
	var player := Globals.get_player(1) as PlayerEntity
	var campaign := room.get_node_or_null("FRMCampaignState") as FRMCampaignState
	var player_ui := room.get_node_or_null("FRMPlayerRpgUi") as CanvasLayer
	var room_panel := room.get("_panel") as Control
	var live_owner := DataManager.get_file_data() as SaveFileManager
	var live_ledger := NPSOutcomeLedger.new(live_owner) if live_owner != null else null
	_check(room_ready and room._campaign_world_initialized and campaign != null and player != null
		and player.is_inside_tree() and player_ui != null and live_owner != null and live_ledger != null
		and room._bottle_state() == "closed" and room._observations_complete()
		and campaign.get("opening_ch10_observations") == observations
		and player.inventory != null and player.input_enabled and not get_tree().paused
		and not bool(room.get("_panel_open")) and room_panel != null and not room_panel.visible
		and player.get_data().experience == saved_xp
		and _inventory_snapshot(player.inventory.items) == saved_inventory
		and live_owner.nps_activations == saved_activations
		and live_ledger.committed_event_count("frm_event_first_layer_recovery") == 1
		and not live_owner.nps_activations.has("frm_event_mysterious_bottle_sealed")
		and campaign.get("flags") == saved_flags
		and campaign.get("bottle_nights_observed") == 0,
		"Continue restores closed local state, normal controls and UI, without reward, extra Canon, or legacy bottle flags")
	await _wait_frames(5)
	_check(FileAccess.get_file_as_bytes(save_path) == save_bytes_before
		and live_owner.nps_activations == saved_activations
		and live_owner.game_data.level == BOTTLE_ROOM_SCENE,
		"fresh Continue leaves the saved file bytes, Host receipt set, and destination unchanged")
	_finish_bottle_process("read", previous_save_path, previous_debug_input)


func _finish_bottle_workflow(process_writer: bool, previous_save_path: String, previous_debug_input: bool) -> void:
	if process_writer:
		_finish_bottle_process("writer", previous_save_path, previous_debug_input)
	else:
		_finish(previous_save_path, previous_debug_input)


func _finish_bottle_process(result_phase: String, previous_save_path: String, previous_debug_input: bool) -> void:
	get_tree().paused = false
	SaveFileManager.test_save_file_path = previous_save_path
	Debugger.set_process_unhandled_key_input(previous_debug_input)
	print("FRM_OPENING_BOTTLE_PROCESS_RESULT phase=%s passed=%d failed=%d evidence=%s" % [result_phase, checks - failures.size(), failures.size(), _evidence_scope()])
	get_tree().quit(0 if failures.is_empty() else 2)


func _verify_hanli_art_trial(level: FRMWorldLevel, player: PlayerEntity) -> void:
	var trial := level.get_node_or_null("OpeningTrainingHanliArtTrial")
	_check(trial != null and trial.get_script() == HANLI_ART_TRIAL_SCRIPT,
		"training Level mounts its own provisional character-art consumer")
	if trial == null or trial.get_script() != HANLI_ART_TRIAL_SCRIPT or player == null:
		return
	var setup_complete := await _wait_for(func() -> bool:
		return bool(trial.call("is_trial_setup_complete"))
	, 8000)
	_check(setup_complete,
		"the character-art consumer completes its Player handoff after the Level Transfer")
	if not setup_complete:
		return
	var candidate_enabled := OS.is_debug_build() and OS.get_environment(HANLI_ART_TRIAL_ENV) == "1"
	var active := bool(trial.call("is_trial_active"))
	if candidate_enabled:
		_check(active,
			"the authorized debug run installs the validated early-youth static candidate")
	else:
		_check(not active and str(trial.call("get_trial_status")) == "disabled",
			"without the debug trial flag, the shared Player appearance remains the normal fallback")
	if not active:
		var fallback_sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		_check(fallback_sprite != null and fallback_sprite.visible
			and player.get_node_or_null("OpeningTrainingHanLiStaticArt") == null,
			"fallback leaves the shared Player sprite visible and adds no candidate overlay")
		return

	var base_sprite := trial.call("get_base_sprite") as AnimatedSprite2D
	var art_sprite := trial.call("get_art_sprite") as AnimatedSprite2D
	var frames := ResourceLoader.load(HANLI_ART_FRAMES_PATH) as SpriteFrames
	_check(FileAccess.file_exists(HANLI_ART_IMAGE_PATH)
		and FileAccess.get_sha256(HANLI_ART_IMAGE_PATH).to_lower() == HANLI_ART_EXPECTED_SHA256,
		"the candidate PNG bytes match the provenance SHA before visual consumption")
	var four_static_directions := frames != null
	for animation_name: String in ["idle-down", "idle-left", "idle-right", "idle-up"]:
		if frames == null or not frames.has_animation(animation_name) \
			or frames.get_frame_count(animation_name) != 1:
			four_static_directions = false
			continue
		var atlas := frames.get_frame_texture(animation_name, 0) as AtlasTexture
		four_static_directions = four_static_directions and atlas != null \
			and atlas.region.size == Vector2(320.0, 960.0)
	_check(four_static_directions,
		"the reused candidate provides only four one-frame directional views, not a walk cycle")
	_check(base_sprite != null and base_sprite == player.get_node_or_null("AnimatedSprite2D")
		and not base_sprite.visible and art_sprite != null and art_sprite.visible
		and art_sprite.get_parent() == player and art_sprite.sprite_frames == frames
		and not art_sprite.is_playing() and art_sprite.frame == 0,
		"the Level-owned Player uses a stopped local overlay while its shared sprite resource stays intact")
	if base_sprite == null or art_sprite == null:
		return
	var initial_facing := player.facing
	var initial_campaign_flags := level.campaign.flags.duplicate(true) if level.campaign != null else {}
	var owner := DataManager.get_file_data() as SaveFileManager
	var initial_activations := owner.nps_activations.duplicate(true) if owner != null else {}
	var initial_test_save_path := SaveFileManager.test_save_file_path
	var direction_cases := [
		{"direction": Vector2.DOWN, "animation": "idle-down", "flip": false},
		{"direction": Vector2.LEFT, "animation": "idle-left", "flip": false},
		{"direction": Vector2.RIGHT, "animation": "idle-right", "flip": true},
		{"direction": Vector2.UP, "animation": "idle-up", "flip": false}
	]
	for direction_case: Dictionary in direction_cases:
		player.facing = direction_case.direction
		_check(art_sprite.animation == direction_case.animation
			and art_sprite.flip_h == direction_case.flip and art_sprite.frame == 0
			and not art_sprite.is_playing(),
			"static Player art follows facing %s without advancing a fabricated animation" % direction_case.animation)
	player.facing = initial_facing
	_check(level.campaign == null or level.campaign.flags == initial_campaign_flags,
		"changing the presentation view does not mutate campaign flags")
	_check(owner == null or owner.nps_activations == initial_activations,
		"changing the presentation view does not create or alter Host receipts")
	_check(SaveFileManager.test_save_file_path == initial_test_save_path,
		"the character-art consumer leaves the active isolated or normal Save path unchanged")


func _verify_mo_presence(level: FRMOpeningTrainingLevel, expected_location: String,
		expected_chapter: int) -> void:
	var campaign := level.get_node_or_null("FRMCampaignState") as FRMCampaignState
	var owner := DataManager.get_file_data() as SaveFileManager
	var flags_before: Dictionary = campaign.flags.duplicate(true) if campaign != null else {}
	var activations_before: Dictionary = owner.nps_activations.duplicate(true) if owner != null else {}
	var save_path := SaveFileManager.get_save_file_path()
	var save_existed_before := FileAccess.file_exists(save_path)
	var save_before := FileAccess.get_file_as_bytes(save_path) if save_existed_before else PackedByteArray()
	level.call("_sync_npc_presence")
	await _wait_frames(2)
	var actor := level.get_node_or_null("Entities/FRMActiveWorldNPC") as FRMNPCPresenceActor
	_check(actor != null and actor.is_present() and actor.is_visible_in_tree()
		and actor.character_id == &"frm_char_mo_dafu"
		and actor.map_id == &"frm_map_shenshou_valley"
		and String(actor.location_id) == expected_location
		and actor.source_chapter_number == expected_chapter
		and actor.is_within_interaction_range(),
		"the existing Mo actor is visible at the current %s CH%d point" % [expected_location, expected_chapter])
	var active_actors := 0
	for node: Node in get_tree().get_nodes_in_group("frm_world_npc"):
		if node is FRMNPCPresenceActor and level.is_ancestor_of(node) \
			and (node as FRMNPCPresenceActor).is_present():
			active_actors += 1
	_check(active_actors == 1,
		"one existing NPC actor owns the in-world Mo presentation and dialogue route")
	if actor != null and actor.is_present():
		var sheet := actor.get("_npc_sheet") as Texture2D
		var displayed_image := sheet.get_image() if sheet != null else null
		var source_image := Image.new()
		var source_load := source_image.load(MO_ART_IMAGE_PATH)
		var exact_source_available := FileAccess.file_exists(MO_ART_IMAGE_PATH) \
			and FileAccess.get_sha256(MO_ART_IMAGE_PATH).to_lower() == MO_ART_EXPECTED_SHA256 \
			and source_load == OK and source_image.get_size() == Vector2i(80, 200)
		var display_uses_exact_source := exact_source_available and displayed_image != null \
			and displayed_image.get_size() == Vector2i(80, 200) \
			and displayed_image.get_data() == source_image.get_data()
		if OS.get_environment(MO_ART_TRIAL_ENV) == "1":
			_check(exact_source_available and display_uses_exact_source,
				"the explicit WEB01 trial flag selects the exact validated private Mo atlas bytes")
		else:
			_check(not display_uses_exact_source,
				"without the explicit WEB01 trial flag, Mo keeps the established fallback atlas")
	var unchanged := campaign == null or campaign.flags == flags_before
	unchanged = unchanged and (owner == null or owner.nps_activations == activations_before)
	unchanged = unchanged and FileAccess.file_exists(save_path) == save_existed_before
	if save_existed_before:
		unchanged = unchanged and FileAccess.get_file_as_bytes(save_path) == save_before
	_check(unchanged,
		"syncing or displaying Mo changes no campaign flags, Host receipts, or Save bytes")
	var nearby_target := level._nearest_character_target()
	_check(not nearby_target.is_empty() and str(nearby_target.get("id", "")) == expected_location
		and actor != null and actor.is_within_interaction_range(),
		"the existing nearby Mo lookup still selects the current in-range source route")
	if expected_location == "mo_intro":
		await _capture_native_frame("01b-mo-intro-near.png")
	if nearby_target.get("id", "") == expected_location and actor != null:
		var q_accepted := level.talk_to_nearest_character()
		await _wait_frames(2)
		var dialogue := actor.active_dialogue_balloon
		_check(q_accepted and is_instance_valid(dialogue) and dialogue.is_inside_tree()
			and actor.interaction_session != null
			and actor.interaction_session.current_chapter == expected_chapter,
			"nearby Q opens the existing Mo dialogue at the expected CH%d source point" % expected_chapter)
		if is_instance_valid(dialogue):
			dialogue.queue_free()
		await _wait_frames(2)


func _verify_distant_mo_presence(level: FRMOpeningTrainingLevel, player: PlayerEntity) -> void:
	var campaign := level.get_node_or_null("FRMCampaignState") as FRMCampaignState
	var owner := DataManager.get_file_data() as SaveFileManager
	var flags_before: Dictionary = campaign.flags.duplicate(true) if campaign != null else {}
	var activations_before: Dictionary = owner.nps_activations.duplicate(true) if owner != null else {}
	var save_path := SaveFileManager.get_save_file_path()
	var save_existed_before := FileAccess.file_exists(save_path)
	var save_before := FileAccess.get_file_as_bytes(save_path) if save_existed_before else PackedByteArray()
	level.call("_sync_npc_presence")
	await _wait_frames(2)
	var actor := level.get_node_or_null("Entities/FRMActiveWorldNPC") as FRMNPCPresenceActor
	var target := level._target_by_id("mo_intro")
	var compact_prompt := actor.get_node_or_null("OpeningTrainingCompactNpcPrompt") as PanelContainer if actor != null else null
	_check(actor != null and actor.is_present() and actor.is_visible_in_tree()
		and actor.location_id == &"mo_intro" and actor.source_chapter_number == 5
		and not target.is_empty()
		and player.global_position.distance_to(actor.global_position) > actor.interaction_radius
		and not actor.is_within_interaction_range()
		and (compact_prompt == null or not compact_prompt.visible),
		"the active CH5 Mo actor stays visible at his objective location before Han comes within Q range")
	var q_accepted := level.talk_to_nearest_character()
	var e_accepted := level.interact_target("mo_intro")
	_check(not q_accepted and not e_accepted and level.get_mo_agent_context().is_empty()
		and (actor == null or not is_instance_valid(actor.active_dialogue_balloon)
			or not actor.active_dialogue_balloon.is_inside_tree()),
		"distant Q, E, and the optional character context stay unavailable until real proximity")
	var unchanged := campaign == null or campaign.flags == flags_before
	unchanged = unchanged and (owner == null or owner.nps_activations == activations_before)
	unchanged = unchanged and FileAccess.file_exists(save_path) == save_existed_before
	if save_existed_before:
		unchanged = unchanged and FileAccess.get_file_as_bytes(save_path) == save_before
	_check(unchanged,
		"distant Q/E attempts change no campaign flags, Host receipts, or Save bytes")
	var legacy_name := actor.get_node_or_null("Nameplate") as Control if actor != null else null
	var legacy_name_plate := actor.get_node_or_null("NameplatePlate") as Control if actor != null else null
	var legacy_action_plate := actor.get_node_or_null("ActionHintPlate") as Control if actor != null else null
	var focus_cue := level.get_node_or_null("FRMInteractionFocusCue")
	_check(legacy_name != null and not legacy_name.visible
		and legacy_name_plate != null and not legacy_name_plate.visible
		and legacy_action_plate != null and not legacy_action_plate.visible
		and focus_cue != null
		and not (focus_cue.get_node_or_null("PointerDiamondFill") as CanvasItem).visible,
		"the distant character uses one clear in-world actor without duplicate overhead labels or diamond marker")


func _cleanup_hanli_art_trial(level: FRMWorldLevel, player: PlayerEntity) -> void:
	if level == null or player == null:
		return
	var trial := level.get_node_or_null("OpeningTrainingHanliArtTrial")
	if trial == null:
		return
	var base_sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	var was_active := bool(trial.call("is_trial_active"))
	var expected_visibility := bool(trial.call("get_original_base_sprite_visibility")) if was_active else (base_sprite.visible if base_sprite != null else false)
	trial.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	var art_node := player.get_node_or_null("OpeningTrainingHanLiStaticArt")
	_check(art_node == null and base_sprite != null
		and base_sprite.visible == expected_visibility,
		"removing the local presentation consumer clears its overlay without leaving the shared Player hidden")


func _commit_approved_story_event(owner: SaveFileManager, event_id: String) -> bool:
	var definition := NPSApprovedEventCatalog.get_definition(event_id)
	if definition.is_empty() or definition.outcome_type != "story_flag":
		return false
	var ledger := NPSOutcomeLedger.new(owner)
	var begun := ledger.begin_activation(event_id, event_id, definition.skip_policy,
		definition.allowed_effects, definition.mandatory, definition.business_plan)
	var committed: bool = begun.get("ok", false) \
		and ledger.resolve_activation(event_id, "complete").get("code", "") == "committed"
	if committed and event_id == "frm_event_qixuan_admission_trial" and owner.game_data != null:
		# The admission is a synthetic prior-state fixture only. The two CH8/9
		# events below still run through the real Level → bridge → NPS → Host path.
		owner.game_data.quest_state["frm.story.qixuan_named_disciple.placed"] = {
			"status": "completed", "activation_id": event_id
		}
	return committed


func _verify_visible_accessibility(level: FRMWorldLevel, subset: Node) -> void:
	var goal := level.find_child("OpeningTrainingObjective", true, false) as Label
	var body := subset.get("_copy") as Label
	var card := subset.get("_panel") as Control
	level.apply_accessibility_preferences(1.0, false)
	var goal_base := goal.get_theme_font_size("font_size")
	var body_base := body.get_theme_font_size("font_size")
	var original_color := goal.get_theme_color("font_color")
	level.apply_accessibility_preferences(1.4, true)
	level.apply_accessibility_preferences(1.4, true)
	await _wait_frames(4)
	_check(goal.get_theme_font_size("font_size") == roundi(goal_base * 1.4)
		and body.get_theme_font_size("font_size") == roundi(body_base * 1.4),
		"140 percent settings resize the visible goal and practice text without compounding")
	_check(goal.get_theme_color("font_color") == Color("fffdf3"),
		"high contrast reaches the visible training goal")
	var card_rect := card.get_global_rect()
	_check(card_rect.position.y >= 0.0 and card_rect.end.y <= get_viewport().get_visible_rect().size.y,
		"the expanded practice card stays within the viewport")
	level.apply_accessibility_preferences(1.0, false)
	await _wait_frames(2)
	_check(goal.get_theme_font_size("font_size") == goal_base
		and body.get_theme_font_size("font_size") == body_base
		and goal.get_theme_color("font_color") == original_color,
		"returning to normal settings restores original fonts and colors")


func _finish_story_event(level: FRMWorldLevel, conductor: NPSConductor,
		event_id: String, story_flag: String, timeout_msec: int = 15000) -> bool:
	var started := await _wait_for(func() -> bool: return conductor.active and conductor.event_id == event_id, timeout_msec)
	if not started:
		return false
	conductor.skip_all()
	var committed_predicate: Callable = func() -> bool:
		return (
			not conductor.active and level._host_story_event_committed(event_id, story_flag)
			and NPSOutcomeLedger.new(DataManager.get_file_data()).committed_event_count(event_id) == 1
		)
	return await _wait_for(committed_predicate, timeout_msec)


func _replay_from_journal(level: FRMWorldLevel, event_id: String, button: Button) -> bool:
	var conductor := level.get_node_or_null("NPSConductor") as NPSConductor
	if conductor == null or button.disabled:
		return false
	var resolutions: Array[Dictionary] = []
	conductor.host_resolution.connect(func(result: Dictionary) -> void: resolutions.append(result.duplicate(true)), CONNECT_ONE_SHOT)
	button.pressed.emit()
	var started := await _wait_for(func() -> bool: return conductor.active and conductor.event_id == event_id, 12000)
	if not started:
		return false
	conductor.skip_all()
	var finished := await _wait_for(func() -> bool: return not conductor.active and not resolutions.is_empty(), 12000)
	return finished and resolutions.back().get("code", "") == "readonly_replay"


func _finish_process_phase(cleanup_save: bool) -> void:
	get_tree().paused = false
	SaveFileManager.test_save_file_path = _original_save_path
	Debugger.set_process_unhandled_key_input(_original_debug_input)
	if cleanup_save and FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	print("FRM_OPENING_TRAINING_PROCESS_RESULT phase=%s passed=%d failed=%d evidence=synthetic-headless" % [_phase, checks - failures.size(), failures.size()])
	get_tree().quit(0 if failures.is_empty() else 2)


func _open_start_screen() -> StartScreen:
	var title_scene := load("res://scenes/menus/start_screen.tscn") as PackedScene
	if title_scene == null:
		return null
	var title := title_scene.instantiate() as StartScreen
	if title == null:
		return null
	get_tree().root.add_child(title)
	await get_tree().process_frame
	return title


func _invoke_title_callback(title: StartScreen, method: String) -> Dictionary:
	var scene_manager: Node = get_tree().root.get_node_or_null("SceneManager")
	if scene_manager == null or title == null or not title.has_method(method):
		return {"scene": null, "timed_out": false}
	var loaded: Array[Node] = []
	var load_callable: Callable = func(scene: Node) -> void: loaded.append(scene)
	scene_manager.connect("load_complete", load_callable, CONNECT_ONE_SHOT)
	title.call(method)
	var completed := await _wait_for(func() -> bool: return not loaded.is_empty(), 20000)
	return {"scene": loaded.back() if not loaded.is_empty() else null, "timed_out": not completed}


func _wait_for(predicate: Callable, timeout_msec: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_msec
	while Time.get_ticks_msec() < deadline:
		if bool(predicate.call()):
			return true
		await get_tree().process_frame
	return bool(predicate.call())


func _wait_for_campaign_initialization(level: FRMWorldLevel) -> bool:
	if level == null:
		return false
	if bool(level.get("_campaign_world_initialized")):
		return true
	var emitted := [false]
	var initialized_callable: Callable = func() -> void: emitted[0] = true
	level.connect("campaign_world_initialized", initialized_callable, CONNECT_ONE_SHOT)
	return await _wait_for(func() -> bool:
		return emitted[0] or bool(level.get("_campaign_world_initialized")), 20000)


func _player_owned_by_level(level: Node) -> PlayerEntity:
	if not is_instance_valid(level):
		return null
	var entities := level.get_node_or_null("Entities")
	if entities == null:
		return null
	for child: Node in entities.get_children():
		if child is PlayerEntity and (child as PlayerEntity).player_id == 1 \
			and child.is_inside_tree():
			return child as PlayerEntity
	return null


func _wait_for_level_scene(scene_path: String, timeout_msec: int) -> FRMWorldLevel:
	var deadline := Time.get_ticks_msec() + timeout_msec
	while Time.get_ticks_msec() < deadline:
		var current := Globals.get_current_level() as FRMWorldLevel
		if current != null and current.scene_file_path == scene_path:
			await _wait_frames(3)
			return current
		await get_tree().process_frame
	return null


func _evidence_scope() -> String:
	if DisplayServer.get_name().to_lower() == "headless":
		return "technical-headless-not-GUI"
	if not OS.get_environment(CAPTURE_ENV).strip_edges().is_empty():
		return "native-runner-capture-not-natural-player-GUI"
	return "native-runner-not-natural-player-GUI"


func _inventory_snapshot(items: Array) -> Array[Dictionary]:
	var snapshot: Array[Dictionary] = []
	for value: Variant in items:
		if value is ContentItem:
			var content := value as ContentItem
			var item := content.item as DataItem
			snapshot.append({
				"resource_path": item.resource_path if item != null else "",
				"resource_name": item.resource_name if item != null else "",
				"quantity": content.quantity
			})
	return snapshot


func _save_manager_snapshot_matches(actual: SaveFileManager, expected: SaveFileManager) -> bool:
	if actual == null or expected == null or actual.game_data == null or expected.game_data == null:
		return false
	if actual.game_data.level != expected.game_data.level \
		or actual.game_data.quest_state != expected.game_data.quest_state \
		or actual.nodes_data != expected.nodes_data \
		or actual.nps_activations != expected.nps_activations \
		or actual.nps_presentations != expected.nps_presentations \
		or actual.player_data.size() != expected.player_data.size():
		return false
	for player_id: int in expected.player_data:
		if not actual.player_data.has(player_id) \
			or not _data_player_snapshot_matches(actual.player_data[player_id], expected.player_data[player_id]):
			return false
	return true


func _data_player_snapshot_matches(actual: DataPlayer, expected: DataPlayer) -> bool:
	if actual == null or expected == null:
		return actual == expected
	return actual.position == expected.position \
		and actual.facing == expected.facing \
		and actual.hp == expected.hp \
		and actual.max_hp == expected.max_hp \
		and _inventory_snapshot(actual.inventory) == _inventory_snapshot(expected.inventory) \
		and actual.equipped == expected.equipped \
		and actual.experience == expected.experience \
		and is_equal_approx(actual.mana, expected.mana) \
		and is_equal_approx(actual.max_mana, expected.max_mana) \
		and is_equal_approx(actual.stamina, expected.stamina) \
		and is_equal_approx(actual.max_stamina, expected.max_stamina)

func _finish(previous_save_path: String, previous_debug_input: bool) -> void:
	SaveFileManager.test_save_file_path = previous_save_path
	Debugger.set_process_unhandled_key_input(previous_debug_input)
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	print("FRM_OPENING_TRAINING_LEVEL_RESULT passed=%d failed=%d evidence=%s" % [checks - failures.size(), failures.size(), _evidence_scope()])
	get_tree().quit(1 if not failures.is_empty() else 0)
