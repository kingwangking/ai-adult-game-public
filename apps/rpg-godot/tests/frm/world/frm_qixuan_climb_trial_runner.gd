extends Node
## Focused normal-route and continuous-ascent checks. Rendering feel requires a GUI playthrough.

const TOWN_SCENE := "res://scenes/levels/frm_opening_town.tscn"
const CLIMB_SCENE := "res://scenes/levels/frm_qixuan_climb_trial.tscn"
const TEST_SAVE_PATH := "user://frm-qixuan-climb-trial-runner.tres"
const OPENING_TRAINING_LEVEL := "res://scenes/levels/frm_opening_training_level.tscn"
const EVENT_ID := "frm_event_qixuan_admission_trial"
const STORY_FLAG := "frm.story.qixuan_named_disciple.placed"
const CAPTURE_ENV := "FRM_QIXUAN_CLIMB_CAPTURE_DIR"
const ART_TEST_ENV := "FRM_QIXUAN_CLIMB_TEST_ART"
const ART_ENV := "OPENING_ART_TRIAL"
const ART_ROOT_ENV := "OPENING_ART_ROOT"
const ART_FILE := "20261029-GCH-OPEN-01-B3-qixuan-climb-background-candidate-C-ART-PROVISIONAL.png"
const ART_REPO_PATH := "res://docs/product/game-design/art/candidates/" + ART_FILE
const ART_SHA256 := "f8ee1c9e1cdc9166aef9c6b1813bd2f6b62c179465c03ce2080f043274fa50b2"
const ART_SIZE := Vector2i(1672, 941)
const ROPE_POSE_NODE_NAME := "QixuanClimbRopeStaticPoseTrial"
const ROPE_POSE_FILE := "20261029-GCH-OPEN-01-B3-hanli-climbing-rope-back-static-candidate-A-ART-PROVISIONAL.png"
const ROPE_POSE_REPO_PATH := "res://docs/product/game-design/art/candidates/" + ROPE_POSE_FILE
const ROPE_POSE_SHA256 := "bb3c457c7cee3cf5c78f7fa5de2f9e7f8a0c062ac2d5bdadbe8dc7c110faab02"
const ROPE_POSE_SIZE := Vector2i(1024, 1536)
const ROPE_POSE_HAND_ANCHOR := Vector2(620.0, 140.0)
const COURSE_HANLI_NODE_NAME := "QixuanClimbHanLiStaticArt"
const COURSE_HANLI_IMAGE_PATH := "res://local/art_trials/20261029-hanli-early-youth-town-static-turnaround-candidate-a-ART-PROVISIONAL.png"
const COURSE_HANLI_FRAMES_PATH := "res://resources/art_trials/hanli-early-youth-town-static-turnaround-candidate-a-ART-PROVISIONAL.tres"
const COURSE_HANLI_SHA256 := "7e0d8b62b35ae2b4df2f9f85fb9d83a476068bad5df8d8e53b12d27939e215c0"
const COURSE_HANLI_ANIMATIONS := ["idle-down", "idle-left", "idle-right", "idle-up"]
const ART_ROUTE_HALF_WIDTH := 20.0

enum Phase {
	NOT_STARTED,
	WALK_TO_BAMBOO,
	WALK_TO_ROCK,
	CLIMB_ROCK,
	WALK_TO_ROPE,
	CLIMB_ROPE,
	WALK_TO_NOON,
	SETTLEMENT_READY,
	SETTLEMENT_PENDING,
	COMPLETE,
}

var _passed := 0
var _failures: Array[String] = []
var _prior_test_save_path := ""
var _prior_art_trial_env := ""
var _climb_art_trial_env := ""
var _level: FRMWorldLevel
var _requested_events: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")


