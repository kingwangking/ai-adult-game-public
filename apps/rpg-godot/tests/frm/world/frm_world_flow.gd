extends Node
## Full lane-A flow through the existing RPG player, Transfer, Host-gated routes,
## inventory, HealthController, and native SaveFileManager continuation.

const InteractionScript = preload("res://scripts/characters/frm_character_interaction.gd")
const PeakScreeDrillScript = preload("res://scripts/frm/frm_peak_scree_drill.gd")
const INVENTORY_INPUT_IDLE_FRAME_LIMIT := 4

var passed := 0
var failed: Array[String] = []
var departure_events: Array[Dictionary] = []
var admission_events: Array[Dictionary] = []
var _agent_off_mode := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_agent_off_mode = OS.get_cmdline_user_args().has("agent_off")
	call_deferred("_run")

func _run() -> void:
	TranslationServer.set_locale("en")
	SaveFileManager.test_save_file_path = "user://frm-world-flow-test.tres"
	var save_path := SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	DataManager.reset_file_data()
	DataManager.get_file_data().game_data = DataGame.new()

	_test_campaign_data_validation()
	var level := await _load_level("res://scenes/levels/frm_han_village.tscn")
	if level == null:
		_finish()
		return
	var player: PlayerEntity = Globals.get_player(1)
	check("New Game opens in authored Han village map with a real player", player != null and level.map_id == "frm_map_rural_village")
	if player == null:
		_finish()
		return
	await _check_world_hud_layout(level, player, "gather_firewood", "韩家村")
	var opening_hint := level.message_label.text
	check("world HUD receives the existing Settings accessibility callback", level.is_in_group("player_rpg_ui"))
	level.apply_accessibility_preferences(1.0, false)
	var base_objective_size: int = level.objective_label.get_theme_font_size("font_size")
	var base_message_size: int = level.message_label.get_theme_font_size("font_size")
	var base_prompt_color: Color = level.prompt_label.get_theme_color("font_color")
	var prompt_panel := level.prompt_label.get_parent() as PanelContainer
	var base_prompt_style: StyleBox = prompt_panel.get_theme_stylebox("panel")
	level.apply_accessibility_preferences(1.4, false)
	level.apply_accessibility_preferences(1.4, false)
	await _wait_frames(3)
	check("world objective and feedback scale from their original sizes without compounding",
		level.objective_label.get_theme_font_size("font_size") == roundi(base_objective_size * 1.4)
		and level.message_label.get_theme_font_size("font_size") == roundi(base_message_size * 1.4))
	check("140 percent resource HUD stays within the logical viewport",
		level._frm_controls_panel.get_global_rect().end.x <= level.get_viewport_rect().size.x
		and level._frm_controls_panel.position.x >= 0)
	var original_prompt: String = level.prompt_label.text
	level.set_process(false)
	level.prompt_label.text = "以铜铃与血驯服铁奴，并识出张铁，承受厉飞雨的刀锋威胁，不还手 · E 互动"
	await _wait_frames(3)
	print("FRM_WORLD_LONG_PROMPT rect=%s label=%s lines=%d text=%s" % [prompt_panel.get_global_rect(), level.prompt_label.size, level.prompt_label.get_line_count(), level.prompt_label.text])
	check("140 percent long world prompt wraps inside its original native panel",
		level.prompt_label.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART
		and level.prompt_label.size.x <= prompt_panel.size.x
		and level.prompt_label.get_line_count() > 1
		and prompt_panel.get_global_rect().end.x <= level.get_viewport_rect().size.x)
	level.prompt_label.text = original_prompt
	level.set_process(true)
	level.apply_accessibility_preferences(1.4, true)
	var contrast_prompt: StyleBox = prompt_panel.get_theme_stylebox("panel")
	check("high contrast world prompt uses a dark native panel and readable text",
		contrast_prompt is StyleBoxFlat and contrast_prompt.border_width_left == 3
		and contrast_prompt.bg_color.get_luminance() < 0.1
		and level.prompt_label.get_theme_color("font_color") == Color("fffdf3"))
	level.apply_accessibility_preferences(1.0, false)
	await _wait_frames(3)
	check("leaving high contrast restores the original world paper or native panel and font",
		prompt_panel.get_theme_stylebox("panel") == base_prompt_style
		and level.prompt_label.get_theme_color("font_color") == base_prompt_color
		and level.objective_label.get_theme_font_size("font_size") == base_objective_size)
	var movement_copy := opening_hint.to_lower()
	var teaches_movement := movement_copy.contains("hold") or movement_copy.contains("tieni") or opening_hint.contains("按住")
	check("fresh New Game gives a compact held-movement and marker-interaction tip with live bindings",
		teaches_movement
		and opening_hint.contains(level._input_action_binding("move_right").get_slice(" / ", 0))
		and opening_hint.contains(level._input_action_binding("interact").get_slice(" / ", 0))
		and not opening_hint.contains("左摇杆")
		and level.controls_hint_label != null and not level.controls_hint_label.visible)
	var opening_spawn := player.global_position
	player.global_position = Vector2(146, 262)
	level._refresh_hud()
	check("opening HUD hides the locked family action while keeping the gathering objective",
		str(level._nearest_target().get("id", "")) == "speak_family"
		and str(level.get_frm_ui_context().get("prompt", "")) == ""
		and level.current_interaction_copy == ""
		and level._objective_target_id() == "gather_firewood")
	check("opening map shows gathering landmarks without advertising locked family and uncle steps",
		level.map_art.landmarks.size() == 2
		and str(level.map_art.landmarks).contains("拾取柴捆")
		and str(level.map_art.landmarks).contains("采下红果")
		and not str(level.map_art.landmarks).contains("回家与家人说话")
		and not str(level.map_art.landmarks).contains("三叔来访"))
	player.global_position = opening_spawn
	await _test_world_hint_localization(level, player)
	var objective_events: Array[String] = []
	var capture_objective := func(copy: String): objective_events.append(copy)
	level.objective_changed.connect(capture_objective)
	level._refresh_hud()
	objective_events.clear()
	level._refresh_hud()
	level._refresh_hud()
	check("unchanged HUD goals do not rebroadcast world context", objective_events.is_empty())
	level.objective_label.text = "stale objective fixture"
	level._refresh_hud()
	check("changed HUD goal broadcasts the restored current objective once",
		objective_events.size() == 1 and objective_events[0] == level._objective_display_copy())
	level.objective_changed.disconnect(capture_objective)
	var first_play_ui := level.get_node_or_null("FRMPlayerRpgUi") as CanvasLayer
	check("first-play map keeps the full controls list off the scene while help stays available",
		level.controls_hint_label != null and not level.controls_hint_label.visible
		and first_play_ui != null and (first_play_ui.get("_pages") as Dictionary).has("help"))
	var world_prompt := level.prompt_label.get_parent() as Control
	check("reusable interaction strip replaces the duplicate world prompt on first play",
		world_prompt != null and not world_prompt.visible and level.status_label != null and not level.status_label.visible)
	if first_play_ui != null:
		first_play_ui.call("_refresh_help_rows")
		var help_bindings: Dictionary = first_play_ui.get("_help_binding_labels")
		var run_help := help_bindings.get("run") as Label
		var zoom_help := help_bindings.get("zoom") as Label
		check("the help page retains the run and map zoom bindings removed from the map overlay",
			run_help != null and run_help.text.contains(level._input_action_binding("run"))
			and zoom_help != null and zoom_help.text.contains(level._input_action_binding("map_zoom_out"))
			and zoom_help.text.contains(level._input_action_binding("map_zoom_in")))
	var inventory_key := _key_event(KEY_I)
	Input.parse_input_event(inventory_key)
	for _frame in range(INVENTORY_INPUT_IDLE_FRAME_LIMIT):
		if first_play_ui != null and str(first_play_ui.get("_current_page")) == "inventory":
			break
		await get_tree().process_frame
	var modern_inventory_open := first_play_ui != null and str(first_play_ui.get("_current_page")) == "inventory"
	var legacy_inventory_open := player.inventory != null and player.inventory.is_open
	_release_key(KEY_I)
	if modern_inventory_open and first_play_ui != null:
		first_play_ui.call("close_page")
	if legacy_inventory_open and player.inventory != null:
		player.inventory.toggle_inventory()
	check("I opens the FRM player inventory without also opening the legacy inventory overlay",
		modern_inventory_open and not legacy_inventory_open)
	var initial_health := player.health_controller
	check("first-play status HUD clearly shows Han's current numeric life", initial_health != null and level.status_label != null
		and level.status_label.text.contains("韩立生命：%d/%d" % [initial_health.hp, initial_health.max_hp])
		and level._resource_label.text.contains("生命 %d/%d" % [initial_health.hp, initial_health.max_hp]))
	var initial_message_panel := level.message_label.get_parent() as Control if is_instance_valid(level.message_label) else null
	level.message_time = 0.001
	level.call("_process", 0.01)
	check("empty world feedback does not cover the first-play map", initial_message_panel != null and not initial_message_panel.visible and level.message_label.text.is_empty())
	level._show_message("临时世界提示")
	check("world feedback appears only while it contains a message", initial_message_panel != null and initial_message_panel.visible and level.message_label.text == "临时世界提示")
	level.message_time = 0.001
	for _frame in range(4):
		await get_tree().process_frame
		if initial_message_panel == null or not initial_message_panel.visible:
			break
	check("world feedback hides again when its message expires", initial_message_panel != null and not initial_message_panel.visible and level.message_label.text.is_empty())
	_test_midgame_route_guidance(level)
	var village_route := level.transfers.get_node_or_null("Route_leave_village") as Transfer
	check("a missing map scene rejects travel without changing the active save", _route_rejection_preserves_state(level, village_route, "res://missing/frm_absent.tscn", "QingniuFromVillage"))
	check("a missing authored arrival rejects travel without changing the active save", _route_rejection_preserves_state(level, village_route, "res://scenes/levels/frm_qingniu_town.tscn", "MissingArrival"))
	var empty_route_scene := PackedScene.new()
	var empty_route_path := "res://tests/__empty_route_scene.tscn"
	empty_route_scene.take_over_path(empty_route_path)
	check("empty-scene fixture passes resource lookup before exercising failed instantiation",
		ResourceLoader.exists(empty_route_path) and ResourceLoader.load(empty_route_path) == empty_route_scene)
	check("a scene without a root rejects travel with feedback and unchanged state",
		_route_rejection_preserves_state(level, village_route, empty_route_path, "MissingRoot"))
	check("a non-world scene root rejects travel with feedback and unchanged state",
		_route_rejection_preserves_state(level, village_route, "res://scenes/menus/start_screen.tscn", "NotAWorld"))
	check("world controls expose the configured run binding for faster map traversal",
		InputMap.has_action("run") and level.controls_hint_label != null
		and level.controls_hint_label.text.contains("%s to run" % level._input_action_binding("run")))
	check("world controls explain that directional movement is held rather than tapped",
		level.controls_hint_label != null and level.controls_hint_label.text.contains("Hold")
		and level.controls_hint_label.text.contains(level._input_action_binding("move_right")))
	var exploration: FRMExplorationMap = level.exploration_map
	check("all FRM maps mount the standalone exploration layer with authored find targets", exploration != null and exploration.get_discovery_ids().size() == 2 and exploration.get_discovery_target_ids().size() == 2)
	if exploration != null:
		exploration._update_navigation_hint()
	check("New Game navigation marks the first reachable village objective", exploration != null and exploration._navigation_target_id == "gather_firewood" and level.map_art.navigation_target_id == "gather_firewood")
	if exploration != null:
		var creek_position := exploration.get_discovery_position("creek_stones")
		player.global_position = level.to_global(creek_position)
		await _wait_frames(4)
		check("nearby map discovery is accepted through the real target action and saved outside Canon", level.interact_target("ga_discovery_rural_village_creek_stones") and _owner_has_discovery("frm_map_rural_village", "creek_stones") and DataManager.get_file_data().game_data.quest_state.is_empty())
		check("world discovery uses one named feedback strip instead of a duplicate central card",
			not exploration._discovery_notice_panel.visible
			and level.message_label.text.contains(exploration.get_discovery_name("creek_stones"))
			and level._world_message_panel.visible)
		var uncle_explore: Dictionary = DataManager.get_file_data().game_data.npc_personal_state.get("frm_char_han_third_uncle", {}).get("frm_character_explore", {})
		check("source-valid nearby uncle reacts to the accepted creek find and records only private Explore memory",
			level._npc_presence_actor != null and level._npc_presence_actor._world_reaction_text.contains("溪边的旧石刻")
			and uncle_explore.get("topics_seen", []).has("family")
			and DataManager.get_file_data().game_data.quest_state.is_empty())
		var discovery_count: int = DataManager.get_file_data().game_data.map_exploration_state.get("by_map", {}).get("frm_map_rural_village", []).size()
		check("repeat discovery cannot duplicate its persisted player note", not level.interact_target("ga_discovery_rural_village_creek_stones") and DataManager.get_file_data().game_data.map_exploration_state.get("by_map", {}).get("frm_map_rural_village", []).size() == discovery_count)
		level._on_discovery_requested("frm_map_rural_village", "ridge_marker")
		check("Host rejects a discovery request without its pending, nearby component request", DataManager.get_file_data().game_data.map_exploration_state.get("by_map", {}).get("frm_map_rural_village", []).size() == discovery_count)
	var uncle_target := level._target_by_id("third_uncle")
	player.global_position = uncle_target.position
	await _wait_frames(8)
	level._sync_npc_presence()
	var present_uncle := level._npc_presence_actor
	check("NPC actor presence is bound to the nearby authored character route", present_uncle != null and present_uncle.is_present() and present_uncle.is_within_interaction_range() and present_uncle.character_id == &"frm_char_han_third_uncle" and present_uncle.location_id == &"third_uncle")
	if present_uncle != null:
		var balloon_before_invalid_context := level.active_character_balloon
		present_uncle.configure_presence(present_uncle.character_id, present_uncle.map_id, present_uncle.location_id, 99, player)
		check("Q rejects a stale NPC chapter instead of opening dialogue without a present actor",
			not level.talk_to_nearest_character() and level.active_character_balloon == balloon_before_invalid_context
			and level.message_label.text.contains("不处于此处的剧情时点"))
		level._npc_presence_key = ""
		level._sync_npc_presence()
	player.global_position = Vector2(512, 430)
	check("Han begins without a weapon and with the authored opening chapter active", player.weapon == null and player.equipped == 0 and level.campaign.chapter_id == "frm_opening")
	var start_position := player.global_position
	Input.action_press("move_right")
	await _wait_frames(16)
	var walking_speed := player.speed
	Input.action_release("move_right")
	check("existing player movement input changes world position", player.global_position.x > start_position.x + 2.0)
	Input.action_press("move_right")
	Input.action_press("run")
	await _wait_frames(3)
	var running_speed := player.speed
	Input.action_release("move_right")
	Input.action_release("run")
	check("holding the existing run action increases live traversal speed", running_speed > walking_speed and is_equal_approx(running_speed, player.max_speed * 1.5))
	player.global_position = start_position
	player.velocity = Vector2.ZERO

	var firewood_target := level._target_by_id("gather_firewood")
	var focus_cue := level.get_node_or_null("FRMInteractionFocusCue") as Node2D
	player.global_position = level.to_global(firewood_target.position)
	level._refresh_hud()
	check("nearby task target receives a clear in-world focus cue at its authored position",
		focus_cue != null and focus_cue.visible
		and level._interaction_focus_target_id == "gather_firewood"
		and focus_cue.global_position.is_equal_approx(level.to_global(firewood_target.position))
		and focus_cue.get_node_or_null("GroundGlow") is Line2D
		and focus_cue.get_node_or_null("PointerDiamond") is Line2D)
	var firewood_world_position := level.to_global(firewood_target.position)
	player.global_position = firewood_world_position + Vector2(-48.0, 0.0)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	check("an open physical path keeps the nearby firewood target available",
		str(level._nearest_target().get("id", "")) == "gather_firewood")
	var los_wall_center := level.to_local(player.global_position.lerp(firewood_world_position, 0.5))
	level._add_wall(los_wall_center, Vector2(10.0, 42.0), "WorldFlowInteractionLosWall")
	await get_tree().physics_frame
	check("a real layer-one StaticBody wall blocks focus and direct interaction without applying the action",
		level._nearest_target().is_empty()
		and not level.interact_target("gather_firewood")
		and not _has_item(player, "柴捆", 1))
	level.get_node("WorldFlowInteractionLosWall").queue_free()
	await _wait_frames(2)
	level._add_wall(level.to_local(firewood_world_position), Vector2(18.0, 18.0), "WorldFlowUnownedTargetCenteredWall")
	await get_tree().physics_frame
	check("an unowned wall centered on a target anchor still blocks interaction",
		level._nearest_target().is_empty() and not level.interact_target("gather_firewood"))
	level.get_node("WorldFlowUnownedTargetCenteredWall").queue_free()
	await _wait_frames(2)
	level._add_wall(level.to_local(firewood_world_position), Vector2(18.0, 18.0), "OpeningHomeFirewood")
	firewood_target["collision_body"] = NodePath("OpeningHomeFirewood")
	await get_tree().physics_frame
	check("only the explicitly target-owned firewood collider is transparent to its own interaction ray",
		str(level._nearest_target().get("id", "")) == "gather_firewood"
		and level._target_line_of_sight_is_clear(firewood_target, player)
		and not _has_item(player, "柴捆", 1))
	var target_owned_firewood := level.get_node("OpeningHomeFirewood") as StaticBody2D
	target_owned_firewood.position += Vector2(1.0, 0.0)
	await get_tree().physics_frame
	check("an associated collider shifted off the target's physical anchor blocks the ray",
		not level._target_line_of_sight_is_clear(firewood_target, player))
	level.get_node("OpeningHomeFirewood").queue_free()
	firewood_target.erase("collision_body")
	await _wait_frames(2)
	var los_npc_scene := load("res://scenes/characters/frm_world_npc.tscn") as PackedScene
	var los_npc := los_npc_scene.instantiate() as FRMNPCPresenceActor if los_npc_scene != null else null
	if los_npc != null:
		los_npc.name = "WorldFlowInteractionLosNpc"
		los_npc.position = level.to_local(player.global_position.lerp(firewood_world_position, 0.5))
		level.entities.add_child(los_npc)
		await get_tree().physics_frame
		los_npc._set_present(true)
		await get_tree().physics_frame
	check("an active layer-two NPC body on the ray does not occlude a world target",
		los_npc != null and los_npc.collision_layer == 2
		and not los_npc.body_shape.disabled
		and str(level._nearest_target().get("id", "")) == "gather_firewood")
	if los_npc != null:
		los_npc.queue_free()
	await _wait_frames(2)
	player.global_position = level.to_global(Vector2(-5000, -5000))
	level._refresh_hud()
	check("in-world focus cue clears when no interaction target is in range",
		focus_cue != null and not focus_cue.visible and level._interaction_focus_target_id.is_empty())

	check("interaction rejects an out-of-range target", not await _interact(level, "gather_firewood", false))
	check("departure route stays closed before village tasks", not level._route_is_open("village_departure"))
	check("village firewood task grants a real inventory item and XP", await _interact(level, "gather_firewood") and _has_item(player, "柴捆", 1) and _xp() == 3)
	if exploration != null:
		exploration._update_navigation_hint()
	check("village objective marker advances to red berries after the firewood is gathered", exploration != null and exploration._navigation_target_id == "pick_red_berries" and level.map_art.navigation_target_id == "pick_red_berries")
	check("village harvest is one-time", not await _interact(level, "gather_firewood") and _xp() == 3)
	check("red berries are a real inventory item", await _interact(level, "pick_red_berries") and _has_item(player, "红果", 1))
	level._refresh_hud()
	check("family landmark appears only after both village gathering steps",
		str(level.map_art.landmarks).contains("回家与家人说话")
		and not str(level.map_art.landmarks).contains("三叔来访"))
	var family_ui := level.get_node_or_null("FRMPlayerRpgUi")
	var family_interaction_strip := family_ui.find_child("InteractionPanel", true, false) as Control if family_ui != null else null
	var family_ui_refresh_interval := float(family_ui.get("refresh_interval")) if family_ui != null else 0.25
	if family_ui != null:
		family_ui.set("refresh_interval", 60.0)
	check("family interaction strip is visible before its dialogue opens",
		family_interaction_strip != null and family_interaction_strip.visible)
	check("family task opens the existing dialogue after both collected items", await _interact(level, "speak_family")
		and is_instance_valid(level._family_dialogue_balloon)
		and not level.campaign.has_flag("frm_spoke_with_family"))
	check("opening family dialogue immediately hides the interaction strip without polling",
		family_interaction_strip != null and not family_interaction_strip.visible)
	check("world reports family dialogue as active for presentation", level.is_dialogue_open())
	var family_focus_cue := level.get_node_or_null("FRMInteractionFocusCue") as Node2D
	level._update_interaction_focus_cue({"id": "family_dialogue_focus_probe", "position": Vector2(100, 100)})
	check("family dialogue hides the in-world interaction focus marker",
		family_focus_cue != null and not family_focus_cue.visible)
	await _capture_family_dialogue_visual_if_requested()
	var family_dialogue := level._family_dialogue_resource as DialogueResource
	var family_balloon := level._family_dialogue_balloon as Node
	if family_dialogue != null:
		DialogueManager.dialogue_ended.emit(DialogueResource.new())
		check("an unrelated dialogue end cannot complete Han's family task", not level.campaign.has_flag("frm_spoke_with_family"))
		DialogueManager.dialogue_ended.emit(family_dialogue)
		check("ending family dialogue immediately restores the interaction strip without polling",
			family_interaction_strip != null and family_interaction_strip.visible)
		if is_instance_valid(family_balloon):
			family_balloon.queue_free()
	if family_ui != null:
		family_ui.set("refresh_interval", family_ui_refresh_interval)
	await _wait_frames(2)
	check("family completion is committed only after this dialogue ends", level.campaign.has_flag("frm_spoke_with_family"))
	check("ending family dialogue clears presentation dialogue state", not level.is_dialogue_open())
	level._update_interaction_focus_cue({"id": "family_dialogue_focus_restore_probe", "position": Vector2(100, 100)})
	check("ending family dialogue restores the in-world interaction focus marker",
		family_focus_cue != null and family_focus_cue.visible)
	level._refresh_hud()
	check("uncle landmark replaces the completed family step",
		str(level.map_art.landmarks).contains("三叔来访")
		and not str(level.map_art.landmarks).contains("回家与家人说话"))
	var emitted: Callable = func(event_id: String, emitted_map: String) -> void:
		departure_events.append({"event_id": event_id, "map_id": emitted_map})
	level.story_beat_requested.connect(emitted)
	var uncle_talk_target := level._target_by_id("third_uncle")
	var uncle_world_position := level.to_global(uncle_talk_target.position)
	player.global_position = uncle_world_position + Vector2(-48.0, 0.0)
	player.velocity = Vector2.ZERO
	var uncle_los_wall_center := level.to_local(player.global_position.lerp(uncle_world_position, 0.5))
	level._add_wall(uncle_los_wall_center, Vector2(10.0, 42.0), "WorldFlowUncleTalkLosWall")
	await get_tree().physics_frame
	var campaign_before_blocked_uncle_talk := level.campaign.get_data().duplicate(true)
	check("an authored world wall hides the NPC talk target and blocks direct Q without story effects",
		level._nearest_character_target().is_empty()
		and not level.talk_to_nearest_character()
		and not level.is_dialogue_open()
		and departure_events.is_empty()
		and level.campaign.get_data() == campaign_before_blocked_uncle_talk)
	level.get_node("WorldFlowUncleTalkLosWall").queue_free()
	await _wait_frames(2)
	player.global_position = uncle_world_position
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	level._sync_npc_presence()
	check("removing the wall restores the real NPC position as an open-path Q target",
		level._nearest_character_target().get("id", "") == "third_uncle"
		and level._npc_presence_actor != null
		and level._npc_presence_actor.global_position.is_equal_approx(uncle_world_position))
	var uncle_q_started := level.talk_to_nearest_character()
	# Dialogue Manager mounts the balloon through call_deferred.
	await _wait_frames(2)
	check("source-valid uncle Q opens before committing the E departure action", uncle_q_started and level.is_dialogue_open())
	var uncle_balloon_before_duplicate: Node = level.active_character_balloon
	check("direct repeated Q preserves the existing uncle dialogue", not level.talk_to_nearest_character()
		and level.active_character_balloon == uncle_balloon_before_duplicate)
	var uncle_campaign_before_accept: Dictionary = level.campaign.get_data().duplicate(true)
	var uncle_inventory_before_accept := _inventory_signature(player)
	var uncle_xp_before_accept := _xp()
	level._input(_key_event(KEY_E))
	check("dialogue E cannot also launch the departure NPS or advance the world",
		departure_events.is_empty() and level.campaign.get_data() == uncle_campaign_before_accept
		and not level.campaign.has_flag("frm_third_uncle_visit")
		and _inventory_signature(player) == uncle_inventory_before_accept and _xp() == uncle_xp_before_accept)
	check("direct HUD and named world interactions are blocked during uncle Q",
		not level.interact() and not level.interact_target("third_uncle") and departure_events.is_empty())
	if is_instance_valid(level.active_character_balloon):
		level.active_character_balloon.queue_free()
	await _wait_frames(3)
	check("third-uncle beat emits the stable Host event from the village map", await _interact(level, "third_uncle") and _event_seen(departure_events, "frm_event_departure_from_home", "frm_map_rural_village"))
	var owner: SaveFileManager = DataManager.get_file_data()
	var departure_conductor: NPSConductor = level.get_node_or_null("NPSConductor") as NPSConductor
	check("departure presentation creates a durable pending Host receipt", departure_conductor != null and departure_conductor.active and departure_conductor.event_id == "frm_event_departure_from_home" and owner.nps_activations.get("frm_event_departure_from_home", {}).get("status") == "pending")
	check("saving during departure presentation persists its pending activation", DataManager.save_game() == OK and (SaveFileManager.load_save_file() as SaveFileManager).nps_activations.get("frm_event_departure_from_home", {}).get("status") == "pending")
	get_tree().paused = false
	level.queue_free()
	await _wait_frames(5)
	DataManager.load_game()
	level = await _wait_for_map("frm_map_rural_village", 360)
	check("Continue restores the village from its persisted save after level reload", level != null)
	if level == null:
		_finish()
		return
	player = Globals.get_player(1)
	owner = DataManager.get_file_data()
	if level != null:
		departure_conductor = level.get_node_or_null("NPSConductor") as NPSConductor
		check("Continue automatically resumes the pending authored departure event", departure_conductor != null and departure_conductor.active and departure_conductor.event_id == "frm_event_departure_from_home")
		await _wait_frames(3)
		check("Continue hydrates the previously discovered marker from DataGame",
			level.exploration_map._known_discoveries.has("creek_stones")
			and level._target_by_id("ga_discovery_rural_village_creek_stones").get("color") == FRMExplorationMap.FOUND_COLOR)
		check("departure route stays closed until the resumed Host event commits", not level._route_is_open("village_departure"))
		if departure_conductor != null and departure_conductor.active and departure_conductor.event_id == "frm_event_departure_from_home":
			departure_conductor.skip_all()
			await _wait_frames(8)
	check("integrated bridge settles the departure stage through the existing Host catalog",
		NPSOutcomeLedger.new(owner).committed_event_count("frm_event_departure_from_home") == 1
		and owner.game_data.quest_state.get("frm.story.departure.completed", {}).get("status") == "completed")
	var position_after_departure_story := player.global_position
	Input.action_press("move_left")
	await _wait_frames(12)
	Input.action_release("move_left")
	check("normal walking resumes on the village map after the opening NPS performance",
		not get_tree().paused and player.global_position.x < position_after_departure_story.x)
	check("resolved departure opens the gated village route", level != null and level._route_is_open("village_departure"))
	check("standard Transfer reaches Qingniu town", await _travel(level, "leave_village", "frm_map_qingniu_town"))
	level = Globals.get_current_level() as FRMWorldLevel
	player = Globals.get_player(1)
	check("Continue across maps uses a fresh native player without template weapon", player != null and player.weapon == null)
	await _check_world_hud_layout(level, player, "third_uncle_town", "青牛镇")
	check("Qingniu escort requires rest and Wang Hufa", not level._route_is_open("qixuan_escort"))
	check("Qingniu inn rest and Wang Hufa tasks advance", await _interact(level, "third_uncle_town") and await _interact(level, "wang_hufa") and level._route_is_open("qixuan_escort"))
	check("standard Transfer reaches the Caixia intake route", await _travel(level, "escort_to_trial", "frm_map_caixia_intake_route"))
	level = Globals.get_current_level() as FRMWorldLevel
	player = Globals.get_player(1)
	var caixia_arrival := level.transfers.get_node_or_null("CaixiaFromTown") as Node2D
	check("trial transfer places the live player at the authored briefing-side arrival",
		player != null and caixia_arrival != null
		and player.global_position.distance_to(caixia_arrival.global_position) < 2.0)
	level.story_beat_requested.connect(func(event_id: String, emitted_map: String) -> void:
		admission_events.append({"event_id": event_id, "map_id": emitted_map})
	)
	check("rock checkpoint cannot be completed out of order", not await _interact(level, "rock_face") and not level.campaign.has_flag("frm_rock_face"))
	check("admission climb follows bamboo, rock, and rope in order", await _interact(level, "gate_briefing") and await _interact(level, "bamboo_slope") and await _interact(level, "rock_face") and await _interact(level, "rope_climb"))
	var yue_noon_target: Dictionary = level._target_by_id("noon_cutoff")
	check("Yue's CH0005 results Q stays hidden until E settles the admission route",
		level._character_dialogue_spec(yue_noon_target).is_empty())
	check("noon resolution records a missed cutoff and then exposes the results Q",
		await _interact(level, "noon_cutoff")
		and level.campaign.has_flag("frm_record_disciple")
		and _event_seen(admission_events, "frm_event_qixuan_admission_trial", "frm_map_caixia_intake_route")
		and int(level._character_dialogue_spec(yue_noon_target).get("chapter", 0)) == 5)
	var admission_conductor: NPSConductor = level.get_node_or_null("NPSConductor") as NPSConductor
	check("admission presentation creates a durable pending Host receipt", admission_conductor != null and admission_conductor.active and admission_conductor.event_id == "frm_event_qixuan_admission_trial" and owner.nps_activations.get("frm_event_qixuan_admission_trial", {}).get("status") == "pending")
	check("saving during admission presentation retains the pending receipt", DataManager.save_game() == OK and (SaveFileManager.load_save_file() as SaveFileManager).nps_activations.get("frm_event_qixuan_admission_trial", {}).get("status") == "pending")
	get_tree().paused = false
	level.queue_free()
	await _wait_frames(5)
	DataManager.load_game()
	level = await _wait_for_map("frm_map_caixia_intake_route", 360)
	check("Continue restores the intake route from its persisted save after level reload", level != null)
	if level == null:
		_finish()
		return
	owner = DataManager.get_file_data()
	admission_conductor = level.get_node_or_null("NPSConductor") as NPSConductor
	check("Continue automatically resumes the pending authored admission event", admission_conductor != null and admission_conductor.active and admission_conductor.event_id == "frm_event_qixuan_admission_trial")
	check("record-disciple route stays closed until the resumed admission event commits", not level._route_is_open("record_disciple"))
	if admission_conductor != null and admission_conductor.active and admission_conductor.event_id == "frm_event_qixuan_admission_trial":
		admission_conductor.skip_all()
		await _wait_frames(8)
	check("integrated bridge settles the admission outcome without XP or item effects",
		NPSOutcomeLedger.new(owner).committed_event_count("frm_event_qixuan_admission_trial") == 1
		and owner.game_data.quest_state.get("frm.story.qixuan_named_disciple.placed", {}).get("status") == "completed")
	var route_ui := level.get_node_or_null("FRMPlayerRpgUi") as CanvasLayer
	if route_ui != null:
		route_ui.call("refresh")
		route_ui.call("open_page", "quests")
	var generic_status_panel := route_ui.find_child("StatusPanel", true, false) as Control if route_ui != null else null
	var world_hud := level.get_node_or_null("FRMWorldHUD") as CanvasLayer
	var world_message_panel := level.message_label.get_parent() as Control if is_instance_valid(level.message_label) else null
	var interaction_panel := route_ui.find_child("InteractionPanel", true, false) as Control if route_ui != null else null
	await _wait_frames(1)
	check("integrated FRM HUD hides the overlapping generic status card",
		world_hud != null and generic_status_panel != null and not generic_status_panel.visible)
	check("world feedback panel remains clear of the reusable interaction strip",
		world_message_panel != null and interaction_panel != null
		and not world_message_panel.get_global_rect().intersects(interaction_panel.get_global_rect()))
	var route_quest_list := route_ui.find_child("QuestList", true, false) as Label if route_ui != null else null
	check("NPS story receipts do not appear as generic quest-log rows", route_quest_list != null and not route_quest_list.text.contains("任务记录") and not route_quest_list.text.contains("frm.story."))
	if route_ui != null:
		route_ui.call("close_page")
	check("chapter remains opening through its CH0005 resolution", level.campaign.chapter_id == "frm_opening")
	var intake_navigation := level.exploration_map as FRMExplorationMap
	if intake_navigation != null:
		intake_navigation._update_navigation_hint()
	check("after Host admission, navigation marks the open route to Shen Shou Valley",
		intake_navigation != null and intake_navigation._navigation_target_id == "move_to_shenshou_valley"
		and level.map_art.navigation_target_id == "move_to_shenshou_valley")
	check("standard Transfer reaches Shen Shou Valley", await _travel(level, "move_to_shenshou_valley", "frm_map_shenshou_valley"))
	level = Globals.get_current_level() as FRMWorldLevel
	player = Globals.get_player(1)
	var mo_target: Dictionary = level._target_by_id("mo_intro")
	player.global_position = level.to_global(mo_target.position)
	player.velocity = Vector2.ZERO
	await _wait_frames(18)
	var story_before_character_talk := owner.game_data.quest_state.duplicate(true)
	var xp_before_character_talk := _xp()
	check("nearby authored NPC exposes a separate Q dialogue action", level._character_dialogue_spec(level._nearest_character_target()).get("character_id") == &"frm_char_mo_dafu")
	check("Mo's Q dialogue stays available before Zhang's meal without advancing the E objective",
		not level._target_is_ready("mo_intro") and not level.interact_target("mo_intro")
		and level._objective_target_id() == "zhang_tie_meal" and not level.campaign.has_flag("frm_mo_medicine_instruction"))
	var character_ui := level.get_node_or_null("FRMPlayerRpgUi") as CanvasLayer
	var interaction_hint := character_ui.find_child("InteractionHint", true, false) as Label if character_ui != null else null
	if character_ui != null:
		character_ui.call("_refresh_help_rows")
	var talk_help := character_ui.find_child("HelpBinding_talk", true, false) as Label if character_ui != null else null
	check("field HUD keeps the dialogue key short while Help retains its controller binding", interaction_hint != null
		and interaction_hint.text.contains("Talk: Q")
		and not interaction_hint.text.contains("手柄上方键")
		and talk_help != null and talk_help.text.contains("手柄上方键"))
	check("Q is bound to the authored character-talk action", InputMap.has_action("character_talk") and InputMap.event_is_action(_key_event(KEY_Q), "character_talk"))
	var saved_interact_events := InputMap.action_get_events("interact")
	var saved_talk_events := InputMap.action_get_events("character_talk")
	InputMap.action_erase_events("interact")
	InputMap.action_add_event("interact", _key_event(KEY_Q))
	InputMap.action_erase_events("character_talk")
	InputMap.action_add_event("character_talk", _key_event(KEY_E))
	await _wait_frames(18)
	check("before Zhang's meal, Mo's HUD exposes only the remapped dialogue key",
		level.prompt_label.text.contains("Talk: E") and not level.prompt_label.text.contains("Interact: Q")
		and interaction_hint != null and interaction_hint.text.contains("Talk: E") and not interaction_hint.text.contains("Interact: Q"))
	InputMap.action_erase_events("interact")
	InputMap.action_add_event("interact", _key_event(KEY_T))
	InputMap.action_erase_events("character_talk")
	InputMap.action_add_event("character_talk", _key_event(KEY_Y))
	await _wait_frames(18)
	check("Mo's dialogue-only prompt follows the live remapped key",
		level.prompt_label.text.contains("Talk: Y") and not level.prompt_label.text.contains("Interact: T")
		and level.controls_hint_label.text.contains("T to interact") and level.controls_hint_label.text.contains("Press Y to talk")
		and interaction_hint != null and interaction_hint.text.contains("Talk: Y") and not interaction_hint.text.contains("Interact: T")
		)
	TranslationServer.set_locale("it")
	level._refresh_hud()
	check("Italian world prompt preserves the available Mo dialogue binding",
		level.prompt_label.text.contains("Parla: Y") and not level.prompt_label.text.contains("Interagisci: T")
		and level.controls_hint_label.text.contains("interagisci con T") and level.controls_hint_label.text.contains("Parla con Y"))
	TranslationServer.set_locale("en")
	level._refresh_hud()
	var mouse_interact := InputEventMouseButton.new()
	mouse_interact.button_index = MOUSE_BUTTON_MIDDLE
	InputMap.action_erase_events("interact")
	InputMap.action_add_event("interact", mouse_interact)
	level._refresh_hud()
	check("mouse-bound interaction remains named in world and shared UI guidance",
		level._input_action_binding("interact") == mouse_interact.as_text()
		and character_ui.call("_action_binding", "interact") == mouse_interact.as_text()
		and level.controls_hint_label.text.contains(mouse_interact.as_text()))
	InputMap.action_erase_events("interact")
	for event: InputEvent in saved_interact_events:
		InputMap.action_add_event("interact", event)
	InputMap.action_erase_events("character_talk")
	for event: InputEvent in saved_talk_events:
		InputMap.action_add_event("character_talk", event)
	level._refresh_hud()
	_press_key(KEY_Q)
	await _wait_frames(18)
	_release_key(KEY_Q)
	var mo_actor := level._npc_presence_actor
	check("Mo's source-valid CH0005 dialogue opens through the installed Dialogue Manager", is_instance_valid(level.active_character_balloon))
	var mo_nameplate := mo_actor.nameplate if mo_actor != null else null
	var mo_dialogue_label := level.active_character_balloon.find_child("DialogueLabel", true, false) as RichTextLabel if is_instance_valid(level.active_character_balloon) else null
	check("present-day Mo uses the Chinese name shown by the authored route", mo_nameplate != null and mo_nameplate.text == "墨大夫" and mo_actor.action_hint.text.contains("墨大夫"))
	check("nearby NPC interaction renders readable authored reply text", mo_dialogue_label != null and mo_dialogue_label.text.contains("说吧") and mo_dialogue_label.visible_characters > 0)
	await _wait_frames(2)
	await _capture_mo_dialogue_visual_if_requested()
	check("opened conversation retains Mo's source chapter in the live world actor", mo_actor != null and mo_actor.interaction_session.current_profile != null and mo_actor.interaction_session.current_profile.character_id == &"frm_char_mo_dafu" and mo_actor.interaction_session.current_chapter == 5 and mo_actor.is_present() and is_instance_valid(level.active_character_balloon) and level.active_character_balloon.is_inside_tree())
	check("opening authored dialogue does not change Host Canon, XP, or campaign progression", owner.game_data.quest_state == story_before_character_talk and _xp() == xp_before_character_talk and not level.campaign.has_flag("frm_mo_medicine_instruction"))
	var npc_state_before_explore: Dictionary = owner.game_data.npc_personal_state.duplicate(true)
	check("selected Explore topic is accepted by Host and saved as Mo private memory", mo_actor != null and mo_actor.interaction_session.record_explore("medicine") and owner.game_data.npc_personal_state.get("frm_char_mo_dafu", {}).get("frm_character_explore", {}).get("topics_seen", []).has("medicine") and owner.game_data.quest_state == story_before_character_talk and _xp() == xp_before_character_talk)
	var saved_npc_state: Dictionary = owner.game_data.npc_personal_state.duplicate(true)
	level._on_npc_private_topic_requested(FRMCharacterPrivateTopicRequest.new(&"frm_char_mo_dafu", &"transfer", 6, &"frm_map_shenshou_valley", &"mo_intro"))
	check("Host rejects a mismatched NPC chapter before mutating private save state", owner.game_data.npc_personal_state == saved_npc_state)
	if mo_actor != null:
		level._npc_presence_key = ""
		level._sync_npc_presence()
	check("reauthoring the same situated NPC hydrates its saved Explore memory", mo_actor != null and mo_actor.interaction_session.has_explored("medicine") and owner.game_data.npc_personal_state == saved_npc_state and npc_state_before_explore != saved_npc_state)
	if is_instance_valid(level.active_character_balloon):
		level.active_character_balloon.queue_free()
		await _wait_frames(2)
	var bridge: Variant = level.get_node_or_null("FRMCampaignHostBridge")
	var agent_context: Dictionary = level.get_mo_agent_context()
	check("Mo local-agent context is Host-derived, nearby, and locked to the source identity", agent_context.size() == FRMMoDafuObservation.REQUIRED_CONTEXT_KEYS.size() and agent_context.get("actor_id") == FRMMoDafuObservation.ACTOR_ID and agent_context.get("source_chapter_number") == 5 and agent_context.get("player_id") == FRMMoDafuObservation.PLAYER_ID)
	if _agent_off_mode:
		var offline_agent_page_opened := bool(character_ui.call("open_page", "agent")) if character_ui != null else false
		var offline_opt_in := character_ui.find_child("LocalAgentOptIn", true, false) as CheckButton if character_ui != null else null
		var offline_submit := character_ui.find_child("LocalAgentSubmit", true, false) as Button if character_ui != null else null
		check("AI-off keeps the optional Agent visibly disabled with no local provider call", offline_agent_page_opened and offline_opt_in != null and not offline_opt_in.button_pressed and offline_submit != null and offline_submit.disabled and bridge != null and not bridge.agent_adapter.player_opted_in and bridge.agent_provider.call_count == 0)
		if character_ui != null:
			character_ui.call("close_page")
	else:
		var agent_page_opened := bool(character_ui.call("open_page", "agent")) if character_ui != null else false
		var agent_opt_in := character_ui.find_child("LocalAgentOptIn", true, false) as CheckButton if character_ui != null else null
		var agent_input := character_ui.find_child("LocalAgentInput", true, false) as LineEdit if character_ui != null else null
		var agent_submit := character_ui.find_child("LocalAgentSubmit", true, false) as Button if character_ui != null else null
		check("local Agent page is available only beside Mo and starts opt-in off", agent_page_opened and agent_opt_in != null and not agent_opt_in.button_pressed and agent_submit != null and agent_submit.disabled and bridge != null and bridge.agent_provider.call_count == 0)
		var agent_quest_snapshot: Dictionary = owner.game_data.quest_state.duplicate(true)
		var agent_campaign_snapshot: Dictionary = level.campaign.get_data()
		var agent_inventory_snapshot := _inventory_signature(player)
		var agent_xp_snapshot := _xp()
		if agent_opt_in != null and agent_submit != null and agent_input != null and bridge != null:
			agent_opt_in.toggled.emit(true)
			agent_input.text = "墨大夫，医药功课由谁安排？"
			agent_submit.pressed.emit()
			var response_label := character_ui.find_child("LocalAgentResponse", true, false) as Label
			check("explicit local opt-in transports a scoped deterministic Mo response to the UI", bridge.agent_provider.call_count == 1 and response_label != null and response_label.text.contains("墨大夫"))
			check("local Agent answer cannot mutate quest, XP, inventory, or campaign state", owner.game_data.quest_state == agent_quest_snapshot and _xp() == agent_xp_snapshot and _inventory_signature(player) == agent_inventory_snapshot and level.campaign.get_data() == agent_campaign_snapshot)
			var pending_request: Dictionary = bridge.agent_adapter.begin_request(agent_context, "尚未返回的本地请求", Time.get_ticks_msec())
			var pending_id := str(pending_request.get("request", {}).get("request_id", ""))
			agent_opt_in.toggled.emit(false)
			var late_response: Variant = bridge.agent_adapter.receive_provider_result(pending_id, {"kind": "dialogue", "text": "迟到回复", "claim_ids": [], "proposal": {}}, Time.get_ticks_msec() + 1)
			check("turning local opt-in off cancels pending work and rejects its late reply", not pending_id.is_empty() and bridge.agent_adapter._pending.is_empty() and late_response.status == "late_response_rejected")
			agent_opt_in.toggled.emit(true)
			bridge.agent_provider.test_override_output = {"kind": "dialogue", "text": "CH0011 later chapter", "claim_ids": ["mo_is_respected_gate_physician"], "proposal": {}}
			agent_input.text = "继续回答"
			agent_submit.pressed.emit()
			check("chapter-inappropriate local output is rejected into the typed offline fallback", bridge.agent_provider.call_count == 2 and response_label != null and response_label.text == FRMScopedAgentAdapter.OFFLINE_FALLBACK_TEXT)
			bridge.agent_provider.test_override_output.clear()
			character_ui.call("close_page")
	player.global_position += Vector2(160, 0)
	await _wait_frames(18)
	check("leaving Mo proximity removes agent context and revokes opt-in", level.get_mo_agent_context().is_empty() and bridge != null and not bridge.agent_adapter.player_opted_in)
	if bridge != null and bridge.agent_provider != null:
		bridge.agent_provider.test_override_output.clear()
	check("Zhang Tie meal grants two real buns and Mo introduces medicine study", await _interact(level, "zhang_tie_meal") and _has_item(player, "蒸饼", 2) and await _interact(level, "mo_intro"))
	check("opening Valley hides later maid and bell targets while the herb objective is active",
		level.campaign.chapter_id == "frm_opening" and level._target_is_ready("herbs")
		and not level._target_is_ready("decline_maid_offer")
		and not level._target_is_ready("valley_bell_rule"))
	check("Host-approved bun use restores missing HP, consumes one bun, and rejects full-health use", _test_steamed_bun_use(level, player))
	check("medicine study requires gathered herbs", not await _interact(level, "medicine_study"))
	check("herbs produce separate real XP reward", await _interact(level, "herbs") and _has_item(player, "药草（未命名）", 2) and _xp() == 14)
	var medicine_return_objective := level._objective_copy()
	check("after gathering, the current objective routes the player back to Mo before training",
		medicine_return_objective.contains("把药草带回给墨大夫检查")
		and medicine_return_objective.contains("按 %s" % level._input_action_binding("interact"))
		and medicine_return_objective.find("把药草带回给墨大夫检查") < medicine_return_objective.find("再去草人处练习"))
	var objective_map := level.exploration_map as FRMExplorationMap
	if objective_map != null:
		objective_map._update_navigation_hint()
	check("world navigation prioritizes the live herb-return objective over nearer unrelated markers",
		objective_map != null and objective_map._navigation_target_id == "medicine_study"
		and level.map_art != null and level.map_art.navigation_target_id == "medicine_study")
	var quest_journal := level.get_node_or_null("FRMPlayerRpgUi") as CanvasLayer
	var journal_opened_for_medicine := false
	var journal_goal_for_medicine := quest_journal.find_child("QuestCurrentGoal", true, false) as Label if quest_journal != null else null
	if quest_journal != null:
		quest_journal.call("set_objective_hint", "STALE TEST HINT — this must not replace the current Host objective.")
		journal_opened_for_medicine = bool(quest_journal.call("open_page", "quests"))
		journal_goal_for_medicine = quest_journal.find_child("QuestCurrentGoal", true, false) as Label
	check("旅途记录 shows the live Host-path herb return and its next available step",
		journal_opened_for_medicine and journal_goal_for_medicine != null
		and journal_goal_for_medicine.text == medicine_return_objective
		and not journal_goal_for_medicine.text.contains("STALE TEST HINT"))
	if quest_journal != null:
		quest_journal.call("close_page")
	check("medicine instruction can be completed once", await _interact(level, "medicine_study") and not await _interact(level, "medicine_study"))
	check("after Mo checks the herbs, the current objective advances to straw practice", level._objective_copy().contains("草人处练习基本动作"))
	if quest_journal != null:
		quest_journal.call("open_page", "quests")
		journal_goal_for_medicine = quest_journal.find_child("QuestCurrentGoal", true, false) as Label
	check("旅途记录 advances to the available straw practice after Mo verifies the herbs",
		quest_journal != null and journal_goal_for_medicine != null
		and journal_goal_for_medicine.text.contains("草人处练习基本动作"))
	if quest_journal != null:
		quest_journal.call("close_page")
	await _wait_frames(2)
	if objective_map != null:
		objective_map._update_navigation_hint()
	check("world navigation advances from Mo's herb check to the straw practice target",
		objective_map != null and objective_map._navigation_target_id == "dummy_practice"
		and level.map_art != null and level.map_art.navigation_target_id == "dummy_practice")
	check("optional enemy sparring stays locked until the supervised straw practice is complete", not await _interact(level, "g08_optional_practice"))
	var dummy_health: HealthController = level.dummy_health
	check("straw dummy uses the actual HealthController", dummy_health != null and dummy_health.hp == 3 and player.weapon == null)
	if dummy_health != null:
		player.global_position = level.to_global(level.dummy.global_position - Vector2(12, 0))
		player.facing = Vector2.RIGHT
		_press_key(KEY_A)
		await _wait_frames(4)
		_release_key(KEY_A)
		await _wait_frames(8)
		check("attack before supervised practice has no combat effect", dummy_health.hp == 3)
	check("CH0006 straw practice unlocks only temporary adaptation gear", await _interact(level, "dummy_practice") and level.campaign.chapter_id == "frm_seven_mystic_gate" and player.weapon != null)
	if dummy_health != null:
		var dummy_title := level.dummy.find_child("TargetTitle", true, false) as Label
		var dummy_status := level.dummy.find_child("TargetStatus", true, false) as Label
		var dummy_health_bar := level.dummy.find_child("TargetHealthBar", true, false) as ProgressBar
		var dummy_attack_hint := level.dummy.find_child("TargetAttackHint", true, false) as Label
		check("straw target exposes a live name, numeric HP bar, distance feedback, and A hint",
			dummy_title != null and dummy_title.text == "练习草人 · HP 3/3"
			and dummy_health_bar != null and dummy_health_bar.max_value == 3.0 and dummy_health_bar.value == 3.0
			and dummy_status != null and dummy_status.text.contains("px")
			and dummy_attack_hint != null and dummy_attack_hint.text.contains("A"))
		player.global_position = level.dummy.global_position - Vector2(101, 0)
		player.facing = Vector2.RIGHT
		player.velocity = Vector2.ZERO
		await _wait_frames(16)
		check("straw target distance guidance identifies when the player is outside practice range",
			dummy_status != null and dummy_status.text.contains("101 px") and dummy_status.text.contains("走近"))
		_press_key(KEY_A)
		await _wait_frames(5)
		_release_key(KEY_A)
		await _wait_frames(50)
		check("a real out-of-range A swing reports a visible miss without reducing dummy HP",
			dummy_health.hp == 3 and dummy_status != null and dummy_status.text.contains("挥空"))
		player.facing = Vector2.RIGHT
		for hit_index in range(3):
			# The stock attack state adds a short forward impulse, so return to
			# attack range between swings instead of standing behind the dummy.
			player.global_position = level.dummy.global_position - Vector2(80, 0)
			player.velocity = Vector2.ZERO
			await _wait_frames(3)
			player.global_position = level.dummy.global_position - Vector2(12, 0)
			player.velocity = Vector2.ZERO
			await _wait_frames(3)
			_press_key(KEY_A)
			await _wait_frames(5)
			_release_key(KEY_A)
			await _wait_frames(50)
			check("A attack %d hits once after closing range" % (hit_index + 1), dummy_health.hp == 2 - hit_index)
			if hit_index == 0:
				var impact_squash: Vector2 = level.dummy._hit_body_draw_scale_at(0.0)
				var impact_rebound: Vector2 = level.dummy._hit_body_draw_scale_at(0.14)
				var impact_rest: Vector2 = level.dummy._hit_body_draw_scale_at(FRMTrainingDummy.HIT_FEEDBACK_SECONDS)
				check("a real straw hit adds a squash-and-rebound to its art without scaling the collision body",
					level.dummy._hit_feedback_elapsed > 0.0
					and impact_squash.x > 1.0 and impact_squash.y < 1.0
					and impact_rebound.x < 1.0 and impact_rebound.y > 1.0
					and impact_rest.is_equal_approx(Vector2.ONE)
					and level.dummy.scale.is_equal_approx(Vector2.ONE))
			if hit_index < 2:
				check("dummy card confirms hit %d and displays the remaining HP" % (hit_index + 1),
					dummy_title != null and dummy_title.text == "练习草人 · HP %d/3" % (2 - hit_index)
					and dummy_status != null and dummy_status.text.contains("命中"))
			else:
				check("final hit changes the card from remaining HP to an explicit completed state",
					dummy_title != null and dummy_title.text == "草人练习已完成 · 可修习口诀"
					and dummy_status != null and not dummy_status.visible)
		check("real A attacks lower dummy HP to zero and complete practice", dummy_health.hp == 0 and level.campaign.has_flag("frm_basic_dummy_practice"))
		check("defeated straw card clearly marks the basic practice complete", dummy_title != null
			and dummy_title.text == "草人练习已完成 · 可修习口诀"
			and dummy_health_bar != null and not dummy_health_bar.visible
			and dummy_status != null and not dummy_status.visible
			and dummy_attack_hint != null and not dummy_attack_hint.visible)
		check("practice yields one real XP award", _xp() == 26)
	var completed_campaign_snapshot: Dictionary = level.campaign.get_data().duplicate(true)
	var completed_practice_xp := _xp()
	check("saving completed dummy practice does not rewrite the accepted campaign state",
		DataManager.save_game() == OK and level.campaign.get_data() == completed_campaign_snapshot)
	get_tree().paused = false
	level.queue_free()
	await _wait_frames(5)
	DataManager.load_game()
	level = await _wait_for_map("frm_map_shenshou_valley", 360)
	check("Continue restores the valley with completed dummy practice", level != null
		and level.campaign.has_flag("frm_basic_dummy_practice"))
	if level != null:
		player = Globals.get_player(1)
		owner = DataManager.get_file_data()
		dummy_health = level.dummy_health
		var reloaded_dummy_title := level.dummy.find_child("TargetTitle", true, false) as Label
		var reloaded_dummy_status := level.dummy.find_child("TargetStatus", true, false) as Label
		var reloaded_dummy_bar := level.dummy.find_child("TargetHealthBar", true, false) as ProgressBar
		var reloaded_dummy_hint := level.dummy.find_child("TargetAttackHint", true, false) as Label
		check("Continue marks the practice complete without treating transient target HP as saved progress",
			level.campaign.get_data() == completed_campaign_snapshot
			and dummy_health != null and dummy_health.hp == 3
			and reloaded_dummy_title != null and reloaded_dummy_title.text == "草人练习已完成 · 可修习口诀"
			and reloaded_dummy_bar != null and not reloaded_dummy_bar.visible
			and reloaded_dummy_status != null and not reloaded_dummy_status.visible
			and reloaded_dummy_hint != null and not reloaded_dummy_hint.visible)
		var reloaded_practice_xp := _xp()
		check("reopening completed practice is rejected without another XP award",
			not await _interact(level, "dummy_practice") and _xp() == reloaded_practice_xp
			and reloaded_practice_xp == completed_practice_xp
			and level.campaign.get_data() == completed_campaign_snapshot
			and level.campaign.chapter_id == "frm_seven_mystic_gate"
			and level._objective_target_id() == "formula_instruction")
	var sparring_campaign_snapshot: Dictionary = level.campaign.get_data()
	var sparring_xp_snapshot := _xp()
	var sparring_quest_snapshot: Dictionary = owner.game_data.quest_state.duplicate(true)
	check("CH0006 optional sparring opens both existing AI opponents after supervised practice",
		await _interact(level, "g08_optional_practice")
		and level._g08_practice_mode == "starter"
		and level._g08_practice_encounter != null
		and level._g08_practice_encounter.active
		and level._g08_practice_encounter.enemies.size() == 2)
	await _capture_g08_sparring_visual_if_requested()
	var dummy_target_panel := level.dummy.find_child("TrainingTargetPanel", true, false) as Control
	check("sparring hides the nearby straw card so its A hint does not compete with the opponent",
		dummy_target_panel != null and not dummy_target_panel.visible)
	var starter_encounter := level._g08_practice_encounter
	var feedback_position_before := player.global_position
	var feedback_viewport := get_viewport().get_visible_rect().size
	player.global_position = player.get_canvas_transform().affine_inverse() * Vector2(feedback_viewport.x * 0.5, feedback_viewport.y - 100.0)
	level._show_message("攻击命中；正在收招。")
	var feedback_actor_position: Vector2 = player.get_global_transform_with_canvas().origin
	var feedback_actor_rect := Rect2(feedback_actor_position - Vector2(28, 54), Vector2(56, 70))
	print("PRACTICE_FEEDBACK_GEOMETRY actor=", feedback_actor_rect, " panel=", level._world_message_panel.get_global_rect(), " active=", level.is_optional_practice_active(), " visible=", level._world_message_panel.visible)
	check("practice feedback remains visible without covering the player near the lower HUD",
		level._world_message_panel.visible
		and not level._world_message_panel.get_global_rect().intersects(feedback_actor_rect))
	var feedback_clears_opponents := true
	for opponent: G08PracticeEnemy in starter_encounter.enemies:
		if opponent.visible and not opponent.defeated:
			var opponent_screen: Vector2 = opponent.get_global_transform_with_canvas().origin
			feedback_clears_opponents = feedback_clears_opponents and not level._world_message_panel.get_global_rect().intersects(
				Rect2(opponent_screen - Vector2(28, 54), Vector2(56, 70)))
	check("practice feedback also leaves live opponents and their HP visible", feedback_clears_opponents)
	player.global_position = feedback_position_before
	var starter_ranged_enemy: G08PracticeEnemy = starter_encounter.enemies[1] \
		if starter_encounter != null and starter_encounter.enemies.size() > 1 else null
	check("CH0006 starter A input stays available while later Host-gated techniques remain locked",
		starter_encounter != null and starter_encounter.starter_accessibility_mode
		and not level._technique_input_allowed())
	if starter_encounter != null and starter_encounter.active and not starter_encounter.enemies.is_empty():
		var starter_enemy := starter_encounter.enemies[0]
		var opening_direction := player.global_position.direction_to(starter_enemy.global_position)
		var starter_objective_panel := starter_encounter.find_child("PracticeObjectivePanel", true, false) as Control
		var starter_objective_label := starter_encounter.find_child("PracticeObjectiveLabel", true, false) as Label
		check("starter sparring offers both attack-pattern choices with clear range and facing guidance",
			starter_encounter.priority_target_id == &"practice_rusher"
			and starter_encounter.starter_accessibility_mode
			and not starter_encounter.target_order_required
			and starter_encounter.enemies.size() == 2
			and starter_enemy.health_controller.max_hp == 8
			and starter_enemy.health_controller.hp == 8
			and starter_enemy.health_meter.maximum_hp == 8
			and starter_enemy.health_meter.current_hp == 8
			and starter_enemy.weapon != null and starter_enemy.weapon.power == 1
			and starter_enemy.weapon.speed >= 2.5
			and starter_enemy.tuning.windup_seconds >= 2.0
			and starter_enemy.tuning.recovery_seconds >= 2.0
			and not starter_enemy.tuning.combo_followup_enabled
			and starter_ranged_enemy != null and starter_ranged_enemy.visible
			and starter_ranged_enemy.health_controller.max_hp == 8
			and starter_ranged_enemy.health_controller.hp == 8
			and starter_ranged_enemy.weapon != null and starter_ranged_enemy.weapon.power == 1
			and starter_ranged_enemy.tuning.attack_pattern == G08EnemyTuning.PATTERN_FAN_VOLLEY
			and starter_ranged_enemy.tuning.windup_seconds >= 2.0
			and (player.get_node("StateMachine/hurt") as StateImpulse).impulse_force == G08PracticeEncounter.STARTER_PLAYER_HURT_IMPULSE
			and starter_objective_panel != null
			and starter_objective_panel.position.x >= 8.0 and starter_objective_panel.position.x + starter_objective_panel.size.x <= 176.0
			and starter_objective_panel.size.x <= 168.0
			and starter_objective_panel.position.y >= 140.0 and starter_objective_panel.position.y + starter_objective_panel.size.y <= 232.0
			and starter_objective_panel.size.y <= 92.0
			and starter_objective_label != null and starter_objective_label.visible
			and starter_objective_label.text.contains("先后任选")
			and starter_objective_label.text.contains("横扫待打")
			and starter_objective_label.text.contains("扇形待打")
			and starter_objective_label.text.contains("50 px")
			and starter_objective_label.text.contains("按 A")
			and player.global_position.distance_to(starter_enemy.global_position) <= 50.0
			and player.facing.dot(opening_direction) > 0.99)
		# Keep this route focused on the melee hit contract; the separate combat
		# pattern runner exercises the live fan-volley AI and projectile path.
		if starter_ranged_enemy != null:
			starter_ranged_enemy.combat_brain.disabled = true
		var viewport_640x400 := Vector2(640.0, 400.0)
		var camera := level.get_node_or_null("GameCamera2D") as Camera2D
		var zoom := camera.zoom if camera != null else Vector2.ONE
		var bounds := FRMWorldGeometry.PLAYABLE_BOUNDS
		var camera_center := Vector2(
			clampf(player.global_position.x, bounds.position.x + viewport_640x400.x / (2.0 * zoom.x), bounds.end.x - viewport_640x400.x / (2.0 * zoom.x)),
			clampf(player.global_position.y, bounds.position.y + viewport_640x400.y / (2.0 * zoom.y), bounds.end.y - viewport_640x400.y / (2.0 * zoom.y)))
		var player_screen_position := viewport_640x400 * 0.5 + (player.global_position - camera_center) * zoom
		var enemy_screen_position := viewport_640x400 * 0.5 + (starter_enemy.global_position - camera_center) * zoom
		check("starter player and opponent spawn clear of the 640x400 lower interaction bar",
			player_screen_position.y >= 0.0 and player_screen_position.y + 28.0 < 338.0
			and enemy_screen_position.y >= 0.0 and enemy_screen_position.y + 24.0 < 338.0)
		check("starter sparring opens with Han facing the opponent and readable low training damage",
			player.facing.dot(opening_direction) > 0.99
			and starter_enemy.weapon != null and starter_enemy.weapon.power == 1
			and starter_enemy.health_controller.max_hp == 8
			and starter_enemy.health_controller.hp == 8
			and starter_enemy.health_meter.maximum_hp == 8
			and starter_enemy.health_meter.current_hp == 8
			and starter_enemy.health_meter != null and starter_enemy.health_meter.width >= 52.0
			and starter_enemy.health_meter.height >= 6.0)
		var starter_hp_before := starter_enemy.health_controller.hp
		var impact_count_before_miss: int = level._g08_practice_hit_sfx_count
		starter_enemy.combat_brain.disabled = true
		starter_enemy.velocity = Vector2.ZERO
		player.global_position = starter_enemy.global_position + Vector2(55, 0)
		player.facing = Vector2.LEFT
		_press_key(KEY_A)
		Input.flush_buffered_events()
		check("out-of-range A input immediately explains the miss", level.message_label.text.contains("攻击落空"))
		await _wait_frames(18)
		_release_key(KEY_A)
		await _wait_frames(35)
		check("out-of-range A swing explains the miss without changing enemy HP",
			level.message_label.text.contains("攻击落空") and starter_enemy.health_controller.hp == starter_hp_before
			and level._g08_practice_hit_sfx_count == impact_count_before_miss)
		var starter_hit_events: Array[Dictionary] = []
		starter_enemy.hit_received.connect(func(source: Node2D, amount: int, technique_id: StringName) -> void:
			if source == player and technique_id == G08CultivationCombatAdapter.PRACTICE_STRIKE:
				starter_hit_events.append({"amount": amount, "technique_id": technique_id}))
		player.global_position = starter_enemy.global_position + Vector2(45, 0)
		player.facing = Vector2.LEFT.rotated(deg_to_rad(45.0))
		player.velocity = Vector2.ZERO
		var impact_count_before_hit: int = level._g08_practice_hit_sfx_count
		await _wait_frames(6)
		_press_key(KEY_A)
		await _wait_frames(5)
		_release_key(KEY_A)
		await _wait_frames(8)
		check("early practice attack uses the real hitbox and emits enemy hit feedback",
			starter_enemy.health_controller.hp < starter_hp_before and starter_hit_events.size() == 1
			and starter_hit_events[0].get("technique_id") == G08CultivationCombatAdapter.PRACTICE_STRIKE
			and starter_hp_before - starter_enemy.health_controller.hp == int(starter_hit_events[0].get("amount", -1)))
		var impact_sfx: AudioStreamPlayer = level.get_node_or_null("PracticeHitSFX") as AudioStreamPlayer
		check("a real hit plays one short cue through the live SFX volume bus", impact_sfx != null
			and impact_sfx.bus == "SFX" and impact_sfx.max_polyphony == 2
			and impact_sfx.stream is AudioStreamWAV and level._g08_practice_hit_sfx_count == impact_count_before_hit + 1)
		var resolved_hit_feedback_observed := level.message_label.text.contains("攻击命中") \
			and level.message_label.text.contains("收招")
		check("starter A input uses exactly one bounded practice hit even when the player has a native weapon",
			player.weapon != null and starter_hit_events.size() == 1
			and starter_hit_events[0].get("technique_id") == G08CultivationCombatAdapter.PRACTICE_STRIKE)
		var message_before_unrelated_hit := level.message_label.text
		var impact_count_before_unrelated_hit: int = level._g08_practice_hit_sfx_count
		starter_enemy.hit_received.emit(starter_enemy, 1, G08CultivationCombatAdapter.FIREBALL)
		starter_enemy.hit_received.emit(player, 1, &"unsupported_action")
		check("non-player sources and unknown action IDs do not emit practice hit feedback",
			level.message_label.text == message_before_unrelated_hit
			and level._g08_practice_hit_sfx_count == impact_count_before_unrelated_hit)
		var hp_after_starter_hit := starter_enemy.health_controller.hp
		_press_key(KEY_A)
		await _wait_frames(1)
		_release_key(KEY_A)
		check("A during attack recovery explains the wait without another damage event",
			level.message_label.text.contains("正在收招") and starter_enemy.health_controller.hp == hp_after_starter_hit)
		check("successful A feedback names hit and recovery after the action actually resolves",
			resolved_hit_feedback_observed)
		var message_before_inactive_hit := level.message_label.text
		var impact_count_before_inactive_hit: int = level._g08_practice_hit_sfx_count
		level._g08_practice_attack_in_progress = true
		level._g08_practice_attack_hit = true
		level._g08_practice_attack_technique = &"weapon"
		starter_encounter.active = false
		starter_enemy.hit_received.emit(player, 1, G08CultivationCombatAdapter.FIREBALL)
		check("late practice hit after encounter deactivation is silent and clears stale attack state",
			level.message_label.text == message_before_inactive_hit
			and level._g08_practice_hit_sfx_count == impact_count_before_inactive_hit
			and not level._g08_practice_attack_in_progress
			and not level._g08_practice_attack_hit
			and level._g08_practice_attack_technique == &"")
		starter_encounter.active = true
		# Clear the new ranged opponent first so the existing final-melee-hit
		# feedback assertions still exercise the encounter's actual last target.
		starter_ranged_enemy.health_controller.immortal = false
		starter_ranged_enemy.health_controller.change_hp(
			-starter_ranged_enemy.health_controller.hp, "starter final hit fixture")
		await _wait_frames(2)
		await _wait_frames(40)
		player.global_position = starter_enemy.global_position + Vector2(45, 0)
		player.facing = Vector2.LEFT.rotated(deg_to_rad(45.0))
		player.velocity = Vector2.ZERO
		starter_enemy.health_controller.immortal = false
		var impact_count_before_actual_finishing_hit: int = level._g08_practice_hit_sfx_count
		_press_key(KEY_A)
		await _wait_frames(5)
		_release_key(KEY_A)
		await _wait_frames(2)
		var starter_win_host_resolved := not starter_encounter.active \
			and level._g08_practice_final_hit_feedback_pending
		check("two ordinary A strikes deal lethal damage to the starter within the HUD range",
			starter_enemy.health_controller.hp == 0 and starter_hit_events.size() == 2
			and starter_hit_events[1].get("technique_id") == G08CultivationCombatAdapter.PRACTICE_STRIKE)
		check("Host resolves the round after the lethal practice strike", starter_win_host_resolved)
		check("the lethal ordinary A strike plays one impact cue",
			level._g08_practice_hit_sfx_count == impact_count_before_actual_finishing_hit + 1)
		check("finished starter sparring remains replayable as optional practice",
			await _interact(level, "g08_optional_practice") and starter_encounter.active)
		starter_encounter.active = true
		starter_ranged_enemy.health_controller.immortal = false
		starter_ranged_enemy.health_controller.change_hp(
			-starter_ranged_enemy.health_controller.hp, "starter replay final hit fixture")
		await _wait_frames(2)
		starter_enemy.health_controller.immortal = false
		starter_enemy.health_controller.hp = 1
		var impact_count_before_synthetic_finishing_hit: int = level._g08_practice_hit_sfx_count
		starter_enemy.health_controller.change_hp(-1, "finishing hit regression")
		await _wait_frames(2)
		var host_resolved_before_late_hit := not starter_encounter.active \
			and level._g08_practice_final_hit_feedback_pending
		starter_enemy.hit_received.emit(player, 1, &"weapon")
		check("a completed starter bout preserves delayed final-hit feedback after Host resolution",
			host_resolved_before_late_hit and not starter_encounter.active
			and level._g08_practice_hit_sfx_count == impact_count_before_synthetic_finishing_hit + 1
			and level.message_label.text.contains("武器攻击命中并结束练习回合")
			and not level._g08_practice_final_hit_feedback_pending
			and dummy_target_panel != null and dummy_target_panel.visible)
		check("early sparring leaves Host campaign, XP and quest progression unchanged",
			level.campaign.get_data() == sparring_campaign_snapshot
			and _xp() == sparring_xp_snapshot
			and owner.game_data.quest_state == sparring_quest_snapshot)
		starter_encounter.queue_free()
		level._g08_practice_encounter = null
		await _wait_frames(4)
		check("starter cleanup restores the player's normal hurt knockback",
			(player.get_node("StateMachine/hurt") as StateImpulse).impulse_force == -450.0)
	var formula_target: Dictionary = level._target_by_id("formula_instruction")
	player.global_position = level.to_global(formula_target.position)
	player.velocity = Vector2.ZERO
	await _wait_frames(18)
	var proposal_context: Dictionary = level.get_mo_agent_context()
	check("CH0006 Mo-agent context advances only to the nearby first-instructions beat", proposal_context.get("source_chapter_number") == 6 and proposal_context.get("beat_id") == "frm_beat_first_instructions")
	if not _agent_off_mode and character_ui != null and bridge != null and not proposal_context.is_empty():
		character_ui.call("open_page", "agent")
		var proposal_opt_in := character_ui.find_child("LocalAgentOptIn", true, false) as CheckButton
		var proposal_input := character_ui.find_child("LocalAgentInput", true, false) as LineEdit
		var proposal_submit := character_ui.find_child("LocalAgentSubmit", true, false) as Button
		proposal_opt_in.toggled.emit(true)
		proposal_input.text = "草人练习的建议是什么？"
		var proposal_quest_snapshot: Dictionary = owner.game_data.quest_state.duplicate(true)
		var proposal_campaign_snapshot: Dictionary = level.campaign.get_data()
		var proposal_inventory_snapshot := _inventory_signature(player)
		var proposal_xp_snapshot := _xp()
		proposal_submit.pressed.emit()
		var proposal_status := character_ui.find_child("LocalAgentStatus", true, false) as Label
		check("Host bounds the CH0006 presentation-only proposal without applying a world action", bridge.agent_provider.call_count == 3 and proposal_status != null and proposal_status.text.contains("Host 仅验证了演示请求") and owner.game_data.quest_state == proposal_quest_snapshot and level.campaign.get_data() == proposal_campaign_snapshot and _inventory_signature(player) == proposal_inventory_snapshot and _xp() == proposal_xp_snapshot)
		character_ui.call("close_page")
	check("formula cannot be examined before instruction or duplicated", not await _interact(level, "formula_exam") and not await _interact(level, "formula_session"))
	var formula_quest_snapshot: Dictionary = owner.game_data.quest_state.duplicate(true)
	check("formula lesson removes temporary practice gear", await _interact(level, "formula_instruction") and player.weapon == null and not _has_item(player, "草人练习木条（游戏化适配）", 1))
	var mo_practice_explore: Dictionary = owner.game_data.npc_personal_state.get("frm_char_mo_dafu", {}).get("frm_character_explore", {})
	check("source-valid Mo reacts to CH0006 formula instruction and keeps it as bounded private memory",
		level._npc_presence_actor != null and level._npc_presence_actor._world_reaction_text == "站稳，再练口诀。"
		and mo_practice_explore.get("topics_seen", []).has("formula")
		and owner.game_data.quest_state == formula_quest_snapshot)
	var formula_trial := level._formula_practice_trial
	var formula_practice_completed := formula_trial != null
	for session_index in range(4):
		if not formula_practice_completed:
			break
		formula_practice_completed = await _interact(level, "formula_session") \
			and formula_trial.is_active() and not player.input_enabled \
			and level.campaign.formula_sessions == session_index
		if not formula_practice_completed:
			break
		formula_trial._begin_attempt(&"steady")
		for _beat in range(formula_trial.get_required_beats()):
			formula_trial._beat_elapsed = formula_trial.current_target_seconds
			formula_trial._register_tap()
		formula_practice_completed = formula_trial.phase == G08FormulaPracticeTrial.Phase.RECORDED \
			and level.campaign.formula_sessions == session_index + 1
		formula_trial._close_recorded_session()
		formula_practice_completed = formula_practice_completed and player.input_enabled
	check("four operated practice intervals enable the one CH0008 formula exam",
		formula_practice_completed and level.campaign.formula_sessions == 4
		and await _interact(level, "formula_exam") and level.campaign.has_flag("frm_formal_disciple"))
	check("exam is one-time and CH0007 recap does not duplicate it", not await _interact(level, "formula_exam") and await _interact(level, "after_exam_state"))
	check("red-water route stays locked before first-layer pass", not level._route_is_open("red_water_peak"))
	check("exam and first-layer progression each grant their own XP", await _interact(level, "first_layer") and _xp() == 44 and level._route_is_open("red_water_peak"))
	check("standard Transfer reaches Red Water Peak for CH0010", await _travel(level, "visit_red_water_peak", "frm_map_red_water_peak"))
	level = Globals.get_current_level() as FRMWorldLevel
	player = Globals.get_player(1)
	var weapon_lesson_target: Dictionary = level._target_by_id("ask_weapon_lessons")
	player.global_position = level.to_global(weapon_lesson_target.position)
	player.velocity = Vector2.ZERO
	await _wait_frames(4)
	var ch10_story_before_talk: Dictionary = owner.game_data.quest_state.duplicate(true)
	var ch10_xp_before_talk := _xp()
	var ch10_inventory_before_talk := _inventory_signature(player)
	var ch10_opened_mo_dialogue := level.talk_to_nearest_character()
	await _wait_frames(18)
	var ch10_dialogue_label := level.active_character_balloon.find_child("DialogueLabel", true, false) as RichTextLabel if is_instance_valid(level.active_character_balloon) else null
	check("the live CH0010 Mo actor uses the Red Water Peak weapon-question scene", ch10_opened_mo_dialogue
		and level._npc_presence_actor != null and level._npc_presence_actor.character_id == &"frm_char_mo_dafu"
		and level._npc_presence_actor.location_id == &"ask_weapon_lessons"
		and level._npc_presence_actor.source_chapter_number == 10)
	check("Mo's first CH0010 opening treats weapon lessons as Han's first request", ch10_dialogue_label != null
		and ch10_dialogue_label.is_visible_in_tree() and ch10_dialogue_label.visible_characters > 0
		and ch10_dialogue_label.text.contains("赤水峰") and ch10_dialogue_label.text.contains("你想学兵器")
		and ch10_dialogue_label.text.contains("我不教这个") and not ch10_dialogue_label.text.contains("还要问"))
	check("the stage-specific conversation alone does not settle a quest or change player resources", owner.game_data.quest_state == ch10_story_before_talk
		and _xp() == ch10_xp_before_talk and _inventory_signature(player) == ch10_inventory_before_talk)
	if is_instance_valid(level.active_character_balloon):
		level.active_character_balloon.queue_free()
		await _wait_frames(2)
	check("Peak route begins with the source-backed weapon lesson question", level.exploration_map._navigation_target_id == "ask_weapon_lessons")
	var lesson_refused := await _interact(level, "ask_weapon_lessons")
	await get_tree().create_timer(0.1).timeout
	check("weapon lesson refusal advances the independent Peak objective", lesson_refused
		and level.exploration_map._navigation_target_id == "watch_zhang_tie"
		and level.campaign.has_flag("frm_mo_refused_weapon_lessons")
		and not level.campaign.has_flag("frm_xiang_jia_gong_learned"))
	var mo_after_refusal_session := _new_mo_peak_dialogue_session()
	var mo_after_refusal_opening := await _read_character_opening(mo_after_refusal_session, &"frm_char_mo_dafu", 10, level)
	check("after Mo refuses once, his CH0010 opening acknowledges the answered request",
		mo_after_refusal_opening != null
		and mo_after_refusal_opening.text.contains("兵器一事我已答过")
		and not mo_after_refusal_opening.text.contains("还要问"))
	var zhang_tie_target: Dictionary = level._target_by_id("watch_zhang_tie")
	player.global_position = level.to_global(zhang_tie_target.position)
	player.velocity = Vector2.ZERO
	await _wait_frames(2)
	level._sync_npc_presence()
	var zhang_peak_actor := level._npc_presence_actor
	check("CH0010 Zhang is mounted at his Red Water Peak practice anchor",
		zhang_peak_actor != null
		and zhang_peak_actor.is_present()
		and zhang_peak_actor.character_id == &"frm_char_zhang_tie"
		and zhang_peak_actor.location_id == &"watch_zhang_tie"
		and zhang_peak_actor.source_chapter_number == 10)
	var zhang_peak_session: FRMCharacterInteraction = zhang_peak_actor.interaction_session if zhang_peak_actor != null else null
	var zhang_peak_formula_first := await _read_zhang_peak_topic(zhang_peak_session, level, "说起墨大夫教的口诀")
	var zhang_peak_formula_first_reply: DialogueLine = zhang_peak_formula_first.get("reply") as DialogueLine
	check("Zhang's CH0010 formula reply matches his Elephant Armor practice on Red Water Peak",
		zhang_peak_formula_first_reply != null
		and zhang_peak_formula_first_reply.text.contains("象甲功")
		and not zhang_peak_formula_first_reply.text.contains("草人")
		and not zhang_peak_formula_first_reply.text.contains("站桩"))
	var zhang_peak_formula_repeat := await _read_zhang_peak_topic(zhang_peak_session, level, "说起墨大夫教的口诀")
	var zhang_peak_formula_repeat_reply: DialogueLine = zhang_peak_formula_repeat.get("reply") as DialogueLine
	check("Zhang's repeated CH0010 formula reply keeps the current Peak practice context",
		zhang_peak_formula_repeat_reply != null
		and zhang_peak_formula_repeat_reply.text.contains("象甲功")
		and not zhang_peak_formula_repeat_reply.text.contains("草人")
		and not zhang_peak_formula_repeat_reply.text.contains("站桩"))
	var zhang_before_observation_session := _new_zhang_peak_method_session()
	var zhang_before_observation := await _read_zhang_peak_method(zhang_before_observation_session, level)
	var zhang_before_observation_reply: DialogueLine = zhang_before_observation.get("reply") as DialogueLine
	check("before Han watches the bout, Zhang only reports his own Elephant Armor practice",
		not level.campaign.has_flag("frm_zhang_tie_observed_bout")
		and zhang_before_observation_reply != null
		and zhang_before_observation_reply.text.contains("我在赤水峰练的是象甲功")
		and not zhang_before_observation_reply.text.contains("刚才你也看过"))
	var observed_zhang_tie := await _interact(level, "watch_zhang_tie")
	await get_tree().create_timer(0.1).timeout
	check("observing Zhang Tie is a one-time, no-reward authored objective", observed_zhang_tie
		and level.exploration_map._navigation_target_id == "green_bottle"
		and level.campaign.has_flag("frm_zhang_tie_observed_bout")
		and not level.campaign.has_flag("frm_xiang_jia_gong_learned"))
	level._sync_npc_presence()
	var zhang_after_observation_actor := level._npc_presence_actor
	check("the CH0010 Zhang actor remains at the observation anchor for the follow-up",
		zhang_after_observation_actor != null
		and zhang_after_observation_actor.is_present()
		and zhang_after_observation_actor.character_id == &"frm_char_zhang_tie"
		and zhang_after_observation_actor.location_id == &"watch_zhang_tie"
		and zhang_after_observation_actor.source_chapter_number == 10)
	var zhang_after_observation_session: FRMCharacterInteraction = zhang_after_observation_actor.interaction_session if zhang_after_observation_actor != null else null
	var zhang_after_observation := await _read_zhang_peak_method(zhang_after_observation_session, level)
	var zhang_after_observation_reply: DialogueLine = zhang_after_observation.get("reply") as DialogueLine
	check("after Han watches the bout, Zhang connects his Elephant Armor to what the player saw",
		zhang_after_observation_reply != null
		and zhang_after_observation_reply.text.contains("象甲功")
		and zhang_after_observation_reply.text.contains("刚才你也看过")
		and zhang_after_observation_reply.text.contains("不是你练的口诀"))
	var zhang_after_observation_repeat := await _read_zhang_peak_method(zhang_after_observation_session, level)
	var zhang_after_observation_repeat_reply: DialogueLine = zhang_after_observation_repeat.get("reply") as DialogueLine
	check("Zhang's repeated answer still reflects the observed bout",
		zhang_after_observation_repeat_reply != null
		and zhang_after_observation_repeat_reply.text.contains("你刚才看过了")
		and zhang_after_observation_repeat_reply.text.contains("各自把师傅教的功课练好"))
	var zhang_existing_topic_after_observation := await _read_zhang_peak_method(zhang_before_observation_session, level)
	var zhang_existing_topic_reply: DialogueLine = zhang_existing_topic_after_observation.get("reply") as DialogueLine
	check("an already-open method topic updates after the Host records the player's observation",
		zhang_existing_topic_reply != null
		and zhang_existing_topic_reply.text.contains("你刚才看过了")
		and zhang_existing_topic_reply.text.contains("象甲功"))
	var observed_peak_state: Dictionary = level.campaign.get_data().duplicate(true)
	var observed_peak_xp := _xp()
	var observed_peak_inventory := _inventory_signature(player)
	check("revisiting Zhang Tie's practice is read-only", not await _interact(level, "watch_zhang_tie")
		and level.campaign.get_data() == observed_peak_state and _xp() == observed_peak_xp
		and _inventory_signature(player) == observed_peak_inventory)
	var scree_drill: Node = level.get_node_or_null("PeakScreeDrill")
	var scree_target: Dictionary = level._target_by_id("peak_scree_drill")
	var scree_campaign_before: Dictionary = level.campaign.get_data().duplicate(true)
	var scree_xp_before := _xp()
	var scree_inventory_before := _inventory_signature(player)
	var scree_hp_before := player.health_controller.hp
	check("Red Water Peak offers an optional, repeatable movement drill at the existing ridge hazard",
		scree_drill != null and not scree_target.is_empty()
		and str(scree_target.get("label", "")).contains("落石")
		and int(scree_drill.get("state")) == PeakScreeDrillScript.DrillState.READY)
	check("Host rejects a scree hit request before an attempt reaches impact",
		scree_drill != null and level.resolve_peak_scree_drill_miss() == &"rejected"
		and player.health_controller.hp == scree_hp_before)
	if scree_drill != null:
		scree_drill.set_process(false)
	var scree_round_started := await _interact(level, "peak_scree_drill")
	check("interacting at the ridge starts the four-stage, 36-cue course",
		scree_round_started and scree_drill != null
		and int(scree_drill.get("state")) == PeakScreeDrillScript.DrillState.WINDUP
		and int(scree_drill.get("attempts_started")) == 1
		and PeakScreeDrillScript.ROUND_STRIKE_COUNTS.size() == 4
		and PeakScreeDrillScript.TOTAL_STRIKES == 36
		and PeakScreeDrillScript.DrillState.ROUND_SUCCESS == 3
		and PeakScreeDrillScript.DrillState.ROUND_FAILURE == 4
		and PeakScreeDrillScript.DrillState.ROUND_BREAK == 5
		and int(scree_drill.get("current_stage_index")) == 1
		and str(scree_drill.get("current_stage_name")) == "单点落石"
		and scree_drill.get("current_stage_rule_id") == &"single_ring"
		and int(scree_drill.get("current_stage_strike_total")) == 6
		and level.message_label.text.contains("第 1/4 段")
		and level.message_label.text.contains("第 1/6 次")
		and level.message_label.text.contains("单点落石")
		and level.message_label.text.contains("离开红圈")
		and level.message_label.text.contains("Esc退出"))
	if scree_drill != null:
		var cancel_course := InputEventAction.new()
		cancel_course.action = "ui_cancel"
		cancel_course.pressed = true
		scree_drill.call("_input", cancel_course)
		check("Escape exits a live course without a hit and leaves E available to restart",
			int(scree_drill.get("state")) == PeakScreeDrillScript.DrillState.READY
			and int(scree_drill.get("failed_attempts")) == 0
			and player.health_controller.hp == scree_hp_before
			and level.campaign.get_data() == scree_campaign_before
			and level.message_label.text.contains("已退出本次课程，未受伤"))
		scree_round_started = await _interact(level, "peak_scree_drill")
		check("the ridge marker's E action starts a fresh course after Escape",
			scree_round_started
			and int(scree_drill.get("attempts_started")) == 2
			and int(scree_drill.get("state")) == PeakScreeDrillScript.DrillState.WINDUP)
		var first_safe_direction: Vector2 = scree_drill.get("_safe_direction")
		var first_strike_origin: Vector2 = scree_drill.get("_start_position")
		player.global_position = first_strike_origin - first_safe_direction * (PeakScreeDrillScript.EVASION_DISTANCE + 2.0)
		scree_drill.call("_process", 0.05)
		var wrong_lane_rejected := int(scree_drill.get("current_round_evasions")) == 0
		player.global_position = first_strike_origin + first_safe_direction * (PeakScreeDrillScript.EVASION_DISTANCE + 2.0)
		scree_drill.call("_process", 0.05)
		var correct_lane_confirmed := (
			int(scree_drill.get("current_round_evasions")) == 0
			and int(scree_drill.get("state")) == PeakScreeDrillScript.DrillState.WINDUP
			and level.message_label.text.contains("躲开了！")
		)
		player.global_position = first_strike_origin
		scree_drill.call("_process", 0.05)
		var returning_to_impact_zone_cancels_safety := level.message_label.text.contains("又回到红圈内")
		player.global_position = first_strike_origin + first_safe_direction * (PeakScreeDrillScript.EVASION_DISTANCE + 2.0)
		scree_drill.call("_process", 0.05)
		scree_drill.call("_process", float(scree_drill.get("_remaining_seconds")))
		var first_strike_evaded := int(scree_drill.get("current_round_evasions")) == 1
		var between_first_and_second := int(scree_drill.get("state")) == PeakScreeDrillScript.DrillState.INTERMISSION
		check("the marked lane must stay clear through impact before the dodge counts",
			wrong_lane_rejected and correct_lane_confirmed and returning_to_impact_zone_cancels_safety
			and first_strike_evaded and between_first_and_second)
		scree_drill.call("_process", PeakScreeDrillScript.INTERMISSION_SECONDS)
		var second_safe_direction: Vector2 = scree_drill.get("_safe_direction")
		var second_strike_origin: Vector2 = scree_drill.get("_start_position")
		player.global_position = second_strike_origin + second_safe_direction * (PeakScreeDrillScript.EVASION_DISTANCE + 2.0)
		scree_drill.call("_process", 0.05)
		scree_drill.call("_process", float(scree_drill.get("_remaining_seconds")))
		check("successive marked dodges advance without changing HP",
			int(scree_drill.get("current_round_evasions")) == 2
			and int(scree_drill.get("state")) == PeakScreeDrillScript.DrillState.INTERMISSION
			and player.health_controller.hp == scree_hp_before)
		scree_drill.call("_process", PeakScreeDrillScript.INTERMISSION_SECONDS)
		scree_drill.call("_process", float(PeakScreeDrillScript.ROUND_WARNING_SECONDS[0]))
		check("missing a marked dodge ends the course with one bounded Host hit and clear retry feedback",
			int(scree_drill.get("state")) == PeakScreeDrillScript.DrillState.ROUND_FAILURE
			and int(scree_drill.get("failed_attempts")) == 1
			and int(scree_drill.get("failed_evasions")) == 1
			and player.health_controller.hp == scree_hp_before - 1
			and level.message_label.text.contains("2/6")
			and level.message_label.text.contains("从第一段重试"))
		check("a failed drill round changes no Host campaign, XP, or inventory state",
			level.campaign.get_data() == scree_campaign_before and _xp() == scree_xp_before
			and _inventory_signature(player) == scree_inventory_before)
		player.global_position = level.to_global(scree_target.position)
		var scree_retry_started := await _interact(level, "peak_scree_drill")
		var retry_begins_at_strike_one := (
			scree_retry_started
			and int(scree_drill.get("attempts_started")) == 3
			and int(scree_drill.get("current_round_evasions")) == 0
			and int(scree_drill.get("state")) == PeakScreeDrillScript.DrillState.WINDUP
		)
		for round_index in range(PeakScreeDrillScript.ROUND_STRIKE_COUNTS.size()):
			var strikes_in_round := int(PeakScreeDrillScript.ROUND_STRIKE_COUNTS[round_index])
			for strike_index in range(strikes_in_round):
				if strike_index == 0:
					var stage_cue: String = level.message_label.text
					var expected_round_name: String = PeakScreeDrillScript.ROUND_NAMES[round_index]
					if round_index == 0:
						check("the first stage retains its single-ring cue", stage_cue.contains(expected_round_name))
					elif round_index == 1:
						check("the second stage telegraphs the cross-slope sweep", stage_cue.contains(expected_round_name)
							and stage_cue.contains("横向红线"))
					elif round_index == 2:
						check("the third stage identifies the echo impact to clear", stage_cue.contains(expected_round_name)
							and stage_cue.contains("第二落点"))
					else:
						check("the fourth stage warns about paired wing falls", stage_cue.contains(expected_round_name)
							and stage_cue.contains("两翼碎石"))
				var safe_direction: Vector2 = scree_drill.get("_safe_direction")
				var strike_origin: Vector2 = scree_drill.get("_start_position")
				var exit_distance := PeakScreeDrillScript.EVASION_DISTANCE + 2.0
				if round_index == 2:
					player.global_position = strike_origin + safe_direction * (PeakScreeDrillScript.EVASION_DISTANCE + 2.0)
					check("the echo stage keeps the second marked impact dangerous",
						not bool(scree_drill.call("_is_in_safe_lane")))
					exit_distance = PeakScreeDrillScript.ECHO_IMPACT_OFFSET + PeakScreeDrillScript.ECHO_IMPACT_RADIUS + 2.0
				elif round_index == 3:
					player.global_position = strike_origin + safe_direction * (PeakScreeDrillScript.EVASION_DISTANCE + 2.0)
					check("the final stage requires a deeper sidestep past the paired wings",
						not bool(scree_drill.call("_is_in_safe_lane")))
					exit_distance = 82.0
				player.global_position = strike_origin + safe_direction * exit_distance
				scree_drill.call("_process", 0.05)
				scree_drill.call("_process", float(scree_drill.get("_remaining_seconds")))
				if strike_index < strikes_in_round - 1:
					scree_drill.call("_process", PeakScreeDrillScript.INTERMISSION_SECONDS)
			if round_index < PeakScreeDrillScript.ROUND_STRIKE_COUNTS.size() - 1:
				scree_drill.call("_process", PeakScreeDrillScript.ROUND_BREAK_SECONDS)
		check("retry clears all four stages and records a session-only best time",
			retry_begins_at_strike_one
			and int(scree_drill.get("state")) == PeakScreeDrillScript.DrillState.ROUND_SUCCESS
			and int(scree_drill.get("current_round_evasions")) == 12
			and int(scree_drill.get("current_attempt_evasions")) == 36
			and int(scree_drill.get("current_course_evasions")) == 36
			and int(scree_drill.get("completed_rounds")) == 1
			and int(scree_drill.get("completed_stages")) == 4
			and int(scree_drill.get("successful_evasions")) == 38
			and int(scree_drill.get("failed_attempts")) == 1
			and int(scree_drill.get("best_clear_tenths")) > 0
			and int(scree_drill.get("failed_evasions")) == 1
			and player.health_controller.hp == scree_hp_before - 1
			and level.message_label.text.contains("36 次避让完成")
			and level.message_label.text.contains("刷新本场景会话最佳")
			and level.campaign.get_data() == scree_campaign_before
			and _xp() == scree_xp_before
			and _inventory_signature(player) == scree_inventory_before)
		var mastered_tier := int(scree_drill.get("mastery_tier"))
		player.global_position = level.to_global(scree_target.position)
		var mastery_retry_started := await _interact(level, "peak_scree_drill")
		var mastery_retry_warning := float(scree_drill.get("_remaining_seconds"))
		check("a full clear unlocks a faster, higher-tier replay of the existing drill",
			mastery_retry_started and mastered_tier == 1
			and int(scree_drill.get("mastery_tier")) == mastered_tier
			and int(scree_drill.get("state")) == PeakScreeDrillScript.DrillState.WINDUP
			and is_equal_approx(mastery_retry_warning,
				float(PeakScreeDrillScript.ROUND_WARNING_SECONDS[0]) - PeakScreeDrillScript.MASTERY_WARNING_STEP_SECONDS)
			and level.message_label.text.contains("第 2 阶课程"))
		var cancel_mastery_retry := InputEventAction.new()
		cancel_mastery_retry.action = "ui_cancel"
		cancel_mastery_retry.pressed = true
		scree_drill.call("_input", cancel_mastery_retry)
		check("leaving an advanced replay keeps its earned drill tier without changing Host, XP, or inventory",
			int(scree_drill.get("mastery_tier")) == mastered_tier
			and int(scree_drill.get("state")) == PeakScreeDrillScript.DrillState.READY
			and level.campaign.get_data() == scree_campaign_before
			and _xp() == scree_xp_before
			and _inventory_signature(player) == scree_inventory_before)
		player.health_controller.clear_recovery_invulnerability()
		player.health_controller.hp = 1
		player.global_position = level.to_global(scree_target.position)
		var low_health_attempt_started := bool(scree_drill.call("begin_attempt"))
		scree_drill.call("_process", float(PeakScreeDrillScript.ROUND_WARNING_SECONDS[0]))
		check("a failed round cannot knock the player below 1 HP",
			low_health_attempt_started and player.health_controller.hp == 1
			and int(scree_drill.get("mastery_tier")) == mastered_tier
			and int(scree_drill.get("failed_attempts")) == 2
			and int(scree_drill.get("state")) == PeakScreeDrillScript.DrillState.ROUND_FAILURE
			and level.message_label.text.contains("未能让生命降到 1 以下"))
		player.health_controller.clear_recovery_invulnerability()
		player.health_controller.hp = scree_hp_before
		player.global_position = level.to_global(Vector2(512, 420))
		await _wait_frames(2)
	else:
		check("peak scree interaction script is attached for an actionable drill", false)
	var hp_before_bottle: int = player.health_controller.hp
	check("green bottle is a real one-time item and HP effect is bounded adaptation", await _interact(level, "green_bottle") and _has_item(player, "无名绿色小瓶", 1) and player.health_controller.hp == maxi(hp_before_bottle - 1, 0))
	var bottle_conductor := level.get_node_or_null("NPSConductor") as NPSConductor
	if bottle_conductor != null and bottle_conductor.active:
		bottle_conductor.skip_all()
	await _wait_frames(2)
	var item_ui := level.get_node_or_null("FRMPlayerRpgUi") as CanvasLayer
	var bottle_inventory_opened := item_ui != null and bool(item_ui.call("open_page", "inventory"))
	var item_list := item_ui.find_child("InventoryList", true, false) as ItemList if item_ui != null else null
	var bottle_row := -1
	if item_list != null:
		for row_index in range(item_list.item_count):
			if item_list.get_item_text(row_index).contains("无名绿色小瓶"):
				bottle_row = row_index
				break
	if item_ui != null and bottle_row >= 0:
		item_ui.call("_on_inventory_item_selected", bottle_row)
	var bottle_detail := item_ui.find_child("ItemDetail", true, false) as Label if item_ui != null else null
	var item_action_button := item_ui.find_child("EquipButton", true, false) as Button if item_ui != null else null
	var bottle_inventory_before_action := _inventory_signature(player)
	var bottle_campaign_before_action: Dictionary = level.campaign.get_data()
	var bottle_hp_before_action: int = player.health_controller.hp
	check("inventory explains that the green bottle is a story item without direct use", bottle_inventory_opened and bottle_row >= 0 and bottle_detail != null and bottle_detail.text.contains("地图中的对应目标") and bottle_detail.text.contains("不能从背包直接使用或消耗") and item_action_button != null and item_action_button.disabled and item_action_button.text == "暂无使用动作")
	if item_ui != null:
		item_ui.call("_equip_selected")
		item_ui.call("close_page")
	check("refusing direct bottle use leaves inventory, Host campaign, and health unchanged", _inventory_signature(player) == bottle_inventory_before_action and level.campaign.get_data() == bottle_campaign_before_action and player.health_controller.hp == bottle_hp_before_action)
	var hp_after_bottle: int = player.health_controller.hp
	check("revisiting bottle cannot duplicate reward or HP loss", not await _interact(level, "green_bottle") and _has_item(player, "无名绿色小瓶", 1) and player.health_controller.hp == hp_after_bottle)
	check("chapter two completes only at the CH0010 bottle discovery", level.campaign.has_flag("frm_chapter_two_complete") and level.campaign.chapter_id == "frm_seven_mystic_gate")
	var peak_quest_state: Dictionary = DataManager.get_file_data().game_data.quest_state.duplicate(true)
	var peak_scree_target_id: String = level.exploration_map.get_discovery_target_ids()[1]
	check("Peak accepts a local exploration note without changing completed quests", await _interact(level, peak_scree_target_id)
		and _owner_has_discovery("frm_map_red_water_peak", "summit_scree")
		and DataManager.get_file_data().game_data.quest_state == peak_quest_state)
	var valley_returned := await _travel(level, "return_to_shenshou_valley", "frm_map_shenshou_valley")
	check("standard Transfer returns from Red Water Peak to Shen Shou Valley", valley_returned)
	level = Globals.get_current_level() as FRMWorldLevel
	player = Globals.get_player(1)
	check("normal CH0010 return points to the already-found bottle instead of replaying the Peak route",
		level != null and level.campaign.chapter_id == "frm_seven_mystic_gate"
		and level._objective_target_id() == "bottle_sealed_exam"
		and level.get_frm_ui_context().objective.begins_with("中段主线 · 1/4 瓶中异象\n")
		and level.get_frm_ui_context().objective.contains("返回神手谷，检查并收起小瓶"))
	check("bottle return keeps later Valley events out of landmarks and E targeting",
		level != null and level._target_is_ready("bottle_sealed_exam")
		and not level._target_is_ready("bottle_night")
		and not level._target_is_ready("four_year_passage")
		and not level._target_is_ready("rabbit_liquid_test")
		and not level._target_is_ready("mo_confession")
		and level._target_is_ready("visit_red_water_peak"))
	check("return trip keeps the completed CH0010 bottle and the open Peak route", level != null
		and level.campaign.has_flag("frm_chapter_two_complete") and level.campaign.chapter_id == "frm_seven_mystic_gate"
		and _has_item(player, "无名绿色小瓶", 1) and level._route_is_open("red_water_peak")
		and not level._target_by_id("visit_red_water_peak").is_empty())
	check("Valley preserves the Peak note under its own map key and keeps quest state", level.exploration_map._known_discoveries.is_empty()
		and _owner_has_discovery("frm_map_red_water_peak", "summit_scree")
		and not _owner_has_discovery("frm_map_shenshou_valley", "summit_scree")
		and DataManager.get_file_data().game_data.quest_state == peak_quest_state)
	var peak_reentered := await _travel(level, "visit_red_water_peak", "frm_map_red_water_peak")
	check("standard Transfer can re-enter Peak after returning with story state intact", peak_reentered)
	level = Globals.get_current_level() as FRMWorldLevel
	player = Globals.get_player(1)
	check("Peak re-entry restores its own accepted discovery and the unchanged quest state", level != null
		and level.exploration_map._known_discoveries.has("summit_scree")
		and level._target_by_id(peak_scree_target_id).get("color") == FRMExplorationMap.FOUND_COLOR
		and DataManager.get_file_data().game_data.quest_state == peak_quest_state)
	var peak_discovery_count := _owner_discovery_count("frm_map_red_water_peak")
	var peak_player_position := player.global_position if player != null else Vector2.ZERO
	var peak_player_velocity := player.velocity if player != null else Vector2.ZERO
	var repeated_peak_discovery := await _interact(level, peak_scree_target_id)
	if player != null:
		player.global_position = peak_player_position
		player.velocity = peak_player_velocity
	check("backtracking and Peak re-entry keep a discovered landmark one-time", player != null and peak_discovery_count == 1
		and not repeated_peak_discovery
		and _owner_discovery_count("frm_map_red_water_peak") == peak_discovery_count
		and not _owner_has_discovery("frm_map_shenshou_valley", "summit_scree"))
	check("Peak re-entry preserves the one-time bottle reward and return marker", level != null
		and level.campaign.has_flag("frm_chapter_two_complete") and _has_item(player, "无名绿色小瓶", 1)
		and not await _interact(level, "green_bottle")
		and level.exploration_map._navigation_target_id == "return_to_shenshou_valley")
	check("same profile saves exact peak level, player, and campaign payload", DataManager.save_game() == OK and _saved_level_matches("res://scenes/levels/frm_red_water_peak.tscn") and _saved_campaign_payload_matches("frm_seven_mystic_gate", "frm_chapter_two_complete"))
	var final_save := SaveFileManager.load_save_file() as SaveFileManager
	check("private NPC Explore memory survives native SaveFileManager reload", final_save != null and final_save.game_data != null and final_save.game_data.npc_personal_state.get("frm_char_mo_dafu", {}).get("frm_character_explore", {}).get("topics_seen", []).has("medicine"))
	var saved_xp := _xp()
	var saved_hp := player.health_controller.hp if player != null and player.health_controller != null else -1
	level.queue_free()
	await _wait_frames(4)
	DataManager.load_game()
	var continued := await _wait_for_map("frm_map_red_water_peak", 360)
	check("native Continue reopens the saved FRM map", continued != null)
	if continued != null:
		player = Globals.get_player(1)
		check("Continue restores chapter flags, Peak observation, bottle, one bun, XP, HP, and no weapon", continued.campaign.has_flag("frm_zhang_tie_observed_bout") and continued.campaign.has_flag("frm_green_bottle_found") and _has_item(player, "无名绿色小瓶", 1) and _has_item(player, "蒸饼", 1) and _xp() == saved_xp and player.health_controller.hp == saved_hp and player.weapon == null and continued.campaign.chapter_id == "frm_seven_mystic_gate")
		check("Continue retains the accepted map note as gameplay state", _owner_has_discovery("frm_map_rural_village", "creek_stones"))
		check("continued read-only replay does not repeat bottle reward", not await _interact(continued, "green_bottle") and _xp() == saved_xp)
		check("re-saving after Continue preserves the same level and state", DataManager.save_game() == OK and _saved_level_matches("res://scenes/levels/frm_red_water_peak.tscn") and continued.campaign.has_flag("frm_chapter_two_complete"))
		if _agent_off_mode:
			var continued_bridge: Variant = continued.get_node_or_null("FRMCampaignHostBridge")
			check("AI-off completed combat, authored NPC/NPS, native Save→Continue, and read-only replay without a provider call", continued_bridge != null and not continued_bridge.agent_adapter.player_opted_in and continued_bridge.agent_provider.call_count == 0 and continued.campaign.has_flag("frm_chapter_two_complete") and _has_item(player, "无名绿色小瓶", 1) and _xp() == saved_xp)
		var title := await _save_and_return_to_title(continued)
		check("save-and-return opens the title with a usable Continue action", title != null and title.continue_button.visible and not title.continue_button.disabled)
		check("save-and-return retains the current map, chapter, and completion flag in the native save", _saved_level_matches("res://scenes/levels/frm_red_water_peak.tscn") and _saved_campaign_payload_matches("frm_seven_mystic_gate", "frm_chapter_two_complete"))
	_finish()

