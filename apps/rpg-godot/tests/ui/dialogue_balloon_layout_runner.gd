extends Node
## Verifies the existing dialogue response container stays on-screen and follows focus.

const BALLOON_SCENE: PackedScene = preload("res://dialogues/balloons/dialogue_balloon.tscn")
const DIALOGUE_RESPONSE = preload("res://addons/dialogue_manager/dialogue_response.gd")

var passed := 0
var failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("DIALOGUE_BALLOON_LAYOUT_PASS ", label)
	else:
		failures.append(label)
		push_error("DIALOGUE_BALLOON_LAYOUT_FAIL " + label)


func _has_physical_key_binding(action_name: StringName, physical_key: Key) -> bool:
	for event: InputEvent in InputMap.action_get_events(action_name):
		if event is InputEventKey:
			var key_event := event as InputEventKey
			if key_event.physical_keycode == physical_key or key_event.keycode == physical_key:
				return true
	return false


func _run() -> void:
	var player_marker := Node2D.new()
	player_marker.position = Vector2(320.0, 180.0)
	player_marker.add_to_group(Const.GROUP.PLAYER)
	add_child(player_marker)
	var balloon := BALLOON_SCENE.instantiate()
	add_child(balloon)
	await get_tree().process_frame

	var small_rect: Rect2 = balloon.call("_response_rect_for_viewport", Vector2(320, 240))
	var small_panel_top := float(balloon.call("_dialogue_panel_top_for_viewport", Vector2(320, 240)))
	_check("small-window response bounds remain between the top safe area and dialogue panel",
		small_rect.position.y >= 72.0 and small_rect.end.y <= small_panel_top - 32.0
		and small_rect.size.y >= 48.0 and small_rect.position.x >= 8.0
		and small_rect.end.x <= 312.0 and small_rect.size.x <= 304.0
		and is_equal_approx(small_rect.get_center().x, 160.0))
	var centered_player_rect: Rect2 = balloon.call("_response_rect_for_viewport", Vector2(640, 360), 320.0)
	_check("default choices use the clear side of the centered player",
		centered_player_rect.position.x >= 8.0
		and centered_player_rect.end.x <= 320.0
		and centered_player_rect.size.x <= 300.0)
	var left_player_rect: Rect2 = balloon.call("_response_rect_for_viewport", Vector2(640, 360), 160.0)
	_check("choices move to the right when the player is left of center",
		left_player_rect.position.x >= 332.0
		and left_player_rect.end.x <= 632.0
		and left_player_rect.size.x <= 300.0)

	var scroll := balloon.get_node("Balloon/Responses") as ScrollContainer
	var menu := balloon.get_node("Balloon/Responses/ResponsesMenu") as DialogueResponsesMenu
	var dialogue_panel := balloon.get_node("Balloon/Panel") as Panel
	var dialogue_accept_action := StringName(balloon.get("next_action"))
	_check("dialogue and choices share an isolated advance action", dialogue_accept_action == &"frm_dialogue_accept" and menu.next_action == dialogue_accept_action)
	_check("dialogue advance preserves Enter and Space while adding E",
		_has_physical_key_binding(dialogue_accept_action, KEY_ENTER)
		and _has_physical_key_binding(dialogue_accept_action, KEY_SPACE)
		and _has_physical_key_binding(dialogue_accept_action, KEY_E))
	var current_rect: Rect2 = scroll.get_global_rect()
	_check("default 640x360 choices fit between the top HUD and dialogue panel",
		current_rect.position.y >= 132.0
		and current_rect.end.y <= dialogue_panel.position.y - 12.0
		and current_rect.position.x >= 8.0 and current_rect.end.x <= 320.0
		and current_rect.size.x <= 300.0)
	var standard_rect: Rect2 = balloon.call("_response_rect_for_viewport", Vector2(1024, 576))
	_check("1024x576 logical viewport keeps centered compact choices above the dialogue panel",
		standard_rect.size.x <= 440.0
		and standard_rect.size.y <= 190.0
		and standard_rect.end.y <= 444.0
		and is_equal_approx(standard_rect.get_center().x, 512.0))
	var wide_rect: Rect2 = balloon.call("_response_rect_for_viewport", Vector2(1280, 720))
	_check("wide logical viewport caps dialogue choice width and height",
		wide_rect.size.x <= 440.0
		and wide_rect.size.y <= 190.0
		and is_equal_approx(wide_rect.get_center().x, 640.0))

	var choices: Array = []
	for index in range(16):
		var response = DIALOGUE_RESPONSE.new()
		match index:
			0: response.text = "问他为何选中韩立和张铁作记名弟子。"
			1: response.text = "问他准许学些什么。"
			_: response.text = "继续询问第%02d个差事安排。" % index
		choices.append(response)
	menu.responses = choices
	balloon.get_node("Balloon").show()
	menu.show()
	await get_tree().process_frame
	await get_tree().process_frame

	var items: Array = menu.get_menu_items()
	_check("many authored choices create a scrollable list", items.size() == 16 and scroll.get_v_scroll_bar().max_value > 0.0)
	if items.size() == 16:
		var first := items[0] as Control
		var first_button := first as Button
		var last := items[items.size() - 1] as Control
		var first_choice_rect := first.get_global_rect()
		var choices_scroll_rect := scroll.get_global_rect()
		_check("Chinese dialogue choices stay left aligned, wrapped, and comfortably readable",
			first_button != null
			and first_button.text == "问他为何选中韩立和张铁作记名弟子。"
			and first_button.alignment == HORIZONTAL_ALIGNMENT_LEFT
			and first_button.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART
			and first_button.get_theme_font_size("font_size") == 16)
		_check("response choices use the available width instead of clustering at the left edge",
			first_choice_rect.size.x >= choices_scroll_rect.size.x * 0.9
			and first_choice_rect.position.x >= choices_scroll_rect.position.x
			and first_choice_rect.end.x <= choices_scroll_rect.end.x)
		last.grab_focus()
		await get_tree().process_frame
		await get_tree().process_frame
		var last_rect := last.get_global_rect()
		var scroll_rect := scroll.get_global_rect()
		_check("keyboard focus scrolls the final choice fully into view",
			scroll.scroll_vertical > 0
			and last_rect.position.y >= scroll_rect.position.y
			and last_rect.end.y <= scroll_rect.end.y
			and not last.disabled)
		first.grab_focus()
		await get_tree().process_frame
		await get_tree().process_frame
		var first_rect := first.get_global_rect()
		_check("keyboard focus scrolls back to the first choice",
			scroll.scroll_vertical == 0
			and first_rect.position.y >= scroll.get_global_rect().position.y
			and first_rect.end.y <= scroll.get_global_rect().end.y
			and not first.disabled)

		var stale_response := last
		stale_response.grab_focus()
		var replacement_response = DIALOGUE_RESPONSE.new()
		replacement_response.text = "Continue with the updated conversation"
		menu.responses = [replacement_response]
		var replacement_items: Array = menu.get_menu_items()
		_check("replacing a dialogue page immediately detaches its old focused choice",
			not stale_response.is_inside_tree() and replacement_items.size() == 1)
		await get_tree().process_frame
		await get_tree().process_frame
		replacement_items = menu.get_menu_items()
		_check("deferred auto-scroll safely ignores removed choices after a branch change",
			replacement_items.size() == 1
			and replacement_items[0].is_inside_tree()
			and scroll.is_ancestor_of(replacement_items[0])
			and scroll.scroll_vertical == 0)

	player_marker.queue_free()
	await get_tree().process_frame
	var small_container := SubViewportContainer.new()
	small_container.size = Vector2(320.0, 240.0)
	small_container.stretch = true
	add_child(small_container)
	var small_viewport := SubViewport.new()
	small_viewport.size = Vector2i(320, 240)
	small_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	small_container.add_child(small_viewport)
	var small_background := ColorRect.new()
	small_background.color = Color("36433a")
	small_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	small_viewport.add_child(small_background)
	var small_player_marker := Node2D.new()
	small_player_marker.position = Vector2(160.0, 180.0)
	small_player_marker.add_to_group(Const.GROUP.PLAYER)
	small_viewport.add_child(small_player_marker)
	var small_balloon := BALLOON_SCENE.instantiate()
	small_viewport.add_child(small_balloon)
	var small_balloon_root := small_balloon.get_node("Balloon") as Control
	var small_dialogue_panel := small_balloon.get_node("Balloon/Panel") as Panel
	var small_name_panel := small_balloon.get_node("Balloon/NameContainer") as Panel
	var small_character_label := small_balloon.get_node("Balloon/NameContainer/MarginContainer/CharacterLabel") as RichTextLabel
	var small_dialogue_label := small_balloon.get_node("Balloon/Panel/Dialogue/VBoxContainer/DialogueLabel") as RichTextLabel
	var small_scroll := small_balloon.get_node("Balloon/Responses") as ScrollContainer
	var small_menu := small_balloon.get_node("Balloon/Responses/ResponsesMenu") as DialogueResponsesMenu
	small_character_label.text = "墨大夫"
	small_dialogue_label.text = "说吧，只问眼下差事相关的事。"
	small_dialogue_label.visible_characters = -1
	small_menu.responses = choices
	small_balloon_root.show()
	small_dialogue_panel.show()
	small_name_panel.show()
	small_menu.show()
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var rendered_small_rect := small_scroll.get_global_rect()
	var rendered_panel_rect := small_dialogue_panel.get_global_rect()
	var rendered_small_items: Array = small_menu.get_menu_items()
	_check("actual 320x240 viewport reflows the dialogue panel and reserves at least 48 pixels for choices",
		small_viewport.size == Vector2i(320, 240)
		and is_equal_approx(small_dialogue_panel.offset_top, -84.0)
		and rendered_panel_rect.position.y >= 150.0
		and rendered_panel_rect.position.y <= 160.0
		and rendered_small_rect.size.y >= 48.0
		and rendered_small_rect.end.y <= rendered_panel_rect.position.y - 32.0)
	_check("actual small-window Chinese choices remain scrollable",
		rendered_small_items.size() == 16 and small_scroll.get_v_scroll_bar().max_value > 0.0)
	if rendered_small_items.size() >= 2:
		var small_first_rect := (rendered_small_items[0] as Control).get_global_rect()
		var small_second_rect := (rendered_small_items[1] as Control).get_global_rect()
		_check("actual small-window first Chinese choice is fully visible",
			small_first_rect.position.y >= rendered_small_rect.position.y
			and small_first_rect.end.y <= rendered_small_rect.end.y)
		_check("actual small-window second Chinese choice is fully visible",
			small_second_rect.position.y >= rendered_small_rect.position.y
			and small_second_rect.end.y <= rendered_small_rect.end.y)
		_check("actual small-window Chinese choices use a readable 14px font",
			(rendered_small_items[0] as Button).get_theme_font_size("font_size") == 14)
	var small_capture_path := OS.get_environment("DIALOGUE_SMALL_VIEWPORT_CAPTURE_PATH").strip_edges()
	if not small_capture_path.is_empty():
		var small_image := small_viewport.get_texture().get_image()
		_check("actual 320x240 dialogue viewport screenshot saves at the requested size",
			small_image.get_size() == Vector2i(320, 240)
			and small_image.save_png(small_capture_path) == OK)

	var opening_balloon := BALLOON_SCENE.instantiate()
	Input.action_press(&"interact")
	add_child(opening_balloon)
	var family_dialogue := load("res://dialogues/frm_ch0001_family_meeting.dialogue") as DialogueResource
	opening_balloon.dialogue_resource = family_dialogue
	await opening_balloon.start(family_dialogue)
	var opening_menu := opening_balloon.get_node("Balloon/Responses/ResponsesMenu") as DialogueResponsesMenu
	for _frame in range(180):
		if opening_balloon.dialogue_line != null and opening_balloon.dialogue_line.responses.size() > 0 \
			and not (opening_balloon.get_node("Balloon/Panel/Dialogue/VBoxContainer/DialogueLabel") as DialogueLabel).is_typing:
			break
		await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var family_body_label := opening_balloon.get_node("Balloon/Panel/Dialogue/VBoxContainer/DialogueLabel") as DialogueLabel
	var family_dialogue_panel := opening_balloon.get_node("Balloon/Panel") as Panel
	var opening_line_id: String = opening_balloon.dialogue_line.id if opening_balloon.dialogue_line != null else ""
	var family_response: DialogueResponse = opening_balloon.dialogue_line.responses[0] if opening_balloon.dialogue_line != null and opening_balloon.dialogue_line.responses.size() > 0 else null
	_check("family dialogue opens with its authored choices", not opening_line_id.is_empty() and family_response != null)
	_check("family choice page keeps the full typed body visible inside the fixed balloon",
		family_response != null and family_body_label.text == opening_balloon.dialogue_line.text
		and family_body_label.visible_characters == family_body_label.get_total_character_count()
		and family_body_label.get_line_count() == family_body_label.get_visible_line_count()
		and not family_body_label.fit_content
		and family_body_label.get_global_rect().position.y >= family_dialogue_panel.get_global_rect().position.y
		and family_body_label.get_global_rect().end.y <= family_dialogue_panel.get_global_rect().end.y)
	opening_balloon.call("_on_responses_menu_response_selected", family_response)
	await get_tree().process_frame
	_check("the interaction press cannot auto-select the first family response", opening_balloon.dialogue_line != null and opening_balloon.dialogue_line.id == opening_line_id)
	Input.action_release(&"interact")
	await get_tree().process_frame
	_check("dialogue accepts input after the opening key is released", not bool(opening_balloon.get("_initial_accept_blocked")))

	var e_event := InputEventKey.new()
	e_event.physical_keycode = KEY_E
	e_event.keycode = KEY_E
	e_event.pressed = true
	var first_choice: Control = opening_menu.get_menu_items()[0]
	opening_menu.call("_on_response_gui_input", e_event, first_choice, family_response)
	await get_tree().process_frame
	var answer_line_id: String = opening_balloon.dialogue_line.id if opening_balloon.dialogue_line != null else ""
	var answer_label := opening_balloon.get_node("Balloon/Panel/Dialogue/VBoxContainer/DialogueLabel") as DialogueLabel
	_check("E selects the authored family choice", answer_line_id != opening_line_id and opening_balloon.dialogue_line.text.contains("我想离开"))
	opening_balloon.call("_on_balloon_gui_input", e_event)
	_check("E during typewriter does not skip or advance the current answer",
		opening_balloon.dialogue_line != null and opening_balloon.dialogue_line.id == answer_line_id
		and answer_label.is_typing)
	for _frame in range(180):
		if opening_balloon.is_waiting_for_input:
			break
		await get_tree().process_frame
	_check("family answer finishes and waits for the next input", opening_balloon.is_waiting_for_input)
	opening_balloon.call("_on_balloon_gui_input", e_event)
	await get_tree().process_frame
	_check("E advances the completed answer and closes the family dialogue", not is_instance_valid(opening_balloon))

	balloon.queue_free()
	small_balloon.queue_free()
	if is_instance_valid(opening_balloon):
		opening_balloon.queue_free()
	small_container.queue_free()
	await get_tree().process_frame
	if InputMap.has_action(dialogue_accept_action):
		InputMap.erase_action(dialogue_accept_action)
	print("DIALOGUE_BALLOON_LAYOUT_RESULT passed=", passed, " failed=", failures.size())
	get_tree().quit(0 if failures.is_empty() else 2)
