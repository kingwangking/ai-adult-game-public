extends FRMWorldLevel
class_name FRMOpeningTrainingLevel
## A bounded CH0005–CH0009 consumer with a gate to the separate CH0010 map.
## Only the approved CH10 Red Water Peak route is added after CH9 recovery;
## later Valley interactions and exits remain outside this Level.

const VALLEY_MAP_ID := "frm_map_shenshou_valley"
const ENTRY_MARKER := "ValleyFromTrial"
const OPENING_PEAK_ROUTE_ID := "visit_red_water_peak"
const OPENING_BOTTLE_LEVEL_PATH := "res://scenes/levels/frm_opening_bottle_route.tscn"
const CH9_EVENT_ID := "frm_event_first_layer_recovery"
const CH9_STORY_FLAG := "frm.story.first_layer_recovery.completed"
const ALLOWED_TARGETS: Array[String] = [
	"mo_intro", "formula_instruction", "formula_session", OPENING_PEAK_ROUTE_ID,
]
const NPC_PROMPT_NODE_NAME := "OpeningTrainingCompactNpcPrompt"
const NPC_PROMPT_FOOT_GAP := 18.0
const NPC_PROMPT_Z_INDEX := 13

var _training_hud_layer: CanvasLayer
var _training_objective_label: Label
var _training_prompt_label: Label
var _training_feedback_panel: PanelContainer
var _training_feedback_label: Label
var _presence_sync_target_id := ""
var _training_mo_prompt_actor: FRMNPCPresenceActor
var _training_mo_prompt: PanelContainer
var _training_mo_name_label: Label
var _training_mo_actions_label: Label
var _training_pointer_defaults: Dictionary = {}


func _ready() -> void:
	process_priority = 100
	if is_instance_valid(map_art):
		map_art.show_valley_title = false
	super._ready()
	_hide_legacy_training_overlays()
	_build_training_hud()
	if Globals.user_prefs != null:
		apply_accessibility_preferences(Globals.user_prefs.ui_text_scale, Globals.user_prefs.high_contrast_ui)
	_refresh_hud()


func _process(delta: float) -> void:
	super._process(delta)
	_sync_training_mo_prompt()
	_hide_legacy_training_overlays()
	_refresh_training_hud()
	if is_instance_valid(_training_feedback_panel):
		_training_feedback_panel.visible = message_time > 0.0


func _refresh_hud() -> void:
	super._refresh_hud()
	_hide_legacy_training_overlays()
	_refresh_training_hud()


func _show_message(copy: String) -> void:
	super._show_message(copy)
	if is_instance_valid(_training_feedback_label) and is_instance_valid(_training_feedback_panel):
		_training_feedback_label.text = copy
		_training_feedback_panel.visible = message_time > 0.0


func _should_show_opening_movement_hint() -> bool:
	# The compact goal card carries the one relevant movement/interaction hint.
	return false


func _build_interaction_focus_cue() -> void:
	super._build_interaction_focus_cue()
	if not is_instance_valid(_interaction_focus_cue):
		return
	var ground_glow := _interaction_focus_cue.get_node_or_null("GroundGlow") as Line2D
	var pointer := _interaction_focus_cue.get_node_or_null("Pointer") as Line2D
	var diamond := _interaction_focus_cue.get_node_or_null("PointerDiamondFill") as Polygon2D
	for cue: CanvasItem in [ground_glow, pointer, diamond]:
		if cue == null:
			continue
		if cue is Line2D:
			(cue as Line2D).default_color = Color("c4cfb8")
		elif cue is Polygon2D:
			(cue as Polygon2D).color = Color("c4cfb8")


func _hide_legacy_training_overlays() -> void:
	if is_instance_valid(hud_layer):
		hud_layer.hide()
	var player_ui := get_node_or_null("FRMPlayerRpgUi")
	if player_ui == null:
		return
	var interaction_panel := player_ui.find_child("InteractionPanel", true, false) as Control
	if interaction_panel != null:
		interaction_panel.hide()
	var journey_button := player_ui.find_child("ValleyMenuButton", true, false) as Control
	if journey_button != null:
		journey_button.hide()
	var action_bar := player_ui.find_child("ActionBar", true, false) as Control
	if action_bar != null:
		# Keep PlayerRpgUI mounted so Esc and its existing Pause/Save flow work.
		action_bar.hide()