func _test_world_hint_localization(level: FRMWorldLevel, player: PlayerEntity) -> void:
	var target := level._target_by_id("third_uncle")
	check("opening map provides a real nearby NPC for localized action copy", not target.is_empty())
	if target.is_empty():
		return
	var original_position := player.global_position
	var original_velocity := player.velocity
	player.global_position = level.to_global(target.position)
	player.velocity = Vector2.ZERO
	await _wait_frames(2)
	TranslationServer.set_locale("en")
	level._refresh_hud()
	check("English FRM control strip explains held movement and live action bindings",
		level.controls_hint_label.text.contains("Hold")
		and level.controls_hint_label.text.contains(level._input_action_binding("move_right"))
		and level.controls_hint_label.text.contains("run")
		and level.controls_hint_label.text.contains(level._input_action_binding("attack"))
		and level.controls_hint_label.text.contains(level._input_action_binding("inventory"))
		and level.controls_hint_label.text.contains(level._input_action_binding("ui_cancel")))
	check("English nearest-NPC action prompt shows distinct interaction and dialogue bindings",
		level.prompt_label.text.contains("Interact: %s" % level._input_action_binding("interact"))
		and level.prompt_label.text.contains("Talk: %s" % level._input_action_binding("character_talk")))
	TranslationServer.set_locale("it")
	level._refresh_hud()
	check("Italian FRM control strip keeps held movement and live action bindings",
		level.controls_hint_label.text.contains("Tieni premuto")
		and level.controls_hint_label.text.contains(level._input_action_binding("move_right"))
		and level.controls_hint_label.text.contains("corri")
		and level.controls_hint_label.text.contains(level._input_action_binding("attack"))
		and level.controls_hint_label.text.contains(level._input_action_binding("inventory"))
		and level.controls_hint_label.text.contains(level._input_action_binding("ui_cancel")))
	check("Italian nearest-NPC action prompt shows distinct interaction and dialogue bindings",
		level.prompt_label.text.contains("Interagisci: %s" % level._input_action_binding("interact"))
		and level.prompt_label.text.contains("Parla: %s" % level._input_action_binding("character_talk")))
	TranslationServer.set_locale("en")
	player.global_position = Vector2(-10000.0, -10000.0)
	level._refresh_hud()
	check("English no-target prompt explains how to approach a map marker",
		level.prompt_label.text.contains("Approach a map marker")
		and level.prompt_label.text.contains(level._input_action_binding("interact")))
	TranslationServer.set_locale("it")
	level._refresh_hud()
	check("Italian no-target prompt explains how to approach a map marker",
		level.prompt_label.text.contains("Avvicinati a un indicatore della mappa")
		and level.prompt_label.text.contains(level._input_action_binding("interact")))
	TranslationServer.set_locale("zh_CN")
	level._refresh_hud()
	check("Chinese no-target prompt keeps its live interaction binding",
		level.prompt_label.text.contains("靠近地图标记")
		and level.prompt_label.text.contains(level._input_action_binding("interact")))
	check("Chinese out-of-range feedback stays Chinese and does not invent an interaction",
		not level.interact() and level.message_label.text.contains("走近地图标记")
		and level.message_label.text.contains(level._input_action_binding("interact")))
	TranslationServer.set_locale("en")
	player.global_position = original_position
	player.velocity = original_velocity
	level._refresh_hud()

