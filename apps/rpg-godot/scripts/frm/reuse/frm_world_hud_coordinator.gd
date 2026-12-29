extends RefCounted
## Apply the FRM world's explicit HUD state to scene-owned controls.
## This helper never queries the World, scene tree, Host, or global services.

static func compute_panel_layout(inputs: Dictionary) -> Dictionary:
	var viewport_size: Vector2 = inputs.get("viewport_size", Vector2.ZERO)
	var status_combined: Vector2 = inputs.get("status_combined_minimum", Vector2.ZERO)
	var controls_combined: Vector2 = inputs.get("controls_combined_minimum", Vector2.ZERO)
	var practice_combined: Vector2 = inputs.get("practice_combined_minimum", Vector2.ZERO)
	var controls_minimum_width := float(inputs.get("controls_minimum_width", 0.0))
	var available_width := maxf(0.0, viewport_size.x - 16.0)
	var status_width := minf(viewport_size.x - 16.0, maxf(196.0, viewport_size.x * 0.31))
	status_width = maxf(0.0, status_width)
	var status_size := Vector2(status_width, maxf(36.0, status_combined.y))
	var controls_width := minf(available_width, maxf(controls_minimum_width, controls_combined.x))
	var controls_position := Vector2(maxf(8.0, viewport_size.x - controls_width - 8.0), 8.0)
	var controls_size := Vector2(controls_width, maxf(36.0, controls_combined.y))
	if controls_position.x < 8.0 + status_width + 8.0:
		controls_position.y = 8.0 + status_size.y + 8.0
	var practice_expanded := bool(inputs.get("practice_settings_expanded", false))
	var practice_width := maxf(228.0, practice_combined.x)
	var practice_offsets := {
		"left": -258.0,
		"right": 258.0 if practice_expanded else -258.0 + practice_width,
		"top": -116.0 - practice_combined.y,
		"bottom": -116.0,
	}
	return {
		"status_custom_minimum": Vector2(status_width, 36.0),
		"status_position": Vector2(8.0, 8.0),
		"status_size": status_size,
		"controls_position": controls_position,
		"controls_size": controls_size,
		"practice_offsets": practice_offsets,
	}

static func apply_panel_layout(controls: Dictionary, layout: Dictionary) -> bool:
	var status_panel := controls.get("status_panel") as Control
	var controls_panel := controls.get("controls_panel") as Control
	if not is_instance_valid(status_panel) or not is_instance_valid(controls_panel):
		return false
	status_panel.custom_minimum_size = layout.get("status_custom_minimum", Vector2.ZERO)
	status_panel.position = layout.get("status_position", Vector2.ZERO)
	status_panel.size = layout.get("status_size", Vector2.ZERO)
	controls_panel.position = layout.get("controls_position", Vector2.ZERO)
	controls_panel.size = layout.get("controls_size", Vector2.ZERO)
	var practice_panel := controls.get("practice_panel") as Control
	if is_instance_valid(practice_panel):
		var offsets: Dictionary = layout.get("practice_offsets", {})
		practice_panel.offset_left = float(offsets.get("left", practice_panel.offset_left))
		practice_panel.offset_right = float(offsets.get("right", practice_panel.offset_right))
		practice_panel.offset_top = float(offsets.get("top", practice_panel.offset_top))
		practice_panel.offset_bottom = float(offsets.get("bottom", practice_panel.offset_bottom))
	return true

## Scene code supplies its viewport and owned panels; this coordinator measures and applies them.
static func layout_panels(controls: Dictionary, viewport_size: Vector2, practice_settings_expanded: bool) -> bool:
	var status_panel := controls.get("status_panel") as Control
	var controls_panel := controls.get("controls_panel") as Control
	if not is_instance_valid(status_panel) or not is_instance_valid(controls_panel):
		return false
	var status_width := minf(viewport_size.x - 16.0, maxf(196.0, viewport_size.x * 0.31))
	status_panel.custom_minimum_size = Vector2(maxf(0.0, status_width), 36.0)
	var practice_panel := controls.get("practice_panel") as Control
	var layout := compute_panel_layout({
		"viewport_size": viewport_size,
		"status_combined_minimum": status_panel.get_combined_minimum_size(),
		"controls_combined_minimum": controls_panel.get_combined_minimum_size(),
		"controls_minimum_width": controls_panel.custom_minimum_size.x,
		"practice_combined_minimum": practice_panel.get_combined_minimum_size() if is_instance_valid(practice_panel) else Vector2.ZERO,
		"practice_settings_expanded": practice_settings_expanded,
	})
	return apply_panel_layout(controls, layout)

