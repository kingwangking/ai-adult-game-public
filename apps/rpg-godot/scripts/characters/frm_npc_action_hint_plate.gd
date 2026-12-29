extends PanelContainer
## Presentation-only backplate that follows the existing NPC proximity label.

var _action_hint: Control
var _actor: Node
var _key_label: Label


func _ready() -> void:
	_key_label = get_node_or_null("PromptRow/Keycap/Key") as Label
	_actor = get_parent()
	if _actor != null:
		_action_hint = _actor.get_node_or_null("ActionHint") as Control
	if _action_hint == null:
		visible = false
		return
	_action_hint.visibility_changed.connect(_sync_visibility)
	_sync_visibility()


func _process(_delta: float) -> void:
	_sync_visibility()


func _sync_visibility() -> void:
	var action_hint_visible := is_instance_valid(_action_hint) and _action_hint.is_visible_in_tree()
	var dialogue_balloon: Variant = _actor.get("active_dialogue_balloon") if is_instance_valid(_actor) else null
	var dialogue_open: bool = is_instance_valid(dialogue_balloon) and dialogue_balloon.is_inside_tree()
	var should_show: bool = action_hint_visible and not dialogue_open
	if visible != should_show:
		visible = should_show
	set_process(action_hint_visible or dialogue_open)
	_sync_key_label()


func _sync_key_label() -> void:
	if not is_instance_valid(_key_label):
		return
	var key_copy := "未绑定"
	if InputMap.has_action("character_talk"):
		for event: InputEvent in InputMap.action_get_events("character_talk"):
			if event is InputEventKey:
				var key_event := event as InputEventKey
				var keycode := key_event.physical_keycode if key_event.physical_keycode != 0 else key_event.keycode
				if keycode == 0:
					continue
				key_copy = OS.get_keycode_string(keycode)
				match key_copy:
					"Escape": key_copy = "Esc"
					"Up": key_copy = "↑"
					"Down": key_copy = "↓"
					"Left": key_copy = "←"
					"Right": key_copy = "→"
				break
			if event is InputEventJoypadButton or event is InputEventJoypadMotion:
				key_copy = event.as_text()
				break
	if _key_label.text != key_copy:
		_key_label.text = key_copy
