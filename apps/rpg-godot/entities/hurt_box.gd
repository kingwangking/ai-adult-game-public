@tool
## The HurtBox is an Area2D that can be used to detect collisions with HitBoxes and apply damage to the entities that own them.
class_name HurtBox
extends Area2D

@export var health_controller: HealthController ## The HealthController that handles this entity hp.

var _last_practice_combo_attacker_id := 0
var _last_practice_combo_chain_id := 0

func _init() -> void:
	monitorable = false
	monitoring = true
	collision_layer = 0
	z_index = -1

func _ready() -> void:
	area_entered.connect(_on_hitbox_entered)

func _on_hitbox_entered(hitbox: HitBox):
	if !hitbox or !health_controller:
		return
	var combo_context: Dictionary = hitbox.call("practice_combo_context") \
		if hitbox.has_method("practice_combo_context") else {}
	var matches_previous_combo_beat := not combo_context.is_empty() \
		and int(combo_context.get("beat", 0)) == 2 \
		and int(combo_context.get("attacker_id", 0)) == _last_practice_combo_attacker_id \
		and int(combo_context.get("chain_id", 0)) == _last_practice_combo_chain_id
	if matches_previous_combo_beat:
		# Only the same rusher's second authored sweep clears the recovery iframe
		# created by its first beat. Forced immortality remains controlled by Host.
		health_controller.clear_recovery_invulnerability()
	else:
		# Any unrelated hit breaks the one-chain allowance before damage is applied.
		_clear_practice_combo_hit()
	var attacker_name := hitbox.owner.name if hitbox.owner != null else hitbox.get_parent().name
	var hp_before := health_controller.hp
	health_controller.change_hp(hitbox.hp_change, attacker_name)
	var damage_applied := health_controller.hp < hp_before
	if damage_applied and int(combo_context.get("beat", 0)) == 1:
		_last_practice_combo_attacker_id = int(combo_context.get("attacker_id", 0))
		_last_practice_combo_chain_id = int(combo_context.get("chain_id", 0))
	elif int(combo_context.get("beat", 0)) == 2:
		# Consume the allowance on the second beat even if an independent forced
		# immunity prevented damage, so re-entry cannot retry that beat later.
		_clear_practice_combo_hit()
	if damage_applied and hitbox.has_method("mark_hit"):
		hitbox.call("mark_hit", owner)

func _clear_practice_combo_hit() -> void:
	_last_practice_combo_attacker_id = 0
	_last_practice_combo_chain_id = 0

func _on_entity_action_performed(action: String) -> void:
	process_mode = PROCESS_MODE_DISABLED if action == "jump" else PROCESS_MODE_INHERIT
