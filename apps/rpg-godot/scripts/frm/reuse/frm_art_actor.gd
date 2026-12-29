class_name FRMArtActor
extends AnimatedSprite2D
## A local authored actor for map/Stage Scene composition, not the player controller.
@export var binding: FRMArtFrames
@export var display_height := 48.0
@export var foot_pivot := Vector2.ZERO

static func input_error(input: FRMArtFrames, height: float, pivot: Vector2) -> String:
	if input == null: return "binding_missing"
	var error := input.validation_error()
	if not error.is_empty(): return error
	if not is_finite(height) or height <= 0: return "display_height_invalid"
	if not pivot.is_finite() or pivot.x < 0 or pivot.y < 0 or pivot.x > input.frame_size.x or pivot.y > input.frame_size.y:
		return "foot_pivot_invalid"
	return ""

func _ready() -> void:
	var error := input_error(binding, display_height, foot_pivot)
	if not error.is_empty():
		print("FRM_ART_ACTOR_FALLBACK field=%s hint=repair_binding_or_fit" % error)
		return
	var checked := binding.load_enabled_frames()
	if checked == null: return
	sprite_frames = checked
	offset = Vector2(binding.frame_size) * 0.5 - foot_pivot
	scale = Vector2.ONE * display_height / float(binding.frame_size.y)
	play(binding.default_animation)

func _exit_tree() -> void:
	stop()
	sprite_frames = null
