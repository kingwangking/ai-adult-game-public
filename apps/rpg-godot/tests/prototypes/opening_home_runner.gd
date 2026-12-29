extends Node
## Targeted integration runner for the NON_CANON home graybox and existing NPS lifecycle.
const CAPTURE_ENV := "OPENING_HOME_CAPTURE_DIR"

var checks := 0
var failures: Array[String] = []
var departure_count := 0

func _ready() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	checks += 1
	print("PASS " if ok else "FAIL ", label)
	if not ok:
		failures.append(label)

func _wait_physics(frames: int = 3) -> void:
	for _i in range(frames):
		await get_tree().physics_frame

func _hold_movement(action: StringName, frames: int) -> void:
	Input.action_press(action)
	await _wait_physics(frames)
	Input.action_release(action)
	await _wait_physics(1)

func _send_e() -> void:
	var press := InputEventKey.new()
	press.keycode = KEY_E
	press.physical_keycode = KEY_E
	press.pressed = true
	Input.parse_input_event(press)
	await get_tree().process_frame
	var release := InputEventKey.new()
	release.keycode = KEY_E
	release.physical_keycode = KEY_E
	release.pressed = false
	Input.parse_input_event(release)
	await get_tree().process_frame

func _send_gamepad_interact() -> void:
	var press := InputEventJoypadButton.new()
	press.device = 0
	press.button_index = 2
	press.pressed = true
	Input.parse_input_event(press)
	await get_tree().process_frame
	var release := InputEventJoypadButton.new()
	release.device = 0
	release.button_index = 2
	release.pressed = false
	Input.parse_input_event(release)
	await get_tree().process_frame

func _expected_yard_art_active() -> bool:
	if OS.get_environment("OPENING_ART_TRIAL") != "1":
		return false
	var root := OS.get_environment("OPENING_ART_ROOT")
	if root.is_empty():
		return false
	var candidate := root.path_join("GCH-OPEN-01-B1-yard-house-candidate-a-ART-PROVISIONAL.png")
	return FileAccess.file_exists(candidate) and FileAccess.get_sha256(candidate).to_lower() == "a46811a057884c8b01035f9672a98e4d36537104dc9162506a1be2e7c27e53fe"

func _expected_player_art_active() -> bool:
	if OS.get_environment("OPENING_ART_TRIAL") != "1":
		return false
	var root := OS.get_environment("OPENING_ART_ROOT")
	if root.is_empty():
		return false
	var candidate := root.path_join("GCH-OPEN-01-B1-01-HANLI-AGE10-rear-idle-candidate-a-ART-PROVISIONAL.png")
	return FileAccess.file_exists(candidate) and FileAccess.get_sha256(candidate).to_lower() == "ce656ca3e9f3182170b832f363a58ac89d7c2702909acf90ec21b553ada662b6"

func _on_departure_requested() -> void:
	departure_count += 1

