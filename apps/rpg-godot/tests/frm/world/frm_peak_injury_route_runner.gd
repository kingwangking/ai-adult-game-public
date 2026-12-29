extends Node
## Player-route regression for the CH0010 Peak injury and CH0011-12 Valley treatment.

const VALLEY_SCENE := "res://scenes/levels/frm_shenshou_valley.tscn"

var passed := 0
var failed: Array[String] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func _run() -> void:
	SaveFileManager.test_save_file_path = "user://frm-peak-injury-route-test.tres"
	var save_path := SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	DataManager.reset_file_data()
	DataManager.get_file_data().game_data = DataGame.new()

	var level := await _load_level(VALLEY_SCENE)
	if level == null:
		_finish()
		return
	var campaign := level.campaign
	var player := Globals.get_player(1) as PlayerEntity
	check("the route starts in Shen Shou Valley with the real player", player != null and level.map_id == "frm_map_shenshou_valley")
	if player == null:
		_finish()
		return
	var normal_speed := player.max_speed
	check("first-layer progression opens the existing Red Water Peak route", campaign.set_flag("frm_first_layer_passed") and level._route_is_open("red_water_peak"))
	check("normal Transfer carries the player to Red Water Peak", await _travel(level, "visit_red_water_peak", "frm_map_red_water_peak"))
	level = Globals.get_current_level() as FRMWorldLevel
	player = Globals.get_player(1) as PlayerEntity
	if level == null or player == null:
		_finish()
		return
	var peak_effect := level.get_node_or_null("PeakFootInjuryGameplay")
	check("the Peak continuation uses the uninjured movement baseline", peak_effect != null and not peak_effect.call("is_injury_active") and is_equal_approx(player.max_speed, normal_speed))

	check("Han first asks Mo about weapon lessons", await _interact(level, "ask_weapon_lessons") and level.campaign.has_flag("frm_mo_refused_weapon_lessons"))
	await _finish_active_stage(level)
	check("Han then observes Zhang Tie's practice", await _interact(level, "watch_zhang_tie") and level.campaign.has_flag("frm_zhang_tie_observed_bout"))
	await _finish_active_stage(level)
	check("finding the bottle causes its existing one-time injury and bottle consequence", await _interact(level, "green_bottle")
		and level.campaign.has_flag("frm_peak_foot_injury") and level.campaign.has_flag("frm_green_bottle_found"))
	await _finish_active_stage(level)
	var campaign_after_bottle := level.campaign.get_data().duplicate(true)
	await _wait_frames(10)
	peak_effect = level.get_node_or_null("PeakFootInjuryGameplay")
	player = Globals.get_player(1) as PlayerEntity
	check("Peak injury is visible and slows travel without changing Host campaign data", peak_effect != null and bool(peak_effect.call("is_injury_active"))
		and player != null and is_equal_approx(player.max_speed, normal_speed * 0.8)
		and level.message_label.text.contains("行走速度降低")
		and bool(peak_effect.call("is_status_visible"))
		and str(peak_effect.call("get_status_copy")).contains("80%")
		and level.campaign.get_data() == campaign_after_bottle)

	check("the injured player returns through the normal Valley route", await _travel(level, "return_to_shenshou_valley", "frm_map_shenshou_valley"))
	level = Globals.get_current_level() as FRMWorldLevel
	player = Globals.get_player(1) as PlayerEntity
	await _wait_frames(10)
	var valley_effect := level.get_node_or_null("PeakFootInjuryGameplay") if level != null else null
	check("the Valley scene restores the same injury consequence from Host flags", valley_effect != null and bool(valley_effect.call("is_injury_active"))
		and player != null and is_equal_approx(player.max_speed, normal_speed * 0.8))
	check("the injured route can be saved in the native player slot", DataManager.save_game() == OK)
	var saved_file := SaveFileManager.load_save_file() as SaveFileManager
	var saved_campaign_data: Dictionary = saved_file.nodes_data.get("/root/Level/FRMCampaignState", {}) if saved_file != null else {}
	var saved_flags: Dictionary = saved_campaign_data.get("flags", {})
	check("Continue payload keeps the historical injury and bottle while treatment is still pending",
		bool(saved_flags.get("frm_peak_foot_injury", false))
		and bool(saved_flags.get("frm_green_bottle_found", false))
		and not bool(saved_flags.get("frm_bottle_sealed_examined", false)))
	get_tree().paused = false
	level.queue_free()
	await _wait_frames(5)
	DataManager.load_game()
	level = await _wait_for_map("frm_map_shenshou_valley", 360)
	player = Globals.get_player(1) as PlayerEntity
	await _wait_frames(10)
	valley_effect = level.get_node_or_null("PeakFootInjuryGameplay") if level != null else null
	check("Continue reconstructs the temporary movement effect from the saved Host facts",
		valley_effect != null and bool(valley_effect.call("is_injury_active"))
		and player != null and is_equal_approx(player.max_speed, normal_speed * 0.8))
	check("the normal sealed-bottle action applies the described foot treatment", await _interact(level, "bottle_sealed_exam")
		and level.campaign.has_flag("frm_bottle_sealed_examined"))
	await _finish_active_stage(level)
	await _wait_frames(10)
	player = Globals.get_player(1) as PlayerEntity
	valley_effect = level.get_node_or_null("PeakFootInjuryGameplay")
	check("treatment restores normal travel speed and leaves the historical injury fact intact", valley_effect != null and not bool(valley_effect.call("is_injury_active"))
		and player != null and is_equal_approx(player.max_speed, normal_speed)
		and level.campaign.has_flag("frm_peak_foot_injury")
		and level.message_label.text.contains("行走恢复正常")
		and not bool(valley_effect.call("is_status_visible")))
	check("the treatment leaves source-owned campaign progression to the existing Host action", level.campaign.has_flag("frm_bottle_sealed_examined"))
	_finish()

