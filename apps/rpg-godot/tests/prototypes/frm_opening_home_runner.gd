extends Node

const AUDIO_EXIT_QUIESCENCE = preload("res://tests/support/audio_exit_quiescence.gd")
## Focused normal-Level integration check for the CH0001 home-yard consumer.
## This checks one map slice, not completion or product acceptance of CH0001–CH0009.

const SAVE_PATH := "user://frm-opening-home-normal-level-runner.tres"
const HOME_SCENE := "res://scenes/levels/frm_opening_home.tscn"
const TOWN_SCENE := "res://scenes/levels/frm_opening_town.tscn"
const TOWN_ARRIVAL := "QingniuFromVillage"
const TITLE_SCENE := "res://scenes/menus/start_screen.tscn"
const EVENT_ID := "frm_event_departure_from_home"
const STORY_FLAG := "frm.story.departure.completed"
const ART_LOADER := preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")
const WALK_FRAMES_RESOURCE := "res://resources/art_trials/hanli-age10-walk-back-candidate-a-ART-PROVISIONAL.tres"
const WALK_ANIMATION: StringName = &"walk_back"
const WALK_FRAME_COUNT := 4
const WALK_FRAME_SIZE := Vector2i(318, 699)
const CAPTURE_ENV := "FRM_OPENING_HOME_LEVEL_CAPTURE_DIR"
const MOVE_ACTIONS: Array[StringName] = [&"move_up", &"move_down", &"move_left", &"move_right"]

var checks := 0
var failures: Array[String] = []
var _phase := "single"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_phase = _requested_phase()
	print("FRM_OPENING_HOME_LEVEL_PHASE phase=%s" % _phase)
	if _phase == "manual":
		_open_manual_title.call_deferred()
	elif _phase == "reader":
		_run_reader.call_deferred()
	else:
		_run.call_deferred()


func _open_manual_title() -> void:
	# Use the same production title with a separate durable slot for OS keyboard
	# play. This mode injects no actions, advances no story and makes no PASS claim.
	if not OS.is_debug_build() or OS.get_environment("OPENING_ART_TRIAL") != "1":
		get_tree().quit(2)
		return
	SaveFileManager.test_save_file_path = "user://frm-opening-manual-private.tres"
	if not _save_directory_ready(SaveFileManager.test_save_file_path):
		get_tree().quit(2)
		return
	DataManager.reset_file_data()
	await _open_title()
	print("OPENING_MANUAL_READY isolated_save=", ProjectSettings.globalize_path(SaveFileManager.test_save_file_path))


func _requested_phase() -> String:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("phase="):
			return argument.trim_prefix("phase=")
	return "single"


func _check(condition: bool, label: String) -> void:
	checks += 1
	print("PASS " if condition else "FAIL ", label)
	if not condition:
		failures.append(label)


func _wait_frames(count: int = 2) -> void:
	for _frame in range(count):
		await get_tree().process_frame


func _wait_physics(count: int = 2) -> void:
	for _frame in range(count):
		await get_tree().physics_frame


func _release_movement() -> void:
	for action in MOVE_ACTIONS:
		Input.action_release(action)


func _walk_to(player: PlayerEntity, target: Vector2, radius: float, max_frames: int = 720) -> bool:
	var start_position := player.global_position
	var blocked_velocity := Vector2.ZERO
	var blocking_colliders: Array[String] = []
	for _frame in range(max_frames):
		if not is_instance_valid(player) or not player.input_enabled:
			_release_movement()
			return false
		var offset := target - player.global_position
		if offset.length() <= radius:
			_release_movement()
			await _wait_physics()
			return true
		_release_movement()
		if absf(offset.x) > 5.0:
			Input.action_press(&"move_right" if offset.x > 0.0 else &"move_left")
		if absf(offset.y) > 5.0:
			Input.action_press(&"move_down" if offset.y > 0.0 else &"move_up")
		await get_tree().physics_frame
		if player.get_slide_collision_count() > 0:
			blocked_velocity = player.velocity
			blocking_colliders.clear()
			for collision_index in range(player.get_slide_collision_count()):
				var collider: Object = player.get_slide_collision(collision_index).get_collider()
				if collider is Node:
					blocking_colliders.append(str((collider as Node).get_path()))
				else:
					blocking_colliders.append(str(collider))
	_release_movement()
	await _wait_physics()
	var reached := is_instance_valid(player) and player.global_position.distance_to(target) <= radius
	print("FRM_OPENING_HOME_WALK start=%s target=%s final=%s distance=%.1f radius=%.1f reached=%s blocked_velocity=%s colliders=%s" % [
		start_position, target, player.global_position if is_instance_valid(player) else Vector2.INF,
		player.global_position.distance_to(target) if is_instance_valid(player) else INF, radius, reached,
		blocked_velocity, blocking_colliders
	])
	return reached


func _send_key(key: Key) -> void:
	var press := InputEventKey.new()
	press.keycode = key
	press.physical_keycode = key
	press.pressed = true
	Input.parse_input_event(press)
	await _wait_frames(1)
	var release := InputEventKey.new()
	release.keycode = key
	release.physical_keycode = key
	release.pressed = false
	Input.parse_input_event(release)
	await _wait_frames(2)