func _sync_training_mo_prompt() -> void:
	var actor := get_node_or_null("Entities/FRMActiveWorldNPC") as FRMNPCPresenceActor
	var objective_id := _objective_target_id()
	var current_mo_objective := map_id == VALLEY_MAP_ID \
		and objective_id in ["mo_intro", "formula_instruction"] \
		and is_instance_valid(actor) and actor.is_present() \
		and String(actor.location_id) == objective_id
	if not current_mo_objective:
		if is_instance_valid(_training_mo_prompt):
			_training_mo_prompt.hide()
		_set_training_mo_focus_pointer_hidden(false)
		return

	# Reuse the compact town NPC tag pattern on the existing actor instance. The
	# one local below-feet card replaces the three legacy overhead layers; it is
	# contextual world UI, not a second screen HUD or interaction handler.
	_collapse_training_mo_overlays(actor)
	_set_training_mo_focus_pointer_hidden(true)
	if not actor.is_within_interaction_range() or _actor_dialogue_is_open(actor):
		if is_instance_valid(_training_mo_prompt):
			_training_mo_prompt.hide()
		return

	_ensure_training_mo_prompt(actor)
	if not is_instance_valid(_training_mo_prompt):
		return
	_training_mo_name_label.text = actor.profile.display_name if actor.profile != null \
		else str(actor.nameplate.text).strip_edges()
	var action_copy := "%s 可选对话" % _short_training_binding("character_talk")
	var objective_target := _target_by_id(objective_id)
	if not objective_target.is_empty() and _target_is_ready(objective_id) \
		and String(actor.location_id) == objective_id:
		action_copy = "%s 主线 · %s 可选对话" % [
			_short_training_binding("interact"), _short_training_binding("character_talk")
		]
	_training_mo_actions_label.text = action_copy
	_training_mo_prompt.visible = true
	var measured_size := _training_mo_prompt.get_combined_minimum_size()
	_training_mo_prompt.size = measured_size
	_training_mo_prompt.position = Vector2(-measured_size.x * 0.5, NPC_PROMPT_FOOT_GAP)


func _collapse_training_mo_overlays(actor: FRMNPCPresenceActor) -> void:
	for child_name in ["Nameplate", "NameplatePlate", "ActionHintPlate"]:
		var legacy_control := actor.get_node_or_null(child_name) as Control
		if legacy_control != null:
			legacy_control.hide()


func _set_training_mo_focus_pointer_hidden(hidden: bool) -> void:
	var focus_cue := get_node_or_null("InteractionFocusCue") as Node2D
	if focus_cue == null:
		focus_cue = get_node_or_null("FRMInteractionFocusCue") as Node2D
	if focus_cue == null:
		return
	for child_name in ["Pointer", "PointerDiamond", "PointerDiamondFill"]:
		var pointer := focus_cue.get_node_or_null(child_name) as CanvasItem
		if pointer == null:
			continue
		if not _training_pointer_defaults.has(child_name):
			_training_pointer_defaults[child_name] = pointer.visible
		pointer.visible = false if hidden else bool(_training_pointer_defaults[child_name])


func _ensure_training_mo_prompt(actor: FRMNPCPresenceActor) -> void:
	if _training_mo_prompt_actor == actor and is_instance_valid(_training_mo_prompt):
		return
	if is_instance_valid(_training_mo_prompt):
		_training_mo_prompt.hide()
	_training_mo_prompt_actor = actor
	_training_mo_prompt = actor.get_node_or_null(NPC_PROMPT_NODE_NAME) as PanelContainer
	if not is_instance_valid(_training_mo_prompt):
		_training_mo_prompt = PanelContainer.new()
		_training_mo_prompt.name = NPC_PROMPT_NODE_NAME
		_training_mo_prompt.z_index = NPC_PROMPT_Z_INDEX
		_training_mo_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_training_mo_prompt.custom_minimum_size = Vector2(0.0, 22.0)
		_training_mo_prompt.add_theme_stylebox_override("panel", _training_mo_prompt_style())
		var row := HBoxContainer.new()
		row.name = "PromptRow"
		row.add_theme_constant_override("separation", 4)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_training_mo_prompt.add_child(row)
		_training_mo_name_label = _make_training_prompt_label("", 10, Color("e4d3a1"))
		_training_mo_name_label.name = "CharacterName"
		row.add_child(_training_mo_name_label)
		_training_mo_actions_label = _make_training_prompt_label("", 10, Color("f0eee2"))
		_training_mo_actions_label.name = "ActionCopy"
		row.add_child(_training_mo_actions_label)
		actor.add_child(_training_mo_prompt)
	else:
		_training_mo_prompt.z_index = NPC_PROMPT_Z_INDEX
		var row := _training_mo_prompt.get_node_or_null("PromptRow") as HBoxContainer
		_training_mo_name_label = row.get_node_or_null("CharacterName") as Label if row != null else null
		_training_mo_actions_label = row.get_node_or_null("ActionCopy") as Label if row != null else null
	_training_mo_prompt.visible = false
	if Globals.user_prefs != null:
		_apply_accessibility_to_controls(_training_mo_prompt, Globals.user_prefs.ui_text_scale, Globals.user_prefs.high_contrast_ui)


