extends "res://scripts/frm/frm_exploration_map.gd"
## Town-local NPC presentation. Candidate portraits are debug-only, byte-checked,
## and isolated from shared NPC, Host, and Save behavior.

const OPENING_TOWN_MAP_ID := "frm_map_qingniu_town"

const TOWN_UNCLE_ART_LOADER := preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")
const TOWN_UNCLE_ART_ENV := "OPENING_ART_TRIAL"
const TOWN_UNCLE_ART_ROOT_ENV := "OPENING_ART_ROOT"
const TOWN_GOAL_PANEL_NODE_NAME := "OpeningTownGoalPanel"
const TOWN_ART_CANDIDATE_IDS := [&"frm_char_han_third_uncle", &"frm_char_wang_hufa"]
const TOWN_UNCLE_ART_FILE := "20261029-GCH-OPEN-01-third-uncle-town-overhead-stand-B-ART-PROVISIONAL.png"
const TOWN_UNCLE_ART_SHA256 := "8437b221ddd7842b19d5a1a29989863a70055f2dcc0542154b13723807a1f116"
const TOWN_WANG_ART_FILE := "20261029-GCH-OPEN-01-wang-hufa-town-overhead-stand-B-ART-PROVISIONAL.png"
const TOWN_WANG_ART_SHA256 := "97558ec937ee2f54481f8cd1cddea99313d6d763e508524eea29d639ea873428"
const TOWN_NPC_ART_DISPLAY_WORLD_HEIGHT := 37.5

const NPC_PROMPT_NODE_NAME := "OpeningTownCompactNpcPrompt"
const NPC_PROMPT_FOOT_GAP := 18.0
const NPC_PROMPT_Z_INDEX := 13

var _town_npc_prompt_actor: FRMNPCPresenceActor
var _town_npc_prompt: PanelContainer
var _town_npc_name_label: Label
var _town_npc_actions_label: Label
var _town_goal_panel: Control
var _town_goal_panel_was_visible := false
var _town_goal_panel_hidden_for_dialogue := false
var _town_dialogue_actor: FRMNPCPresenceActor
var _town_dialogue_balloon: Node
var _town_dialogue_resource_path := ""
var _town_dialogue_player: PlayerEntity
var _town_dialogue_player_input_was_enabled := true
var _town_dialogue_player_input_locked := false
var _town_npc_art_textures: Dictionary = {}
var _town_npc_art_load_attempted: Dictionary = {}
var _town_npc_art_original_texture: Texture2D
var _town_npc_art_applied_actor: FRMNPCPresenceActor
var _town_npc_art_applied_character_id: StringName = &""
var _town_npc_art_scale := Vector2.ONE
var _town_npc_art_offset := Vector2.ZERO


func _ready() -> void:
	super._ready()
	process_priority = 100
	if not DialogueManager.dialogue_ended.is_connected(_on_town_dialogue_ended):
		DialogueManager.dialogue_ended.connect(_on_town_dialogue_ended)
	var legend := get_node_or_null("ExplorationLegend") as CanvasLayer
	if legend != null:
		legend.hide()
	queue_redraw()


func _exit_tree() -> void:
	_restore_town_goal_panel_after_dialogue()
	if is_instance_valid(_town_dialogue_actor) \
		and _town_dialogue_actor.interaction_started.is_connected(_on_town_npc_interaction_started):
		_town_dialogue_actor.interaction_started.disconnect(_on_town_npc_interaction_started)
	if DialogueManager.dialogue_ended.is_connected(_on_town_dialogue_ended):
		DialogueManager.dialogue_ended.disconnect(_on_town_dialogue_ended)


func _process(delta: float) -> void:
	super._process(delta)
	var host := get_parent()
	if map_id == OPENING_TOWN_MAP_ID and is_instance_valid(host) \
		and Globals.get_current_level() == host and not SceneManager._loading_in_progress:
		_sync_town_npc_prompt()
	elif _town_dialogue_player_input_locked or _town_goal_panel_hidden_for_dialogue:
		_restore_town_goal_panel_after_dialogue()
		_sync_town_dialogue_actor(null, null)