func _run() -> void:
	_prior_test_save_path = SaveFileManager.test_save_file_path
	_prior_art_trial_env = OS.get_environment(ART_ENV)
	_climb_art_trial_env = "1" if OS.get_environment(ART_TEST_ENV) == "1" else _prior_art_trial_env
	# Keep the shared art flag off while the normal town scene loads, then restore
	# the requested value just before its Transfer enters the climb scene.
	OS.set_environment(ART_ENV, "0")
	var ordinary_save_path := ProjectSettings.globalize_path("user://save.tres")
	var ordinary_existed := FileAccess.file_exists(ordinary_save_path)
	var ordinary_before := FileAccess.get_file_as_bytes(ordinary_save_path) if ordinary_existed else PackedByteArray()
	SaveFileManager.test_save_file_path = TEST_SAVE_PATH
	var isolated_path := ProjectSettings.globalize_path(TEST_SAVE_PATH)
	if FileAccess.file_exists(isolated_path):
		DirAccess.remove_absolute(isolated_path)
	DataManager.reset_file_data()
	DataManager.get_file_data().game_data = DataGame.new()

	var town := await _load_level(TOWN_SCENE)
	check("the existing opening town scene loads as a normal FRMWorldLevel", town != null)
	if town == null:
		_finish()
		return
	var climb_packed := load(CLIMB_SCENE) as PackedScene
	check("the authored town destination scene is available", climb_packed != null)
	if climb_packed != null:
		var validation_candidate := climb_packed.instantiate() as FRMWorldLevel
		check("climb scene retains the FRMWorldLevel Transfer contract", validation_candidate != null)
		if validation_candidate != null:
			validation_candidate.map_art = validation_candidate.get_node_or_null("Layers/FRMMapArt") as FRMMapArt
			validation_candidate.transfers = validation_candidate.get_node_or_null("Transfers") as Node2D
			validation_candidate.entities = validation_candidate.get_node_or_null("Entities") as Node2D
			validation_candidate._build_map()
			var arrival := validation_candidate.transfers.get_node_or_null("CaixiaFromTown")
			check("climb destination keeps map_id and the existing CaixiaFromTown arrival", validation_candidate.map_id == "frm_map_caixia_intake_route" and arrival != null and arrival.is_in_group("destination"))
			var valley_route := validation_candidate.transfers.get_node_or_null("Route_move_to_shenshou_valley") as Transfer
			check("trial exit hands off to the bounded CH0005–CH0009 training Level", valley_route != null and valley_route.level_path == OPENING_TRAINING_LEVEL)
			validation_candidate.free()
		var training_packed := load(OPENING_TRAINING_LEVEL) as PackedScene
		var training_candidate := training_packed.instantiate() as FRMWorldLevel if training_packed != null else null
		check("the bounded post-trial Level remains a normal FRMWorldLevel", training_candidate != null)
		if training_candidate != null:
			training_candidate.map_art = training_candidate.get_node_or_null("Layers/FRMMapArt") as FRMMapArt
			training_candidate.transfers = training_candidate.get_node_or_null("Transfers") as Node2D
			training_candidate.entities = training_candidate.get_node_or_null("Entities") as Node2D
			training_candidate._build_map()
			var valley_arrival := training_candidate.transfers.get_node_or_null("ValleyFromTrial")
			check("bounded training Level preserves the ValleyFromTrial arrival marker", valley_arrival != null and valley_arrival.is_in_group("destination"))
			training_candidate.free()

	var player := Globals.get_player(1) as PlayerEntity
	check("town player and Campaign remain in the standard Save contract", player != null and player.is_in_group("save") and town.campaign.is_in_group("save"))
	if player == null:
		_finish()
		return
	town.campaign.set_flag("frm_qingniu_rest")
	town.campaign.set_flag("frm_wang_hufa_escort")
	var escort: Dictionary = town._target_by_id("escort_to_trial")
	check("town exposes its normal escort Transfer to the new climb scene", not escort.is_empty() and town.transfers.get_node("Route_escort_to_trial").level_path == CLIMB_SCENE)
	var reached_escort := await _move_player_to(town, escort.position, 30.0, 300)
	check("player can physically reach the existing town escort marker", reached_escort)
	OS.set_environment(ART_ENV, _climb_art_trial_env)
	var transfer_started := reached_escort and town.interact_target("escort_to_trial")
	check("E at the existing escort marker starts the authored Transfer", transfer_started)
	if not transfer_started:
		_finish()
		return
	_level = await _wait_for_climb_level(600)
	check("Transfer lands on the inherited intake map", _level != null and _level.map_id == "frm_map_caixia_intake_route")
	if _level == null:
		_finish()
		return
	player = Globals.get_player(1) as PlayerEntity
	check("town Transfer places the player at CaixiaFromTown", player != null and player.global_position.distance_to(Vector2(76.0, 470.0)) <= 2.0)
	check("production climb scene keeps the Player in the normal Save group", player != null and player.is_in_group("save"))
	var base_player_sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D if player != null else null
	var player_shadow := player.get_node_or_null("Shadow") as Sprite2D if player != null else null
	await _wait_frames(2)
	var course_hanli_sprite := player.get_node_or_null(COURSE_HANLI_NODE_NAME) as AnimatedSprite2D if player != null else null
	var course_hanli_art_active := _level.get("_course_hanli_art_sprite") != null
	check("early youth artwork is gated by debug opt-in and the exact private source hash",
		course_hanli_art_active == _course_hanli_art_should_load())
	if course_hanli_art_active:
		var static_frames := course_hanli_sprite.sprite_frames if course_hanli_sprite != null else null
		check("walking uses the existing four-direction single-frame art without inventing a walk cycle",
			course_hanli_sprite != null and course_hanli_sprite.visible
			and base_player_sprite != null and not base_player_sprite.visible
			and static_frames != null
			and static_frames.get_animation_names().size() == COURSE_HANLI_ANIMATIONS.size()
			and _course_hanli_frames_are_static_and_valid(static_frames))
		check("the outgoing town art overlay does not double-composite over the climb overlay",
			player.get_node_or_null("OpeningTownHanLiStaticArt") == null)
		var original_facing := player.facing
		var directions_valid := true
		for direction_case in [
			{"facing": Vector2.DOWN, "animation": "idle-down", "flip": false},
			{"facing": Vector2.LEFT, "animation": "idle-left", "flip": false},
			{"facing": Vector2.RIGHT, "animation": "idle-right", "flip": true},
			{"facing": Vector2.UP, "animation": "idle-up", "flip": false},
		]:
			player.facing = direction_case["facing"]
			directions_valid = directions_valid and course_hanli_sprite.animation == direction_case["animation"] \
				and course_hanli_sprite.flip_h == direction_case["flip"]
		player.facing = original_facing
		check("facing changes select the matching static view and mirror the side view consistently", directions_valid)
	else:
		check("disabled or unavailable early youth artwork leaves the shared player sprite visible",
			course_hanli_sprite == null and base_player_sprite != null and base_player_sprite.visible)
	var player_ui := _level.get_node_or_null("FRMPlayerRpgUi") as CanvasLayer
	var interaction_panel := player_ui.find_child("InteractionPanel", true, false) as Control if player_ui != null else null
	var journey_button := player_ui.find_child("ValleyMenuButton", true, false) as Control if player_ui != null else null
	var course_panel := _level.find_child("CoursePromptPanel", true, false) as Control
	var legend := _level.get_node_or_null("FRMExplorationMap/ExplorationLegend") as CanvasLayer
	var navigation_hint := _level.exploration_map.find_child("NavigationHint", true, false) as Control if _level.exploration_map != null else null
	var candidate_art_active := _level.get("_candidate_art_texture") != null
	check("candidate C background loads only when opt-in, file SHA, and dimensions are valid",
		candidate_art_active == _candidate_art_should_load())
	var candidate_rope_pose_active := _level.get("_candidate_rope_pose_texture") != null
	check("static rope pose loads only when opt-in, file SHA, and dimensions are valid",
		candidate_rope_pose_active == _candidate_rope_pose_should_load())
	if candidate_art_active:
		var rock_base: Vector2 = _level.get("_rock_base")
		var rock_top: Vector2 = _level.get("_rock_top")
		var rope_base: Vector2 = _level.get("_rope_base")
		var rope_top: Vector2 = _level.get("_rope_top")
		var rope_curve := _level.get("_rope_climb_curve") as Curve2D
		var rock_rest := float(_level.get("ROCK_REST_PROGRESS"))
		var rope_rest := float(_level.get("ROPE_REST_PROGRESS"))
		var boundaries := _level.find_children("CourseBoundary_*", "StaticBody2D", true, false)
		var rope_curve_length := rope_curve.get_baked_length() if rope_curve != null else 0.0
		var rope_curve_rest := rope_curve.sample_baked(rope_curve_length * rope_rest, true) if rope_curve != null else Vector2.ZERO
		check("candidate route aligns the rock wall, fixed rope, upper ridge, and two distinct rest points",
			rock_base == Vector2(481.0, 340.0)
			and rock_top == Vector2(481.0, 251.0)
			and rope_base == Vector2(514.0, 230.0)
			and rope_top == Vector2(617.0, 64.0)
			and _level.get("_briefing_position") == Vector2(135.0, 416.0)
			and _level.get("_bamboo_position") == Vector2(257.0, 361.0)
			and float(_level.get("ART_ROUTE_HALF_WIDTH")) <= 25.0
			and _level.get("_noon_position") == Vector2(930.0, 240.0)
			and not is_equal_approx(rock_rest, rope_rest)
			and rock_base.lerp(rock_top, rock_rest).distance_to(Vector2(481.0, 258.2)) <= 1.0
			and rope_curve != null and rope_curve.get_point_count() == 2
			and rope_curve.sample_baked(0.0, true).distance_to(rope_base) <= 1.0
			and rope_curve.sample_baked(rope_curve_length, true).distance_to(rope_top) <= 1.0
			and rope_curve_rest.distance_to(Vector2(580.0, 150.0)) <= 12.0
			and rope_curve_rest.distance_to(rope_base.lerp(rope_top, rope_rest)) >= 10.0
			and boundaries.size() >= 12)
		check("candidate art replaces the inherited procedural background", _level.map_art != null and not _level.map_art.visible)
	else:
		check("missing or disabled candidate art keeps the original playable map", _level.map_art != null and _level.map_art.visible
			and _level.get("_rock_base") == Vector2(510.0, 398.0)
			and _level.get("_noon_position") == Vector2(922.0, 390.0)
			and _level.get("_rope_climb_curve") == null
			and is_equal_approx(float(_level.get("_rock_rest_progress")), 0.42)
			and is_equal_approx(float(_level.get("_rope_rest_progress")), 0.42))
	check("climb map replaces the inherited HUD and legend with its compact course prompt",
		_level.hud_layer != null and not _level.hud_layer.visible
		and course_panel != null and course_panel.visible
		and legend != null and not legend.visible
		and navigation_hint != null and not navigation_hint.visible)
	if course_panel != null:
		await _wait_frames(2)
		check("course prompt stays compact after layout and text-scale refresh", course_panel.size.x <= 196.0 and course_panel.size.y <= 88.0)
	check("legacy E/Q footer is hidden while the shared pause/save UI remains mounted",
		interaction_panel != null and not interaction_panel.is_visible_in_tree()
		and journey_button != null and not journey_button.is_visible_in_tree()
		and player_ui != null and player_ui.find_child("PausePageSaveButton", true, false) is Button)
	if player_ui != null:
		var escape_down := InputEventKey.new()
		escape_down.keycode = KEY_ESCAPE
		escape_down.physical_keycode = KEY_ESCAPE
		escape_down.pressed = true
		Input.parse_input_event(escape_down)
		await _wait_process_frames(2)
		var pause_save_button := player_ui.find_child("PausePageSaveButton", true, false) as Button
		check("Esc still opens the shared pause page and its Save action", pause_save_button != null and pause_save_button.is_visible_in_tree())
		var escape_up := InputEventKey.new()
		escape_up.keycode = KEY_ESCAPE
		escape_up.physical_keycode = KEY_ESCAPE
		escape_up.pressed = false
		Input.parse_input_event(escape_up)
		await _wait_process_frames(2)
		player_ui.call("close_page")
		await _wait_process_frames(2)
		check("closing the shared pause page restores normal world processing", not get_tree().paused and not bool(player_ui.get("_modal_open")))
	_level.story_beat_requested.connect(func(event_id: String, _map_id: String) -> void: _requested_events.append(event_id))

	var briefing := _level._target_by_id("gate_briefing")
	var reached_briefing := await _move_player_to(_level, briefing.position, 30.0, 300)
	check("player can walk from the town arrival to the trial briefing", reached_briefing)
	check("briefing E starts the continuous course", reached_briefing and _level.interact_target("gate_briefing")
		and _level.campaign.has_flag("frm_gate_briefing") and int(_level.get("_course_phase")) == Phase.WALK_TO_BAMBOO)
	await _wait_frames(2)
	check("the inherited offscreen navigation card stays suppressed after briefing E",
		navigation_hint != null and not navigation_hint.visible)
	var course_prompt := _level.get("_course_hud_prompt") as Label
	check("active route prompt omits unrelated E/Q shortcuts", course_prompt != null
		and not course_prompt.text.contains("E") and not course_prompt.text.contains("Q")
		and not course_prompt.text.contains("Shift"))
	for old_marker in ["bamboo_slope", "rock_face", "rope_climb"]:
		check("legacy E marker is unavailable after the course starts: %s" % old_marker,
			not _level._target_is_ready(old_marker) and not _level.interact_target(old_marker))
	check("legacy noon interaction stays closed until the full route is walked", not _level._target_is_ready("noon_cutoff"))
	if candidate_art_active:
		var briefing_position: Vector2 = player.global_position
		Input.action_press("move_up")
		await _wait_frames(35)
		Input.action_release("move_up")
		await _wait_frames(2)
		check("candidate outer walls keep exploratory movement inside the authored trail",
			_candidate_route_distance(player.global_position, _level) <= ART_ROUTE_HALF_WIDTH + 20.0)

	var bamboo_position: Vector2 = _level.get("_bamboo_position")
	var rock_base: Vector2 = _level.get("_rock_base")
	var rope_base: Vector2 = _level.get("_rope_base")
	var noon_position: Vector2 = _level.get("_noon_position")
	var walked_to_bamboo := await _move_player_to(_level, bamboo_position, 28.0, 360)
	await _wait_frames(4)
	check("normal movement reaches and records the bamboo passage", walked_to_bamboo
		and _level.campaign.has_flag("frm_bamboo_slope") and int(_level.get("_course_phase")) == Phase.WALK_TO_ROCK)
	var reached_rock := await _move_player_to(_level, rock_base, 28.0, 520)
	await _wait_frames(3)
	check("rock contact starts continuous climbing without pressing E", reached_rock
		and int(_level.get("_course_phase")) == Phase.CLIMB_ROCK and not player.input_enabled)
	check("rope-specific pose does not replace the walking or rock-climb sprite",
		((course_hanli_art_active and course_hanli_sprite != null and course_hanli_sprite.visible
			and base_player_sprite != null and not base_player_sprite.visible)
			or (not course_hanli_art_active and base_player_sprite != null and base_player_sprite.visible))
		and player.get_node_or_null(ROPE_POSE_NODE_NAME) == null)
	if course_hanli_art_active:
		check("rock passage uses the static back view and does not claim a climbing animation",
			course_hanli_sprite != null and course_hanli_sprite.visible
			and course_hanli_sprite.animation == "idle-up"
			and course_hanli_sprite.sprite_frames.get_frame_count(course_hanli_sprite.animation) == 1)
	var grip_row := _level.get("_course_hud_grip_row") as Control
	check("rock climb replaces unrelated interaction hints with the grip bar",
		grip_row != null and grip_row.visible and course_prompt != null
		and not course_prompt.text.contains("E") and not course_prompt.text.contains("Q"))
	var state_machine := player.get_node_or_null("StateMachine") as StateMachine
	check("climbing temporarily suppresses the ordinary attack/input state machine", state_machine != null and state_machine.disabled)
	check("rock climb preserves the Save membership and has not prematurely set the rock milestone",
		player.is_in_group("save") and not _level.campaign.has_flag("frm_rock_face"))
	check("rock climb uses its map-specific rest progress", is_equal_approx(float(_level.get("_climb_rest_progress")),
		float(_level.get("_rock_rest_progress"))))
	var climb_base_point: Vector2 = _level.get("_climb_base")
	var climb_top_point: Vector2 = _level.get("_climb_top")
	var climb_axis := (climb_top_point - climb_base_point).normalized()
	var climb_side := climb_axis.orthogonal()
	var current_lateral_offset := (player.global_position - climb_base_point).dot(climb_side)
	player.global_position += climb_side * (18.0 - current_lateral_offset)
	var lateral_offset_before := absf((player.global_position - climb_base_point).dot(climb_side))
	var progress_before_centering: float = _level._project_progress(player.global_position, climb_base_point, climb_top_point)
	Input.action_press("move_up")
	# The player can enter just below the projected climb base. Wait for actual
	# centering and progress rather than assuming twelve ticks crossed that gap.
	for _frame in range(40):
		await get_tree().physics_frame
		var lateral_offset := absf((player.global_position - climb_base_point).dot(climb_side))
		var progress: float = _level._project_progress(player.global_position, climb_base_point, climb_top_point)
		if lateral_offset < lateral_offset_before - 5.0 and progress > progress_before_centering + 0.06:
			break
	Input.action_release("move_up")
	await _wait_frames(2)
	var lateral_offset_after := absf((player.global_position - climb_base_point).dot(climb_side))
	var progress_after_centering := float(_level.get("_climb_progress"))
	check("off-center climb input smoothly centers the player without skipping traversal",
		lateral_offset_after < lateral_offset_before - 5.0
		and progress_after_centering > progress_before_centering + 0.04
		and progress_after_centering < progress_before_centering + 0.35)

	Input.action_press("move_up")
	var rock_frames := 0
	var rock_rest_captured := false
	while int(_level.get("_course_phase")) == Phase.CLIMB_ROCK and rock_frames < 360:
		await get_tree().physics_frame
		if not rock_rest_captured and absf(float(_level.get("_climb_progress")) - float(_level.get("_climb_rest_progress"))) <= 0.06:
			Input.action_release("move_up")
			await _wait_frames(90)
			await _capture("01-rock-rest.png")
			Input.action_press("move_up")
			rock_rest_captured = true
		rock_frames += 1
	Input.action_release("move_up")
	await _wait_frames(4)
	check("rested rock trace reaches the top and restores normal player control",
		int(_level.get("_course_phase")) == Phase.WALK_TO_ROPE and player.input_enabled
		and state_machine != null and not state_machine.disabled and _level.campaign.has_flag("frm_rock_face"))

	var reached_rope := await _move_player_to(_level, rope_base, 28.0, 520)
	await _wait_frames(3)
	check("rope contact starts its own continuous climb", reached_rope and int(_level.get("_course_phase")) == Phase.CLIMB_ROPE)
	var rope_pose_sprite := player.get_node_or_null(ROPE_POSE_NODE_NAME) as Sprite2D
	check("opted-in rope climb uses one static pose and hides the ordinary player sprite and ground shadow",
		(rope_pose_sprite != null and rope_pose_sprite.visible
			and rope_pose_sprite.texture == _level.get("_candidate_rope_pose_texture")
			and base_player_sprite != null and not base_player_sprite.visible
			and (course_hanli_sprite == null or not course_hanli_sprite.visible)
			and player_shadow != null and not player_shadow.visible)
		if candidate_rope_pose_active
		else rope_pose_sprite == null and base_player_sprite != null
			and ((course_hanli_art_active and course_hanli_sprite != null and course_hanli_sprite.visible
				and not base_player_sprite.visible)
				or (not course_hanli_art_active and base_player_sprite.visible)))
	if rope_pose_sprite != null:
		var rope_pose_expected_scale := float(_level.get("CANDIDATE_ROPE_POSE_VISIBLE_HEIGHT")) / 1339.0
		var hand_anchor_local := ROPE_POSE_HAND_ANCHOR - Vector2(ROPE_POSE_SIZE) * 0.5 + rope_pose_sprite.offset
		check("raised hand anchor stays at the player position on the active rope curve",
			is_equal_approx(rope_pose_sprite.scale.x, rope_pose_expected_scale)
			and rope_pose_sprite.scale == Vector2.ONE * rope_pose_expected_scale
			and rope_pose_sprite.to_global(hand_anchor_local).distance_to(player.global_position) <= 0.01)
	check("rope climb uses its map-specific rest progress", is_equal_approx(float(_level.get("_climb_rest_progress")),
		float(_level.get("_rope_rest_progress"))))
	Input.action_press("move_up")
	Input.action_press("run")
	var frames_until_slip := 0
	while not bool(_level.get("_falling")) and frames_until_slip < 240:
		await get_tree().physics_frame
		frames_until_slip += 1
	Input.action_release("move_up")
	Input.action_release("run")
	check("fast continuous fixed-rope climbing produces the authored visible slip state",
		bool(_level.get("_falling")) and frames_until_slip < 240)
	var slip_from := player.global_position
	await _wait_frames(40)
	check("slip returns to the rope base safe ledge without a teleport-sized jump",
		not bool(_level.get("_falling")) and player.global_position.distance_to(slip_from) <= 160.0
		and int(_level.get("_course_phase")) == Phase.CLIMB_ROPE)
	var grip_before_rest := float(_level.get("_grip"))
	await _wait_frames(100)
	check("releasing at the rope base restores grip", float(_level.get("_grip")) > grip_before_rest)
	Input.action_press("move_up")
	var rope_frames := 0
	var rope_mid_captured := false
	while int(_level.get("_course_phase")) == Phase.CLIMB_ROPE and rope_frames < 360:
		await get_tree().physics_frame
		var rope_progress := float(_level.get("_climb_progress"))
		if not rope_mid_captured and absf(rope_progress - float(_level.get("_climb_rest_progress"))) <= 0.06:
			Input.action_release("move_up")
			await _wait_frames(1)
			if candidate_art_active:
				var rope_curve := _level.get("_active_climb_curve") as Curve2D
				var rope_rest_position := rope_curve.sample_baked(rope_curve.get_baked_length() * float(_level.get("_climb_rest_progress")), true) if rope_curve != null else Vector2.ZERO
				var rope_base_at_rest: Vector2 = _level.get("_rope_base")
				var rope_top_at_rest: Vector2 = _level.get("_rope_top")
				check("player reaches the curved art-rope rest point rather than the straight chord",
					rope_curve != null
					and player.global_position.distance_to(rope_rest_position) <= 12.0
					and player.global_position.distance_to(rope_base_at_rest.lerp(rope_top_at_rest, float(_level.get("_climb_rest_progress")))) >= 8.0)
			await _capture("02-rope-mid-climb.png")
			await _wait_frames(90)
			Input.action_press("move_up")
			if candidate_art_active:
				var continuous_start := float(_level.get("_climb_progress"))
				for _frame in range(60):
					await get_tree().physics_frame
				var continuous_end := float(_level.get("_climb_progress"))
				check("continuous Up from the curved-rope rest point advances without an auto-rest tap",
					continuous_end - continuous_start >= 0.14
					and not bool(_level.get("_falling"))
					and float(_level.get("_grip")) > float(_level.get("SLIP_GRIP_THRESHOLD")))
			rope_mid_captured = true
		rope_frames += 1
	Input.action_release("move_up")
	await _wait_frames(4)
	check("rope route advances only after actual upward traversal", int(_level.get("_course_phase")) == Phase.WALK_TO_NOON
		and player.input_enabled and _level.campaign.has_flag("frm_rope_climb"))
	check("finishing rope traversal restores the ordinary sprite and shadow",
		base_player_sprite != null
		and ((course_hanli_art_active and course_hanli_sprite != null and course_hanli_sprite.visible
			and not base_player_sprite.visible)
			or (not course_hanli_art_active and base_player_sprite.visible))
		and (player_shadow == null or player_shadow.visible)
		and player.get_node_or_null(ROPE_POSE_NODE_NAME) == null)
	check("three route milestones are set by traversing physical passages, without a fight",
		_level.campaign.has_flag("frm_bamboo_slope") and _level.campaign.has_flag("frm_rock_face")
		and _level.campaign.has_flag("frm_rope_climb") and _level.find_children("*", "G08PracticeEnemy", true, false).is_empty())

	var reached_noon := await _move_player_to(_level, noon_position, 54.0, 520)
	await _wait_frames(4)
	check("the old E finish marker becomes available only after walking the whole course", reached_noon
		and int(_level.get("_course_phase")) == Phase.SETTLEMENT_READY and _level._target_is_ready("noon_cutoff")
		and not _level.campaign.has_flag("frm_record_disciple"))
	check("the E prompt returns only at the noon settlement interaction",
		course_prompt != null and course_prompt.text.contains("E") and not course_prompt.text.contains("Q"))
	await _capture("03-before-noon-settlement.png")
	var settled := _level.interact_target("noon_cutoff")
	check("the existing finish method fixes the named-disciple Canon and requests one Host event", settled
		and _level.campaign.has_flag("frm_record_disciple")
		and _level.campaign.has_flag("frm_chapter_one_complete")
		and _requested_events.count(EVENT_ID) == 1
		and course_prompt != null and course_prompt.text.contains("正午前未登顶")
		and course_prompt.text.contains("记名弟子")
		and str(_level.message_label.text).is_empty()
		and int(_level.get("_course_phase")) == Phase.SETTLEMENT_PENDING)
	await _finish_current_nps(_level)
	await _wait_frames(16)
	check("the existing Qixuan Host receipt commits before the route to Valley unlocks",
		_level._host_story_event_committed(EVENT_ID, STORY_FLAG)
		and _level._route_is_open("record_disciple")
		and int(_level.get("_course_phase")) == Phase.COMPLETE)
	check("repeated finish cannot award or request the committed story a second time",
		not _level._finish_trial_route() and _requested_events.count(EVENT_ID) == 1)
	check("the game continues using the isolated runner Save path", SaveFileManager.test_save_file_path == TEST_SAVE_PATH)

	var ordinary_exists_after := FileAccess.file_exists(ordinary_save_path)
	var ordinary_after := FileAccess.get_file_as_bytes(ordinary_save_path) if ordinary_exists_after else PackedByteArray()
	check("normal player Save remains byte-identical during the focused route run",
		ordinary_exists_after == ordinary_existed and (not ordinary_existed or ordinary_after == ordinary_before))
	if course_hanli_art_active:
		_level.call("_restore_course_hanli_art")
		await _wait_frames(2)
		check("course cleanup restores the shared Player sprite and removes the local static overlay",
			base_player_sprite != null and base_player_sprite.visible
			and player.get_node_or_null(COURSE_HANLI_NODE_NAME) == null
			and not player.direction_changed.is_connected(_level._on_course_hanli_direction_changed))
	_release_all_actions()
	_finish()