func _test_campaign_data_validation() -> void:
	var game_data := DataGame.new()
	check("legacy DataGame defaults the W3 practice preference to empty", game_data.practice_loadout_id.is_empty())
	check("Host accepts only a stable non-Canon practice profile ID", game_data.set_practice_loadout_id(&"impact_drill") and game_data.get_valid_practice_loadout_id() == &"impact_drill")
	check("Host rejects unknown saved practice profile IDs without replacing the prior value", not game_data.set_practice_loadout_id(&"frm_fake_unlock") and game_data.practice_loadout_id == "impact_drill")
	game_data.practice_loadout_id = "../../future_skill"
	check("legacy or edited saves cannot turn an unknown profile into an unlock", game_data.get_valid_practice_loadout_id().is_empty() and game_data.practice_loadout_id.is_empty())
	var state := FRMCampaignState.new()
	check("progression rejects unknown flags and chapters", not state.set_flag("frm_fake_unlock") and not state.set_chapter("frm_fake_chapter"))
	state.receive_data({
		"schema_version": 1,
		"chapter_id": "../../foreign",
		"flags": {"frm_first_layer_passed": true, "frm_chapter_two_complete": true},
		"formula_sessions": 99,
		"last_map_id": "user://not-a-map",
		"revision": -1
	})
	check("save validation drops impossible chapter claims and clamps progression", state.chapter_id == "frm_opening" and not state.has_flag("frm_first_layer_passed") and not state.has_flag("frm_chapter_two_complete") and state.formula_sessions == 0 and state.last_map_id == "frm_map_rural_village")
	state.free()

