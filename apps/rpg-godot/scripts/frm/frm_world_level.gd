class_name FRMWorldLevel
extends Level
const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")
const PLAYER18_IDLE_ART_TRIAL = preload("res://scripts/frm/frm_player18_idle_art_trial.gd")
const WORLD_ROUTE_PROGRESS = preload("res://scripts/frm/reuse/frm_world_route_progress.gd")
const WORLD_HUD_COORDINATOR = preload("res://scripts/frm/reuse/frm_world_hud_coordinator.gd")
const OPENING_FAMILY_PROGRESS = preload("res://scripts/frm/reuse/frm_opening_family_progress.gd")
const PEAK_BOTTLE_PROGRESS = preload("res://scripts/frm/reuse/frm_peak_bottle_progress.gd")
## Playable Han Li opening. Chapter facts follow BOOK-FRM CH0001-CH0010;
## physical traversal, hit points, XP, and temporary straw-practice equipment are gameplay adaptations.

signal interaction_changed(copy: String, action_copy: String)
signal objective_changed(copy: String)
signal story_beat_requested(event_id: String, map_id: String)
signal campaign_world_initialized

const TITLE_SCREEN := "res://scenes/menus/start_screen.tscn"
const WORLD_BOUNDS := FRMWorldGeometry.PLAYABLE_BOUNDS
const MAP_ZOOM_MIN := 0.75
const MAP_ZOOM_MAX := 1.35
const MAP_ZOOM_STEP := 0.1
const NPC_PRESENCE_SCENE := "res://scenes/characters/frm_world_npc.tscn"
const G08_COMBAT_ADAPTER_SCENE := "res://entities/enemies/g08/g08_cultivation_combat_adapter.tscn"
const G08_PRACTICE_ENCOUNTER_SCENE := "res://entities/enemies/g08/g08_optional_practice_encounter.tscn"
const G08_STARTER_PRACTICE_ENCOUNTER_SCENE := "res://entities/enemies/g08/g08_starter_practice_encounter.tscn"
const G08_FORMULA_PRACTICE_TRIAL_SCENE := "res://scenes/g08/g08_formula_practice_trial.tscn"
const G08_PRACTICE_ENCOUNTER_ID: StringName = &"g08_optional_practice"
const G08_PRACTICE_RECOVERY_TIMEOUT_FRAMES := 90
const G08_PRACTICE_FINAL_HIT_GRACE_MSEC := 750
const G08_OPTIONAL_PRACTICE_POSITION := Vector2(780.0, 420.0)
const G08_OPTIONAL_PRACTICE_EXIT_RADIUS := 260.0
## Previously authored Valley anchors that should not compete with late U4 guidance.
const U4_RETIRED_MO_VALLEY_TARGETS := [
	"mo_intro", "medicine_study", "formula_instruction", "formula_session",
	"formula_exam", "after_exam_state", "first_layer", "mo_confession",
	"accept_corpse_insect", "test_claimed_antidote",
]
const U4_RETIRED_ZHANG_VALLEY_TARGETS := ["zhang_tie_meal", "dummy_practice"]
const U4_RETIRED_FOUR_YEAR_VALLEY_TARGETS := [
	"bottle_sealed_exam", "bottle_night", "four_year_passage", "four_year_return",
	"rabbit_liquid_test", "mature_herbs", "confirm_bottle_cycle", "reach_fourth_layer",
	"visit_red_water_peak",
]
const PRACTICE_HIT_SFX_SAMPLE_RATE := 22050
const PRACTICE_HIT_SFX_SECONDS := 0.12
const VALLEY_CALL_BELL_SHA256 := "e31c28ff933d5984f49d845ed3ba27dff364ce206400265dc6dbf4555b2baafa"
const G08_PRACTICE_LOADOUT_LABELS := {
	"impact_drill": "冲击训练：徒手伤害 +2（选用耗体力 6）",
	"fireball_breath": "火弹吐纳：火弹耗灵力 -2（选用耗灵力 4）",
	"step_conditioning": "步法耐力：罗烟步耗体力 -2（选用耗体力 5）",
}
const TECHNIQUE_KEY_BINDINGS := {
	"wind_art": KEY_W,
	"luo_yan_step": KEY_R,
	"fireball": KEY_F,
}
const ITEM_PATHS := {
	"firewood": "res://resources/gameplay/frm/frm_item_firewood.tres",
	"red_berries": "res://resources/gameplay/frm/frm_item_red_berries.tres",
	"steamed_buns": "res://resources/gameplay/frm/frm_item_steamed_buns.tres",
	"herbs": "res://resources/gameplay/frm/frm_item_unidentified_herbs.tres",
	"green_bottle": "res://resources/gameplay/frm/frm_item_green_bottle.tres",
	"practice_rod": "res://resources/gameplay/frm/frm_practice_wooden_rod.tres"
}
const SCENE_PATHS := {
	"village": "res://scenes/levels/frm_han_village.tscn",
	"town": "res://scenes/levels/frm_qingniu_town.tscn",
	"route": "res://scenes/levels/frm_caixia_intake_route.tscn",
	"valley": "res://scenes/levels/frm_shenshou_valley.tscn",
	"peak": "res://scenes/levels/frm_red_water_peak.tscn",
	"gate_cliff": "res://scenes/levels/frm_caixia_gate_cliff.tscn",
	"hidden_pool": "res://scenes/levels/frm_hidden_pool.tscn",
	"hidden_ravine": "res://scenes/levels/frm_hidden_ravine.tscn",
	"mo_ritual_room": "res://scenes/levels/frm_mo_ritual_room.tscn",
	"li_chang_courtyard": "res://scenes/levels/frm_li_chang_courtyard.tscn"
}
const MAP_TITLES := {
	"frm_map_rural_village": "韩家村",
	"frm_map_qingniu_town": "青牛镇",
	"frm_map_caixia_intake_route": "彩霞山入门试路",
	"frm_map_shenshou_valley": "神手谷",
	"frm_map_red_water_peak": "赤水峰",
	"u3_frm_map_caixia_gate_cliff": "彩霞山弟子聚集处",
	"u3_frm_map_hidden_pool": "隐秘山泉",
	"u3_frm_map_hidden_ravine": "荆棘深沟",
	"u3_frm_map_mo_ritual_room": "墨大夫石屋",
	"u3_frm_map_li_chang_courtyard": "李长老住处"
}
const CHARACTER_DIALOGUE_TARGETS := {
	"frm_map_rural_village": {
		"third_uncle": {"character_id": &"frm_char_han_third_uncle", "chapter": 1}
	},
	"frm_map_qingniu_town": {
		"third_uncle_town": {"character_id": &"frm_char_han_third_uncle", "chapter": 2},
		"wang_hufa": {"character_id": &"frm_char_wang_hufa", "chapter": 2}
	},
	"frm_map_caixia_intake_route": {
		"gate_briefing": {"character_id": &"frm_char_yue_tangzhu", "chapter": 3},
		"noon_cutoff": {"character_id": &"frm_char_yue_tangzhu", "chapter": 5}
	},
	"frm_map_shenshou_valley": {
		"zhang_tie_meal": {"character_id": &"frm_char_zhang_tie", "chapter": 6},
		"dummy_practice": {"character_id": &"frm_char_zhang_tie", "chapter": 6},
		"bottle_night": {"character_id": &"frm_char_zhang_tie", "chapter": 11},
		"mo_intro": {"character_id": &"frm_char_mo_dafu", "chapter": 5},
		"medicine_study": {"character_id": &"frm_char_mo_dafu", "chapter": 6},
		"formula_instruction": {"character_id": &"frm_char_mo_dafu", "chapter": 6},
		"formula_exam": {"character_id": &"frm_char_mo_dafu", "chapter": 8},
		"after_exam_state": {"character_id": &"frm_char_mo_dafu", "chapter": 8},
		"first_layer": {"character_id": &"frm_char_mo_dafu", "chapter": 9},
		"mo_confession": {"character_id": &"frm_char_mo_dafu", "chapter": 30}
	},
	"frm_map_red_water_peak": {
		"ask_weapon_lessons": {"character_id": &"frm_char_mo_dafu", "chapter": 10},
		"watch_zhang_tie": {"character_id": &"frm_char_zhang_tie", "chapter": 10}
	},
	"u3_frm_map_hidden_pool": {
		"enter_hidden_ravine": {"character_id": &"frm_char_li_feiyu", "chapter": 41}
	},
	"u3_frm_map_caixia_gate_cliff": {
		"watch_wang_bout": {"character_id": &"frm_char_jin_dongbao", "chapter": 16},
		"watch_li_bout": {"character_id": &"frm_char_jin_dongbao", "chapter": 18}
	}
}
const INTERACT_RANGE := 62.0
const WORLD_OCCLUSION_COLLISION_MASK := 1
const LI_TREATMENT_EVENT := "frm_event_li_chang_treatment"
const LI_TREATMENT_STORY_FLAG := "frm.story.li_chang_treatment.completed"
const WIND_TRAINING_EVENT := "frm_event_wind_art_training"
const WIND_TRAINING_STORY_FLAG := "frm.story.wind_art_training.completed"
const CAIXIA_RAID_EVENT := "frm_event_caixia_raid"
const CAIXIA_RAID_STORY_FLAG := "frm.story.caixia_raid.completed"
const RETURN_HOME_EVENT := "frm_event_frm_return_home"
const RETURN_HOME_STORY_FLAG := "frm.story.frm_return_home.completed"

@export var map_id := "frm_map_rural_village"
@export var source_chapters := "BOOK-FRM CH0001"
@export var map_assembly: FRMWorldMapAssembly

@onready var campaign: FRMCampaignState = $FRMCampaignState
@onready var map_art: FRMMapArt = $Layers/FRMMapArt
@onready var transfers: Node2D = $Transfers
@onready var entities: Node2D = $Entities

var targets: Array[Dictionary] = []
var hud_layer: CanvasLayer
var objective_label: Label
var status_label: Label
var prompt_label: Label
var controls_hint_label: Label
var message_label: Label
var map_title_label: Label
var message_time := 0.0
var _opening_movement_hint_active := false
var refresh_time := 0.0
var configured_player_id := 0
var dummy: Node2D
var dummy_health: HealthController
var current_target_id := ""
var current_interaction_copy := ""
var current_interaction_action := ""
var character_interaction := FRMCharacterInteraction.new()
var active_character_balloon: Node
var _family_dialogue_balloon: Node
var _family_dialogue_resource: DialogueResource
var _campaign_world_initialized := false
var _wind_art_runtime := FRMWindArt.new()
var _wind_art_session_active_seconds := 0.0
var _technique_controls: Control
var _technique_top_row: HBoxContainer
var _technique_toggle_button: Button
var _wind_art_button: Button
var _step_button: Button
var _fireball_button: Button
var _resource_label: Label
var _technique_status_label: Label
var _eye_sight_button: Button
var _eye_sight_aura: FRMEyeSightAura
var _npc_presence_actor: FRMNPCPresenceActor
var _npc_presence_key := ""
var exploration_map: FRMExplorationMap
var _g08_combat_adapter: G08CultivationCombatAdapter
var _g08_combat_player_id := 0
var _g08_practice_encounter: G08PracticeEncounter
var _g08_practice_mode := ""
var _g08_practice_hud_layout_active := false
var _g08_practice_status_panel_was_visible := true
var _g08_practice_attack_in_progress := false
var _g08_practice_attack_hit := false
var _g08_practice_attack_technique: StringName = &""
var _g08_practice_final_hit_feedback_pending := false
var _g08_practice_final_hit_feedback_deadline_msec := 0
var _g08_practice_recovery_generation := 0
var _g08_practice_player_resource_snapshot: Dictionary = {}
var _technique_actions_expanded_by_user := false
var _g08_practice_loadout_adapter: G08PracticeLoadoutAdapter
var _g08_practice_hit_sfx: AudioStreamPlayer
var _g08_practice_hit_sfx_count := 0
var _g08_loadout_session_bound := false
var _g08_loadout_bound_player_id := 0
var _g08_loadout_bound_combat_id := 0
var _practice_loadout_panel: PanelContainer
var _practice_loadout_status_label: Label
var _practice_loadout_options_row: HBoxContainer
var _practice_loadout_buttons: Dictionary = {}
var _practice_mode_buttons: Dictionary = {}
var _practice_start_button: Button
var _practice_settings_button: Button
var _practice_settings_expanded := false
var _practice_selected_mode := "starter"
var _practice_clear_loadout_button: Button
var _frm_status_panel: PanelContainer
var _frm_controls_panel: PanelContainer
var _world_message_panel: PanelContainer
var _formula_practice_trial: G08FormulaPracticeTrial
var _formula_practice_player: PlayerEntity
var _interaction_focus_cue: Node2D
var _interaction_focus_target_id := ""
var _interaction_focus_pulse_time := 0.0

func _ready() -> void:
	var assembly_error := scene_transition_error()
	if not assembly_error.is_empty():
		push_warning("World map assembly rejected: " + assembly_error)
		add_to_group("frm_invalid_world")
		set_process(false)
		set_physics_process(false)
		for child in get_children():
			child.process_mode = Node.PROCESS_MODE_DISABLED
		call_deferred("_show_assembly_recovery")
		return
	map_art.map_id = map_id
	add_to_group("frm_world")
	add_to_group("player_rpg_ui")
	_build_boundaries()
	_build_map()
	_build_interaction_focus_cue()
	_mount_exploration_map()
	_build_hud()
	_mount_formula_practice_trial()
	_build_practice_hit_sfx()
	if not Globals.player_added_to_scene.is_connected(_on_player_added):
		Globals.player_added_to_scene.connect(_on_player_added)
	var existing_player: PlayerEntity = Globals.get_player(1)
	if existing_player != null:
		_configure_player(existing_player)
	_refresh_hud()
	if OS.get_environment("FRM_PLAYER18_IDLE_ART_TRIAL") == "1":
		var player18_trial := PLAYER18_IDLE_ART_TRIAL.new()
		player18_trial.name = "Player18IdleArtTrial"
		add_child(player18_trial)

func _show_assembly_recovery() -> void:
	var layer := CanvasLayer.new()
	layer.name = "AssemblyRecovery"
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	var panel := CenterContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(panel)
	var content := VBoxContainer.new()
	panel.add_child(content)
	var message := Label.new()
	message.text = "地图数据无法加载，当前进度没有写入存档。请返回标题画面并检查地图资源。"
	content.add_child(message)
	var button := Button.new()
	button.name = "ReturnToTitle"
	button.text = "返回标题画面"
	content.add_child(button)
	button.pressed.connect(_return_from_invalid_assembly)
	button.grab_focus()

func _return_from_invalid_assembly() -> void:
	SceneManager.swap_scenes(TITLE_SCREEN, get_tree().root, self, Const.TRANSITION.FADE_TO_BLACK)

func _exit_tree() -> void:
	_restore_formula_practice_player_input()
	var leaving_player: PlayerEntity = Globals.get_player(1)
	if leaving_player != null and leaving_player.health_controller != null and is_instance_valid(leaving_player.health_controller.hp_bar):
		# Debug visibility can hide the player before this map exits. Do not
		# resurrect the template hearts independently of the hidden player.
		leaving_player.health_controller.hp_bar.visible = leaving_player.visible
	if DialogueManager.dialogue_ended.is_connected(_on_family_dialogue_ended):
		DialogueManager.dialogue_ended.disconnect(_on_family_dialogue_ended)
	# Cancel any pending asynchronous practice restore when this map is leaving.
	_g08_practice_recovery_generation += 1

func init_scene() -> void:
	if not scene_transition_error().is_empty():
		return
	# SceneManager queues the outgoing level for deletion before calling this
	# method, so the incoming Level may temporarily be auto-renamed. Wait for
	# the old root to leave, then restore the stable path DataManager serializes.
	for _frame in range(4):
		var existing_level := get_tree().root.get_node_or_null("Level")
		if existing_level == null or existing_level == self:
			break
		await get_tree().process_frame
	if get_parent() == get_tree().root:
		var conflicting_level := get_tree().root.get_node_or_null("Level")
		if conflicting_level != null and conflicting_level != self:
			push_error("FRM map could not claim the stable /root/Level save path after scene transition")
			return
		name = "Level"
	# Preserve the base Level's DataManager-driven SaveFileManager contract,
	# loading only after /root/Level/FRMCampaignState is stable again.
	super.init_scene()
	await get_tree().process_frame
	_sync_u4_progress_from_host()
	if map_id == "frm_map_shenshou_valley" and dummy is FRMTrainingDummy:
		(dummy as FRMTrainingDummy).set_basic_practice_completed(campaign.has_flag("frm_basic_dummy_practice"))
		_refresh_dummy_practice_guidance()
	var player: PlayerEntity = Globals.get_player(1)
	if player != null:
		_configure_player(player)
	if map_id == "frm_map_shenshou_valley" and not campaign.has_flag("frm_shenshou_arrival"):
		campaign.set_flag("frm_shenshou_arrival")
		campaign.last_map_id = map_id
		story_beat_requested.emit("frm_shenshou_arrival", map_id)
	if map_id == "frm_map_red_water_peak":
		campaign.last_map_id = map_id
	_refresh_hud()
	if _should_show_opening_movement_hint():
		_show_opening_movement_hint()
	_campaign_world_initialized = true
	campaign_world_initialized.emit()

func _process(delta: float) -> void:
	if _opening_movement_hint_active and _opening_movement_input_started():
		_dismiss_opening_movement_hint()
	_end_g08_practice_if_player_left_yard()
	_advance_technique_resources(delta)
	if is_instance_valid(_eye_sight_aura) and _eye_sight_aura.is_observing():
		var eye_sight_player: PlayerEntity = Globals.get_player(1)
		if eye_sight_player != null:
			_eye_sight_aura.global_position = eye_sight_player.global_position
	if _g08_practice_final_hit_feedback_pending \
		and Time.get_ticks_msec() > _g08_practice_final_hit_feedback_deadline_msec:
		_clear_g08_practice_final_hit_feedback_pending()
	if is_instance_valid(_interaction_focus_cue) and _interaction_focus_cue.visible:
		_interaction_focus_pulse_time += delta
		var pulse := 0.94 + 0.12 * (0.5 + 0.5 * sin(_interaction_focus_pulse_time * TAU * 1.1))
		_interaction_focus_cue.scale = Vector2.ONE * pulse
	refresh_time += delta
	if refresh_time >= 0.18:
		refresh_time = 0.0
		_refresh_hud()
		_sync_npc_presence()
	if message_time > 0.0:
		message_time -= delta
		if message_time <= 0.0 and is_instance_valid(message_label):
			message_time = 0.0
			_opening_movement_hint_active = false
			message_label.text = ""
			if is_instance_valid(_world_message_panel):
				_world_message_panel.hide()

func _input(event: InputEvent) -> void:
	# Dialogue Manager owns accept/navigation while its balloon is open. In
	# particular E must not also commit the nearby world interaction/NPS beat.
	# Do not consume it here: the native balloon still needs the same event.
	if is_dialogue_open():
		return
	var cliff_choice := get_node_or_null("GateCliffRouteGameplay")
	if cliff_choice != null and cliff_choice.has_method("is_treatment_choice_open") \
		and cliff_choice.is_treatment_choice_open():
		return
	if _formula_practice_trial != null and _formula_practice_trial.is_active():
		return
	if event.is_action_pressed("map_zoom_in") and not (event is InputEventKey and event.echo):
		_adjust_map_zoom(MAP_ZOOM_STEP)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("map_zoom_out") and not (event is InputEventKey and event.echo):
		_adjust_map_zoom(-MAP_ZOOM_STEP)
		get_viewport().set_input_as_handled()
	if event.is_action_pressed("attack") and not (event is InputEventKey and event.echo):
		_show_g08_practice_attack_cooldown_feedback()
	if event.is_action_pressed("interact") and not (event is InputEventKey and event.echo):
		interact()
	elif event.is_action_pressed("character_talk") and not (event is InputEventKey and event.echo):
		talk_to_nearest_character()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo \
		and event.physical_keycode == KEY_V and _eye_sight_input_allowed():
		_toggle_eye_sight()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo \
		and event.physical_keycode == KEY_A and _g08_practice_a_input_is_owned():
		var practice_player: PlayerEntity = Globals.get_player(1)
		var counter_target := _g08_practice_counter_target()
		if practice_player != null and counter_target != null:
			_handle_g08_practice_strike(practice_player.global_position.direction_to(counter_target.global_position))
		elif practice_player != null:
			_handle_g08_practice_strike(practice_player.facing)
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and _technique_input_allowed():
		var technique_id := _technique_for_keycode(event.physical_keycode)
		if not technique_id.is_empty():
			_activate_world_technique(technique_id)
			get_viewport().set_input_as_handled()
		elif event.physical_keycode == KEY_H:
			if _g08_practice_mode == "advanced" and _g08_practice_encounter != null \
				and is_instance_valid(_g08_practice_encounter) and _g08_practice_encounter.active:
				_handle_g08_practice_breath()
				get_viewport().set_input_as_handled()

static func technique_key_label(technique_id: String) -> String:
	var keycode := int(TECHNIQUE_KEY_BINDINGS.get(technique_id, 0))
	return OS.get_keycode_string(keycode) if keycode != 0 else "未绑定"

func _technique_for_keycode(keycode: int) -> StringName:
	for technique_id: String in TECHNIQUE_KEY_BINDINGS:
		if int(TECHNIQUE_KEY_BINDINGS[technique_id]) == keycode:
			match technique_id:
				"wind_art": return G08CultivationCombatAdapter.WIND_ART
				"luo_yan_step": return G08CultivationCombatAdapter.RO_YAN_STEP
				"fireball": return G08CultivationCombatAdapter.FIREBALL
	return &""

func _adjust_map_zoom(amount: float) -> bool:
	var camera := get_node_or_null("GameCamera2D") as Camera2D
	if camera == null or is_zero_approx(amount):
		return false
	var zoom_value := clampf(camera.zoom.x + amount, MAP_ZOOM_MIN, MAP_ZOOM_MAX)
	if is_equal_approx(zoom_value, camera.zoom.x):
		return false
	camera.zoom = Vector2.ONE * zoom_value
	return true

func _technique_input_allowed() -> bool:
	var conductor := get_node_or_null("NPSConductor") as NPSConductor
	return campaign != null and campaign.has_flag("frm_wind_art_training_completed") and (conductor == null or not conductor.active)

func _g08_practice_a_input_is_owned() -> bool:
	if _g08_practice_encounter == null or not is_instance_valid(_g08_practice_encounter) \
		or not _g08_practice_encounter.active:
		return false
	if _g08_practice_mode == "starter" or _g08_practice_counter_target() != null:
		return true
	var player: PlayerEntity = Globals.get_player(1)
	return player != null and player.weapon == null

func _g08_practice_counter_target() -> G08PracticeEnemy:
	if _g08_combat_adapter == null or not is_instance_valid(_g08_combat_adapter) \
		or _g08_combat_adapter.counter_window_remaining <= 0.0:
		return null
	var target := _g08_combat_adapter._counter_target
	return target as G08PracticeEnemy if target != null and is_instance_valid(target) else null

func _show_g08_practice_attack_cooldown_feedback() -> void:
	if _g08_practice_encounter == null or not is_instance_valid(_g08_practice_encounter) \
		or not _g08_practice_encounter.active:
		return
	var player: PlayerEntity = Globals.get_player(1)
	if player == null or player.weapon == null or player.attack_cooldown_timer == null:
		return
	var binding := _input_action_binding("attack")
	if player.is_attacking:
		_show_message("%s 正在收招；当前挥击结束后才能再次攻击。" % binding)
		return
	var remaining := player.attack_cooldown_timer.time_left
	if remaining > 0.02:
		_show_message("%s 攻击正在收招（%.1f 秒）；等待后才能再次挥击。" % [binding, remaining])

func _bind_g08_practice_attack_feedback(player: PlayerEntity) -> void:
	if player != null and not player.action_performed.is_connected(_on_g08_practice_player_action):
		player.action_performed.connect(_on_g08_practice_player_action)
	if _g08_practice_encounter == null or not is_instance_valid(_g08_practice_encounter):
		return
	for enemy in _g08_practice_encounter.enemies:
		if enemy != null and is_instance_valid(enemy) and not enemy.hit_received.is_connected(_on_g08_practice_enemy_hit):
			enemy.hit_received.connect(_on_g08_practice_enemy_hit)

func _on_g08_practice_player_action(action: String) -> void:
	if _g08_practice_encounter == null or not is_instance_valid(_g08_practice_encounter) or not _g08_practice_encounter.active:
		_reset_g08_practice_attack_feedback()
		return
	if action == "attack":
		_g08_practice_attack_hit = false
		_g08_practice_attack_in_progress = true
		_g08_practice_attack_technique = &""
		_show_message("%s 攻击起手；命中判定进行中。" % _input_action_binding("attack"))
	elif action.is_empty() and _g08_practice_attack_in_progress:
		if _g08_practice_attack_hit:
			var result_copy := "武器攻击命中" if _g08_practice_attack_technique == &"weapon" else "攻击命中"
			_show_message("%s；正在收招。" % result_copy)
		else:
			_show_message("攻击落空；正在收招。靠近并面向对手再试。")
		_reset_g08_practice_attack_feedback()

func _reset_g08_practice_attack_feedback() -> void:
	_g08_practice_attack_in_progress = false
	_g08_practice_attack_hit = false
	_g08_practice_attack_technique = &""

func _on_g08_practice_enemy_hit(source: Node2D, amount: int, technique_id: StringName) -> void:
	if _g08_practice_encounter == null or not is_instance_valid(_g08_practice_encounter):
		_clear_g08_practice_final_hit_feedback_pending()
		_reset_g08_practice_attack_feedback()
		return
	var final_hit_latch_is_live := _g08_practice_final_hit_feedback_pending \
		and Time.get_ticks_msec() <= _g08_practice_final_hit_feedback_deadline_msec
	if _g08_practice_final_hit_feedback_pending and not final_hit_latch_is_live:
		_clear_g08_practice_final_hit_feedback_pending()
	var is_finishing_hit := final_hit_latch_is_live and not _g08_practice_encounter.active
	if not _g08_practice_encounter.active and not is_finishing_hit:
		_reset_g08_practice_attack_feedback()
		return
	var player: PlayerEntity = Globals.get_player(1)
	if source != player:
		return
	if technique_id not in [G08CultivationCombatAdapter.FIREBALL, G08CultivationCombatAdapter.PRACTICE_STRIKE,
		G08CultivationCombatAdapter.COUNTER_STRIKE, &"weapon"]:
		return
	_play_g08_practice_hit_sfx()
	if is_finishing_hit:
		_clear_g08_practice_final_hit_feedback_pending()
		if technique_id == G08CultivationCombatAdapter.FIREBALL:
			_show_message("火弹术命中并结束练习回合，造成 %d 点伤害；本场不授予奖励或主线进度。" % amount)
		elif technique_id == G08CultivationCombatAdapter.COUNTER_STRIKE:
			_show_message("A 反击命中并结束练习回合，造成 %d 点伤害；本场不授予奖励或主线进度。" % amount)
		else:
			var result_copy := "武器攻击" if technique_id == &"weapon" else "攻击"
			_show_message("%s命中并结束练习回合；本场不授予奖励或主线进度。" % result_copy)
		_reset_g08_practice_attack_feedback()
		return
	if technique_id == G08CultivationCombatAdapter.FIREBALL:
		_show_message("火弹术命中，造成 %d 点伤害；本场不授予奖励或主线进度。" % amount)
		return
	if technique_id == G08CultivationCombatAdapter.COUNTER_STRIKE:
		_show_message("A 反击命中，造成 %d 点额外伤害；本场不授予奖励或主线进度。" % amount)
		return
	if technique_id == G08CultivationCombatAdapter.PRACTICE_STRIKE:
		_show_message("A 攻击命中，造成 %d 点训练伤害；正在收招，不推进剧情或经验。" % amount)
		return
	if _g08_practice_attack_in_progress:
		_g08_practice_attack_hit = true
		_g08_practice_attack_technique = technique_id

func _build_practice_hit_sfx() -> void:
	_g08_practice_hit_sfx = AudioStreamPlayer.new()
	_g08_practice_hit_sfx.name = "PracticeHitSFX"
	_g08_practice_hit_sfx.bus = "SFX"
	_g08_practice_hit_sfx.volume_db = -8.0
	_g08_practice_hit_sfx.max_polyphony = 2
	_g08_practice_hit_sfx.stream = _make_practice_hit_sfx()
	add_child(_g08_practice_hit_sfx)

func _play_g08_practice_hit_sfx() -> void:
	if not is_instance_valid(_g08_practice_hit_sfx) or _g08_practice_hit_sfx.stream == null:
		return
	_g08_practice_hit_sfx_count += 1
	_g08_practice_hit_sfx.play()