func _load_level(path: String) -> FRMWorldLevel:
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("Peak injury route test could not load scene: " + path)
		return null
	var level := packed.instantiate() as FRMWorldLevel
	get_tree().root.add_child(level)
	await _wait_frames(8)
	await level.init_scene()
	await _wait_frames(3)
	return level

func _travel(level: FRMWorldLevel, route_id: String, expected_map_id: String) -> bool:
	if level == null or not await _interact(level, route_id):
		return false
	for _frame in range(360):
		await get_tree().process_frame
		var current := Globals.get_current_level() as FRMWorldLevel
		if current != null and current.map_id == expected_map_id and not SceneManager._loading_in_progress:
			await _wait_frames(4)
			return current.get_path() == NodePath("/root/Level")
	return false

func _wait_for_map(expected_map_id: String, max_frames: int) -> FRMWorldLevel:
	for _frame in range(max_frames):
		await get_tree().process_frame
		var current := Globals.get_current_level() as FRMWorldLevel
		if current != null and current.map_id == expected_map_id and not SceneManager._loading_in_progress:
			await _wait_frames(4)
			return current
	return null

func _interact(level: FRMWorldLevel, target_id: String) -> bool:
	if level == null:
		return false
	var target: Dictionary = level._target_by_id(target_id)
	var player := Globals.get_player(1) as PlayerEntity
	if target.is_empty() or player == null:
		return false
	player.global_position = level.to_global(target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	return level.interact_target(target_id)

func _finish_active_stage(level: FRMWorldLevel) -> void:
	await _wait_frames(3)
	var conductor := level.get_node_or_null("NPSConductor") as NPSConductor
	if conductor != null and conductor.active:
		conductor.skip_all()
	await _wait_frames(6)

func _wait_frames(count: int) -> void:
	for _frame in range(count):
		await get_tree().physics_frame

func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("FRM_PEAK_INJURY_PASS ", label)
	else:
		failed.append(label)
		push_error("FRM_PEAK_INJURY_FAIL " + label)

func _finish() -> void:
	print("FRM_PEAK_INJURY_RESULT passed=%d failed=%d" % [passed, failed.size()])
	for label in failed:
		printerr("FRM_PEAK_INJURY_FAILURE ", label)
	get_tree().quit(0 if failed.is_empty() else 1)