func _load_level(path: String) -> FRMWorldLevel:
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("Could not load scene: " + path)
		return null
	var level := packed.instantiate() as FRMWorldLevel
	if level == null:
		return null
	get_tree().root.add_child(level)
	await _wait_frames(8)
	await level.init_scene()
	await _wait_frames(3)
	return level


func _wait_for_climb_level(max_frames: int) -> FRMWorldLevel:
	for _i in range(max_frames):
		await get_tree().process_frame
		var current := Globals.get_current_level() as FRMWorldLevel
		if current != null and current.map_id == "frm_map_caixia_intake_route" \
			and current.get_script() == load("res://scripts/frm/frm_qixuan_climb_trial.gd"):
			await _wait_frames(4)
			return current
	return null


func _move_player_to(level: FRMWorldLevel, destination: Vector2, stop_radius: float, max_frames: int) -> bool:
	var player := Globals.get_player(1) as PlayerEntity
	if level == null or player == null:
		return false
	for _i in range(max_frames):
		if player.global_position.distance_to(destination) <= stop_radius:
			_release_move_actions()
			await _wait_frames(4)
			return player.global_position.distance_to(destination) <= stop_radius + 20.0
		var direction := player.global_position.direction_to(destination)
		_set_move_action("move_left", direction.x < -0.20)
		_set_move_action("move_right", direction.x > 0.20)
		_set_move_action("move_up", direction.y < -0.20)
		_set_move_action("move_down", direction.y > 0.20)
		await get_tree().physics_frame
	_release_move_actions()
	return false