func _mount_from_parent() -> void:
	var host := get_parent()
	if host == null or str(host.get("map_id")) != OPENING_TOWN_MAP_ID:
		super._mount_from_parent()
		return
	# This scene now uses the authored street and local town collision. Do not
	# keep the old, hidden discovery/hazard/navigation proxies as invisible
	# blockers or stale objectives in the real playable map.
	_host = host
	map_id = OPENING_TOWN_MAP_ID
	_layout = {}
	_routes.clear()
	_trails.clear()
	_discoveries.clear()
	_hazards.clear()
	_obstacle_rects.clear()
	_obstacle_bodies.clear()
	_mounted = true
	if is_instance_valid(_navigation_panel):
		_navigation_panel.hide()
	if is_instance_valid(_discovery_notice_panel):
		_discovery_notice_panel.hide()
	queue_redraw()


func _update_navigation_hint() -> void:
	if map_id != OPENING_TOWN_MAP_ID:
		super._update_navigation_hint()
		return
	# The town has its own compact upper-left objective and mapped interaction
	# prompt. The inherited edge card is redundant here and covers the street
	# while the uncle target sits outside the camera view.
	if is_instance_valid(_navigation_panel):
		_navigation_panel.hide()
	_navigation_hint_remaining = 0.0
	_navigation_required_last_frame = false
	_has_navigation_player_position = false
	_set_navigation_target("")


func _sync_town_npc_prompt() -> void:
	var host := get_parent()
	if host == null:
		_sync_town_dialogue_actor(null, null)
		_restore_town_npc_art_trial()
		_hide_town_npc_prompt()
		return
	var actor := host.get("_npc_presence_actor") as FRMNPCPresenceActor
	_sync_town_dialogue_actor(host, actor)
	_sync_town_goal_panel_dialogue_recovery(actor)
	if not is_instance_valid(actor) or not actor.is_present():
		_restore_town_npc_art_trial()
		_hide_town_npc_prompt()
		return

	_apply_town_npc_art_trial(actor)
	_collapse_legacy_npc_prompt(actor, host)
	var action_hint := actor.get_node_or_null("ActionHint") as Control
	var active_dialogue_value: Variant = actor.get("active_dialogue_balloon")
	var dialogue_balloon: Node
	if is_instance_valid(active_dialogue_value):
		dialogue_balloon = active_dialogue_value as Node
	var prompt_is_near := actor.is_within_interaction_range() \
		and is_instance_valid(action_hint) and action_hint.visible \
		and dialogue_balloon == null
	if not prompt_is_near:
		_hide_town_npc_prompt()
		return

	_ensure_town_npc_prompt(actor)
	if not is_instance_valid(_town_npc_prompt):
		return
	var target_id := str(host.get("current_target_id"))
	var action_copy := str(host.get("current_interaction_action")).strip_edges()
	var action_parts: Array[String] = []
	if target_id == String(actor.location_id) and action_copy.contains("互动"):
		action_parts.append("%s 互动" % _short_binding("interact"))
	var talk_copy := _character_talk_copy(actor)
	if not talk_copy.is_empty():
		action_parts.append(talk_copy)
	if action_parts.is_empty():
		_hide_town_npc_prompt()
		return

	var actor_name := "三叔" if actor.character_id == &"frm_char_han_third_uncle" else str(actor.nameplate.text).strip_edges()
	_town_npc_name_label.text = actor_name
	_town_npc_actions_label.text = "  ·  ".join(action_parts)
	_town_npc_prompt.visible = true
	var measured_size := _town_npc_prompt.get_combined_minimum_size()
	_town_npc_prompt.size = measured_size
	_town_npc_prompt.position = Vector2(-measured_size.x * 0.5, NPC_PROMPT_FOOT_GAP)

	# Keep the existing ground target ring, but the arrow diamond duplicates this
	# nearby card and formed the third stacked label in the town capture.
	var focus_cue := host.get("_interaction_focus_cue") as Node2D
	if is_instance_valid(focus_cue):
		for child_name in ["Pointer", "PointerDiamond", "PointerDiamondFill"]:
			var pointer := focus_cue.get_node_or_null(child_name) as CanvasItem
			if pointer != null:
				pointer.hide()


