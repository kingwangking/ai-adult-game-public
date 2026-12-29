extends Node
## Integrated CH0070-CH0099 flow through real map transfers, Host receipts,
## cultivation abilities, and authored NPS stages.

class NoOpTransfer:
	extends Transfer
	func transfer(_params) -> void:
		pass

const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")
const AUDIO_EXIT_QUIESCENCE = preload("res://tests/support/audio_exit_quiescence.gd")

var passed := 0
var failed: Array[String] = []
var requested_events: Array[String] = []
var result_marker := "FRM_U4_FLOW_RESULT"
var _practice_process_write_mode := false

const PRACTICE_PROCESS_WRITE_MODE := "practice-process-write"
const PRACTICE_PROCESS_SAVE_PATH := "user://frm-u4-practice-recovery-process.tres"
const PRACTICE_PROCESS_WITNESS_PATH := "user://frm-u4-practice-recovery-process.json"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for argument in OS.get_cmdline_user_args():
		if argument == "mode=" + PRACTICE_PROCESS_WRITE_MODE:
			_practice_process_write_mode = true
			result_marker = "FRM_U4_PRACTICE_PROCESS_WRITE_RESULT"
	call_deferred("_run")

func _run() -> void:
	SaveFileManager.test_save_file_path = PRACTICE_PROCESS_SAVE_PATH if _practice_process_write_mode else "user://frm-world-u4-flow-test.tres"
	var save_path := SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	if _practice_process_write_mode and FileAccess.file_exists(PRACTICE_PROCESS_WITNESS_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PRACTICE_PROCESS_WITNESS_PATH))
	DataManager.reset_file_data()
	DataManager.get_file_data().game_data = DataGame.new()

	var level := await _load_level("res://scenes/levels/frm_li_chang_courtyard.tscn")
	if level == null:
		_finish()
		return
	# Start geometry/color coverage from a known native baseline even when a
	# previous local play session saved a different accessibility preference.
	level.apply_accessibility_preferences(1.0, false)
	var player: PlayerEntity = Globals.get_player(1)
	check("fresh courtyard loads the real player and Host save owner", player != null and DataManager.get_file_data() != null)
	if player == null:
		_finish()
		return
	if DataManager.get_player_data(1) == null:
		DataManager.get_file_data().player_data[1] = player.get_data()
	_track_events(level)
	var campaign := level.campaign
	check("late return-to-village route stays closed before the committed raid", not level._route_is_open("u4_return_to_village"))
	campaign.set_protagonist_age_range(16, 17)
	campaign.set_changchun_gong_layer(6)
	campaign.set_flag("frm_poisoned_elder_call_received")
	# The real CH0070 save already settled CH0006 practice. Seed that one-time
	# fact so the U4 dummy hit cannot replay the opening XP/event.
	campaign.set_flag("frm_basic_dummy_practice")
	check("treatment remains locked before the chapter-six-nine observation", not await _interact(level, "begin_elder_triage"))
	var observation_ok := await _interact(level, "observe_li_and_girl")
	check("unnamed courtyard observation is available without relationship or age promotion", observation_ok and campaign.has_flag("frm_li_girl_observed") and campaign.protagonist_age_min == 16 and campaign.protagonist_age_max == 17)
	if not observation_ok:
		_finish()
		return
	var treatment_started := await _interact(level, "begin_elder_triage")
	check("treatment stage starts from the authored courtyard trigger", treatment_started and requested_events == ["frm_event_li_chang_treatment"])
	check("treatment prompt gives a direct instruction without internal labels",
		treatment_started and level.message_label.text.contains("查看诊疗手札")
		and not level.message_label.text.contains("Host")
		and not level.message_label.text.contains("CH0070")
		and not level.message_label.text.contains("GAMEPLAY_ADAPTATION"))
	if not treatment_started:
		_finish()
		return
	var treatment_revision_before_host_commit := campaign.revision
	await _skip_current_story(level)
	var treatment_committed := level._host_story_event_committed("frm_event_li_chang_treatment", "frm.story.li_chang_treatment.completed")
	check("Host treatment receipt advances local progress once", treatment_committed and campaign.has_flag("frm_li_chang_treatment_completed") and not campaign.has_flag("frm_elder_cured") and campaign.revision > treatment_revision_before_host_commit)
	if not treatment_committed:
		_finish()
		return
	check("treatment replay trigger cannot grant a second receipt", not await _interact(level, "begin_elder_triage") and requested_events.count("frm_event_li_chang_treatment") == 1)
	check("treatment Host receipt opens the existing transfer back to Shen Shou Valley", level._route_is_open("return_from_treatment") and await _travel(level, "leave_courtyard_after_treatment", "frm_map_shenshou_valley"))
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	player = Globals.get_player(1)
	# Scene initialization reapplies the saved accessibility preference; put
	# the Valley color assertions on the same native baseline as the courtyard.
	level.apply_accessibility_preferences(1.0, false)
	var early_practice_origin := player.global_position
	var early_practice_ring := level.to_global(level._target_by_id("g08_optional_practice").position)
	var early_mode_owner: SaveFileManager = DataManager.get_file_data()
	var early_mode_save_path := SaveFileManager.get_save_file_path()
	var early_mode_save_exists := FileAccess.file_exists(early_mode_save_path)
	var early_mode_save_bytes := FileAccess.get_file_as_bytes(early_mode_save_path) if early_mode_save_exists else PackedByteArray()
	var early_mode_story_snapshot := campaign.get_data()
	var early_mode_revision := campaign.revision
	var early_mode_loadout_id := early_mode_owner.game_data.practice_loadout_id if early_mode_owner != null and early_mode_owner.game_data != null else ""
	player.global_position = early_practice_ring
	level._refresh_practice_loadout_hud(player)
	await _wait_frames(2)
	var early_starter_mode_button := level._practice_mode_buttons.get("starter") as Button
	var early_advanced_mode_button := level._practice_mode_buttons.get("advanced") as Button
	var early_practice_start_button := level._practice_start_button as Button
	var practice_settings_button := level._practice_settings_button as Button
	var early_rules_label := level._practice_loadout_status_label as Label
	var early_options_row := level._practice_loadout_options_row as HBoxContainer
	check("early READY defaults to a compact basic-practice row with a focusable settings control",
		level._practice_loadout_panel != null and level._practice_loadout_panel.visible
		and not level._practice_settings_expanded
		and practice_settings_button != null and practice_settings_button.is_visible_in_tree()
		and practice_settings_button.focus_mode == Control.FOCUS_ALL
		and practice_settings_button.text == "练习设置 +"
		and early_practice_start_button != null and early_practice_start_button.is_visible_in_tree()
		and early_practice_start_button.text == "开始基础对练"
		and early_starter_mode_button != null and not early_starter_mode_button.is_visible_in_tree()
		and early_advanced_mode_button != null and not early_advanced_mode_button.is_visible_in_tree()
		and early_rules_label != null and not early_rules_label.is_visible_in_tree()
		and early_options_row != null and not early_options_row.is_visible_in_tree()
		and level._practice_loadout_panel.is_in_group("frm_navigation_overlay_obstacle"))
	if practice_settings_button != null:
		practice_settings_button.pressed.emit()
	await _wait_frames(2)
	check("the real settings-button signal expands the early card and reveals gated rules and mode choices",
		level._practice_settings_expanded
		and practice_settings_button != null and practice_settings_button.text == "收起设置 −"
		and early_starter_mode_button != null and early_starter_mode_button.is_visible_in_tree()
		and early_advanced_mode_button != null and early_advanced_mode_button.is_visible_in_tree()
		and early_rules_label != null and early_rules_label.is_visible_in_tree()
		and early_rules_label.text.contains("双人各 8 生命")
		and early_rules_label.text.contains(level._input_action_binding("interact"))
		and early_options_row != null and not early_options_row.is_visible_in_tree()
		and early_advanced_mode_button.disabled)
	check("early Valley shows the basic-practice READY card with its 8-HP rule and selected starter mode",
		level._practice_loadout_panel != null and level._practice_loadout_panel.visible
		and level._practice_selected_mode == "starter"
		and level._practice_loadout_status_label.text.contains("双人各 8 生命")
		and level._practice_loadout_status_label.text.contains("不使用进阶配置")
		and early_starter_mode_button != null and early_starter_mode_button.text.contains("基础对练")
		and early_advanced_mode_button != null and early_advanced_mode_button.disabled
		and early_practice_start_button != null and early_practice_start_button.visible
		and early_practice_start_button.text == "开始基础对练"
		and early_practice_start_button.pressed.is_connected(Callable(level, "_start_selected_g08_practice")))
	var early_advanced_rejected := not level._select_g08_practice_mode("advanced")
	var early_mode_save_unchanged := FileAccess.file_exists(early_mode_save_path) == early_mode_save_exists \
		and (not early_mode_save_exists or FileAccess.get_file_as_bytes(early_mode_save_path) == early_mode_save_bytes)
	check("locked advanced mode is rejected and the local choice leaves the Host Save and chapter unchanged",
		early_advanced_rejected and level._practice_selected_mode == "starter"
		and campaign.get_data() == early_mode_story_snapshot and campaign.revision == early_mode_revision
		and early_mode_owner != null and early_mode_owner.game_data != null
		and early_mode_owner.game_data.practice_loadout_id == early_mode_loadout_id
		and early_mode_save_unchanged)
	if practice_settings_button != null:
		practice_settings_button.pressed.emit()
	await _wait_frames(2)
	check("the real settings-button signal returns the early READY card to compact mode without changing its rule snapshot",
		not level._practice_settings_expanded
		and practice_settings_button != null and practice_settings_button.text == "练习设置 +"
		and early_practice_start_button != null and early_practice_start_button.is_visible_in_tree()
		and early_practice_start_button.text == "开始基础对练"
		and early_starter_mode_button != null and not early_starter_mode_button.is_visible_in_tree()
		and early_advanced_mode_button != null and not early_advanced_mode_button.is_visible_in_tree()
		and early_rules_label != null and not early_rules_label.is_visible_in_tree()
		and early_options_row != null and not early_options_row.is_visible_in_tree()
		and early_rules_label.text.contains("双人各 8 生命")
		and early_rules_label.text.contains(level._input_action_binding("interact")))
	player.global_position = early_practice_origin
	check("early peaceful Valley keeps the HP, mana, and stamina readout visible before technique actions unlock",
		level._frm_controls_panel.visible and level._resource_label.visible
		and not level._technique_toggle_button.visible)
	check("first committed-treatment return uses the U4 treatment chapter and closes the one-time courtyard call route",
		campaign.chapter_id == "u4_frm_gc_li_chang_treatment"
		and campaign.has_flag("frm_poisoned_elder_call_received")
		and not level._route_is_open("poisoned_elder_call"))
	player.mana = player.max_mana * 0.35
	player.stamina = player.max_stamina * 0.35
	var pre_training_mana := player.mana
	var pre_training_stamina := player.stamina
	var pre_training_age_min := campaign.protagonist_age_min
	var pre_training_age_max := campaign.protagonist_age_max
	var pre_training_layer := campaign.changchun_gong_layer
	var pre_training_chapter := campaign.chapter_id
	var training_started := await _interact(level, "u4_wind_training")
	check("training starts only after the Host treatment receipt", training_started and requested_events.count("frm_event_wind_art_training") == 1)
	check("training prompt does not reveal future age or layer details",
		training_started and level.message_label.text.contains("开始术法训练")
		and not level.message_label.text.contains("Host")
		and not level.message_label.text.contains("CH0074")
		and not level.message_label.text.contains("十八岁")
		and not level.message_label.text.contains("第八层"))
	check("uncommitted training does not advance saved age, layer, techniques or resources",
		campaign.protagonist_age_min == pre_training_age_min
		and campaign.protagonist_age_max == pre_training_age_max
		and campaign.changchun_gong_layer == pre_training_layer
		and campaign.chapter_id == pre_training_chapter
		and not campaign.has_flag("frm_wind_art_training_completed")
		and not campaign.has_flag("frm_wind_art_unlocked")
		and not campaign.has_flag("frm_luo_yan_step_unlocked")
		and not campaign.has_flag("frm_fireball_unlocked")
		and player.mana < player.max_mana - 1.0
		and player.stamina < player.max_stamina - 1.0
		and player.mana <= pre_training_mana + 1.0
		and player.stamina <= pre_training_stamina + 1.0)
	var training_revision_before_host_commit := campaign.revision
	await _skip_current_story(level)
	var training_progression_committed := (
		level._host_story_event_committed("frm_event_wind_art_training", "frm.story.wind_art_training.completed")
		and campaign.has_flag("frm_wind_art_training_completed")
		and campaign.has_flag("frm_wind_art_unlocked")
		and campaign.has_flag("frm_luo_yan_step_unlocked")
		and campaign.has_flag("frm_fireball_unlocked")
		and campaign.protagonist_age_min == 18 and campaign.protagonist_age_max == 18
		and campaign.changchun_gong_layer == 8
		and is_equal_approx(player.mana, player.max_mana)
		and is_equal_approx(player.stamina, player.max_stamina))
	check("Host receipt advances age/layer and enables techniques with one training recovery", training_progression_committed)
	if not training_progression_committed:
		print("FRM_U4_TRAINING_DIAGNOSTIC host=", level._host_story_event_committed("frm_event_wind_art_training", "frm.story.wind_art_training.completed"),
			" age=", campaign.protagonist_age_min, "–", campaign.protagonist_age_max,
			" layer=", campaign.changchun_gong_layer,
			" resources=", player.mana, "/", player.max_mana, " · ", player.stamina, "/", player.max_stamina)
		_finish()
		return
	level._refresh_hud()
	check("the required Valley technique objectives keep their reachable action buttons expanded with resources visible",
		level._technique_toggle_button != null and level._technique_toggle_button.visible
		and level._technique_toggle_button.disabled and level._technique_toggle_button.text == "术法 −"
		and level._technique_top_row.visible and level._technique_controls.visible
		and level._resource_label.visible)
	var expanded_technique_card_height := level._frm_controls_panel.size.y
	player.mana = player.max_mana * 0.5
	player.stamina = player.max_stamina * 0.5
	var training_revision_before_receipt_reread := campaign.revision
	level._sync_u4_progress_from_host()
	check("re-reading a committed training receipt does not refill later spent resources",
		player.mana < player.max_mana - 1.0 and player.stamina < player.max_stamina - 1.0
		and campaign.revision == training_revision_before_receipt_reread)
	check("a new training Host receipt advances progression revision", campaign.revision > training_revision_before_host_commit)
	var available_mana := player.mana
	player.mana = 0.0
	var rejected_empty_mana := level.toggle_wind_art()
	check("an unavailable technique explains its actual mana restriction in the live HUD",
		not rejected_empty_mana and level.message_label.text.contains("灵力不足"))
	player.mana = available_mana
	level._refresh_hud()
	var ink_trial_requested := OS.get_environment("FRM_UI_INK_ART_TRIAL") == "1"
	var ink_trial_active := InkUi.enabled()
	var expected_technique_status_color := InkUi.INK if ink_trial_active else Color("d4c49c")
	check("ink trial darkens technique status on paper and default mode retains the original color",
		ink_trial_active == ink_trial_requested
		and level._technique_status_label.get_theme_color("font_color") == expected_technique_status_color
		and level._technique_status_label.text == "御风诀待命")
	var expected_feedback_color := InkUi.INK if ink_trial_active else Color("f0eedf")
	check("feedback copy follows the paper or native dark surface while the interaction fallback keeps its contrast",
		level.message_label.get_theme_color("font_color") == expected_feedback_color
		and (level._world_message_panel.get_theme_stylebox("panel") is StyleBoxTexture) == ink_trial_active
		and level.prompt_label.get_theme_color("font_color") == (InkUi.INK if ink_trial_active else Color("e8dfc6")))
	var wind_key_event := InputEventKey.new()
	wind_key_event.physical_keycode = KEY_W
	wind_key_event.pressed = true
	level._input(wind_key_event)
	var wind_start := level._wind_art_runtime.wind_art_active
	check("御风诀 activates through the integrated Host-gated player action", wind_start and level.get_wind_art_speed_multiplier() > 1.0 and level._wind_art_runtime.wind_art_active)
	var resource_copy_before_drain := level._resource_label.text
	await get_tree().create_timer(0.4).timeout
	check("the live combat HUD updates mana continuously while 御风诀 drains it",
		level._resource_label.text == level._resource_copy(player)
		and level._resource_label.text != resource_copy_before_drain
		and level._wind_art_session_active_seconds >= 0.3
		and level._technique_status_label.text.contains("御风诀运转"))
	# Training begins at its upper-right trigger, where the map boundary blocks
	# a right-facing step. Move into the known open practice area before testing
	# the keyboard route so this assertion measures key dispatch and step effect.
	player.global_position = level.to_global(Vector2(500, 300))
	await get_tree().physics_frame
	var step_origin := player.global_position
	var stamina_before := player.stamina
	player.facing = Vector2.RIGHT
	var step_key_event := InputEventKey.new()
	step_key_event.physical_keycode = KEY_R
	step_key_event.pressed = true
	level._input(step_key_event)
	var step_ok := player.global_position.x > step_origin.x and player.stamina < stamina_before
	check("R resolves to the Host technique ID and 罗烟步 moves to a collision-safe short destination, spends stamina, and refreshes the combat HUD",
		level._technique_for_keycode(KEY_R) == G08CultivationCombatAdapter.RO_YAN_STEP
		and step_ok and campaign.has_flag("frm_luo_yan_step_used")
		and level._resource_label.text == level._resource_copy(player))
	player.global_position = level.to_global(Vector2(720, 352))
	await get_tree().physics_frame
	var dummy_hp_before := level.dummy_health.hp if level.dummy_health != null else -1
	var fireball_ok := level.use_fireball_close_contact()
	check("近身火弹 reduces the actual training-dummy HUD and records its use", fireball_ok and dummy_hp_before > 0 and level.dummy_health.hp == dummy_hp_before - 3 and campaign.has_flag("frm_fireball_close_contact_used"))
	player.global_position = level.to_global(Vector2(500, 300))
	var remote_fireball_ok := level.use_fireball_close_contact()
	check("火弹术 rejects a remote target without further damage or mana spend", not remote_fireball_ok and level.dummy_health.hp == dummy_hp_before - 3)
	var wind_art_elapsed := level._wind_art_session_active_seconds
	var stop_wind_key_event := InputEventKey.new()
	stop_wind_key_event.physical_keycode = KEY_W
	stop_wind_key_event.pressed = true
	level._input(stop_wind_key_event)
	var wind_art_stopped := not level._wind_art_runtime.wind_art_active
	check("御风诀收势 reports the actual practice duration and cooldown",
		wind_art_stopped and level.message_label.text.contains("本次运转 %.1f 秒" % wind_art_elapsed)
		and level.message_label.text.contains("冷却")
		and not level.message_label.text.contains("适配"))
	check("all three performed techniques open the source-bounded night scout route", campaign.has_flag("frm_wind_art_used") and campaign.has_flag("frm_luo_yan_step_used") and campaign.has_flag("frm_fireball_close_contact_used") and level._route_is_open("caixia_infiltration"))
	level._refresh_hud()
	check("peaceful post-training Valley defaults to a compact resource card with a focusable technique expander",
		level._resource_label.visible and level._technique_toggle_button.visible
		and not level._technique_toggle_button.disabled
		and level._technique_toggle_button.focus_mode == Control.FOCUS_ALL
		and level._technique_toggle_button.text == "术法 +"
		and not level._technique_top_row.visible and not level._technique_controls.visible
		and level._frm_controls_panel.size.y < expanded_technique_card_height)
	level._toggle_technique_actions()
	check("the native expander exposes the same actions without changing their keyboard bindings",
		level._technique_toggle_button.text == "术法 −"
		and level._technique_top_row.visible and level._technique_controls.visible
		and level._frm_controls_panel.size.y == expanded_technique_card_height
		and level._technique_for_keycode(KEY_W) == G08CultivationCombatAdapter.WIND_ART
		and level._technique_for_keycode(KEY_R) == G08CultivationCombatAdapter.RO_YAN_STEP
		and level._technique_for_keycode(KEY_F) == G08CultivationCombatAdapter.FIREBALL)
	level._toggle_technique_actions()
	check("closing the expander hides only technique controls and leaves the live resource readout visible",
		level._technique_toggle_button.text == "术法 +"
		and not level._technique_top_row.visible and not level._technique_controls.visible
		and level._resource_label.visible)
	var previous_map_id := level.map_id
	level.map_id = "u3_frm_map_caixia_gate_cliff"
	level._refresh_hud()
	check("a peaceful late Cliff keeps the same resources and optional expander while hiding the four actions",
		level._resource_label.visible and level._technique_toggle_button.visible
		and not level._technique_toggle_button.disabled
		and not level._technique_top_row.visible and not level._technique_controls.visible)
	level.map_id = previous_map_id
	level._refresh_hud()
	var old_caixia_started := campaign.has_flag("frm_caixia_infiltration_started")
	var old_caixia_chapter := campaign.chapter_id
	var old_caixia_age_min := campaign.protagonist_age_min
	var old_caixia_age_max := campaign.protagonist_age_max
	var old_caixia_layer := campaign.changchun_gong_layer
	var old_caixia_last_map := campaign.last_map_id
	var old_caixia_revision := campaign.revision
	var caixia_host_save: SaveFileManager = DataManager.get_file_data()
	var caixia_host_quests: Dictionary = caixia_host_save.game_data.quest_state.duplicate(true)
	var caixia_host_activations: Dictionary = caixia_host_save.nps_activations.duplicate(true)
	caixia_host_save.nps_activations["frm_event_caixia_raid"] = {
		"event_id": "frm_event_caixia_raid",
		"status": "committed",
	}
	caixia_host_save.game_data.quest_state["frm.story.caixia_raid.completed"] = {
		"status": "completed",
		"activation_id": "frm_event_caixia_raid",
	}
	var original_caixia_route := level.transfers.get_node("Route_caixia_night_scout") as Transfer
	var original_caixia_route_parent := original_caixia_route.get_parent()
	original_caixia_route_parent.remove_child(original_caixia_route)
	var no_op_caixia_route := NoOpTransfer.new()
	no_op_caixia_route.name = "Route_caixia_night_scout"
	no_op_caixia_route.level_path = original_caixia_route.level_path
	no_op_caixia_route.destination_name = original_caixia_route.destination_name
	original_caixia_route_parent.add_child(no_op_caixia_route)
	var replay_route_requested := level._request_route("caixia_night_scout", "caixia_infiltration")
	original_caixia_route_parent.remove_child(no_op_caixia_route)
	no_op_caixia_route.free()
	original_caixia_route_parent.add_child(original_caixia_route)
	check("replaying the scouting route with a committed raid receipt preserves later chapter and player progression",
		replay_route_requested and campaign.has_flag("frm_caixia_infiltration_started")
		and campaign.chapter_id == old_caixia_chapter
		and campaign.protagonist_age_min == old_caixia_age_min
		and campaign.protagonist_age_max == old_caixia_age_max
		and campaign.changchun_gong_layer == old_caixia_layer)
	caixia_host_save.game_data.quest_state = caixia_host_quests
	caixia_host_save.nps_activations = caixia_host_activations
	campaign.set_flag("frm_caixia_infiltration_started", old_caixia_started)
	campaign.chapter_id = old_caixia_chapter
	campaign.protagonist_age_min = old_caixia_age_min
	campaign.protagonist_age_max = old_caixia_age_max
	campaign.changchun_gong_layer = old_caixia_layer
	campaign.last_map_id = old_caixia_last_map
	campaign.revision = old_caixia_revision
	var late_dummy_chapter := campaign.chapter_id
	var late_dummy_target := level._objective_target_id()
	var had_medicine_instruction := campaign.has_flag("frm_mo_medicine_instruction")
	campaign.set_flag("frm_mo_medicine_instruction")
	var completed_dummy_state := campaign.get_data().duplicate(true)
	var completed_dummy_host_quests: Dictionary = DataManager.get_file_data().game_data.quest_state.duplicate(true)
	var completed_dummy_event_log := requested_events.duplicate()
	var completed_dummy_repeat := await _interact(level, "dummy_practice")
	check("late E on completed early practice leaves the chapter, Host state, and night scout objective unchanged",
		not completed_dummy_repeat and campaign.chapter_id == late_dummy_chapter
		and level.message_label.text.contains("按当前主线继续，或使用已开放的练习")
		and campaign.get_data() == completed_dummy_state
		and DataManager.get_file_data().game_data.quest_state == completed_dummy_host_quests
		and requested_events == completed_dummy_event_log
		and late_dummy_target == "caixia_night_scout"
		and level._objective_target_id() == late_dummy_target)
	campaign.set_flag("frm_basic_dummy_practice", false)
	var missing_dummy_state := campaign.get_data().duplicate(true)
	var missing_dummy_host_quests: Dictionary = DataManager.get_file_data().game_data.quest_state.duplicate(true)
	var missing_dummy_event_log := requested_events.duplicate()
	var missing_dummy_repeat := await _interact(level, "dummy_practice")
	check("late E with a missing early-practice flag is refused without rewriting chapter, Host state, or target",
		not missing_dummy_repeat and not campaign.has_flag("frm_basic_dummy_practice")
		and level.message_label.text.contains("草人") and level.message_label.text.contains("早期")
		and campaign.chapter_id == late_dummy_chapter and campaign.get_data() == missing_dummy_state
		and DataManager.get_file_data().game_data.quest_state == missing_dummy_host_quests
		and requested_events == missing_dummy_event_log
		and level._objective_target_id() == late_dummy_target)
	campaign.set_flag("frm_basic_dummy_practice")
	if not had_medicine_instruction:
		campaign.set_flag("frm_mo_medicine_instruction", false)
	var prior_fireball_six_month_flag := campaign.has_flag("frm_six_months_later")
	var prior_fireball_manual_flag := campaign.has_flag("frm_last_two_layers_found")
	var prior_fireball_partial_flag := campaign.has_flag("frm_fireball_partial_success")
	var late_fireball_chapter := campaign.chapter_id
	var late_fireball_age_min := campaign.protagonist_age_min
	var late_fireball_age_max := campaign.protagonist_age_max
	var late_fireball_layer := campaign.changchun_gong_layer
	var late_fireball_target := level._objective_target_id()
	var late_fireball_host_quests: Dictionary = DataManager.get_file_data().game_data.quest_state.duplicate(true)
	var late_fireball_events := requested_events.duplicate()
	campaign.set_flag("frm_six_months_later")
	campaign.set_flag("frm_last_two_layers_found")
	campaign.set_flag("frm_fireball_partial_success", false)
	var late_fireball_practice := await _interact(level, "practice_fireball")
	check("late optional fireball practice records only its spell flag and preserves U4 progress",
		late_fireball_practice and campaign.has_flag("frm_fireball_partial_success")
		and campaign.chapter_id == late_fireball_chapter
		and campaign.protagonist_age_min == late_fireball_age_min
		and campaign.protagonist_age_max == late_fireball_age_max
		and campaign.changchun_gong_layer == late_fireball_layer
		and level._objective_target_id() == late_fireball_target
		and DataManager.get_file_data().game_data.quest_state == late_fireball_host_quests
		and requested_events == late_fireball_events)
	campaign.set_flag("frm_six_months_later", prior_fireball_six_month_flag)
	campaign.set_flag("frm_last_two_layers_found", prior_fireball_manual_flag)
	campaign.set_flag("frm_fireball_partial_success", prior_fireball_partial_flag)
	var practice_story_snapshot := campaign.get_data()
	var practice_xp_snapshot := _xp()
	var practice_quest_snapshot: Dictionary = DataManager.get_file_data().game_data.quest_state.duplicate(true)
	var practice_npc_snapshot: Dictionary = DataManager.get_file_data().game_data.npc_personal_state.duplicate(true)
	var practice_map_snapshot: Dictionary = DataManager.get_file_data().game_data.map_exploration_state.duplicate(true)
	var practice_owner: SaveFileManager = DataManager.get_file_data()
	var practice_inventory_snapshot := _inventory_signature(player)
	var practice_dummy_hp_snapshot := level.dummy_health.hp if level.dummy_health != null else -1
	var practice_weapon_snapshot := player.weapon
	var practice_base_damage := level._g08_combat_adapter.tuning.practice_strike_damage
	var practice_base_fireball_mana_cost := level._g08_combat_adapter.tuning.fireball_mana_cost
	player.global_position = level.to_global(level._target_by_id("g08_optional_practice").position)
	await _wait_frames(12)
	var practice_ring_position := level.to_global(level._target_by_id("g08_optional_practice").position)
	var selected_loadout_before_range_check := level._saved_g08_practice_loadout_id()
	player.global_position = practice_ring_position + Vector2(-150.0, 80.0)
	level._refresh_practice_loadout_hud(player)
	check("practice loadout stays hidden outside E range even while within the ring's recovery area",
		level._practice_loadout_panel != null and not level._practice_loadout_panel.visible
		and not level._practice_zone_near(player)
		and player.global_position.distance_to(practice_ring_position) < FRMWorldLevel.G08_OPTIONAL_PRACTICE_EXIT_RADIUS
		and str(level._nearest_target(true).get("id", "")) != "g08_optional_practice"
		and level._saved_g08_practice_loadout_id() == selected_loadout_before_range_check)
	player.global_position = practice_ring_position + Vector2(FRMWorldLevel.INTERACT_RANGE - 1.0, 0.0)
	level._refresh_practice_loadout_hud(player)
	check("practice loadout appears again inside the existing E interaction range",
		level._practice_loadout_panel.visible and level._practice_zone_near(player)
		and str(level._nearest_target(true).get("id", "")) == "g08_optional_practice"
		and level._saved_g08_practice_loadout_id() == selected_loadout_before_range_check)
	player.global_position = practice_ring_position
	level._refresh_practice_loadout_hud(player)
	check("CH0074 optional practice HUD is source-gated to the existing valley ring",
		level._practice_loadout_gate_open() and level._practice_zone_near(player)
		and level._practice_loadout_panel != null and level._practice_loadout_panel.visible)
	if practice_settings_button != null and not level._practice_settings_expanded:
		practice_settings_button.pressed.emit()
	await _wait_frames(2)
	var mature_advanced_mode_button := level._practice_mode_buttons.get("advanced") as Button
	check("mature profile still defaults to the basic 8-HP rules while advanced mode is available",
		level._practice_selected_mode == "starter"
		and level._practice_settings_expanded
		and practice_settings_button != null and practice_settings_button.is_visible_in_tree()
		and level._practice_start_button.text == "开始基础对练"
		and level._practice_loadout_status_label.text.contains("双人各 8 生命")
		and mature_advanced_mode_button != null and mature_advanced_mode_button.is_visible_in_tree()
		and not mature_advanced_mode_button.disabled)
	var mature_mode_save_path := SaveFileManager.get_save_file_path()
	var mature_mode_save_exists := FileAccess.file_exists(mature_mode_save_path)
	var mature_mode_save_bytes := FileAccess.get_file_as_bytes(mature_mode_save_path) if mature_mode_save_exists else PackedByteArray()
	var mature_mode_owner_loadout_id := practice_owner.game_data.practice_loadout_id
	var mature_mode_story_snapshot := campaign.get_data()
	var mature_mode_revision := campaign.revision
	var mature_mode_events := requested_events.duplicate()
	var advanced_mode_selected := level._select_g08_practice_mode("advanced")
	var mature_mode_save_unchanged := FileAccess.file_exists(mature_mode_save_path) == mature_mode_save_exists \
		and (not mature_mode_save_exists or FileAccess.get_file_as_bytes(mature_mode_save_path) == mature_mode_save_bytes)
	check("mature player can explicitly select advanced practice without persisting the mode or changing Host progress",
		advanced_mode_selected and level._practice_selected_mode == "advanced"
		and level._practice_loadout_status_label.text.contains("双人各 18 生命")
		and campaign.get_data() == mature_mode_story_snapshot and campaign.revision == mature_mode_revision
		and requested_events == mature_mode_events
		and practice_owner.game_data.practice_loadout_id == mature_mode_owner_loadout_id
		and mature_mode_save_unchanged)
	var legacy_basic_flag_present := campaign.flags.has("frm_basic_dummy_practice")
	var legacy_basic_flag_value: Variant = campaign.flags.get("frm_basic_dummy_practice", null)
	campaign.flags.erase("frm_basic_dummy_practice")
	level._practice_selected_mode = "starter"
	level._refresh_practice_loadout_hud(player)
	var legacy_starter_button := level._practice_mode_buttons.get("starter") as Button
	var legacy_advanced_button := level._practice_mode_buttons.get("advanced") as Button
	var legacy_advanced_fallback_worked := level._practice_selected_mode == "advanced" \
		and legacy_starter_button != null and legacy_starter_button.disabled \
		and legacy_advanced_button != null and not legacy_advanced_button.disabled \
		and level._practice_loadout_gate_open()
	var legacy_flag_absence_exercised := not campaign.flags.has("frm_basic_dummy_practice") \
		and not campaign.has_flag("frm_basic_dummy_practice")
	if legacy_basic_flag_present:
		campaign.flags["frm_basic_dummy_practice"] = legacy_basic_flag_value
	else:
		campaign.flags.erase("frm_basic_dummy_practice")
	var legacy_save_gate_restored := campaign.has_flag("frm_basic_dummy_practice") == bool(legacy_basic_flag_value) \
		and campaign.flags.has("frm_basic_dummy_practice") == legacy_basic_flag_present
	check("legacy advanced-only save remains eligible when its old basic-practice flag is absent",
		legacy_flag_absence_exercised and legacy_advanced_fallback_worked and legacy_save_gate_restored)
	level._practice_selected_mode = "starter"
	level._refresh_practice_loadout_hud(player)
	var advanced_mode_restored := level._select_g08_practice_mode("advanced")
	check("restoring the legacy basic flag keeps mature advanced selection usable",
		advanced_mode_restored and level._practice_selected_mode == "advanced"
		and campaign.has_flag("frm_basic_dummy_practice"))
	var impact_button := level._practice_loadout_buttons.get("impact_drill") as Button
	var fireball_breath_button := level._practice_loadout_buttons.get("fireball_breath") as Button
	check("practice loadout choices identify distinct unarmed and spell routes",
		impact_button != null and impact_button.tooltip_text.contains("徒手近战路线")
		and impact_button.tooltip_text.contains("A 徒手伤害 +2")
		and fireball_breath_button != null and fireball_breath_button.tooltip_text.contains("术法路线")
		and fireball_breath_button.tooltip_text.contains("F 火弹耗灵力 -2")
		and not fireball_breath_button.tooltip_text.contains("Host"))
	# Capture live resources immediately before selection; earlier movement/range
	# checks allow natural regeneration to run before the actual cost is paid.
	var practice_mana_before_selection := player.mana
	var practice_stamina_before_selection := player.stamina
	var practice_profile_selected := level._select_g08_practice_loadout(&"impact_drill")
	check("impact drill selection is a one-time bounded non-Canon choice persisted by Host",
		practice_profile_selected
		and practice_owner.game_data.get_valid_practice_loadout_id() == &"impact_drill"
		and is_equal_approx(player.stamina, practice_stamina_before_selection - 6.0)
		and is_equal_approx(player.mana, practice_mana_before_selection)
		and level._g08_combat_adapter.tuning.practice_strike_damage == practice_base_damage
		and practice_owner.game_data.quest_state == practice_quest_snapshot
		and campaign.get_data() == practice_story_snapshot
		and _xp() == practice_xp_snapshot
		and _inventory_signature(player) == practice_inventory_snapshot
		and player.weapon == practice_weapon_snapshot)
	var practice_stamina_after_selection := player.stamina
	player.stamina = 1.0
	level._refresh_practice_loadout_hud(player)
	check("paid practice preference stays selectable below its initial selection fee",
		not impact_button.disabled and impact_button.text.begins_with("✓ ")
		and level._select_g08_practice_loadout(&"impact_drill")
		and is_equal_approx(player.stamina, 1.0)
		and level.message_label.text.contains("不重复扣除选择成本")
		and level._g08_combat_adapter.tuning.practice_strike_damage == practice_base_damage
		and practice_owner.game_data.get_valid_practice_loadout_id() == &"impact_drill")
	player.stamina = practice_stamina_after_selection
	var prior_ui_text_scale := Globals.user_prefs.ui_text_scale if Globals.user_prefs != null else 1.0
	var prior_high_contrast := Globals.user_prefs.high_contrast_ui if Globals.user_prefs != null else false
	level.apply_accessibility_preferences(1.4, true)
	await _wait_frames(2)
	var mode_switch_profile := practice_owner.game_data.practice_loadout_id
	var mode_switch_save_path := SaveFileManager.get_save_file_path()
	var mode_switch_save_exists := FileAccess.file_exists(mode_switch_save_path)
	var mode_switch_save_bytes := FileAccess.get_file_as_bytes(mode_switch_save_path) if mode_switch_save_exists else PackedByteArray()
	var mode_switch_story := campaign.get_data().duplicate(true)
	var mode_switch_events := requested_events.duplicate()
	var mode_switch_hp := player.health_controller.hp
	var mode_switch_mana := player.mana
	var mode_switch_stamina := player.stamina
	var options_row := level._practice_loadout_options_row as HBoxContainer
	var clear_loadout_button := level._practice_clear_loadout_button as Button
	var advanced_panel_width_140 := level._practice_loadout_panel.size.x
	var advanced_panel_height_140 := level._practice_loadout_panel.size.y
	var saved_viewport_size: Vector2i = level.get_viewport().size
	level.get_viewport().size = Vector2i(640, 360)
	await _wait_frames(2)
	var compact_toggle_hp := player.health_controller.hp
	var compact_toggle_mana := player.mana
	var compact_toggle_stamina := player.stamina
	if practice_settings_button != null:
		practice_settings_button.pressed.emit()
	var compact_toggle_keeps_state := player.health_controller.hp == compact_toggle_hp \
		and player.mana == compact_toggle_mana and player.stamina == compact_toggle_stamina \
		and practice_owner.game_data.practice_loadout_id == mode_switch_profile \
		and campaign.get_data().duplicate(true) == mode_switch_story \
		and requested_events == mode_switch_events \
		and FileAccess.file_exists(mode_switch_save_path) == mode_switch_save_exists \
		and (not mode_switch_save_exists or FileAccess.get_file_as_bytes(mode_switch_save_path) == mode_switch_save_bytes)
	check("the real settings signal collapses the practice row without changing resources or saved state",
		not level._practice_settings_expanded
		and practice_settings_button != null and practice_settings_button.text == "练习设置 +"
		and compact_toggle_keeps_state)
	await _wait_frames(2)
	var compact_panel_rect_140 := level._practice_loadout_panel.get_global_rect()
	var compact_viewport_rect_140 := Rect2(Vector2.ZERO, level.get_viewport_rect().size)
	var compact_controls_fit_140 := practice_settings_button != null \
		and early_practice_start_button != null \
		and compact_panel_rect_140.encloses(practice_settings_button.get_global_rect()) \
		and compact_panel_rect_140.encloses(early_practice_start_button.get_global_rect())
	check("640x360 at 140% high contrast keeps the collapsed READY row narrow and in bounds",
		not level._practice_settings_expanded
		and practice_settings_button != null and practice_settings_button.text == "练习设置 +"
		and early_practice_start_button != null and early_practice_start_button.text == "开始进阶对练"
		and not early_starter_mode_button.is_visible_in_tree() and not early_advanced_mode_button.is_visible_in_tree()
		and not level._practice_loadout_status_label.is_visible_in_tree()
		and not options_row.is_visible_in_tree()
		and compact_viewport_rect_140.encloses(compact_panel_rect_140)
		and compact_controls_fit_140
		and level._practice_loadout_panel.size.x < advanced_panel_width_140
		and level._practice_loadout_panel.size.x <= 320.0)
	var expanded_toggle_hp := player.health_controller.hp
	var expanded_toggle_mana := player.mana
	var expanded_toggle_stamina := player.stamina
	if practice_settings_button != null:
		practice_settings_button.pressed.emit()
	var expanded_toggle_keeps_state := player.health_controller.hp == expanded_toggle_hp \
		and player.mana == expanded_toggle_mana and player.stamina == expanded_toggle_stamina \
		and practice_owner.game_data.practice_loadout_id == mode_switch_profile \
		and campaign.get_data().duplicate(true) == mode_switch_story \
		and requested_events == mode_switch_events \
		and FileAccess.file_exists(mode_switch_save_path) == mode_switch_save_exists \
		and (not mode_switch_save_exists or FileAccess.get_file_as_bytes(mode_switch_save_path) == mode_switch_save_bytes)
	check("opening settings again does not change resources or saved state",
		level._practice_settings_expanded and expanded_toggle_keeps_state)
	level.get_viewport().size = saved_viewport_size
	await _wait_frames(2)
	check("restoring the normal viewport keeps expanded advanced choices available",
		level._practice_settings_expanded
		and early_starter_mode_button.is_visible_in_tree()
		and early_advanced_mode_button.is_visible_in_tree()
		and practice_settings_button != null and practice_settings_button.text == "收起设置 −")
	var starter_switch_hp := player.health_controller.hp
	var starter_switch_mana := player.mana
	var starter_switch_stamina := player.stamina
	var switch_to_starter := level._select_g08_practice_mode("starter")
	var starter_switch_keeps_state := player.health_controller.hp == starter_switch_hp \
		and player.mana == starter_switch_mana and player.stamina == starter_switch_stamina \
		and practice_owner.game_data.practice_loadout_id == mode_switch_profile \
		and campaign.get_data() == mode_switch_story and requested_events == mode_switch_events \
		and FileAccess.file_exists(mode_switch_save_path) == mode_switch_save_exists \
		and (not mode_switch_save_exists or FileAccess.get_file_as_bytes(mode_switch_save_path) == mode_switch_save_bytes)
	await _wait_frames(2)
	var starter_panel_height := level._practice_loadout_panel.size.y
	var starter_options_hidden := options_row != null and not options_row.is_visible_in_tree() \
		and clear_loadout_button != null and not clear_loadout_button.is_visible_in_tree()
	for option_button: Button in level._practice_loadout_buttons.values():
		starter_options_hidden = starter_options_hidden and not option_button.is_visible_in_tree()
	var starter_mode_controls_remain := (level._practice_mode_buttons.get("starter") as Button).is_visible_in_tree() \
		and (level._practice_mode_buttons.get("advanced") as Button).is_visible_in_tree() \
		and level._practice_start_button.is_visible_in_tree()
	check("starter hides advanced-only options and shrinks its READY panel at 140% high contrast without changing saved preference or entry state",
		switch_to_starter and level._practice_selected_mode == "starter" and starter_options_hidden \
		and starter_mode_controls_remain and starter_panel_height < advanced_panel_height_140 and starter_switch_keeps_state \
		and level._practice_loadout_status_label.get_theme_font_size("font_size") >= 12 \
		and level._practice_loadout_status_label.get_theme_color("font_color") == Color("fffdf3"))
	var advanced_switch_hp := player.health_controller.hp
	var advanced_switch_mana := player.mana
	var advanced_switch_stamina := player.stamina
	var switch_to_advanced := level._select_g08_practice_mode("advanced")
	var advanced_switch_keeps_state := player.health_controller.hp == advanced_switch_hp \
		and player.mana == advanced_switch_mana and player.stamina == advanced_switch_stamina \
		and practice_owner.game_data.practice_loadout_id == mode_switch_profile \
		and campaign.get_data() == mode_switch_story and requested_events == mode_switch_events \
		and FileAccess.file_exists(mode_switch_save_path) == mode_switch_save_exists \
		and (not mode_switch_save_exists or FileAccess.get_file_as_bytes(mode_switch_save_path) == mode_switch_save_bytes)
	await _wait_frames(2)
	var advanced_panel_rect := level._practice_loadout_panel.get_global_rect()
	var advanced_options_rect := options_row.get_global_rect() if options_row != null else Rect2()
	var advanced_in_viewport := Rect2(Vector2.ZERO, level.get_viewport_rect().size).encloses(advanced_panel_rect)
	var advanced_options_fit := advanced_panel_rect.encloses(advanced_options_rect)
	var impact_option_button := level._practice_loadout_buttons.get("impact_drill") as Button
	check("advanced mode restores its saved option row and checked profile within the 140% high-contrast viewport without charging or saving again",
		switch_to_advanced and level._practice_selected_mode == "advanced" \
		and options_row != null and options_row.is_visible_in_tree() \
		and clear_loadout_button != null and clear_loadout_button.is_visible_in_tree() \
		and impact_option_button != null and impact_option_button.is_visible_in_tree() \
		and impact_option_button.text.begins_with("✓ ") \
		and level._practice_loadout_panel.size.y > starter_panel_height \
		and advanced_in_viewport and advanced_options_fit and advanced_switch_keeps_state)
	level.apply_accessibility_preferences(prior_ui_text_scale, prior_high_contrast)
	await _wait_frames(2)
	check("optional Host-confirmed practice ring starts after CH0074 without a new story event",
		await _interact(level, "g08_optional_practice")
		and level._g08_practice_encounter != null and level._g08_practice_encounter.active
		and level._g08_combat_adapter != null
		and level._g08_loadout_session_bound
		and level._g08_combat_adapter.tuning.practice_strike_damage == practice_base_damage + 2
		and player.stamina >= practice_stamina_after_selection
		and level._g08_combat_adapter.unlocked_techniques.size() == 3
		and requested_events == ["frm_event_li_chang_treatment", "frm_event_wind_art_training"])
	var saved_mode_before_active_switch := practice_owner.game_data.practice_loadout_id
	check("active advanced encounter rejects a switch to basic without changing the saved loadout",
		not level._select_g08_practice_mode("starter")
		and level._practice_selected_mode == "advanced"
		and level._g08_practice_encounter != null and level._g08_practice_encounter.active
		and practice_owner.game_data.practice_loadout_id == saved_mode_before_active_switch)
	var active_start_button := level._practice_start_button as Button
	var active_start_save_path := SaveFileManager.get_save_file_path()
	var active_start_save_exists := FileAccess.file_exists(active_start_save_path)
	var active_start_save_bytes := FileAccess.get_file_as_bytes(active_start_save_path) if active_start_save_exists else PackedByteArray()
	var active_start_story_snapshot := campaign.get_data()
	var active_start_events_snapshot := requested_events.duplicate()
	var active_encounter_before_stale_start := level._g08_practice_encounter
	if practice_settings_button != null:
		practice_settings_button.pressed.emit()
	if active_start_button != null:
		active_start_button.pressed.emit()
	await _wait_frames(2)
	var active_start_save_unchanged := FileAccess.file_exists(active_start_save_path) == active_start_save_exists \
		and (not active_start_save_exists or FileAccess.get_file_as_bytes(active_start_save_path) == active_start_save_bytes)
	check("a stale READY start signal cannot restart an active bout or change Save/story state",
		active_start_button != null and level._g08_practice_encounter == active_encounter_before_stale_start
		and level._g08_practice_encounter.active and level._practice_selected_mode == "advanced"
		and not level._practice_settings_expanded
		and practice_settings_button != null and not practice_settings_button.is_visible_in_tree()
		and practice_owner.game_data.practice_loadout_id == saved_mode_before_active_switch
		and campaign.get_data() == active_start_story_snapshot
		and requested_events == active_start_events_snapshot and active_start_save_unchanged)
	level._refresh_hud()
	check("optional advanced sparring keeps a reachable expander without forcing actions over opponents",
		level._technique_toggle_button.visible and not level._technique_toggle_button.disabled
		and level._technique_toggle_button.focus_mode == Control.FOCUS_ALL
		and level._technique_toggle_button.text == "术法 +"
		and not level._technique_top_row.visible and not level._technique_controls.visible
		and level._resource_label.visible)
	level._toggle_technique_actions()
	check("optional drill actions remain reachable through the existing expander",
		level._technique_top_row.visible and level._technique_controls.visible
		and level._technique_for_keycode(KEY_W) == G08CultivationCombatAdapter.WIND_ART
		and level._technique_for_keycode(KEY_R) == G08CultivationCombatAdapter.RO_YAN_STEP
		and level._technique_for_keycode(KEY_F) == G08CultivationCombatAdapter.FIREBALL)
	level._toggle_technique_actions()
	check("collapsing drill actions preserves the encounter and resource HUD",
		level._g08_practice_encounter.active and level._resource_label.visible
		and not level._technique_top_row.visible and not level._technique_controls.visible)
	var practice_encounter := level._g08_practice_encounter
	var practice_objective_label := practice_encounter.find_child("PracticeObjectiveLabel", true, false) as Label if practice_encounter != null else null
	var practice_dummy_panel := level.dummy.find_child("TrainingTargetPanel", true, false) as Control
	var opening_target_direction := player.global_position.direction_to(practice_encounter.enemies[0].global_position) if practice_encounter != null and not practice_encounter.enemies.is_empty() else Vector2.ZERO
	check("advanced sparring moves Han to its safe marker and shows distance, facing, and attack-range guidance",
		practice_encounter != null and player.global_position.is_equal_approx(practice_encounter.player_spawn.global_position)
		and player.facing.dot(opening_target_direction) > 0.99
		and practice_objective_label != null and practice_objective_label.visible
		and practice_objective_label.text.contains("距")
		and practice_objective_label.text.contains("50px")
		and practice_dummy_panel != null and not practice_dummy_panel.visible)
	var practice_spawn_distance := player.global_position.distance_to(practice_encounter.enemies[0].global_position) if practice_encounter != null else INF
	var viewport_640x400 := Vector2(640.0, 400.0)
	var practice_camera := level.get_node_or_null("GameCamera2D") as Camera2D
	var practice_zoom := practice_camera.zoom if practice_camera != null else Vector2.ONE
	var world_bounds := FRMWorldGeometry.PLAYABLE_BOUNDS
	var practice_camera_center := Vector2(
		clampf(player.global_position.x, world_bounds.position.x + viewport_640x400.x / (2.0 * practice_zoom.x), world_bounds.end.x - viewport_640x400.x / (2.0 * practice_zoom.x)),
		clampf(player.global_position.y, world_bounds.position.y + viewport_640x400.y / (2.0 * practice_zoom.y), world_bounds.end.y - viewport_640x400.y / (2.0 * practice_zoom.y)))
	var practice_player_screen := viewport_640x400 * 0.5 + (player.global_position - practice_camera_center) * practice_zoom
	var practice_enemy_screen := viewport_640x400 * 0.5 \
		+ (practice_encounter.enemies[0].global_position - practice_camera_center) * practice_zoom if practice_encounter != null else Vector2.INF
	check("advanced practice begins in attack range and both actors fit above the 640x400 HUD bar",
		practice_encounter != null and practice_spawn_distance <= 50.0
		and practice_player_screen.y >= 0.0 and practice_player_screen.y + 28.0 < 338.0
		and practice_enemy_screen.y >= 0.0 and practice_enemy_screen.y + 24.0 < 338.0)
	var first_practice_entry_hp := int(level._g08_practice_player_resource_snapshot.get("hp", -1))
	var first_practice_entry_mana := float(level._g08_practice_player_resource_snapshot.get("mana", -1.0))
	var first_practice_entry_stamina := float(level._g08_practice_player_resource_snapshot.get("stamina", -1.0))
	var active_practice_snapshot := level._g08_practice_player_resource_snapshot.duplicate(true)
	var snapshot_probe_hp := player.health_controller.hp
	var snapshot_probe_mana := player.mana
	var snapshot_probe_stamina := player.stamina
	var invalid_resource_snapshots: Array[Dictionary] = []
	var missing_owner_snapshot: Dictionary = active_practice_snapshot.duplicate(true)
	missing_owner_snapshot.erase("player_instance_id")
	invalid_resource_snapshots.append({"label": "snapshot rejects missing player identity", "snapshot": missing_owner_snapshot})
	var wrong_owner_snapshot: Dictionary = active_practice_snapshot.duplicate(true)
	wrong_owner_snapshot["player_instance_id"] = player.get_instance_id() + 1
	invalid_resource_snapshots.append({"label": "snapshot rejects a different player identity", "snapshot": wrong_owner_snapshot})
	var nonnumeric_owner_snapshot: Dictionary = active_practice_snapshot.duplicate(true)
	nonnumeric_owner_snapshot["player_instance_id"] = str(player.get_instance_id())
	invalid_resource_snapshots.append({"label": "snapshot rejects a nonnumeric player identity", "snapshot": nonnumeric_owner_snapshot})
	var missing_hp_snapshot: Dictionary = active_practice_snapshot.duplicate(true)
	missing_hp_snapshot.erase("hp")
	invalid_resource_snapshots.append({"label": "same-player snapshot rejects missing HP", "snapshot": missing_hp_snapshot})
	var missing_mana_snapshot: Dictionary = active_practice_snapshot.duplicate(true)
	missing_mana_snapshot.erase("mana")
	invalid_resource_snapshots.append({"label": "same-player snapshot rejects missing mana", "snapshot": missing_mana_snapshot})
	var missing_stamina_snapshot: Dictionary = active_practice_snapshot.duplicate(true)
	missing_stamina_snapshot.erase("stamina")
	invalid_resource_snapshots.append({"label": "same-player snapshot rejects missing stamina", "snapshot": missing_stamina_snapshot})
	var zero_hp_snapshot: Dictionary = active_practice_snapshot.duplicate(true)
	zero_hp_snapshot["hp"] = 0
	invalid_resource_snapshots.append({"label": "same-player snapshot rejects zero entry HP", "snapshot": zero_hp_snapshot})
	var excessive_hp_snapshot: Dictionary = active_practice_snapshot.duplicate(true)
	excessive_hp_snapshot["hp"] = player.health_controller.max_hp + 1
	invalid_resource_snapshots.append({"label": "same-player snapshot rejects HP above maximum", "snapshot": excessive_hp_snapshot})
	var excessive_mana_snapshot: Dictionary = active_practice_snapshot.duplicate(true)
	excessive_mana_snapshot["mana"] = player.max_mana + 1.0
	invalid_resource_snapshots.append({"label": "same-player snapshot rejects mana above maximum", "snapshot": excessive_mana_snapshot})
	var negative_mana_snapshot: Dictionary = active_practice_snapshot.duplicate(true)
	negative_mana_snapshot["mana"] = -0.01
	invalid_resource_snapshots.append({"label": "same-player snapshot rejects negative mana", "snapshot": negative_mana_snapshot})
	var excessive_stamina_snapshot: Dictionary = active_practice_snapshot.duplicate(true)
	excessive_stamina_snapshot["stamina"] = player.max_stamina + 1.0
	invalid_resource_snapshots.append({"label": "same-player snapshot rejects stamina above maximum", "snapshot": excessive_stamina_snapshot})
	var negative_stamina_snapshot: Dictionary = active_practice_snapshot.duplicate(true)
	negative_stamina_snapshot["stamina"] = -0.01
	invalid_resource_snapshots.append({"label": "same-player snapshot rejects negative stamina", "snapshot": negative_stamina_snapshot})
	var nonnumeric_hp_snapshot: Dictionary = active_practice_snapshot.duplicate(true)
	nonnumeric_hp_snapshot["hp"] = "invalid"
	invalid_resource_snapshots.append({"label": "same-player snapshot rejects nonnumeric HP", "snapshot": nonnumeric_hp_snapshot})
	var nonnumeric_mana_snapshot: Dictionary = active_practice_snapshot.duplicate(true)
	nonnumeric_mana_snapshot["mana"] = "invalid"
	invalid_resource_snapshots.append({"label": "same-player snapshot rejects nonnumeric mana", "snapshot": nonnumeric_mana_snapshot})
	var nonnumeric_stamina_snapshot: Dictionary = active_practice_snapshot.duplicate(true)
	nonnumeric_stamina_snapshot["stamina"] = "invalid"
	invalid_resource_snapshots.append({"label": "same-player snapshot rejects nonnumeric stamina", "snapshot": nonnumeric_stamina_snapshot})
	var nonfinite_stamina_snapshot: Dictionary = active_practice_snapshot.duplicate(true)
	nonfinite_stamina_snapshot["stamina"] = INF
	invalid_resource_snapshots.append({"label": "same-player snapshot rejects nonfinite stamina", "snapshot": nonfinite_stamina_snapshot})
	for invalid_case: Dictionary in invalid_resource_snapshots:
		level._g08_practice_player_resource_snapshot = invalid_case["snapshot"]
		check(String(invalid_case["label"]),
			not level._g08_practice_resource_snapshot_is_valid_for(player)
			and not level._restore_g08_practice_player_resources(player)
			and player.health_controller.hp == snapshot_probe_hp
			and is_equal_approx(player.mana, snapshot_probe_mana)
			and is_equal_approx(player.stamina, snapshot_probe_stamina))
	level._g08_practice_player_resource_snapshot = active_practice_snapshot.duplicate(true)
	check("the intact captured entry snapshot remains valid after malformed probes",
		level._g08_practice_resource_snapshot_is_valid_for(player)
		and level._g08_practice_player_resource_snapshot == active_practice_snapshot
		and player.health_controller.hp == snapshot_probe_hp
		and is_equal_approx(player.mana, snapshot_probe_mana)
		and is_equal_approx(player.stamina, snapshot_probe_stamina))
	level._refresh_practice_loadout_hud(player)
	check("active sparring hides the loadout overlay without changing the saved choice or resource snapshot",
		level._practice_loadout_panel != null and not level._practice_loadout_panel.visible
		and not level._practice_settings_expanded
		and practice_settings_button != null and not practice_settings_button.is_visible_in_tree()
		and level._saved_g08_practice_loadout_id() == &"impact_drill"
		and level._g08_practice_player_resource_snapshot == active_practice_snapshot
		and campaign.get_data() == practice_story_snapshot
		and practice_owner.game_data.quest_state == practice_quest_snapshot)
	check("valley encounter home anchors are captured after the Host path places the scene",
		practice_encounter.enemies[0]._spawn_position.is_equal_approx(practice_encounter.to_global(Vector2(-28.0, -14.0)))
		and practice_encounter.enemies[1]._spawn_position.is_equal_approx(practice_encounter.to_global(Vector2(56.0, -14.0))))
	var practice_start_events: Array[int] = [1]
	var practice_retry_events: Array[int] = [0]
	var practice_end_events: Array[int] = [0]
	var practice_end_resource_snapshots: Array[Dictionary] = []
	var practice_resolution_requests: Array[Dictionary] = []
	practice_encounter.practice_started.connect(func(_encounter_id: StringName) -> void: practice_start_events[0] += 1)
	practice_encounter.practice_retry_completed.connect(func(_retry_id: int) -> void: practice_retry_events[0] += 1)
	practice_encounter.practice_resolution_requested.connect(func(request: Dictionary) -> void:
		practice_resolution_requests.append(request.duplicate(true)))
	# FRMWorldLevel's earlier-connected listener restores resources during this signal.
	# Capture at that boundary so normal regeneration after an awaited frame cannot fake a recovery failure.
	practice_encounter.practice_ended.connect(func(_encounter_id: StringName, reason: StringName) -> void:
		if reason == &"resolved":
			practice_end_resource_snapshots.append({
				"hp": player.health_controller.hp,
				"mana": player.mana,
				"stamina": player.stamina,
			})
			practice_end_events[0] += 1)
	for enemy: G08PracticeEnemy in practice_encounter.enemies:
		enemy.combat_brain.disabled = false
		enemy.combat_brain.set_physics_process(false)
		enemy.reset_for_retry()
	var practice_enemy := practice_encounter.enemies[0]
	var practice_skirmisher: G08PracticeEnemy = practice_encounter.enemies[1] if practice_encounter.enemies.size() > 1 else null
	check("normal CH0074 practice encounter loads distinct melee and ranged tactics",
		practice_encounter.enemies.size() == 2
		and practice_enemy.tuning.attack_style == "melee"
		and practice_enemy.tuning.attack_pattern == "sweep"
		and practice_skirmisher != null
		and practice_skirmisher.tuning.attack_style == "ranged"
		and practice_skirmisher.tuning.attack_pattern == "fan_volley")
	practice_enemy.global_position = player.global_position + Vector2(-26.0, 0.0)
	practice_enemy.target = player
	practice_enemy.facing = Vector2.RIGHT
	await get_tree().physics_frame
	practice_enemy._tick_chase()
	check("melee opponent responds to close approach with a readable sweep telegraph",
		practice_enemy.combat_brain.current_state.name == "telegraph"
		and practice_enemy.attack_cue_label.visible
		and practice_enemy.attack_cue_label.text.contains("横扫")
		and practice_enemy.attack_collision_shape.shape is RectangleShape2D)
	practice_enemy.reset_for_retry()
	practice_enemy.combat_brain.disabled = true
	if practice_skirmisher != null:
		practice_skirmisher.global_position = player.global_position + Vector2(0.0, -100.0)
		practice_skirmisher.target = player
		practice_skirmisher.facing = Vector2.DOWN
		await get_tree().physics_frame
		practice_skirmisher._tick_chase()
		check("ranged opponent responds with a clearly named fan-volley telegraph",
			practice_skirmisher.combat_brain.current_state.name == "telegraph"
			and practice_skirmisher.attack_cue_label.visible
			and practice_skirmisher.attack_cue_label.text.contains("扇形飞弹")
			and practice_skirmisher.attack_cue_label.text.contains("R 侧移避弹")
			and practice_skirmisher.tuning.volley_projectile_count == 3)
		practice_skirmisher.reset_for_retry()
		practice_skirmisher.combat_brain.disabled = true
	TranslationServer.set_locale("en")
	check("advanced practice HUD explains the H recovery choice and its resource costs in English",
		level._world_controls_copy().contains("H breathe during practice (uses mana and stamina)"))
	TranslationServer.set_locale("it")
	check("advanced practice HUD explains the H recovery choice and its resource costs in Italian",
		level._world_controls_copy().contains("H respira durante l'allenamento (consuma mana e resistenza)"))
	TranslationServer.set_locale("en")
	player.health_controller.hp = player.health_controller.max_hp - 4
	player.health_controller.clear_recovery_invulnerability()
	player.mana = level._g08_combat_adapter.tuning.practice_breath_mana_cost - 1.0
	player.stamina = 40.0
	var breath_hp_before := player.health_controller.hp
	var breath_stamina_before := player.stamina
	var low_mana_event := InputEventKey.new()
	low_mana_event.physical_keycode = KEY_H
	low_mana_event.pressed = true
	level._input(low_mana_event)
	check("H recovery refuses low mana and leaves HP and stamina unchanged",
		player.health_controller.hp == breath_hp_before
		and player.mana == level._g08_combat_adapter.tuning.practice_breath_mana_cost - 1.0
		and player.stamina == breath_stamina_before
		and level.message_label.text.contains("灵力不足"))
	player.mana = 40.0
	player.stamina = level._g08_combat_adapter.tuning.practice_breath_stamina_cost - 1.0
	var breath_mana_before := player.mana
	var low_stamina_event := InputEventKey.new()
	low_stamina_event.physical_keycode = KEY_H
	low_stamina_event.pressed = true
	level._input(low_stamina_event)
	check("H recovery refuses low stamina without charging mana",
		player.health_controller.hp == breath_hp_before
		and player.mana == breath_mana_before
		and player.stamina == level._g08_combat_adapter.tuning.practice_breath_stamina_cost - 1.0
		and level.message_label.text.contains("体力不足"))
	player.mana = 40.0
	player.stamina = 40.0
	var recovery_mana_before := player.mana
	var recovery_stamina_before := player.stamina
	var breath_event := InputEventKey.new()
	breath_event.physical_keycode = KEY_H
	breath_event.pressed = true
	level._input(breath_event)
	check("H performs the normal CH0074 practice recovery and spends both live resources",
		player.health_controller.hp == breath_hp_before + level._g08_combat_adapter.tuning.practice_breath_hp
		and is_equal_approx(player.mana, recovery_mana_before - level._g08_combat_adapter.tuning.practice_breath_mana_cost)
		and is_equal_approx(player.stamina, recovery_stamina_before - level._g08_combat_adapter.tuning.practice_breath_stamina_cost)
		and level.message_label.text.contains("仅影响本场练习"))
	check("practice recovery leaves Host story, XP, quest, and inventory untouched",
		campaign.get_data() == practice_story_snapshot
		and _xp() == practice_xp_snapshot
		and DataManager.get_file_data().game_data.quest_state == practice_quest_snapshot
		and _inventory_signature(player) == practice_inventory_snapshot)
	player.health_controller.hp = first_practice_entry_hp - 1
	player.mana = maxf(0.0, first_practice_entry_mana - 7.0)
	player.stamina = maxf(0.0, first_practice_entry_stamina - 9.0)
	var live_practice_resources := {
		"hp": player.health_controller.hp,
		"mana": player.mana,
		"stamina": player.stamina,
	}
	var practice_save_result := DataManager.save_game()
	var practice_save := SaveFileManager.load_save_file() as SaveFileManager
	var persisted_practice_player: DataPlayer = practice_save.player_data.get(1) if practice_save != null else null
	check("saving during active practice persists the entry resource baseline instead of temporary combat costs",
		practice_save_result == OK and persisted_practice_player != null
		and persisted_practice_player.hp == first_practice_entry_hp
		and is_equal_approx(persisted_practice_player.mana, first_practice_entry_mana)
		and is_equal_approx(persisted_practice_player.stamina, first_practice_entry_stamina))
	check("save snapshot isolation leaves the live practice HP and resources unchanged",
		player.health_controller.hp == int(live_practice_resources["hp"])
		and is_equal_approx(player.mana, float(live_practice_resources["mana"]))
		and is_equal_approx(player.stamina, float(live_practice_resources["stamina"])))
	player.health_controller.hp = player.health_controller.max_hp - 1
	var recovery_mana_after := player.mana
	var recovery_stamina_after := player.stamina
	var cooldown_event := InputEventKey.new()
	cooldown_event.physical_keycode = KEY_H
	cooldown_event.pressed = true
	level._input(cooldown_event)
	check("immediate repeat H reports cooldown and spends nothing",
		player.mana == recovery_mana_after and player.stamina == recovery_stamina_after
		and player.health_controller.hp == player.health_controller.max_hp - 1
		and level.message_label.text.contains("调息尚未完成"))
	practice_enemy.global_position = level.to_global(Vector2(590, 454))
	player.global_position = practice_enemy.global_position - Vector2(25, 0)
	player.facing = Vector2.RIGHT
	var fireball_hp_before := practice_enemy.health_controller.hp
	var fireball_mana_before := player.mana
	var fireball_damage := level._g08_combat_adapter.tuning.fireball_damage
	var fireball_event := InputEventKey.new()
	fireball_event.physical_keycode = KEY_F
	fireball_event.pressed = true
	level._input(fireball_event)
	await _wait_frames(5)
	check("Host-unlocked F fireball damages the live CH0074 opponent and spends mana through normal world input",
		practice_enemy.health_controller.hp == fireball_hp_before - fireball_damage
		and player.mana < fireball_mana_before
		and player.mana <= fireball_mana_before - level._g08_combat_adapter.tuning.fireball_mana_cost + 0.5
		and level.message_label.text.contains("火弹术命中")
		and level.message_label.text.contains("%d 点伤害" % fireball_damage))
	check("real fireball practice remains observation-only with no story, quest, XP, or inventory grant",
		campaign.get_data() == practice_story_snapshot
		and _xp() == practice_xp_snapshot
		and DataManager.get_file_data().game_data.quest_state == practice_quest_snapshot
		and _inventory_signature(player) == practice_inventory_snapshot
		and level.message_label.text.contains("不授予奖励或主线进度"))
	await _wait_frames(18)
	level._on_g08_practice_player_action("attack")
	practice_enemy.hit_received.emit(player, 3, &"weapon")
	level._on_g08_practice_player_action("")
	check("normal practice weapon hit feedback identifies the weapon action",
		level.message_label.text.contains("武器攻击命中"))
	var practice_hp_before := practice_enemy.health_controller.hp
	var expected_practice_damage := level._g08_combat_adapter.tuning.practice_strike_damage
	var attack_event := InputEventKey.new()
	attack_event.physical_keycode = KEY_A
	attack_event.pressed = true
	level._input(attack_event)
	await _wait_frames(3)
	check("Host-mounted A practice strike damages the live opponent through its hitbox",
		player.weapon == null
		and practice_enemy.health_controller.hp == practice_hp_before - expected_practice_damage
		and level.message_label.text.contains("A 攻击命中"))
	await _wait_frames(18)
	practice_enemy.combat_brain.disabled = true
	practice_enemy.set_physics_process(false)
	practice_enemy.reset_for_retry()
	practice_enemy.attack_cooldown_timer.stop()
	player.global_position = practice_encounter.player_spawn.global_position
	player.velocity = Vector2.ZERO
	player.input_enabled = true
	player.health_controller.immortal = false
	player.health_controller.clear_recovery_invulnerability()
	practice_enemy.global_position = player.global_position + Vector2(26.0, 0.0)
	practice_enemy.velocity = Vector2.ZERO
	practice_enemy.target = player
	practice_enemy.face_towards(player.global_position)
	await _wait_frames(2)
	practice_enemy.combat_brain.disabled = false
	practice_enemy.combat_brain.enable_state_by_name("telegraph")
	practice_enemy.combat_brain.disabled = true
	practice_enemy._phase_elapsed = practice_enemy.tuning.windup_seconds - 0.03
	var counter_open_hp := practice_enemy.health_controller.hp
	var counter_step_start := player.global_position
	var counter_step_stamina := player.stamina
	var counter_step_hp := player.health_controller.hp
	Input.action_press("move_up")
	var ro_yan_input := InputEventKey.new()
	ro_yan_input.physical_keycode = KEY_R
	ro_yan_input.pressed = true
	level._input(ro_yan_input)
	Input.action_release("move_up")
	await get_tree().physics_frame
	practice_enemy._begin_strike()
	await _wait_frames(10)
	var counter_window_open := level._g08_combat_adapter.counter_window_remaining > 0.0 \
		and level._g08_combat_adapter._counter_target == practice_enemy
	var counter_target_distance_after_dodge := player.global_position.distance_to(practice_enemy.global_position)
	check("arrow-key R evades the live sweep and opens a readable timed A counter window",
		level.message_label.text.contains("金色倒计时")
		and counter_window_open
		and practice_enemy.counter_cue_label != null and practice_enemy.counter_cue_label.visible
		and practice_enemy.counter_cue_label.text.contains("A 反击")
		and counter_step_start.y - player.global_position.y >= 18.0
		and player.stamina < counter_step_stamina
		and practice_enemy.health_controller.hp == counter_open_hp
		and player.health_controller.hp == counter_step_hp)
	var counter_hit_events: Array[StringName] = []
	practice_enemy.hit_received.connect(func(source: Node2D, _amount: int, technique_id: StringName) -> void:
		if source == player:
			counter_hit_events.append(technique_id))
	var counter_hp_before := practice_enemy.health_controller.hp
	var counter_sfx_before := level._g08_practice_hit_sfx_count
	var counter_input := InputEventKey.new()
	counter_input.physical_keycode = KEY_A
	counter_input.pressed = true
	level._input(counter_input)
	await _wait_frames(5)
	counter_input.pressed = false
	level._input(counter_input)
	await _wait_frames(2)
	check("A consumes the live counter window through world input and deals bonus damage",
		counter_window_open and counter_hit_events.has(G08CultivationCombatAdapter.COUNTER_STRIKE)
		and counter_target_distance_after_dodge > level._g08_combat_adapter.tuning.practice_strike_range
		and counter_target_distance_after_dodge <= level._g08_combat_adapter.tuning.practice_strike_range
			+ level._g08_combat_adapter.tuning.practice_strike_target_padding
		and practice_enemy.health_controller.hp < counter_hp_before - expected_practice_damage
		and level._g08_practice_hit_sfx_count == counter_sfx_before + 1
		and level.message_label.text.contains("A 反击命中")
		and practice_encounter._counter_goal_met
		and not practice_enemy.counter_cue_label.visible)
	var expected_first_round_end := practice_end_events[0] + 1
	for enemy: G08PracticeEnemy in practice_encounter.enemies:
		enemy.health_controller.immortal = false
		enemy.health_controller.hp = 0
		enemy._begin_down()
	var first_round_ended := await _wait_for_practice_end(practice_end_events, expected_first_round_end)
	check("practice round emits a Host resolution/end acknowledgement",
		first_round_ended and practice_end_events[0] == expected_first_round_end
		and not practice_encounter.active)
	check("Host practice resolution displays the no-reward completion feedback to the player",
		level.message_label.text.contains("练习回合结束")
		and level.message_label.text.contains("经验、修为、主线与奖励均未变化"))
	check("practice round resolves as observation only with no story, XP, quest, NPC, or map mutation",
		level._g08_combat_adapter.tuning.practice_strike_damage == practice_base_damage
		and campaign.get_data() == practice_story_snapshot
		and _xp() == practice_xp_snapshot
		and _inventory_signature(player) == practice_inventory_snapshot
		and level.dummy_health.hp == practice_dummy_hp_snapshot
		and DataManager.get_file_data().game_data.quest_state == practice_quest_snapshot
		and DataManager.get_file_data().game_data.npc_personal_state == practice_npc_snapshot
		and DataManager.get_file_data().game_data.map_exploration_state == practice_map_snapshot)
	check("first practice defeat emits exactly one non-canonical no-reward Host resolution",
		_practice_resolutions_are_observation_only(practice_resolution_requests, 1))
	check("practice completion restores entry vitals and leaves the mainline dummy untouched",
		player.health_controller.hp == first_practice_entry_hp
		and absf(player.mana - first_practice_entry_mana) <= 0.5
		and absf(player.stamina - first_practice_entry_stamina) <= 0.5
		and level.dummy_health.hp == practice_dummy_hp_snapshot)
	var post_practice_save_data := player.get_data() as DataPlayer
	check("ending practice clears the temporary save baseline for later ordinary saves",
		post_practice_save_data != null
		and post_practice_save_data.hp == player.health_controller.hp
		and is_equal_approx(post_practice_save_data.mana, player.mana)
		and is_equal_approx(post_practice_save_data.stamina, player.stamina))
	# The bout test moves the player to the opponent. Return to the ring before
	# checking the re-entry HUD, which is intentionally hidden outside its zone.
	player.global_position = level.to_global(level._target_by_id("g08_optional_practice").position)
	level._refresh_practice_loadout_hud(player)
	check("post-bout HUD explains restored resources and the next E re-entry",
		level._practice_loadout_panel.visible
		and not level._practice_settings_expanded
		and practice_settings_button != null and practice_settings_button.is_visible_in_tree()
		and practice_settings_button.text == "练习设置 +"
		and level._practice_start_button.text == "开始进阶对练"
		and not level._practice_loadout_status_label.is_visible_in_tree()
		and level._practice_zone_near(player)
		and level._g08_practice_player_resource_snapshot.is_empty()
		and level._saved_g08_practice_loadout_id() == &"impact_drill"
		and level._practice_loadout_status_label.text.contains(level._input_action_binding("interact") + " 开始/重开")
		and level._practice_loadout_status_label.text.contains("结束恢复进场资源"))
	var saved_practice_keys := InputMap.action_get_events("interact")
	InputMap.action_erase_events("interact")
	var practice_key := InputEventKey.new()
	practice_key.physical_keycode = KEY_T
	InputMap.action_add_event("interact", practice_key)
	level._refresh_practice_loadout_hud(player)
	check("practice restart guidance follows the current interaction binding", level._practice_loadout_status_label.text.contains("T 开始/重开"))
	InputMap.action_erase_events("interact")
	for event: InputEvent in saved_practice_keys:
		InputMap.action_add_event("interact", event)
	practice_encounter._on_opponent_down({"source": &"duplicate_after_resolution"})
	check("a late duplicate opponent-down callback cannot emit a second Host resolution",
		_practice_resolutions_are_observation_only(practice_resolution_requests, 1))
	var saved_profile_before_starter_bout := practice_owner.game_data.practice_loadout_id
	var starter_selection_story_snapshot := campaign.get_data()
	var starter_selection_events := requested_events.duplicate()
	var starter_selected := level._select_g08_practice_mode("starter")
	check("after a normal advanced round, selecting basic closes the temporary loadout session but preserves its saved preference",
		starter_selected and level._practice_selected_mode == "starter"
		and not level._g08_loadout_session_bound
		and level._g08_practice_loadout_adapter != null
		and level._g08_practice_loadout_adapter.active_loadout_id.is_empty()
		and level._g08_combat_adapter.tuning.practice_strike_damage == practice_base_damage
		and practice_owner.game_data.practice_loadout_id == saved_profile_before_starter_bout
		and campaign.get_data() == starter_selection_story_snapshot
		and requested_events == starter_selection_events)
	var starter_start_button := level._practice_start_button as Button
	var paused_starter_encounter_before := level._g08_practice_encounter
	var paused_starter_save_path := SaveFileManager.get_save_file_path()
	var paused_starter_save_exists := FileAccess.file_exists(paused_starter_save_path)
	var paused_starter_save_bytes := FileAccess.get_file_as_bytes(paused_starter_save_path) if paused_starter_save_exists else PackedByteArray()
	var paused_starter_story_snapshot := campaign.get_data()
	var paused_starter_events_snapshot := requested_events.duplicate()
	var paused_starter_profile := practice_owner.game_data.practice_loadout_id
	var paused_settings_expanded_before := level._practice_settings_expanded
	get_tree().paused = true
	if practice_settings_button != null:
		practice_settings_button.pressed.emit()
	if starter_start_button != null:
		starter_start_button.pressed.emit()
	get_tree().paused = false
	await _wait_frames(2)
	var paused_starter_save_unchanged := FileAccess.file_exists(paused_starter_save_path) == paused_starter_save_exists \
		and (not paused_starter_save_exists or FileAccess.get_file_as_bytes(paused_starter_save_path) == paused_starter_save_bytes)
	check("a paused READY start signal is rejected without changing Save, chapter, or encounter state",
		starter_start_button != null and level._g08_practice_encounter == paused_starter_encounter_before
		and (not is_instance_valid(paused_starter_encounter_before) or not paused_starter_encounter_before.active)
		and campaign.get_data() == paused_starter_story_snapshot
		and requested_events == paused_starter_events_snapshot
		and practice_owner.game_data.practice_loadout_id == paused_starter_profile
		and level._practice_settings_expanded == paused_settings_expanded_before
		and paused_starter_save_unchanged)
	if starter_start_button != null:
		starter_start_button.pressed.emit()
	await _wait_frames(2)
	var starter_encounter := level._g08_practice_encounter
	var starter_bout_started := starter_start_button != null and starter_encounter != null \
		and is_instance_valid(starter_encounter) and starter_encounter.active
	level._refresh_hud()
	check("active starter sparring keeps the technique expander available but collapsed by default",
		starter_bout_started and level._g08_practice_mode == "starter"
		and level._technique_toggle_button.visible and not level._technique_toggle_button.disabled
		and level._technique_toggle_button.focus_mode == Control.FOCUS_ALL
		and level._technique_toggle_button.text == "术法 +"
		and not level._technique_top_row.visible and not level._technique_controls.visible
		and level._resource_label.visible)
	level._toggle_technique_actions()
	check("starter expander reveals the existing W/R/F actions without changing their key bindings",
		level._g08_practice_encounter == starter_encounter and starter_encounter.active
		and level._technique_top_row.visible and level._technique_controls.visible
		and level._technique_for_keycode(KEY_W) == G08CultivationCombatAdapter.WIND_ART
		and level._technique_for_keycode(KEY_R) == G08CultivationCombatAdapter.RO_YAN_STEP
		and level._technique_for_keycode(KEY_F) == G08CultivationCombatAdapter.FIREBALL)
	level._toggle_technique_actions()
	check("collapsing starter actions preserves the active bout and live resource HUD",
		level._g08_practice_encounter == starter_encounter and starter_encounter.active
		and level._technique_toggle_button.text == "术法 +"
		and not level._technique_top_row.visible and not level._technique_controls.visible
		and level._resource_label.visible)
	var starter_player_entry_hp := int(level._g08_practice_player_resource_snapshot.get("hp", -1))
	var starter_player_entry_mana := float(level._g08_practice_player_resource_snapshot.get("mana", -1.0))
	var starter_player_entry_stamina := float(level._g08_practice_player_resource_snapshot.get("stamina", -1.0))
	check("basic mode starts its real starter encounter with two 8-HP opponents and no counter/order requirements",
		starter_bout_started and starter_encounter != null and starter_encounter.active
		and starter_encounter.get_scene_file_path().ends_with("g08_starter_practice_encounter.tscn")
		and starter_encounter.starter_accessibility_mode
		and starter_encounter.enemies.size() == 2
		and starter_encounter.enemies.all(func(enemy: G08PracticeEnemy) -> bool:
			return enemy.health_controller.max_hp == 8 and enemy.health_controller.hp == 8)
		and not starter_encounter.counter_goal_required and not starter_encounter.target_order_required
		and starter_encounter.priority_target_id == &"practice_rusher"
		and starter_encounter.follow_up_target_id == &"practice_skirmisher"
		and level._g08_practice_mode == "starter"
		and level._g08_practice_loadout_adapter.active_loadout_id.is_empty()
		and level._g08_combat_adapter.tuning.practice_strike_damage == practice_base_damage
		and level._g08_combat_adapter.tuning.fireball_mana_cost == practice_base_fireball_mana_cost
		and practice_owner.game_data.practice_loadout_id == saved_profile_before_starter_bout
		and requested_events == starter_selection_events)
	var starter_start_events: Array[int] = [0]
	var starter_retry_events: Array[int] = [0]
	starter_encounter.practice_started.connect(func(_encounter_id: StringName) -> void: starter_start_events[0] += 1)
	starter_encounter.practice_retry_completed.connect(func(_retry_id: int) -> void: starter_retry_events[0] += 1)
	var starter_save_path := SaveFileManager.get_save_file_path()
	var starter_save_exists := FileAccess.file_exists(starter_save_path)
	var starter_save_bytes := FileAccess.get_file_as_bytes(starter_save_path) if starter_save_exists else PackedByteArray()
	var starter_defeat_story_snapshot := campaign.get_data().duplicate(true)
	var starter_defeat_events_snapshot := requested_events.duplicate()
	var starter_defeat_profile := practice_owner.game_data.practice_loadout_id
	player.health_controller.clear_recovery_invulnerability()
	player.health_controller.change_hp(-player.health_controller.hp, "G08 basic-practice retry regression")
	var starter_retry_completed := await _wait_for_practice_retry(starter_retry_events, 1)
	level._refresh_practice_loadout_hud(player)
	var starter_recovery_state_machine := player.get_node_or_null("StateMachine") as StateMachine
	var starter_ready_save_unchanged := FileAccess.file_exists(starter_save_path) == starter_save_exists \
		and (not starter_save_exists or FileAccess.get_file_as_bytes(starter_save_path) == starter_save_bytes)
	check("basic-practice KO restores the entry vitals and returns to READY instead of silently restarting",
		starter_retry_completed and starter_retry_events[0] == 1
		and not starter_encounter.active and not starter_encounter.is_host_recovery_pending()
		and not starter_encounter._session_open and starter_start_events[0] == 0
		and player.health_controller.hp == starter_player_entry_hp
		# HP is discrete; mana/stamina can naturally tick once before the runner resumes.
		and absf(player.mana - starter_player_entry_mana) <= 0.3
		and absf(player.stamina - starter_player_entry_stamina) <= 0.3
		and starter_encounter.enemies.all(func(enemy: G08PracticeEnemy) -> bool:
			return enemy.practice_stage_locked and enemy.health_controller.hp == 8 and not enemy.defeated)
		and level._practice_loadout_panel.visible and level._practice_start_button.visible
		and not level._practice_start_button.disabled
		and player.input_enabled and not player.is_hurting
		and starter_recovery_state_machine != null
		and starter_recovery_state_machine.current_state_name == &"move")
	check("basic-practice defeat clears temporary state while preserving the saved profile, story, and Save bytes",
		level._g08_practice_player_resource_snapshot.is_empty()
		and not level._g08_loadout_session_bound
		and level._g08_practice_loadout_adapter.active_loadout_id.is_empty()
		and (player.get("_ephemeral_save_resource_baseline") as Dictionary).is_empty()
		and practice_owner.game_data.practice_loadout_id == starter_defeat_profile
		and campaign.get_data() == starter_defeat_story_snapshot
		and requested_events == starter_defeat_events_snapshot
		and starter_ready_save_unchanged)
	var starter_ready_hp := player.health_controller.hp
	await _wait_frames(180)
	check("basic READY remains safe during idle time without damage or automatic re-entry",
		player.health_controller.hp == starter_ready_hp and starter_start_events[0] == 0
		and not starter_encounter.active and starter_encounter.enemies.all(
			func(enemy: G08PracticeEnemy) -> bool: return enemy.practice_stage_locked))
	var starter_reentry := await _interact(level, "g08_optional_practice")
	var starter_reentry_resource_snapshot: Dictionary = level._g08_practice_player_resource_snapshot.duplicate(true)
	check("basic READY starts again only after the normal E interaction",
		starter_reentry and starter_start_events[0] == 1
		and starter_encounter.active and level._g08_practice_mode == "starter"
		and starter_reentry_resource_snapshot.get("hp", -1) == starter_ready_hp
		and int(starter_reentry_resource_snapshot.get("hp", -1)) == player.health_controller.hp
		and absf(float(starter_reentry_resource_snapshot.get("mana", -1.0)) - player.mana) <= 0.01
		and absf(float(starter_reentry_resource_snapshot.get("stamina", -1.0)) - player.stamina) <= 0.01
		and requested_events == starter_defeat_events_snapshot
		and FileAccess.file_exists(starter_save_path) == starter_save_exists
		and (not starter_save_exists or FileAccess.get_file_as_bytes(starter_save_path) == starter_save_bytes))
	player.global_position = practice_ring_position + Vector2(FRMWorldLevel.G08_OPTIONAL_PRACTICE_EXIT_RADIUS + 24.0, 0.0)
	for _exit_frame in range(4):
		if not is_instance_valid(starter_encounter):
			break
		await get_tree().physics_frame
	check("leaving the starter ring ends through the existing scene-exit path and restores entry resources without a Host resolution",
		starter_bout_started and not is_instance_valid(starter_encounter)
		and level._g08_practice_player_resource_snapshot.is_empty()
		and not level._g08_loadout_session_bound
		and level._g08_practice_loadout_adapter.active_loadout_id.is_empty()
		and player.health_controller.hp == int(starter_reentry_resource_snapshot.get("hp", -1))
		and absf(player.mana - float(starter_reentry_resource_snapshot.get("mana", -1.0))) <= 0.3
		and absf(player.stamina - float(starter_reentry_resource_snapshot.get("stamina", -1.0))) <= 0.3
		and practice_owner.game_data.practice_loadout_id == saved_profile_before_starter_bout
		and _practice_resolutions_are_observation_only(practice_resolution_requests, 1)
		and requested_events == starter_selection_events)
	var remote_start_save_path := SaveFileManager.get_save_file_path()
	var remote_start_save_exists := FileAccess.file_exists(remote_start_save_path)
	var remote_start_save_bytes := FileAccess.get_file_as_bytes(remote_start_save_path) if remote_start_save_exists else PackedByteArray()
	var remote_start_story_snapshot := campaign.get_data()
	var remote_start_events_snapshot := requested_events.duplicate()
	var remote_start_profile := practice_owner.game_data.practice_loadout_id
	if starter_start_button != null:
		starter_start_button.pressed.emit()
	await _wait_frames(2)
	var remote_start_save_unchanged := FileAccess.file_exists(remote_start_save_path) == remote_start_save_exists \
		and (not remote_start_save_exists or FileAccess.get_file_as_bytes(remote_start_save_path) == remote_start_save_bytes)
	var remote_start_encounter := level._g08_practice_encounter
	check("a stale READY start signal is rejected outside the ring without changing Save or story state",
		starter_start_button != null and not level._practice_zone_near(player)
		and (not is_instance_valid(remote_start_encounter) or not remote_start_encounter.active)
		and campaign.get_data() == remote_start_story_snapshot
		and requested_events == remote_start_events_snapshot
		and practice_owner.game_data.practice_loadout_id == remote_start_profile
		and remote_start_save_unchanged)
	player.global_position = practice_ring_position
	level._refresh_practice_loadout_hud(player)
	var advanced_reselected_after_starter := level._select_g08_practice_mode("advanced")
	check("advanced preference can be selected again after normal basic exit",
		advanced_reselected_after_starter and level._practice_selected_mode == "advanced"
		and practice_owner.game_data.practice_loadout_id == saved_profile_before_starter_bout)
	var stamina_before_profile_restore := player.stamina
	var second_practice_started := await _interact(level, "g08_optional_practice")
	practice_encounter = level._g08_practice_encounter
	practice_enemy = practice_encounter.enemies[0] if practice_encounter != null and not practice_encounter.enemies.is_empty() else null
	practice_skirmisher = practice_encounter.enemies[1] if practice_encounter != null and practice_encounter.enemies.size() > 1 else null
	practice_objective_label = practice_encounter.find_child("PracticeObjectiveLabel", true, false) as Label if practice_encounter != null else null
	if second_practice_started:
		# This newly loaded advanced scene started before the test could connect its
		# signals; account for that begin once, then observe its remaining lifecycle.
		practice_start_events[0] += 1
	if practice_encounter != null:
		practice_encounter.practice_started.connect(func(_encounter_id: StringName) -> void: practice_start_events[0] += 1)
		practice_encounter.practice_retry_completed.connect(func(_retry_id: int) -> void: practice_retry_events[0] += 1)
		practice_encounter.practice_resolution_requested.connect(func(request: Dictionary) -> void:
			practice_resolution_requests.append(request.duplicate(true)))
		practice_encounter.practice_ended.connect(func(_encounter_id: StringName, reason: StringName) -> void:
			if reason == &"resolved":
				practice_end_resource_snapshots.append({
					"hp": player.health_controller.hp,
					"mana": player.mana,
					"stamina": player.stamina,
				})
				practice_end_events[0] += 1)
	check("Host restarts the practice ring and restores the saved profile without charging twice",
		second_practice_started and practice_encounter.active and level._g08_loadout_session_bound
		and level._g08_combat_adapter.tuning.practice_strike_damage == practice_base_damage + 2
		and player.stamina >= stamina_before_profile_restore)
	var practice_status_panel := level._frm_status_panel as Control
	check("advanced practice begins with the status card yielding its slot to the practice objective",
		level._g08_practice_hud_layout_active and practice_status_panel != null
		and not practice_status_panel.visible)
	var second_practice_entry_hp := int(level._g08_practice_player_resource_snapshot.get("hp", -1))
	var second_practice_entry_mana := float(level._g08_practice_player_resource_snapshot.get("mana", -1.0))
	var second_practice_entry_stamina := float(level._g08_practice_player_resource_snapshot.get("stamina", -1.0))
	player.health_controller.hp = maxi(1, second_practice_entry_hp - 2)
	player.mana = maxf(0.0, second_practice_entry_mana - 4.0)
	player.stamina = maxf(0.0, second_practice_entry_stamina - 5.0)
	var expected_first_retry := practice_retry_events[0] + 1
	level._g08_practice_attack_in_progress = true
	level._g08_practice_attack_hit = true
	level._g08_practice_attack_technique = &"weapon"
	player.health_controller.change_hp(-player.health_controller.max_hp, "G08 practice retry regression")
	var pending_saved_profile := practice_owner.game_data.practice_loadout_id
	var pending_hp := player.health_controller.hp
	var pending_mana := player.mana
	var pending_stamina := player.stamina
	var pending_save_path := SaveFileManager.get_save_file_path()
	var pending_save_exists := FileAccess.file_exists(pending_save_path)
	var pending_save_bytes := FileAccess.get_file_as_bytes(pending_save_path) if pending_save_exists else PackedByteArray()
	check("defeat feedback announces practice recovery without internal labels",
		not level._g08_practice_attack_in_progress and not level._g08_practice_attack_hit
		and level._g08_practice_attack_technique.is_empty()
		and level.message_label.text.contains("对练已暂停")
		and level.message_label.text.contains("正在恢复")
		and not level.message_label.text.contains("Host"))
	check("pending defeat keeps the advanced practice HUD slot and blocks duplicate E entry",
		practice_encounter.is_host_recovery_pending()
		and level._g08_practice_hud_layout_active and practice_status_panel != null
		and not practice_status_panel.visible
		and not level._begin_g08_practice_encounter()
		and level._g08_practice_hud_layout_active and not practice_status_panel.visible)
	level._refresh_practice_loadout_hud(player)
	check("practice READY card and settings are hidden while Host recovery is pending",
		level._practice_loadout_panel != null and not level._practice_loadout_panel.visible
		and not level._practice_settings_expanded
		and practice_settings_button != null and not practice_settings_button.is_visible_in_tree())
	var pending_loadout_select_rejected := not level._select_g08_practice_loadout(&"step_conditioning")
	level._clear_g08_practice_loadout()
	var pending_save_unchanged := FileAccess.file_exists(pending_save_path) == pending_save_exists \
		and (not pending_save_exists or FileAccess.get_file_as_bytes(pending_save_path) == pending_save_bytes)
	check("Host recovery pending rejects loadout selection and clearing without changing saved profile or live resources",
		pending_loadout_select_rejected
		and practice_owner.game_data.practice_loadout_id == pending_saved_profile
		and player.health_controller.hp == pending_hp and is_equal_approx(player.mana, pending_mana)
		and is_equal_approx(player.stamina, pending_stamina)
		and pending_save_unchanged)
	var first_retry_completed := await _wait_for_practice_retry(practice_retry_events, expected_first_retry)
	var restored_player_state_machine := player.get_node_or_null("StateMachine") as StateMachine
	var first_defeat_save_unchanged := FileAccess.file_exists(pending_save_path) == pending_save_exists \
		and (not pending_save_exists or FileAccess.get_file_as_bytes(pending_save_path) == pending_save_bytes)
	check("Host restores the defeated player to READY without silently restarting advanced practice",
		first_retry_completed and practice_retry_events[0] == expected_first_retry
		and not practice_encounter.active and not practice_encounter.is_host_recovery_pending()
		and not practice_encounter._session_open and practice_start_events[0] == 2
		and practice_encounter.enemies.all(func(enemy: G08PracticeEnemy) -> bool:
			return enemy.practice_stage_locked \
				and enemy.health_controller.hp == enemy.health_controller.max_hp \
				and not enemy.defeated)
		and player.health_controller.hp == second_practice_entry_hp
		and is_equal_approx(player.mana, second_practice_entry_mana)
		and is_equal_approx(player.stamina, second_practice_entry_stamina)
		and restored_player_state_machine != null
		and restored_player_state_machine.current_state_name == &"move"
		and player.input_enabled and not player.is_hurting)
	level._refresh_practice_loadout_hud(player)
	check("advanced defeat clears combat loadout and save baseline while READY configuration keeps the saved preference",
		level._g08_practice_player_resource_snapshot.is_empty()
		# Refreshing the advanced READY card may bind its configuration UI session;
		# the combat loadout and ephemeral resource baseline must still be cleared.
		and level._g08_loadout_session_bound
		and level._g08_practice_loadout_adapter.active_loadout_id.is_empty()
		and (player.get("_ephemeral_save_resource_baseline") as Dictionary).is_empty()
		and practice_owner.game_data.practice_loadout_id == pending_saved_profile
		and level._g08_combat_adapter.tuning.practice_strike_damage == practice_base_damage
		and level._g08_combat_adapter.tuning.fireball_mana_cost == practice_base_fireball_mana_cost
		and not level._g08_practice_hud_layout_active and practice_status_panel != null
		and practice_status_panel.visible
		and level._practice_loadout_panel.visible and level._practice_start_button.visible
		and not level._practice_settings_expanded
		and practice_settings_button != null and practice_settings_button.is_visible_in_tree()
		and practice_settings_button.text == "练习设置 +"
		and level._practice_start_button.text == "开始进阶对练"
		and not level._practice_loadout_status_label.is_visible_in_tree()
		and not level._practice_start_button.disabled
		and first_defeat_save_unchanged)
	player.action_performed.emit("")
	check("late attack-state exit cannot replay pre-defeat feedback after retry",
		not level._g08_practice_attack_in_progress and not level._g08_practice_attack_hit
		and level.message_label.text.contains("准备好后点“开始对练”再试")
		and not level.message_label.text.contains("Host")
		and not level.message_label.text.contains("攻击命中")
		and not level.message_label.text.contains("攻击落空"))
	check("practice defeat leaves campaign and XP unchanged",
		campaign.get_data() == practice_story_snapshot and _xp() == practice_xp_snapshot)
	var first_defeat_ready_hp := player.health_controller.hp
	await _wait_frames(180)
	check("advanced READY stays safe during idle time without damage or automatic re-entry",
		player.health_controller.hp == first_defeat_ready_hp
		and practice_start_events[0] == 2 and not practice_encounter.active
		and practice_encounter.enemies.all(
			func(enemy: G08PracticeEnemy) -> bool: return enemy.practice_stage_locked))
	var first_post_defeat_start := await _interact(level, "g08_optional_practice")
	check("the normal E interaction explicitly resumes the advanced practice with its saved profile",
		first_post_defeat_start and practice_start_events[0] == 3
		and practice_encounter.active and level._g08_loadout_session_bound
		and level._g08_practice_loadout_adapter.active_loadout_id == &"impact_drill"
		and level._g08_practice_player_resource_snapshot.get("hp", -1) == first_defeat_ready_hp
		and level._g08_practice_hud_layout_active and practice_status_panel != null
		and not practice_status_panel.visible
		and FileAccess.file_exists(pending_save_path) == pending_save_exists
		and (not pending_save_exists or FileAccess.get_file_as_bytes(pending_save_path) == pending_save_bytes))
	var expected_second_round_end := practice_end_events[0] + 1
	for enemy: G08PracticeEnemy in practice_encounter.enemies:
		enemy.health_controller.immortal = false
		enemy.health_controller.hp = 0
		enemy._begin_down()
	var second_round_ended := await _wait_for_practice_end(practice_end_events, expected_second_round_end)
	check("second optional practice round emits its Host end acknowledgement",
		second_round_ended and practice_end_events[0] == expected_second_round_end
		and not practice_encounter.active)
	check("second optional practice round clears its temporary loadout session",
		level._g08_practice_loadout_adapter != null
		and level._g08_practice_loadout_adapter.active_loadout_id.is_empty())
	check("second optional practice round restores source combat tuning",
		level._g08_combat_adapter.tuning.practice_strike_damage == practice_base_damage)
	check("second optional practice round retains only the stable selected profile ID",
		practice_owner.game_data.get_valid_practice_loadout_id() == &"impact_drill")
	check("second completion after defeat and re-entry preserves the inventory snapshot",
		_inventory_signature(player) == practice_inventory_snapshot
		and _practice_resolutions_are_observation_only(practice_resolution_requests, 2))
	var stamina_before_third_round := player.stamina
	var third_practice_started := await _interact(level, "g08_optional_practice")
	check("third optional practice reopens the persisted loadout without a second choice fee",
		third_practice_started and practice_encounter.active and level._g08_loadout_session_bound
		and level._g08_combat_adapter.tuning.practice_strike_damage == practice_base_damage + 2
		and player.stamina >= stamina_before_third_round)
	var third_practice_entry_hp := int(level._g08_practice_player_resource_snapshot.get("hp", -1))
	var third_practice_entry_mana := float(level._g08_practice_player_resource_snapshot.get("mana", -1.0))
	var third_practice_entry_stamina := float(level._g08_practice_player_resource_snapshot.get("stamina", -1.0))
	await get_tree().create_timer(player.health_controller.recovery_time + 0.1).timeout
	var expected_second_retry := practice_retry_events[0] + 1
	var second_defeat_save_path := SaveFileManager.get_save_file_path()
	var second_defeat_save_exists := FileAccess.file_exists(second_defeat_save_path)
	var second_defeat_save_bytes := FileAccess.get_file_as_bytes(second_defeat_save_path) if second_defeat_save_exists else PackedByteArray()
	var second_defeat_profile := practice_owner.game_data.practice_loadout_id
	player.health_controller.change_hp(-player.health_controller.max_hp, "G08 second practice retry regression")
	var second_retry_completed := await _wait_for_practice_retry(practice_retry_events, expected_second_retry)
	var second_retry_state_machine := player.get_node_or_null("StateMachine") as StateMachine
	level._refresh_practice_loadout_hud(player)
	var second_defeat_save_unchanged := FileAccess.file_exists(second_defeat_save_path) == second_defeat_save_exists \
		and (not second_defeat_save_exists or FileAccess.get_file_as_bytes(second_defeat_save_path) == second_defeat_save_bytes)
	check("second Host recovery returns to READY without an automatic advanced-practice restart",
		second_retry_completed and practice_retry_events[0] == expected_second_retry
		and not practice_encounter.active and not practice_encounter.is_host_recovery_pending()
		and not practice_encounter._session_open and practice_start_events[0] == 4
		and practice_encounter.enemies.all(func(enemy: G08PracticeEnemy) -> bool:
			return enemy.practice_stage_locked \
				and enemy.health_controller.hp == enemy.health_controller.max_hp \
				and not enemy.defeated)
		and player.health_controller.hp == third_practice_entry_hp
		# The runner resumes one process+physics frame after the Host callback;
		# passive regeneration may advance mana/stamina slightly in that interval.
		and absf(player.mana - third_practice_entry_mana) <= 0.3
		and absf(player.stamina - third_practice_entry_stamina) <= 0.3
		and player.input_enabled and not player.is_hurting
		and second_retry_state_machine != null and second_retry_state_machine.current_state_name == &"move")
	check("second defeat clears combat loadout/save baseline and preserves the profile and Save bytes",
		level._g08_practice_player_resource_snapshot.is_empty()
		# The READY configuration card owns an empty UI binding after refresh.
		and level._g08_loadout_session_bound
		and level._g08_practice_loadout_adapter.active_loadout_id.is_empty()
		and (player.get("_ephemeral_save_resource_baseline") as Dictionary).is_empty()
		and practice_owner.game_data.practice_loadout_id == second_defeat_profile
		and level._g08_combat_adapter.tuning.practice_strike_damage == practice_base_damage
		and level._g08_combat_adapter.tuning.fireball_mana_cost == practice_base_fireball_mana_cost
		and not level._g08_practice_hud_layout_active
		and level._practice_loadout_panel.visible and level._practice_start_button.visible
		and not level._practice_settings_expanded
		and practice_settings_button != null and practice_settings_button.is_visible_in_tree()
		and practice_settings_button.text == "练习设置 +"
		and not level._practice_start_button.disabled
		and second_defeat_save_unchanged)
	var second_defeat_ready_hp := player.health_controller.hp
	await _wait_frames(180)
	check("second advanced READY remains safe during idle time without damage or automatic re-entry",
		player.health_controller.hp == second_defeat_ready_hp
		and practice_start_events[0] == 4 and not practice_encounter.active
		and practice_encounter.enemies.all(
			func(enemy: G08PracticeEnemy) -> bool: return enemy.practice_stage_locked))
	var second_post_defeat_start := await _interact(level, "g08_optional_practice")
	check("second practice restarts only after the normal E interaction and reaches the expected fifth start",
		second_post_defeat_start and practice_start_events[0] == 5
		and practice_encounter.active and level._g08_loadout_session_bound
		and level._g08_practice_loadout_adapter.active_loadout_id == &"impact_drill"
		and level._g08_practice_player_resource_snapshot.get("hp", -1) == second_defeat_ready_hp
		and level._g08_practice_hud_layout_active
		and FileAccess.file_exists(second_defeat_save_path) == second_defeat_save_exists
		and (not second_defeat_save_exists or FileAccess.get_file_as_bytes(second_defeat_save_path) == second_defeat_save_bytes))
	var post_second_defeat_entry_snapshot: Dictionary = level._g08_practice_player_resource_snapshot.duplicate(true)
	check("post-defeat E restart captures the restored READY resources as the next bout's Host baseline",
		post_second_defeat_entry_snapshot.get("hp", -1) == player.health_controller.hp
		and absf(float(post_second_defeat_entry_snapshot.get("mana", -1.0)) - player.mana) <= 0.01
		and absf(float(post_second_defeat_entry_snapshot.get("stamina", -1.0)) - player.stamina) <= 0.01
		and post_second_defeat_entry_snapshot.get("hp", -1) == second_defeat_ready_hp)
	player.health_controller.change_hp(-2, "G08 practice isolation regression")
	player.mana = maxf(0.0, player.mana - 4.0)
	player.stamina = maxf(0.0, player.stamina - 5.0)
	var expected_third_round_end := practice_end_events[0] + 1
	for enemy: G08PracticeEnemy in practice_encounter.enemies:
		enemy.health_controller.immortal = false
		enemy.health_controller.hp = 0
		enemy._begin_down()
	var third_round_ended := await _wait_for_practice_end(practice_end_events, expected_third_round_end)
	check("three practice starts and two acknowledged Host retries were emitted",
		practice_start_events[0] == 5 and practice_retry_events[0] == 2
		and third_round_ended and practice_end_events[0] == expected_third_round_end)
	check("practice completion closes the local session and restores source tuning",
		not practice_encounter.active
		and level._g08_practice_loadout_adapter.active_loadout_id.is_empty()
		and level._g08_combat_adapter.tuning.practice_strike_damage == practice_base_damage)
	check("practice completion retains the selected stable profile ID",
		practice_owner.game_data.get_valid_practice_loadout_id() == &"impact_drill")
	check("two Host retries and practice completion preserve campaign and XP",
		campaign.get_data() == practice_story_snapshot and _xp() == practice_xp_snapshot)
	check("two Host retries and practice completion preserve quest/NPC/map state",
		practice_owner.game_data.quest_state == practice_quest_snapshot
		and practice_owner.game_data.npc_personal_state == practice_npc_snapshot
		and practice_owner.game_data.map_exploration_state == practice_map_snapshot)
	check("three completions across two defeats/re-entries preserve inventory and emit one observation each",
		_inventory_signature(player) == practice_inventory_snapshot
		and player.health_controller.hp == int(post_second_defeat_entry_snapshot.get("hp", -1))
		and absf(player.mana - float(post_second_defeat_entry_snapshot.get("mana", -1.0))) <= 0.3
		and absf(player.stamina - float(post_second_defeat_entry_snapshot.get("stamina", -1.0))) <= 0.3
		and level.dummy_health.hp == practice_dummy_hp_snapshot
		and _practice_resolutions_are_observation_only(practice_resolution_requests, 3))
	var mana_before_breath_selection := player.mana
	if practice_settings_button != null and level._practice_loadout_panel.visible and not level._practice_settings_expanded:
		practice_settings_button.pressed.emit()
	await _wait_frames(2)
	check("advanced preference controls are shown only after opening their settings button",
		level._practice_settings_expanded
		and level._practice_loadout_panel.visible
		and level._practice_loadout_options_row.is_visible_in_tree()
		and fireball_breath_button != null and fireball_breath_button.is_visible_in_tree())
	if fireball_breath_button != null:
		fireball_breath_button.pressed.emit()
	var breath_profile_selected := practice_owner.game_data.get_valid_practice_loadout_id() == &"fireball_breath"
	var mana_after_breath_selection := player.mana
	check("the practice UI can switch to the distinct F spell route and persists its one-time selection cost",
		breath_profile_selected
		and is_equal_approx(mana_after_breath_selection, mana_before_breath_selection - 4.0)
		and practice_owner.game_data.quest_state == practice_quest_snapshot
		and campaign.get_data() == practice_story_snapshot)
	var fireball_route_started := await _interact(level, "g08_optional_practice")
	check("the F spell route restores the selected profile at its actual saved mana cost without charging selection twice",
		fireball_route_started and practice_encounter.active and level._g08_loadout_session_bound
		and level._g08_practice_loadout_adapter.active_loadout_id == G08PracticeLoadoutAdapter.FIREBALL_BREATH
		and level._g08_combat_adapter.tuning.fireball_mana_cost == practice_base_fireball_mana_cost - 2.0
		and player.mana >= mana_after_breath_selection - 0.25)
	var fireball_route_entry_hp := int(level._g08_practice_player_resource_snapshot.get("hp", -1))
	var fireball_route_entry_mana := float(level._g08_practice_player_resource_snapshot.get("mana", -1.0))
	var fireball_route_entry_stamina := float(level._g08_practice_player_resource_snapshot.get("stamina", -1.0))
	practice_skirmisher.combat_brain.disabled = true
	practice_skirmisher.set_physics_process(false)
	practice_skirmisher.velocity = Vector2.ZERO
	practice_skirmisher.global_position = level.to_global(Vector2(590, 454))
	player.global_position = practice_skirmisher.global_position - Vector2(31, 0)
	player.facing = Vector2.RIGHT
	var fireball_route_hp_before := practice_skirmisher.health_controller.hp
	var fireball_route_mana_before := player.mana
	var fireball_route_cost := level._g08_combat_adapter.tuning.fireball_mana_cost
	var fireball_route_damage := level._g08_combat_adapter.tuning.fireball_damage
	var fireball_route_event := InputEventKey.new()
	fireball_route_event.physical_keycode = KEY_F
	fireball_route_event.pressed = true
	level._input(fireball_route_event)
	await _wait_frames(5)
	check("the F spell route hits the ranged opponent and spends the reduced live mana cost",
		practice_skirmisher.health_controller.hp == fireball_route_hp_before - fireball_route_damage
		and player.mana <= fireball_route_mana_before - fireball_route_cost + 0.5
		and level.message_label.text.contains("火弹术命中"))
	check("the F spell build route leaves story, XP, quest, and inventory untouched",
		campaign.get_data() == practice_story_snapshot and _xp() == practice_xp_snapshot
		and practice_owner.game_data.quest_state == practice_quest_snapshot
		and _inventory_signature(player) == practice_inventory_snapshot)
	var expected_fireball_route_end := practice_end_events[0] + 1
	for enemy: G08PracticeEnemy in practice_encounter.enemies:
		enemy.health_controller.immortal = false
		enemy.health_controller.hp = 0
		enemy._begin_down()
	var fireball_route_ended := await _wait_for_practice_end(practice_end_events, expected_fireball_route_end)
	var recovered_signal_resources: Dictionary = practice_end_resource_snapshots.back() \
		if not practice_end_resource_snapshots.is_empty() else {}
	var recovered_entry_resources := int(recovered_signal_resources.get("hp", -1)) == fireball_route_entry_hp \
		and is_equal_approx(float(recovered_signal_resources.get("mana", -1.0)), fireball_route_entry_mana) \
		and is_equal_approx(float(recovered_signal_resources.get("stamina", -1.0)), fireball_route_entry_stamina)
	check("the second build route ends cleanly and retains only its saved profile after resource recovery",
		fireball_route_ended and not practice_encounter.active
		and level._g08_practice_loadout_adapter.active_loadout_id.is_empty()
		and level._g08_combat_adapter.tuning.fireball_mana_cost == practice_base_fireball_mana_cost
		and practice_owner.game_data.get_valid_practice_loadout_id() == G08PracticeLoadoutAdapter.FIREBALL_BREATH
		and recovered_entry_resources)
	var fireball_route_save_result := DataManager.save_game()
	var fireball_route_save := SaveFileManager.load_save_file() as SaveFileManager
	var fireball_route_saved_player: DataPlayer = fireball_route_save.player_data.get(1) if fireball_route_save != null else null
	check("Save after the second route persists its selected build and player record",
		fireball_route_save_result == OK and fireball_route_save != null
		and fireball_route_save.game_data.get_valid_practice_loadout_id() == G08PracticeLoadoutAdapter.FIREBALL_BREATH
		and fireball_route_saved_player != null)
	check("Save after the second route clears the ephemeral practice baseline",
		fireball_route_saved_player != null
		and (player.get("_ephemeral_save_resource_baseline") as Dictionary).is_empty()
		and level._g08_practice_player_resource_snapshot.is_empty())
	check("Save after the second route preserves recovered HP",
		fireball_route_saved_player != null
		and fireball_route_saved_player.hp == player.health_controller.hp)
	check("Save after the second route preserves recovered mana",
		fireball_route_saved_player != null
		and is_equal_approx(fireball_route_saved_player.mana, player.mana))
	check("Save after the second route preserves recovered stamina",
		fireball_route_saved_player != null
		and is_equal_approx(fireball_route_saved_player.stamina, player.stamina))
	if _practice_process_write_mode:
		var saved_player: DataPlayer
		if fireball_route_save != null:
			saved_player = fireball_route_save.player_data.get(1) as DataPlayer
		var adapter := level._g08_practice_loadout_adapter as G08PracticeLoadoutAdapter
		var combat := level._g08_combat_adapter as G08CultivationCombatAdapter
		var resource_baseline: Dictionary = player.get("_ephemeral_save_resource_baseline")
		var session_clean := not practice_encounter.active and not level._g08_loadout_session_bound \
			and adapter != null and adapter.active_loadout_id.is_empty() and not bool(adapter.get("_active")) \
			and combat != null and combat.tuning != null \
			and combat.tuning.practice_strike_damage == practice_base_damage \
			and combat.tuning.fireball_mana_cost == practice_base_fireball_mana_cost
		check("process writer observes Host-ended practice recovery, closed tuning session, and cleared save baseline",
			fireball_route_ended and session_clean and resource_baseline.is_empty() and recovered_entry_resources)
		var witness_written := _write_practice_process_witness(saved_player, player, fireball_route_save,
			fireball_route_ended, practice_end_events[0], practice_retry_events[0], session_clean,
			resource_baseline.is_empty(), recovered_entry_resources)
		check("process writer records an observation derived from the real recovered player and native save",
			witness_written and saved_player != null
			and int(saved_player.hp) == player.health_controller.hp
			and saved_player.max_hp == player.health_controller.max_hp
			and is_equal_approx(saved_player.mana, player.mana)
			and is_equal_approx(saved_player.max_mana, player.max_mana)
			and is_equal_approx(saved_player.stamina, player.stamina)
			and is_equal_approx(saved_player.max_stamina, player.max_stamina)
			and saved_player.equipped == player.equipped
			and saved_weapon_matches(saved_player.equipped_weapon, player.weapon))
		_finish()
		return
	var failed_recovery_started := await _interact(level, "g08_optional_practice")
	if failed_recovery_started:
		player.health_controller.immortal = false
		player.health_controller.clear_recovery_invulnerability()
		level._g08_practice_player_resource_snapshot.erase("hp")
		player.health_controller.change_hp(-player.health_controller.hp, "G08 practice missing snapshot regression")
		await _wait_frames(15)
	check("invalid resource snapshot regression enters the Host recovery path", failed_recovery_started)
	check("invalid resource snapshot leaves the encounter inactive", not practice_encounter.active)
	check("invalid resource snapshot clears the retry-pending guard", not practice_encounter.is_host_recovery_pending())
	var failed_recovery_adapter := level._g08_practice_loadout_adapter as G08PracticeLoadoutAdapter
	check("invalid resource snapshot closes the temporary loadout session",
		not level._g08_loadout_session_bound and failed_recovery_adapter != null
		and failed_recovery_adapter.active_loadout_id.is_empty() and not bool(failed_recovery_adapter.get("_active"))
		and level._practice_loadout_panel != null and not level._practice_loadout_panel.visible)
	check("invalid resource snapshot failure restores the regular HUD layout",
		not level._g08_practice_hud_layout_active and practice_status_panel != null
		and practice_status_panel.visible)
	check("same-player invalid resource snapshot is retained as failure evidence",
		level._g08_practice_player_resource_snapshot.get("player_instance_id", 0) == player.get_instance_id()
		and not level._g08_practice_player_resource_snapshot.has("hp"))
	check("invalid resource snapshot does not refill the downed player", player.health_controller.hp <= 0)
	check("invalid resource snapshot tells the player recovery did not occur",
		level.message_label.text.contains("资源快照失效"))
	# Repair only this regression fixture so the remaining world-flow checks can continue.
	player.health_controller.hp = maxi(1, fireball_route_entry_hp)
	var failed_recovery_state_machine := player.get_node_or_null("StateMachine") as StateMachine
	if failed_recovery_state_machine != null and failed_recovery_state_machine.initialized:
		failed_recovery_state_machine.enable_state_by_name("move")
	player.input_enabled = true
	player.is_hurting = false
	await player.disable_entity(false)
	var yard_exit_started := await _interact(level, "g08_optional_practice")
	var yard_entry_hp := player.health_controller.hp
	if yard_exit_started:
		player.health_controller.hp = maxi(1, yard_entry_hp - 4)
		player.global_position = level.to_global(Vector2(260, 202))
		level._end_g08_practice_if_player_left_yard()
		await get_tree().process_frame
	check("leaving the practice yard ends combat and restores entry health before ordinary Valley play",
		yard_exit_started and player.health_controller.hp == yard_entry_hp
		and level._g08_practice_player_resource_snapshot.is_empty()
		and (level._g08_practice_encounter == null or not is_instance_valid(level._g08_practice_encounter))
		and (player.get("_ephemeral_save_resource_baseline") as Dictionary).is_empty())
	check("night scout route uses existing valley-to-cliff transfer", await _travel(level, "caixia_night_scout", "u3_frm_map_caixia_gate_cliff"))
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	check("cliff arrival begins only the authored raid stage", await _interact(level, "u4_begin_caixia_raid") and requested_events.count("frm_event_caixia_raid") == 1)
	await _skip_current_story(level)
	check("Host commits the fixed raid without altering source-fixed casualty flags", level._host_story_event_committed("frm_event_caixia_raid", "frm.story.caixia_raid.completed") and campaign.has_flag("frm_caixia_raid_completed") and campaign.has_flag("frm_caixia_scouting_completed") and campaign.has_flag("frm_caixia_mechanism_observed"))
	var old_threat_target: Dictionary = level._target_by_id("accept_li_threat")
	var threat_player: PlayerEntity = Globals.get_player(1)
	if threat_player != null and not old_threat_target.is_empty():
		threat_player.global_position = level.to_global(old_threat_target.position)
		threat_player.velocity = Vector2.ZERO
		await get_tree().physics_frame
		level._refresh_hud()
	var old_threat_landmark_visible := false
	for landmark in level._landmark_data():
		if str(landmark.get("id", "")) == "accept_li_threat":
			old_threat_landmark_visible = true
	var old_threat_prompt := str(level.get_frm_ui_context().get("prompt", ""))
	check("committed raid hides the old threat marker and E prompt", not old_threat_landmark_visible
		and not level._target_is_ready("accept_li_threat")
		and not old_threat_prompt.contains("承受厉飞雨的刀锋威胁")
		and not level.interact_target("accept_li_threat"))
	var old_threat_flag_before := campaign.has_flag("frm_li_threat_survived")
	check("direct old-threat action is rejected after the committed raid without changing its flag",
		not level._accept_li_threat() and campaign.has_flag("frm_li_threat_survived") == old_threat_flag_before)
	var late_valley_flag_ids := [
		"frm_li_threat_survived", "frm_mo_dead", "frm_quhun_named", "frm_iron_slave_bound",
		"frm_four_years_later",
	]
	var late_valley_flags_before: Dictionary = {}
	for flag_id: String in late_valley_flag_ids:
		late_valley_flags_before[flag_id] = campaign.has_flag(flag_id)
		campaign.set_flag(flag_id, true)
	var late_valley_fixture_saved := DataManager.save_game() == OK
	var returned_to_valley_after_raid := await _travel(level, "leave_gate_cliff", "frm_map_shenshou_valley")
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	player = Globals.get_player(1)
	var retired_valley_target_ids := [
		"mo_intro", "medicine_study", "formula_instruction", "formula_session", "formula_exam",
		"after_exam_state", "first_layer", "mo_confession", "accept_corpse_insect", "test_claimed_antidote",
		"zhang_tie_meal", "dummy_practice", "bottle_sealed_exam", "bottle_night",
		"four_year_passage", "four_year_return", "rabbit_liquid_test", "mature_herbs",
		"confirm_bottle_cycle", "reach_fourth_layer", "visit_red_water_peak",
	]
	var visible_valley_landmark_ids: Array[String] = []
	for landmark: Dictionary in level._landmark_data():
		visible_valley_landmark_ids.append(str(landmark.get("id", "")))
	var retired_targets_hidden := true
	for target_id: String in retired_valley_target_ids:
		if level._target_is_ready(target_id) or target_id in visible_valley_landmark_ids:
			retired_targets_hidden = false
	var return_home_route_target := level._target_by_id("caixia_night_scout")
	check("late Valley hides retired Mo, Zhang, and four-year targets while retaining the current return route",
		late_valley_fixture_saved and returned_to_valley_after_raid and retired_targets_hidden
		and level._objective_target_id() == "caixia_night_scout"
		and level._target_is_ready("caixia_night_scout")
		and level._target_display_label(return_home_route_target) == "返回七玄门山路"
		and level._objective_copy().contains("夜间侦察已完成")
		and not level._objective_copy().contains("使用右下方山路前往夜间侦察"))
	var valley_history_snapshot := campaign.get_data().duplicate(true)
	var valley_host_quests_snapshot: Dictionary = DataManager.get_file_data().game_data.quest_state.duplicate(true)
	var valley_event_snapshot := requested_events.duplicate()
	var retired_actions_blocked := true
	for target_id: String in ["mo_intro", "zhang_tie_meal", "four_year_return"]:
		var retired_target := level._target_by_id(target_id)
		if retired_target.is_empty():
			retired_actions_blocked = false
			continue
		player.global_position = level.to_global(retired_target.position)
		player.velocity = Vector2.ZERO
		if level.interact_target(target_id):
			retired_actions_blocked = false
	check("late Valley E cannot restart dead-Mo, departed-Zhang, or four-year actions",
		retired_actions_blocked and campaign.get_data() == valley_history_snapshot
		and DataManager.get_file_data().game_data.quest_state == valley_host_quests_snapshot
		and requested_events == valley_event_snapshot)
	var returned_to_cliff_after_raid := await _travel(level, "caixia_night_scout", "u3_frm_map_caixia_gate_cliff")
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	player = Globals.get_player(1)
	for flag_id: String in late_valley_flag_ids:
		campaign.set_flag(flag_id, bool(late_valley_flags_before.get(flag_id, false)))
	var late_valley_fixture_restored := DataManager.save_game() == OK
	check("the existing Valley return route reopens the Cliff departure prompt without replaying the Host raid",
		late_valley_fixture_restored and returned_to_cliff_after_raid and campaign.chapter_id == "u4_frm_gc_return_home"
		and level._host_story_event_committed("frm_event_caixia_raid", "frm.story.caixia_raid.completed")
		and level._objective_target_id() == "leave_seven_xuan"
		and requested_events == valley_event_snapshot)
	check("raid Host receipt opens the existing Seven Xuan departure route", level._route_is_open("leave_seven_xuan") and await _travel(level, "leave_seven_xuan", "frm_map_rural_village"))
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	player = Globals.get_player(1)
	check("village arrival records departure and points to the unfinished return-home record",
		campaign.has_flag("frm_seven_xuan_departure_started")
		and level._objective_target_id() == "frm_return_home"
		and level._objective_copy().contains("返乡后查看家书"))
	var late_village_exit := level._target_by_id("leave_village")
	var late_village_exit_label := level._target_display_label(late_village_exit)
	var departure_flag_before_label_probe := campaign.has_flag("frm_seven_xuan_departure_started")
	var label_probe_revision := campaign.revision
	campaign.flags["frm_seven_xuan_departure_started"] = false
	var early_village_exit_label := level._target_display_label(late_village_exit)
	campaign.flags["frm_seven_xuan_departure_started"] = departure_flag_before_label_probe
	campaign.revision = label_probe_revision
	check("late Village label is concise while early wording remains available",
		late_village_exit_label == "前往青牛镇" and early_village_exit_label == "随三叔前往青牛镇")
	for opening_flag in [
		"frm_gathered_firewood", "frm_gathered_red_berries", "frm_spoke_with_family",
		"frm_third_uncle_visit", "frm_qingniu_rest", "frm_wang_hufa_escort",
		"frm_gate_briefing", "frm_bamboo_slope", "frm_rock_face", "frm_rope_climb",
		"frm_record_disciple", "frm_chapter_one_complete"
	]:
		campaign.set_flag(opening_flag)
	var village_flags_before_town_visit := campaign.flags.duplicate(true)
	var village_chapter_before_town_visit := campaign.chapter_id
	var village_age_min_before_town_visit := campaign.protagonist_age_min
	var village_age_max_before_town_visit := campaign.protagonist_age_max
	var village_layer_before_town_visit := campaign.changchun_gong_layer
	var village_events_before_town_visit := requested_events.duplicate()
	var village_xp_before_town_visit := _xp()
	var village_inventory_before_town_visit := _inventory_signature(player)
	check("existing Village departure route reaches Town during the late story",
		level._route_is_open("village_departure")
		and await _travel(level, "leave_village", "frm_map_qingniu_town"))
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	player = Globals.get_player(1)
	var return_route_chapter := campaign.chapter_id
	var return_route_revision := campaign.revision
	var return_route_flags := campaign.flags.duplicate(true)
	var early_route_last_map := campaign.last_map_id
	campaign.chapter_id = "frm_opening"
	var early_route_is_open := level._route_is_open("u4_return_to_village")
	var early_route_is_ready := level._target_is_ready("u4_return_to_village")
	var early_town_objective := level._objective_target_id()
	var early_route_handler_accepted := level._request_route("u4_return_to_village", "u4_return_to_village")
	campaign.chapter_id = return_route_chapter
	campaign.revision = return_route_revision
	var town_objective := level._objective_target_id()
	var town_objective_copy := level._objective_copy()
	var town_return_target := level._target_by_id("u4_return_to_village")
	var town_escort_target := level._target_by_id("escort_to_trial")
	check("Town opens the home route only in U4 while preserving the early escort path",
		not early_route_is_open and not early_route_is_ready and not early_route_handler_accepted
		and early_town_objective == "escort_to_trial"
		and campaign.last_map_id == early_route_last_map and campaign.flags == return_route_flags
		and campaign.chapter_id == village_chapter_before_town_visit
		and campaign.flags == village_flags_before_town_visit
		and campaign.protagonist_age_min == village_age_min_before_town_visit
		and campaign.protagonist_age_max == village_age_max_before_town_visit
		and campaign.changchun_gong_layer == village_layer_before_town_visit
		and requested_events == village_events_before_town_visit
		and _xp() == village_xp_before_town_visit
		and _inventory_signature(player) == village_inventory_before_town_visit
		and town_objective == "u4_return_to_village" and level._target_is_ready("u4_return_to_village")
		and level._route_is_open("u4_return_to_village")
		and town_objective_copy.contains("返回韩家村") and not town_objective_copy.contains("随王护法前往七玄门")
		and level._target_is_ready("escort_to_trial") and level._route_is_open("qixuan_escort")
		and level._target_display_label(town_escort_target) == "回访七玄门山路"
		and str(town_return_target.get("label", "")) == "返回韩家村，查看家书")
	var flags_before_return_trip := campaign.flags.duplicate(true)
	var chapter_before_return_trip := campaign.chapter_id
	var age_min_before_return_trip := campaign.protagonist_age_min
	var age_max_before_return_trip := campaign.protagonist_age_max
	var layer_before_return_trip := campaign.changchun_gong_layer
	var events_before_return_trip := requested_events.duplicate()
	var xp_before_return_trip := _xp()
	var inventory_before_return_trip := _inventory_signature(player)
	var returned_to_village := await _travel(level, "u4_return_to_village", "frm_map_rural_village")
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	player = Globals.get_player(1)
	check("Town route reaches the existing VillageFromTown arrival", returned_to_village
		and campaign.chapter_id == chapter_before_return_trip
		and campaign.flags == flags_before_return_trip
		and campaign.protagonist_age_min == age_min_before_return_trip
		and campaign.protagonist_age_max == age_max_before_return_trip
		and campaign.changchun_gong_layer == layer_before_return_trip
		and requested_events == events_before_return_trip
		and _xp() == xp_before_return_trip and _inventory_signature(player) == inventory_before_return_trip)
	check("returned Village still points to the unfinished homecoming record",
		not campaign.has_flag("frm_return_home_completed")
		and level._objective_target_id() == "frm_return_home"
		and level._objective_copy().contains("返乡后查看家书"))
	check("return-home summary starts from Village after the direct route",
		await _interact(level, "frm_return_home") and requested_events.count("frm_event_frm_return_home") == 1)
	await _skip_current_story(level)
	var return_committed := level._host_story_event_committed("frm_event_frm_return_home", "frm.story.frm_return_home.completed")
	check("Host commits return-home summary once and leaves rewards untouched", return_committed and campaign.has_flag("frm_return_home_completed") and _xp() == 0 and _inventory_signature(player).is_empty())
	check("completed Village keeps optional home records out of the main objective",
		level._objective_target_id().is_empty() and level._objective_copy().begins_with("篇章完成"))
	var completed_u4_snapshot := campaign.get_data().duplicate(true)
	level._sync_u4_progress_from_host()
	check("completed Host receipts are read-only when restored on a level", campaign.get_data() == completed_u4_snapshot)
	var return_home_replay_rejected := not await _interact(level, "frm_return_home")
	check("return-home replay cannot activate another receipt or rewrite progression", return_home_replay_rejected
		and requested_events.count("frm_event_frm_return_home") == 1
		and campaign.get_data() == completed_u4_snapshot)
	check("completed Village can revisit Town through the same travel route",
		await _travel(level, "leave_village", "frm_map_qingniu_town"))
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	check("completed Town shows the chapter-complete copy without reviving the old escort objective",
		campaign.chapter_id == "u4_frm_gc_return_home"
		and campaign.has_flag("frm_return_home_completed")
		and level._objective_target_id().is_empty()
		and level._objective_copy() == "篇章完成 · 七玄门阶段的离别与返乡记录已保存，可只读回看。"
		and not level._objective_copy().contains("随王护法前往七玄门")
		and level._target_display_label(level._target_by_id("escort_to_trial")) == "回访七玄门山路"
		and level._target_is_ready("u4_return_to_village") and level._route_is_open("u4_return_to_village"))
	check("Continue into completed Town does not bump the campaign revision", campaign.revision == int(completed_u4_snapshot["revision"]))
	var completed_chapter_before_return_trip := campaign.chapter_id
	var completed_flags_before_return_trip := campaign.flags.duplicate(true)
	var completed_events_before_return_trip := requested_events.duplicate()
	var completed_xp_before_return_trip := _xp()
	var completed_inventory_before_return_trip := _inventory_signature(Globals.get_player(1))
	var completed_revision_before_return_trip := campaign.revision
	check("completed Town can revisit the Seven Xuan intake road",
		await _travel(level, "escort_to_trial", "frm_map_caixia_intake_route"))
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	check("late intake revisit uses present-day travel copy instead of Mo's first escort",
		level._objective_copy().begins_with("回访")
		and level._target_display_label(level._target_by_id("move_to_shenshou_valley")) == "返回神手谷")
	check("intake navigation hint uses the same current label as the map and interaction",
		str(level.exploration_map._navigation_target_by_id("move_to_shenshou_valley").get("label", "")) == "返回神手谷")
	var intake_revisit_snapshot := campaign.get_data().duplicate(true)
	var intake_revisit_rejected := not await _interact(level, "bamboo_slope")
	intake_revisit_rejected = (not await _interact(level, "rock_face")) and intake_revisit_rejected
	intake_revisit_rejected = (not await _interact(level, "rope_climb")) and intake_revisit_rejected
	check("completed intake checkpoints do not rewrite flags, revision or Host receipts",
		intake_revisit_rejected and campaign.get_data() == intake_revisit_snapshot
		and requested_events == completed_events_before_return_trip)
	check("completed intake road preserves access to Shenshou Valley",
		await _travel(level, "move_to_shenshou_valley", "frm_map_shenshou_valley"))
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	check("completed Valley can revisit the Seven Xuan cliff",
		await _travel(level, "caixia_night_scout", "u3_frm_map_caixia_gate_cliff"))
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	check("completed cliff offers optional travel without reviving the departure objective",
		campaign.has_flag("frm_return_home_completed")
		and level._objective_target_id().is_empty()
		and level._objective_copy().begins_with("篇章完成")
		and level._target_display_label(level._target_by_id("leave_seven_xuan")) == "返回韩家村"
		and level._route_is_open("leave_seven_xuan")
		and campaign.revision == completed_revision_before_return_trip)
	var cliff_return_position: Vector2 = level.to_global(level._target_by_id("leave_seven_xuan").get("position", Vector2.ZERO))
	check("optional nearest-route navigation uses the completed return label",
		str(level.exploration_map._nearest_navigation_target(cliff_return_position).get("label", "")) == "返回韩家村")
	check("completed cliff departure remains a usable return route",
		await _travel(level, "leave_seven_xuan", "frm_map_rural_village"))
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	check("completed cliff revisit preserves progression and starts no Host work",
		campaign.chapter_id == completed_chapter_before_return_trip
		and campaign.flags == completed_flags_before_return_trip
		and campaign.revision == completed_revision_before_return_trip
		and requested_events == completed_events_before_return_trip
		and _xp() == completed_xp_before_return_trip
		and _inventory_signature(Globals.get_player(1)) == completed_inventory_before_return_trip)
	check("completed Village can return to Town after the cliff revisit",
		await _travel(level, "leave_village", "frm_map_qingniu_town"))
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	var completed_return_trip_ok := await _travel(level, "u4_return_to_village", "frm_map_rural_village")
	level = Globals.get_current_level() as FRMWorldLevel
	_track_events(level)
	campaign = level.campaign
	check("completed return route stays usable without lowering the chapter or starting Host work",
		completed_return_trip_ok
		and campaign.chapter_id == completed_chapter_before_return_trip
		and campaign.has_flag("frm_return_home_completed")
		and campaign.flags == completed_flags_before_return_trip
		and requested_events == completed_events_before_return_trip
		and campaign.revision == completed_revision_before_return_trip
		and _xp() == completed_xp_before_return_trip
		and _inventory_signature(Globals.get_player(1)) == completed_inventory_before_return_trip)
	check("complete U4 flow requested exactly four ordered Host events", requested_events == ["frm_event_li_chang_treatment", "frm_event_wind_art_training", "frm_event_caixia_raid", "frm_event_frm_return_home"])
	print("FRM_WORLD_U4_EVENTS ", requested_events)
	_finish()