func _test_midgame_route_guidance(level: FRMWorldLevel) -> void:
	var original_chapter := level.campaign.chapter_id
	var ui := level.get_node_or_null("FRMPlayerRpgUi")
	var current_goal: Label
	var cases := [
		{"chapter": "u3_frm_gc_bottle_anomaly", "header": "中段主线 · 1/4 瓶中异象"},
		{"chapter": "u3_frm_gc_four_year_return", "header": "中段主线 · 2/4 四年归来"},
		{"chapter": "u3_frm_gc_hidden_preparation", "header": "中段主线 · 3/4 秘密与山谷特训"},
		{"chapter": "u3_frm_gc_mo_confrontation", "header": "中段主线 · 3/4 秘密与山谷特训"},
		{"chapter": "u3_frm_gc_valley_physician", "header": "中段主线 · 4/4 医者职责与长老求诊"},
	]
	for item in cases:
		level.campaign.chapter_id = str(item.chapter)
		level._refresh_hud()
		var journal_opened := bool(ui.call("open_page", "quests")) if ui != null else false
		current_goal = ui.find_child("QuestCurrentGoal", true, false) as Label if ui != null else null
		var expected := str(item.header)
		check("midgame objective shows the Host chapter's ordered route stage: %s" % str(item.chapter),
			level.objective_label.text.begins_with(expected + "\n")
			and level.objective_label.text.contains("主线")
			and journal_opened and current_goal != null and current_goal.text == level.objective_label.text)
		if ui != null:
			ui.call("close_page")
	level.campaign.chapter_id = original_chapter
	level._refresh_hud()
	check("opening objectives do not inherit a stale midgame route label",
		not level.objective_label.text.contains("中段主线 ·"))