static func apply_practice_panel_layout(panel: Control, combined_minimum: Vector2, settings_expanded: bool) -> bool:
	if not is_instance_valid(panel):
		return false
	var layout := compute_panel_layout({
		"practice_combined_minimum": combined_minimum,
		"practice_settings_expanded": settings_expanded,
	})
	var offsets: Dictionary = layout.practice_offsets
	panel.offset_left = float(offsets.left)
	panel.offset_right = float(offsets.right)
	panel.offset_top = float(offsets.top)
	panel.offset_bottom = float(offsets.bottom)
	return true

## `controls` contains scene-owned Control references; `display` is an explicit view model.
## Returns changed presentation dimensions so the scene can emit its public signals.
static func refresh_hud(controls: Dictionary, display: Dictionary) -> Dictionary:
	var objective_label := controls.get("objective_label") as Label
	if not is_instance_valid(objective_label):
		return {"ok": false, "objective_changed": false, "layout_changed": false}
	var objective_copy := str(display.get("objective_copy", ""))
	var objective_changed := objective_label.text != objective_copy
	objective_label.text = objective_copy
	_set_label(controls.get("map_title_label") as Label, str(display.get("map_title_copy", "")))
	_set_label(controls.get("status_label") as Label, str(display.get("status_copy", "")))
	if display.has("resource_copy"):
		_set_label(controls.get("resource_label") as Label, str(display["resource_copy"]))
	if display.has("technique_copy"):
		_set_label(controls.get("technique_status_label") as Label, str(display["technique_copy"]))
	var map_art := controls.get("map_art") as Node
	var landmarks: Array = display.get("landmarks", [])
	if is_instance_valid(map_art) and map_art.has_method("set_landmarks") \
		and map_art.get("landmarks") != landmarks:
		map_art.call("set_landmarks", landmarks)

	var eye_sight_button := controls.get("eye_sight_button") as Button
	var wind_art_button := controls.get("wind_art_button") as Button
	var technique_toggle_button := controls.get("technique_toggle_button") as Button
	var technique_top_row := controls.get("technique_top_row") as Control
	var technique_controls := controls.get("technique_controls") as Control
	var controls_panel := controls.get("controls_panel") as Control
	var eye_visible := bool(display.get("eye_sight_available", false))
	if is_instance_valid(eye_sight_button):
		eye_sight_button.visible = eye_visible
		eye_sight_button.text = ("收起天眼术 " if bool(display.get("eye_sight_active", false)) else "天眼术 ") \
			+ str(display.get("eye_sight_binding", "V"))
		eye_sight_button.tooltip_text = "观察韩立自身的淡白法力光；不会探查他人或影响战斗。"
	var controls_were_expanded := is_instance_valid(technique_top_row) and technique_top_row.visible \
		or is_instance_valid(technique_controls) and technique_controls.visible
	if bool(display.get("player_available", true)):
		var wind_visible := bool(display.get("wind_art_available", false))
		var actions_required := bool(display.get("technique_actions_required", false))
		var actions_expanded := actions_required or bool(display.get("technique_actions_expanded_by_user", false))
		var has_technique_actions := eye_visible or wind_visible
		if is_instance_valid(wind_art_button):
			wind_art_button.text = ("收御风诀 " if bool(display.get("wind_art_active", false)) else "御风诀 ") \
				+ str(display.get("wind_art_binding", "W"))
			wind_art_button.visible = wind_visible
		if is_instance_valid(technique_toggle_button):
			technique_toggle_button.visible = has_technique_actions
			technique_toggle_button.disabled = actions_required
			technique_toggle_button.text = "术法 −" if actions_expanded else "术法 +"
			technique_toggle_button.tooltip_text = "当前修炼或对练需要保留快捷按钮。" if actions_required \
				else "展开或收起术法快捷按钮；键盘快捷操作规则不变。"
		if is_instance_valid(technique_top_row):
			technique_top_row.visible = actions_expanded and has_technique_actions
		if is_instance_valid(technique_controls):
			technique_controls.visible = actions_expanded and wind_visible
			technique_controls.modulate = Color.WHITE if bool(display.get("technique_input_allowed", true)) else Color(0.72, 0.72, 0.72, 0.9)
	if is_instance_valid(controls_panel):
		controls_panel.visible = true
	var controls_are_expanded := is_instance_valid(technique_top_row) and technique_top_row.visible \
		or is_instance_valid(technique_controls) and technique_controls.visible
	return {
		"ok": true,
		"objective_changed": objective_changed,
		"layout_changed": controls_were_expanded != controls_are_expanded,
	}