func _save_directory_ready(path: String) -> bool:
	var directory := ProjectSettings.globalize_path(path.get_base_dir())
	var result := DirAccess.make_dir_recursive_absolute(directory)
	return result == OK or result == ERR_ALREADY_EXISTS


func _new_game_from_title() -> void:
	var packed := load(TITLE_SCENE) as PackedScene
	if packed == null:
		_check(false, "normal StartScreen scene loads")
		return
	var title := packed.instantiate()
	add_child(title)
	await _wait_frames(2)
	_check(title.has_method("_start_new_game"), "normal StartScreen exposes its existing New Game callback")
	title.call("_show_new_game_preview")
	_check(str(title.get("route_teaser").text) == "回家见三叔，听他带来的消息。",
		"opening trial title describes the actual family visit rather than obsolete berry chores")
	await _capture("00-opening-title.png")
	var start_msec: int = Time.get_ticks_msec()
	title.call("_start_new_game")
	await SceneManager.load_complete
	var input_ready := false
	while Time.get_ticks_msec() - start_msec <= 10000:
		var player: PlayerEntity = Globals.get_player(1) as PlayerEntity
		if player != null and player.is_inside_tree() and player.input_enabled and not get_tree().paused:
			input_ready = true
			break
		await get_tree().process_frame
	var elapsed_msec: int = Time.get_ticks_msec() - start_msec
	print("FRM_OPENING_HOME_FIRST_CONTROL elapsed_ms=%d ready=%s evidence=engine-timing-input-ready display_server=%s" % [
		elapsed_msec, input_ready, DisplayServer.get_name()
	])
	_check(input_ready, "New Game reaches an instantiated, input-enabled player with an unpaused tree")
	_check(elapsed_msec <= 6000, "first input-capable PlayerEntity appears within the 6-second technical target")
	await _wait_frames(2)


func _open_title() -> Node:
	var packed := load(TITLE_SCENE) as PackedScene
	if packed == null:
		_check(false, "normal StartScreen scene loads")
		return null
	var title := packed.instantiate()
	add_child(title)
	await _wait_frames(2)
	return title


func _return_to_title_from_current_level(level: FRMWorldLevel) -> Node:
	var root := get_tree().root
	SceneManager.swap_scenes(TITLE_SCENE, root, level, Const.TRANSITION.FADE_TO_WHITE)
	await SceneManager.load_complete
	await _wait_frames(2)
	return root.get_node_or_null("StartScreen")


func _continue_from_title(title: Node) -> void:
	_check(title != null and title.has_method("_on_continue_button_up"), "normal title Continue callback is available")
	if title == null:
		return
	title.call("_on_continue_button_up")
	await SceneManager.load_complete
	await _wait_frames(4)


func _save_through_pause(level: FRMWorldLevel) -> bool:
	var player_ui := level.get_node_or_null("FRMPlayerRpgUi") as CanvasLayer
	if player_ui == null:
		return false
	await _send_key(KEY_ESCAPE)
	var overlay := player_ui.find_child("ModalOverlay", true, false) as Control
	var escape_opened_pause := overlay != null and overlay.visible and get_tree().paused
	_check(escape_opened_pause, "Esc opens the existing pause page while the field footer is collapsed")
	if not escape_opened_pause:
		return false
	var save_button := player_ui.find_child("PausePageSaveButton", true, false) as Button
	if save_button == null:
		player_ui.call("close_page")
		return false
	var saved_events: Array[String] = []
	var saved_callable: Callable = func() -> void: saved_events.append("game_saved")
	DataManager.game_saved.connect(saved_callable, CONNECT_ONE_SHOT)
	save_button.pressed.emit()
	await _wait_frames(2)
	var persisted := SaveFileManager.load_save_file() as SaveFileManager
	var saved := saved_events == ["game_saved"] and persisted != null and persisted.game_data != null
	player_ui.call("close_page")
	await _wait_frames(2)
	return saved and not get_tree().paused


func _capture(filename: String) -> void:
	var capture_dir := OS.get_environment(CAPTURE_ENV)
	if capture_dir.is_empty():
		return
	if DisplayServer.get_name().to_lower() == "headless":
		print("FRM_OPENING_HOME_CAPTURE_SKIPPED headless-renderer file=", filename)
		return
	var path := ProjectSettings.globalize_path(capture_dir)
	var directory_result := DirAccess.make_dir_recursive_absolute(path)
	_check(directory_result == OK or directory_result == ERR_ALREADY_EXISTS, "optional capture directory is available")
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var output_path := path.path_join(filename)
	_check(image != null and not image.is_empty() and image.save_png(output_path) == OK,
		"optional normal-Level frame captured: " + filename)
	print("FRM_OPENING_HOME_LEVEL_CAPTURE ", output_path)


