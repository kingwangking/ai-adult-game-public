extends Node
## Focused engine-input check for the existing Right movement and E interaction bindings.

const PLAYER_SCENE := preload("res://entities/player/player.tscn")
const STATE_INTERACT_SCRIPT := preload("res://scripts/state_machine/states/state_interact.gd")

var _passed := 0
var _failed := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()
	print("FRM_PLAYER_KEYBOARD_INPUT_RESULT passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)

func _run() -> void:
	var player := PLAYER_SCENE.instantiate() as PlayerEntity
	add_child(player)
	await _wait_frames(3)
	var movement_machine := player.get_node("StateMachine") as StateMachine
	_check("player starts with its movement state active",
		movement_machine.initialized and movement_machine.current_state != null
		and movement_machine.current_state.name == &"move")

	player.global_position = Vector2.ZERO
	player.velocity = Vector2.ZERO
	_send_physical_key(KEY_RIGHT, true)
	await _wait_physics_frames(8)
	var moved_right := player.global_position.x > 2.0
	_send_physical_key(KEY_RIGHT, false)
	await _wait_physics_frames(2)
	_check("physical Right input reaches the player movement state",
		InputMap.has_action("move_right") and moved_right)

	var interaction_owner := Node.new()
	interaction_owner.name = "KeyboardInteractionTestOwner"
	var interaction_machine := StateMachine.new()
	var interaction := STATE_INTERACT_SCRIPT.new() as StateInteract
	interaction.action_trigger = "interact"
	interaction.action_mode = "Pressed"
	interaction_machine.add_child(interaction)
	interaction_machine.current_state = interaction
	interaction_owner.add_child(interaction_machine)
	interaction_machine.owner = interaction_owner
	add_child(interaction_owner)
	await _wait_frames(2)
	await get_tree().create_timer(interaction.reset_delay + 0.05).timeout
	_check("interaction state finishes its startup reset before the key check",
		interaction_machine.initialized and interaction_machine.current_state == interaction
		and not interaction.interacting)
	interaction._set_entity(player)
	_send_physical_key(KEY_E, true)
	await _wait_frames(2)
	_check("a physical E tap reaches the active interaction state",
		InputMap.has_action("interact") and interaction_machine.initialized and interaction.interacting)
	_send_physical_key(KEY_E, false)
	await _wait_frames(1)

	interaction_owner.queue_free()
	player.queue_free()
	await get_tree().process_frame

func _send_physical_key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)

func _wait_frames(count: int) -> void:
	for _index in count:
		await get_tree().process_frame

func _wait_physics_frames(count: int) -> void:
	for _index in count:
		await get_tree().physics_frame

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("PASS: ", label)
	else:
		_failed += 1
		push_error("FAIL: " + label)