func _load_level(path: String) -> FRMWorldLevel:
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("FRM test could not load scene: " + path)
		return null
	var level := packed.instantiate() as FRMWorldLevel
	get_tree().root.add_child(level)
	await _wait_frames(8)
	await level.init_scene()
	await _wait_frames(2)
	if _agent_off_mode:
		_assert_agent_off_for_level(level, path)
	return level

func _check_world_hud_layout(level: FRMWorldLevel, player: PlayerEntity, target_id: String, map_label: String) -> void:
	if level == null or player == null:
		check("%s HUD layout fixture exists" % map_label, false)
		return
	var viewport := get_viewport()
	var original_size: Vector2i = viewport.size
	var original_position := player.global_position
	var original_velocity := player.velocity
	for size in [Vector2i(640, 360), Vector2i(1024, 576), Vector2i(640, 360)]:
		viewport.size = size
		await _wait_frames(3)
		var target := level._target_by_id(target_id)
		var target_position: Vector2 = target.get("position", Vector2.ZERO)
		player.global_position = level.to_global(target_position)
		player.velocity = Vector2.ZERO
		level._refresh_hud()
		await _wait_frames(2)
		var status_panel := level.get("_frm_status_panel") as Control
		var controls_panel := level.get("_frm_controls_panel") as Control
		var status_rect := status_panel.get_global_rect() if status_panel != null else Rect2()
		var controls_rect := controls_panel.get_global_rect() if controls_panel != null else Rect2()
		var prompt_label := level.get("prompt_label") as Label
		var within_viewport := status_panel != null and controls_panel != null \
			and status_rect.position.x >= -1.0 and status_rect.position.y >= -1.0 \
			and status_rect.end.x <= float(size.x) + 1.0 and status_rect.end.y <= float(size.y) + 1.0 \
			and controls_rect.position.x >= -1.0 and controls_rect.position.y >= -1.0 \
			and controls_rect.end.x <= float(size.x) + 1.0 and controls_rect.end.y <= float(size.y) + 1.0 \
			and not status_rect.intersects(controls_rect)
		check("%s world status/control panels fit %dx%d after resize" % [map_label, size.x, size.y], within_viewport)
		check("%s HUD refresh retains a nearby action and live interaction prompt" % map_label,
			not target.is_empty() and str(level.get("current_target_id")) == target_id \
			and not str(level.get("current_interaction_copy")).is_empty()
			and prompt_label != null and prompt_label.text.contains(level._input_action_binding("interact")))
	player.global_position = original_position
	player.velocity = original_velocity
	viewport.size = original_size
	await _wait_frames(3)
	level._refresh_hud()