func _run() -> void:
	get_viewport().size = Vector2i(640, 360)
	var original_save_path: String = SaveFileManager.test_save_file_path
	var original_debug_keys: bool = Debugger.is_processing_unhandled_key_input()
	var original_clear_color: Color = RenderingServer.get_default_clear_color()
	var packed_home: PackedScene = load("res://scenes/prototypes/opening_home_preview.tscn")
	_check(packed_home != null, "home graybox scene loads")
	if packed_home == null:
		get_tree().quit(1)
		return

	var home := packed_home.instantiate()
	add_child(home)
	await get_tree().process_frame
	await _wait_physics()
	_check(home._preview_ready, "home enters private debug preview")
	_check(home._yard_art_active == _expected_yard_art_active(), "yard candidate obeys explicit trial flag and byte-checked loader")
	var expected_player_art := _expected_player_art_active()
	_check(home._player_art_active == expected_player_art, "age-10 rear-idle candidate obeys explicit trial flag and byte-checked loader")
	_check(home._heading.text == "家门前", "player goal card uses the familiar location name")
	var card_stack: VBoxContainer = home._presentation_layer.get_node("PreviewStatusPanel").get_child(0)
	_check(card_stack.get_child_count() == 2, "player goal card contains only its location and current objective")
	var player_copy: String = home._heading.text + " " + home._objective.text + " " + home._status.text
	_check("NON_CANON" not in player_copy and "ART_PROVISIONAL" not in player_copy
		and "INTERNAL_DEBUG_TRIAL" not in player_copy and "无方向动画" not in player_copy,
		"technical art and prototype labels stay off the player-facing HUD")
	_check(home._author_overlay.visible and home._author_overlay.size.x <= 132.0 and home._author_overlay.size.y <= 24.0
		and "内部" in home._author_overlay.text, "art scope is disclosed in a tiny separate author notice")
	if expected_player_art:
		var sprite := home.player.get_node_or_null("Age10RearIdleArtTrial/HanLiAge10RearIdleProvisional") as Sprite2D
		_check(sprite != null and sprite.is_visible_in_tree() and sprite.texture != null, "static age-10 sprite uses a visible candidate texture")
		if sprite != null:
			_check(sprite.texture.get_width() == 1024 and sprite.texture.get_height() == 1536,
				"static age-10 sprite retains the exact source dimensions")
			var visible_height := float(home.PLAYER_ART_ALPHA_BOUNDS.size.y) * sprite.scale.y
			_check(visible_height >= 28.0 and visible_height <= 32.0, "sprite alpha content renders at the requested 28–32 logical-pixel height")
			_check(sprite.to_global(home.PLAYER_ART_FOOT_PIVOT).distance_to(home.player.global_position) < 0.15,
				"candidate foot pivot stays aligned to PlayerEntity position")
		var legacy_sprite := home.player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		_check(legacy_sprite == null or not legacy_sprite.visible, "legacy identity sprite remains hidden behind the provisional pose")
		var status_panel_for_sprite: PanelContainer = home._presentation_layer.get_node("PreviewStatusPanel")
		var objective_child := status_panel_for_sprite.get_child(0).get_child(1) as Label
		_check(objective_child == home._objective, "candidate details do not add another row to the player goal card")
		_check("背向静帧" in home._author_overlay.text, "author notice identifies the static rear-facing candidate")
	_check(SaveFileManager.test_save_file_path == "user://opening-home-preview/save.tres", "home applies isolated Save path")
	_check(SaveFileManager.get_save_file_path() == "user://opening-home-preview/save.tres", "SaveFileManager resolves only the isolated Save path")
	_check(not Debugger.is_processing_unhandled_key_input(), "home disables normal F1/debug input handler")
	_check(RenderingServer.get_default_clear_color() == original_clear_color, "home leaves the global renderer clear color unchanged")
	_check("方向键" in home._status.text and "手柄" in home._status.text and not ("WASD" in home._status.text), "movement HUD only lists supported direction-pad/gamepad inputs")
	var status_panel: Control = home._presentation_layer.get_node("PreviewStatusPanel")
	_check(not status_panel.get_global_rect().intersects(Rect2(190, 38, 66, 48)), "objective HUD leaves the illustrated firewood visible")
	_check(not home.player.is_in_group("save"), "preview player is excluded from normal save group")
	await _capture("01-start.png")

	var player: PlayerEntity = home.player
	var initial_x := player.global_position.x
	Input.action_press("move_right")
	await _wait_physics(10)
	Input.action_release("move_right")
	await _wait_physics(1)
	var free_movement := player.global_position.x - initial_x
	print("HOME_MOVE_DELTA_X=", free_movement)
	_check(free_movement > 2.0, "existing PlayerEntity responds to move_right over physics frames")
	# Verify the south wall really stops the player before following the doorway.
	player.global_position = Vector2(300, 270)
	player.stop()
	await _wait_physics()
	await _hold_movement("move_up", 40)
	print("HOME_WALL_APPROACH=", player.global_position)
	_check(absf(player.global_position.x - 300.0) < 2.0 and player.global_position.y >= 154.0,
		"house front collision blocks movement outside the doorway")
	player.global_position = Vector2(210, 110)
	player.stop()
	await _wait_physics()
	await _hold_movement("move_right", 20)
	_check(player.global_position.x > 230.0 and player.global_position.x < 250.0 and absf(player.global_position.y - 110.0) < 2.0,
		"house side collision blocks movement into the roof footprint")
	player.global_position = home.PLAYER_START
	player.stop()
	await _wait_physics()

	# Walk along the left-side route, then approach the woodpile from below without crossing its image.
	await _hold_movement("move_up", 41)
	await _hold_movement("move_right", 6)
	await _hold_movement("move_up", 10)
	print("HOME_WOOD_APPROACH=", player.global_position)
	_check(home._near_woodpile and player.global_position.y >= 90.0,
		"firewood is reachable but blocks the player from walking through the pictured logs")
	# A real mapped gamepad event uses the same unhandled-action path as E.
	await _send_gamepad_interact()
	_check(home._wood_stacked, "mapped gamepad interact action records the optional wood beat")
	await _capture("02-wood.png")

	# Back out below the house footprint, cross the open yard, and enter through the visible doorway.
	await _hold_movement("move_down", 26)
	await _hold_movement("move_right", 32)
	await _hold_movement("move_up", 14)
	print("HOME_ENTRY_POSITION=", player.global_position)
	_check(player.global_position.x >= home.DOOR_LEFT + 9.0 and player.global_position.x <= home.DOOR_RIGHT - 9.0,
		"normal movement enters within the visible doorway clearance")
	var stage: NPSStage = home._departure_stage
	_check(home._story_started and is_instance_valid(stage), "normal movement from start through yard into the front room launches the existing departure NPSStage")
	_check(stage != null and stage.state == "playing", "NPS presentation enters playing state")
	_check(not home._author_overlay.visible, "tiny author notice hides while the authored scene is on screen")
	_check(not player.input_enabled, "player movement is disabled while NPS is active")
	_check(SaveFileManager.test_save_file_path == "user://opening-departure-preview/save.tres" and not Debugger.is_processing_unhandled_key_input(), "nested NPS applies its own Save isolation")
	await _capture("03-entry-stage.png")
	if stage != null and is_instance_valid(stage):
		var locked_x := player.global_position.x
		Input.action_press("move_right")
		await _wait_physics(8)
		Input.action_release("move_right")
		await _wait_physics(1)
		_check(absf(player.global_position.x - locked_x) < 0.1, "move_right cannot move player during NPS")

		# Complete all existing beats, including the explicit month-plus time jump.
		for _i in range(stage.BEATS.size()):
			stage._advance()
		await get_tree().process_frame
		await _wait_physics()
	_check(home._story_completed, "NPS completion includes the later farewell and returns to gameplay")
	_check(home._author_overlay.visible, "tiny author notice returns after gameplay resumes")
	_check(home._objective.text == "向父母道别，随三叔出发。", "post-scene objective is phrased as the player's next action")
	_check(player.input_enabled, "NPS completion restores PlayerEntity input")
	_check(player.global_position.distance_to(home.FRONT_DOOR_OUTSIDE) < 0.1, "NPS completion returns player to the outside front door")
	_check(not is_instance_valid(home._departure_stage), "completed NPS subtree is destroyed")
	_check(SaveFileManager.test_save_file_path == "user://opening-home-preview/save.tres" and not Debugger.is_processing_unhandled_key_input(), "destroying NPS subtree restores home-level isolation")
	await _capture("04-returned-control.png")

	var restored_x := player.global_position.x
	Input.action_press("move_right")
	await _wait_physics(8)
	Input.action_release("move_right")
	await _wait_physics(1)
	_check(player.global_position.x - restored_x > 2.0, "PlayerEntity can move after NPS completion")
	await _wait_physics()
	_check(home._near_departure_door, "returned player is in the departure interaction area")
	departure_count = 0
	home.departure_requested.connect(_on_departure_requested)
	await _send_e()
	await _send_e()
	_check(home._departed and departure_count == 1, "door E dispatches departure once even under repeated input")
	_check(home._objective.text == "下一段旅程尚未接入。" and "尚未切换地图" in home._status.text,
		"ending states that the next journey is not connected instead of implying a transition")

	# Normal completed exit restores the exact pre-preview global values.
	home.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	_check(SaveFileManager.test_save_file_path == original_save_path, "completed home exit restores exact prior Save override")
	_check(Debugger.is_processing_unhandled_key_input() == original_debug_keys, "completed home exit restores exact prior debugger state")

	# Abrupt teardown with an active nested stage must still restore the same values.
	var active_home := packed_home.instantiate()
	add_child(active_home)
	await get_tree().process_frame
	await _wait_physics()
	active_home.player.global_position = active_home.FRONT_DOOR_CENTER
	active_home.player.stop()
	await _wait_physics()
	var active_stage: NPSStage = active_home._departure_stage
	_check(is_instance_valid(active_stage) and active_home._story_started, "second home enters a live NPS stage before teardown")
	_check(SaveFileManager.test_save_file_path == "user://opening-departure-preview/save.tres" and not Debugger.is_processing_unhandled_key_input(), "active stage has nested Save isolation")
	active_home.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	_check(SaveFileManager.test_save_file_path == original_save_path, "whole home plus active NPS teardown restores exact prior Save override")
	_check(Debugger.is_processing_unhandled_key_input() == original_debug_keys, "whole home plus active NPS teardown restores exact debugger state")

	print("OPENING_HOME_RESULT passed=%d failed=%d" % [checks - failures.size(), failures.size()])
	get_tree().quit(1 if not failures.is_empty() else 0)

func _capture(filename: String) -> void:
	var capture_dir := OS.get_environment(CAPTURE_ENV)
	if capture_dir.is_empty():
		return
	var directory := ProjectSettings.globalize_path(capture_dir)
	var mkdir_result := DirAccess.make_dir_recursive_absolute(directory)
	_check(mkdir_result == OK or mkdir_result == ERR_ALREADY_EXISTS, "capture directory is available")
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var texture := get_viewport().get_texture()
	_check(texture != null, "render viewport exists for " + filename)
	if texture == null:
		return
	var image := texture.get_image()
	var path := directory.path_join(filename)
	_check(image != null and not image.is_empty() and image.get_size() == Vector2i(640, 360)
		and image.save_png(path) == OK, "640x360 graphical frame captured: " + filename)
	print("OPENING_HOME_CAPTURE ", path)