func _make_practice_hit_sfx() -> AudioStreamWAV:
	# Private DOT original is a one-shot replacement for the existing accepted-hit
	# callback. Keep the generated stream when the candidate is absent or altered.
	if OS.get_environment("FRM_PRACTICE_HIT_AUDIO_TRIAL") == "1":
		var candidate_path := OS.get_environment("FRM_PRACTICE_HIT_AUDIO_PATH").strip_edges()
		if candidate_path.is_empty():
			candidate_path = "res://internal_art/audio-runtime-kit-v01/training_straw_wood_hit_020s.wav"
			if not FileAccess.file_exists(candidate_path):
				candidate_path = OS.get_executable_path().get_base_dir().path_join("internal_art/audio-runtime-kit-v01/training_straw_wood_hit_020s.wav")
		const expected_sha256 := "0e5d9e114f97b31e703a8a7fa81e10e8c5c81d81a01c0e3381901fc25d6dbb89"
		if FileAccess.file_exists(candidate_path) and FileAccess.get_sha256(candidate_path).to_lower() == expected_sha256:
			var candidate_stream := AudioStreamWAV.load_from_file(candidate_path)
			if candidate_stream != null:
				candidate_stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
				print("FRM_PRACTICE_HIT_AUDIO_TRIAL_ACTIVE sha256=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % expected_sha256)
				return candidate_stream
		print("FRM_PRACTICE_HIT_AUDIO_TRIAL_REJECTED fallback=generated_hit")
	var frame_count := roundi(float(PRACTICE_HIT_SFX_SAMPLE_RATE) * PRACTICE_HIT_SFX_SECONDS)
	var fade_frames := maxi(1, roundi(float(PRACTICE_HIT_SFX_SAMPLE_RATE) * 0.008))
	var pcm := PackedByteArray()
	pcm.resize(frame_count * 2)
	for frame in range(frame_count):
		var t := float(frame) / float(PRACTICE_HIT_SFX_SAMPLE_RATE)
		var progress := float(frame) / float(frame_count)
		var envelope := minf(1.0, minf(float(frame + 1) / float(fade_frames), float(frame_count - frame) / float(fade_frames)))
		var phase := TAU * (185.0 * t - 42.0 * t * progress)
		var sample := (sin(phase) * 0.28 + sin(TAU * 620.0 * t) * 0.045) * envelope
		pcm.encode_s16(frame * 2, roundi(clampf(sample, -0.8, 0.8) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = PRACTICE_HIT_SFX_SAMPLE_RATE
	stream.stereo = false
	stream.data = pcm
	return stream

func _activate_world_technique(technique: StringName) -> bool:
	if _g08_practice_encounter != null and is_instance_valid(_g08_practice_encounter) and _g08_practice_encounter.active:
		var player: PlayerEntity = Globals.get_player(1)
		if not _technique_input_allowed() or _g08_combat_adapter == null or player == null:
			return false
		_sync_g08_combat_progression()
		var aim_direction := player.facing
		if technique == G08CultivationCombatAdapter.RO_YAN_STEP:
			var move_direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
			if move_direction.length_squared() > 0.000001:
				aim_direction = move_direction
		var result := _g08_combat_adapter.handle_technique_action(technique, aim_direction)
		if not bool(result.get("ok", false)):
			_show_message(_technique_failure_copy(result))
		else:
			match technique:
				G08CultivationCombatAdapter.WIND_ART:
					_show_message("练习战御风诀：持续耗灵力提升移速；本场不推进剧情或修炼标记。")
				G08CultivationCombatAdapter.RO_YAN_STEP:
					_show_message("练习战罗烟步：按方向键侧闪；红色横扫中成功闪避后，金色倒计时内按 A 反击。")
				G08CultivationCombatAdapter.FIREBALL:
					var resource_delta: Dictionary = result.get("resource_delta", {})
					var mana_cost := absi(int(resource_delta.get("mana", 0.0)))
					_show_message("练习战火弹术已施放，消耗 %d 灵力；等待命中判定。本场不授予奖励或主线进度。" % mana_cost)
			_refresh_hud()
		return bool(result.get("ok", false))
	match technique:
		G08CultivationCombatAdapter.WIND_ART: return toggle_wind_art()
		G08CultivationCombatAdapter.RO_YAN_STEP: return use_luo_yan_step()
		G08CultivationCombatAdapter.FIREBALL: return use_fireball_close_contact()
	return false

func _handle_g08_practice_strike(direction: Vector2) -> bool:
	if _g08_combat_adapter == null or not is_instance_valid(_g08_combat_adapter) \
		or _g08_practice_encounter == null or not _g08_practice_encounter.active:
		return false
	var result := _g08_combat_adapter.handle_practice_strike(direction)
	if not bool(result.get("ok", false)):
		_show_message(_practice_strike_failure_copy(str(result.get("code", ""))))
		return false
	_show_message("A 攻击已发出；等待练习命中判定，本场不会推进剧情或经验。")
	return true

func _handle_g08_practice_breath() -> bool:
	if _g08_combat_adapter == null or not is_instance_valid(_g08_combat_adapter) \
		or _g08_practice_mode != "advanced" \
		or _g08_practice_encounter == null or not _g08_practice_encounter.active:
		return false
	var result := _g08_combat_adapter.recover_in_practice()
	if not bool(result.get("ok", false)):
		_show_message(_practice_breath_failure_copy(str(result.get("code", ""))))
		return false
	var resource_delta: Dictionary = result.get("resource_delta", {})
	_show_message("对练调息恢复 %d 点生命，消耗 %.0f 灵力与 %.0f 体力；仅影响本场练习。" % [
		int(result.get("hp_delta", 0)),
		absf(float(resource_delta.get("mana", 0.0))),
		absf(float(resource_delta.get("stamina", 0.0)))
	])
	_refresh_hud()
	return true

func _practice_breath_failure_copy(code: String) -> String:
	match code:
		"health_full": return "生命充盈，无需调息；灵力和体力未消耗。"
		"cooldown": return "调息尚未完成；灵力和体力未消耗。"
		"insufficient_mana": return "灵力不足，无法调息；体力也未消耗。"
		"insufficient_stamina": return "体力不足，无法调息；灵力也未消耗。"
		"player_busy": return "当前动作尚未收招；调息没有开始。"
		"player_down": return "韩立倒地时无法调息；先恢复行动。"
		"layer_locked", "technique_locked": return "这项调息法尚未开放；先完成当前可用的修炼。"
		_: return "当前练习状态无法调息；资源没有消耗。"

func _practice_strike_failure_copy(code: String) -> String:
	var strike_range := 50.0
	if _g08_combat_adapter != null and is_instance_valid(_g08_combat_adapter):
		strike_range = _g08_combat_adapter.tuning.practice_strike_range
	match code:
		"out_of_range": return "A 攻击落空：需面向目标并靠近至 %.0f px 内；目标卡会显示实时距离。" % strike_range
		"cooldown": return "A 攻击正在收招；稍候再挥，不会重复造成伤害。"
		"input_unavailable": return "当前演出或场景转移尚未结束；攻击没有发出。"
		"player_busy": return "当前动作尚未收招；稍候再试。"
		"player_down": return "韩立倒地时无法攻击；先恢复行动。"
		_: return "徒手练习未能命中；当前挥击没有造成伤害。"

func get_wind_art_speed_multiplier() -> float:
	if _g08_combat_adapter != null and is_instance_valid(_g08_combat_adapter) and _g08_combat_adapter.wind_art.wind_art_active:
		return _g08_combat_adapter.wind_art.get_speed_multiplier()
	return _wind_art_runtime.get_speed_multiplier()

func toggle_wind_art() -> bool:
	var player: PlayerEntity = Globals.get_player(1)
	if not campaign.has_flag("frm_wind_art_training_completed") or not _host_story_event_committed(WIND_TRAINING_EVENT, WIND_TRAINING_STORY_FLAG) or not campaign.has_flag("frm_wind_art_unlocked") or campaign.changchun_gong_layer < 8 or player == null:
		_show_message("御风诀要到长春功第八层才可使用；目前只显示已达到本段的修炼范围。")
		return false
	var result: Dictionary
	if _wind_art_runtime.wind_art_active:
		result = _wind_art_runtime.stop_wind_art()
		_show_message("御风诀收势：本次运转 %.1f 秒；冷却 %.1f 秒。" % [
			_wind_art_session_active_seconds, float(result.get("cooldown_remaining", 0.0))])
	else:
		result = _wind_art_runtime.start_wind_art(campaign.changchun_gong_layer, player.mana, 3.0, 1.7, 1.5)
		if not bool(result.get("ok", false)):
			_show_message(_technique_failure_copy(result))
			return false
		_wind_art_session_active_seconds = 0.0
		campaign.set_flag("frm_wind_art_used")
		_show_message("御风诀运转：移动速度提升，持续消耗灵力；按 %s 可收势。" % technique_key_label("wind_art"))
	_refresh_hud()
	return true

func use_luo_yan_step() -> bool:
	var player: PlayerEntity = Globals.get_player(1)
	if not campaign.has_flag("frm_wind_art_training_completed") or not _host_story_event_committed(WIND_TRAINING_EVENT, WIND_TRAINING_STORY_FLAG) or not campaign.has_flag("frm_luo_yan_step_unlocked") or campaign.changchun_gong_layer < 8 or player == null:
		_show_message("罗烟步尚未达到本段可用条件。")
		return false
	var direction := player.facing.normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	var chosen_distance := 0.0
	for distance in [72.0, 48.0, 24.0]:
		if not player.test_move(player.global_transform, direction * float(distance)):
			chosen_distance = float(distance)
			break
	if chosen_distance <= 0.0:
		_show_message("前方落點被地形阻擋；羅煙步未消耗體力。")
		return false
	var result := _wind_art_runtime.try_ro_yan_step(
		campaign.changchun_gong_layer, player.global_position, direction,
		chosen_distance, 84.0, player.stamina, 22.0, 1.25)
	if not bool(result.get("ok", false)):
		_show_message(_technique_failure_copy(result))
		return false
	player.global_position = result.destination
	player.velocity = Vector2.ZERO
	player.stamina = maxf(0.0, player.stamina + float(result.resource_delta.stamina))
	campaign.set_flag("frm_luo_yan_step_used")
	_show_message("羅煙步落在前方安全位置；消耗體力 %.0f。" % absf(float(result.resource_delta.stamina)))
	_refresh_hud()
	return true

func use_fireball_close_contact() -> bool:
	var player: PlayerEntity = Globals.get_player(1)
	if not campaign.has_flag("frm_wind_art_training_completed") or not _host_story_event_committed(WIND_TRAINING_EVENT, WIND_TRAINING_STORY_FLAG) or not campaign.has_flag("frm_fireball_unlocked") or campaign.changchun_gong_layer < 8:
		_show_message("火彈術的近身用法尚未解鎖。")
		return false
	if map_id != "frm_map_shenshou_valley" or player == null or not is_instance_valid(dummy) or player.global_position.distance_to(dummy.global_position) > 106.0:
		_show_message("火彈術需貼近練習草人使用；遠距離目標不會被命中。")
		return false
	if player.mana < 9.0:
		_show_message("靈力不足，火彈術沒有施放；等待靈力恢復。")
		return false
	player.mana = maxf(0.0, player.mana - 9.0)
	if dummy_health != null:
		dummy_health.change_hp(-3, "近身火彈術 · GAMEPLAY_ADAPTATION")
	campaign.set_flag("frm_fireball_close_contact_used")
	_show_message("近身火彈擊中草人，消耗灵力 9；不对远处目标施放。")
	_refresh_hud()
	return true

func _technique_failure_copy(result: Dictionary) -> String:
	match str(result.get("code", "")):
		"layer_locked": return "长春功层数不足；御风诀与罗烟步在第八层门槛前不会生效。"
		"insufficient_mana": return "灵力不足；本次术法未施放。"
		"insufficient_stamina": return "体力不足；本次动作未执行。"
		"cooldown": return "技巧仍在冷却中；资源未消耗。"
		"out_of_range", "invalid_facing": return "靠近并面向对手，再施放火弹；本次未消耗灵力。"
		"player_busy", "step_in_progress": return "当前动作尚未结束；稍候再试，资源未消耗。"
		"technique_locked": return "此术法尚未学会；先完成相应修炼。"
		"player_down", "input_unavailable": return "正在恢复可行动状态；稍候再试。"
	return "术法未能启动；当前资源和位置保持不变。"

func _advance_technique_resources(delta: float) -> void:
	var player: PlayerEntity = Globals.get_player(1)
	if player == null:
		return
	var result := _wind_art_runtime.advance(delta, player.mana)
	if bool(result.get("ok", false)):
		_wind_art_session_active_seconds += float(result.get("active_seconds", 0.0))
		player.mana = clampf(player.mana + float(result.resource_delta.mana), 0.0, player.max_mana)
		if bool(result.get("effect_ended", false)) and str(result.get("end_reason", "")) == "resource_exhausted":
			_show_message("灵力耗尽：御风诀本次运转 %.1f 秒后自动收势。" % _wind_art_session_active_seconds)
	var g08_wind_active := _g08_combat_adapter != null and is_instance_valid(_g08_combat_adapter) and _g08_combat_adapter.wind_art.wind_art_active
	if not _wind_art_runtime.wind_art_active and not g08_wind_active and not player.is_moving:
		player.mana = minf(player.max_mana, player.mana + 2.4 * delta)
		player.stamina = minf(player.max_stamina, player.stamina + 9.0 * delta)
	WORLD_HUD_COORDINATOR.refresh_live_resources(
		{"resource_label": _resource_label, "technique_status_label": _technique_status_label, "wind_art_button": _wind_art_button},
		{"resource_copy": _resource_copy(player), "technique_copy": _technique_copy(),
			"wind_art_active": _wind_art_runtime.wind_art_active, "wind_art_binding": technique_key_label("wind_art")}
	)

func talk_to_nearest_character() -> bool:
	if _dialogue_balloon_is_open(active_character_balloon):
		return false
	if is_instance_valid(_family_dialogue_balloon) and _family_dialogue_balloon.is_inside_tree():
		_show_message("先完成家中对话。")
		return false
	var target := _nearest_character_target()
	var target_spec := _character_dialogue_spec(target)
	if target_spec.is_empty():
		_show_message("靠近当前在场且可交谈的角色，再按 %s 对话。" % _input_action_binding("character_talk"))
		return false
	var conductor := get_node_or_null("NPSConductor") as NPSConductor
	if conductor != null and conductor.active:
		_show_message("先完成当前剧情演出，再和角色交谈。")
		return false
	_sync_npc_presence()
	var actor_matches_live_route := is_instance_valid(_npc_presence_actor) \
		and _npc_presence_actor.is_present() \
		and _npc_presence_actor.character_id == StringName(target_spec.get("character_id", "")) \
		and _npc_presence_actor.map_id == StringName(map_id) \
		and _npc_presence_actor.location_id == StringName(target.get("id", "")) \
		and _npc_presence_actor.source_chapter_number == int(target_spec.get("chapter", 0)) \
		and _npc_presence_actor.is_within_interaction_range()
	if not actor_matches_live_route:
		_show_message("角色当前不在场或不处于此处的剧情时点；主线、奖励和存档没有变化。")
		return false
	var player: PlayerEntity = Globals.get_player(1)
	var npc_world_position := _npc_presence_actor.global_position
	var npc_ray_target := target.duplicate(true)
	npc_ray_target["position"] = to_local(npc_world_position)
	if player == null or npc_world_position.distance_to(to_global(target.position)) > 0.5 \
		or player.global_position.distance_to(npc_world_position) > INTERACT_RANGE \
		or not _target_line_of_sight_is_clear(npc_ray_target, player):
		_show_message("角色被地形遮挡；请沿可通行路线靠近后再交谈。")
		return false
	var presence_result := _npc_presence_actor.request_interaction()
	if presence_result != OK:
		_show_message("角色暂时无法回应；主线、奖励和存档没有变化。")
		return false
	active_character_balloon = _npc_presence_actor.active_dialogue_balloon
	return true


## Read-only dialogue state for the field UI and scene interaction cues.
func is_dialogue_open() -> bool:
	if _dialogue_balloon_is_open(active_character_balloon):
		return true
	return _family_dialogue_resource != null \
		and is_instance_valid(_family_dialogue_balloon) \
		and not _family_dialogue_balloon.is_queued_for_deletion()


func _dialogue_balloon_is_open(balloon: Variant) -> bool:
	if not is_instance_valid(balloon) or not balloon is Node:
		return false
	return (balloon as Node).is_inside_tree()


## Mounts one live character at the nearest authored dialogue target. The actor
## is just the existing authored Character presentation; source gates and all
## durable effects remain in this Host.
func _sync_npc_presence() -> void:
	var target := _nearest_character_target()
	var target_spec := _character_dialogue_spec(target)
	if target_spec.is_empty():
		if is_instance_valid(_npc_presence_actor):
			_npc_presence_actor.deactivate_presence()
		_npc_presence_key = ""
		return
	var character_id := StringName(target_spec.get("character_id", ""))
	var location_id := StringName(target.get("id", ""))
	var chapter_number := int(target_spec.get("chapter", 0))
	var next_key := "%s|%s|%s|%d" % [String(character_id), map_id, String(location_id), chapter_number]
	var player: PlayerEntity = Globals.get_player(1)
	if player == null:
		return
	if not is_instance_valid(_npc_presence_actor):
		var actor_scene := load(NPC_PRESENCE_SCENE) as PackedScene
		if actor_scene == null:
			push_error("FRM world NPC presence scene is missing")
			return
		_npc_presence_actor = actor_scene.instantiate() as FRMNPCPresenceActor
		if _npc_presence_actor == null:
			push_error("FRM world NPC presence scene has an invalid root")
			return
		_npc_presence_actor.name = "FRMActiveWorldNPC"
		entities.add_child(_npc_presence_actor)
		_npc_presence_actor.private_topic_record_requested.connect(_on_npc_private_topic_requested)
	if _npc_presence_key != next_key:
		_npc_presence_actor.global_position = to_global(target.position)
		var configured := _npc_presence_actor.configure_presence(character_id, StringName(map_id), location_id, chapter_number, player)
		if configured != OK:
			_npc_presence_actor.hide()
			_npc_presence_key = ""
			return
		var saved_memory := _host_private_memory_snapshot(character_id)
		if not saved_memory.is_empty():
			_npc_presence_actor.restore_host_private_memory(saved_memory)
		_npc_presence_key = next_key
	else:
		_npc_presence_actor.global_position = to_global(target.position)
		_npc_presence_actor.set_player(player)
		_npc_presence_actor.show()


## NPC presentation follows the closest authored character anchor even when a
## nearby discovery marker is the current E target. This lets a correctly
## situated NPC react to an accepted find without changing which action E selects.
func _nearest_character_target() -> Dictionary:
	var player: PlayerEntity = Globals.get_player(1)
	if player == null:
		return {}
	var nearest: Dictionary = {}
	var nearest_distance := INTERACT_RANGE
	for target: Dictionary in targets:
		if _character_dialogue_spec(target).is_empty():
			continue
		if not _target_is_ready(str(target.id)) and str(target.id) != "mo_intro":
			continue
		var target_world_position := to_global(target.position)
		var distance := player.global_position.distance_to(target_world_position)
		if distance <= nearest_distance and _target_line_of_sight_is_clear(target, player):
			nearest_distance = distance
			nearest = target
	return nearest


func _react_to_world_activity(activity_id: StringName) -> Dictionary:
	_sync_npc_presence()
	if not is_instance_valid(_npc_presence_actor) or not _npc_presence_actor.is_present():
		return {"accepted": false, "reason": "no_nearby_source_valid_npc"}
	var result: Dictionary = _npc_presence_actor.react_to_world_activity(activity_id)
	return result


func _host_private_memory_snapshot(character_id: StringName) -> Dictionary:
	var owner: SaveFileManager = DataManager.get_file_data()
	if owner == null or owner.game_data == null:
		return {}
	var character_state: Variant = owner.game_data.npc_personal_state.get(String(character_id), {})
	if not character_state is Dictionary:
		return {}
	var explore: Variant = character_state.get("frm_character_explore", {})
	return explore.duplicate(true) if explore is Dictionary else {}


## Host-side acceptance for an authored Explore response. The request can only
## update private NPC continuity after actor identity, source route, topic and
## live proximity all match the currently mounted world character.
func _on_npc_private_topic_requested(request: FRMCharacterPrivateTopicRequest) -> void:
	if request == null or not is_instance_valid(_npc_presence_actor):
		return
	var actor := _npc_presence_actor
	if not actor.is_present() or not actor.is_within_interaction_range():
		return
	if request.character_id != actor.character_id \
		or request.map_id != StringName(map_id) \
		or request.map_id != actor.map_id \
		or request.location_id != actor.location_id \
		or request.chapter_number != actor.source_chapter_number:
		return
	if actor.profile == null or not String(request.topic_id) in actor.profile.explore_topics:
		return
	if actor.profile.presence_route_at(request.map_id, request.location_id, request.chapter_number).is_empty():
		return
	var owner: SaveFileManager = DataManager.get_file_data()
	if owner == null:
		return
	if owner.game_data == null:
		owner.game_data = DataGame.new()
	var old_state := owner.game_data.npc_personal_state.duplicate(true)
	var char_key := String(request.character_id)
	var char_state: Variant = old_state.get(char_key, {})
	if not char_state is Dictionary:
		return
	var explore: Variant = char_state.get("frm_character_explore", {
		"schema_version": 1,
		"interaction_count": 0,
		"topics_seen": [],
		"private_memories": [],
		"topic_first_seen_at": {},
		"last_topic_id": "",
	})
	if not explore is Dictionary or int(explore.get("schema_version", 1)) != 1:
		return
	var topics: Variant = explore.get("topics_seen", [])
	var memories: Variant = explore.get("private_memories", [])
	var first_seen: Variant = explore.get("topic_first_seen_at", {})
	if not topics is Array or not memories is Array or not first_seen is Dictionary:
		return
	var prior_explore: Dictionary = explore.duplicate(true)
	var topic_key := String(request.topic_id)
	if topic_key not in topics:
		topics.append(topic_key)
	var memory_id := "%s.%s" % [char_key, topic_key]
	if memory_id not in memories:
		memories.append(memory_id)
	if not first_seen.has(topic_key):
		first_seen[topic_key] = request.chapter_number
	explore["interaction_count"] = int(explore.get("interaction_count", 0)) + 1
	explore["topics_seen"] = topics
	explore["private_memories"] = memories
	explore["topic_first_seen_at"] = first_seen
	explore["last_topic_id"] = topic_key
	char_state["frm_character_explore"] = explore
	var next_state := old_state.duplicate(true)
	next_state[char_key] = char_state
	owner.game_data.npc_personal_state = next_state
	if DataManager.save_game() != OK:
		owner.game_data.npc_personal_state = old_state
		actor.restore_host_private_memory(prior_explore)
		_show_message("对话记忆未能写入存档；其他世界状态保持不变。")

func _character_dialogue_spec(target: Dictionary) -> Dictionary:
	if target.is_empty():
		return {}
	var target_id := str(target.get("id", ""))
	if target_id == "bottle_night" \
		and (not campaign.has_flag("frm_green_bottle_found") \
		or not _host_story_event_committed("frm_event_mysterious_bottle_sealed", "frm.story.mysterious_bottle.sealed_observed") \
		or campaign.has_flag("frm_bottle_green_drop_seen") \
		or int(campaign.get("bottle_nights_observed")) > 0):
		return {}
	if target_id == "bottle_night":
		var bottle_gameplay := get_node_or_null("ValleyBottleRouteGameplay")
		if bottle_gameplay != null and bottle_gameplay.has_method("is_observation_active") \
			and bool(bottle_gameplay.call("is_observation_active")):
			return {}
	if target_id == "formula_exam" and not campaign.has_flag("frm_formula_exam_passed"):
		return {}
	if target_id == "noon_cutoff" and not campaign.has_flag("frm_record_disciple"):
		return {}
	if map_id == "u3_frm_map_caixia_gate_cliff":
		if target_id == "watch_wang_bout" and campaign.has_flag("frm_spectated_wang_bout"):
			return {}
		if target_id == "watch_li_bout":
			if not campaign.has_flag("frm_spectated_wang_bout") or campaign.has_flag("frm_li_stream_found"):
				return {}
	var map_targets: Dictionary = CHARACTER_DIALOGUE_TARGETS.get(map_id, {})
	var spec: Variant = map_targets.get(target_id, {})
	if not spec is Dictionary:
		return {}
	# Old training markers remain revisitable, but cannot revive Zhang Tie
	# after the Host has identified the iron servant as Quhun.
	if StringName(spec.get("character_id", "")) == &"frm_char_zhang_tie" \
		and campaign.has_flag("frm_quhun_named"):
		return {}
	if map_id == "u3_frm_map_caixia_gate_cliff" and target_id == "watch_li_bout" \
		and campaign.has_flag("frm_spectated_li_bout"):
		spec = spec.duplicate(true)
		spec["chapter"] = 19
	if StringName(spec.get("character_id", "")) == &"frm_char_mo_dafu" \
		and not _mo_agent_target_is_current(target_id):
		return {}
	return spec.duplicate(true)

func interact() -> bool:
	if is_dialogue_open():
		return false
	var target := _nearest_target(true)
	if target.is_empty():
		_show_message(_localized_world_copy(
			"FRM_WORLD_NO_TARGET", "走近地图标记，再按 %s 互动。"
		) % [_input_action_binding("interact")])
		return false
	var action: Callable = target.get("action", Callable())
	if not action.is_valid():
		return false
	var result: Variant = action.call()
	return result == null or bool(result)

## Exposed for the native HUD and deterministic gameplay tests; still enforces real proximity.
func interact_target(target_id: String) -> bool:
	if is_dialogue_open():
		return false
	var target := _target_by_id(target_id)
	if target.is_empty():
		return false
	var player: PlayerEntity = Globals.get_player(1)
	if player == null or player.global_position.distance_to(to_global(target.position)) > INTERACT_RANGE:
		return false
	if not _target_line_of_sight_is_clear(target, player):
		return false
	if not _target_is_ready(str(target.id)):
		return false
	var action: Callable = target.get("action", Callable())
	if not action.is_valid():
		return false
	var result: Variant = action.call()
	return result == null or bool(result)

func get_frm_ui_context() -> Dictionary:
	var target := _nearest_target(true)
	if target.is_empty():
		target = _nearest_character_target()
	var target_id := str(target.get("id", ""))
	return {
		"map_id": map_id,
		"chapter_id": campaign.chapter_id,
		"objective": _objective_display_copy(),
		"objective_target_id": _objective_target_id(),
		"prompt": _target_display_label(target) if _opening_target_is_ready(target_id) else "",
		"action": _interaction_action_copy(target),
		"status": _status_copy()
	}

## Builds a narrowly scoped, Host-derived Mo Dafu observation only while Han is
## beside one of the authored Mo targets. The UI submits text only; it cannot
## choose actor, source chapter, timepoint, or beat.
func get_mo_agent_context() -> Dictionary:
	if map_id not in ["frm_map_shenshou_valley", "frm_map_red_water_peak"]:
		return {}
	var conductor := get_node_or_null("NPSConductor") as NPSConductor
	if conductor != null and conductor.active:
		return {}
	if is_instance_valid(active_character_balloon) and active_character_balloon.is_inside_tree():
		return {}
	var target := _nearest_character_target()
	var target_id := str(target.get("id", ""))
	var target_spec := _character_dialogue_spec(target)
	if str(target_spec.get("character_id", "")) != "frm_char_mo_dafu":
		return {}
	if target_id not in ["mo_intro", "medicine_study", "formula_instruction", "after_exam_state", "first_layer", "ask_weapon_lessons", "mo_confession"]:
		return {}
	if not _mo_agent_target_is_current(target_id):
		return {}
	return FRMMoDafuObservation.host_context_for_chapter(int(target_spec.get("chapter", 0)))

## Host validation for the only optional Agent proposal. This is deliberately a
## presentation-only approval and never applies or persists a gameplay effect.
func validate_mo_agent_presentation_proposal(proposal: FRMAgentProposal) -> bool:
	var context := get_mo_agent_context()
	if proposal == null or context.is_empty():
		return false
	var chapter_number := int(context.get("source_chapter_number", 0))
	return proposal.is_bounded_for(chapter_number, str(context.get("beat_id", "")))

func _mo_agent_target_is_current(target_id: String) -> bool:
	if campaign.has_flag("frm_mo_dead"):
		return false
	match target_id:
		"mo_intro": return map_id == "frm_map_shenshou_valley"
		"medicine_study": return campaign.has_flag("frm_mo_medicine_instruction")
		"formula_instruction": return campaign.has_flag("frm_basic_dummy_practice")
		"formula_exam": return campaign.has_flag("frm_formula_exam_passed")
		"after_exam_state": return campaign.has_flag("frm_formula_exam_passed")
		"first_layer": return campaign.has_flag("frm_formal_disciple")
		"ask_weapon_lessons": return map_id == "frm_map_red_water_peak" and campaign.has_flag("frm_first_layer_passed")
		"mo_confession": return map_id == "frm_map_shenshou_valley" \
			and campaign.chapter_id == "u3_frm_gc_four_year_return" \
			and campaign.has_flag("frm_four_years_later") \
			and campaign.has_flag("frm_fourth_layer_reached") \
			and not campaign.has_flag("frm_mo_confession_heard")
	return false

func _build_boundaries() -> void:
	var bounds := WORLD_BOUNDS
	var half_wall := FRMWorldGeometry.BOUNDARY_THICKNESS * 0.5
	_add_wall(
		Vector2(bounds.position.x - half_wall, bounds.get_center().y),
		Vector2(FRMWorldGeometry.BOUNDARY_THICKNESS, bounds.size.y + FRMWorldGeometry.VERTICAL_BOUNDARY_OVERHANG),
		"WorldBoundaryLeft"
	)
	_add_wall(
		Vector2(bounds.end.x + half_wall, bounds.get_center().y),
		Vector2(FRMWorldGeometry.BOUNDARY_THICKNESS, bounds.size.y + FRMWorldGeometry.VERTICAL_BOUNDARY_OVERHANG),
		"WorldBoundaryRight"
	)
	_add_wall(
		Vector2(bounds.get_center().x, bounds.position.y - half_wall),
		Vector2(bounds.size.x + FRMWorldGeometry.HORIZONTAL_BOUNDARY_OVERHANG, FRMWorldGeometry.BOUNDARY_THICKNESS),
		"WorldBoundaryTop"
	)
	_add_wall(
		Vector2(bounds.get_center().x, bounds.end.y + half_wall),
		Vector2(bounds.size.x + FRMWorldGeometry.HORIZONTAL_BOUNDARY_OVERHANG, FRMWorldGeometry.BOUNDARY_THICKNESS),
		"WorldBoundaryBottom"
	)
	var camera: Camera2D = get_node_or_null("GameCamera2D")
	if camera != null:
		camera.limit_left = int(bounds.position.x)
		camera.limit_top = int(bounds.position.y)
		camera.limit_right = int(bounds.end.x)
		camera.limit_bottom = int(bounds.end.y)

func _add_wall(center: Vector2, size: Vector2, wall_name: String) -> void:
	var wall := StaticBody2D.new()
	wall.name = wall_name
	wall.position = center
	wall.collision_layer = 1
	wall.collision_mask = 0
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var rectangle := RectangleShape2D.new()
	rectangle.size = size
	shape.shape = rectangle
	wall.add_child(shape)
	add_child(wall)

func _build_map() -> void:
	targets.clear()
	match map_id:
		"frm_map_rural_village": _build_village()
		"frm_map_qingniu_town": _build_town()
		"frm_map_caixia_intake_route": _build_intake_route()
		"frm_map_shenshou_valley": _build_shenshou_valley()
		"frm_map_red_water_peak": _build_red_water_peak()
		"u3_frm_map_caixia_gate_cliff": _build_caixia_gate_cliff()
		"u3_frm_map_hidden_pool": _build_hidden_pool()
		"u3_frm_map_hidden_ravine": _build_hidden_ravine()
		"u3_frm_map_mo_ritual_room": _build_mo_ritual_room()
		"u3_frm_map_li_chang_courtyard": _build_li_chang_courtyard()
		_:
			push_error("Unknown FRM map id: %s" % map_id)
	map_art.set_landmarks(_landmark_data())


func _mount_exploration_map() -> void:
	var packed := load("res://scenes/levels/frm_exploration_map.tscn") as PackedScene
	if packed == null:
		push_error("FRM exploration map component is missing")
		return
	exploration_map = packed.instantiate() as FRMExplorationMap
	if exploration_map == null:
		push_error("FRM exploration map component has an invalid root")
		return
	exploration_map.name = "FRMExplorationMap"
	add_child(exploration_map)
	exploration_map.discovery_requested.connect(_on_discovery_requested)
	_initialize_exploration_map.call_deferred()


func _initialize_exploration_map() -> void:
	await get_tree().process_frame
	if is_instance_valid(exploration_map):
		exploration_map.set_discovered_ids(_known_discoveries_for_map(map_id))


func _known_discoveries_for_map(requested_map_id: String) -> Array:
	var owner: SaveFileManager = DataManager.get_file_data()
	if owner == null or owner.game_data == null:
		return []
	var state: Variant = owner.game_data.map_exploration_state
	if not state is Dictionary or int(state.get("schema_version", -1)) != 1:
		return []
	var by_map: Variant = state.get("by_map", {})
	if not by_map is Dictionary:
		return []
	var discovered: Variant = by_map.get(requested_map_id, [])
	return discovered.duplicate(true) if discovered is Array else []


## Host acceptance and durable persistence for a submitted map discovery. The
## component owns only local geometry; DataGame stores accepted player finds.
func _on_discovery_requested(requested_map_id: String, discovery_id: String) -> void:
	if not is_instance_valid(exploration_map) or requested_map_id != map_id:
		return
	var player: PlayerEntity = Globals.get_player(1)
	if not exploration_map.is_discovery_pending(discovery_id) \
		or discovery_id not in exploration_map.get_discovery_ids() \
		or player == null \
		or player.global_position.distance_to(exploration_map.get_discovery_position(discovery_id)) > 62.0:
		exploration_map.resolve_discovery_request(requested_map_id, discovery_id, false)
		return
	var owner: SaveFileManager = DataManager.get_file_data()
	if owner == null:
		exploration_map.resolve_discovery_request(requested_map_id, discovery_id, false)
		return
	if owner.game_data == null:
		owner.game_data = DataGame.new()
	var old_state: Dictionary = owner.game_data.map_exploration_state.duplicate(true)
	var state := old_state.duplicate(true)
	if state.is_empty():
		state = {"schema_version": 1, "by_map": {}}
	if int(state.get("schema_version", -1)) != 1 or not state.get("by_map", {}) is Dictionary:
		exploration_map.resolve_discovery_request(requested_map_id, discovery_id, false)
		return
	var by_map: Dictionary = state["by_map"].duplicate(true)
	var discoveries: Variant = by_map.get(requested_map_id, [])
	if not discoveries is Array:
		exploration_map.resolve_discovery_request(requested_map_id, discovery_id, false)
		return
	if discovery_id in discoveries:
		exploration_map.resolve_discovery_request(requested_map_id, discovery_id, true, false)
		return
	discoveries.append(discovery_id)
	by_map[requested_map_id] = discoveries
	state["by_map"] = by_map
	owner.game_data.map_exploration_state = state
	var save_result := DataManager.save_game()
	if save_result != OK:
		owner.game_data.map_exploration_state = old_state
	# The world already owns a short feedback strip; standalone maps retain their card.
	exploration_map.resolve_discovery_request(requested_map_id, discovery_id, save_result == OK, false)
	if save_result == OK:
		_show_message("已记下：%s" % exploration_map.get_discovery_name(discovery_id))
		if requested_map_id == "frm_map_rural_village" and discovery_id == "creek_stones":
			_react_to_world_activity(&"discovery")
	else:
		_show_message("地图线索未能写入存档；其他世界状态保持不变。")

func _build_village() -> void:
	_mount_map_assembly(preload("res://resources/maps/frm/village-assembly.tres"), {
		"gather_firewood": _gather_firewood, "pick_red_berries": _pick_red_berries,
		"speak_family": _speak_family, "third_uncle": _meet_third_uncle, "frm_return_home": _complete_return_home,
	})

func _build_town() -> void:
	_mount_map_assembly(preload("res://resources/maps/frm/town-assembly.tres"), {
		"third_uncle_town": _rest_at_qingniu, "wang_hufa": _meet_wang_hufa,
	})

func scene_transition_error() -> String:
	var defaults := {
		"frm_map_rural_village": preload("res://resources/maps/frm/village-assembly.tres"),
		"frm_map_qingniu_town": preload("res://resources/maps/frm/town-assembly.tres"),
	}
	if not defaults.has(map_id):
		return "" if map_assembly == null else "map_id_mismatch"
	var selected: FRMWorldMapAssembly = map_assembly if map_assembly != null else defaults[map_id]
	if selected.map_id != map_id:
		return "map_id_mismatch"
	return selected.validation_error()

func _mount_map_assembly(default_assembly: FRMWorldMapAssembly, actions: Dictionary) -> void:
	var selected := map_assembly if map_assembly != null else default_assembly
	if not selected.mount_into(self, actions):
		push_error("World map assembly rejected: " + selected.validation_error())

func _build_intake_route() -> void:
	source_chapters = "BOOK-FRM CH0003-CH0005 · 七玄门入门试路"
	_register("gate_briefing", "听取入门试路说明", Vector2(170, 310), Color("d4bc7e"), _gate_briefing)
	_register("bamboo_slope", "沿竹坡上行", Vector2(304, 392), Color("98ad79"), _bamboo_checkpoint)
	_register("rock_face", "寻找岩壁落脚处", Vector2(510, 286), Color("abb0a2"), _rock_checkpoint)
	_register("rope_climb", "沿绳索攀过陡处", Vector2(740, 208), Color("c8ac78"), _rope_checkpoint)
	_register("noon_cutoff", "听候午时收队", Vector2(922, 390), Color("d7c88f"), _finish_trial_route)
	_add_arrival("CaixiaFromTown", Vector2(76, 470))
	_add_route("move_to_shenshou_valley", "随墨大夫前往神手谷", Vector2(914, 480), "valley", "ValleyFromTrial", "record_disciple")

func _build_shenshou_valley() -> void:
	# CH0011-14 returns to the existing valley; later valley milestones are source-faithful,
	# while all spatial shortcuts and player-operated pacing are GAMEPLAY_ADAPTATION.
	source_chapters = "BOOK-FRM CH0005-CH0068 · 神手谷"
	_register("zhang_tie_meal", "与张铁会合", Vector2(256, 325), Color("aab69a"), _receive_zhang_tie_meal)
	_register("mo_intro", "向墨大夫学习采药与医理", Vector2(424, 276), Color("c9aa73"), _meet_mo)
	_register("herbs", "辨认药圃里的草药", Vector2(676, 404), Color("93ae78"), _gather_herbs)
	_register("medicine_study", "把采来的草药交给墨大夫", Vector2(500, 330), Color("d6c18d"), _study_medicine)
	_register("dummy_practice", "草人基础练习", Vector2(728, 352), Color("c79261"), _begin_dummy_practice)
	_register("formula_instruction", "听墨大夫讲授无名口诀", Vector2(412, 218), Color("a7bed2"), _begin_formula)
	_register("formula_session", "静心练习口诀", Vector2(551, 224), Color("a7bed2"), _practice_formula)
	_register("formula_exam", "参加口诀考校（仅一次）", Vector2(665, 235), Color("e0ce97"), _take_formula_exam)
	_register("after_exam_state", "整理考校后的练习记录", Vector2(775, 264), Color("b8c8a5"), _review_after_exam)
	_register("first_layer", "依口诀完成第一层试炼", Vector2(858, 327), Color("d1ad71"), _pass_first_layer)
	_register("bottle_sealed_exam", "检查并收起未打开的小瓶", Vector2(126, 195), Color("6eb080"), _inspect_sealed_bottle)
	_register("bottle_night", "夜间观察小瓶（八夜循环）", Vector2(260, 202), Color("9aaed0"), _observe_bottle_night)
	_register("four_year_passage", "进入四年后的故事时点", Vector2(385, 192), Color("c7b47b"), _four_year_passage)
	_register("rabbit_liquid_test", "进行受控药液观察（两只兔子）", Vector2(126, 402), Color("b89974"), _test_green_liquid_on_rabbits)
	_register("mature_herbs", "观察药液对药草的影响", Vector2(252, 407), Color("86a66e"), _mature_herbs)
	_register("confirm_bottle_cycle", "等待并确认下一滴药液", Vector2(380, 410), Color("91a7a0"), _confirm_bottle_cycle)
	_register("reach_fourth_layer", "记录服药后的修炼进展", Vector2(510, 408), Color("a7bed2"), _reach_fourth_layer)
	_register("mo_confession", "听墨大夫说明其身份与要求", Vector2(640, 405), Color("c9aa73"), _hear_mo_confession)
	_register("accept_corpse_insect", "接受受制的期限安排", Vector2(770, 405), Color("9d8e72"), _accept_corpse_insect_threat)
	_register("test_claimed_antidote", "检验墨大夫所给的解药", Vector2(895, 405), Color("b09077"), _test_claimed_antidote)
	_register("take_medical_duties", "接手谷中医治事务", Vector2(138, 294), Color("a4b88e"), _take_medical_duties)
	_register("find_last_two_layers", "检查长春功后两层口诀", Vector2(295, 294), Color("9aaed0"), _find_last_two_layers)
	_register("secure_private_valley", "争取独自使用神手谷", Vector2(452, 294), Color("c9aa73"), _secure_private_valley)
	_register("decline_maid_offer", "拒绝侍女安排", Vector2(610, 294), Color("a18d7a"), _decline_maid_offer)
	_register("valley_bell_rule", "在谷口立下敲钟会见规则", Vector2(767, 294), Color("d3bd8a"), _set_valley_bell_rule)
	_register("practice_fireball", "练习火弹术（仅部分掌握）", Vector2(144, 165), Color("cf8964"), _practice_fireball)
	_register("practice_eye_sight", "练习天眼术（辅助观察）", Vector2(308, 165), Color("92a8c0"), _practice_eye_sight)
	_register("attempt_other_spells", "尝试其余入门法术（仍未掌握）", Vector2(471, 165), Color("a090ac"), _attempt_other_spells)
	_register("u4_wind_training", "开始术法训练", Vector2(914, 158), Color("a8bdc0"), _begin_wind_art_training)
	_register("u4_wind_art", "御风诀：持续行进（%s）" % technique_key_label("wind_art"), Vector2(146, 116), Color("a8bdc0"), toggle_wind_art)
	_register("u4_luo_yan_step", "罗烟步：安全短跃（%s）" % technique_key_label("luo_yan_step"), Vector2(242, 116), Color("a4b786"), use_luo_yan_step)
	_register("u4_fireball", "火弹术：近身草人（%s）" % technique_key_label("fireball"), Vector2(754, 352), Color("cf8964"), use_fireball_close_contact)
	_register("g08_optional_practice", "可选对练", G08_OPTIONAL_PRACTICE_POSITION, Color("c88966"), _begin_g08_practice_encounter)
	_add_arrival("ValleyFromTrial", Vector2(84, 455))
	_add_arrival("ValleyFromPeak", Vector2(914, 450))
	_add_arrival("ValleyFromTreatment", Vector2(84, 490))
	_add_arrival("ValleyFromGateCliff", Vector2(390, 500))
	_add_arrival("ValleyFromPool", Vector2(510, 500))
	_add_arrival("ValleyAfterMo", Vector2(630, 500))
	_add_route("visit_red_water_peak", "前往赤水峰看望张铁", Vector2(917, 372), "peak", "PeakFromValley", "red_water_peak")
	_add_route("four_year_return", "前往彩霞山弟子聚集处", Vector2(914, 477), "gate_cliff", "GateCliffFromValley", "four_year_return")
	_add_route("hidden_pool", "前往隐秘山泉会面处", Vector2(82, 504), "hidden_pool", "PoolFromValley", "hidden_pool")
	_add_route("answer_poisoned_elder_bell", "应谷口钟声前往求医处", Vector2(788, 523), "li_chang_courtyard", "CourtyardFromValley", "poisoned_elder_call")
	_add_route("caixia_night_scout", "运用三种训练能力，夜探七玄门", Vector2(918, 523), "gate_cliff", "GateCliffFromTraining", "caixia_infiltration")
	_create_training_dummy()

func _build_red_water_peak() -> void:
	source_chapters = "BOOK-FRM CH0010 · 赤水峰"
	_register("ask_weapon_lessons", "询问能否学习兵器", Vector2(304, 310), Color("bbc0a7"), _ask_weapon_lessons)
	_register("watch_zhang_tie", "远观张铁练习象甲功", Vector2(590, 190), Color("d0b880"), _watch_zhang_tie)
	_register("peak_scree_drill", "听声练习避开落石（可重复）", Vector2(734, 268), Color("d78563"), _begin_peak_scree_drill)
	_register("green_bottle", "查看落叶下的绿色小瓶", Vector2(890, 405), Color("6eb080"), _find_green_bottle)
	_add_arrival("PeakFromValley", Vector2(106, 450))
	_add_route("return_to_shenshou_valley", "返回神手谷", Vector2(164, 494), "valley", "ValleyFromPeak", "return_to_valley")

func _begin_peak_scree_drill() -> bool:
	if map_id != "frm_map_red_water_peak":
		return false
	var drill := get_node_or_null("PeakScreeDrill")
	if drill == null or not drill.has_method("begin_attempt"):
		_show_message("落石练习暂不可用；当前地图和进度保持不变。")
		return false
	return bool(drill.call("begin_attempt"))

## Host validation for the optional, scene-local Red Water Peak drill. The
## drill may request one bounded HP hit, but it cannot edit player resources.
func resolve_peak_scree_drill_miss() -> StringName:
	var drill: Node = get_node_or_null("PeakScreeDrill")
	if map_id != "frm_map_red_water_peak" or drill == null \
		or not drill.has_method("impact_request_is_open") \
		or not bool(drill.call("impact_request_is_open")):
		return &"rejected"
	var player: PlayerEntity = Globals.get_player(1)
	if player == null or player.health_controller == null or player.health_controller.hp <= 0:
		return &"rejected"
	if player.health_controller.hp <= 1:
		return &"hp_floor"
	var hp_before := player.health_controller.hp
	player.health_controller.change_hp(-1, "赤水峰落石练习 · GAMEPLAY_ADAPTATION")
	return &"damaged" if player.health_controller.hp < hp_before else &"protected"

func _build_caixia_gate_cliff() -> void:
	source_chapters = "BOOK-FRM CH0015-CH0021 · 观察弟子聚集与溪边救治"
	_register("watch_wang_bout", "旁观王大胖的徒手比试", Vector2(262, 301), Color("c3a276"), _watch_wang_bout)
	_register("watch_li_bout", "旁观厉飞雨与赵子陵的比试", Vector2(430, 240), Color("b9b47d"), _watch_li_bout)
	_register("find_li_at_stream", "沿溪寻找突发病症的厉飞雨", Vector2(616, 365), Color("86a9a2"), _find_li_at_stream)
	_register("treat_li_at_stream", "用针与医理救治厉飞雨", Vector2(755, 332), Color("c1b77c"), _treat_li_at_stream)
	_register("accept_li_threat", "承受厉飞雨的刀锋威胁，不还手", Vector2(890, 410), Color("a37368"), _accept_li_threat)
	_register("u4_begin_caixia_raid", "查看落日峰附近的夜间动静", Vector2(916, 139), Color("c7a67c"), _begin_caixia_raid)
	_add_arrival("GateCliffFromValley", Vector2(88, 462))
	_add_arrival("GateCliffFromTraining", Vector2(906, 463))
	_add_route("leave_gate_cliff", "回神手谷", Vector2(94, 512), "valley", "ValleyFromGateCliff", "li_threat_survived")
	_add_route("leave_seven_xuan", "离开七玄门，带药与书信返乡", Vector2(916, 512), "village", "VillageFromSevenXuan", "leave_seven_xuan")

func _build_hidden_pool() -> void:
	source_chapters = "BOOK-FRM CH0033-CH0040 · 隐秘山泉、私下练习与研读"
	_register("spar_li_feiyu", "与厉飞雨复练", Vector2(344, 346), Color("c39a72"), _repeat_li_sparring)
	_register("practice_li_months", "继续数月的受教练习", Vector2(495, 290), Color("aab69a"), _complete_li_training_months)
	_register("study_li_manuals", "归还并研读厉飞雨的武功手册", Vector2(655, 347), Color("bba878"), _study_li_manuals)
	_register("tell_li_about_spies", "告知厉飞雨所見的可疑人物", Vector2(790, 248), Color("a78f70"), _report_spies_to_li)
	_add_arrival("PoolFromValley", Vector2(85, 460))
	# This marker also anchors Li Feiyu's colliding presence. Keep it between
	# the near and forest paths so talking to him cannot block either route.
	_add_route("enter_hidden_ravine", "按约定进入隐蔽沟底", Vector2(850, 395), "hidden_ravine", "RavineFromPool", "hidden_ravine")
	_add_route("pool_to_valley", "回神手谷", Vector2(220, 512), "valley", "ValleyFromPool", "pool_to_valley")

func _build_hidden_ravine() -> void:
	source_chapters = "BOOK-FRM CH0041-CH0043 · 隐蔽沟底的四个月特训"
	_register("practice_luo_yan_step", "在荆棘沟练至罗烟步有几成火候", Vector2(615, 328), Color("a4b786"), _practice_luo_yan_step)
	_add_arrival("RavineFromPool", Vector2(84, 466))
	_add_route("return_to_mo", "按约返回墨大夫处", Vector2(910, 473), "mo_ritual_room", "RitualFromRavine", "mo_confrontation")

func _build_mo_ritual_room() -> void:
	source_chapters = "BOOK-FRM CH0044-CH0064 · 固定结果的对抗与后续"
	_register("mo_pulse_check", "接受脉诊", Vector2(430, 235), Color("bb9d73"), _mo_pulse_check)
	_register("mo_smoke_counter", "使用烟粉与短剑周旋", Vector2(570, 240), Color("b5a58a"), _mo_smoke_counter)
	_register("mo_silver_hands", "应对墨大夫的银手", Vector2(710, 240), Color("9caaa0"), _mo_silver_hands)
	_register("mo_concealed_spike", "用藏针反击并擦伤墨大夫", Vector2(810, 325), Color("b28b76"), _mo_concealed_spike)
	_register("iron_slave_capture", "面对铁奴", Vector2(711, 422), Color("8f8178"), _iron_slave_capture)
	_register("mo_bind_talisman", "承受定神符与夺舍仪式", Vector2(563, 422), Color("887d78"), _mo_bind_talisman)
	_register("mo_failed_transfer", "与墨大夫争夺神识", Vector2(407, 422), Color("9f817e"), _mo_failed_transfer)
	_register("yu_testimony", "听余子童解释元神记忆的界限", Vector2(259, 422), Color("8c9aab"), _hear_yu_testimony)
	_register("yu_poison_attack", "以毒液和软剑压制余子童", Vector2(174, 329), Color("729188"), _poison_yu_spirit)
	_register("yu_daylight", "推开石门，让日光照进来", Vector2(274, 230), Color("d3c78e"), _finish_yu_in_daylight)
	_register("read_mo_letter", "阅读墨大夫遗信并确认药丸真相", Vector2(398, 177), Color("d2bd8f"), _read_mo_letter)
	_register("bind_iron_slave", "以铜铃与血驯服铁奴，并识出张铁", Vector2(554, 177), Color("8e9691"), _bind_iron_slave)
	_register("destroy_ritual_room", "埋葬墨大夫并毁掉密室", Vector2(708, 177), Color("756e66"), _destroy_ritual_room)
	_add_arrival("RitualFromRavine", Vector2(84, 474))
	_add_route("return_after_six_months", "回到神手谷", Vector2(910, 480), "valley", "ValleyAfterMo", "stable_valley_return")

func _build_li_chang_courtyard() -> void:
	source_chapters = "BOOK-FRM CH0068-CH0069 · 应钟求医与抵达庭院"
	_register("observe_li_and_girl", "注意厉飞雨在安慰一名少女", Vector2(632, 280), Color("c6b78e"), _observe_li_and_girl)
	_register("begin_elder_triage", "开始检查中毒的李长老", Vector2(788, 334), Color("a5b88b"), _begin_elder_triage)
	_add_arrival("CourtyardFromValley", Vector2(89, 450))
	_add_arrival("CourtyardToValley", Vector2(900, 462))
	_add_route("leave_courtyard_after_treatment", "治疗结束后回到神手谷", Vector2(912, 512), "valley", "ValleyFromTreatment", "return_from_treatment")

func _register(target_id: String, label: String, position: Vector2, color: Color, action: Callable) -> void:
	preload("res://scripts/frm/reuse/frm_interaction_targets.gd").register(targets, target_id, label, position, color, action)

func _add_arrival(marker_name: String, position: Vector2) -> void:
	var marker := Marker2D.new()
	marker.name = marker_name
	marker.position = position
	marker.add_to_group("destination")
	transfers.add_child(marker)

func _add_route(route_id: String, label: String, position: Vector2, path_key: String, destination: String, gate: String) -> void:
	var route := Transfer.new()
	route.name = "Route_%s" % route_id
	route.position = position
	route.level_path = str(SCENE_PATHS.get(path_key, ""))
	route.destination_name = destination
	route.add_to_group("destination")
	transfers.add_child(route)
	_register(route_id, label, position, Color("d8bb79"), Callable(self, "_request_route").bind(route_id, gate))

func _create_training_dummy() -> void:
	var dummy_scene := load("res://scenes/levels/frm_training_dummy.tscn") as PackedScene
	if dummy_scene == null:
		push_error("FRM straw training dummy scene is missing")
		return
	dummy = dummy_scene.instantiate() as Node2D
	dummy.name = "FRMStrawPracticeDummy"
	dummy.position = Vector2(754, 352)
	entities.add_child(dummy)
	dummy_health = dummy.get_node_or_null("HealthController") as HealthController
	if dummy_health != null:
		dummy_health.hp_changed.connect(_on_dummy_hp_changed)

func _landmark_data() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for target in targets:
		var target_id := str(target.id)
		if target_id.begins_with("ga_discovery_") or not _opening_target_is_ready(target_id) \
			or not _target_is_ready(target_id):
			continue
		if target_id == "g08_optional_practice" and not _g08_optional_practice_is_unlocked():
			continue
		if target_id == "g08_optional_practice" and is_optional_practice_active():
			continue
		var label := "可选对练" if target_id == "g08_optional_practice" else _target_display_label(target)
		result.append({"id": target_id, "position": target.position, "label": label, "color": target.color})
	return result

func _target_display_label(target: Dictionary) -> String:
	var target_id := str(target.get("id", ""))
	if target_id == "leave_seven_xuan" and campaign != null \
		and campaign.has_flag("frm_return_home_completed"):
		return "返回韩家村"
	if target_id == "move_to_shenshou_valley" and campaign != null \
		and campaign.chapter_id.begins_with("u4_frm_gc_"):
		return "返回神手谷"
	if target_id == "caixia_night_scout" and campaign != null \
		and _host_story_event_committed(CAIXIA_RAID_EVENT, CAIXIA_RAID_STORY_FLAG):
		return "返回七玄门山路"
	if target_id == "leave_village" and campaign != null \
		and campaign.has_flag("frm_seven_xuan_departure_started"):
		return "前往青牛镇"
	if target_id == "escort_to_trial" and campaign != null \
		and campaign.chapter_id == "u4_frm_gc_return_home":
		return "回访七玄门山路"
	return str(target.get("label", ""))

func _nearest_target(prefer_objective := false) -> Dictionary:
	var player: PlayerEntity = Globals.get_player(1)
	if player == null:
		return {}
	if prefer_objective:
		var objective := _target_by_id(_objective_target_id())
		if not objective.is_empty() and _target_is_ready(str(objective.id)) \
			and player.global_position.distance_to(to_global(objective.position)) <= INTERACT_RANGE \
			and _target_line_of_sight_is_clear(objective, player):
			return objective
		var optional_practice := _target_by_id("g08_optional_practice")
		if _g08_optional_practice_is_unlocked() and not optional_practice.is_empty() \
			and player.global_position.distance_to(to_global(optional_practice.position)) <= INTERACT_RANGE \
			and _target_line_of_sight_is_clear(optional_practice, player):
			return optional_practice
	return preload("res://scripts/frm/reuse/frm_interaction_targets.gd").nearest(
		targets, player, self, INTERACT_RANGE, _target_is_ready, _target_line_of_sight_is_clear)


func _target_line_of_sight_is_clear(target: Dictionary, player: PlayerEntity) -> bool:
	if target.is_empty() or player == null or not is_instance_valid(player):
		return false
	var target_world_position := to_global(target.get("position", Vector2.ZERO))
	var origin := player.global_position
	if origin.distance_squared_to(target_world_position) <= 0.0001:
		return true
	var query := PhysicsRayQueryParameters2D.create(
		origin, target_world_position, WORLD_OCCLUSION_COLLISION_MASK
	)
	# Layer 1 is the authored world-solid collision layer. Player and NPC actor
	# bodies use layer 2 and intentionally do not occlude an interaction ray.
	query.collide_with_areas = false
	query.collide_with_bodies = true
	query.exclude = [player.get_rid()]
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return true
	var collider := hit.get("collider") as CollisionObject2D
	if collider == null or not is_instance_valid(collider):
		return false
	# A target may explicitly reference its own physical prop. Require the ray,
	# instance, physics RID and world anchor to agree; unrelated endpoint walls fail closed.
	var body_path_value: Variant = target.get("collision_body", NodePath())
	if not body_path_value is NodePath:
		return false
	var body_path: NodePath = body_path_value
	if body_path.is_empty():
		return false
	var target_body := get_node_or_null(body_path) as CollisionObject2D
	var hit_rid: RID = hit.get("rid", RID())
	return target_body != null and is_instance_valid(target_body) \
		and is_ancestor_of(target_body) and collider == target_body \
		and hit_rid == target_body.get_rid() \
		and target_body.global_position.distance_squared_to(target_world_position) <= 0.25

func _g08_optional_practice_is_unlocked() -> bool:
	return map_id == "frm_map_shenshou_valley" and campaign != null \
		and (campaign.has_flag("frm_basic_dummy_practice") or _practice_loadout_gate_open())

func is_optional_practice_active() -> bool:
	return _g08_practice_encounter != null and is_instance_valid(_g08_practice_encounter) \
		and _g08_practice_encounter.active

func _target_is_ready(target_id: String) -> bool:
	if map_id == "frm_map_shenshou_valley" and campaign != null \
		and campaign.chapter_id.begins_with("u4_frm_gc_"):
		if campaign.has_flag("frm_mo_dead") and target_id in U4_RETIRED_MO_VALLEY_TARGETS:
			return false
		if campaign.has_flag("frm_quhun_named") and target_id in U4_RETIRED_ZHANG_VALLEY_TARGETS:
			return false
		if campaign.has_flag("frm_four_years_later") and target_id in U4_RETIRED_FOUR_YEAR_VALLEY_TARGETS:
			return false
	if target_id == "g08_optional_practice":
		return _g08_optional_practice_is_unlocked()
	if target_id == "u4_return_to_village":
		return campaign != null and _route_is_open("u4_return_to_village")
	if target_id == "accept_li_threat":
		if campaign == null or campaign.has_flag("frm_li_threat_survived"):
			return false
		if _host_story_event_committed(CAIXIA_RAID_EVENT, CAIXIA_RAID_STORY_FLAG):
			return false
	if target_id == "confirm_bottle_cycle" and campaign != null \
		and not campaign.has_flag("frm_herbs_matured"):
		return false
	if map_id == "frm_map_shenshou_valley" and campaign != null \
		and campaign.has_flag("frm_green_bottle_found") \
		and campaign.chapter_id in ["frm_seven_mystic_gate", "u3_frm_gc_bottle_anomaly"]:
		# Keep the CH0011–14 bottle path readable after returning from Peak.
		# Earlier Valley landmarks and local discoveries remain available.
		if target_id.begins_with("ga_discovery_"):
			return true
		var bottle_route := ["bottle_sealed_exam", "bottle_night", "four_year_passage"]
		var bottle_index := bottle_route.find(_bottle_continuation_target_id())
		var target_index := bottle_route.find(target_id)
		if target_index >= 0:
			return target_index <= bottle_index
		return target_id in [
			"zhang_tie_meal", "mo_intro", "herbs", "medicine_study",
			"dummy_practice", "formula_instruction", "formula_session",
			"formula_exam", "after_exam_state", "first_layer", "visit_red_water_peak"
		]
	if map_id != "frm_map_shenshou_valley" or campaign == null \
		or campaign.chapter_id not in ["frm_opening", "frm_seven_mystic_gate"]:
		return true
	# Keep the opening Valley route readable: its authored future milestones
	# must not steal E or appear as current landmarks before Han reaches them.
	var early_route := [
		"zhang_tie_meal", "mo_intro", "herbs", "medicine_study",
		"dummy_practice", "formula_instruction", "formula_session",
		"formula_exam", "after_exam_state", "first_layer", "visit_red_water_peak"
	]
	var current_index := early_route.find(_objective_target_id())
	if current_index < 0:
		return true
	# Optional local discoveries do not advance the story route. Keep their
	# Host-backed E interactions available while future milestones stay hidden.
	if target_id.begins_with("ga_discovery_"):
		return true
	var target_index := early_route.find(target_id)
	return target_index >= 0 and target_index <= current_index

func _opening_target_is_ready(target_id: String) -> bool:
	if campaign == null or map_id != "frm_map_rural_village" or campaign.chapter_id != "frm_opening":
		return true
	match target_id:
		"gather_firewood": return not campaign.has_flag("frm_gathered_firewood")
		"pick_red_berries": return not campaign.has_flag("frm_gathered_red_berries")
		"speak_family": return OPENING_FAMILY_PROGRESS.family_dialogue_state(campaign) == &"ready"
		"third_uncle": return OPENING_FAMILY_PROGRESS.third_uncle_prompt_available(campaign)
		"leave_village": return campaign.has_flag("frm_third_uncle_visit")
		"frm_return_home": return false
		_: return true

func _target_by_id(target_id: String) -> Dictionary:
	return preload("res://scripts/frm/reuse/frm_interaction_targets.gd").find_by_id(targets, target_id)

func _request_route(route_id: String, gate: String) -> bool:
	if _g08_practice_encounter != null and is_instance_valid(_g08_practice_encounter) \
		and _g08_practice_encounter.active:
		_show_message("先结束当前练习回合；可选对练不改变地图路线。")
		return false
	if not _route_is_open(gate):
		_show_message(_route_gate_copy(gate))
		return false
	var player: PlayerEntity = Globals.get_player(1)
	if player == null:
		_show_message("目前尚未找到韩立的角色实例，无法换图。")
		return false
	var route: Transfer = transfers.get_node_or_null("Route_%s" % route_id) as Transfer
	if route == null:
		_show_message("换图节点暂不可用，请留在当前地点。")
		return false
	var route_error := _route_transfer_validation_message(route)
	if not route_error.is_empty():
		_show_message(route_error)
		return false
	var route_campaign_snapshot := _route_campaign_rollback_snapshot(gate)
	WORLD_ROUTE_PROGRESS.stage(gate, campaign, map_id, _host_story_event_committed, route_campaign_snapshot)
	var route_load_failed := Callable(self, "_on_authored_route_transfer_failed").bind(route.level_path, route_campaign_snapshot)
	route.transfer_failed.connect(route_load_failed, CONNECT_ONE_SHOT)
	_end_g08_practice_loadout_session()
	if gate == "poisoned_elder_call":
		_play_valley_call_bell_trial()
	route.transfer({"entity": player})
	return true

func _play_valley_call_bell_trial() -> void:
	if OS.get_environment("FRM_VALLEY_CALL_BELL_AUDIO_TRIAL") != "1":
		return
	var candidate_path := OS.get_environment("FRM_VALLEY_CALL_BELL_AUDIO_PATH").strip_edges()
	if candidate_path.is_empty():
		candidate_path = "res://internal_art/audio-dot03/valley_call_bell_single_4s_v01.wav"
		if not FileAccess.file_exists(candidate_path):
			candidate_path = OS.get_executable_path().get_base_dir().path_join("internal_art/audio-dot03/valley_call_bell_single_4s_v01.wav")
	if not FileAccess.file_exists(candidate_path) or FileAccess.get_sha256(candidate_path).to_lower() != VALLEY_CALL_BELL_SHA256:
		print("FRM_VALLEY_CALL_BELL_AUDIO_TRIAL_REJECTED fallback=silent")
		return
	var stream := AudioStreamWAV.load_from_file(candidate_path)
	if stream == null:
		print("FRM_VALLEY_CALL_BELL_AUDIO_TRIAL_REJECTED fallback=silent")
		return
	stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
	var bell := AudioStreamPlayer.new()
	bell.name = "FRMValleyCallBellTrial"
	bell.stream = stream
	bell.bus = "SFX"
	bell.volume_db = -8.0
	# The validated route frees this map immediately; finish the one-shot under SceneTree root.
	get_tree().root.add_child(bell)
	bell.finished.connect(bell.queue_free, CONNECT_ONE_SHOT)
	bell.play()
	print("FRM_VALLEY_CALL_BELL_AUDIO_TRIAL_ACTIVE scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL")

func _route_campaign_rollback_snapshot(gate: String) -> Dictionary:
	return WORLD_ROUTE_PROGRESS.snapshot(gate, campaign)

func _on_authored_route_transfer_failed(failed_path: String, expected_path: String, campaign_snapshot: Dictionary) -> void:
	if failed_path != expected_path or not is_instance_valid(campaign):
		return
	if not WORLD_ROUTE_PROGRESS.rollback_failed_transfer(campaign, campaign_snapshot):
		return
	DataManager.save_level_data()
	_show_message("地图切换失败；韩立仍留在当前地点，路线进度已恢复，可以重新尝试。")

func _route_transfer_validation_message(route: Transfer) -> String:
	return preload("res://scripts/frm/reuse/frm_route_transfer_validation.gd").validation_message(route)

func _route_is_open(gate: String) -> bool:
	return WORLD_ROUTE_PROGRESS.is_open(gate, campaign, _host_event_gate_open, _host_story_event_committed)

func _route_gate_copy(gate: String) -> String:
	return WORLD_ROUTE_PROGRESS.gate_copy(gate)

func is_host_story_flag_complete(flag_id: String) -> bool:
	var file: SaveFileManager = DataManager.get_file_data()
	if file == null or file.game_data == null:
		return false
	var state: Variant = file.game_data.quest_state.get(flag_id, false)
	if state is bool:
		return state
	return state is Dictionary and str(state.get("status", "")) == "completed"

func _host_event_gate_open(event_id: String, story_flag_id: String) -> bool:
	var file: SaveFileManager = DataManager.get_file_data()
	if file == null:
		return true
	for activation: Variant in file.nps_activations.values():
		if activation is Dictionary and str(activation.get("event_id", "")) == event_id:
			return is_host_story_flag_complete(story_flag_id)
	return true

## U3 fixed beats require both the committed activation and its matching Host flag.
## Missing bridges, missing stages, stale flags, and pending receipts remain closed.
func _host_story_event_committed(event_id: String, story_flag_id: String) -> bool:
	var file: SaveFileManager = DataManager.get_file_data()
	if file == null or file.game_data == null:
		return false
	var activation: Variant = file.nps_activations.get(event_id, {})
	if not activation is Dictionary or str(activation.get("event_id", "")) != event_id or str(activation.get("status", "")) != "committed":
		return false
	var state: Variant = file.game_data.quest_state.get(story_flag_id, {})
	return state is Dictionary and str(state.get("status", "")) == "completed" and str(state.get("activation_id", "")) == event_id

func _gather_firewood() -> bool:
	if campaign.has_flag("frm_gathered_firewood"):
		_show_message("柴捆已经收好。韩立按三叔的话把它带回家。")
		return false
	campaign.set_flag("frm_gathered_firewood")
	_add_item("firewood", 1)
	_award_experience_once("frm_xp_village_awarded", 3)
	_show_message("韩立打好了柴，把它捆紧，准备带回家。")
	return true

func _pick_red_berries() -> bool:
	if campaign.has_flag("frm_gathered_red_berries"):
		_show_message("给家里带的红果已经收好。")
		return false
	campaign.set_flag("frm_gathered_red_berries")
	_add_item("red_berries", 1)
	_show_message("韩立采下一捧红果，准备带回家。")
	return true

func _speak_family() -> bool:
	var family_state: StringName = OPENING_FAMILY_PROGRESS.family_dialogue_state(campaign)
	if family_state == &"gathering_incomplete":
		_show_message("先把柴和红果带回家，再和家人道别。")
		return false
	if family_state == &"already_completed":
		_show_message("已经和家人说过话了，等三叔来访。")
		return false
	if family_state != &"ready":
		return false
	var conductor := get_node_or_null("NPSConductor") as NPSConductor
	if (conductor != null and conductor.active) or (is_instance_valid(active_character_balloon) and active_character_balloon.is_inside_tree()):
		_show_message("先完成当前对话或演出。")
		return false
	if is_instance_valid(_family_dialogue_balloon) and _family_dialogue_balloon.is_inside_tree():
		return false
	var dialogue := load("res://dialogues/frm_ch0001_family_meeting.dialogue") as DialogueResource
	if dialogue == null:
		_show_message("家中对话暂未载入，请稍后重试。")
		return false
	if DialogueManager.dialogue_ended.is_connected(_on_family_dialogue_ended):
		DialogueManager.dialogue_ended.disconnect(_on_family_dialogue_ended)
	_family_dialogue_resource = dialogue
	_family_dialogue_balloon = DialogueManager.show_dialogue_balloon(dialogue, dialogue.first_title)
	if not is_instance_valid(_family_dialogue_balloon):
		_family_dialogue_resource = null
		_show_message("家中对话暂未打开，请稍后重试。")
		return false
	DialogueManager.dialogue_ended.connect(_on_family_dialogue_ended)
	_refresh_player_rpg_ui()
	return true

func _on_family_dialogue_ended(resource: DialogueResource) -> void:
	if resource != _family_dialogue_resource:
		return
	if DialogueManager.dialogue_ended.is_connected(_on_family_dialogue_ended):
		DialogueManager.dialogue_ended.disconnect(_on_family_dialogue_ended)
	_family_dialogue_balloon = null
	_family_dialogue_resource = null
	var completion: StringName = OPENING_FAMILY_PROGRESS.complete_family_dialogue(campaign, true)
	if completion == &"completed":
		_show_message("家里人知道韩立要去七玄门求学。次日，三叔来访。")
		_refresh_hud()
	_refresh_player_rpg_ui()


func _refresh_player_rpg_ui() -> void:
	var player_ui := get_node_or_null("FRMPlayerRpgUi")
	if player_ui != null and player_ui.has_method("refresh"):
		player_ui.call("refresh")

func _meet_third_uncle() -> bool:
	var visit_state: StringName = OPENING_FAMILY_PROGRESS.third_uncle_visit_state(campaign)
	if visit_state == &"family_incomplete":
		_show_message("三叔还没有来。先把山村的采集和家中告别办妥。")
		return false
	if visit_state == &"already_visited":
		_show_message("三叔在青牛镇客店等韩立。")
		return false
	if not OPENING_FAMILY_PROGRESS.commit_third_uncle_visit(campaign):
		return false
	story_beat_requested.emit("frm_event_departure_from_home", map_id)
	_show_message("三叔带韩立离村。韩立沿途采集了草药和红果。")
	return true

func _rest_at_qingniu() -> bool:
	if campaign.has_flag("frm_qingniu_rest"):
		_show_message("在客店后院休息过了，王护法正在等候。")
		return false
	campaign.set_flag("frm_qingniu_rest")
	_show_message("韩立随三叔在青牛镇客店暂住。")
	return true

func _meet_wang_hufa() -> bool:
	if not campaign.has_flag("frm_qingniu_rest"):
		_show_message("先到客店后院和三叔会合。")
		return false
	if campaign.has_flag("frm_wang_hufa_escort"):
		_show_message("王护法已在客店接上这一批入门孩子。")
		return false
	campaign.set_flag("frm_wang_hufa_escort")
	story_beat_requested.emit("frm_ch2_wang_hufa_escort", map_id)
	_show_message("王护法带着报名的孩子前往七玄门。")
	return true

func _gate_briefing() -> bool:
	if campaign.has_flag("frm_gate_briefing"):
		_show_message("试路说明：沿竹坡、岩壁和绳索路段前行，听候午时收队。")
		return false
	campaign.set_flag("frm_gate_briefing")
	story_beat_requested.emit("frm_ch3_qixuan_arrival", map_id)
	_show_message("彩霞山的入门试路开始。此地图把连续行走改编成可探索路线；没有危险坠落或虚构战斗。")
	return true

func _bamboo_checkpoint() -> bool:
	if campaign.has_flag("frm_bamboo_slope"):
		_show_message("这段竹坡已经走过，可以继续前行。")
		return false
	if not campaign.has_flag("frm_gate_briefing"):
		_show_message("先在山门附近听取试路说明。")
		return false
	campaign.set_flag("frm_bamboo_slope")
	_show_message("沿竹坡继续上行。")
	return true

func _rock_checkpoint() -> bool:
	if campaign.has_flag("frm_rock_face"):
		_show_message("岩壁落脚处已经确认，可以继续前行。")
		return false
	if not campaign.has_flag("frm_bamboo_slope"):
		_show_message("岩壁路线在竹坡之后；请先走过竹坡标记。")
		return false
	campaign.set_flag("frm_rock_face")
	_show_message("韩立和张铁在岩壁间寻找落脚处，慢慢攀过陡坡。")
	return true

func _rope_checkpoint() -> bool:
	if campaign.has_flag("frm_rope_climb"):
		_show_message("这段绳索路已经走过，可以继续前行。")
		return false
	if not campaign.has_flag("frm_rock_face"):
		_show_message("先穿过岩壁路段。")
		return false
	campaign.set_flag("frm_rope_climb")
	_show_message("两人沿绳索继续攀行。这里只记录走过的路线，不判断登顶成功。")
	return true

func _finish_trial_route() -> bool:
	if not campaign.has_flag("frm_rope_climb"):
		_show_message("沿绳索攀过陡处后再听候收队。")
		return false
	if campaign.has_flag("frm_record_disciple"):
		_show_message("韩立与张铁已被留下作记名弟子。")
		return false
	campaign.set_flag("frm_record_disciple")
	campaign.set_flag("frm_chapter_one_complete")
	_award_experience_once("frm_xp_trial_awarded", 8)
	story_beat_requested.emit("frm_ch5_record_pupil", map_id)
	story_beat_requested.emit("frm_event_qixuan_admission_trial", map_id)
	_show_message("正午前，韩立和张铁没能到达山顶；仍因毅力被留下作记名弟子。随后墨大夫选中两人，带往神手谷。")
	return true

func _receive_zhang_tie_meal() -> bool:
	if campaign.has_flag("frm_zhang_tie_meal"):
		_show_message("张铁之前分给韩立的两个蒸饼已记在背包中。")
		return false
	campaign.set_flag("frm_zhang_tie_meal")
	_add_item("steamed_buns", 2)
	_show_message("张铁分给韩立两个蒸饼。")
	return true

func _meet_mo() -> bool:
	if campaign.has_flag("frm_mo_medicine_instruction"):
		_show_message("墨大夫教韩立辨认药草、采集和基础医理。")
		return false
	campaign.set_flag("frm_mo_medicine_instruction")
	story_beat_requested.emit("frm_ch6_shenshou_instruction", map_id)
	_show_message("墨大夫安排采药与医理入门；这时不传授韩立武功。")
	return true

func _gather_herbs() -> bool:
	if not campaign.has_flag("frm_mo_medicine_instruction"):
		_show_message("先聽墨大夫說明藥圃和採集方法。")
		return false
	if campaign.has_flag("frm_gathered_herbs"):
		_show_message("藥草已採下，帶回給墨大夫即可。")
		return false
	campaign.set_flag("frm_gathered_herbs")
	_add_item("herbs", 2)
	_award_experience_once("frm_xp_herbs_awarded", 3)
	_show_message("收集到未命名药草 ×2。")
	return true

func _study_medicine() -> bool:
	if campaign.has_flag("frm_medicine_studied"):
		_show_message("药草已经检查过。")
		return false
	if not campaign.has_flag("frm_mo_medicine_instruction") or not campaign.has_flag("frm_gathered_herbs"):
		_show_message("先聽墨大夫講解，再採回藥圃裡的草藥。")
		return false
	var player: PlayerEntity = Globals.get_player(1)
	campaign.set_flag("frm_medicine_studied")
	if player != null and player.inventory != null:
		player.inventory.remove_item("藥草（未命名）", 1)
	_show_message("墨大夫檢視藥草，繼續教韓立辨藥與採集。")
	_react_to_world_activity(&"herb_delivery")
	return true

func _begin_dummy_practice() -> bool:
	if not campaign.has_flag("frm_mo_medicine_instruction"):
		_show_message("先在神手谷安頓，向墨大夫了解這裡的安排。")
		return false
	if campaign.has_flag("frm_basic_dummy_practice"):
		_show_message("草人基础练习已完成；按当前主线继续，或使用已开放的练习。")
		return false
	if campaign.chapter_id not in ["frm_opening", "frm_seven_mystic_gate"]:
		_show_message("草人基礎練習屬於早期主線；當前階段請按現有主線目標繼續。")
		return false
	# CH0006 starts the second authored chapter; CH0005 valley arrival remains
	# part of frm_opening. Only an unfinished early-stage practice may advance it.
	campaign.set_chapter("frm_seven_mystic_gate")
	campaign.set_flag("frm_training_dummy_unlocked")
	if not campaign.has_flag("frm_straw_practice_gear_owned"):
		campaign.set_flag("frm_straw_practice_gear_owned")
		_add_item("practice_rod", 1)
	_refresh_dummy_practice_guidance()
	var player: PlayerEntity = Globals.get_player(1)
	if player != null:
		_configure_player(player)
		if is_instance_valid(dummy):
			player.face_towards(dummy.global_position)
	_show_message("拿起練習木條，面向草人按 %s 練習基本動作。擊中後稍等收招，再繼續進攻。" % _input_action_binding("attack"))
	return true

func _refresh_dummy_practice_guidance() -> void:
	if map_id != "frm_map_shenshou_valley" or not dummy is FRMTrainingDummy:
		return
	var practice_gear_ready := campaign.has_flag("frm_training_dummy_unlocked") \
		or campaign.has_flag("frm_straw_practice_gear_owned")
	(dummy as FRMTrainingDummy).set_practice_gear_ready(
		practice_gear_ready,
		_input_action_binding("interact").get_slice(" / ", 0)
	)

func _on_dummy_hp_changed(value: int) -> void:
	if value > 0 or campaign.has_flag("frm_basic_dummy_practice"):
		return
	campaign.set_flag("frm_basic_dummy_practice")
	if dummy is FRMTrainingDummy:
		(dummy as FRMTrainingDummy).set_basic_practice_completed(true)
	_award_experience_once("frm_xp_dummy_awarded", 12)
	_show_message("基礎草人練習完成。約一個月後，墨大夫開始教韓立那套未命名口訣。")
	_react_to_world_activity(&"dummy_practice")
	story_beat_requested.emit("frm_ch6_straw_practice", map_id)

func _begin_formula() -> bool:
	if not campaign.has_flag("frm_basic_dummy_practice"):
		_show_message("先完成草人基礎練習，墨大夫才會繼續傳授口訣。")
		return false
	if campaign.has_flag("frm_formula_instruction"):
		_show_message("墨大夫授過的口訣仍未命名；可在練習處繼續，不替它杜撰功法名。")
		return false
	campaign.set_flag("frm_formula_instruction")
	_remove_practice_gear()
	_show_message("一個月後，墨大夫開始傳授未命名口訣。練習木條已收回，不保留為韓立的武器。")
	_react_to_world_activity(&"practice")
	return true

func _practice_formula() -> bool:
	if not campaign.has_flag("frm_formula_instruction"):
		_show_message("先由墨大夫傳授口訣。")
		return false
	if campaign.has_flag("frm_formula_exam_passed"):
		_show_message("口訣考校已通過；這裡是練習後的近況記錄，不再重考。")
		return false
	if _g08_practice_encounter != null and is_instance_valid(_g08_practice_encounter) \
		and _g08_practice_encounter.active:
		_show_message("先结束当前对练，再静心练习口诀。")
		return false
	if _formula_practice_trial == null or _formula_practice_trial.is_active():
		return false
	var player: PlayerEntity = Globals.get_player(1)
	if player == null or not player.input_enabled:
		return false
	if not _formula_practice_trial.begin(campaign.formula_sessions):
		return false
	_formula_practice_player = player
	player.stop()
	player.input_enabled = false
	return true

func _mount_formula_practice_trial() -> void:
	if map_id != "frm_map_shenshou_valley":
		return
	var scene := load(G08_FORMULA_PRACTICE_TRIAL_SCENE) as PackedScene
	if scene == null:
		return
	_formula_practice_trial = scene.instantiate() as G08FormulaPracticeTrial
	if _formula_practice_trial == null:
		return
	_formula_practice_trial.name = "G08FormulaPracticeTrial"
	add_child(_formula_practice_trial)
	_formula_practice_trial.session_completed.connect(_on_formula_session_completed)
	_formula_practice_trial.session_cancelled.connect(func(_session_index: int) -> void: _restore_formula_practice_player_input())
	_formula_practice_trial.session_closed.connect(_restore_formula_practice_player_input)

func _restore_formula_practice_player_input() -> void:
	if is_instance_valid(_formula_practice_player):
		_formula_practice_player.input_enabled = true
	_formula_practice_player = null

func _on_formula_session_completed(session_index: int, _rhythm_id: StringName, _timing_offsets_seconds: PackedFloat32Array) -> void:
	if _formula_practice_trial == null or not is_instance_valid(_formula_practice_trial):
		return
	var accepted := false
	if campaign != null and campaign.has_flag("frm_formula_instruction") \
		and not campaign.has_flag("frm_formula_exam_passed") \
		and campaign.formula_sessions == session_index:
		accepted = campaign.add_formula_session() == session_index + 1
	if accepted:
		_show_message("韩立完成本段口诀练习。进度 %d/4；可继续练习或参加考校。" % campaign.formula_sessions)
		_refresh_hud()
	_formula_practice_trial.resolve_host_result(session_index, accepted, campaign.formula_sessions if campaign != null else 0)

func _take_formula_exam() -> bool:
	if campaign.has_flag("frm_formula_exam_passed"):
		_show_message("口訣考校已經完成；墨大夫不會再考第二次。")
		return false
	if campaign.formula_sessions < 4:
		_show_message("還需依口訣練習幾段時間，再參加唯一一次考校。")
		return false
	campaign.set_flag("frm_formula_exam_passed")
	campaign.set_flag("frm_formal_disciple")
	_award_experience_once("frm_xp_exam_awarded", 10)
	story_beat_requested.emit("frm_ch8_formula_exam", map_id)
	_show_message("墨大夫考校後收韓立為正式弟子；可查看此後兩個月的練習記錄。")
	_react_to_world_activity(&"formula_exam")
	return true

func _review_after_exam() -> bool:
	if not campaign.has_flag("frm_formula_exam_passed"):
		_show_message("這段記錄在口訣考校之後才可查看。")
		return false
	_show_message("考校後的兩個月，韓立仍照墨大夫所授持續練習口訣。")
	return true

func _pass_first_layer() -> bool:
	if not campaign.has_flag("frm_formal_disciple"):
		_show_message("先通過口訣考校，成為墨大夫的正式弟子。")
		return false
	if campaign.has_flag("frm_first_layer_passed"):
		_show_message("第一層已通過，不會重複成長結算。")
		return false
	campaign.set_flag("frm_first_layer_passed")
	_award_experience_once("frm_xp_first_layer_awarded", 8)
	_show_message("墨大夫检验后，韩立通过第一层。")
	return true

func _ask_weapon_lessons() -> bool:
	if campaign.has_flag("frm_mo_refused_weapon_lessons"):
		_show_message("墨大夫已拒絕教韓立兵器，還是先專心學醫與口訣。")
		return false
	campaign.set_flag("frm_wanted_weapon_lessons")
	campaign.set_flag("frm_mo_refused_weapon_lessons")
	story_beat_requested.emit("frm_ch10_weapon_refusal", map_id)
	_show_message("韓立想學兵器，墨大夫不許；他只能繼續學醫與口訣。")
	return true

func _watch_zhang_tie() -> bool:
	if not campaign.has_flag("frm_mo_refused_weapon_lessons"):
		_show_message("先向墨大夫询问兵器练习，听过他的答复后再观察张铁练功。")
		return false
	if campaign.has_flag("frm_zhang_tie_observed_bout"):
		_show_message("已观察过张铁练习象甲功；再次观看是回顾，不增加进度或奖励。")
		return false
	campaign.set_flag("frm_zhang_tie_observed_bout")
	_show_message("張鐵練的是他自己的象甲功。韓立只在旁觀看，沒有得到這套功法。")
	return true

func _find_green_bottle() -> bool:
	var bottle_state: StringName = PEAK_BOTTLE_PROGRESS.discovery_state(campaign)
	if bottle_state == &"prerequisites_incomplete":
		_show_message("先向墨大夫詢問兵器練習，再觀察張鐵練功，之後檢查周圍落葉。")
		return false
	if bottle_state == &"already_found":
		_show_message("那只無名綠色小瓶已在韓立的背包裡。重新查看不會重複獎勵。")
		return false
	if not PEAK_BOTTLE_PROGRESS.commit_discovery(campaign):
		return false
	var player: PlayerEntity = Globals.get_player(1)
	if player != null:
		player.health_controller.change_hp(-1, "赤水峰碎石")
	_add_item("green_bottle", 1)
	_award_experience_once("frm_xp_peak_awarded", 10)
	PEAK_BOTTLE_PROGRESS.complete_chapter(campaign)
	story_beat_requested.emit("frm_ch10_green_bottle", map_id)
	_show_message("韓立踢到落葉下的硬物，右腳趾一痛，撿起一只沉甸甸的綠色小瓶。")
	return true

# U3 source arc: source facts are persistent Host flags; repeated observation,
# map connectors, and click-paced combat beats are explicitly gameplay adaptations.
func _inspect_sealed_bottle() -> bool:
	if not campaign.has_flag("frm_green_bottle_found"):
		_show_message("先在赤水峰找到小瓶，再回神手谷查看。")
		return false
	if campaign.has_flag("frm_bottle_sealed_examined"):
		if not _host_story_event_committed("frm_event_mysterious_bottle_sealed", "frm.story.mysterious_bottle.sealed_observed"):
			if _story_presentation_active("frm_event_mysterious_bottle_sealed"):
				_show_message("密封瓶演出仍在播放；完成演出后才能记录夜间观察。")
				return false
			story_beat_requested.emit("frm_event_mysterious_bottle_sealed", map_id)
			_show_message("小瓶的故事演出还没完成；已经重新尝试播放，夜间观察进度不变。")
			return true
		_show_message("瓶盖仍打不开，锤击也没有损伤。韩立把小瓶收好，暂时还不知道它的用途。")
		return false
	if campaign.has_method("set_protagonist_age_range"):
		campaign.call("set_protagonist_age_range", 10, 13)
	campaign.set_flag("frm_bottle_sealed_examined")
	campaign.set_chapter("u3_frm_gc_bottle_anomaly")
	_show_message("韩立处理了脚趾伤，又试着打开小瓶；请张铁帮忙、用锤敲击都没有效果。他把完好的小瓶收进皮袋。")
	story_beat_requested.emit("frm_event_mysterious_bottle_sealed", map_id)
	return true

func _observe_bottle_night() -> bool:
	if not campaign.has_flag("frm_bottle_sealed_examined"):
		_show_message("先检查并收好瓶子。")
		return false
	if campaign.has_flag("frm_bottle_green_drop_seen"):
		if not _host_story_event_committed("frm_event_mysterious_bottle_green_liquid", "frm.story.mysterious_bottle.green_drop_observed"):
			if not _story_presentation_active("frm_event_mysterious_bottle_green_liquid"):
				story_beat_requested.emit("frm_event_mysterious_bottle_green_liquid", map_id)
			_show_message("小瓶的故事演出还没完成；请看完后再继续，夜间观察进度不变。")
			return false
		_show_message("瓶里只有一滴碧绿色液体，韩立尚不知道它的用途。")
		return false
	if not _host_story_event_committed("frm_event_mysterious_bottle_sealed", "frm.story.mysterious_bottle.sealed_observed"):
		_show_message("先看完小瓶的故事演出，再继续夜间观察；当前进度不变。")
		return false
	if _story_presentation_active("frm_event_mysterious_bottle_sealed"):
		_show_message("先看完小瓶的故事，再继续夜间观察。")
		return false
	var nights := int(campaign.call("add_bottle_night_observed")) if campaign.has_method("add_bottle_night_observed") else 0
	if nights <= 0:
		_show_message("夜间观察记录暂不可用，故事进度没有变化。")
		return false
	if nights < 8:
		_show_message("夜间观察 %d/8：瓶子吸引白色光点；韩立仍不知道它们是什么，也不清楚瓶子的用途。" % nights)
		return true
	campaign.set_flag("frm_bottle_green_drop_seen")
	_show_message("第八夜，小瓶的瓶盖打开，里面只有一滴黄豆大小的碧绿液体。韩立仍不知道它的用途。")
	story_beat_requested.emit("frm_event_mysterious_bottle_green_liquid", map_id)
	return true

func _four_year_passage() -> bool:
	if not campaign.has_flag("frm_bottle_green_drop_seen"):
		_show_message("先完成小瓶的夜间观察，再继续沿山路前行。")
		return false
	if not _host_story_event_committed("frm_event_mysterious_bottle_green_liquid", "frm.story.mysterious_bottle.green_drop_observed"):
		_show_message("先看完小瓶的故事演出，再继续沿山路前行。")
		return false
	if _story_presentation_active("frm_event_mysterious_bottle_green_liquid"):
		_show_message("先看完小瓶的故事，再沿山路前行。")
		return false
	if campaign.has_flag("frm_four_years_later"):
		_show_message("四年后的故事已经开始；韩立如今十四岁，口诀修至第三层。")
		return false
	campaign.set_flag("frm_four_years_later")
	if campaign.has_method("set_protagonist_age_range"):
		campaign.call("set_protagonist_age_range", 14, 14)
	if campaign.has_method("set_changchun_gong_layer"):
		campaign.call("set_changchun_gong_layer", 3)
	campaign.set_chapter("u3_frm_gc_four_year_return")
	_show_message("四年后，韩立十四岁，口诀修至第三层。他离开神手谷，到弟子聚集处旁观比试。")
	return true

func _watch_wang_bout() -> bool:
	if not campaign.has_flag("frm_four_years_later"):
		_show_message("這場弟子聚集發生在四年後。")
		return false
	if campaign.has_flag("frm_spectated_wang_bout"):
		_show_message("韓立仍是旁觀者；王大胖已贏下徒手比試。")
		return false
	campaign.set_flag("frm_spectated_wang_bout")
	_show_message("韩立旁观王大胖赢下徒手比试；他没有参赛。")
	return true

func _watch_li_bout() -> bool:
	if not campaign.has_flag("frm_spectated_wang_bout"):
		_show_message("先旁观王大胖的徒手比试。")
		return false
	if campaign.has_flag("frm_spectated_li_bout"):
		_show_message("厉飞雨已在韩立眼前击败赵子陵；韩立没有参赛。")
		return false
	campaign.set_flag("frm_spectated_li_bout")
	_show_message("韩立旁观武器比试，看见厉飞雨胜过赵子陵。小算盘转述的门中旧事仍是观众说法；韩立没有上场。")
	return true

func _find_li_at_stream() -> bool:
	if not campaign.has_flag("frm_spectated_li_bout"):
		_show_message("先看完弟子们的比试，再沿溪边继续观察。")
		return false
	if campaign.has_flag("frm_li_stream_found"):
		_show_message("厉飞雨已在溪边被发现；这是急病救治，不是战斗遭遇。")
		return false
	campaign.set_flag("frm_li_stream_found")
	_show_message("韩立在溪边发现急病发作的厉飞雨。")
	return true

func _treat_li_at_stream() -> bool:
	if not campaign.has_flag("frm_li_stream_found"):
		_show_message("先找到溪边昏厥的厉飞雨。")
		return false
	if campaign.has_flag("frm_li_medical_aid"):
		_show_message("厉飞雨已被救醒；无需重复施针。")
		return false
	campaign.set_flag("frm_li_medical_aid")
	_show_message("韩立以针法和医理救醒厉飞雨。")
	story_beat_requested.emit("frm_event_li_stream_aid", map_id)
	return true

func _accept_li_threat() -> bool:
	if _host_story_event_committed(CAIXIA_RAID_EVENT, CAIXIA_RAID_STORY_FLAG):
		_show_message("夜袭已经结束；沿开放路线返村。")
		return false
	if not campaign.has_flag("frm_li_medical_aid"):
		_show_message("先救醒厉飞雨。")
		return false
	if campaign.has_flag("frm_li_threat_survived"):
		_show_message("韩立没有还手，厉飞雨留下了浅伤。")
		return false
	campaign.set_flag("frm_li_threat_survived")
	_show_message("厉飞雨取药后以刀威胁韩立，并在他颈侧留下浅伤。韩立没有还手。")
	return true

func _test_green_liquid_on_rabbits() -> bool:
	if not campaign.has_flag("frm_li_threat_survived") or not campaign.has_flag("frm_bottle_green_drop_seen"):
		_show_message("等四年后回到谷中并救治溪边的厉飞雨，再进行瓶中液体实验。")
		return false
	if campaign.has_flag("frm_rabbit_test_failed"):
		_show_message("两只试验兔已因膨胀而死。这段危险观察不能重复进行。")
		return false
	campaign.set_flag("frm_rabbit_test_failed")
	campaign.set_chapter("u3_frm_gc_four_year_return")
	_show_message("韩立稀释绿液后测试两只兔子；它们膨胀后爆裂，韩立险些受伤。这是危险实验。")
	return true

func _mature_herbs() -> bool:
	if not campaign.has_flag("frm_rabbit_test_failed"):
		_show_message("先观察绿液对兔子的反应。")
		return false
	if campaign.has_flag("frm_herbs_matured"):
		_show_message("韩立已观察到少量药草被液体催熟；没有收获物或 XP 奖励。")
		return false
	campaign.set_flag("frm_herbs_matured")
	_show_message("稀释液使几株药草快速成熟；韩立还发现药草会再生，而液体离瓶后很快消散。重复观察不会产生可收获的药草。")
	return true

func _confirm_bottle_cycle() -> bool:
	if not campaign.has_flag("frm_herbs_matured"):
		_show_message("先观察液体对药草的作用。")
		return false
	if campaign.has_flag("frm_bottle_cycle_confirmed"):
		_show_message("已记录瓶中液体的等待周期与短暂离瓶时效；不再刷新奖励。")
		return false
	campaign.set_flag("frm_bottle_cycle_confirmed")
	_show_message("韩立等待一周后见到新的一滴，逐步验证催熟药材的过程。等待不会额外获得药材或修炼进展。")
	return true

func _reach_fourth_layer() -> bool:
	if not campaign.has_flag("frm_bottle_cycle_confirmed"):
		_show_message("先完成液体与药草的观察，再记录后续修炼进展。")
		return false
	if campaign.has_flag("frm_fourth_layer_reached"):
		_show_message("韩立已达到第四层；继续练习不会再次提升境界。")
		return false
	campaign.set_flag("frm_fourth_layer_reached")
	if campaign.has_method("set_changchun_gong_layer"):
		campaign.call("set_changchun_gong_layer", 4)
	_show_message("韩立配制药物并服下丹药，突破至第四层。")
	return true

func _hear_mo_confession() -> bool:
	if campaign.chapter_id != "u3_frm_gc_four_year_return" or not campaign.has_flag("frm_four_years_later"):
		_show_message("还没到四年后的归来时点；不能提前听墨大夫讲述身世。")
		return false
	if not campaign.has_flag("frm_fourth_layer_reached"):
		_show_message("墨大夫返回时，韩立仍未达到他要求的第四层。")
		return false
	if campaign.has_flag("frm_mo_confession_heard"):
		_show_message("墨大夫曾说出年龄、旧日经历和用人要求；真实夺舍计划仍未向韩立揭露。")
		return false
	campaign.set_flag("frm_mo_confession_heard")
	campaign.set_chapter("u3_frm_gc_hidden_preparation")
	_show_message("墨大夫在神手谷说明自己的经历，以及寻找第四层修习者的理由。韩立仍无法确认他话中的真假。")
	return true

func _accept_corpse_insect_threat() -> bool:
	if not campaign.has_flag("frm_mo_confession_heard"):
		_show_message("先听墨大夫说明其要求。")
		return false
	if campaign.has_flag("frm_corpse_insect_threat"):
		_show_message("韩立暂时接受期限安排，心里仍在设法自保。")
		return false
	campaign.set_flag("frm_corpse_insect_threat")
	_show_message("墨大夫用虫丸和家人的生活费相胁。韩立暂时答应，私下寻找自保办法。")
	return true

func _test_claimed_antidote() -> bool:
	if not campaign.has_flag("frm_corpse_insect_threat"):
		_show_message("先经历墨大夫以虫丸胁迫的安排。")
		return false
	if campaign.has_flag("frm_antidote_test_failed"):
		_show_message("此前的小试没有解除虫丸威胁；墨大夫所给药丸的作用仍未查明。")
		return false
	campaign.set_flag("frm_antidote_test_failed")
	_show_message("韩立试探了墨大夫所称的解药，但还无法确认它是否有效。")
	return true

func _repeat_li_sparring() -> bool:
	if not campaign.has_flag("frm_corpse_insect_threat"):
		_show_message("这段隐秘练习在墨大夫胁迫之后才开始。")
		return false
	if not campaign.has_flag("frm_li_practice_unlocked"):
		campaign.set_flag("frm_li_practice_unlocked")
		campaign.set_chapter("u3_frm_gc_hidden_preparation")
	if campaign.has_method("add_li_sparring_replay"):
		campaign.call("add_li_sparring_replay")
	_show_message("厉飞雨陪韩立复习了几招。韩立仍不是他的对手；这次练习用于熟悉操作，不会额外学会招式或获得物品。")
	return true

func _complete_li_training_months() -> bool:
	if not campaign.has_flag("frm_li_practice_unlocked"):
		_show_message("先在隐秘山泉开始私下受教。")
		return false
	if campaign.has_flag("frm_fifth_layer_reached"):
		_show_message("第五层的修炼进展已经记录；继续练习不会再次提升境界。")
		return false
	campaign.set_flag("frm_fifth_layer_reached")
	if campaign.has_method("set_changchun_gong_layer"):
		campaign.call("set_changchun_gong_layer", 5)
	_show_message("数月受教后，韩立达到第五层。私下比试仍是复习练习，不会解锁整套招式。")
	return true

func _study_li_manuals() -> bool:
	if not campaign.has_flag("frm_li_practice_unlocked"):
		_show_message("先与厉飞雨建立私下的药物与练习交换。")
		return false
	if campaign.has_flag("frm_manuals_studied"):
		_show_message("手册研读已记录；不会自动解锁整套武技。")
		return false
	campaign.set_flag("frm_manuals_studied")
	_show_message("韩立研读厉飞雨借来的手册，理解了其中的方法与适用条件；这不代表他已掌握全部招式。")
	return true

func _report_spies_to_li() -> bool:
	if not campaign.has_flag("frm_manuals_studied"):
		_show_message("先完成这段私下研读，再报告曾听到的可疑谈话。")
		return false
	if campaign.has_flag("frm_spies_reported_to_li"):
		_show_message("韩立只把所听到的消息告诉厉飞雨；抓获卧底和受封护法的是厉飞雨，不是韩立。")
		return false
	campaign.set_flag("frm_spies_reported_to_li")
	_show_message("韩立告知厉飞雨自己听到的可疑谈话。厉飞雨之后抓到两名卧底并获任护法；韩立当时闭门特训，没有参与抓捕。")
	return true

func _practice_luo_yan_step() -> bool:
	if not campaign.has_flag("frm_fifth_layer_reached") or not campaign.has_flag("frm_spies_reported_to_li"):
		_show_message("先完成对厉飞雨的数月练习并报告可疑谈话，再进沟特训。")
		return false
	if campaign.has_flag("frm_luo_yan_step_practiced"):
		_show_message("罗烟步已有几成火候，长春功第六层已达成；继续练习不会提高境界。")
		return false
	campaign.set_flag("frm_luo_yan_step_practiced")
	campaign.set_flag("frm_sixth_layer_reached")
	if campaign.has_method("set_changchun_gong_layer"):
		campaign.call("set_changchun_gong_layer", 6)
	campaign.set_chapter("u3_frm_gc_hidden_preparation")
	_show_message("韩立在荆棘沟闭关数月后按约返回，达到第六层，罗烟步也有了几分火候。这里的移动练习用于熟悉步法。")
	return true

func _mo_phase_is(expected: int) -> bool:
	return int(campaign.get("mo_encounter_phase")) == expected

func _advance_mo_phase(expected: int) -> bool:
	if not _mo_phase_is(expected) or not campaign.has_method("set_mo_encounter_phase"):
		return false
	return bool(campaign.call("set_mo_encounter_phase", expected + 1))

func _mo_pulse_check() -> bool:
	if not campaign.has_flag("frm_sixth_layer_reached"):
		_show_message("先完成约定日的沟底训练，再回墨大夫处。")
		return false
	if not _mo_phase_is(0):
		_show_message("脉诊与突然袭击已发生；按当前对抗阶段继续。")
		return false
	campaign.set_flag("frm_mo_encounter_started")
	campaign.set_chapter("u3_frm_gc_mo_confrontation")
	_advance_mo_phase(0)
	_show_message("墨大夫给出他声称的解药。韩立同意脉诊，墨大夫确认他的修为后突然制住他。")
	return true

func _mo_smoke_counter() -> bool:
	if not _mo_phase_is(1):
		_show_message("先经历墨大夫脉诊后的突然袭击。")
		return false
	_advance_mo_phase(1)
	_show_message("韩立用烟粉和短剑周旋，短剑几乎刺中墨大夫，但被他避开。")
	return true

func _mo_silver_hands() -> bool:
	if not _mo_phase_is(2):
		_show_message("先在烟雾中周旋，再面对墨大夫的银手。")
		return false
	campaign.set_flag("frm_mo_encounter_exhaustion")
	campaign.set_flag("frm_mo_left_hand_numb")
	_advance_mo_phase(2)
	_show_message("墨大夫的银手挡住攻击。韩立持续闪避，体力耗尽，左手也失去知觉。")
	return true

func _mo_concealed_spike() -> bool:
	if not _mo_phase_is(3):
		_show_message("先呈现韩立左手麻木与体力耗尽，再推进藏针反击。")
		return false
	campaign.set_flag("frm_mo_spike_grazed")
	_advance_mo_phase(3)
	_show_message("藏在短剑中的尖锥擦伤墨大夫颈部，缠香丝也缠住了他。墨大夫仍未落败，韩立随后被铁奴制伏。")
	return true

func _iron_slave_capture() -> bool:
	if not _mo_phase_is(4):
		_show_message("先经历尖锥擦伤后墨大夫叫出铁奴。")
		return false
	campaign.set_flag("frm_iron_slave_captured_han")
	_advance_mo_phase(4)
	_show_message("铁奴压倒并擒住韩立，令他手腕脱臼、双肩和膝部受伤。韩立无法挣脱铁奴。")
	return true

func _mo_bind_talisman() -> bool:
	if not _mo_phase_is(5):
		_show_message("韩立已被铁奴擒住；墨大夫开始准备仪式。")
		return false
	campaign.set_flag("frm_ritual_talisman_bound")
	_advance_mo_phase(5)
	_show_message("墨大夫布置仪式，并用定神符定住韩立。")
	return true

func _mo_failed_transfer() -> bool:
	if not _mo_phase_is(6):
		if campaign.has_flag("frm_mo_transfer_failed") and not _host_story_event_committed("frm_event_mo_transfer_aftermath", "frm.story.mo_transfer.aftermath_observed"):
			if not _story_presentation_active("frm_event_mo_transfer_aftermath"):
				story_beat_requested.emit("frm_event_mo_transfer_aftermath", map_id)
			_show_message("故事演出尚未完成；请看完或重新开始演出后再继续。")
			return false
		_show_message("这段故事已经结束；继续互动不会推进后续内容。")
		return false
	campaign.set_flag("frm_mo_transfer_failed")
	campaign.set_flag("frm_mo_dead")
	_advance_mo_phase(6)
	if campaign.has_method("set_protagonist_age_range"):
		campaign.call("set_protagonist_age_range", 16, 16)
	if campaign.has_method("set_changchun_gong_layer"):
		campaign.call("set_changchun_gong_layer", 6)
	_show_message("韩立醒来后发现自己仍在原来的身体里，墨大夫已死，余子童的元神受创后逃出石屋。")
	if not campaign.has_flag("frm_mo_transfer_aftermath_event_requested"):
		campaign.set_flag("frm_mo_transfer_aftermath_event_requested")
		story_beat_requested.emit("frm_event_mo_transfer_aftermath", map_id)
	return true

func _hear_yu_testimony() -> bool:
	if not _mo_phase_is(7):
		_show_message("先完成墨大夫夺舍失败后的苏醒。")
		return false
	if not _host_story_event_committed("frm_event_mo_transfer_aftermath", "frm.story.mo_transfer.aftermath_observed"):
		_show_message("先完成当前故事演出，再继续与余子童交谈。")
		return false
	campaign.set_flag("frm_yu_memory_limit_known")
	_advance_mo_phase(7)
	campaign.set_chapter("u3_frm_gc_mo_confrontation")
	_show_message("余子童解释往事，并声称吞噬所得的记忆与功法不能安全吸收。韩立无法从中获得可用的记忆或招式。")
	return true

func _poison_yu_spirit() -> bool:
	if not _mo_phase_is(8):
		_show_message("先听余子童的陈述；随后韩立假意合作并进行试毒。")
		return false
	campaign.set_flag("frm_yu_poisoned")
	_advance_mo_phase(8)
	_show_message("韩立喷出改良毒液，再用柔韧短剑攻击余子童的元神。毒液妨碍了他的施法。")
	return true

func _finish_yu_in_daylight() -> bool:
	if not _mo_phase_is(9):
		_show_message("先以毒液和短剑削弱余子童，再打开石门。")
		return false
	campaign.set_flag("frm_yu_dead")
	_advance_mo_phase(9)
	campaign.set_chapter("u3_frm_gc_mo_confrontation")
	_show_message("韩立打开石门，日光消灭余子童最后的元神。")
	return true

func _read_mo_letter() -> bool:
	if not campaign.has_flag("frm_yu_dead"):
		_show_message("先解决余子童留下的威胁，再检查墨大夫遗物。")
		return false
	if campaign.has_flag("frm_mo_letter_read"):
		_show_message("韩立已知道虫丸的所谓解药也是延迟毒药，并将墨大夫家人的请求暂缓处理。")
		return false
	campaign.set_flag("frm_mo_letter_read")
	campaign.set_flag("frm_capsule_poison_revealed")
	_show_message("墨大夫的遗信揭露所谓解药其实是延迟发作的毒药，并请韩立在一两年内看望他的家人。韩立暂未决定是否答应。")
	return true

func _bind_iron_slave() -> bool:
	if not campaign.has_flag("frm_mo_letter_read"):
		_show_message("先读完遗信，再处理石屋外的铁奴。")
		return false
	if campaign.has_flag("frm_quhun_named"):
		_show_message("韩立已用铜铃和血约束铁奴并称它为曲魂；原有灵魂已不在。")
		return false
	campaign.set_flag("frm_iron_slave_bound")
	campaign.set_flag("frm_quhun_named")
	_show_message("韩立用铜铃和血驯服铁奴，认出它像张铁，并为它取名曲魂。张铁已不在其中。")
	return true

func _destroy_ritual_room() -> bool:
	if not campaign.has_flag("frm_quhun_named"):
		_show_message("先处理铁奴并认出张铁的身形，再收拾石屋。")
		return false
	if campaign.has_flag("frm_ritual_room_destroyed"):
		_show_message("墨大夫已被安葬，隐秘仪式室已毁。接下来是六个月后的神手谷状态。")
		return false
	campaign.set_flag("frm_ritual_room_destroyed")
	_show_message("韩立埋葬墨大夫并毁掉密室。")
	return true

func _take_medical_duties() -> bool:
	if not campaign.has_flag("frm_six_months_later"):
		_show_message("先完成石屋后续并经过约六个月，再回到神手谷。")
		return false
	if campaign.has_flag("frm_medical_duties_taken"):
		_show_message("韩立已接手神手谷医者职责；此事实不代表他获得正式门内职务。")
		return false
	campaign.set_flag("frm_medical_duties_taken")
	campaign.set_chapter("u3_frm_gc_valley_physician")
	_show_message("约半年后，韩立按墨大夫留下的安排接手替弟子治病，并争取继续使用神手谷。")
	return true

func _find_last_two_layers() -> bool:
	if not campaign.has_flag("frm_six_months_later"):
		_show_message("这份后续口诀在六个月后的神手谷状态才可查看。")
		return false
	if campaign.has_flag("frm_last_two_layers_found"):
		_show_message("韩立已找到口诀后两层，但仍处第六层，尚未突破第七层。")
		return false
	campaign.set_flag("frm_last_two_layers_found")
	if campaign.has_method("set_changchun_gong_layer"):
		campaign.call("set_changchun_gong_layer", 6)
	_show_message("韩立在暗格中找到长春功后两层的口诀；他的修为暂时没有变化。")
	return true

func _secure_private_valley() -> bool:
	if not campaign.has_flag("frm_medical_duties_taken"):
		_show_message("先通过医治弟子证明医术，再向门主争取神手谷。")
		return false
	if campaign.has_flag("frm_private_valley_granted"):
		_show_message("七玄门已应允韩立独自在神手谷居住和研究医术。")
		return false
	campaign.set_flag("frm_private_valley_granted")
	_show_message("韩立获准独自使用神手谷，外人通常不得擅入。")
	return true

func _decline_maid_offer() -> bool:
	if not campaign.has_flag("frm_private_valley_granted"):
		_show_message("先谈妥神手谷的居住安排。")
		return false
	if campaign.has_flag("frm_maid_offer_refused"):
		_show_message("韩立已拒绝门主提出的侍女安排；此处没有恋爱或性内容。")
		return false
	campaign.set_flag("frm_maid_offer_refused")
	_show_message("门主提出派人照料日常，韩立因身负秘密而拒绝。")
	return true

func _set_valley_bell_rule() -> bool:
	if not campaign.has_flag("frm_maid_offer_refused"):
		_show_message("先完成神手谷居住安排。")
		return false
	if campaign.has_flag("frm_valley_bell_rule_set"):
		_show_message("谷口铜钟规则已立：来访者敲钟，由韩立出谷会见。")
		return false
	campaign.set_flag("frm_valley_bell_rule_set")
	_show_message("韩立在谷口立钟；访客敲钟后，他会出谷会见。")
	return true

func _practice_fireball() -> bool:
	if not campaign.has_flag("frm_six_months_later") or not campaign.has_flag("frm_last_two_layers_found"):
		_show_message("先回到神手谷并找到长春功后两层口诀。")
		return false
	if campaign.has_flag("frm_fireball_partial_success"):
		_show_message("火弹术仍未完全掌握；这项练习不会提高境界。")
		return false
	campaign.set_flag("frm_fireball_partial_success")
	_show_message("反复研习后，韩立能短暂凝出不稳定的小火球；练习只帮助熟悉施法节奏，术法仍未完全掌握。")
	return true

func _practice_eye_sight() -> bool:
	if not campaign.has_flag("frm_fireball_partial_success"):
		_show_message("先开始研习口诀所载法术。")
		return false
	if campaign.has_flag("frm_eye_sight_partial_success"):
		_show_message("天眼术仅用于观察法力；不会揭示人物秘密或提供战斗加成。")
		return false
	campaign.set_flag("frm_eye_sight_partial_success")
	_show_message("韩立学会天眼术，看见自己身上的淡白法力光，丹田附近的光芒更浓。")
	return true

func _toggle_eye_sight() -> bool:
	if not _eye_sight_input_allowed():
		return false
	var player: PlayerEntity = Globals.get_player(1)
	if player == null:
		return false
	if _eye_sight_aura == null or not is_instance_valid(_eye_sight_aura):
		_eye_sight_aura = FRMEyeSightAura.new()
		_eye_sight_aura.name = "FRMEyeSightAura"
		_eye_sight_aura.z_index = 5
		entities.add_child(_eye_sight_aura)
	_eye_sight_aura.global_position = player.global_position
	var observing := not _eye_sight_aura.is_observing()
	_eye_sight_aura.set_observing(observing)
	_show_message(
		"天眼术显现自身淡白法力光，丹田处更浓；不会观测他人或改变战斗。"
		if observing else "天眼术收敛，观察只作用于自身。"
	)
	_refresh_hud()
	return true

func _eye_sight_input_allowed() -> bool:
	if campaign == null or not campaign.has_flag("frm_eye_sight_partial_success") \
		or is_dialogue_open():
		return false
	var focus := get_viewport().gui_get_focus_owner()
	if focus is LineEdit or focus is TextEdit:
		return false
	var conductor := get_node_or_null("NPSConductor") as NPSConductor
	return conductor == null or not conductor.active

func _attempt_other_spells() -> bool:
	if not campaign.has_flag("frm_eye_sight_partial_success"):
		_show_message("先练习火弹术与天眼术。")
		return false
	if campaign.has_flag("frm_other_intro_spells_unlearned"):
		_show_message("定神符、御风诀和控物术仍未入门；重复尝试不会解锁效果。")
		return false
	campaign.set_flag("frm_other_intro_spells_unlearned")
	_show_message("定神符、御风诀和控物术仍未入门；再次尝试不会学会新的口诀。")
	return true

func _observe_li_and_girl() -> bool:
	if not campaign.has_flag("frm_poisoned_elder_call_received"):
		_show_message("先应谷口钟声前往李长老住处。")
		return false
	if campaign.has_flag("frm_li_girl_observed"):
		_show_message("韩立看见厉飞雨在安慰一名少女。")
		return false
	campaign.set_flag("frm_li_girl_observed")
	_show_message("抵达李长老住处后，韩立看见厉飞雨在安慰一名少女。")
	return true

func _begin_elder_triage() -> bool:
	if not campaign.has_flag("frm_li_girl_observed"):
		_show_message("先观察庭院里的情形。")
		return false
	if _host_story_event_committed(LI_TREATMENT_EVENT, LI_TREATMENT_STORY_FLAG):
		_sync_u4_progress_from_host()
		_show_message("李长老的救治已经完成。")
		return false
	campaign.set_flag("frm_elder_treatment_started")
	campaign.set_chapter("u4_frm_gc_li_chang_treatment")
	story_beat_requested.emit(LI_TREATMENT_EVENT, map_id)
	_show_message("查看诊疗手札，按步骤协助救治李长老。")
	return true

func _begin_wind_art_training() -> bool:
	if not _host_story_event_committed(LI_TREATMENT_EVENT, LI_TREATMENT_STORY_FLAG):
		_show_message("先完成李长老的救治，再开始术法训练。")
		return false
	if _host_story_event_committed(WIND_TRAINING_EVENT, WIND_TRAINING_STORY_FLAG):
		_sync_u4_progress_from_host()
		_show_message("术法训练已经完成；御风诀、罗烟步和火弹术现在可以练习。")
		return false
	if campaign.has_flag("frm_wind_art_training_completed"):
		_show_message("训练进度已记录；完成当前故事演出后即可继续。")
		return false
	story_beat_requested.emit(WIND_TRAINING_EVENT, map_id)
	_show_message("开始术法训练；完成当前故事演出后即可继续。")
	return true

func _begin_caixia_raid() -> bool:
	if not campaign.has_flag("frm_caixia_infiltration_started"):
		_show_message("先从神手谷按开放路线进入夜间侦察。")
		return false
	if _host_story_event_committed(CAIXIA_RAID_EVENT, CAIXIA_RAID_STORY_FLAG):
		_sync_u4_progress_from_host()
		_show_message("夜间侦察已经结束。")
		return false
	story_beat_requested.emit(CAIXIA_RAID_EVENT, map_id)
	_show_message("开始夜间侦察；沿路留意机关与周围动静。")
	return true

func _complete_return_home() -> bool:
	if not campaign.has_flag("frm_seven_xuan_departure_started") or not _host_story_event_committed(CAIXIA_RAID_EVENT, CAIXIA_RAID_STORY_FLAG):
		_show_message("先完成七玄门冲突，再沿山路返村。")
		return false
	if _host_story_event_committed(RETURN_HOME_EVENT, RETURN_HOME_STORY_FLAG):
		_sync_u4_progress_from_host()
		_show_message("返乡与多年后的记述已经完成。")
		return false
	story_beat_requested.emit(RETURN_HOME_EVENT, map_id)
	_show_message("开始返乡故事，查看家书与离别记述。")
	return true

func _on_story_event_ended(event_id: String, _outcome: String) -> void:
	if event_id in [LI_TREATMENT_EVENT, WIND_TRAINING_EVENT, CAIXIA_RAID_EVENT, RETURN_HOME_EVENT]:
		_sync_u4_progress_from_host()
		_refresh_hud()

func _sync_u4_progress_from_host() -> void:
	preload("res://scripts/frm/reuse/frm_u4_host_progress.gd").sync(campaign, _host_story_event_committed)

func _story_presentation_active(event_id: String) -> bool:
	var conductor := get_node_or_null("NPSConductor") as NPSConductor
	return conductor != null and conductor.active and conductor.event_id == event_id

func _award_experience_once(flag_id: String, amount: int) -> void:
	if campaign.has_flag(flag_id):
		return
	campaign.set_flag(flag_id)
	var player_data: DataPlayer = DataManager.get_player_data(1) as DataPlayer
	if player_data == null:
		var player: PlayerEntity = Globals.get_player(1)
		if player == null:
			return
		player_data = player.get_data() as DataPlayer
		DataManager.get_file_data().player_data[1] = player_data
	player_data.experience += amount

func _add_item(item_key: String, quantity: int) -> bool:
	var player: PlayerEntity = Globals.get_player(1)
	var item_path: String = str(ITEM_PATHS.get(item_key, ""))
	var item: DataItem = load(item_path) as DataItem if not item_path.is_empty() else null
	if player == null or player.inventory == null or item == null:
		push_error("FRM item grant rejected: %s" % item_key)
		return false
	player.inventory.add_item(item, quantity)
	return true

func _remove_practice_gear() -> void:
	var player: PlayerEntity = Globals.get_player(1)
	var rod: DataItem = load(ITEM_PATHS.practice_rod) as DataItem
	if player == null or player.inventory == null or rod == null:
		return
	player.inventory.remove_item(rod.resource_name, 1)
	player.weapon = null
	player.equipped = 0
	campaign.set_flag("frm_straw_practice_gear_removed")

func _on_player_added(player: PlayerEntity) -> void:
	# PlayerInstantiator emits this just before deferred add_child. Strip only
	# the scene template weapon; a weapon restored from the player's save belongs
	# to the current character and must survive Continue/map transfer.
	if player != null and not campaign.has_flag("frm_straw_practice_gear_owned") and _saved_player_weapon(player) == null:
		player.weapon = null
		player.equipped = 0
	call_deferred("_configure_player_after_add", player)

func _configure_player_after_add(player: PlayerEntity) -> void:
	await get_tree().process_frame
	if is_instance_valid(player) and player.is_inside_tree():
		_configure_player(player)

func _configure_player(player: PlayerEntity) -> void:
	# The FRM world resource card already reports HP. Keep the template heart
	# strip for non-FRM scenes, but do not draw it behind this map's objective.
	if player.health_controller != null and is_instance_valid(player.health_controller.hp_bar):
		player.health_controller.hp_bar.hide()
	if configured_player_id != player.get_instance_id():
		configured_player_id = player.get_instance_id()
		if player.inventory != null and not player.inventory.equip_weapon.is_connected(_on_weapon_equipped.bind(player)):
			player.inventory.equip_weapon.connect(_on_weapon_equipped.bind(player))
		if player.inventory != null and not player.inventory.use_item_requested.is_connected(_on_g08_item_use_requested.bind(player)):
			player.inventory.use_item_requested.connect(_on_g08_item_use_requested.bind(player))
	if campaign.has_flag("frm_straw_practice_gear_owned") and not campaign.has_flag("frm_straw_practice_gear_removed"):
		var rod := load(ITEM_PATHS.practice_rod) as DataWeapon
		if rod != null:
			if player.inventory.is_item_in_inventory(rod.resource_name) < 0:
				player.inventory.add_item(rod, 1)
			player.weapon = rod
			player.equipped = 1
	else:
		var saved_weapon := _saved_player_weapon(player)
		var saved_player_data := DataManager.get_player_data(player.player_id) as DataPlayer
		if saved_weapon != null:
			player.weapon = saved_weapon
			player.equipped = int(saved_player_data.equipped) if saved_player_data != null else 1
		else:
			player.weapon = null
			player.equipped = 0
	_ensure_g08_combat_adapter(player)

func _saved_player_weapon(player: PlayerEntity) -> DataWeapon:
	var saved_player_data := DataManager.get_player_data(player.player_id) as DataPlayer
	if saved_player_data == null or saved_player_data.equipped_weapon == null:
		return null
	var saved_weapon := saved_player_data.equipped_weapon
	if campaign.has_flag("frm_straw_practice_gear_removed"):
		var practice_rod := load(ITEM_PATHS.practice_rod) as DataWeapon
		if practice_rod != null and saved_weapon.resource_path == practice_rod.resource_path:
			return null
	return saved_weapon

func _ensure_g08_combat_adapter(player: PlayerEntity) -> void:
	if player == null or not is_instance_valid(player) or not player.is_inside_tree():
		return
	if _g08_combat_adapter != null and is_instance_valid(_g08_combat_adapter) and _g08_combat_player_id == player.get_instance_id():
		_sync_g08_combat_progression()
		return
	if _g08_combat_adapter != null and is_instance_valid(_g08_combat_adapter):
		_g08_combat_adapter.queue_free()
		_g08_combat_adapter = null
	var packed := load(G08_COMBAT_ADAPTER_SCENE) as PackedScene
	if packed == null:
		push_error("G08 cultivation combat adapter is missing")
		return
	_g08_combat_adapter = packed.instantiate() as G08CultivationCombatAdapter
	if _g08_combat_adapter == null:
		push_error("G08 cultivation combat adapter has an invalid root")
		return
	_g08_combat_adapter.name = "G08CultivationCombatAdapter"
	add_child(_g08_combat_adapter)
	_g08_combat_player_id = player.get_instance_id()
	_g08_combat_adapter.step_resolved.connect(_on_g08_step_resolved)
	var configured := _g08_combat_adapter.configure(player, campaign.changchun_gong_layer, _host_unlocked_techniques())
	if not bool(configured.get("ok", false)):
		push_error("G08 combat adapter could not bind to the Host player: %s" % str(configured.get("code", "unknown")))
		_g08_combat_adapter.queue_free()
		_g08_combat_adapter = null
		_g08_combat_player_id = 0

func _host_unlocked_techniques() -> Array[StringName]:
	var result: Array[StringName] = []
	if campaign == null or not campaign.has_flag("frm_wind_art_training_completed") \
		or not _host_story_event_committed(WIND_TRAINING_EVENT, WIND_TRAINING_STORY_FLAG):
		return result
	if campaign.has_flag("frm_wind_art_unlocked"):
		result.append(G08CultivationCombatAdapter.WIND_ART)
	if campaign.has_flag("frm_luo_yan_step_unlocked"):
		result.append(G08CultivationCombatAdapter.RO_YAN_STEP)
	if campaign.has_flag("frm_fireball_unlocked"):
		result.append(G08CultivationCombatAdapter.FIREBALL)
	return result

func _sync_g08_combat_progression() -> void:
	if _g08_combat_adapter != null and is_instance_valid(_g08_combat_adapter):
		_g08_combat_adapter.update_host_progression(campaign.changchun_gong_layer, _host_unlocked_techniques())

func _begin_g08_practice_encounter() -> bool:
	if _g08_practice_encounter != null and is_instance_valid(_g08_practice_encounter) \
		and _g08_practice_encounter.is_host_recovery_pending():
		_show_message("韩立正在恢复入场状态，请稍候再进入对练。")
		return false
	if _g08_practice_hud_layout_active and (_g08_practice_encounter == null \
		or not is_instance_valid(_g08_practice_encounter) \
		or (not _g08_practice_encounter.active and not _g08_practice_encounter.is_host_recovery_pending())):
		_set_g08_advanced_practice_hud_layout(false)
	var advanced_practice_available := campaign.has_flag("frm_wind_art_training_completed") \
		and _host_story_event_committed(WIND_TRAINING_EVENT, WIND_TRAINING_STORY_FLAG) \
		and campaign.changchun_gong_layer >= 8
	var starter_practice_available := campaign.has_flag("frm_basic_dummy_practice")
	if map_id != "frm_map_shenshou_valley" or (not starter_practice_available and not advanced_practice_available):
		_show_message("先完成草人基础练习，才会开放神手谷的可选对练；对练不推进主线。")
		return false
	var requested_mode := _practice_selected_mode
	# Preserve older lawful advanced saves that predate the basic-practice flag.
	if requested_mode == "starter" and not starter_practice_available and advanced_practice_available:
		requested_mode = "advanced"
	if (requested_mode == "advanced" and not advanced_practice_available) \
		or (requested_mode == "starter" and not starter_practice_available):
		_show_message("所选对练尚未开放，请选择已经解锁的练习。")
		return false
	var scene_path := G08_PRACTICE_ENCOUNTER_SCENE if requested_mode == "advanced" else G08_STARTER_PRACTICE_ENCOUNTER_SCENE
	var player: PlayerEntity = Globals.get_player(1)
	if player == null or player.health_controller == null or player.health_controller.hp <= 0:
		_show_message("当前状态无法开始练习；请先回到可行动状态。")
		return false
	_ensure_g08_combat_adapter(player)
	if _g08_combat_adapter == null or (requested_mode == "advanced" and _g08_combat_adapter.unlocked_techniques.is_empty()):
		_show_message("进阶术法练习尚未开放；先完成当前可用的修炼。")
		return false
	if _g08_practice_encounter != null and is_instance_valid(_g08_practice_encounter) \
		and _g08_practice_encounter.active:
		if _g08_practice_mode != requested_mode:
			_show_message("先结束当前对练，再进入另一种训练。")
			return false
		_set_g08_advanced_practice_hud_layout(requested_mode == "advanced")
		_show_message("对练已经开始：面向目标并在 50 px 内按 A 攻击；仅为训练，不推进主线或发奖。")
		return true
	if requested_mode == "advanced":
		_ensure_g08_practice_loadout_session(player)
	else:
		_end_g08_practice_loadout_session()
	if _g08_practice_encounter != null and is_instance_valid(_g08_practice_encounter) \
		and _g08_practice_mode != requested_mode:
		_g08_practice_encounter.queue_free()
		_g08_practice_encounter = null
		_g08_practice_mode = ""
	if _g08_practice_encounter == null or not is_instance_valid(_g08_practice_encounter):
		var packed := load(scene_path) as PackedScene
		if packed == null:
			_show_message("练习对手资源暂时不可用。")
			return false
		_g08_practice_encounter = packed.instantiate() as G08PracticeEncounter
		if _g08_practice_encounter == null:
			_show_message("练习对手资源结构无效。")
			return false
		_g08_practice_encounter.name = "G08OptionalPracticeEncounter"
		entities.add_child(_g08_practice_encounter)
		_g08_practice_encounter.position = G08_OPTIONAL_PRACTICE_POSITION
		_g08_practice_encounter.practice_retry_requested.connect(_on_g08_practice_retry_requested)
		_g08_practice_encounter.practice_resolution_requested.connect(_on_g08_practice_resolution_requested)
		_g08_practice_encounter.practice_ended.connect(_on_g08_practice_ended)
		_g08_practice_mode = requested_mode
	if _wind_art_runtime.wind_art_active:
		_wind_art_runtime.stop_wind_art()
	if _g08_combat_adapter != null and is_instance_valid(_g08_combat_adapter):
		_g08_practice_encounter.player_attack_range_hint = _g08_combat_adapter.tuning.practice_strike_range
	_clear_g08_practice_final_hit_feedback_pending()
	var result := _g08_practice_encounter.begin(player)
	if not bool(result.get("ok", false)):
		_set_g08_advanced_practice_hud_layout(false)
		_show_message("练习暂时未能开始：%s。" % str(result.get("code", "unknown")))
		return false
	_set_g08_advanced_practice_hud_layout(requested_mode == "advanced")
	if dummy is FRMTrainingDummy:
		(dummy as FRMTrainingDummy).set_practice_encounter_active(true)
	_capture_g08_practice_player_resources(player)
	_bind_g08_practice_attack_feedback(player)
	if requested_mode == "starter":
		_show_message("基础对练：面向近处目标按 A；击败两人即可。")
		return true
	var profile_id := _saved_g08_practice_loadout_id()
	if not profile_id.is_empty() and _g08_practice_loadout_adapter != null \
		and is_instance_valid(_g08_practice_loadout_adapter) and _g08_loadout_session_bound:
		var applied := _g08_practice_loadout_adapter.restore_profile(
			profile_id, player, _g08_combat_adapter, _practice_loadout_context())
		if applied.ok:
			_show_message("进阶对练 · 配置：%s；先反击近战目标。" % str(G08_PRACTICE_LOADOUT_LABELS.get(String(profile_id), profile_id)))
			return true
		_show_message("双人练习开始，配置未应用（%s）；使用默认训练数值。无主线奖励。" % str(applied.code))
		return true
	_show_message("进阶对练：先闪避反击近战目标；详见操作说明。")
	return true

func _set_g08_advanced_practice_hud_layout(use_practice_slot: bool) -> void:
	var use_advanced_slot := use_practice_slot and _g08_practice_mode == "advanced" \
		and _g08_practice_encounter != null and is_instance_valid(_g08_practice_encounter) \
		and _g08_practice_encounter.active
	if use_advanced_slot:
		if not _g08_practice_hud_layout_active:
			_g08_practice_status_panel_was_visible = is_instance_valid(_frm_status_panel) \
				and _frm_status_panel.visible
		_g08_practice_hud_layout_active = true
		if is_instance_valid(_frm_status_panel):
			_frm_status_panel.hide()
		var slot_position := _frm_status_panel.position if is_instance_valid(_frm_status_panel) else Vector2(8.0, 8.0)
		_g08_practice_encounter.set_advanced_objective_hud_status_slot(true, slot_position)
		return
	if _g08_practice_hud_layout_active:
		if is_instance_valid(_frm_status_panel):
			_frm_status_panel.visible = _g08_practice_status_panel_was_visible
		_g08_practice_hud_layout_active = false
	if _g08_practice_encounter != null and is_instance_valid(_g08_practice_encounter):
		_g08_practice_encounter.set_advanced_objective_hud_status_slot(false)

func _on_g08_step_resolved(request: Dictionary) -> void:
	if _g08_practice_encounter == null or not _g08_practice_encounter.active:
		return
	if request.get("stage") != &"resolved" or float(request.get("actual_distance", 0.0)) <= 0.0:
		return
	if bool(request.get("counter_opened", false)):
		_show_message("练习罗烟步成功避开横扫；金色倒计时内按 A 反击。")
		return
	# Practice movement is ephemeral; it deliberately does not set CH0074 story flags.
	_show_message("练习罗烟步完成，实际位移 %.0f。" % float(request.get("actual_distance", 0.0)))

func _on_g08_practice_retry_requested(request: Dictionary) -> void:
	if not _is_valid_g08_practice_request(request) \
		or not bool(request.get("player_respawn_requested", false)) \
		or not bool(request.get("host_must_restore_player", false)) \
		or int(request.get("retry_id", 0)) <= 0:
		return
	_reset_g08_practice_attack_feedback()
	_show_message("韩立倒地；对练已暂停，正在恢复入场状态。")
	_g08_practice_recovery_generation += 1
	_restore_g08_practice_player.call_deferred(
		int(request.get("retry_id", 0)), _g08_practice_recovery_generation)


func _restore_g08_practice_player(retry_id: int, generation: int) -> void:
	var encounter := _g08_practice_encounter
	var player: PlayerEntity = Globals.get_player(1)
	if not _is_g08_practice_recovery_context_current(generation, encounter):
		return
	if player == null or not is_instance_valid(player) or player.health_controller == null \
		or Globals.get_player(1) != player:
		push_error("Host practice recovery lost its player before applying the entry snapshot.")
		_abort_g08_practice_recovery(retry_id, generation, encounter, player)
		return
	# Host-owned local practice retry. No save, XP, campaign flag, or Canon mutation.
	if not _restore_g08_practice_player_resources(player):
		push_error("Host practice recovery has no matching entry-resource snapshot; refusing a free full refill.")
		_abort_g08_practice_recovery(retry_id, generation, encounter, player)
		return
	player.velocity = Vector2.ZERO
	var player_state_machine := player.get_node_or_null("StateMachine") as StateMachine
	if player_state_machine != null and player_state_machine.initialized \
		and player_state_machine.current_state_name != &"move":
		player_state_machine.enable_state_by_name("move")
	if encounter.player_spawn != null:
		player.global_position = encounter.player_spawn.global_position
	# Await the newest re-enable request; PlayerEntity cancels stale delayed
	# disable callbacks scheduled by death-state entry or exit.
	await player.disable_entity(false)
	if not _is_g08_practice_recovery_context_current(generation, encounter):
		return
	if not _is_g08_practice_recovery_current(generation, encounter, player):
		_abort_g08_practice_recovery(retry_id, generation, encounter, player)
		return
	if _g08_combat_adapter != null and is_instance_valid(_g08_combat_adapter) \
		and _g08_combat_adapter.wind_art.wind_art_active:
		_g08_combat_adapter.handle_technique_action(G08CultivationCombatAdapter.WIND_ART)
	for _frame in range(G08_PRACTICE_RECOVERY_TIMEOUT_FRAMES):
		if not _is_g08_practice_recovery_context_current(generation, encounter):
			return
		if not _is_g08_practice_recovery_current(generation, encounter, player):
			_abort_g08_practice_recovery(retry_id, generation, encounter, player)
			return
		# StatePropsSetter applies the death-state exit value deferred. Reassert
		# Host-owned control flags while waiting for an explicit ready state.
		player.input_enabled = true
		player.is_hurting = false
		if _g08_practice_player_is_ready_for_retry(player):
			var acknowledged := encounter.acknowledge_host_recovery(retry_id)
			if bool(acknowledged.get("ok", false)):
				var retry := encounter.retry_after_host_respawn(retry_id, false)
				if bool(retry.get("ok", false)):
					_set_g08_advanced_practice_hud_layout(false)
					_show_message("韩立已回到入场位置，生命与资源已恢复。准备好后点“开始对练”再试；故事进度不受影响。")
					return
		await get_tree().process_frame
	if _is_g08_practice_recovery_context_current(generation, encounter):
		push_error("Host practice recovery timed out before player state/control was stable (retry_id=%d)." % retry_id)
		_abort_g08_practice_recovery(retry_id, generation, encounter, player)

func _is_g08_practice_recovery_context_current(
	generation: int, encounter: G08PracticeEncounter) -> bool:
	return generation == _g08_practice_recovery_generation \
		and is_inside_tree() \
		and encounter != null and is_instance_valid(encounter) and encounter.is_inside_tree() \
		and not encounter.is_queued_for_deletion() \
		and encounter == _g08_practice_encounter \
		and encounter.is_host_recovery_pending()

func _abort_g08_practice_recovery(
	retry_id: int, generation: int, encounter: G08PracticeEncounter, player: PlayerEntity) -> void:
	if not _is_g08_practice_recovery_context_current(generation, encounter):
		return
	# Revalidate and restore atomically before normalizing controls. A malformed
	# snapshot must never be treated as a successful recovery based on ID alone.
	var resources_restored := _restore_g08_practice_player_resources(player)
	if resources_restored:
		player.velocity = Vector2.ZERO
		var state_machine := player.get_node_or_null("StateMachine") as StateMachine
		if state_machine != null and state_machine.initialized \
			and state_machine.current_state_name != &"move":
			state_machine.enable_state_by_name("move")
		player.input_enabled = true
		player.is_hurting = false
		player.disable_entity(false)
	var aborted := encounter.abort_host_recovery(retry_id)
	if bool(aborted.get("ok", false)):
		if resources_restored:
			_show_message("本次对练已结束；进场生命与资源已恢复，可重新互动开始。")
		else:
			_show_message("练习已结束，但入场资源快照失效，当前生命与资源未改动；请先确认状态。")

func _is_g08_practice_recovery_current(
	generation: int, encounter: G08PracticeEncounter, player: PlayerEntity) -> bool:
	return _is_g08_practice_recovery_context_current(generation, encounter) \
		and player != null and is_instance_valid(player) and Globals.get_player(1) == player

func _g08_practice_player_is_ready_for_retry(player: PlayerEntity) -> bool:
	if player == null or not is_instance_valid(player) or player.health_controller == null \
		or player.health_controller.hp <= 0 or not player.input_enabled or player.is_hurting:
		return false
	var state_machine := player.get_node_or_null("StateMachine") as StateMachine
	return state_machine != null and state_machine.initialized \
		and state_machine.current_state_name == &"move"

func _on_g08_practice_resolution_requested(request: Dictionary) -> void:
	if not _is_valid_g08_practice_request(request) \
		or request.get("outcome") != &"practice_round_complete" \
		or bool(request.get("progression_request", true)) \
		or bool(request.get("reward_request", true)):
		return
	if _g08_combat_adapter != null and is_instance_valid(_g08_combat_adapter) \
		and _g08_combat_adapter.wind_art.wind_art_active:
		_g08_combat_adapter.handle_technique_action(G08CultivationCombatAdapter.WIND_ART)
	_show_message("练习回合结束；进场生命、灵力与体力已恢复，经验、修为、主线与奖励均未变化。可再次互动重开。")
	return

func _end_g08_practice_if_player_left_yard() -> void:
	if _g08_practice_encounter == null or not is_instance_valid(_g08_practice_encounter) \
		or (not _g08_practice_encounter.active and not _g08_practice_encounter.is_host_recovery_pending()) \
		or _g08_practice_encounter.is_queued_for_deletion():
		return
	var player: PlayerEntity = Globals.get_player(1)
	if player == null or not is_instance_valid(player):
		return
	if player.global_position.distance_to(to_global(G08_OPTIONAL_PRACTICE_POSITION)) <= G08_OPTIONAL_PRACTICE_EXIT_RADIUS:
		return
	_g08_practice_recovery_generation += 1
	_g08_practice_encounter.queue_free()
	_show_message("已离开对练场，本场练习结束；进场生命与资源恢复，不影响主线。")

func _on_g08_practice_ended(encounter_id: StringName, reason: StringName) -> void:
	if encounter_id != G08_PRACTICE_ENCOUNTER_ID:
		return
	_set_g08_advanced_practice_hud_layout(false)
	if dummy is FRMTrainingDummy:
		(dummy as FRMTrainingDummy).set_practice_encounter_active(false)
	_g08_practice_final_hit_feedback_pending = reason == &"resolved"
	if _g08_practice_final_hit_feedback_pending:
		_g08_practice_final_hit_feedback_deadline_msec = Time.get_ticks_msec() + G08_PRACTICE_FINAL_HIT_GRACE_MSEC
	else:
		_clear_g08_practice_final_hit_feedback_pending()
	var player: PlayerEntity = Globals.get_player(1)
	if player != null and player.action_performed.is_connected(_on_g08_practice_player_action):
		player.action_performed.disconnect(_on_g08_practice_player_action)
	_reset_g08_practice_attack_feedback()
	if reason == &"recovery_failed":
		var restored := _restore_g08_practice_player_resources(player)
		if restored and player != null and is_instance_valid(player):
			player.clear_ephemeral_save_resource_baseline()
			_g08_practice_player_resource_snapshot.clear()
		else:
			push_error("Practice session closed after Host recovery failed; entry resources were not changed or claimed restored.")
		_end_g08_practice_loadout_session()
		return
	if reason not in [&"resolved", &"scene_exit", &"defeated"]:
		return
	_restore_g08_practice_player_resources(player)
	if player != null and is_instance_valid(player):
		player.clear_ephemeral_save_resource_baseline()
	_g08_practice_player_resource_snapshot.clear()
	_end_g08_practice_loadout_session()

func _clear_g08_practice_final_hit_feedback_pending() -> void:
	_g08_practice_final_hit_feedback_pending = false
	_g08_practice_final_hit_feedback_deadline_msec = 0

func _capture_g08_practice_player_resources(player: PlayerEntity) -> void:
	_g08_practice_player_resource_snapshot.clear()
	if player == null or not is_instance_valid(player) or player.health_controller == null:
		return
	_g08_practice_player_resource_snapshot = {
		"player_instance_id": player.get_instance_id(),
		"hp": player.health_controller.hp,
		"mana": player.mana,
		"stamina": player.stamina,
	}
	player.set_ephemeral_save_resource_baseline(
		int(_g08_practice_player_resource_snapshot["hp"]),
		float(_g08_practice_player_resource_snapshot["mana"]),
		float(_g08_practice_player_resource_snapshot["stamina"]))

func _restore_g08_practice_player_resources(player: PlayerEntity) -> bool:
	if not _g08_practice_resource_snapshot_is_valid_for(player):
		return false
	var snapshot_hp := int(_g08_practice_player_resource_snapshot["hp"])
	var snapshot_mana := float(_g08_practice_player_resource_snapshot["mana"])
	var snapshot_stamina := float(_g08_practice_player_resource_snapshot["stamina"])
	var player_was_down := player.health_controller.hp <= 0
	if player_was_down:
		player.health_controller.clear_recovery_invulnerability()
	player.health_controller.hp = snapshot_hp
	player.mana = snapshot_mana
	player.stamina = snapshot_stamina
	if player_was_down:
		player.velocity = Vector2.ZERO
		var player_state_machine := player.get_node_or_null("StateMachine") as StateMachine
		if player_state_machine != null and player_state_machine.initialized \
			and player_state_machine.current_state_name != &"move":
			player_state_machine.enable_state_by_name("move")
		player.input_enabled = true
		player.is_hurting = false
		player.disable_entity(false)
	return true

func _g08_practice_resource_snapshot_is_valid_for(player: PlayerEntity) -> bool:
	if player == null or not is_instance_valid(player) or player.health_controller == null:
		return false
	for key in ["player_instance_id", "hp", "mana", "stamina"]:
		if not _g08_practice_player_resource_snapshot.has(key):
			return false
	var owner_id: Variant = _g08_practice_player_resource_snapshot["player_instance_id"]
	var hp_value: Variant = _g08_practice_player_resource_snapshot["hp"]
	var mana_value: Variant = _g08_practice_player_resource_snapshot["mana"]
	var stamina_value: Variant = _g08_practice_player_resource_snapshot["stamina"]
	if typeof(owner_id) != TYPE_INT or int(owner_id) != player.get_instance_id():
		return false
	if typeof(hp_value) != TYPE_INT or player.health_controller.max_hp < 1 \
		or int(hp_value) < 1 or int(hp_value) > player.health_controller.max_hp:
		return false
	if typeof(mana_value) not in [TYPE_INT, TYPE_FLOAT] \
		or not is_finite(player.max_mana) or player.max_mana < 0.0:
		return false
	var mana := float(mana_value)
	if not is_finite(mana) or mana < 0.0 or mana > player.max_mana:
		return false
	if typeof(stamina_value) not in [TYPE_INT, TYPE_FLOAT] \
		or not is_finite(player.max_stamina) or player.max_stamina < 0.0:
		return false
	var stamina := float(stamina_value)
	if not is_finite(stamina) or stamina < 0.0 or stamina > player.max_stamina:
		return false
	return true

func _is_valid_g08_practice_request(request: Dictionary) -> bool:
	return _g08_practice_encounter != null \
		and is_instance_valid(_g08_practice_encounter) \
		and request.get("encounter_id") == G08_PRACTICE_ENCOUNTER_ID \
		and not bool(request.get("canonical_effect", true)) \
		and not bool(request.get("progression_request", false)) \
		and not bool(request.get("reward_request", false))

func _end_g08_practice_loadout_session() -> void:
	if _g08_practice_loadout_adapter != null and is_instance_valid(_g08_practice_loadout_adapter) \
		and _g08_loadout_session_bound:
		_g08_practice_loadout_adapter.end_session()
	_g08_loadout_session_bound = false
	_g08_loadout_bound_player_id = 0
	_g08_loadout_bound_combat_id = 0

func _on_weapon_equipped(weapon: DataWeapon, player: PlayerEntity) -> void:
	if is_instance_valid(player):
		player.weapon = weapon
		player.equipped = 1 if weapon != null else 0


func _on_g08_item_use_requested(item: DataItem, player: PlayerEntity) -> void:
	if item == null or player == null or not is_instance_valid(player) \
		or Globals.get_player(1) != player \
		or item.resource_path != ITEM_PATHS.steamed_buns \
		or item.health_restore <= 0 \
		or player.inventory == null or player.health_controller == null:
		return
	if player.health_controller.hp >= player.health_controller.max_hp \
		or player.inventory.find_item_index_by_resource(item, 1) < 0:
		return
	var hp_before := player.health_controller.hp
	var recovery := mini(item.health_restore, player.health_controller.max_hp - hp_before)
	if recovery <= 0:
		return
	player.health_controller.change_hp(recovery, item.resource_name)
	if player.health_controller.hp <= hp_before:
		return
	if not player.inventory.remove_item_resource(item, 1):
		player.health_controller.change_hp(hp_before - player.health_controller.hp, "食用失败")
		return
	_show_message("韩立食用一个蒸饼，恢复 %d 点生命。" % (player.health_controller.hp - hp_before))

func _build_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.name = "FRMWorldHUD"
	hud_layer.layer = 15
	add_child(hud_layer)
	var screen := Control.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(screen)
	var panel := PanelContainer.new()
	_frm_status_panel = panel
	panel.name = "FRMWorldStatusPanel"
	panel.add_to_group("frm_navigation_overlay_obstacle")
	panel.position = Vector2(8, 8)
	panel.custom_minimum_size = Vector2(340, 56)
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.055, 0.08, 0.07, 0.92), Color(0.75, 0.68, 0.48, 0.92)))
	screen.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 2)
	panel.add_child(stack)
	map_title_label = _label("凡人修仙传 · 韩立", 12, Color("f1dda8"))
	# The Windows title bar already names the game. On the Valley map this
	# repeated heading adds a full row over the first playable landmarks.
	map_title_label.visible = false
	stack.add_child(map_title_label)
	objective_label = _label("", 11, Color("eef0e4"))
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Midgame objectives include a chapter header; allow the objective itself to wrap.
	objective_label.max_lines_visible = 3
	stack.add_child(objective_label)
	status_label = _label("", 11, Color("b9cdb0"))
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# The reusable status page owns the detailed chapter, HP and growth readout.
	status_label.visible = false
	stack.add_child(status_label)
	var controls := PanelContainer.new()
	_frm_controls_panel = controls
	controls.name = "FRMWorldControlsPanel"
	controls.add_to_group("frm_navigation_overlay_obstacle")
	controls.position = Vector2(455, 8)
	controls.custom_minimum_size = Vector2(176, 42)
	controls.add_theme_stylebox_override("panel", _panel_style(Color(0.055, 0.08, 0.07, 0.88), Color(0.43, 0.56, 0.47, 0.9)))
	screen.add_child(controls)
	var control_stack := VBoxContainer.new()
	control_stack.add_theme_constant_override("separation", 2)
	controls.add_child(control_stack)
	controls_hint_label = _label(_world_controls_copy(), 9, Color("e4e8dc"))
	controls_hint_label.name = "FRMControlsHint"
	controls_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# The full binding list is available from the bottom 操作说明 page. Keeping it
	# expanded here covers most of the map at the default 640x360 viewport.
	controls_hint_label.visible = false
	control_stack.add_child(controls_hint_label)
	_resource_label = _label("灵力 100/100 · 体力 100/100", 10, Color("b9cdb0"))
	control_stack.add_child(_resource_label)
	_technique_toggle_button = Button.new()
	_technique_toggle_button.name = "FRMTechniqueActionsToggle"
	_technique_toggle_button.text = "术法 +"
	_technique_toggle_button.tooltip_text = "展开或收起术法快捷按钮；键盘快捷操作规则不变。"
	_technique_toggle_button.custom_minimum_size = Vector2(66, 20)
	_technique_toggle_button.add_theme_font_size_override("font_size", 9)
	_technique_toggle_button.focus_mode = Control.FOCUS_ALL
	_technique_toggle_button.visible = false
	_technique_toggle_button.pressed.connect(_toggle_technique_actions)
	control_stack.add_child(_technique_toggle_button)
	_technique_top_row = HBoxContainer.new()
	_technique_top_row.add_theme_constant_override("separation", 4)
	_technique_top_row.visible = false
	control_stack.add_child(_technique_top_row)
	_eye_sight_button = Button.new()
	_eye_sight_button.name = "FRMEyeSightButton"
	_eye_sight_button.text = "天眼术 V"
	_eye_sight_button.custom_minimum_size = Vector2(78, 22)
	_eye_sight_button.add_theme_font_size_override("font_size", 10)
	_eye_sight_button.visible = false
	_eye_sight_button.pressed.connect(_toggle_eye_sight)
	_technique_top_row.add_child(_eye_sight_button)
	_technique_controls = VBoxContainer.new()
	_technique_controls.add_theme_constant_override("separation", 2)
	_technique_controls.visible = false
	control_stack.add_child(_technique_controls)
	_wind_art_button = Button.new()
	_wind_art_button.text = "御风诀 %s" % technique_key_label("wind_art")
	_wind_art_button.custom_minimum_size = Vector2(78, 22)
	_wind_art_button.add_theme_font_size_override("font_size", 10)
	_wind_art_button.visible = false
	_wind_art_button.pressed.connect(_activate_world_technique.bind(G08CultivationCombatAdapter.WIND_ART))
	_technique_top_row.add_child(_wind_art_button)
	var technique_row := HBoxContainer.new()
	technique_row.add_theme_constant_override("separation", 4)
	_technique_controls.add_child(technique_row)
	_step_button = Button.new()
	_step_button.text = "罗烟步 %s" % technique_key_label("luo_yan_step")
	_step_button.custom_minimum_size = Vector2(78, 22)
	_step_button.add_theme_font_size_override("font_size", 10)
	_step_button.pressed.connect(_activate_world_technique.bind(G08CultivationCombatAdapter.RO_YAN_STEP))
	technique_row.add_child(_step_button)
	_fireball_button = Button.new()
	_fireball_button.text = "火弹 %s" % technique_key_label("fireball")
	_fireball_button.custom_minimum_size = Vector2(78, 22)
	_fireball_button.add_theme_font_size_override("font_size", 10)
	_fireball_button.pressed.connect(_activate_world_technique.bind(G08CultivationCombatAdapter.FIREBALL))
	technique_row.add_child(_fireball_button)
	_technique_status_label = _label("第八层后开放 · 操作为游戏适配", 9, Color("d4c49c"))
	_technique_controls.add_child(_technique_status_label)
	# The reusable pause page already exposes this save action.
	var exit_button := Button.new()
	exit_button.text = "存档并返回"
	exit_button.add_theme_font_size_override("font_size", 10)
	exit_button.custom_minimum_size = Vector2(162, 20)
	exit_button.visible = false
	exit_button.pressed.connect(_save_and_leave)
	control_stack.add_child(exit_button)
	_practice_loadout_panel = PanelContainer.new()
	_practice_loadout_panel.name = "G08PracticeLoadoutPanel"
	_practice_loadout_panel.add_to_group("frm_navigation_overlay_obstacle")
	_practice_loadout_panel.anchor_left = 0.5
	_practice_loadout_panel.anchor_top = 1.0
	_practice_loadout_panel.anchor_right = 0.5
	_practice_loadout_panel.anchor_bottom = 1.0
	_practice_loadout_panel.offset_left = -258
	_practice_loadout_panel.offset_right = 258
	_practice_loadout_panel.offset_top = -202
	_practice_loadout_panel.offset_bottom = -116
	_practice_loadout_panel.visible = false
	_practice_loadout_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.055, 0.08, 0.07, 0.94), Color(0.75, 0.68, 0.48, 0.92)))
	screen.add_child(_practice_loadout_panel)
	var loadout_stack := VBoxContainer.new()
	loadout_stack.add_theme_constant_override("separation", 2)
	_practice_loadout_panel.add_child(loadout_stack)
	var mode_row := HBoxContainer.new()
	mode_row.alignment = BoxContainer.ALIGNMENT_CENTER
	mode_row.add_theme_constant_override("separation", 8)
	loadout_stack.add_child(mode_row)
	for mode: String in ["starter", "advanced"]:
		var mode_button := Button.new()
		mode_button.text = "基础对练" if mode == "starter" else "进阶对练"
		mode_button.add_theme_font_size_override("font_size", 10)
		mode_button.custom_minimum_size = Vector2(128, 22)
		mode_button.pressed.connect(_select_g08_practice_mode.bind(mode))
		mode_row.add_child(mode_button)
		_practice_mode_buttons[mode] = mode_button
	_practice_start_button = Button.new()
	_practice_start_button.name = "StartPractice"
	_practice_start_button.text = "开始对练"
	_practice_start_button.add_theme_font_size_override("font_size", 10)
	_practice_start_button.custom_minimum_size = Vector2(100, 22)
	_practice_start_button.pressed.connect(_start_selected_g08_practice)
	mode_row.add_child(_practice_start_button)
	_practice_settings_button = Button.new()
	_practice_settings_button.name = "PracticeSettings"
	_practice_settings_button.text = "练习设置 +"
	_practice_settings_button.add_theme_font_size_override("font_size", 10)
	_practice_settings_button.custom_minimum_size = Vector2(104, 22)
	_practice_settings_button.tooltip_text = "展开或收起练习模式、规则与进阶配置。"
	_practice_settings_button.pressed.connect(_toggle_practice_settings)
	mode_row.add_child(_practice_settings_button)
	_practice_loadout_status_label = _label("练习配置只影响可选对练；不推进主线或发放奖励。", 9, Color("f1dda8"))
	_practice_loadout_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_practice_loadout_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	loadout_stack.add_child(_practice_loadout_status_label)
	var loadout_row := HBoxContainer.new()
	_practice_loadout_options_row = loadout_row
	loadout_row.name = "AdvancedPracticeOptions"
	loadout_row.add_theme_constant_override("separation", 4)
	loadout_stack.add_child(loadout_row)
	_add_practice_loadout_button(loadout_row, "impact_drill", "冲击 +2", "徒手近战路线：A 徒手伤害 +2；选用耗体力 6。")
	_add_practice_loadout_button(loadout_row, "fireball_breath", "火弹省灵", "术法路线：F 火弹耗灵力 -2；选用耗灵力 4，需先开放相应术法。")
	_add_practice_loadout_button(loadout_row, "step_conditioning", "步法省体", "机动路线：罗烟步耗体力 -2；选用耗体力 5，需先开放相应术法。")
	var clear_loadout_button := Button.new()
	_practice_clear_loadout_button = clear_loadout_button
	clear_loadout_button.text = "清除"
	clear_loadout_button.add_theme_font_size_override("font_size", 10)
	clear_loadout_button.tooltip_text = "清除已保存的可选练习配置。"
	clear_loadout_button.custom_minimum_size = Vector2(68, 22)
	clear_loadout_button.pressed.connect(_clear_g08_practice_loadout)
	loadout_row.add_child(clear_loadout_button)
	_practice_loadout_panel.minimum_size_changed.connect(_layout_practice_loadout_panel, CONNECT_DEFERRED)
	var prompt_panel := PanelContainer.new()
	prompt_panel.name = "FRMWorldPromptPanel"
	prompt_panel.anchor_left = 0.5
	prompt_panel.anchor_right = 0.5
	prompt_panel.offset_left = -150
	prompt_panel.offset_right = 150
	prompt_panel.offset_top = 106
	prompt_panel.offset_bottom = 135
	prompt_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.04, 0.07, 0.06, 0.82), Color(0.60, 0.70, 0.57, 0.8)))
	screen.add_child(prompt_panel)
	prompt_label = _label("", 12, Color("e8dfc6"))
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt_panel.add_child(prompt_label)
	var message_panel := PanelContainer.new()
	_world_message_panel = message_panel
	message_panel.name = "FRMWorldMessagePanel"
	message_panel.anchor_left = 0.0
	message_panel.anchor_top = 1.0
	message_panel.anchor_right = 1.0
	message_panel.anchor_bottom = 1.0
	message_panel.offset_left = 8
	# Keep world feedback above the reusable bottom interaction strip mounted by
	# FRMCampaignHostBridge; otherwise the higher CanvasLayer covers messages.
	message_panel.offset_top = -112
	message_panel.offset_right = -8
	message_panel.offset_bottom = -66
	message_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.04, 0.065, 0.06, 0.91), Color(0.48, 0.60, 0.48, 0.78)))
	message_panel.hide()
	screen.add_child(message_panel)
	message_panel.hide()
	message_label = _label("", 12, Color("f0eedf"))
	message_label.add_theme_font_size_override("font_size", 11)
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.max_lines_visible = 3
	message_panel.add_child(message_label)
	if InkUi.enabled():
		for ink_panel in [_frm_status_panel, _frm_controls_panel, prompt_panel, message_panel, _practice_loadout_panel]:
			ink_panel.add_theme_stylebox_override("panel", InkUi.panel(true))
		for ink_label in [map_title_label, objective_label, status_label, controls_hint_label, _resource_label, _technique_status_label, prompt_label, message_label, _practice_loadout_status_label]:
			ink_label.add_theme_color_override("font_color", InkUi.INK)
		InkUi.apply_button(exit_button, true)
		for technique_button in [_technique_toggle_button, _eye_sight_button, _wind_art_button, _step_button, _fireball_button]:
			InkUi.apply_button(technique_button, true)
		for loadout_button: Button in _practice_loadout_buttons.values():
			InkUi.apply_button(loadout_button, true)
		InkUi.apply_button(_practice_clear_loadout_button, true)
		for mode_button: Button in _practice_mode_buttons.values():
			InkUi.apply_button(mode_button, true)
		InkUi.apply_button(_practice_start_button, true)
		InkUi.apply_button(_practice_settings_button, true)
	if not get_viewport().size_changed.is_connected(_layout_frm_hud_panels):
		get_viewport().size_changed.connect(_layout_frm_hud_panels)
	_layout_frm_hud_panels()
	if Globals.user_prefs != null:
		apply_accessibility_preferences(Globals.user_prefs.ui_text_scale, Globals.user_prefs.high_contrast_ui)