func _write_practice_process_witness(
		saved_player: DataPlayer,
		player: PlayerEntity,
		save: SaveFileManager,
		host_round_ended: bool,
		ended_round_count: int,
		retry_ack_count: int,
		session_clean: bool,
		resource_baseline_cleared: bool,
		recovered_entry_resources: bool
	) -> bool:
	if saved_player == null or player == null or save == null or save.game_data == null:
		return false
	var weapon_path := player.weapon.resource_path if player.weapon != null else ""
	var weapon_power := player.weapon.power if player.weapon != null else 0
	var witness := {
		"version": 1,
		"source": "live_player_after_host_practice_recovery",
		"host_round_ended": host_round_ended,
		"ended_round_count": ended_round_count,
		"retry_ack_count": retry_ack_count,
		"session_clean": session_clean,
		"resource_baseline_cleared": resource_baseline_cleared,
		"recovered_entry_resources": recovered_entry_resources,
		"save_level": save.game_data.level,
		"hp": player.health_controller.hp,
		"max_hp": player.health_controller.max_hp,
		"mana": player.mana,
		"max_mana": player.max_mana,
		"stamina": player.stamina,
		"max_stamina": player.max_stamina,
		"equipped": player.equipped,
		"weapon_present": player.weapon != null,
		"weapon_path": weapon_path,
		"weapon_power": weapon_power,
		"practice_loadout_id": String(save.game_data.get_valid_practice_loadout_id()),
	}
	var file := FileAccess.open(PRACTICE_PROCESS_WITNESS_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(witness))
	file.close()
	return FileAccess.file_exists(PRACTICE_PROCESS_WITNESS_PATH)