func _travel(level: FRMWorldLevel, route_id: String, expected_map_id: String) -> bool:
	if level == null or not await _interact(level, route_id):
		return false
	var source_chapter_id := level.campaign.chapter_id
	for _frame in range(360):
		await get_tree().process_frame
		var current := Globals.get_current_level() as FRMWorldLevel
		if current != null and current.map_id == expected_map_id and not SceneManager._loading_in_progress:
			await _wait_frames(3)
			if _agent_off_mode:
				_assert_agent_off_for_level(current, "route " + expected_map_id)
			var stable_path := current.get_path() == NodePath("/root/Level") and current.campaign.get_path() == NodePath("/root/Level/FRMCampaignState")
			check("map transfer restores stable native save-node path", stable_path)
			var saved_campaign: Variant = DataManager.get_file_data().nodes_data.get("/root/Level/FRMCampaignState", {})
			var saved_chapter_matches := saved_campaign is Dictionary and str(saved_campaign.get("chapter_id", "")) == source_chapter_id
			check("map transfer serializes the active chapter through the native data manager", saved_chapter_matches)
			check("map transfer restores the source chapter from the same profile", current.campaign.chapter_id == source_chapter_id)
			return stable_path and saved_chapter_matches and current.campaign.chapter_id == source_chapter_id
	return false