func _verify_upward_walk_art(world: FRMWorldLevel, player: PlayerEntity) -> void:
	var art_root := player.get_node_or_null("OpeningAge10RearCandidate")
	var idle_sprite := art_root.get_node_or_null("InternalRearIdle") as Sprite2D if art_root != null else null
	var walk_sprite := art_root.get_node_or_null("InternalRearWalk") as AnimatedSprite2D if art_root != null else null
	_check(world._player_art_active and idle_sprite != null,
		"the internal age-10 idle art remains the safe baseline for the home trial")
	_check(walk_sprite != null and walk_sprite.sprite_frames != null
		and walk_sprite.sprite_frames.has_animation(WALK_ANIMATION)
		and walk_sprite.sprite_frames.get_frame_count(WALK_ANIMATION) == WALK_FRAME_COUNT,
		"the SHA-checked rear-walk candidate uses its four-frame authored SpriteFrames")
	if walk_sprite == null or idle_sprite == null:
		return
	var source_frames := load(WALK_FRAMES_RESOURCE) as SpriteFrames
	var source_atlas := source_frames.get_frame_texture(WALK_ANIMATION, 0) as AtlasTexture if source_frames != null else null
	_check(walk_sprite.sprite_frames != source_frames and source_atlas != null
		and source_atlas.atlas != null and source_atlas.atlas.resource_path == "res://local/art_trials/20261029-hanli-age10-walk-back-candidate-a-ART-PROVISIONAL.png",
		"the consuming PlayerEntity uses private duplicated frames rebound to verified pixels without mutating the shared SpriteFrames resource")
	var frames_are_aligned := true
	for frame_index in range(WALK_FRAME_COUNT):
		var frame := walk_sprite.sprite_frames.get_frame_texture(WALK_ANIMATION, frame_index) as AtlasTexture
		frames_are_aligned = frames_are_aligned and frame != null and frame.get_size() == Vector2(WALK_FRAME_SIZE)
	_check(frames_are_aligned, "all rear-walk frames retain the shared 318x699 foot-aligned logical canvas")
	var fit: Dictionary = world.map_space.actor_art_fits[&"hanli"]
	var foot_pivot: Vector2 = fit.foot_pivot
	_check(idle_sprite.to_global(foot_pivot).distance_to(player.global_position) < 0.1
		and walk_sprite.to_global(Vector2(WALK_FRAME_SIZE.x * 0.5, WALK_FRAME_SIZE.y)).distance_to(player.global_position) < 0.1,
		"idle art uses the Resource foot pivot and the walk frame keeps the same PlayerEntity ground anchor")
	var missing_texture: Texture2D = ART_LOADER.load_enabled_png(
		"OPENING_ART_TRIAL", "missing-rear-walk-test.png", "missing-test-hash", Vector2i(1024, 1536),
		"user://frm-opening-home-walk-missing-asset-test-20261029"
	)
	_check(missing_texture == null and world._make_verified_rear_walk_frames(missing_texture) == null
		and idle_sprite.visible and not walk_sprite.visible,
		"missing or rejected walk pixels fall back to the rear-idle art without affecting movement")

	var start_position := player.global_position
	Input.action_press(&"move_up")
	await _wait_physics(20)
	await _wait_frames(1)
	var moved_up := player.global_position.y < start_position.y - 3.0 and player.velocity.y < -8.0
	_check(moved_up, "ordinary move-up input produces real upward PlayerEntity motion")
	_check(walk_sprite.visible and walk_sprite.is_playing() and idle_sprite.visible == false,
		"only actual upward-dominant movement swaps from rear idle to the rear-walk loop")
	var starting_frame := walk_sprite.frame
	await _wait_frames(12)
	_check(walk_sprite.frame != starting_frame,
		"upward movement advances the authored walk frames rather than showing a frozen pose")
	await _capture("01a-upward-walk.png")
	Input.action_release(&"move_up")
	for _frame in range(90):
		await get_tree().physics_frame
		if player.velocity.length() <= 5.0:
			break
	# process_frame is emitted before the nodes update their animation state.
	await _wait_frames(2)
	_check(player.velocity.length() <= 5.0 and idle_sprite.visible and not walk_sprite.visible and not walk_sprite.is_playing(),
		"when upward motion actually stops, the looping frames stop and rear idle returns")
	await _capture("01b-upward-idle.png")


