class_name G08CombatHurtBox
extends HurtBox
## Routes practice damage through the existing HealthController while rejecting
## self-hits, friendly fire, stale attackers and non-damage hitboxes.

signal damage_received(source: Node2D, amount: int, technique_id: StringName, action_id: StringName)

func _on_hitbox_entered(hitbox: HitBox) -> void:
	if hitbox == null or health_controller == null:
		return
	var source := _resolve_attacker(hitbox)
	if source == null or not is_instance_valid(source) or source == owner:
		return
	if source.is_in_group("g08_practice_enemy") and owner.is_in_group("g08_practice_enemy"):
		return
	if source.is_in_group("player") and owner.is_in_group("player"):
		return
	var practice_hit_box := hitbox as G08CombatHitBox
	if practice_hit_box != null:
		var filtered_target := practice_hit_box.only_target
		if filtered_target != null and (not is_instance_valid(filtered_target) or filtered_target != owner):
			return
		if practice_hit_box.has_hit(owner):
			return
	if hitbox.hp_change >= 0:
		return
	var technique_id: StringName = &"weapon"
	var action_id: StringName = &""
	if practice_hit_box != null:
		technique_id = practice_hit_box.technique_id
		action_id = practice_hit_box.action_id
	var hp_before := health_controller.hp
	health_controller.change_hp(hitbox.hp_change, source.name)
	var applied_damage := hp_before - health_controller.hp
	if applied_damage <= 0:
		return
	if practice_hit_box != null:
		practice_hit_box.mark_hit(owner)
	damage_received.emit(source, applied_damage, technique_id, action_id)

func _resolve_attacker(hitbox: HitBox) -> Node2D:
	if hitbox is G08CombatHitBox and is_instance_valid(hitbox.attacker):
		return hitbox.attacker
	var cursor: Node = hitbox.owner if hitbox.owner != null else hitbox.get_parent()
	while cursor != null:
		if cursor is CharacterEntity:
			return cursor as Node2D
		cursor = cursor.get_parent()
	return null