func _route_rejection_preserves_state(level: FRMWorldLevel, route: Transfer, probe_path: String, probe_destination: String) -> bool:
	if level == null or route == null:
		return false
	var owner := DataManager.get_file_data() as SaveFileManager
	if owner == null:
		return false
	var player := Globals.get_player(1) as PlayerEntity
	var source_campaign := {
		"chapter_id": level.campaign.chapter_id,
		"flags": level.campaign.flags.duplicate(true),
		"last_map_id": level.campaign.last_map_id,
		"nodes_data": owner.nodes_data.duplicate(true)
	}
	var original_path: String = route.level_path
	var original_destination: String = route.destination_name
	route.level_path = probe_path
	route.destination_name = probe_destination
	var accepted: bool = level._request_route("leave_village", "return_to_valley")
	route.level_path = original_path
	route.destination_name = original_destination
	var state_unchanged: bool = Globals.get_current_level() == level \
		and Globals.get_player(1) == player \
		and level.campaign.chapter_id == source_campaign.chapter_id \
		and level.campaign.last_map_id == source_campaign.last_map_id \
		and level.campaign.flags == source_campaign.flags \
		and owner.nodes_data == source_campaign.nodes_data
	var player_facing_feedback := level.message_label != null and level.message_label.text.contains("本次进度未改写")
	return not accepted and state_unchanged and player_facing_feedback

