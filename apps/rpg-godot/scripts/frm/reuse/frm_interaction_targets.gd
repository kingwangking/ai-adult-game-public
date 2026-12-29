extends RefCounted
## Shared ordering and range rules for world interaction targets.

static func register(targets: Array[Dictionary], target_id: String, label: String,
		position: Vector2, color: Color, action: Callable) -> void:
	targets.append({"id": target_id, "label": label, "position": position, "color": color, "action": action})

static func find_by_id(targets: Array[Dictionary], target_id: String) -> Dictionary:
	for target: Dictionary in targets:
		if target.id == target_id:
			return target
	return {}

static func nearest(targets: Array[Dictionary], player: PlayerEntity, world: Node2D,
		interaction_range: float, is_ready: Callable, is_visible: Callable) -> Dictionary:
	var selected: Dictionary = {}
	var nearest_distance := interaction_range
	for target: Dictionary in targets:
		if not is_ready.call(str(target.id)):
			continue
		var distance: float = player.global_position.distance_to(world.to_global(target.position))
		if distance <= nearest_distance and is_visible.call(target, player):
			nearest_distance = distance
			selected = target
	return selected
