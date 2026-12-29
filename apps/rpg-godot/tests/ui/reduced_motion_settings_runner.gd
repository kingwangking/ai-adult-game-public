extends Control
## Exercise the real SettingsMenu signal against live opening presentation Stages.

const SETTINGS_SCENE := "res://scenes/menus/settings_menu.tscn"
const DEPARTURE_SCENE := "res://scenes/nps/frm_departure_from_home.tscn"
const FORMULA_SCENE := "res://scenes/nps/frm_formula_assessment.tscn"

var _passed := 0
var _failures: Array[String] = []
var _settings: SettingsMenu
var _prefs: UserPrefs

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("SETTINGS_REDUCED_MOTION_PASS ", label)
	else:
		_failures.append(label)
		push_error("SETTINGS_REDUCED_MOTION_FAIL " + label)

func _run() -> void:
	_prefs = UserPrefs.new()
	_prefs.reduced_motion = false
	_prefs.ui_text_scale = 1.0
	_prefs.high_contrast_ui = false
	Globals.user_prefs = _prefs
	get_viewport().size = Vector2i(640, 360)
	await _frames(2)

	var departure := _instantiate_stage(DEPARTURE_SCENE)
	if departure != null:
		departure.prepare({"event_id": "frm_event_departure_from_home", "token": "settings:departure"}, null, {})
		departure.play_stage()
		_settings = _instantiate_settings()
		if _settings != null:
			await _frames(2)
			await _set_control_preferences(1.4, true)
			_check_layout("640x360 UI14 high-contrast", Vector2i(640, 360))
			await _test_departure_signal(departure)
		else:
			_check("SettingsMenu scene instantiates", false)
		await _dispose_stage(departure)

	var formula := _instantiate_stage(FORMULA_SCENE)
	if formula != null:
		formula.prepare({"event_id": "frm_event_formula_assessment", "map_id": "frm_map_shenshou_valley", "token": "settings:formula"}, null, {})
		formula.play_stage()
		await _frames(2)
		await _test_formula_signal(formula)
		await _dispose_stage(formula)
	else:
		_check("formula Stage scene instantiates", false)

	if is_instance_valid(_settings):
		# The project keeps a 640x360 logical viewport and scales it to the
		# configured desktop window. Verify the normal UI scale at that logical size.
		get_viewport().size = Vector2i(640, 360)
		await _set_control_preferences(1.0, false)
		_check_layout("640x360 normal-scale preferences", Vector2i(640, 360))
		_settings.close_settings()
		await _frames(2)
	else:
		_check("SettingsMenu remains available for normal-layout check", false)

	get_tree().paused = false
	print("SETTINGS_REDUCED_MOTION_RESULT passed=%d failed=%d" % [_passed, _failures.size()])
	get_tree().quit(0 if _failures.is_empty() else 1)

func _instantiate_stage(path: String) -> NPSStage:
	var packed := load(path) as PackedScene
	if packed == null:
		_check("Stage scene loads: " + path, false)
		return null
	var stage := packed.instantiate() as NPSStage
	if stage == null:
		_check("Stage implements NPSStage: " + path, false)
		return null
	add_child(stage)
	return stage

func _instantiate_settings() -> SettingsMenu:
	var packed := load(SETTINGS_SCENE) as PackedScene
	if packed == null:
		return null
	var instance := packed.instantiate() as SettingsMenu
	if instance == null:
		return null
	add_child(instance)
	return instance

func _toggle_reduced_motion(enabled: bool) -> void:
	if not is_instance_valid(_settings):
		_check("SettingsMenu exists for reduced-motion toggle", false)
		return
	var toggle := _settings.get_node_or_null("Panel/BackgroundPanel/MarginContainer/VBoxContainer/MarginContainer/GridContainer/ReducedMotionToggle") as CheckButton
	if toggle == null:
		_check("ReducedMotionToggle exists", false)
		return
	toggle.set_pressed_no_signal(enabled)
	var error := toggle.emit_signal("toggled", enabled)
	_check("actual ReducedMotionToggle signal dispatches without error", error == OK)
	await _frames(1)