## Reuse the Settings callback used by the player UI and exploration map.
## Cache the finished HUD (including paper styles), never the last scaled state.
func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	if not is_instance_valid(hud_layer):
		return
	_apply_accessibility_to_controls(hud_layer, text_scale, high_contrast)
	_layout_frm_hud_panels()
	_position_world_feedback_panel()
	var prompt_panel := prompt_label.get_parent() as PanelContainer
	var prompt_width := minf(360.0, maxf(0.0, get_viewport_rect().size.x - 16.0))
	prompt_panel.offset_left = -prompt_width * 0.5
	prompt_panel.offset_right = prompt_width * 0.5
	prompt_panel.custom_minimum_size.y = maxf(29.0, float(prompt_label.get_theme_font_size("font_size") + 14))


func _apply_accessibility_to_controls(root: Node, text_scale: float, high_contrast: bool) -> void:
	if not is_instance_valid(root):
		return
	var scale_factor := clampf(text_scale, 0.9, 1.4)
	var controls: Array[Node] = root.find_children("*", "Control", true, false)
	if root is Control:
		controls.push_front(root)
	for node: Node in controls:
		var control := node as Control
		if control is Label or control is BaseButton:
			if not control.has_meta("accessibility_base_font_size"):
				control.set_meta("accessibility_base_font_size", control.get_theme_font_size("font_size"))
			control.add_theme_font_size_override("font_size", maxi(1, roundi(float(control.get_meta("accessibility_base_font_size")) * scale_factor)))
			for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
				if control is Label and color_name != "font_color":
					continue
				var color_key: String = "accessibility_base_" + color_name
				if not control.has_meta(color_key):
					control.set_meta(color_key, control.get_theme_color(color_name))
				var base_color: Color = control.get_meta(color_key)
				control.add_theme_color_override(color_name, Color("b9b9b9") if high_contrast and color_name == "font_disabled_color" else Color("fffdf3") if high_contrast else base_color)
		var style_names: Array[String] = []
		if control is PanelContainer:
			style_names = ["panel"]
		elif control is BaseButton:
			style_names = ["normal", "hover", "pressed", "disabled", "focus"]
		for style_name in style_names:
			var style_key: String = "accessibility_base_style_" + style_name
			if not control.has_meta(style_key):
				control.set_meta(style_key, control.get_theme_stylebox(style_name).duplicate())
			var base_style: StyleBox = control.get_meta(style_key)
			if not high_contrast:
				control.add_theme_stylebox_override(style_name, base_style)
				continue
			var accessible_style := _panel_style(Color("101b17"), Color("fff0a8"))
			accessible_style.set_border_width_all(3)
			if style_name == "focus":
				accessible_style.draw_center = false
			elif style_name == "hover" or style_name == "pressed":
				accessible_style.bg_color = Color("294338") if style_name == "hover" else Color("354f43")
			control.add_theme_stylebox_override(style_name, accessible_style)


