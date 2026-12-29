class_name G08PracticeProjectile
extends Area2D
## Optional non-canonical practice projectile. Damage still flows through HurtBox.
## GAMEPLAY_ADAPTATION: fallback speed/range mirror local practice values; tuning overrides them.

@export var damage_hit_box: G08CombatHitBox
@export var detector_shape: CollisionShape2D

var attacker: Node2D
var travel_direction := Vector2.RIGHT
var travel_speed := 184.0
var maximum_distance := 188.0
var distance_travelled := 0.0

func _ready() -> void:
	add_to_group("g08_practice_projectile")
	collision_layer = 0
	collision_mask = 5
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)

func configure(source: Node2D, direction: Vector2, damage: int, speed: float, max_distance: float) -> bool:
	if source == null or not is_instance_valid(source) or direction.length_squared() <= 0.000001:
		return false
	if damage_hit_box == null or damage <= 0 or speed <= 0.0 or max_distance <= 0.0:
		return false
	attacker = source
	travel_direction = direction.normalized()
	travel_speed = speed
	maximum_distance = max_distance
	damage_hit_box.configure(source, damage, &"practice_projectile")
	damage_hit_box.set_deferred("monitorable", true)
	return true

func _physics_process(delta: float) -> void:
	if attacker == null or not is_instance_valid(attacker):
		queue_free()
		return
	var step := minf(travel_speed * delta, maximum_distance - distance_travelled)
	if step <= 0.0:
		queue_free()
		return
	global_position += travel_direction * step
	distance_travelled += step
	if distance_travelled >= maximum_distance:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body == attacker:
		return
	# Walls, scenery, and any other combatant stop the training shot.
	queue_free()
