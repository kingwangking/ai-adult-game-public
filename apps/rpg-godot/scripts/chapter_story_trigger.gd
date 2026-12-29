extends Area2D
## Small world trigger attached to Lin Tinglan's map location.
signal interacted

var player_in_range := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body is PlayerEntity:
		player_in_range = true

func _on_body_exited(body: Node2D) -> void:
	if body is PlayerEntity:
		player_in_range = false

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_range or not event.is_action_pressed("interact"):
		return
	if event is InputEventKey and event.is_echo():
		return
	if player_in_range:
		interacted.emit()
		get_viewport().set_input_as_handled()