func saved_weapon_matches(saved_weapon: DataWeapon, live_weapon: DataWeapon) -> bool:
	if live_weapon == null:
		return saved_weapon == null
	return saved_weapon != null and saved_weapon.resource_path == live_weapon.resource_path \
		and saved_weapon.power == live_weapon.power

func _load_level(path: String) -> FRMWorldLevel:
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("FRM U4 test could not load scene: " + path)
		return null
	var level := packed.instantiate() as FRMWorldLevel
	get_tree().root.add_child(level)
	await _wait_frames(8)
	await level.init_scene()
	await _wait_frames(2)
	return level

func _track_events(level: FRMWorldLevel) -> void:
	if level != null and not level.story_beat_requested.is_connected(_on_story_beat_requested):
		level.story_beat_requested.connect(_on_story_beat_requested)

func _on_story_beat_requested(event_id: String, _map_id: String) -> void:
	requested_events.append(event_id)

func _interact(level: FRMWorldLevel, target_id: String) -> bool:
	if level == null:
		return false
	var target: Dictionary = level._target_by_id(target_id)
	var player: PlayerEntity = Globals.get_player(1)
	if target.is_empty() or player == null:
		return false
	player.global_position = level.to_global(target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	return level.interact_target(target_id)

func _travel(level: FRMWorldLevel, route_id: String, expected_map_id: String) -> bool:
	if level == null or not await _interact(level, route_id):
		return false
	for _frame in range(480):
		await get_tree().process_frame
		var current := Globals.get_current_level() as FRMWorldLevel
		if current != null and current.map_id == expected_map_id and not SceneManager._loading_in_progress:
			await _wait_frames(3)
			return current.get_path() == NodePath("/root/Level") and current.campaign.get_path() == NodePath("/root/Level/FRMCampaignState")
	return false

func _skip_current_story(level: FRMWorldLevel) -> void:
	await _wait_frames(4)
	for _frame in range(600):
		var conductor := level.get_node_or_null("NPSConductor") as NPSConductor
		if conductor == null or not conductor.active:
			await _wait_frames(4)
			return
		conductor.skip_all()
		await get_tree().process_frame
	push_error("FRM U4 story stage did not finish within the bounded skip loop")

func _wait_frames(count: int) -> void:
	for _frame in range(count):
		await get_tree().physics_frame

func _wait_for_practice_retry(completions: Array[int], expected_count: int) -> bool:
	for _frame in range(120):
		if completions[0] >= expected_count:
			return true
		await get_tree().process_frame
		await get_tree().physics_frame
	return completions[0] >= expected_count

func _wait_for_practice_end(completions: Array[int], expected_count: int) -> bool:
	for _frame in range(120):
		if completions[0] >= expected_count:
			return true
		await get_tree().process_frame
		await get_tree().physics_frame
	return completions[0] >= expected_count

func _xp() -> int:
	var data := DataManager.get_player_data(1) as DataPlayer
	return data.experience if data != null else -1

func _inventory_signature(player: PlayerEntity) -> Array[String]:
	var result: Array[String] = []
	if player == null or player.inventory == null:
		return result
	for item: ContentItem in player.inventory.items:
		if item != null and item.item != null:
			result.append("%s:%d" % [item.item.resource_name, item.quantity])
	return result

func _practice_resolutions_are_observation_only(requests: Array[Dictionary], expected_count: int) -> bool:
	if requests.size() != expected_count:
		return false
	for request: Dictionary in requests:
		if request.get("encounter_id") != &"g08_optional_practice" \
			or request.get("outcome") != &"practice_round_complete" \
			or bool(request.get("canonical_effect", true)) \
			or bool(request.get("progression_request", true)) \
			or bool(request.get("reward_request", true)):
			return false
	return true

func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("FRM_U4_PASS ", label)
	else:
		failed.append(label)
		push_error("FRM_U4_FAIL " + label)

func _finish() -> void:
	await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())
	print(result_marker, " passed=", passed, " failed=", failed.size())
	get_tree().quit(0 if failed.is_empty() else 2)