func _verify_home_map_space_resource(world: FRMWorldLevel, player: PlayerEntity) -> void:
	var original_space: FRMOpeningMapSpace = world.map_space
	var probe_space := original_space.duplicate(true) as FRMOpeningMapSpace
	var old_firewood_anchor: Vector2 = original_space.anchors[&"firewood"]
	var old_firewood_rect: Rect2 = original_space.collision_rects[&"OpeningHomeFirewood"]
	var old_actor_fit: Dictionary = original_space.actor_art_fits[&"hanli"]
	var old_idle := player.get_node_or_null("OpeningAge10RearCandidate/InternalRearIdle") as Sprite2D
	var old_idle_position := old_idle.position if old_idle != null else Vector2.ZERO
	var changed_firewood_anchor := old_firewood_anchor + Vector2(8, 0)
	var changed_firewood_rect := old_firewood_rect
	changed_firewood_rect.position += Vector2(8, 0)
	probe_space.anchors[&"firewood"] = changed_firewood_anchor
	probe_space.collision_rects[&"OpeningHomeFirewood"] = changed_firewood_rect
	var changed_actor_fit: Dictionary = probe_space.actor_art_fits[&"hanli"]
	changed_actor_fit["foot_pivot"] = Vector2(old_actor_fit.foot_pivot) + Vector2(0, 1)
	probe_space.actor_art_fits[&"hanli"] = changed_actor_fit
	world.map_space = probe_space
	var target_updated: bool = bool(world.call("_set_home_target_position", "gather_firewood", &"firewood"))
	world._build_yard_collision()
	world._restore_player_trial_art()
	await _wait_frames(2)
	world._apply_player_art_trial(player)
	await _wait_frames(1)
	var moved_target := world._target_by_id("gather_firewood")
	var moved_body := world.get_node_or_null("OpeningHomeFirewood") as StaticBody2D
	var moved_idle := player.get_node_or_null("OpeningAge10RearCandidate/InternalRearIdle") as Sprite2D
	_check(target_updated and moved_target.get("position", Vector2.ZERO) == changed_firewood_anchor
		and moved_body != null and moved_body.position == changed_firewood_rect.get_center()
		and moved_idle != null and not is_equal_approx(moved_idle.position.y, old_idle_position.y),
		"editing the local Resource moves its target, physical collision, and live actor foot fit consumers")
	var stale_key_space := original_space.duplicate(true) as FRMOpeningMapSpace
	stale_key_space.collision_rects[&"OpeningHomeTemporaryWall"] = Rect2(850, 450, 16, 12)
	world.map_space = stale_key_space
	world._build_yard_collision()
	var temporary_body := world.get_node_or_null("OpeningHomeTemporaryWall") as StaticBody2D
	var temporary_body_owned := temporary_body != null \
		and temporary_body.is_in_group("frm_opening_home_map_space_collision")
	stale_key_space.collision_rects.erase(&"OpeningHomeTemporaryWall")
	world._build_yard_collision()
	_check(temporary_body_owned and not is_instance_valid(temporary_body)
		and world.get_node_or_null("OpeningHomeTemporaryWall") == null,
		"rebuilding the home collision removes generated bodies whose Resource keys were deleted")
	var invalid_bounds := original_space.duplicate(true) as FRMOpeningMapSpace
	invalid_bounds.world_bounds = Rect2(0, 0, 2048, 576)
	var invalid_z := original_space.duplicate(true) as FRMOpeningMapSpace
	invalid_z.art_surface_z_indices[&"yard_surface"] = 4097
	var invalid_fit := original_space.duplicate(true) as FRMOpeningMapSpace
	var invalid_fit_values: Dictionary = invalid_fit.actor_art_fits[&"hanli"]
	invalid_fit_values["source_size"] = "not a Vector2"
	invalid_fit.actor_art_fits[&"hanli"] = invalid_fit_values
	var misaligned_anchor := original_space.duplicate(true) as FRMOpeningMapSpace
	misaligned_anchor.anchors[&"firewood"] += Vector2(2, 0)
	_check(not world._map_space_is_usable(invalid_bounds)
		and not world._map_space_is_usable(invalid_z)
		and not world._map_space_is_usable(invalid_fit)
		and not world._map_space_is_usable(misaligned_anchor),
		"home rejects unsupported bounds, invalid art z, malformed fit types, and target/collider anchor mismatch")
	var reserved_name_space := original_space.duplicate(true) as FRMOpeningMapSpace
	reserved_name_space.collision_rects[&"FRMCampaignState"] = old_firewood_rect
	world.map_space = reserved_name_space
	var campaign_state := world.get_node_or_null("FRMCampaignState")
	world._build_yard_collision()
	_check(not world._map_space_is_usable(reserved_name_space)
		and campaign_state != null and is_instance_valid(campaign_state)
		and world.get_node_or_null("FRMCampaignState") == campaign_state,
		"invalid home collider names fall back without deleting the campaign save node")
	var mismatched_space := original_space.duplicate(true) as FRMOpeningMapSpace
	mismatched_space.map_id = &"frm_map_qingniu_town"
	world.map_space = mismatched_space
	var fallback_space: FRMOpeningMapSpace = world.call("_resolved_map_space") as FRMOpeningMapSpace
	_check(not world._map_space_is_usable(mismatched_space)
		and fallback_space.map_id == &"frm_map_rural_village"
		and fallback_space.anchors[&"firewood"] == old_firewood_anchor,
		"a mismatched map-space Resource rejects its anchors and falls back to valid authored values")
	world.map_space = original_space
	world._set_home_target_position("gather_firewood", &"firewood")
	world._build_yard_collision()
	world._restore_player_trial_art()
	await _wait_frames(2)
	world._apply_player_art_trial(player)
	await _wait_frames(1)


