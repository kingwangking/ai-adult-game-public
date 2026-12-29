extends Node
## Focused visual-state test for the optional practice opponent defeat cue.

const RUSHER_SCENE := preload("res://entities/enemies/g08/g08_practice_rusher.tscn")

var _passed := 0
var _failed := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")


func _run() -> void:
	var enemy := RUSHER_SCENE.instantiate() as G08PracticeEnemy
	enemy.combat_brain.disabled = true
	add_child(enemy)
	await _wait_frames(3)
	var initial_scale := enemy.scale
	var initial_rotation := enemy.rotation
	var initial_modulate := enemy.modulate
	var down_requests: Array[Dictionary] = []
	enemy.practice_opponent_down.connect(func(request: Dictionary):
		down_requests.append(request.duplicate(true)))

	enemy.health_controller.immortal = false
	enemy.health_controller.hp = 0
	await get_tree().process_frame
	var first_presentation := get_node_or_null("G08PracticeDefeatPresentation") as Node2D
	var first_sprite := first_presentation.get_node_or_null("DefeatedSprite") as AnimatedSprite2D \
		if first_presentation != null else null
	var first_badge := first_sprite.get_node_or_null("RoleBadge") as Node2D \
		if first_sprite != null else null
	var first_ring := first_presentation.get_node_or_null("DownRing") as Line2D \
		if first_presentation != null else null
	_check("zero HP keeps the same non-canonical down request and disables the real opponent",
		enemy.defeated and not enemy.visible and down_requests.size() == 1
		and not bool(down_requests[0].get("canonical_effect", true))
		and not bool(down_requests[0].get("progression_request", true))
		and not bool(down_requests[0].get("reward_request", true)))
	_check("down presentation copies the current sprite and expands a lightweight ground ring",
		first_presentation != null and first_presentation.visible
		and first_sprite != null and first_sprite.visible and not first_sprite.is_playing()
		and first_badge != null and first_badge.visible
		and first_ring != null and first_ring.points.size() == 17)
	await get_tree().create_timer(0.12).timeout
	_check("copied opponent compresses and begins fading instead of vanishing at once",
		is_instance_valid(first_presentation)
		and first_presentation.scale.y < 0.9
		and first_ring != null and first_ring.scale.x > 1.0
		and first_presentation.modulate.a < 1.0
		and first_presentation.modulate.a > 0.0)

	enemy.reset_for_retry()
	await get_tree().process_frame
	_check("explicit retry clears the transient cue and restores the enemy's original visual transform",
		get_node_or_null("G08PracticeDefeatPresentation") == null
		and not enemy.defeated and enemy.visible
		and enemy.health_controller.hp == enemy.health_controller.max_hp
		and enemy.scale == initial_scale and is_equal_approx(enemy.rotation, initial_rotation)
		and enemy.modulate == initial_modulate)

	enemy.health_controller.hp = 0
	await get_tree().process_frame
	await get_tree().create_timer(0.62).timeout
	var requests_preserve_boundaries := down_requests.size() == 2
	for request: Dictionary in down_requests:
		requests_preserve_boundaries = requests_preserve_boundaries \
			and not bool(request.get("canonical_effect", true)) \
			and not bool(request.get("progression_request", true)) \
			and not bool(request.get("reward_request", true))
	_check("defeat cue cleans itself up after its short fade without restoring the defeated actor",
		get_node_or_null("G08PracticeDefeatPresentation") == null
		and enemy.defeated and not enemy.visible and requests_preserve_boundaries)

	print("G08_PRACTICE_DEFEAT_PRESENTATION_RESULT passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)


func _wait_frames(count: int) -> void:
	for _index in count:
		await get_tree().process_frame


func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("G08_PRACTICE_DEFEAT_PRESENTATION_PASS " + label)
	else:
		_failed += 1
		push_error("G08_PRACTICE_DEFEAT_PRESENTATION_FAIL " + label)
