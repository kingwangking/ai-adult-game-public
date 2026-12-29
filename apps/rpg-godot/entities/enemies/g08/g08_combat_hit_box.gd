class_name G08CombatHitBox
extends HitBox
## GAMEPLAY_ADAPTATION: typed source metadata for optional practice damage.

@export var attacker: Node2D
@export var technique_id: StringName = &"weapon"
@export var action_id: StringName = &""
@export var only_target: Node2D

var _hit_target_ids: Array[int] = []

func configure(
		source: Node2D,
		damage: int,
		source_id: StringName,
		target_filter: Node2D = null,
		action: StringName = &""
	) -> void:
	attacker = source
	hp_change = -absi(damage)
	technique_id = source_id
	action_id = action
	only_target = target_filter
	_hit_target_ids.clear()

func has_hit(target: Node) -> bool:
	return target != null and _hit_target_ids.has(target.get_instance_id())

func mark_hit(target: Node) -> void:
	if target != null and not has_hit(target):
		_hit_target_ids.append(target.get_instance_id())

func practice_combo_context() -> Dictionary:
	if technique_id != &"practice_sweep" or attacker == null \
		or not is_instance_valid(attacker) or not attacker.is_in_group("g08_practice_enemy"):
		return {}
	var chain_id := int(attacker.get("current_combo_chain_id"))
	var combo_beat := int(attacker.get("current_attack_combo_beat"))
	if chain_id <= 0 or combo_beat not in [1, 2]:
		return {}
	return {
		"attacker_id": attacker.get_instance_id(),
		"chain_id": chain_id,
		"beat": combo_beat,
	}