func _set_control_preferences(scale_factor: float, high_contrast: bool) -> void:
	if not is_instance_valid(_settings):
		return
	_settings.text_scale_slider.value = scale_factor
	_settings.high_contrast_toggle.set_pressed_no_signal(high_contrast)
	var error := _settings.high_contrast_toggle.emit_signal("toggled", high_contrast)
	_check("actual high-contrast toggle signal dispatches without error", error == OK)
	await _frames(2)

func _test_departure_signal(stage: NPSStage) -> void:
	await _toggle_reduced_motion(true)
	var caption_motion := stage.get("_caption_motion") as AnimationPlayer
	var story := stage.get_node_or_null("Story") as Label
	_check("SettingsMenu persists reduced motion and broadcasts it to live departure Stage",
		_prefs.reduced_motion and stage.reduced_motion)
	_check("departure caption snaps to readable static text",
		caption_motion != null and not caption_motion.is_playing()
		and story != null and is_equal_approx(story.modulate.a, 1.0))
	await _toggle_reduced_motion(false)
	_check("turning reduced motion off restores the live departure Stage preference",
		not _prefs.reduced_motion and not stage.reduced_motion)
	stage.call("_advance")
	await _frames(1)
	_check("departure resumes subtitle motion on its next authored beat",
		caption_motion != null and caption_motion.is_playing())

func _test_formula_signal(stage: NPSStage) -> void:
	stage.call("_advance")
	await _frames(1)
	_check("formula Stage creates its normal camera cue tween", stage.get("_camera_tween") != null)
	await _toggle_reduced_motion(true)
	var expected_focus := float((stage.get("_event_beats") as Array)[1].get("focus_x", 320.0))
	_check("SettingsMenu broadcasts reduced motion and stops the formula camera tween",
		_prefs.reduced_motion and stage.reduced_motion and stage.get("_camera_tween") == null
		and is_equal_approx(float(stage.get("_camera_focus_x")), expected_focus))
	await _toggle_reduced_motion(false)
	_check("turning reduced motion off restores the formula Stage preference",
		not _prefs.reduced_motion and not stage.reduced_motion)
	stage.call("_advance")
	await _frames(1)
	_check("formula camera motion resumes on the next authored beat",
		stage.get("_camera_tween") != null)

func _check_layout(label: String, expected_size: Vector2i) -> void:
	if not is_instance_valid(_settings):
		_check(label + " SettingsMenu exists", false)
		return
	var viewport_rect := get_viewport().get_visible_rect()
	var reduced_toggle := _settings.get_node_or_null("Panel/BackgroundPanel/MarginContainer/VBoxContainer/MarginContainer/GridContainer/ReducedMotionToggle") as Control
	var close_button := _settings.get_node_or_null("Panel/BackgroundPanel/MarginContainer/VBoxContainer/HBoxContainer/CloseButton") as Control
	var actual_size := Vector2i(roundi(viewport_rect.size.x), roundi(viewport_rect.size.y))
	_check("%s viewport size actual=%s requested=%s" % [label, str(actual_size), str(expected_size)],
		actual_size == expected_size)
	_check_control_inside(label + " ReducedMotionToggle", reduced_toggle, viewport_rect)
	_check_control_inside(label + " CloseButton", close_button, viewport_rect)

func _check_control_inside(label: String, control: Control, bounds: Rect2) -> void:
	if control == null:
		_check(label + " exists", false)
		return
	var rect := control.get_global_rect()
	var minimum := control.get_combined_minimum_size()
	_check(label + " is fully inside the viewport", rect.size.x > 0.0 and rect.size.y > 0.0
		and rect.position.x >= bounds.position.x - 1.0 and rect.position.y >= bounds.position.y - 1.0
		and rect.end.x <= bounds.end.x + 1.0 and rect.end.y <= bounds.end.y + 1.0)
	_check(label + " retains its minimum text/control size", rect.size.x + 1.0 >= minimum.x
		and rect.size.y + 1.0 >= minimum.y)

func _dispose_stage(stage: NPSStage) -> void:
	if not is_instance_valid(stage):
		return
	stage.cleanup_stage()
	remove_child(stage)
	stage.queue_free()
	await _frames(1)

func _frames(count: int) -> void:
	for _index in count:
		await get_tree().process_frame