func _sync_town_dialogue_actor(host: Node, actor: FRMNPCPresenceActor) -> void:
	if _town_dialogue_actor != actor:
		if is_instance_valid(_town_dialogue_actor) \
			and _town_dialogue_actor.interaction_started.is_connected(_on_town_npc_interaction_started):
			_town_dialogue_actor.interaction_started.disconnect(_on_town_npc_interaction_started)
		if _town_dialogue_balloon != null:
			_restore_town_goal_panel_after_dialogue()
		_town_dialogue_actor = actor
		if is_instance_valid(_town_dialogue_actor) \
			and not _town_dialogue_actor.interaction_started.is_connected(_on_town_npc_interaction_started):
			_town_dialogue_actor.interaction_started.connect(_on_town_npc_interaction_started)
	if host == null:
		_town_goal_panel = null
		return
	if not is_instance_valid(_town_goal_panel) or not host.is_ancestor_of(_town_goal_panel):
		_town_goal_panel = host.find_child(TOWN_GOAL_PANEL_NODE_NAME, true, false) as Control


func _on_town_npc_interaction_started(request: FRMCharacterDialogueRequest, balloon: Node) -> void:
	if request == null or request.map_id != StringName(OPENING_TOWN_MAP_ID) \
		or request.character_id not in TOWN_ART_CANDIDATE_IDS \
		or not is_instance_valid(balloon):
		return
	var profile := _town_dialogue_actor.profile if is_instance_valid(_town_dialogue_actor) else null
	if profile == null or profile.dialogue_path.is_empty():
		return
	_town_dialogue_balloon = balloon
	_town_dialogue_resource_path = profile.dialogue_path
	_lock_town_player_input_for_dialogue()
	_hide_town_goal_panel_for_dialogue()
	var exit_callback := _on_town_dialogue_balloon_tree_exiting.bind(balloon)
	if not balloon.tree_exiting.is_connected(exit_callback):
		balloon.tree_exiting.connect(exit_callback, CONNECT_ONE_SHOT)


func _on_town_dialogue_ended(resource: DialogueResource) -> void:
	if resource != null and resource.resource_path == _town_dialogue_resource_path:
		_restore_town_goal_panel_after_dialogue()


func _on_town_dialogue_balloon_tree_exiting(balloon: Node) -> void:
	if balloon == _town_dialogue_balloon:
		_restore_town_goal_panel_after_dialogue()


func _sync_town_goal_panel_dialogue_recovery(actor: FRMNPCPresenceActor) -> void:
	if not _town_goal_panel_hidden_for_dialogue:
		return
	var active_dialogue_value: Variant = actor.get("active_dialogue_balloon") if is_instance_valid(actor) else null
	if not is_instance_valid(active_dialogue_value) or not active_dialogue_value.is_inside_tree():
		_restore_town_goal_panel_after_dialogue()
	else:
		_sync_town_dialogue_player_lock()


func _lock_town_player_input_for_dialogue() -> void:
	var host := get_parent()
	var player := _town_player_owned_by_host(host)
	if not _town_owns_current_player(host, player):
		return
	if _town_dialogue_player_input_locked and _town_dialogue_player == player:
		return
	_restore_town_dialogue_player_input()
	if not _town_owns_current_player(host, player):
		return
	_town_dialogue_player = player
	_town_dialogue_player_input_was_enabled = player.input_enabled
	_town_dialogue_player_input_locked = true
	player.stop()
	player.input_enabled = false


func _sync_town_dialogue_player_lock() -> void:
	var host := get_parent()
	var player := _town_player_owned_by_host(host)
	if _town_dialogue_player_input_locked and _town_dialogue_player == player \
		and _town_owns_current_player(host, player):
		return
	_restore_town_dialogue_player_input()
	if _town_owns_current_player(host, player):
		_lock_town_player_input_for_dialogue()


