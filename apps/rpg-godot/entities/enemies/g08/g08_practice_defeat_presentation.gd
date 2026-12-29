extends Node
## Visual-only response to the optional practice opponent's down request.

const PRESENTATION_DURATION := 0.46
const FADE_DELAY := 0.10

var _enemy: Node2D
var _presentation: Node2D


func _ready() -> void:
	_enemy = get_parent() as Node2D
	if _enemy == null:
		return
	_connect_enemy_signal(&"practice_opponent_down", _on_practice_opponent_down)
	_connect_enemy_signal(&"practice_respawned", _on_practice_respawned)


func _connect_enemy_signal(signal_name: StringName, callback: Callable) -> void:
	if _enemy.has_signal(signal_name) and not _enemy.is_connected(signal_name, callback):
		_enemy.connect(signal_name, callback)


func _on_practice_opponent_down(request: Dictionary) -> void:
	if request.get("outcome") != &"practice_opponent_down" \
		or bool(request.get("canonical_effect", true)) \
		or bool(request.get("progression_request", true)) \
		or bool(request.get("reward_request", true)):
		return
	_play_down_presentation()


func _play_down_presentation() -> void:
	_clear_presentation()
	if not is_instance_valid(_enemy):
		return
	var parent := _enemy.get_parent()
	var source_sprite := _enemy.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if parent == null or source_sprite == null:
		return

	var presentation := Node2D.new()
	presentation.name = "G08PracticeDefeatPresentation"
	presentation.z_index = _enemy.z_index
	presentation.z_as_relative = _enemy.z_as_relative
	parent.add_child(presentation)
	presentation.global_transform = _enemy.global_transform
	_presentation = presentation

	var ring := Line2D.new()
	ring.name = "DownRing"
	ring.points = _ground_ring_points()
	ring.closed = true
	ring.width = 2.0
	ring.default_color = Color(0.88, 0.77, 0.53, 0.86)
	ring.position = Vector2(0, 5)
	ring.z_index = -1
	presentation.add_child(ring)

	var defeated_sprite := source_sprite.duplicate() as AnimatedSprite2D
	if defeated_sprite == null:
		presentation.queue_free()
		_presentation = null
		return
	defeated_sprite.name = "DefeatedSprite"
	presentation.add_child(defeated_sprite)
	defeated_sprite.pause()

	var tween := presentation.create_tween()
	tween.set_parallel(true)
	tween.tween_property(presentation, "scale", Vector2(1.10, 0.58), 0.18) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(presentation, "rotation", presentation.rotation + deg_to_rad(12.0), 0.18) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(presentation, "modulate:a", 0.0, PRESENTATION_DURATION - FADE_DELAY) \
		.set_delay(FADE_DELAY).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_property(ring, "scale", Vector2(1.75, 1.35), PRESENTATION_DURATION) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.chain().tween_callback(_finish_presentation.bind(presentation))


func _ground_ring_points() -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in range(17):
		var angle := TAU * float(index) / 16.0
		points.append(Vector2(cos(angle) * 11.0, sin(angle) * 4.5))
	return points


func _finish_presentation(presentation: Node2D) -> void:
	if is_instance_valid(presentation):
		presentation.queue_free()
	if _presentation == presentation:
		_presentation = null


func _on_practice_respawned(_enemy_id: StringName) -> void:
	_clear_presentation()


func _clear_presentation() -> void:
	if is_instance_valid(_presentation):
		_presentation.queue_free()
	_presentation = null