func _layout_frm_hud_panels() -> void:
	if not is_instance_valid(_frm_status_panel) or not is_instance_valid(_frm_controls_panel):
		return
	WORLD_HUD_COORDINATOR.layout_panels({
		"status_panel": _frm_status_panel,
		"controls_panel": _frm_controls_panel,
		"practice_panel": _practice_loadout_panel,
	}, get_viewport_rect().size, _practice_settings_expanded)

func _layout_practice_loadout_panel() -> void:
	WORLD_HUD_COORDINATOR.apply_practice_panel_layout(
		_practice_loadout_panel,
		_practice_loadout_panel.get_combined_minimum_size() if is_instance_valid(_practice_loadout_panel) else Vector2.ZERO,
		_practice_settings_expanded
	)

func _toggle_practice_settings() -> void:
	if get_tree().paused or not is_instance_valid(_practice_loadout_panel) or not _practice_loadout_panel.is_visible_in_tree():
		return
	_practice_settings_expanded = not _practice_settings_expanded
	_refresh_practice_loadout_hud(Globals.get_player(1))

func _add_practice_loadout_button(row: HBoxContainer, loadout_id: String, copy: String, tooltip: String) -> void:
	var button := Button.new()
	button.text = copy
	button.add_theme_font_size_override("font_size", 10)
	button.tooltip_text = tooltip
	button.custom_minimum_size = Vector2(112, 22)
	button.pressed.connect(_select_g08_practice_loadout.bind(StringName(loadout_id)))
	row.add_child(button)
	_practice_loadout_buttons[loadout_id] = button