func _make_training_prompt_label(copy: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = copy
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _training_mo_prompt_style() -> StyleBoxFlat:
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


func _short_training_binding(action_name: String) -> String:
	var copy := _input_action_binding(action_name)
	return copy.get_slice(" / ", 0) if copy.contains(" / ") else copy


func _actor_dialogue_is_open(actor: FRMNPCPresenceActor) -> bool:
	var dialogue: Variant = actor.get("active_dialogue_balloon")
	return is_instance_valid(dialogue) and dialogue is Node and (dialogue as Node).is_inside_tree()


func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	super.apply_accessibility_preferences(text_scale, high_contrast)
	_apply_accessibility_to_controls(_training_hud_layer, text_scale, high_contrast)
	_apply_accessibility_to_controls(_training_mo_prompt, text_scale, high_contrast)
	var subset := get_node_or_null("OpeningTrainingSubset")
	if subset != null and subset.has_method("apply_accessibility_preferences"):
		subset.call("apply_accessibility_preferences", text_scale, high_contrast)
	call_deferred("_layout_training_hud")


func _layout_training_hud() -> void:
	if not is_instance_valid(_training_hud_layer):
		return
	var goal := _training_hud_layer.find_child("OpeningTrainingGoalPanel", true, false) as Control
	if goal != null and is_instance_valid(_training_feedback_panel):
		goal.reset_size()
		_training_feedback_panel.position.y = goal.position.y + goal.size.y + 6.0


func _build_training_hud() -> void:
	_training_hud_layer = CanvasLayer.new()
	_training_hud_layer.name = "OpeningTrainingHud"
	_training_hud_layer.layer = 20
	add_child(_training_hud_layer)
	var screen := Control.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_training_hud_layer.add_child(screen)
	var viewport_width := maxf(0.0, get_viewport_rect().size.x - 16.0)
	var panel := PanelContainer.new()
	panel.name = "OpeningTrainingGoalPanel"
	panel.position = Vector2(8.0, 8.0)
	panel.custom_minimum_size = Vector2(minf(242.0, viewport_width), 0.0)
	panel.add_theme_stylebox_override("panel", _training_panel_style(
		Color(0.035, 0.052, 0.043, 0.9), Color("aeb99a", 0.88)))
	screen.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 2)
	panel.add_child(stack)
	var location := _training_label("神手谷 · 修习", 11, Color("d7ddc9"))
	location.name = "OpeningTrainingLocation"
	stack.add_child(location)
	_training_objective_label = _training_label("", 10, Color("f0eee2"))
	_training_objective_label.name = "OpeningTrainingObjective"
	_training_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_training_objective_label.max_lines_visible = -1
	stack.add_child(_training_objective_label)
	_training_prompt_label = _training_label("", 9, Color("d7ceb6"))
	_training_prompt_label.name = "OpeningTrainingPrompt"
	_training_prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_training_prompt_label.max_lines_visible = -1
	stack.add_child(_training_prompt_label)
	_training_feedback_panel = PanelContainer.new()
	_training_feedback_panel.name = "OpeningTrainingFeedbackPanel"
	_training_feedback_panel.position = Vector2(8.0, 78.0)
	_training_feedback_panel.custom_minimum_size = Vector2(minf(242.0, viewport_width), 0.0)
	_training_feedback_panel.add_theme_stylebox_override("panel", _training_panel_style(
		Color(0.035, 0.052, 0.043, 0.92), Color("b8a981", 0.84)))
	_training_feedback_panel.visible = false
	screen.add_child(_training_feedback_panel)
	_training_feedback_label = _training_label("", 10, Color("f0eee2"))
	_training_feedback_label.name = "OpeningTrainingFeedback"
	_training_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_training_feedback_label.max_lines_visible = -1
	_training_feedback_panel.add_child(_training_feedback_label)