func _set_move_action(action: StringName, pressed: bool) -> void:
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)


func _release_move_actions() -> void:
	for action in [&"move_left", &"move_right", &"move_up", &"move_down", &"run"]:
		Input.action_release(action)


func _release_all_actions() -> void:
	_release_move_actions()
	for action in [&"attack", &"interact", &"jump", &"character_talk"]:
		Input.action_release(action)


func _finish_current_nps(level: FRMWorldLevel) -> void:
	var conductor := level.get_node_or_null("NPSConductor") as NPSConductor
	for _i in range(12):
		await _wait_frames(3)
		if conductor == null or not conductor.active or conductor.current == null:
			return
		conductor.current.finish_stage("completed")


func _wait_frames(count: int) -> void:
	for _i in range(count):
		await get_tree().physics_frame


func _wait_process_frames(count: int) -> void:
	for _i in range(count):
		await get_tree().process_frame


func _capture(filename: String) -> void:
	var capture_dir := OS.get_environment(CAPTURE_ENV).strip_edges()
	if capture_dir.is_empty():
		return
	if DisplayServer.get_name() == "headless":
		print("QIXUAN_CLIMB_CAPTURE_SKIPPED headless-renderer file=%s" % filename)
		return
	var path := ProjectSettings.globalize_path(capture_dir)
	var directory_result := DirAccess.make_dir_recursive_absolute(path)
	check("optional capture directory is available", directory_result == OK or directory_result == ERR_ALREADY_EXISTS)
	await RenderingServer.frame_post_draw
	var viewport := get_viewport()
	var viewport_texture := viewport.get_texture() if viewport != null else null
	var image := viewport_texture.get_image() if viewport_texture != null else null
	var output_path := path.path_join(filename)
	check("optional climb-route frame captured: " + filename,
		image != null and not image.is_empty() and image.save_png(output_path) == OK)
	print("QIXUAN_CLIMB_CAPTURE ", output_path)


