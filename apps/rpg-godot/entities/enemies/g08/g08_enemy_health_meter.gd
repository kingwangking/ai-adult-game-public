class_name G08EnemyHealthMeter
extends Node2D
## Small world-space bar and number so damage is readable without new art assets.

@export var health_controller: HealthController
@export var width := 52.0
@export var height := 6.0
@export var show_full_health := false

var current_hp := 0
var maximum_hp := 1
var hp_text := ""

func _ready() -> void:
	refresh_from_controller()
	if health_controller != null:
		health_controller.hp_changed.connect(_on_hp_changed)

func refresh_from_controller() -> void:
	if health_controller == null:
		return
	maximum_hp = maxi(health_controller.max_hp, 1)
	current_hp = clampi(health_controller.hp, 0, maximum_hp)
	_update_text()
	queue_redraw()

func _on_hp_changed(value: int) -> void:
	current_hp = clampi(value, 0, maximum_hp)
	_update_text()
	queue_redraw()

func _update_text() -> void:
	hp_text = "HP %d/%d" % [current_hp, maximum_hp]

func _draw() -> void:
	if current_hp >= maximum_hp and not show_full_health:
		return
	var fraction := clampf(float(current_hp) / float(maximum_hp), 0.0, 1.0)
	var bar := Rect2(Vector2(-width * 0.5, -height), Vector2(width, height))
	draw_rect(bar, Color(0.08, 0.07, 0.08, 0.92), true)
	var fill_color := Color(0.78, 0.16, 0.12, 1.0).lerp(Color(0.24, 0.86, 0.35, 1.0), fraction)
	draw_rect(Rect2(bar.position, Vector2(width * fraction, height)), fill_color, true)
	draw_rect(bar, Color(0.9, 0.9, 0.9, 0.9), false, 1.0)
	var font := ThemeDB.fallback_font
	if font != null:
		draw_string(font, Vector2(-width * 0.5, -height - 2.0), hp_text,
			HORIZONTAL_ALIGNMENT_CENTER, width, 9, Color.WHITE)