func _practice_loadout_gate_open() -> bool:
	return map_id == "frm_map_shenshou_valley" \
		and campaign.has_flag("frm_wind_art_training_completed") \
		and campaign.changchun_gong_layer >= 8 \
		and _host_story_event_committed(WIND_TRAINING_EVENT, WIND_TRAINING_STORY_FLAG)

func _practice_zone_near(player: PlayerEntity) -> bool:
	if player == null or map_id != "frm_map_shenshou_valley" \
		or (not campaign.has_flag("frm_basic_dummy_practice") and not _practice_loadout_gate_open()):
		return false
	var target := _target_by_id("g08_optional_practice")
	return not target.is_empty() and player.global_position.distance_to(to_global(target.position)) <= INTERACT_RANGE

## A local practice choice, never a story or Save setting. Existing scenes own rules.
func _start_selected_g08_practice() -> bool:
	# The mouse entry uses the same proximity/availability-checked world action.
	# A stale GUI signal must not start a round behind a modal or during recovery.
	if get_tree().paused or is_dialogue_open() or not is_instance_valid(_practice_loadout_panel) \
		or not _practice_loadout_panel.is_visible_in_tree() \
		or not _practice_zone_near(Globals.get_player(1)):
		return false
	var conductor := get_node_or_null("NPSConductor") as NPSConductor
	if conductor != null and conductor.active:
		return false
	if _g08_practice_encounter != null and is_instance_valid(_g08_practice_encounter) \
		and (_g08_practice_encounter.active or _g08_practice_encounter.is_host_recovery_pending()):
		return false
	return interact_target("g08_optional_practice")