## Apply the interaction strip and world prompt without asking the World for facts.
static func refresh_interaction(controls: Dictionary, display: Dictionary) -> Dictionary:
	var prompt_label := controls.get("prompt_label") as Label
	var controls_hint_label := controls.get("controls_hint_label") as Label
	var prompt_panel := controls.get("prompt_panel") as Control
	var target_label := str(display.get("target_label", ""))
	var action_copy := str(display.get("action_copy", ""))
	var prompt_copy := "%s  ·  %s" % [target_label, action_copy] if not target_label.is_empty() else str(display.get("fallback_prompt", ""))
	if is_instance_valid(prompt_label):
		prompt_label.text = prompt_copy
	if is_instance_valid(prompt_panel):
		prompt_panel.visible = not bool(display.get("player_ui_mounted", false))
	if is_instance_valid(controls_hint_label):
		controls_hint_label.text = str(display.get("controls_copy", ""))
	var target_id := str(display.get("target_id", ""))
	var interaction_copy := str(display.get("interaction_copy", ""))
	var interaction_action := str(display.get("interaction_action", ""))
	var interaction_changed := target_id != str(display.get("previous_target_id", "")) \
		or interaction_copy != str(display.get("previous_interaction_copy", "")) \
		or interaction_action != str(display.get("previous_interaction_action", ""))
	return {
		"interaction_changed": interaction_changed,
		"target_id": target_id,
		"interaction_copy": interaction_copy,
		"interaction_action": interaction_action,
	}

## Per-frame resource text is an explicit small update, separate from world simulation.
static func refresh_live_resources(controls: Dictionary, display: Dictionary) -> void:
	_set_label(controls.get("resource_label") as Label, str(display.get("resource_copy", "")))
	_set_label(controls.get("technique_status_label") as Label, str(display.get("technique_copy", "")))
	var wind_art_button := controls.get("wind_art_button") as Button
	if is_instance_valid(wind_art_button):
		wind_art_button.text = ("收御风诀 " if bool(display.get("wind_art_active", false)) else "御风诀 ") \
			+ str(display.get("wind_art_binding", "W"))

## Practice readiness is decided by the World; this method only applies its view model.
static func refresh_practice_panel(controls: Dictionary, display: Dictionary) -> bool:
	var panel := controls.get("panel") as Control
	if not is_instance_valid(panel):
		return false
	panel.visible = bool(display.get("visible", false))
	if not panel.visible:
		return true
	_set_label(controls.get("status_label") as Label, str(display.get("status_copy", "")))
	var options_row := controls.get("options_row") as Control
	if is_instance_valid(options_row):
		options_row.visible = bool(display.get("options_visible", false))
	var status_label := controls.get("status_label") as Label
	if is_instance_valid(status_label):
		status_label.visible = bool(display.get("status_visible", false))
	var settings_button := controls.get("settings_button") as Button
	if is_instance_valid(settings_button):
		settings_button.text = str(display.get("settings_copy", "练习设置 +"))
	var start_button := controls.get("start_button") as Button
	if is_instance_valid(start_button):
		start_button.text = str(display.get("start_copy", "开始基础对练"))
	var mode_buttons: Dictionary = controls.get("mode_buttons", {})
	var mode_states: Dictionary = display.get("mode_states", {})
	for mode_variant: Variant in mode_buttons:
		var button := mode_buttons[mode_variant] as Button
		var state: Dictionary = mode_states.get(str(mode_variant), {})
		if is_instance_valid(button):
			button.visible = bool(state.get("visible", false))
			button.disabled = bool(state.get("disabled", true))
			button.text = str(state.get("text", button.text))
	var clear_button := controls.get("clear_button") as Button
	if is_instance_valid(clear_button):
		clear_button.disabled = bool(display.get("clear_disabled", true))
	var loadout_buttons: Dictionary = controls.get("loadout_buttons", {})
	var loadout_states: Dictionary = display.get("loadout_states", {})
	for id_variant: Variant in loadout_buttons:
		var button := loadout_buttons[id_variant] as Button
		var state: Dictionary = loadout_states.get(str(id_variant), {})
		if is_instance_valid(button):
			button.disabled = bool(state.get("disabled", true))
			var base_copy := str(state.get("base_copy", button.text.trim_prefix("✓ ")))
			button.text = ("✓ " if bool(state.get("selected", false)) else "") + base_copy
	return true

static func _set_label(label: Label, copy: String) -> void:
	if is_instance_valid(label):
		label.text = copy