func _run() -> void:
	var original_save_path := SaveFileManager.test_save_file_path
	var original_debug_input := Debugger.is_processing_unhandled_key_input()
	var debug_ready := OS.is_debug_build()
	var trial_ready := OS.get_environment("OPENING_ART_TRIAL") == "1"
	var save_ready := _save_directory_ready(SAVE_PATH)
	_check(debug_ready, "normal-Level runner is confined to a Debug build")
	_check(trial_ready, "candidate New Game route uses the explicitly enabled internal trial")
	_check(save_ready, "isolated runner save directory can be created")
	if not debug_ready or not trial_ready or not save_ready:
		_finish(original_save_path, original_debug_input)
		return
	SaveFileManager.test_save_file_path = SAVE_PATH
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	await _new_game_from_title()

	var root := get_tree().root
	var world := root.get_node_or_null("Level") as FRMWorldLevel
	_check(world != null and world.scene_file_path == HOME_SCENE,
		"actual StartScreen New Game enters the new normal Level scene")
	if world == null or world.scene_file_path != HOME_SCENE or not world.has_method("_context_prompt_copy"):
		_finish(original_save_path, original_debug_input)
		return
	await _wait_frames(4)
	await _wait_physics(2)
	var player: PlayerEntity = Globals.get_player(1) as PlayerEntity
	_check(is_instance_valid(player), "standard PlayerInstantiator adds the saved PlayerEntity")
	_check(world.map_id == "frm_map_rural_village" and world.campaign.chapter_id == "frm_opening",
		"home Level begins on the existing CH0001 campaign/map IDs")
	_check(world._objective_copy() == "可选：放好柴，再进屋见三叔。",
		"the first objective names the initial visit and keeps the firewood action optional")
	_check(world.campaign.is_in_group("save") and player.is_in_group("save"),
		"normal campaign state and PlayerEntity remain in the production Save group")
	_check(world.exploration_map == null,
		"the home yard does not mount unrelated village routes, markers, or map blockers")
	_check(not world._opening_movement_hint_active and world.message_label.text.is_empty(),
		"the compact goal card replaces the inherited full-width opening tutorial card")
	var normal_player_ui := world.get_node_or_null("FRMPlayerRpgUi") as CanvasLayer
	var footer_panel := normal_player_ui.find_child("InteractionPanel", true, false) as Control if normal_player_ui != null else null
	var journey_button := normal_player_ui.find_child("ValleyMenuButton", true, false) as Control if normal_player_ui != null else null
	var collapsed_footer := footer_panel != null and journey_button != null \
		and not footer_panel.visible and not journey_button.visible
	_check(not world.hud_layer.visible and normal_player_ui != null
		and normal_player_ui.find_child("PausePageSaveButton", true, false) is Button
		and collapsed_footer,
		"home replaces the persistent shared footer while preserving the Host-mounted Pause Save UI")
	_check(world._context_prompt_copy().contains("方向键移动")
		and world._context_prompt_copy().contains("Esc 暂停")
		and not world._context_prompt_copy().contains("Q"),
		"the home prompt gives accurate movement/pause guidance without an irrelevant NPC-talk hint")
	_check(SaveFileManager.test_save_file_path == SAVE_PATH and Debugger.is_processing_unhandled_key_input() == original_debug_input,
		"normal Level does not replace the runner-only Save path or F1/debug input state")
	_check(not (world.get_node("NPSConductor") as NPSConductor).active,
		"normal Level does not automatically prepare a story presentation")
	if not is_instance_valid(player):
		_finish(original_save_path, original_debug_input)
		return
	await _capture("01-new-game-home.png")
	await _verify_upward_walk_art(world, player)
	await _verify_home_map_space_resource(world, player)

	var start_position: Vector2 = player.global_position
	Input.action_press(&"move_right")
	await _wait_physics(12)
	Input.action_release(&"move_right")
	await _wait_physics(2)
	_check(player.global_position.distance_to(start_position) > 3.0,
		"existing movement actions drive real PlayerEntity physics on the normal Level")
	var trial_art_root := player.get_node_or_null("OpeningAge10RearCandidate")
	var trial_walk_sprite := trial_art_root.get_node_or_null("InternalRearWalk") as AnimatedSprite2D if trial_art_root != null else null
	var trial_idle_sprite := trial_art_root.get_node_or_null("InternalRearIdle") as Sprite2D if trial_art_root != null else null
	_check(trial_walk_sprite == null or (not trial_walk_sprite.visible and not trial_walk_sprite.is_playing()
		and trial_idle_sprite != null and trial_idle_sprite.visible),
		"rightward movement does not claim or play the rear-only directional walk animation")

	# Wood is a legal existing campaign flag and remains optional. This action
	# intentionally does not award the legacy village chore's XP or item bundle.
	var initial_xp: int = player.get_data().experience
	var firewood_position: Vector2 = world.map_space.anchors[&"firewood"]
	var reached_wood := await _walk_to(player, firewood_position, 58.0)
	_check(reached_wood, "the illustrated yard allows ordinary movement into firewood interaction range")
	if reached_wood:
		var wood_prompt := world.find_child("HomePrompt", true, false) as Label
		# Production HUD polls every 0.18 seconds. Process-frame counts can finish
		# sooner in headless mode; observe the real prompt with a bounded deadline.
		var prompt_deadline := Time.get_ticks_msec() + 1500
		while Time.get_ticks_msec() < prompt_deadline:
			if wood_prompt != null and wood_prompt.text.contains("放好柴捆") and wood_prompt.text.contains("E"):
				break
			await get_tree().physics_frame
		print("FRM_OPENING_HOME_PROMPT wood=%s target=%s interaction=%s distance=%.2f" % [
			wood_prompt.text if wood_prompt != null else "<missing>", world.current_target_id, world.current_interaction_copy,
			player.global_position.distance_to(firewood_position)
		])
		_check(wood_prompt != null and wood_prompt.text.contains("放好柴捆") and wood_prompt.text.contains("E"),
			"approaching the wood updates the compact goal card with its specific E interaction")
		await _send_key(KEY_E)
	_check(world.campaign.has_flag("frm_gathered_firewood"), "home action records only the existing campaign firewood flag")
	_check(world._objective_copy() == "柴已放好，进屋见三叔。",
		"after optional firewood, the objective still asks to meet the third uncle")
	_check(player.get_data().experience == initial_xp and player.inventory.is_item_in_inventory("firewood") < 0,
		"home firewood action grants neither the legacy 3 XP nor a redundant inventory bundle")
	await _capture("02-yard-action.png")

	# Use the existing DataManager serializer and disk resource. The normal scene
	# never sets SaveFileManager.test_save_file_path; only this runner does.
	var saved_position: Vector2 = player.global_position
	var save_succeeded := await _save_through_pause(world)
	_check(save_succeeded, "the normal pause-page Save action writes through the existing DataManager path")
	var written := SaveFileManager.load_save_file() as SaveFileManager
	var campaign_data: Variant = written.nodes_data.get("/root/Level/FRMCampaignState") if written != null else null
	var written_player: DataPlayer = written.player_data.get(1) if written != null else null
	_check(written != null and written.game_data != null and written.game_data.level == HOME_SCENE,
		"disk Save records the new scene at the stable normal level path")
	_check(campaign_data is Dictionary and campaign_data.get("flags", {}).get("frm_gathered_firewood", false)
		and written_player != null and written_player.position.distance_to(saved_position) < 0.1,
		"disk Save contains the existing campaign flag and exact PlayerEntity position")
	await _capture("03-before-continue.png")

	# Exit the normal Level through SceneManager, then invoke the actual title
	# Continue callback, forcing the regular loader to reread the disk file.
	var title := await _return_to_title_from_current_level(world)
	_check(title != null, "normal scene transition returns to the title without discarding the runner")
	if title == null:
		_finish(original_save_path, original_debug_input)
		return
	await _continue_from_title(title)
	world = root.get_node_or_null("Level") as FRMWorldLevel
	_check(world != null and world.scene_file_path == HOME_SCENE,
		"title Continue reloads the saved home scene through the standard path")
	if world == null:
		_finish(original_save_path, original_debug_input)
		return
	await _wait_frames(5)
	var continued_ui := world.get_node_or_null("FRMPlayerRpgUi") as CanvasLayer
	var continued_footer := continued_ui.find_child("InteractionPanel", true, false) as Control if continued_ui != null else null
	var continued_journey := continued_ui.find_child("ValleyMenuButton", true, false) as Control if continued_ui != null else null
	_check(continued_footer != null and continued_journey != null
		and not continued_footer.visible and not continued_journey.visible,
		"Continue keeps the home yard's low-occlusion field UI")
	player = Globals.get_player(1)
	_check(is_instance_valid(player) and player.global_position.distance_to(saved_position) < 0.1,
		"Continue restores the same PlayerEntity position from the disk Save")
	_check(world.campaign.has_flag("frm_gathered_firewood")
		and SaveFileManager.test_save_file_path == SAVE_PATH,
		"Continue restores the campaign flag and leaves the runner's path override intact")
	await _capture("04-continued-home.png")

	# Continue moving to the pictured doorway; no direct position writes or old
	# red-berry/family/third-uncle chore prerequisite are used to start departure.
	var door: Dictionary = world._target_by_id("enter_home")
	var door_position: Vector2 = door.get("position", world.map_space.anchors[&"enter_home"])
	var yard_side_of_door := Vector2(door_position.x, world.HOUSE_FRONT + 66.0)
	var reached_front_yard := await _walk_to(player, yard_side_of_door, 32.0)
	_check(reached_front_yard, "ordinary movement routes around the house front before approaching the doorway")
	var reached_door := reached_front_yard and await _walk_to(player, door_position, 50.0)
	_check(reached_door, "ordinary movement can approach the pictured home doorway")
	var conductor := world.get_node("NPSConductor") as NPSConductor
	_check(not world._route_is_open("home_departure"),
		"the trip stays closed before the existing Host departure receipt commits")
	if reached_door:
		await _wait_frames(12)
		var door_prompt := world.find_child("HomePrompt", true, false) as Label
		_check(door_prompt != null and door_prompt.text.contains("进屋见三叔") and door_prompt.text.contains("E"),
			"approaching the door accurately prompts the first visit with the third uncle")
		await _send_key(KEY_E)
	await _wait_frames(8)
	var activation: Dictionary = (DataManager.get_file_data() as SaveFileManager).nps_activations.get(EVENT_ID, {})
	_check(conductor.active and conductor.event_id == EVENT_ID and conductor.current != null,
		"door E routes only through the existing approved departure event and NPSConductor")
	_check(str(activation.get("status", "")) == "pending" and get_tree().paused,
		"Host pending receipt owns the presentation while the existing NPS lifecycle pauses gameplay")
	_check(SaveFileManager.test_save_file_path == SAVE_PATH and Debugger.is_processing_unhandled_key_input() == original_debug_input,
		"normal Level departure stage preserves the runner-only Save and debugger state")
	await _capture("05-departure-pending.png")

	# Advance the existing stage with its mapped keyboard affordance. The loop
	# tolerates scene-specific recap beats while bounding a broken presentation.
	if conductor.active:
		for _beat in range(24):
			if not conductor.active:
				break
			await _send_key(KEY_ENTER)
			await _wait_frames(3)
	var committed_file := DataManager.get_file_data() as SaveFileManager
	var committed_activation: Dictionary = committed_file.nps_activations.get(EVENT_ID, {}) if committed_file != null else {}
	var quest_state: Dictionary = committed_file.game_data.quest_state.get(STORY_FLAG, {}) if committed_file != null and committed_file.game_data != null else {}
	_check(not conductor.active and str(committed_activation.get("status", "")) == "committed",
		"existing NPS completion settles the departure through its durable Host receipt")
	_check(str(quest_state.get("status", "")) == "completed"
		and world._host_story_event_committed(EVENT_ID, STORY_FLAG),
		"the existing Host story flag and activation receipt unlock the departure follow-up")
	_check(world._route_is_open("home_departure")
		and not world.campaign.has_flag("frm_gathered_red_berries")
		and not world.campaign.has_flag("frm_spoke_with_family")
		and not world.campaign.has_flag("frm_third_uncle_visit"),
		"the home-to-town route depends on the committed Host receipt, not legacy village chores")
	_check(world._objective_copy() == "随三叔出发前往青牛镇。",
		"the travel objective appears only after the Host-owned departure presentation commits")
	_check(player.input_enabled, "Host-confirmed story end returns control to the PlayerEntity")
	var ledger := NPSOutcomeLedger.new(committed_file)
	_check(ledger.committed_event_count(EVENT_ID) == 1,
		"the approved event is durably committed once")
	var committed_save_succeeded := await _save_through_pause(world)
	var persisted_commit := SaveFileManager.load_save_file() as SaveFileManager
	_check(committed_save_succeeded and persisted_commit != null
		and NPSOutcomeLedger.new(persisted_commit).committed_event_count(EVENT_ID) == 1
		and persisted_commit.game_data.quest_state.get(STORY_FLAG, {}).get("status", "") == "completed",
		"normal pause-page Save persists the Host-committed departure outcome for a new process")
	await _capture("06-departure-committed.png")

	var route := world.transfers.get_node_or_null("Route_leave_home") as Transfer
	_check(route != null and route.level_path == TOWN_SCENE and route.destination_name == TOWN_ARRIVAL,
		"the existing Transfer points to the opening town and its authored village arrival")
	var old_last_map := world.campaign.last_map_id
	var old_revision := world.campaign.revision
	var valid_town_scene: String = route.level_path if route != null else ""
	if route != null:
		route.level_path = "res://missing-opening-town-test-scene.tscn"
	var invalid_route_accepted := world._request_route("leave_home", "home_departure")
	_check(not invalid_route_accepted and world.campaign.last_map_id == old_last_map
		and world.campaign.revision == old_revision
		and world.scene_file_path == HOME_SCENE,
		"an unavailable destination is rejected before transfer without staging campaign changes")
	if route != null:
		route.level_path = valid_town_scene
	var departure_started := world.interact_target("leave_home")
	var transfer_failure_hook_found := false
	if route != null:
		for connection: Dictionary in route.transfer_failed.get_connections():
			var callback: Callable = connection.get("callable", Callable())
			if callback.get_method() == "_on_authored_route_transfer_failed":
				transfer_failure_hook_found = true
	_check(transfer_failure_hook_found,
		"the real route request binds FRMWorldLevel's existing campaign rollback callback")
	_check(departure_started and SceneManager._loading_in_progress,
		"after the departure receipt, interacting with the goal starts the real town transfer")
	if departure_started:
		await SceneManager.load_complete
		await _wait_frames(12)
	var town := get_tree().root.get_node_or_null("Level") as FRMWorldLevel
	var town_arrival := town.transfers.get_node_or_null(TOWN_ARRIVAL) as Node2D if town != null else null
	var arrived_player := Globals.get_player(1) as PlayerEntity
	_check(town != null and town.scene_file_path == TOWN_SCENE
		and town.map_id == "frm_map_qingniu_town",
		"the real Transfer loads the composed CH0002 opening-town consumer")
	print("FRM_OPENING_HOME_ARRIVAL player=%s marker=%s distance=%.2f old_player_valid=%s" % [
		arrived_player.global_position if arrived_player != null else Vector2.INF,
		town_arrival.global_position if town_arrival != null else Vector2.INF,
		arrived_player.global_position.distance_to(town_arrival.global_position) if arrived_player != null and town_arrival != null else INF,
		is_instance_valid(player)
	])
	_check(town_arrival != null and arrived_player != null
		and arrived_player.global_position.distance_to(town_arrival.global_position) < 0.1,
		"the player arrives at the authored QingniuFromVillage marker")
	var arrival_save := DataManager.get_file_data() as SaveFileManager
	_check(arrival_save != null and NPSOutcomeLedger.new(arrival_save).committed_event_count(EVENT_ID) == 1
		and town != null and town._host_story_event_committed(EVENT_ID, STORY_FLAG),
		"town arrival preserves the single Host receipt without replaying the departure NPS")
	var town_feedback := town.find_child("OpeningTownFeedback", true, false) as Label if town != null else null
	_check(town_feedback != null and town_feedback.text == "三日后，抵达青牛镇。"
		and town != null and not (town.get_node("NPSConductor") as NPSConductor).active,
		"actual arrival shows one short three-day transition line without replaying the home presentation")
	if town != null:
		await _capture("07-town-arrival.png")
	var town_save_succeeded := await _save_through_pause(town) if town != null else false
	var persisted_town := SaveFileManager.load_save_file() as SaveFileManager
	var persisted_town_player: DataPlayer = persisted_town.player_data.get(1) as DataPlayer if persisted_town != null else null
	_check(town_save_succeeded and persisted_town != null and persisted_town.game_data != null
		and persisted_town.game_data.level == TOWN_SCENE and persisted_town_player != null
		and town_arrival != null and persisted_town_player.position.distance_to(town_arrival.global_position) < 0.1,
		"normal Pause Save in town records the real destination and arrival position")

	_finish(original_save_path, original_debug_input)