## A local practice choice, never a story or Save setting. Existing scenes own rules.
func _select_g08_practice_mode(mode: String) -> bool:
	if mode not in ["starter", "advanced"] or map_id != "frm_map_shenshou_valley":
		return false
	if _g08_practice_encounter != null and is_instance_valid(_g08_practice_encounter) \
		and (_g08_practice_encounter.active or _g08_practice_encounter.is_host_recovery_pending()):
		return false
	if (mode == "starter" and not campaign.has_flag("frm_basic_dummy_practice")) \
		or (mode == "advanced" and not _practice_loadout_gate_open()):
		return false
	_practice_selected_mode = mode
	if mode == "starter":
		_end_g08_practice_loadout_session()
	_refresh_practice_loadout_hud(Globals.get_player(1))
	return true

func _practice_loadout_context() -> G08PracticeLoadoutContext:
	var context := G08PracticeLoadoutContext.new()
	return context.configure(&"frm_g08_optional_practice_ch0074", 74, campaign.changchun_gong_layer, _host_unlocked_techniques())

func _ensure_g08_practice_loadout_session(player: PlayerEntity) -> bool:
	if player == null or _g08_combat_adapter == null or not is_instance_valid(_g08_combat_adapter):
		return false
	if not _practice_loadout_gate_open():
		return false
	if _g08_practice_loadout_adapter == null or not is_instance_valid(_g08_practice_loadout_adapter):
		_g08_practice_loadout_adapter = G08PracticeLoadoutAdapter.new()
		_g08_practice_loadout_adapter.name = "G08PracticeLoadoutAdapter"
		add_child(_g08_practice_loadout_adapter)
		_g08_loadout_session_bound = false
	if _g08_loadout_session_bound and (_g08_loadout_bound_player_id != player.get_instance_id() \
		or _g08_loadout_bound_combat_id != _g08_combat_adapter.get_instance_id()):
		_g08_practice_loadout_adapter.end_session()
		_g08_loadout_session_bound = false
	if _g08_loadout_session_bound:
		return true
	var bound := _g08_practice_loadout_adapter.bind_session(player, _g08_combat_adapter, _practice_loadout_context())
	if not bound.ok:
		return false
	_g08_loadout_session_bound = true
	_g08_loadout_bound_player_id = player.get_instance_id()
	_g08_loadout_bound_combat_id = _g08_combat_adapter.get_instance_id()
	return true