func _town_player_owned_by_host(host: Node) -> PlayerEntity:
	if not is_instance_valid(host) or not host.is_inside_tree() \
		or str(host.get("map_id")) != OPENING_TOWN_MAP_ID:
		return null
	var entities := host.get_node_or_null("Entities")
	if entities == null:
		return null
	for child: Node in entities.get_children():
		if child is PlayerEntity and (child as PlayerEntity).player_id == 1 \
			and child.is_inside_tree():
			return child as PlayerEntity
	return null


func _town_owns_current_player(host: Node, player: PlayerEntity) -> bool:
	return is_instance_valid(host) and is_instance_valid(player) \
		and host.is_ancestor_of(player) \
		and Globals.get_current_level() == host \
		and Globals.get_player(1) == player \
		and not SceneManager._loading_in_progress


func _restore_town_dialogue_player_input() -> void:
	if not _town_dialogue_player_input_locked:
		return
	var host := get_parent()
	if is_instance_valid(host) and is_instance_valid(_town_dialogue_player) \
		and host.is_ancestor_of(_town_dialogue_player):
		_town_dialogue_player.input_enabled = _town_dialogue_player_input_was_enabled
	_town_dialogue_player = null
	_town_dialogue_player_input_was_enabled = true
	_town_dialogue_player_input_locked = false


func _hide_town_goal_panel_for_dialogue() -> void:
	if not is_instance_valid(_town_goal_panel):
		return
	if not _town_goal_panel_hidden_for_dialogue:
		_town_goal_panel_was_visible = _town_goal_panel.visible
		_town_goal_panel_hidden_for_dialogue = true
	_town_goal_panel.hide()


func _restore_town_goal_panel_after_dialogue() -> void:
	if is_instance_valid(_town_goal_panel) and _town_goal_panel_hidden_for_dialogue:
		_town_goal_panel.visible = _town_goal_panel_was_visible
	_restore_town_dialogue_player_input()
	_town_goal_panel_hidden_for_dialogue = false
	_town_goal_panel_was_visible = false
	_town_dialogue_balloon = null
	_town_dialogue_resource_path = ""


func _apply_town_npc_art_trial(actor: FRMNPCPresenceActor) -> void:
	var art_spec := _town_npc_art_spec(actor.character_id)
	if art_spec.is_empty():
		_restore_town_npc_art_trial()
		return
	if not OS.is_debug_build() or OS.get_environment(TOWN_UNCLE_ART_ENV) != "1":
		_restore_town_npc_art_trial()
		return
	var portrait := actor.get_node_or_null("Portrait") as Sprite2D
	if portrait == null:
		return
	var character_key := String(actor.character_id)
	if not _town_npc_art_load_attempted.has(character_key):
		_town_npc_art_load_attempted[character_key] = true
		_town_npc_art_textures[character_key] = _load_town_npc_candidate(art_spec)
		if _town_npc_art_textures[character_key] == null:
			print("FRM_OPENING_TOWN_NPC_ART_FALLBACK character=%s reason=missing_sha_size_or_decode" % character_key)
			return
	var candidate_texture := _town_npc_art_textures.get(character_key) as Texture2D
	if candidate_texture == null:
		_restore_town_npc_art_trial()
		return

	if is_instance_valid(_town_npc_art_applied_actor) \
		and (_town_npc_art_applied_actor != actor or _town_npc_art_applied_character_id != actor.character_id):
		_restore_town_npc_art_trial()
	var source_size: Vector2i = art_spec.source_size
	var first_apply := _town_npc_art_applied_actor != actor \
		or _town_npc_art_applied_character_id != actor.character_id
	if first_apply:
		_town_npc_art_original_texture = portrait.texture
		var visible_bounds: Rect2 = art_spec.visible_bounds
		var foot_bottom: float = art_spec.foot_bottom
		var display_scale := TOWN_NPC_ART_DISPLAY_WORLD_HEIGHT / visible_bounds.size.y
		var visible_center_x := visible_bounds.position.x + visible_bounds.size.x * 0.5
		var foot_from_texture_center := foot_bottom - float(source_size.y) * 0.5
		var portrait_home_position := Vector2(actor.get("_portrait_home_position"))
		var offset_y := -foot_from_texture_center - portrait_home_position.y / display_scale
		_town_npc_art_scale = Vector2.ONE * display_scale
		_town_npc_art_offset = Vector2(
			float(source_size.x) * 0.5 - visible_center_x,
			offset_y
		)
		_town_npc_art_applied_actor = actor
		_town_npc_art_applied_character_id = actor.character_id

	if portrait.texture != candidate_texture:
		portrait.texture = candidate_texture
	if portrait.scale != _town_npc_art_scale:
		portrait.scale = _town_npc_art_scale
	if portrait.offset != _town_npc_art_offset:
		portrait.offset = _town_npc_art_offset
	if first_apply:
		print("FRM_OPENING_TOWN_NPC_ART_TRIAL_ACTIVE character=%s sha256=%s size=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [
			character_key, art_spec.sha256, source_size
		])


