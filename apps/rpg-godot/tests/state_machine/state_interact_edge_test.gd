extends Node
## Focused regression for Pressed and Released StateInteract edge dispatch.

const PLAYER_SCENE := preload("res://entities/player/player.tscn")
const STATE_INTERACT_SCRIPT := preload("res://scripts/state_machine/states/state_interact.gd")

var passed := 0
var failed := 0


func _ready() -> void:
	await _run()
	print("STATE_INTERACT_EDGE_RESULT passed=%d failed=%d" % [passed, failed])
	get_tree().quit(0 if failed == 0 else 1)


func _run() -> void:
	check("interact action is configured", InputMap.has_action("interact"))
	if not InputMap.has_action("interact"):
		return
	var player := PLAYER_SCENE.instantiate() as PlayerEntity
	var machine_owner := Node.new()
	machine_owner.name = "StateInteractTestOwner"
	var state_machine := StateMachine.new()
	var state := STATE_INTERACT_SCRIPT.new() as StateInteract
	state.action_trigger = "interact"
	state.action_mode = "Released"
	state_machine.add_child(state)
	state_machine.current_state = state
	machine_owner.add_child(state_machine)
	state_machine.owner = machine_owner
	get_tree().root.add_child.call_deferred(player)
	get_tree().root.add_child.call_deferred(machine_owner)
	await get_tree().process_frame
	player.input_enabled = true
	var machine_is_ready := state_machine.initialized \
		and state_machine.current_state == state \
		and state_machine.states.has(state) \
		and state.active
	check("StateMachine initializes StateInteract as its active current state", machine_is_ready)
	if not machine_is_ready:
		player.queue_free()
		machine_owner.queue_free()
		return
	await get_tree().create_timer(state.reset_delay + 0.05).timeout
	Input.action_press("interact")
	state._set_entity(player)
	check("Released mode does not fire when entering range while the button is held", not state.interacting)
	state_machine._process(0.0)
	check("Released mode waits for the release edge", not state.interacting)
	await get_tree().process_frame
	Input.action_release("interact")
	state_machine._process(0.0)
	check("Released mode interacts on release although the action is no longer pressed",
		state.interacting and not Input.is_action_pressed("interact"))

	Input.action_release("interact")
	await get_tree().process_frame
	state.interacting = false
	state.action_mode = "Pressed"
	Input.action_press("interact")
	state_machine._process(0.0)
	check("Pressed mode still interacts on the press edge", state.interacting)
	Input.action_release("interact")
	player.queue_free()
	machine_owner.queue_free()


func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("STATE_INTERACT_EDGE_PASS ", label)
	else:
		failed += 1
		push_error("STATE_INTERACT_EDGE_FAIL " + label)