func _saved_g08_practice_loadout_id() -> StringName:
	var owner: SaveFileManager = DataManager.get_file_data()
	if owner == null or owner.game_data == null:
		return &""
	return owner.game_data.get_valid_practice_loadout_id()

func _persist_g08_practice_loadout_id(loadout_id: StringName) -> bool:
	var owner: SaveFileManager = DataManager.get_file_data()
	if owner == null:
		return false
	if owner.game_data == null:
		owner.game_data = DataGame.new()
	var previous := owner.game_data.practice_loadout_id
	if not owner.game_data.set_practice_loadout_id(loadout_id):
		return false
	if DataManager.save_game() == OK:
		return true
	owner.game_data.practice_loadout_id = previous
	return false

func _select_g08_practice_loadout(loadout_id: StringName) -> bool:
	if _practice_selected_mode != "advanced" or not _practice_loadout_gate_open() or (_g08_practice_encounter != null \
		and is_instance_valid(_g08_practice_encounter) \
		and (_g08_practice_encounter.active or _g08_practice_encounter.is_host_recovery_pending())):
		_show_message("练习配置只在第八层后、可选对练开始前调整。")
		return false
	var player: PlayerEntity = Globals.get_player(1)
	_ensure_g08_combat_adapter(player)
	if not _ensure_g08_practice_loadout_session(player):
		_show_message("练习配置暂时不可用，请稍后重试。")
		return false
	var previous_id := _saved_g08_practice_loadout_id()
	var validation := _g08_practice_loadout_adapter.can_restore(loadout_id) if previous_id == loadout_id else _g08_practice_loadout_adapter.can_apply(loadout_id)
	if not validation.ok:
		_show_message("此练习配置暂不可用：%s。" % str(validation.code))
		return false
	if previous_id == loadout_id:
		_show_message("当前已保存此练习偏好；再次开始对练会恢复配置，不重复扣除选择成本。")
		return true
	var previous_mana := player.mana
	var previous_stamina := player.stamina
	var selected := _g08_practice_loadout_adapter.apply_loadout(loadout_id)
	if not selected.ok:
		_show_message("此练习配置暂不可用：%s。" % str(selected.code))
		return false
	var approved_projection := _g08_practice_loadout_adapter.get_persistence_projection()
	_g08_practice_loadout_adapter.end_session()
	_g08_loadout_session_bound = false
	_g08_loadout_bound_player_id = 0
	_g08_loadout_bound_combat_id = 0
	if not _persist_g08_practice_loadout_id(approved_projection):
		player.mana = previous_mana
		player.stamina = previous_stamina
		if _ensure_g08_practice_loadout_session(player):
			if not previous_id.is_empty():
				_g08_practice_loadout_adapter.restore_profile(previous_id, player, _g08_combat_adapter, _practice_loadout_context())
			else:
				_g08_practice_loadout_adapter.clear_loadout()
			_g08_practice_loadout_adapter.end_session()
			_g08_loadout_session_bound = false
		_show_message("练习偏好未能写入存档；资源与当前配置已回滚。")
		return false
	var copy := str(G08_PRACTICE_LOADOUT_LABELS.get(String(loadout_id), "练习适配"))
	_show_message("已保存可选练习偏好：%s；选择消耗已支付，对练开始时恢复临时调参。" % copy)
	return true

func _clear_g08_practice_loadout() -> void:
	if _practice_selected_mode != "advanced" or (_g08_practice_encounter != null \
		and is_instance_valid(_g08_practice_encounter) \
		and (_g08_practice_encounter.active or _g08_practice_encounter.is_host_recovery_pending())):
		_show_message("配置仅在进阶对练准备时调整；请先结束当前练习或等待恢复。")
		return
	if not _persist_g08_practice_loadout_id(&""):
		_show_message("练习偏好未能清除；存档保持原值。")
		return
	if _g08_practice_loadout_adapter != null and is_instance_valid(_g08_practice_loadout_adapter):
		if _g08_loadout_session_bound:
			_g08_practice_loadout_adapter.clear_loadout()
		_g08_practice_loadout_adapter.end_session()
	_g08_loadout_session_bound = false
	_g08_loadout_bound_player_id = 0
	_g08_loadout_bound_combat_id = 0
	_show_message("已清除保存的可选练习偏好；不会影响修为、装备或主线。")

func _refresh_practice_loadout_hud(player: PlayerEntity) -> void:
	if not is_instance_valid(_practice_loadout_panel):
		return
	var practice_active := _g08_practice_encounter != null \
		and is_instance_valid(_g08_practice_encounter) \
		and (_g08_practice_encounter.active or _g08_practice_encounter.is_host_recovery_pending())
	if practice_active:
		_practice_settings_expanded = false
	var player_can_configure := player != null and is_instance_valid(player) \
		and player.health_controller != null and player.health_controller.hp > 0
	var panel_visible := player_can_configure and _practice_zone_near(player) and not practice_active
	if not panel_visible:
		WORLD_HUD_COORDINATOR.refresh_practice_panel(_practice_hud_controls(), {"visible": false})
		return
	if _practice_selected_mode == "starter" and not campaign.has_flag("frm_basic_dummy_practice") and _practice_loadout_gate_open():
		_practice_selected_mode = "advanced"
	_ensure_g08_combat_adapter(player)
	var session_ready := _practice_selected_mode == "advanced" and _ensure_g08_practice_loadout_session(player)
	var saved_id := _saved_g08_practice_loadout_id()
	var saved_copy := str(G08_PRACTICE_LOADOUT_LABELS.get(String(saved_id), "未选择"))
	var rules := "基础：双人各 8 生命，无反击或顺序要求；不使用进阶配置。" if _practice_selected_mode == "starter" else "进阶：双人各 18 生命，需侧闪反击；练习偏好：%s。" % saved_copy
	var mode_states := {}
	for mode: String in _practice_mode_buttons:
		mode_states[mode] = {
			"visible": _practice_settings_expanded,
			"disabled": not campaign.has_flag("frm_basic_dummy_practice") if mode == "starter" else not _practice_loadout_gate_open(),
			"text": ("✓ " if mode == _practice_selected_mode else "") + ("基础对练" if mode == "starter" else "进阶对练"),
		}
	var can_edit := session_ready and (_g08_practice_encounter == null or not _g08_practice_encounter.active)
	var loadout_states := {}
	for id_variant: Variant in _practice_loadout_buttons.keys():
		var id := StringName(str(id_variant))
		var button := _practice_loadout_buttons[id_variant] as Button
		var result := _g08_practice_loadout_adapter.can_apply(id) if session_ready else null
		if session_ready and id == saved_id:
			result = _g08_practice_loadout_adapter.can_restore(id)
		loadout_states[str(id)] = {
			"disabled": not can_edit or result == null or not result.ok,
			"selected": id == saved_id,
			"base_copy": button.text.trim_prefix("✓ "),
		}
	WORLD_HUD_COORDINATOR.refresh_practice_panel(_practice_hud_controls(), {
		"visible": true,
		"status_copy": "%s %s 开始/重开；结束恢复进场资源，无主线奖励。" % [rules, _input_action_binding("interact")],
		"options_visible": _practice_settings_expanded and _practice_selected_mode == "advanced",
		"status_visible": _practice_settings_expanded,
		"settings_copy": "收起设置 −" if _practice_settings_expanded else "练习设置 +",
		"start_copy": "开始基础对练" if _practice_selected_mode == "starter" else "开始进阶对练",
		"mode_states": mode_states,
		"clear_disabled": not can_edit,
		"loadout_states": loadout_states,
	})
	_layout_practice_loadout_panel()

func _practice_hud_controls() -> Dictionary:
	return {
		"panel": _practice_loadout_panel,
		"options_row": _practice_loadout_options_row,
		"status_label": _practice_loadout_status_label,
		"settings_button": _practice_settings_button,
		"start_button": _practice_start_button,
		"mode_buttons": _practice_mode_buttons,
		"clear_button": _practice_clear_loadout_button,
		"loadout_buttons": _practice_loadout_buttons,
	}

func _panel_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	return style