func _run_reader() -> void:
	var original_save_path := SaveFileManager.test_save_file_path
	var original_debug_input := Debugger.is_processing_unhandled_key_input()
	SaveFileManager.test_save_file_path = SAVE_PATH
	_check(OS.is_debug_build(), "fresh-process reader is confined to a Debug build")
	_check(OS.get_environment("OPENING_ART_TRIAL") == "1", "Continue reopens the explicitly enabled internal trial route")
	_check(SaveFileManager.get_save_file_path() == SAVE_PATH and FileAccess.file_exists(SAVE_PATH),
		"fresh process finds the writer's isolated normal Save")
	var persisted := SaveFileManager.load_save_file() as SaveFileManager
	var persisted_player: DataPlayer = persisted.player_data.get(1) as DataPlayer if persisted != null else null
	var persisted_campaign: Dictionary = persisted.nodes_data.get("/root/Level/FRMCampaignState", {}) if persisted != null else {}
	var persisted_activation: Dictionary = persisted.nps_activations.get(EVENT_ID, {}) if persisted != null else {}
	_check(persisted != null and persisted.game_data != null and persisted.game_data.level == TOWN_SCENE
		and persisted_player != null and persisted.game_data.quest_state.get(STORY_FLAG, {}).get("status", "") == "completed"
		and str(persisted_activation.get("status", "")) == "committed"
		and NPSOutcomeLedger.new(persisted).committed_event_count(EVENT_ID) == 1
		and bool(persisted_campaign.get("flags", {}).get("frm_gathered_firewood", false))
		and persisted_player.position.distance_to(Vector2(106, 436)) < 0.1,
		"writer Save contains the town Level, arrival position, existing campaign flag, and one Host receipt")
	if persisted == null or persisted.game_data == null or persisted_player == null:
		_finish(original_save_path, original_debug_input)
		return
	var saved_position: Vector2 = persisted_player.position
	var title := await _open_title()
	_check(title != null and title.has_method("_on_continue_button_up"),
		"fresh process opens the normal title Continue callback")
	if title == null:
		_finish(original_save_path, original_debug_input)
		return
	var continue_error: Variant = title.call("_continue_block_reason", persisted)
	var continue_button := title.get("continue_button") as Button
	_check(continue_button != null and continue_button.visible and not continue_button.disabled and str(continue_error).is_empty(),
		"normal Continue is available for the writer's saved opening")
	title.call("_on_continue_button_up")
	await SceneManager.load_complete
	await _wait_frames(6)
	var world := get_tree().root.get_node_or_null("Level") as FRMWorldLevel
	var player: PlayerEntity = Globals.get_player(1) as PlayerEntity
	_check(world != null and world.scene_file_path == TOWN_SCENE
		and world.map_id == "frm_map_qingniu_town",
		"fresh-process Continue reloads the opening town after departure")
	_check(player != null and player.global_position.distance_to(saved_position) < 0.1,
		"fresh-process Continue restores the saved town-arrival PlayerEntity position")
	_check(world != null and world.campaign.has_flag("frm_gathered_firewood")
		and world._host_story_event_committed(EVENT_ID, STORY_FLAG)
		and NPSOutcomeLedger.new(DataManager.get_file_data() as SaveFileManager).committed_event_count(EVENT_ID) == 1
		and not (world.get_node("NPSConductor") as NPSConductor).active,
		"fresh-process Continue preserves campaign and Host receipt without replaying departure")
	_check(Debugger.is_processing_unhandled_key_input() == original_debug_input
		and SaveFileManager.test_save_file_path == SAVE_PATH,
		"normal Continue preserves F1 behavior and the runner-only save-path override")
	_finish(original_save_path, original_debug_input)


func _finish(original_save_path: String, original_debug_input: bool) -> void:
	_release_movement()
	SaveFileManager.test_save_file_path = original_save_path
	Debugger.set_process_unhandled_key_input(original_debug_input)
	if _phase != "writer" and FileAccess.file_exists(SAVE_PATH):
		var remove_error := DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
		_check(remove_error == OK, "runner removes only its isolated temporary Save file")
	await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())
	print("FRM_OPENING_HOME_LEVEL_RESULT phase=%s passed=%d failed=%d" % [_phase, checks - failures.size(), failures.size()])
	get_tree().quit(1 if not failures.is_empty() else 0)
