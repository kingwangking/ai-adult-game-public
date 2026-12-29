class_name FRMEyeSightAura
extends Node2D
## A local-only rendering of Han's learned self-observation. It has no targets or gameplay state.

const PULSE_SPEED := 1.25

var _observing := false
var _pulse_time := 0.0

func _ready() -> void:
	visible = false
	set_process(false)

func is_observing() -> bool:
	return _observing

func set_observing(value: bool) -> void:
	_observing = value
	visible = value
	set_process(value)
	queue_redraw()

func _process(delta: float) -> void:
	_pulse_time += delta
	queue_redraw()

func _draw() -> void:
	if not _observing:
		return
	var pulse := 0.5 + 0.5 * sin(_pulse_time * TAU * PULSE_SPEED)
	var aura_center := Vector2(0.0, -17.0)
	var dantian_center := Vector2(0.0, -11.0)
	draw_circle(aura_center, 17.0 + pulse * 1.5, Color("dff1ff", 0.045 + pulse * 0.018))
	draw_set_transform(aura_center, 0.0, Vector2(0.78, 1.35))
	draw_arc(Vector2.ZERO, 18.5 + pulse * 1.6, 0.0, TAU, 48, Color("dff1ff", 0.38 + pulse * 0.1), 1.4, true)
	draw_arc(Vector2.ZERO, 12.5, 0.0, TAU, 40, Color("dff1ff", 0.2 + pulse * 0.08), 1.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_circle(dantian_center, 6.0, Color("e8f4ff", 0.09 + pulse * 0.055))
	draw_circle(dantian_center, 3.1, Color("f4fbff", 0.62 + pulse * 0.22))
	draw_circle(dantian_center, 1.25, Color("ffffff", 0.86))