func _label(copy: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = copy
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label

func _refresh_hud() -> void:
	if not is_instance_valid(objective_label):
		return
	_sync_g08_combat_progression()
	_position_world_feedback_panel()
	var objective_copy := _objective_display_copy()
	var player: PlayerEntity = Globals.get_player(1)
	var current_title := str(MAP_TITLES.get(map_id, map_id))
	if campaign.chapter_id.begins_with("u4_frm_gc_") and map_id == "u3_frm_map_caixia_gate_cliff":
		current_title = "七玄门夜探 · 落日峰路线"
	var hud_display := {
		"map_title_copy": "凡人修仙传 · 韩立　|　%s" % current_title,
		"objective_copy": objective_copy,
		"status_copy": _status_copy(),
		"landmarks": _landmark_data(),
		"player_available": player != null,
		"eye_sight_available": campaign.has_flag("frm_eye_sight_partial_success"),
		"eye_sight_active": is_instance_valid(_eye_sight_aura) and _eye_sight_aura.is_observing(),
		"eye_sight_binding": "V",
		"wind_art_available": campaign.has_flag("frm_wind_art_training_completed"),
		"wind_art_active": _wind_art_is_active(),
		"wind_art_binding": technique_key_label("wind_art"),
		"technique_actions_required": _technique_actions_required_for_current_task(),
		"technique_actions_expanded_by_user": _technique_actions_expanded_by_user,
		"technique_input_allowed": _technique_input_allowed(),
	}
	if player != null:
		hud_display["resource_copy"] = _resource_copy(player)
		hud_display["technique_copy"] = _technique_copy()
	var hud_result := WORLD_HUD_COORDINATOR.refresh_hud(_world_hud_controls(), hud_display)
	if bool(hud_result.get("layout_changed", false)):
		_layout_frm_hud_panels()
	var target := _nearest_target(true)
	if target.is_empty():
		target = _nearest_character_target()
	_update_interaction_focus_cue(target)
	_refresh_practice_loadout_hud(player)
	var target_id := str(target.get("id", ""))
	var target_copy := _target_display_label(target)
	var action_copy := _interaction_action_copy(target)
	var ui_copy := target_copy if _opening_target_is_ready(target_id) else ""
	var interaction_result := WORLD_HUD_COORDINATOR.refresh_interaction({
		"prompt_label": prompt_label,
		"prompt_panel": prompt_label.get_parent() as Control if is_instance_valid(prompt_label) else null,
		"controls_hint_label": controls_hint_label,
	}, {
		"target_id": target_id,
		"target_label": target_copy,
		"action_copy": action_copy,
		"fallback_prompt": _localized_world_copy("FRM_WORLD_INTERACTION_FALLBACK", "靠近地图标记，再按 %s 互动") % [_input_action_binding("interact")],
		"controls_copy": _world_controls_copy(),
		"player_ui_mounted": get_node_or_null("FRMPlayerRpgUi") != null,
		"interaction_copy": ui_copy,
		"interaction_action": action_copy if not ui_copy.is_empty() else "",
		"previous_target_id": current_target_id,
		"previous_interaction_copy": current_interaction_copy,
		"previous_interaction_action": current_interaction_action,
	})
	if bool(interaction_result.get("interaction_changed", false)):
		current_target_id = str(interaction_result.get("target_id", ""))
		current_interaction_copy = str(interaction_result.get("interaction_copy", ""))
		current_interaction_action = str(interaction_result.get("interaction_action", ""))
		interaction_changed.emit(current_interaction_copy, current_interaction_action)
	if bool(hud_result.get("objective_changed", false)):
		objective_changed.emit(objective_copy)

func _world_hud_controls() -> Dictionary:
	return {
		"objective_label": objective_label,
		"map_title_label": map_title_label,
		"status_label": status_label,
		"resource_label": _resource_label,
		"technique_status_label": _technique_status_label,
		"map_art": map_art,
		"eye_sight_button": _eye_sight_button,
		"wind_art_button": _wind_art_button,
		"technique_toggle_button": _technique_toggle_button,
		"technique_top_row": _technique_top_row,
		"technique_controls": _technique_controls,
		"controls_panel": _frm_controls_panel,
	}

func _technique_actions_required_for_current_task() -> bool:
	if _g08_practice_encounter != null and is_instance_valid(_g08_practice_encounter) \
		and _g08_practice_encounter.active:
		# Optional drills keep keyboard actions and the existing expander, but
		# must not force a tall card over the ranged opponent's head/HP.
		return false
	if map_id != "frm_map_shenshou_valley":
		return false
	if not campaign.has_flag("frm_wind_art_training_completed"):
		return false
	return not campaign.has_flag("frm_wind_art_used") \
		or not campaign.has_flag("frm_luo_yan_step_used") \
		or not campaign.has_flag("frm_fireball_close_contact_used")

func _toggle_technique_actions() -> void:
	if _technique_actions_required_for_current_task():
		return
	_technique_actions_expanded_by_user = not _technique_actions_expanded_by_user
	_refresh_hud()

func _objective_display_copy() -> String:
	var objective := _objective_copy()
	var route_header := _midgame_route_header(campaign.chapter_id)
	if route_header.is_empty():
		return objective
	return "%s\n%s" % [route_header, objective]

func _midgame_route_header(chapter_id: String) -> String:
	if chapter_id == "frm_seven_mystic_gate" and campaign.has_flag("frm_green_bottle_found"):
		return "中段主线 · 1/4 瓶中异象"
	match chapter_id:
		"u3_frm_gc_bottle_anomaly": return "中段主线 · 1/4 瓶中异象"
		"u3_frm_gc_four_year_return": return "中段主线 · 2/4 四年归来"
		"u3_frm_gc_hidden_preparation", "u3_frm_gc_mo_confrontation":
			return "中段主线 · 3/4 秘密与山谷特训"
		"u3_frm_gc_valley_physician": return "中段主线 · 4/4 医者职责与长老求诊"
	return ""

func _build_interaction_focus_cue() -> void:
	_interaction_focus_cue = Node2D.new()
	_interaction_focus_cue.name = "FRMInteractionFocusCue"
	_interaction_focus_cue.z_index = 12
	_interaction_focus_cue.visible = false
	add_child(_interaction_focus_cue)

	var ground_points := PackedVector2Array([
		Vector2(-18, 7), Vector2(-9, 3), Vector2(9, 3),
		Vector2(18, 7), Vector2(9, 11), Vector2(-9, 11),
	])
	var ground_shadow := Line2D.new()
	ground_shadow.name = "GroundShadow"
	ground_shadow.points = ground_points
	ground_shadow.closed = true
	ground_shadow.width = 5.0
	ground_shadow.default_color = Color(0.025, 0.035, 0.03, 0.94)
	_interaction_focus_cue.add_child(ground_shadow)
	var ground_glow := Line2D.new()
	ground_glow.name = "GroundGlow"
	ground_glow.points = ground_points
	ground_glow.closed = true
	ground_glow.width = 2.0
	ground_glow.default_color = Color(1.0, 0.78, 0.36, 0.96)
	_interaction_focus_cue.add_child(ground_glow)

	var pointer := Line2D.new()
	pointer.name = "Pointer"
	pointer.points = PackedVector2Array([Vector2(0, -18), Vector2(0, -8)])
	pointer.width = 2.0
	pointer.default_color = Color(1.0, 0.81, 0.42, 0.96)
	_interaction_focus_cue.add_child(pointer)
	var diamond_points := PackedVector2Array([
		Vector2(0, -34), Vector2(7, -27), Vector2(0, -20), Vector2(-7, -27),
	])
	var diamond_shadow := Line2D.new()
	diamond_shadow.name = "PointerDiamond"
	diamond_shadow.points = diamond_points
	diamond_shadow.closed = true
	diamond_shadow.width = 4.0
	diamond_shadow.default_color = Color(0.035, 0.045, 0.035, 0.96)
	_interaction_focus_cue.add_child(diamond_shadow)
	var diamond := Polygon2D.new()
	diamond.name = "PointerDiamondFill"
	diamond.polygon = diamond_points
	diamond.color = Color(1.0, 0.78, 0.36, 0.98)
	_interaction_focus_cue.add_child(diamond)

func _update_interaction_focus_cue(target: Dictionary) -> void:
	if not is_instance_valid(_interaction_focus_cue):
		return
	var target_id := str(target.get("id", ""))
	if target_id.is_empty() or is_dialogue_open():
		_interaction_focus_target_id = ""
		_interaction_focus_cue.visible = false
		_interaction_focus_cue.scale = Vector2.ONE
		return
	_interaction_focus_target_id = target_id
	_interaction_focus_cue.global_position = to_global(target.get("position", Vector2.ZERO))
	_interaction_focus_cue.visible = true

func _interaction_action_copy(target: Dictionary) -> String:
	if not target.is_empty() and not _target_is_ready(str(target.id)):
		return _localized_world_copy("FRM_WORLD_TALK_ACTION", "%s 对话") % [
			_input_action_binding("character_talk")
		]
	var actions := _localized_world_copy("FRM_WORLD_INTERACT_ACTION", "%s 互动") % [
		_input_action_binding("interact")
	]
	if not _character_dialogue_spec(target).is_empty():
		actions += " · " + (_localized_world_copy("FRM_WORLD_TALK_ACTION", "%s 对话") % [
			_input_action_binding("character_talk")
		])
	return actions

func _world_controls_copy() -> String:
	var movement := "/".join([
		_input_action_binding("move_up"),
		_input_action_binding("move_down"),
		_input_action_binding("move_left"),
		_input_action_binding("move_right")
	])
	var practice_breath_hint := ""
	if _g08_practice_mode == "advanced" and _g08_practice_encounter != null \
		and is_instance_valid(_g08_practice_encounter) and _g08_practice_encounter.active:
		practice_breath_hint = _localized_world_copy(
			"FRM_WORLD_PRACTICE_BREATH_HINT", " · %s 对练调息（耗灵力与体力）"
		) % [OS.get_keycode_string(KEY_H)]
	if campaign.has_flag("frm_eye_sight_partial_success"):
		practice_breath_hint += _localized_world_copy(
			"FRM_WORLD_EYE_SIGHT_HINT", " · V 天眼术（观察自身法力）"
		)
	var technique_keys := "/".join([
		technique_key_label("wind_art"),
		technique_key_label("luo_yan_step"),
		technique_key_label("fireball")
	])
	return _localized_world_copy(
		"FRM_WORLD_CONTROLS",
		"按住 %s 移动 · %s 快行 · %s 攻击 · %s 互动\n%s 对话 · %s 术法（解锁后）%s\n%s 行囊 · %s 暂停\n%s / %s 视角缩放"
	) % [
		movement,
		_input_action_binding("run"),
		_input_action_binding("attack"),
		_input_action_binding("interact"),
		_input_action_binding("character_talk"),
		technique_keys,
		practice_breath_hint,
		_input_action_binding("inventory"),
		_input_action_binding("ui_cancel"),
		_input_action_binding("map_zoom_out"),
		_input_action_binding("map_zoom_in")
	]

func _should_show_opening_movement_hint() -> bool:
	return map_id == "frm_map_rural_village" \
		and campaign.chapter_id == "frm_opening" \
		and not campaign.has_flag("frm_gathered_firewood") \
		and not campaign.has_flag("frm_gathered_red_berries")

func _opening_movement_hint_copy() -> String:
	var movement := "/".join([
		_input_action_binding("move_up").get_slice(" / ", 0),
		_input_action_binding("move_down").get_slice(" / ", 0),
		_input_action_binding("move_left").get_slice(" / ", 0),
		_input_action_binding("move_right").get_slice(" / ", 0)
	])
	var copy := _localized_world_copy("FRM_OPENING_MOVEMENT_HINT", "按住 %s 移动 · 跟随高亮标记 · 靠近后按 %s 互动")
	return copy % [movement, _input_action_binding("interact").get_slice(" / ", 0)]

func _show_opening_movement_hint() -> void:
	_show_message(_opening_movement_hint_copy())
	_opening_movement_hint_active = true
	message_time = 4.0
	_position_world_feedback_panel()

func _opening_movement_input_started() -> bool:
	for action_name in ["move_up", "move_down", "move_left", "move_right", "interact"]:
		if Input.is_action_just_pressed(action_name):
			return true
	return false

func _dismiss_opening_movement_hint() -> void:
	_opening_movement_hint_active = false
	message_time = 0.0
	if is_instance_valid(message_label):
		message_label.text = ""
	if is_instance_valid(_world_message_panel):
		_world_message_panel.hide()

func get_interaction_action_copy() -> String:
	return _interaction_action_copy({})

func _localized_world_copy(key: String, fallback: String) -> String:
	var translated := TranslationServer.translate(key)
	return fallback if translated == key else translated

func _input_action_binding(action_name: String) -> String:
	if not InputMap.has_action(action_name):
		return "未绑定"
	var labels: Array[String] = []
	for event: InputEvent in InputMap.action_get_events(action_name):
		var label := ""
		if event is InputEventKey:
			var key_event := event as InputEventKey
			var keycode := key_event.physical_keycode if key_event.physical_keycode != 0 else key_event.keycode
			if keycode != 0:
				label = OS.get_keycode_string(keycode)
				match label:
					"Escape": label = "Esc"
					"BracketLeft": label = "["
					"BracketRight": label = "]"
					"Up": label = "↑"
					"Down": label = "↓"
					"Left": label = "←"
					"Right": label = "→"
		elif event is InputEventMouseButton:
			label = event.as_text()
		elif event is InputEventJoypadButton:
			var button := event as InputEventJoypadButton
			match button.button_index:
				JOY_BUTTON_DPAD_UP: label = "方向键↑"
				JOY_BUTTON_DPAD_DOWN: label = "方向键↓"
				JOY_BUTTON_DPAD_LEFT: label = "方向键←"
				JOY_BUTTON_DPAD_RIGHT: label = "方向键→"
				JOY_BUTTON_A: label = "手柄下方键"
				JOY_BUTTON_B: label = "手柄右侧键"
				JOY_BUTTON_X: label = "手柄左侧键"
				JOY_BUTTON_Y: label = "手柄上方键"
				JOY_BUTTON_RIGHT_SHOULDER: label = "手柄右肩键"
				_: label = event.as_text()
		elif event is InputEventJoypadMotion:
			var motion := event as InputEventJoypadMotion
			match motion.axis:
				JOY_AXIS_LEFT_X: label = "左摇杆 ←" if motion.axis_value < 0.0 else "左摇杆 →"
				JOY_AXIS_LEFT_Y: label = "左摇杆 ↑" if motion.axis_value < 0.0 else "左摇杆 ↓"
				_: label = event.as_text()
		if not label.is_empty() and not labels.has(label):
			labels.append(label)
	return " / ".join(labels) if not labels.is_empty() else "未绑定"

func _position_world_feedback_panel() -> void:
	if not is_instance_valid(message_label):
		return
	var panel := _world_message_panel as Control if is_instance_valid(_world_message_panel) else message_label.get_parent() as Control
	if panel == null:
		return
	var viewport_size := get_viewport_rect().size
	if _opening_movement_hint_active:
		_position_opening_movement_hint_panel(panel, viewport_size)
		return
	var viewport_height := viewport_size.y
	var panel_width := minf(560.0, maxf(0.0, viewport_size.x - 16.0))
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	var strip_top := viewport_height - 62.0
	var interaction_panel := get_tree().root.find_child("InteractionPanel", true, false) as Control
	if interaction_panel != null and interaction_panel.visible:
		var strip_rect := interaction_panel.get_global_rect()
		if strip_rect.size.y > 0.0:
			strip_top = strip_rect.position.y
	var panel_bottom := strip_top - 8.0
	var panel_left := (viewport_size.x - panel_width) * 0.5
	var panel_height := _world_message_panel_height(panel_width)
	var panel_top := panel_bottom - panel_height
	var navigation_panel := get_tree().root.find_child("NavigationHint", true, false) as Control
	if navigation_panel != null and navigation_panel.visible:
		var navigation_rect := navigation_panel.get_global_rect()
		var centered_rect := Rect2(Vector2(panel_left, panel_top), Vector2(panel_width, panel_height))
		if centered_rect.intersects(navigation_rect):
			var side_margin := 8.0
			var left_width := maxf(0.0, navigation_rect.position.x - side_margin * 2.0)
			var right_left := navigation_rect.end.x + side_margin
			var right_width := maxf(0.0, viewport_size.x - right_left - side_margin)
			if maxf(left_width, right_width) >= 240.0:
				if left_width >= right_width:
					panel_left = side_margin
					panel_width = minf(panel_width, left_width)
				else:
					panel_left = right_left
					panel_width = minf(panel_width, right_width)
				panel_height = _world_message_panel_height(panel_width)
				panel_top = panel_bottom - panel_height
			else:
				var above_top := navigation_rect.position.y - panel_height - side_margin
				var top_safe := side_margin
				for hud_panel: Control in [_frm_status_panel, _frm_controls_panel]:
					if is_instance_valid(hud_panel):
						var hud_rect := hud_panel.get_global_rect()
						var above_rect := Rect2(Vector2(panel_left, above_top), Vector2(panel_width, panel_height))
						if above_rect.intersects(hud_rect):
							top_safe = maxf(top_safe, hud_rect.end.y + side_margin)
				if above_top >= top_safe:
					panel_top = above_top
				else:
					var below_top := navigation_rect.end.y + side_margin
					if below_top + panel_height <= panel_bottom:
						panel_top = below_top
					elif maxf(left_width, right_width) >= 160.0:
						if left_width >= right_width:
							panel_left = side_margin
							panel_width = minf(panel_width, left_width)
						else:
							panel_left = right_left
							panel_width = minf(panel_width, right_width)
						panel_height = _world_message_panel_height(panel_width)
						panel_top = panel_bottom - panel_height
	# Keep transient combat feedback away from the moving actor, including at
	# maximum text scale. Reuse the existing panel and its HUD exclusion zones.
	var feedback_player: PlayerEntity = Globals.get_player(1)
	if feedback_player != null and is_optional_practice_active():
		var actor_position: Vector2 = feedback_player.get_global_transform_with_canvas().origin
		var actor_rect := Rect2(actor_position - Vector2(28, 54), Vector2(56, 70))
		# Enemy HP/strike silhouettes are equally important during a drill. A
		# message that clears Han must not move onto the opponent instead.
		if is_instance_valid(_g08_practice_encounter):
			for opponent: G08PracticeEnemy in _g08_practice_encounter.enemies:
				if is_instance_valid(opponent) and opponent.is_visible_in_tree() and not opponent.defeated:
					var opponent_position: Vector2 = opponent.get_global_transform_with_canvas().origin
					actor_rect = actor_rect.merge(Rect2(opponent_position - Vector2(28, 54), Vector2(56, 70)))
		if Rect2(Vector2(panel_left, panel_top), Vector2(panel_width, panel_height)).intersects(actor_rect):
			for candidate_top: float in [actor_rect.position.y - panel_height - 8.0, actor_rect.end.y + 8.0]:
				var candidate := Rect2(Vector2(panel_left, candidate_top), Vector2(panel_width, panel_height))
				if candidate_top < 8.0 or candidate.end.y > panel_bottom:
					continue
				var obscures_hud := false
				for hud_panel: Control in [_frm_status_panel, _frm_controls_panel, navigation_panel]:
					if is_instance_valid(hud_panel) and hud_panel.visible and candidate.intersects(hud_panel.get_global_rect()):
						obscures_hud = true
				if not obscures_hud:
					panel_top = candidate_top
					break
			# At small viewports both vertical slots may be occupied by HUD.
			# Use free space beside the actor rather than expanding over them.
			if Rect2(Vector2(panel_left, panel_top), Vector2(panel_width, panel_height)).intersects(actor_rect):
				var free_left := actor_rect.position.x - 16.0
				var free_right := viewport_size.x - actor_rect.end.x - 16.0
				var side_width := minf(panel_width, maxf(free_left, free_right))
				if side_width >= 160.0:
					var side_left := 8.0 if free_left >= free_right else actor_rect.end.x + 8.0
					var side_height := _world_message_panel_height(side_width)
					var side_rect := Rect2(Vector2(side_left, panel_bottom - side_height), Vector2(side_width, side_height))
					var side_obscures_hud := false
					for hud_panel: Control in [_frm_status_panel, _frm_controls_panel, navigation_panel]:
						if is_instance_valid(hud_panel) and hud_panel.visible and side_rect.intersects(hud_panel.get_global_rect()):
							side_obscures_hud = true
					if not side_obscures_hud:
						panel_left = side_left
						panel_width = side_width
						panel_height = side_height
						panel_top = side_rect.position.y
	panel.anchor_left = 0.0
	panel.anchor_top = 1.0
	panel.anchor_right = 0.0
	panel.anchor_bottom = 1.0
	panel.offset_left = panel_left
	panel.offset_right = panel_left + panel_width
	panel.custom_minimum_size.y = panel_height
	panel.offset_bottom = panel_top + panel_height - viewport_height
	panel.offset_top = panel_top - viewport_height


func _position_opening_movement_hint_panel(panel: Control, viewport_size: Vector2) -> void:
	var margin := 8.0
	var panel_width := minf(480.0, maxf(0.0, viewport_size.x - margin * 2.0))
	var panel_height := maxf(36.0, float(message_label.get_theme_font_size("font_size") * 2 + 14))
	var panel_left := (viewport_size.x - panel_width) * 0.5
	var safe_top := margin
	for hud_panel: Control in [_frm_status_panel, _frm_controls_panel]:
		if is_instance_valid(hud_panel) and hud_panel.visible:
			safe_top = maxf(safe_top, hud_panel.get_global_rect().end.y + margin)
	var panel_top := safe_top
	var interaction_panel := get_tree().root.find_child("InteractionPanel", true, false) as Control
	var safe_bottom := viewport_size.y - margin
	if interaction_panel != null and interaction_panel.visible:
		var interaction_rect := interaction_panel.get_global_rect()
		if interaction_rect.size.y > 0.0:
			safe_bottom = interaction_rect.position.y - margin
	var navigation_panel := get_tree().root.find_child("NavigationHint", true, false) as Control
	if navigation_panel != null and navigation_panel.visible:
		var navigation_rect := navigation_panel.get_global_rect()
		var proposed_rect := Rect2(Vector2(panel_left, panel_top), Vector2(panel_width, panel_height))
		if proposed_rect.intersects(navigation_rect):
			var below_navigation := navigation_rect.end.y + margin
			if below_navigation + panel_height <= safe_bottom:
				panel_top = below_navigation
			else:
				var left_width := navigation_rect.position.x - margin * 2.0
				var right_left := navigation_rect.end.x + margin
				var right_width := viewport_size.x - right_left - margin
				if maxf(left_width, right_width) >= 300.0:
					if left_width >= right_width:
						panel_left = margin
						panel_width = minf(panel_width, left_width)
					else:
						panel_left = right_left
						panel_width = minf(panel_width, right_width)
				else:
					panel_top = maxf(margin, safe_bottom - panel_height)
	panel.anchor_left = 0.0
	panel.anchor_top = 0.0
	panel.anchor_right = 0.0
	panel.anchor_bottom = 0.0
	panel.offset_left = panel_left
	panel.offset_right = panel_left + panel_width
	panel.custom_minimum_size.y = panel_height
	panel.offset_top = panel_top
	panel.offset_bottom = panel_top + panel_height


func _world_message_panel_height(panel_width: float) -> float:
	if _opening_movement_hint_active:
		return maxf(36.0, float(message_label.get_theme_font_size("font_size") * 2 + 14))
	var font_size := message_label.get_theme_font_size("font_size")
	var chars_per_line := maxi(1, floori((panel_width - 24.0) / float(font_size)))
	var estimated_lines := mini(3, maxi(1, ceili(float(message_label.text.length()) / float(chars_per_line))))
	return clampf(float(estimated_lines * (font_size + 4) + 14), 40.0, maxf(60.0, float(3 * (font_size + 4) + 14)))

func _objective_target_id() -> String:
	var target_id := ""
	if map_id == "frm_map_shenshou_valley" \
		and campaign.chapter_id == "frm_seven_mystic_gate" \
		and campaign.has_flag("frm_green_bottle_found"):
		target_id = _bottle_continuation_target_id()
		return target_id if not _target_by_id(target_id).is_empty() else ""
	if map_id == "frm_map_qingniu_town" and campaign.chapter_id == "u4_frm_gc_return_home":
		if campaign.has_flag("frm_return_home_completed") or not _route_is_open("u4_return_to_village"):
			return ""
		return "u4_return_to_village" if not _target_by_id("u4_return_to_village").is_empty() else ""
	if campaign.chapter_id.begins_with("u4_frm_gc_"):
		match map_id:
			"u3_frm_map_li_chang_courtyard":
				target_id = "leave_courtyard_after_treatment" if campaign.has_flag("frm_li_chang_treatment_completed") else "begin_elder_triage"
			"frm_map_shenshou_valley":
				if not campaign.has_flag("frm_wind_art_training_completed"):
					target_id = "u4_wind_training"
				elif not campaign.has_flag("frm_wind_art_used"):
					target_id = "u4_wind_art"
				elif not campaign.has_flag("frm_luo_yan_step_used"):
					target_id = "u4_luo_yan_step"
				elif not campaign.has_flag("frm_fireball_close_contact_used"):
					target_id = "u4_fireball"
				else:
					target_id = "caixia_night_scout"
			"u3_frm_map_caixia_gate_cliff":
				if campaign.has_flag("frm_return_home_completed"):
					return ""
				target_id = "leave_seven_xuan" if campaign.has_flag("frm_caixia_raid_completed") else "u4_begin_caixia_raid"
			"frm_map_rural_village":
				if campaign.has_flag("frm_return_home_completed"):
					return ""
				target_id = "frm_return_home"
		if not target_id.is_empty():
			return target_id if not _target_by_id(target_id).is_empty() else ""

	if map_id == "frm_map_shenshou_valley":
		match campaign.chapter_id:
			"u3_frm_gc_bottle_anomaly": target_id = _bottle_continuation_target_id()
			"u3_frm_gc_four_year_return":
				if not campaign.has_flag("frm_four_years_later"):
					target_id = "four_year_passage"
				elif not campaign.has_flag("frm_li_threat_survived"):
					target_id = "four_year_return"
				elif not campaign.has_flag("frm_rabbit_test_failed"):
					target_id = "rabbit_liquid_test"
				elif not campaign.has_flag("frm_herbs_matured"):
					target_id = "mature_herbs"
				elif not campaign.has_flag("frm_bottle_cycle_confirmed"):
					target_id = "confirm_bottle_cycle"
				elif not campaign.has_flag("frm_fourth_layer_reached"):
					target_id = "reach_fourth_layer"
				else:
					target_id = "mo_confession"
			"u3_frm_gc_hidden_preparation":
				if not campaign.has_flag("frm_corpse_insect_threat"):
					target_id = "accept_corpse_insect"
				elif not campaign.has_flag("frm_antidote_test_failed"):
					target_id = "test_claimed_antidote"
				else:
					target_id = "hidden_pool"
			"u3_frm_gc_valley_physician":
				if not campaign.has_flag("frm_last_two_layers_found"):
					target_id = "find_last_two_layers"
				elif not campaign.has_flag("frm_other_intro_spells_unlearned"):
					if not campaign.has_flag("frm_fireball_partial_success"):
						target_id = "practice_fireball"
					elif not campaign.has_flag("frm_eye_sight_partial_success"):
						target_id = "practice_eye_sight"
					else:
						target_id = "attempt_other_spells"
				elif not campaign.has_flag("frm_medical_duties_taken"):
					target_id = "take_medical_duties"
				elif not campaign.has_flag("frm_private_valley_granted"):
					target_id = "secure_private_valley"
				elif not campaign.has_flag("frm_maid_offer_refused"):
					target_id = "decline_maid_offer"
				elif not campaign.has_flag("frm_valley_bell_rule_set"):
					target_id = "valley_bell_rule"
				elif not campaign.has_flag("frm_poisoned_elder_call_received"):
					target_id = "answer_poisoned_elder_bell"
				else:
					target_id = "return_after_six_months"
		if not target_id.is_empty():
			return target_id if not _target_by_id(target_id).is_empty() else ""

	match map_id:
		"frm_map_rural_village":
			if not campaign.has_flag("frm_gathered_firewood"):
				target_id = "gather_firewood"
			elif not campaign.has_flag("frm_gathered_red_berries"):
				target_id = "pick_red_berries"
			elif not campaign.has_flag("frm_spoke_with_family"):
				target_id = "speak_family"
			elif not campaign.has_flag("frm_third_uncle_visit"):
				target_id = "third_uncle"
			else:
				target_id = "leave_village"
		"frm_map_qingniu_town":
			if not campaign.has_flag("frm_qingniu_rest"):
				target_id = "third_uncle_town"
			elif not campaign.has_flag("frm_wang_hufa_escort"):
				target_id = "wang_hufa"
			else:
				target_id = "escort_to_trial"
		"frm_map_caixia_intake_route":
			if not campaign.has_flag("frm_gate_briefing"):
				target_id = "gate_briefing"
			elif not campaign.has_flag("frm_bamboo_slope"):
				target_id = "bamboo_slope"
			elif not campaign.has_flag("frm_rock_face"):
				target_id = "rock_face"
			elif not campaign.has_flag("frm_rope_climb"):
				target_id = "rope_climb"
			elif not campaign.has_flag("frm_record_disciple"):
				target_id = "noon_cutoff"
			else:
				target_id = "move_to_shenshou_valley"
		"frm_map_shenshou_valley":
			if not campaign.has_flag("frm_zhang_tie_meal"):
				target_id = "zhang_tie_meal"
			elif not campaign.has_flag("frm_mo_medicine_instruction"):
				target_id = "mo_intro"
			elif not campaign.has_flag("frm_gathered_herbs"):
				target_id = "herbs"
			elif not campaign.has_flag("frm_medicine_studied"):
				target_id = "medicine_study"
			elif not campaign.has_flag("frm_basic_dummy_practice"):
				target_id = "dummy_practice"
			elif not campaign.has_flag("frm_formula_instruction"):
				target_id = "formula_instruction"
			elif not campaign.has_flag("frm_formula_exam_passed"):
				target_id = "formula_exam" if campaign.formula_sessions >= 4 else "formula_session"
			elif not campaign.has_flag("frm_first_layer_passed"):
				target_id = "first_layer"
			else:
				target_id = "visit_red_water_peak"
		"frm_map_red_water_peak":
			if not campaign.has_flag("frm_mo_refused_weapon_lessons"):
				target_id = "ask_weapon_lessons"
			elif not campaign.has_flag("frm_zhang_tie_observed_bout"):
				target_id = "watch_zhang_tie"
			elif not campaign.has_flag("frm_green_bottle_found"):
				target_id = "green_bottle"
			else:
				target_id = "return_to_shenshou_valley"
		"u3_frm_map_caixia_gate_cliff":
			if not campaign.has_flag("frm_spectated_wang_bout"):
				target_id = "watch_wang_bout"
			elif not campaign.has_flag("frm_spectated_li_bout"):
				target_id = "watch_li_bout"
			elif not campaign.has_flag("frm_li_stream_found"):
				target_id = "find_li_at_stream"
			elif not campaign.has_flag("frm_li_medical_aid"):
				target_id = "treat_li_at_stream"
			else:
				target_id = "accept_li_threat" if not campaign.has_flag("frm_li_threat_survived") else "leave_gate_cliff"
		"u3_frm_map_hidden_pool":
			if not campaign.has_flag("frm_li_practice_unlocked"):
				target_id = "spar_li_feiyu"
			elif not campaign.has_flag("frm_fifth_layer_reached"):
				target_id = "practice_li_months"
			elif not campaign.has_flag("frm_manuals_studied"):
				target_id = "study_li_manuals"
			elif not campaign.has_flag("frm_spies_reported_to_li"):
				target_id = "tell_li_about_spies"
			else:
				target_id = "enter_hidden_ravine"
		"u3_frm_map_hidden_ravine":
			target_id = "return_to_mo" if campaign.has_flag("frm_luo_yan_step_practiced") else "practice_luo_yan_step"
		"u3_frm_map_mo_ritual_room":
			if not campaign.has_flag("frm_mo_dead"):
				match int(campaign.get("mo_encounter_phase")):
					0: target_id = "mo_pulse_check"
					1: target_id = "mo_smoke_counter"
					2: target_id = "mo_silver_hands"
					3: target_id = "mo_concealed_spike"
					4: target_id = "iron_slave_capture"
					5: target_id = "mo_bind_talisman"
					_: target_id = "mo_failed_transfer"
			elif not campaign.has_flag("frm_yu_dead"):
				match int(campaign.get("mo_encounter_phase")):
					7: target_id = "yu_testimony"
					8: target_id = "yu_poison_attack"
					_: target_id = "yu_daylight"
			elif not campaign.has_flag("frm_ritual_room_destroyed"):
				target_id = "read_mo_letter" if not campaign.has_flag("frm_mo_letter_read") else "bind_iron_slave" if not campaign.has_flag("frm_iron_slave_bound") else "destroy_ritual_room"
			else:
				target_id = "return_after_six_months"
		"u3_frm_map_li_chang_courtyard":
			target_id = "begin_elder_triage" if campaign.has_flag("frm_li_girl_observed") else "observe_li_and_girl"
	if target_id.is_empty():
		return ""
	return target_id if not _target_by_id(target_id).is_empty() else ""

func _bottle_continuation_target_id() -> String:
	if not campaign.has_flag("frm_bottle_sealed_examined"):
		return "bottle_sealed_exam"
	if not _host_story_event_committed("frm_event_mysterious_bottle_sealed", "frm.story.mysterious_bottle.sealed_observed"):
		return "bottle_sealed_exam"
	if not campaign.has_flag("frm_bottle_green_drop_seen"):
		return "bottle_night"
	if not _host_story_event_committed("frm_event_mysterious_bottle_green_liquid", "frm.story.mysterious_bottle.green_drop_observed"):
		return "bottle_night"
	return "four_year_passage"

func _objective_copy() -> String:
	if map_id == "frm_map_caixia_intake_route" and campaign.chapter_id.begins_with("u4_frm_gc_"):
		return "回访 · 入门试路已完成，可沿山路返回神手谷。"
	if map_id == "frm_map_shenshou_valley" \
		and campaign.chapter_id == "frm_seven_mystic_gate" \
		and campaign.has_flag("frm_green_bottle_found"):
		return _bottle_continuation_objective_copy()
	if campaign.chapter_id.begins_with("u4_frm_gc_"):
		match map_id:
			"u3_frm_map_li_chang_courtyard":
				if not campaign.has_flag("frm_li_chang_treatment_completed"):
					return "主线 · 查看诊疗手札，按步骤协助救治李长老。"
				return "主线 · 返回神手谷，继续修炼。"
			"frm_map_shenshou_valley":
				if not campaign.has_flag("frm_wind_art_training_completed"):
					return "主线 · 前往右上方标记，开始术法训练。"
				if not campaign.has_flag("frm_wind_art_used"):
					return "修炼 · 按 W 或点御风诀：持续消耗灵力换取行进速度。"
				if not campaign.has_flag("frm_luo_yan_step_used"):
					return "修炼 · 按 R 或点罗烟步：消耗体力并避开碰撞完成短距腾挪。"
				if not campaign.has_flag("frm_fireball_close_contact_used"):
					return "修炼 · 靠近草人后按 F 或点火弹；远距离目标不会命中。"
				if _host_story_event_committed(CAIXIA_RAID_EVENT, CAIXIA_RAID_STORY_FLAG):
					if campaign.has_flag("frm_return_home_completed"):
						return "篇章完成 · 返乡与离别记述已保存；可经七玄门山路返回韩家村。"
					return "主线 · 夜间侦察已完成；返回七玄门山路继续返乡。"
				return "主线 · 三项术法练习完成，使用右下方山路前往夜间侦察。可选双人练习可配置临时负载，不发奖励。"
			"u3_frm_map_caixia_gate_cliff":
				if campaign.has_flag("frm_return_home_completed"):
					return "篇章完成 · 返乡与离别记述已保存；可沿山路回村，或返回神手谷。"
				if not campaign.has_flag("frm_caixia_raid_completed"):
					return "主线 · 查看落日峰附近的夜间动静。"
				return "主线 · 按右下方路线离开七玄门，带着药物与书信返乡。"
			"frm_map_qingniu_town":
				if not campaign.has_flag("frm_return_home_completed"):
					return "主线 · 返回韩家村，查看家书与离别记述。"
				return "篇章完成 · 七玄门阶段的离别与返乡记录已保存，可只读回看。"
			"frm_map_rural_village":
				if not campaign.has_flag("frm_return_home_completed"):
					return "主线 · 返乡后查看家书，回顾这段经历。"
				return "篇章完成 · 七玄门阶段的离别与返乡记录已保存，可只读回看。"
	if map_id == "frm_map_shenshou_valley" and campaign.chapter_id in [
		"u3_frm_gc_bottle_anomaly", "u3_frm_gc_four_year_return",
		"u3_frm_gc_hidden_preparation", "u3_frm_gc_valley_physician"
	]:
		if campaign.chapter_id == "u3_frm_gc_bottle_anomaly":
			return _bottle_continuation_objective_copy()
		if campaign.chapter_id == "u3_frm_gc_four_year_return":
			if not campaign.has_flag("frm_four_years_later"):
				return "主线 · 沿山路继续前行。"
			if not campaign.has_flag("frm_li_threat_survived"):
				return "主线 · 旁观比试，救治溪边厉飞雨；韩立不参赛也不还手。"
			if not campaign.has_flag("frm_rabbit_test_failed"):
				return "主线 · 受控观察两只试验兔；不是狩猎，不产生战斗掉落或 XP。"
			if not campaign.has_flag("frm_herbs_matured"):
				return "主线 · 观察瓶液对药草的影响；没有可收获物品或 XP 奖励。"
			if not campaign.has_flag("frm_bottle_cycle_confirmed"):
				return "主线 · 等待并确认瓶液周期；不会刷新资源。"
			if not campaign.has_flag("frm_fourth_layer_reached"):
				return "主线 · 记录韩立达到第四层；已完成的观察不会重复结算。"
			return "主线 · 墨大夫返回后说明要求；韩立尚不知道夺舍计划。"
		if campaign.chapter_id == "u3_frm_gc_hidden_preparation":
			if not campaign.has_flag("frm_corpse_insect_threat"):
				return "主线 · 先听墨大夫以虫丸相胁的期限安排，再谨慎检验所称解药。"
			if not campaign.has_flag("frm_antidote_test_failed"):
				return "主线 · 期限安排已听过；谨慎检验墨大夫所称的解药。"
			return "主线 · 前往隐秘山泉受教，随后完成数月训练与荆棘沟特训。"
		if not campaign.has_flag("frm_last_two_layers_found"):
			return "主线 · 保持第六层，检查新发现的第七、八层口诀；不提前突破。"
		if not campaign.has_flag("frm_other_intro_spells_unlearned"):
			return "主线 · 练习火弹术与天眼术，并记录其余三种法术仍未入门。"
		if not campaign.has_flag("frm_valley_bell_rule_set"):
			return "主线 · 建立医者与独居安排，并按谷口铜钟规则会见访客。"
		if not campaign.has_flag("frm_poisoned_elder_call_received"):
			return "主线 · 应谷口钟声前往救治中毒的李长老。"
		return "主线 · 六个月后回到神手谷；保持第六层，建立医者与独居安排。"
	match map_id:
		"frm_map_rural_village":
			if not campaign.has_flag("frm_gathered_firewood") or not campaign.has_flag("frm_gathered_red_berries"):
				return "主线 · 采集柴捆与红果，带回家。"
			if not campaign.has_flag("frm_spoke_with_family"):
				return "主线 · 回家与家人说话，再等三叔来访。"
			if not campaign.has_flag("frm_third_uncle_visit"):
				return "主线 · 和三叔会合，准备去青牛镇。"
			return "主线 · 随三叔离开山边小村。"
		"frm_map_qingniu_town":
			return "主线 · 在客店安顿，随后与王护法会合。" if not campaign.has_flag("frm_wang_hufa_escort") else "主线 · 随王护法前往七玄门。"
		"frm_map_caixia_intake_route":
			if not campaign.has_flag("frm_record_disciple"):
				return "主线 · 听说明，按竹坡 → 岩壁 → 绳索路线探索。"
			return "主线 · 韩立与张铁被留下作记名弟子，前往神手谷。"
		"frm_map_shenshou_valley":
			if not campaign.has_flag("frm_zhang_tie_meal"):
				return "主线 · 与张铁会合，再向墨大夫学习采药。"
			if not campaign.has_flag("frm_gathered_herbs"):
				return "主线 · 听墨大夫讲解，采集未命名药草。"
			if not campaign.has_flag("frm_medicine_studied"):
				return "主线 · 把药草带回给墨大夫检查（按 %s）；再去草人处练习。" % _input_action_binding("interact")
			if not campaign.has_flag("frm_basic_dummy_practice"):
				return "主线 · 在草人处练习基本动作。"
			if not campaign.has_flag("frm_formula_instruction"):
				return "主线 · 一个月后墨大夫开始传授未命名口诀。"
			if not campaign.has_flag("frm_formula_exam_passed"):
				return "主线 · 练习口诀，之后参加一次考校。进度 %d/4。" % campaign.formula_sessions
			if not campaign.has_flag("frm_first_layer_passed"):
				return "主线 · 正式拜师后，继续学医并通过第一层。"
			return "主线 · 前往赤水峰看望张铁，随后沿山径返回。"
		"frm_map_red_water_peak":
			return "主线 · 墨大夫不许韩立练兵器；查看落叶下的硬物。" if not campaign.has_flag("frm_green_bottle_found") else "章节完成 · 绿色小瓶已入包；可返回神手谷并保存。"
		"u3_frm_map_caixia_gate_cliff":
			if not campaign.has_flag("frm_spectated_wang_bout"):
				return "主线 · 观察王大胖的徒手比试；韩立只旁观。"
			if not campaign.has_flag("frm_spectated_li_bout"):
				return "主线 · 继续旁观厉飞雨与赵子陵的比试；韩立不参赛。"
			if not campaign.has_flag("frm_li_medical_aid"):
				return "主线 · 在溪边发现并救治病发的厉飞雨。"
			if campaign.has_flag("frm_li_threat_survived"):
				return "主线 · 溪边救治与刀锋威胁已结束；沿左下方山路返回神手谷。"
			return "主线 · 厉飞雨以刀威胁韩立；应对后沿山路返回神手谷。"
		"u3_frm_map_hidden_pool":
			if not campaign.has_flag("frm_li_practice_unlocked"):
				return "在山泉边与厉飞雨复练几招。"
			if not campaign.has_flag("frm_fifth_layer_reached"):
				return "继续受教练习，尝试突破长春功第五层。"
			if not campaign.has_flag("frm_manuals_studied"):
				return "归还并研读厉飞雨借来的武功手册。"
			if not campaign.has_flag("frm_spies_reported_to_li"):
				return "向厉飞雨报告听到的可疑谈话。"
			return "按约定进入隐蔽沟底，继续练习步法。"
		"u3_frm_map_hidden_ravine":
			return "沿沟底步道练习步法。" if not campaign.has_flag("frm_luo_yan_step_practiced") else "按约定返回墨大夫处。"
		"u3_frm_map_mo_ritual_room":
			var ritual_target := _target_by_id(_objective_target_id())
			return "主线 · %s。" % str(ritual_target.get("label", "按现场情况继续应对"))
		"u3_frm_map_li_chang_courtyard":
			if not campaign.has_flag("frm_li_girl_observed"):
				return "主线 · 抵达李长老住处，观察庭院里的情形。"
			return "主线 · 查看诊疗手札，开始检查李长老的病情。"
	return "沿山路继续探索。"

func _bottle_continuation_objective_copy() -> String:
	if not campaign.has_flag("frm_bottle_sealed_examined"):
		return "主线 · 返回神手谷，检查并收起小瓶。"
	if not _host_story_event_committed("frm_event_mysterious_bottle_sealed", "frm.story.mysterious_bottle.sealed_observed"):
		return "主线 · 看完小瓶的故事演出，再开始夜间观察。"
	if not campaign.has_flag("frm_bottle_green_drop_seen"):
		var objective := "主线 · 夜间观察小瓶，当前进度 %d/8；不要收获或推断液体用途。" % int(campaign.get("bottle_nights_observed"))
		var discovery_label := _next_unresolved_exploration_label()
		if int(campaign.get("bottle_nights_observed")) > 0 and not discovery_label.is_empty():
			objective += "\n间隙探索 · 可记录%s，再继续夜间观察；不改变主线进度。" % discovery_label
		return objective
	if not _host_story_event_committed("frm_event_mysterious_bottle_green_liquid", "frm.story.mysterious_bottle.green_drop_observed"):
		return "主线 · 看完小瓶的故事演出，再沿山路继续前行。"
	return "主线 · 沿山路前往弟子聚集处。"


func _next_unresolved_exploration_label() -> String:
	for target: Dictionary in targets:
		if not str(target.get("id", "")).begins_with("ga_discovery_"):
			continue
		var label := str(target.get("label", ""))
		if label.begins_with("探寻："):
			return label.trim_prefix("探寻：")
	return ""

func _status_copy() -> String:
	var player: PlayerEntity = Globals.get_player(1)
	var life := "韩立生命：%d/%d" % [player.health_controller.hp, player.health_controller.max_hp] if player != null and player.health_controller != null else "韩立生命：暂不可用"
	var player_data: DataPlayer = DataManager.get_player_data(1) as DataPlayer
	var xp := player_data.experience if player_data != null else 0
	var chapter_copy := "开篇" if campaign.chapter_id == "frm_opening" else "七玄门"
	if campaign.chapter_id.begins_with("u3_frm_gc_"):
		chapter_copy = "凡人故事续篇"
	if campaign.chapter_id.begins_with("u4_frm_gc_"):
		chapter_copy = "七玄门篇"
	var age_min := _campaign_int_property("protagonist_age_min", 0)
	var age_max := _campaign_int_property("protagonist_age_max", 0)
	var age_copy := ""
	if age_min > 0:
		age_copy = "年龄 %d" % age_min if age_min == age_max else "年龄 %d–%d" % [age_min, age_max]
	var layer := _campaign_int_property("changchun_gong_layer", 0)
	var layer_label := "长春功" if campaign.has_flag("frm_mo_confession_heard") else "未命名口诀"
	var layer_copy := "%s第%d层" % [layer_label, layer] if layer > 0 else "口诀层数未确定"
	var gear_copy := "草人演练装备（适配）" if player != null and player.weapon != null else "未持武器"
	var timeline_copy := layer_copy
	if not age_copy.is_empty():
		timeline_copy = "%s · %s" % [age_copy, layer_copy]
	var practice_id := _saved_g08_practice_loadout_id()
	var practice_copy := "无"
	match String(practice_id):
		"impact_drill": practice_copy = "冲击"
		"fireball_breath": practice_copy = "火弹"
		"step_conditioning": practice_copy = "步法"
	return "%s  ·  %s  ·  %s  ·  经验 %d  ·  %s  ·  练习 %s" % [chapter_copy, life, timeline_copy, xp, gear_copy, practice_copy]

func _resource_copy(player: PlayerEntity) -> String:
	var health := player.health_controller
	var hp_copy := "生命 %d/%d" % [health.hp, health.max_hp] if health != null else "生命 --"
	return "%s\n灵力 %.0f/%.0f · 体力 %.0f/%.0f" % [hp_copy, player.mana, player.max_mana, player.stamina, player.max_stamina]

func _technique_copy() -> String:
	var wind_copy := "御风诀待命"
	if _wind_art_runtime.wind_art_active:
		wind_copy = "御风诀运转 %.1f 秒" % _wind_art_session_active_seconds
	elif _g08_combat_adapter != null and is_instance_valid(_g08_combat_adapter) and _g08_combat_adapter.wind_art.wind_art_active:
		wind_copy = "练习御风持续耗灵力"
	return wind_copy

func _wind_art_is_active() -> bool:
	return _wind_art_runtime.wind_art_active \
		or (_g08_combat_adapter != null and is_instance_valid(_g08_combat_adapter) and _g08_combat_adapter.wind_art.wind_art_active)

func _campaign_int_property(property_name: String, fallback: int) -> int:
	for property_info: Dictionary in campaign.get_property_list():
		if str(property_info.get("name", "")) == property_name:
			return int(campaign.get(property_name))
	return fallback

func _show_message(copy: String) -> void:
	_opening_movement_hint_active = false
	if is_instance_valid(message_label):
		message_label.text = copy
		message_time = 0.0 if copy.strip_edges().is_empty() else (3.2 if _g08_practice_encounter != null and is_instance_valid(_g08_practice_encounter) and _g08_practice_encounter.active else 8.0)
		if is_instance_valid(_world_message_panel):
			_world_message_panel.visible = message_time > 0.0
		if message_time > 0.0:
			_position_world_feedback_panel()

func _save_progress() -> void:
	var result: Error = DataManager.save_game()
	_show_message("进度已写入原生存档。" if result == OK else "保存失败（%s）；仍留在当前地图。" % error_string(result))

func _save_and_leave() -> void:
	var result: Error = DataManager.save_game()
	if result != OK:
		_show_message("保存失败（%s）；仍留在当前地图。" % error_string(result))
		return
	SceneManager.swap_scenes(TITLE_SCREEN, get_tree().root, self, Const.TRANSITION.FADE_TO_BLACK)