func _training_label(copy: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = copy
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _training_panel_style(background: Color, border: Color) -> StyleBoxFlat:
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


func _refresh_training_hud() -> void:
	if not is_instance_valid(_training_objective_label):
		return
	_training_objective_label.text = _objective_copy()
	var interaction := current_interaction_copy
	var action := current_interaction_action
	if not interaction.is_empty():
		_training_prompt_label.text = "%s · %s" % [interaction, action]
	else:
		_training_prompt_label.text = "方向键移动 · %s 互动 · Esc 暂停" % [
			_input_action_binding("interact").get_slice(" / ", 0)
		]


func _build_map() -> void:
	super._build_map()
	if map_id != VALLEY_MAP_ID:
		push_error("Opening training Level must use the existing Shenshou Valley map ID")
		return
	source_chapters = "BOOK-FRM CH0005–CH0009 · 神手谷开篇修习"
	_filter_training_targets()
	_remove_later_transfers()
	_bind_opening_peak_route()
	if is_instance_valid(map_art):
		map_art.set_landmarks(_landmark_data())
	# Only the actual in-tree Level may consume the optional plate. Route
	# preflight instantiates this Level off-tree and must not alter its contract.
	if is_inside_tree():
		var art_trial := get_node_or_null("OpeningTrainingArtTrial")
		if art_trial != null and art_trial.has_method("prepare_before_transfer"):
			art_trial.call("prepare_before_transfer")


func _filter_training_targets() -> void:
	var opening_targets: Array[Dictionary] = []
	for target: Dictionary in targets:
		if str(target.get("id", "")) in ALLOWED_TARGETS:
			opening_targets.append(target)
	targets = opening_targets


func _remove_later_transfers() -> void:
	if not is_instance_valid(transfers):
		return
	for child: Node in transfers.get_children():
		if child.name == ENTRY_MARKER and child.is_in_group("destination"):
			continue
		if child.name == "Route_visit_red_water_peak" and child is Transfer:
			continue
		transfers.remove_child(child)
		child.queue_free()


func _bind_opening_peak_route() -> void:
	var route := transfers.get_node_or_null("Route_visit_red_water_peak") as Transfer
	if route == null:
		var target := _target_by_id(OPENING_PEAK_ROUTE_ID)
		if not target.is_empty():
			target["action"] = Callable()
			_show_message("赤水峰路线暂不可用；当前开篇进度未改变。")
		return
	route.level_path = OPENING_BOTTLE_LEVEL_PATH


func _landmark_data() -> Array[Dictionary]:
	var opening_landmarks: Array[Dictionary] = []
	for landmark: Dictionary in super._landmark_data():
		if str(landmark.get("id", "")) in ALLOWED_TARGETS:
			# Keep the limited local destinations legible without the inherited bright
			# yellow marker palette used by the broad Valley route map.
			landmark["color"] = Color("a9b89a")
			opening_landmarks.append(landmark)
	return opening_landmarks


func _mount_exploration_map() -> void:
	# The legacy Valley exploration layer includes CH10+ routes and discoveries.
	# This bounded Level uses its authored local targets only.
	return


func _create_training_dummy() -> void:
	# CH0006–CH0009 do not require a straw-dummy combat gate.
	dummy = null
	dummy_health = null


func _target_is_ready(target_id: String) -> bool:
	if map_id != VALLEY_MAP_ID or campaign == null:
		return false
	match target_id:
		"mo_intro":
			return not campaign.has_flag("frm_mo_medicine_instruction")
		"formula_instruction":
			return campaign.has_flag("frm_mo_medicine_instruction") \
				and not campaign.has_flag("frm_formula_instruction")
		"formula_session":
			return campaign.has_flag("frm_formula_instruction")
		OPENING_PEAK_ROUTE_ID:
			return _host_story_event_committed(CH9_EVENT_ID, CH9_STORY_FLAG) \
				and _opening_bottle_state() == "none"
		_:
			return false


func _route_is_open(gate: String) -> bool:
	if map_id == VALLEY_MAP_ID and gate == "red_water_peak":
		return _host_story_event_committed(CH9_EVENT_ID, CH9_STORY_FLAG) \
			and _opening_bottle_state() == "none"
	return super._route_is_open(gate)


func _character_dialogue_spec(target: Dictionary) -> Dictionary:
	# The opening Level reuses the existing single FRMNPCPresenceActor, but its
	# legal CH6 gates differ from the broad legacy Valley route. Retire the CH5
	# arrival presence after the existing medicine-introduction flag, then let
	# the existing CH6 formula-instruction route become current until its
	# established completion flag. E remains the world target action; Q remains
	# the actor dialogue action, both handled by FRMWorldLevel.
	if map_id == VALLEY_MAP_ID and campaign != null:
		var target_id := str(target.get("id", ""))
		if target_id == "mo_intro" and campaign.has_flag("frm_mo_medicine_instruction"):
			return {}
		if target_id == "formula_instruction" and (
			not campaign.has_flag("frm_mo_medicine_instruction")
			or campaign.has_flag("frm_formula_instruction")
		):
			return {}
	return super._character_dialogue_spec(target)


func _sync_npc_presence() -> void:
	# Keep the one existing Mo actor visible at the active opening objective even
	# before Han reaches him. Scope the override to the shared sync call so every
	# normal lookup (especially Q and the optional Agent context) still uses the
	# base game's real proximity filter.
	_presence_sync_target_id = ""
	if map_id == VALLEY_MAP_ID and campaign != null:
		var target_id := _objective_target_id()
		if target_id in ["mo_intro", "formula_instruction"]:
			var target := _target_by_id(target_id)
			if not target.is_empty() and not _character_dialogue_spec(target).is_empty():
				_presence_sync_target_id = target_id
				super._sync_npc_presence()
				_presence_sync_target_id = ""
				return
	super._sync_npc_presence()


func _nearest_character_target() -> Dictionary:
	if not _presence_sync_target_id.is_empty():
		var target := _target_by_id(_presence_sync_target_id)
		if not target.is_empty() and not _character_dialogue_spec(target).is_empty():
			return target
	return super._nearest_character_target()


func _mo_agent_target_is_current(target_id: String) -> bool:
	# Base Valley routing waits for an older dummy-practice flag that this bounded
	# CH5–CH9 Level intentionally does not create. Reuse this Level's existing
	# CH6 Host-backed campaign flags rather than introducing another gate.
	if map_id == VALLEY_MAP_ID and target_id == "formula_instruction":
		return campaign != null \
			and campaign.has_flag("frm_mo_medicine_instruction") \
			and not campaign.has_flag("frm_formula_instruction")
	return super._mo_agent_target_is_current(target_id)


func _objective_target_id() -> String:
	if map_id != VALLEY_MAP_ID or campaign == null:
		return ""
	if not campaign.has_flag("frm_mo_medicine_instruction"):
		return "mo_intro"
	if not campaign.has_flag("frm_formula_instruction"):
		return "formula_instruction"
	if not _host_story_event_committed(
		CH9_EVENT_ID, CH9_STORY_FLAG
	):
		return "formula_session"
	if _opening_bottle_state() == "none":
		return OPENING_PEAK_ROUTE_ID
	return ""


func _objective_copy() -> String:
	match _objective_target_id():
		"mo_intro":
			return "向墨大夫了解谷中的日常与医理。"
		"formula_instruction":
			return "听墨大夫讲授口诀，再到练习处试一试。"
		"formula_session":
			if _host_story_event_committed(
				"frm_event_formula_assessment", "frm.story.formula_assessment.completed"
			):
				return "继续修习一段时日，留意身体的变化。"
			return "到练习处静心练习口诀，之后参加考校。"
		OPENING_PEAK_ROUTE_ID:
			return "沿山路去看张铁，途中留意脚下。"
		_:
			return "神手谷中的这段修习暂告一段落。"


func _opening_bottle_state() -> String:
	if campaign == null or not is_instance_valid(campaign):
		return "none"
	var value: Variant = campaign.get("opening_ch10_bottle_state")
	return str(value) if value is String else "none"


func _objective_display_copy() -> String:
	return _objective_copy()


func _begin_formula() -> bool:
	if campaign == null or not campaign.has_flag("frm_mo_medicine_instruction"):
		_show_message("先向墨大夫了解谷中的安排。")
		return false
	if campaign.has_flag("frm_formula_instruction"):
		_show_message("墨大夫已经讲过口诀；可以到练习处继续。")
		return false
	campaign.set_flag("frm_formula_instruction")
	_show_message("墨大夫开始讲授未命名口诀。")
	_refresh_hud()
	return true