func _town_npc_art_spec(character_id: StringName) -> Dictionary:
	match character_id:
		&"frm_char_han_third_uncle":
			return {
				"file": TOWN_UNCLE_ART_FILE,
				"sha256": TOWN_UNCLE_ART_SHA256,
				"source_size": Vector2i(1266, 1242),
				"visible_bounds": Rect2(314.0, 83.0, 656.0, 1101.0),
				"foot_bottom": 1183.0,
			}
		&"frm_char_wang_hufa":
			return {
				"file": TOWN_WANG_ART_FILE,
				"sha256": TOWN_WANG_ART_SHA256,
				"source_size": Vector2i(1266, 1243),
				"visible_bounds": Rect2(425.0, 85.0, 494.0, 1096.0),
				"foot_bottom": 1180.0,
			}
	return {}


func _restore_town_npc_art_trial() -> void:
	if not is_instance_valid(_town_npc_art_applied_actor):
		_town_npc_art_applied_actor = null
		_town_npc_art_applied_character_id = &""
		_town_npc_art_original_texture = null
		_town_npc_art_scale = Vector2.ONE
		_town_npc_art_offset = Vector2.ZERO
		return
	var portrait := _town_npc_art_applied_actor.get_node_or_null("Portrait") as Sprite2D
	if portrait != null:
		if _town_npc_art_original_texture != null:
			portrait.texture = _town_npc_art_original_texture
		portrait.scale = Vector2.ONE
		portrait.offset = Vector2.ZERO
	_town_npc_art_applied_actor = null
	_town_npc_art_applied_character_id = &""
	_town_npc_art_original_texture = null
	_town_npc_art_scale = Vector2.ONE
	_town_npc_art_offset = Vector2.ZERO


func _load_town_npc_candidate(art_spec: Dictionary) -> Texture2D:
	var root_override := OS.get_environment(TOWN_UNCLE_ART_ROOT_ENV).strip_edges()
	var file_name := str(art_spec.get("file", ""))
	var source_size: Vector2i = art_spec.get("source_size", Vector2i.ZERO)
	var sha256 := str(art_spec.get("sha256", ""))
	if file_name.is_empty() or source_size == Vector2i.ZERO or sha256.is_empty():
		return null
	if not root_override.is_empty():
		var external_path := root_override.path_join(file_name)
		if FileAccess.file_exists(external_path):
			return TOWN_UNCLE_ART_LOADER.load_enabled_png(
				TOWN_UNCLE_ART_ENV, file_name, sha256, source_size, root_override
			)
	return TOWN_UNCLE_ART_LOADER.load_enabled_png(
		TOWN_UNCLE_ART_ENV, "local/art_trials/" + file_name, sha256, source_size
	)