func _candidate_art_should_load() -> bool:
	if OS.get_environment(ART_ENV) != "1" or not OS.is_debug_build():
		return false
	var root_override := OS.get_environment(ART_ROOT_ENV).strip_edges()
	var path := root_override.path_join(ART_FILE) if not root_override.is_empty() else ART_REPO_PATH
	if not FileAccess.file_exists(path) or FileAccess.get_sha256(path).to_lower() != ART_SHA256:
		return false
	var image := Image.new()
	return image.load(path) == OK and image.get_size() == ART_SIZE


func _candidate_rope_pose_should_load() -> bool:
	if OS.get_environment(ART_ENV) != "1" or not OS.is_debug_build():
		return false
	var root_override := OS.get_environment(ART_ROOT_ENV).strip_edges()
	var path := root_override.path_join(ROPE_POSE_FILE) if not root_override.is_empty() else ROPE_POSE_REPO_PATH
	if not FileAccess.file_exists(path) or FileAccess.get_sha256(path).to_lower() != ROPE_POSE_SHA256:
		return false
	var image := Image.new()
	return image.load(path) == OK and image.get_size() == ROPE_POSE_SIZE


func _course_hanli_art_should_load() -> bool:
	if OS.get_environment(ART_ENV) != "1" or not OS.is_debug_build():
		return false
	if not FileAccess.file_exists(COURSE_HANLI_IMAGE_PATH) \
		or FileAccess.get_sha256(COURSE_HANLI_IMAGE_PATH).to_lower() != COURSE_HANLI_SHA256:
		return false
	return ResourceLoader.exists(COURSE_HANLI_FRAMES_PATH)


