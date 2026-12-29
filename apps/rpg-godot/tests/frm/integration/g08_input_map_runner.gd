extends SceneTree

var _passed := 0
var _failed := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_check("W does not also trigger UI up while it is the wind-art technique key",
		InputMap.has_action("ui_up") and not _action_has_physical_key("ui_up", KEY_W))
	_check("arrow up remains the UI navigation key",
		_action_has_physical_key("ui_up", KEY_UP))
	_check("arrow up remains the player movement key",
		_action_has_physical_key("move_up", KEY_UP))
	_check("all four movement directions accept any connected D-pad and left-stick axes",
		_action_has_joy_button("move_up", JOY_BUTTON_DPAD_UP)
		and _action_has_joy_button("move_down", JOY_BUTTON_DPAD_DOWN)
		and _action_has_joy_button("move_left", JOY_BUTTON_DPAD_LEFT)
		and _action_has_joy_button("move_right", JOY_BUTTON_DPAD_RIGHT)
		and _action_has_joy_axis("move_up", JOY_AXIS_LEFT_Y, -1.0)
		and _action_has_joy_axis("move_down", JOY_AXIS_LEFT_Y, 1.0)
		and _action_has_joy_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
		and _action_has_joy_axis("move_right", JOY_AXIS_LEFT_X, 1.0))
	_check("D-pad up/down navigate menu focus", _action_has_joy_button("ui_up", JOY_BUTTON_DPAD_UP)
		and _action_has_joy_button("ui_down", JOY_BUTTON_DPAD_DOWN))
	_check("left stick navigates menu focus", _action_has_joy_axis("ui_left", JOY_AXIS_LEFT_X, -1.0))
	_check("controller south face button confirms menu focus", _action_has_any_joy_button("ui_accept", JOY_BUTTON_A))
	_check("controller east face button cancels menus", _action_has_any_joy_button("ui_cancel", JOY_BUTTON_B))
	_check("attack, interaction, dialogue and inventory have distinct controller buttons",
		_action_has_joy_button("attack", JOY_BUTTON_A)
		and _action_has_joy_button("interact", JOY_BUTTON_X)
		and _action_has_joy_button("character_talk", JOY_BUTTON_Y)
		and _action_has_joy_button("inventory", JOY_BUTTON_RIGHT_SHOULDER))
	_check("movement actions feed the same vector consumed by the player",
		_test_movement_vector())
	print("G08_INPUT_RESULT passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _action_has_physical_key(action: StringName, keycode: Key) -> bool:
	if not InputMap.has_action(action):
		return false
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			var key_event := event as InputEventKey
			if key_event.physical_keycode == keycode or key_event.keycode == keycode:
				return true
	return false


func _action_has_joy_button(action: StringName, button_index: JoyButton) -> bool:
	if not InputMap.has_action(action):
		return false
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadButton and (event as InputEventJoypadButton).button_index == button_index \
			and (event as InputEventJoypadButton).device == -1:
			return true
	return false


func _action_has_any_joy_button(action: StringName, button_index: JoyButton) -> bool:
	if not InputMap.has_action(action):
		return false
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadButton and (event as InputEventJoypadButton).button_index == button_index:
			return true
	return false


func _action_has_joy_axis(action: StringName, axis: JoyAxis, axis_value: float) -> bool:
	if not InputMap.has_action(action):
		return false
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadMotion and (event as InputEventJoypadMotion).axis == axis \
			and is_equal_approx((event as InputEventJoypadMotion).axis_value, axis_value) \
			and (event as InputEventJoypadMotion).device == -1:
			return true
	return false


func _test_movement_vector() -> bool:
	Input.action_press("move_right", 0.85)
	var movement := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var applied := movement.x > 0.5
	Input.action_release("move_right")
	return applied


func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
	else:
		_failed += 1
		push_error("G08 input-map failure: " + label)