func _wait_for_map(expected_map_id: String, max_frames: int) -> FRMWorldLevel:
	for _frame in range(max_frames):
		await get_tree().process_frame
		var current := Globals.get_current_level() as FRMWorldLevel
		if current != null and current.map_id == expected_map_id and not SceneManager._loading_in_progress:
			await _wait_frames(3)
			if _agent_off_mode:
				_assert_agent_off_for_level(current, "Continue " + expected_map_id)
			return current
	return null

func _assert_agent_off_for_level(level: FRMWorldLevel, context: String) -> void:
	var bridge: Variant = level.get_node_or_null("FRMCampaignHostBridge") if level != null else null
	check("AI-off keeps the optional Agent disabled with no external provider call: " + context,
		bridge != null and not bridge.agent_adapter.player_opted_in
		and bridge.agent_provider is FRMDeterministicFakeProvider and bridge.agent_provider.call_count == 0)

func _save_and_return_to_title(level: FRMWorldLevel) -> StartScreen:
	if level == null:
		return null
	var loaded_scenes: Array[Node] = []
	SceneManager.load_complete.connect(func(scene: Node) -> void:
		loaded_scenes.append(scene)
	, CONNECT_ONE_SHOT)
	level._save_and_leave()
	var deadline := Time.get_ticks_msec() + 15000
	while loaded_scenes.is_empty() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	return loaded_scenes[0] as StartScreen if not loaded_scenes.is_empty() else null

func _interact(level: FRMWorldLevel, target_id: String, move_into_range := true) -> bool:
	if level == null:
		return false
	var target: Dictionary = level._target_by_id(target_id)
	if target.is_empty():
		return false
	var player: PlayerEntity = Globals.get_player(1)
	if player == null:
		return false
	if move_into_range:
		player.global_position = level.to_global(target.position)
		player.velocity = Vector2.ZERO
		await get_tree().physics_frame
	return level.interact_target(target_id)


func _new_zhang_peak_method_session() -> FRMCharacterInteraction:
	var session := InteractionScript.new() as FRMCharacterInteraction
	session.ephemeral_only = true
	session.context_map_id = &"frm_map_red_water_peak"
	session.context_location_id = &"watch_zhang_tie"
	return session


func _new_mo_peak_dialogue_session() -> FRMCharacterInteraction:
	var session := InteractionScript.new() as FRMCharacterInteraction
	session.ephemeral_only = true
	session.context_map_id = &"frm_map_red_water_peak"
	session.context_location_id = &"ask_weapon_lessons"
	return session


func _read_character_opening(session: FRMCharacterInteraction, character_id: StringName, chapter_number: int, level: FRMWorldLevel) -> DialogueLine:
	var dialogue_manager: Node = get_tree().root.get_node("DialogueManager")
	var previous_get_current_scene: Callable = dialogue_manager.get_current_scene
	dialogue_manager.get_current_scene = func() -> Node: return level
	var prepared := session != null and session.prepare_interaction(character_id, chapter_number) == OK
	var opening: DialogueLine = await session.next_dialogue_line() if prepared else null
	dialogue_manager.get_current_scene = previous_get_current_scene
	return opening


func _read_zhang_peak_method(session: FRMCharacterInteraction, level: FRMWorldLevel) -> Dictionary:
	return await _read_zhang_peak_topic(session, level, "问他在练什么法门")


func _read_zhang_peak_topic(session: FRMCharacterInteraction, level: FRMWorldLevel, text_fragment: String) -> Dictionary:
	var dialogue_manager: Node = get_tree().root.get_node("DialogueManager")
	var previous_get_current_scene: Callable = dialogue_manager.get_current_scene
	dialogue_manager.get_current_scene = func() -> Node: return level
	var prepared := session != null and session.prepare_interaction(&"frm_char_zhang_tie", 10) == OK
	var opening: DialogueLine = await session.next_dialogue_line() if prepared else null
	var response: Variant = _find_dialogue_response(opening, text_fragment)
	var reply: DialogueLine = await session.next_dialogue_line(response.next_id) if response != null else null
	dialogue_manager.get_current_scene = previous_get_current_scene
	return {"opening": opening, "reply": reply}


func _find_dialogue_response(line: DialogueLine, text_fragment: String) -> Variant:
	if line == null:
		return null
	for response in line.responses:
		if response.text.contains(text_fragment):
			return response
	return null


func _test_steamed_bun_use(level: FRMWorldLevel, player: PlayerEntity) -> bool:
	var ui := level.get_node_or_null("FRMPlayerRpgUi") as CanvasLayer
	if ui == null or player == null or not ui.call("open_page", "inventory"):
		return false
	var list := ui.find_child("InventoryList", true, false) as ItemList
	var use_button := ui.find_child("EquipButton", true, false) as Button
	var bun_row := -1
	if list != null:
		for index in list.item_count:
			if list.get_item_text(index).contains("蒸饼"):
				bun_row = index
				break
	if bun_row < 0 or use_button == null:
		ui.call("close_page")
		return false
	list.select(bun_row)
	ui.call("_on_inventory_item_selected", bun_row)
	var inventory_count_before := player.inventory.is_item_in_inventory("蒸饼", 1)
	var item_quantity_before := int(player.inventory.items[inventory_count_before].quantity) if inventory_count_before >= 0 else 0
	var canonical_bun := player.inventory.items[inventory_count_before].item as DataItem if inventory_count_before >= 0 else null
	var original_inventory: Array[ContentItem] = player.inventory.items
	var counterfeit_bun := DataItem.new()
	counterfeit_bun.resource_name = "蒸饼"
	counterfeit_bun.health_restore = 5
	var counterfeit_stack := ContentItem.new()
	counterfeit_stack.item = counterfeit_bun
	counterfeit_stack.quantity = 1
	player.inventory.items = [counterfeit_stack]
	player.health_controller.hp = player.health_controller.max_hp - 7
	level._on_g08_item_use_requested(canonical_bun, player)
	var counterfeit_rejected := player.health_controller.hp == player.health_controller.max_hp - 7 \
		and player.inventory.items.size() == 1 and player.inventory.items[0] == counterfeit_stack \
		and counterfeit_stack.quantity == 1
	check("Host rejects a same-name counterfeit bun without healing or consuming it", counterfeit_rejected)
	player.inventory.items = original_inventory
	ui.call("refresh")
	player.health_controller.hp = player.health_controller.max_hp
	ui.call("_render_selected_item")
	var full_health_disables_use := use_button.disabled and use_button.text == "生命已满"
	use_button.pressed.emit()
	var full_health_preserves_item := player.health_controller.hp == player.health_controller.max_hp \
		and inventory_count_before >= 0 and int(player.inventory.items[inventory_count_before].quantity) == item_quantity_before
	player.health_controller.hp = player.health_controller.max_hp - 7
	ui.call("_render_selected_item")
	var injured_enables_use := not use_button.disabled and use_button.text == "食用"
	var hp_before := player.health_controller.hp
	use_button.pressed.emit()
	var healed := player.health_controller.hp - hp_before
	var bun_count_after := player.inventory.is_item_in_inventory("蒸饼", 1)
	var consumed_one := bun_count_after >= 0 and int(player.inventory.items[bun_count_after].quantity) == item_quantity_before - 1
	var host_reported_effect := level.message_label.text.contains("食用一个蒸饼") and level.message_label.text.contains("恢复 5 点生命")
	ui.call("close_page")
	return counterfeit_rejected and full_health_disables_use and full_health_preserves_item and injured_enables_use \
		and healed == 5 and consumed_one and host_reported_effect

func _wait_frames(count: int) -> void:
	for _frame in range(count):
		await get_tree().physics_frame

func _press_key(keycode: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = true
	Input.parse_input_event(event)

func _key_event(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = true
	return event

func _release_key(keycode: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = false
	Input.parse_input_event(event)

func _has_item(player: PlayerEntity, item_name: String, quantity: int) -> bool:
	return player != null and player.inventory != null and player.inventory.is_item_in_inventory(item_name, quantity) >= 0

func _inventory_signature(player: PlayerEntity) -> Array[String]:
	var result: Array[String] = []
	if player == null or player.inventory == null:
		return result
	for stack: ContentItem in player.inventory.items:
		if stack != null and stack.item != null:
			result.append("%s:%d" % [stack.item.resource_name, stack.quantity])
	result.sort()
	return result

func _xp() -> int:
	var data := DataManager.get_player_data(1) as DataPlayer
	return data.experience if data != null else -1

func _event_seen(events: Array[Dictionary], event_id: String, expected_map_id: String) -> bool:
	for event in events:
		if event.get("event_id") == event_id and event.get("map_id") == expected_map_id:
			return true
	return false

func _saved_level_matches(expected_path: String) -> bool:
	var owner := SaveFileManager.load_save_file() as SaveFileManager
	return owner != null and owner.game_data != null and owner.game_data.level == expected_path

func _saved_campaign_payload_matches(expected_chapter_id: String, expected_flag: String) -> bool:
	var owner := SaveFileManager.load_save_file() as SaveFileManager
	if owner == null:
		return false
	var campaign_data: Variant = owner.nodes_data.get("/root/Level/FRMCampaignState", null)
	if not campaign_data is Dictionary:
		return false
	var flags: Variant = campaign_data.get("flags", {})
	return str(campaign_data.get("chapter_id", "")) == expected_chapter_id and flags is Dictionary and flags.get(expected_flag, false) == true

func _owner_has_discovery(map_key: String, discovery_id: String) -> bool:
	var owner: SaveFileManager = DataManager.get_file_data()
	if owner == null or owner.game_data == null:
		return false
	var maps: Variant = owner.game_data.map_exploration_state.get("by_map", {})
	if not maps is Dictionary:
		return false
	var discoveries: Variant = maps.get(map_key, [])
	return discoveries is Array and discoveries.has(discovery_id)

func _owner_discovery_count(map_key: String) -> int:
	var owner: SaveFileManager = DataManager.get_file_data()
	if owner == null or owner.game_data == null:
		return 0
	var maps: Variant = owner.game_data.map_exploration_state.get("by_map", {})
	if not maps is Dictionary:
		return 0
	var discoveries: Variant = maps.get(map_key, [])
	return discoveries.size() if discoveries is Array else 0

func _capture_family_dialogue_visual_if_requested() -> void:
	var output_path := OS.get_environment("FRM_FAMILY_DIALOGUE_CAPTURE_PATH").strip_edges()
	if output_path.is_empty():
		return
	await get_tree().create_timer(0.35).timeout
	var screenshot := get_viewport().get_texture().get_image()
	check("family dialogue visual capture saves successfully", screenshot.save_png(output_path) == OK)

func _capture_mo_dialogue_visual_if_requested() -> void:
	var output_path := OS.get_environment("FRM_MO_DIALOGUE_CAPTURE_PATH").strip_edges()
	if output_path.is_empty():
		return
	await get_tree().create_timer(0.35).timeout
	var screenshot := get_viewport().get_texture().get_image()
	check("Mo dialogue visual capture saves successfully", screenshot.save_png(output_path) == OK)

func _capture_g08_sparring_visual_if_requested() -> void:
	var output_path := OS.get_environment("FRM_SPARRING_CAPTURE_PATH").strip_edges()
	if output_path.is_empty():
		return
	await get_tree().create_timer(0.35).timeout
	var screenshot := get_viewport().get_texture().get_image()
	check("sparring visual capture saves successfully", screenshot.save_png(output_path) == OK)

func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("FRM_WORLD_PASS ", label)
	else:
		failed.append(label)
		push_error("FRM_WORLD_FAIL " + label)

func _finish() -> void:
	print("FRM_WORLD_RESULT passed=%d failed=%d" % [passed, failed.size()])
	for label in failed:
		printerr("FRM_WORLD_FAILURE ", label)
	get_tree().quit(0 if failed.is_empty() else 1)