func _course_hanli_frames_are_static_and_valid(frames: SpriteFrames) -> bool:
	if frames == null:
		return false
	for animation_name in COURSE_HANLI_ANIMATIONS:
		if not frames.has_animation(animation_name) or frames.get_frame_count(animation_name) != 1:
			return false
		var texture := frames.get_frame_texture(animation_name, 0) as AtlasTexture
		if texture == null or texture.region.size != Vector2(320.0, 960.0) \
			or texture.atlas == null or texture.atlas.resource_path != COURSE_HANLI_IMAGE_PATH:
			return false
	return true


func _candidate_route_distance(position: Vector2, level: FRMWorldLevel) -> float:
	var points := PackedVector2Array([
		Vector2(76.0, 470.0), level.get("_briefing_position"), level.get("_bamboo_position"),
		Vector2(367.0, 349.0),
		level.get("_rock_base"), level.get("_rock_top"), level.get("_rope_base"), level.get("_rope_top"),
		Vector2(715.0, 103.0), Vector2(808.0, 160.0), level.get("_noon_position"), level.get("_exit_position"),
	])
	var nearest := INF
	for index in range(points.size() - 1):
		var start := points[index]
		var segment := points[index + 1] - start
		var amount := clampf((position - start).dot(segment) / segment.length_squared(), 0.0, 1.0)
		nearest = minf(nearest, position.distance_to(start + segment * amount))
	return nearest


func check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("QIXUAN_CLIMB_PASS ", label)
	else:
		_failures.append(label)
		push_error("QIXUAN_CLIMB_FAIL " + label)


func _finish() -> void:
	_release_all_actions()
	OS.set_environment(ART_ENV, _prior_art_trial_env)
	SaveFileManager.test_save_file_path = _prior_test_save_path
	print("QIXUAN_CLIMB_RESULT passed=%d failed=%d save=%s" % [_passed, _failures.size(), TEST_SAVE_PATH])
	for failure in _failures:
		printerr("QIXUAN_CLIMB_FAILURE ", failure)
	get_tree().quit(0 if _failures.is_empty() else 1)
