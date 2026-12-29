## Moves and controls an entity through inputs.
class_name StateInputMove
extends StateEntity

@export var run_speed_increment := 1.5

func physics_update(_delta):
	if entity and entity.input_enabled:
		_handle_inputs()

func _handle_inputs():
	var input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var run_multiplier := run_speed_increment if Input.get_action_strength("run") > 0 else 1.0
	var technique_multiplier := 1.0
	if entity is PlayerEntity:
		var world := entity.get_tree().get_first_node_in_group("frm_world")
		if world != null and world.has_method("get_wind_art_speed_multiplier"):
			technique_multiplier = maxf(1.0, float(world.call("get_wind_art_speed_multiplier")))
	entity.speed_multiplier = run_multiplier * technique_multiplier
	entity.move(input_dir)