func _ensure_town_npc_prompt(actor: FRMNPCPresenceActor) -> void:
	if _town_npc_prompt_actor == actor and is_instance_valid(_town_npc_prompt):
		return
	_hide_town_npc_prompt()
	_town_npc_prompt_actor = actor
	_town_npc_prompt = actor.get_node_or_null(NPC_PROMPT_NODE_NAME) as PanelContainer
	if not is_instance_valid(_town_npc_prompt):
		_town_npc_prompt = PanelContainer.new()
		_town_npc_prompt.name = NPC_PROMPT_NODE_NAME
		_town_npc_prompt.z_index = NPC_PROMPT_Z_INDEX
		_town_npc_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_town_npc_prompt.custom_minimum_size = Vector2(0.0, 22.0)
		_town_npc_prompt.add_theme_stylebox_override("panel", _town_prompt_style())
		var row := HBoxContainer.new()
		row.name = "PromptRow"
		row.add_theme_constant_override("separation", 4)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_town_npc_prompt.add_child(row)
		_town_npc_name_label = Label.new()
		_town_npc_name_label.name = "CharacterName"
		_town_npc_name_label.add_theme_font_size_override("font_size", 10)
		_town_npc_name_label.add_theme_color_override("font_color", Color("e4d3a1"))
		row.add_child(_town_npc_name_label)
		_town_npc_actions_label = Label.new()
		_town_npc_actions_label.name = "ActionCopy"
		_town_npc_actions_label.add_theme_font_size_override("font_size", 10)
		_town_npc_actions_label.add_theme_color_override("font_color", Color("f0eee2"))
		row.add_child(_town_npc_actions_label)
		actor.add_child(_town_npc_prompt)
	else:
		_town_npc_prompt.z_index = NPC_PROMPT_Z_INDEX
		var row := _town_npc_prompt.get_node_or_null("PromptRow") as HBoxContainer
		_town_npc_name_label = row.get_node_or_null("CharacterName") as Label if row != null else null
		_town_npc_actions_label = row.get_node_or_null("ActionCopy") as Label if row != null else null
	_town_npc_prompt.visible = false


func _collapse_legacy_npc_prompt(actor: FRMNPCPresenceActor, host: Node) -> void:
	for child_name in ["Nameplate", "NameplatePlate", "ActionHintPlate"]:
		var legacy_control := actor.get_node_or_null(child_name) as Control
		if legacy_control != null:
			legacy_control.hide()
	var focus_cue := host.get("_interaction_focus_cue") as Node2D
	if is_instance_valid(focus_cue):
		for child_name in ["Pointer", "PointerDiamond", "PointerDiamondFill"]:
			var pointer := focus_cue.get_node_or_null(child_name) as CanvasItem
			if pointer != null:
				pointer.hide()


func _hide_town_npc_prompt() -> void:
	if is_instance_valid(_town_npc_prompt):
		_town_npc_prompt.hide()


func _character_talk_copy(actor: FRMNPCPresenceActor) -> String:
	var raw_copy := actor.interaction_prompt_copy()
	var delimiter := " · "
	var delimiter_at := raw_copy.rfind(delimiter)
	return raw_copy.substr(delimiter_at + delimiter.length()).strip_edges() if delimiter_at >= 0 else ""


func _short_binding(action_name: String) -> String:
	if not InputMap.has_action(action_name):
		return "E"
	for event: InputEvent in InputMap.action_get_events(action_name):
		if event is InputEventKey:
			var key := event as InputEventKey
			var code := key.physical_keycode if key.physical_keycode != 0 else key.keycode
			if code != 0:
				return OS.get_keycode_string(code)
		elif event is InputEventJoypadButton or event is InputEventJoypadMotion:
			return event.as_text()
	return "E"


func _town_prompt_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.052, 0.043, 0.94)
	style.border_color = Color("b8aa82", 0.94)
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 6.0
	style.content_margin_right = 6.0
	style.content_margin_top = 2.0
	style.content_margin_bottom = 2.0
	return style


func _draw() -> void:
	if map_id == OPENING_TOWN_MAP_ID:
		return
	super._draw()
