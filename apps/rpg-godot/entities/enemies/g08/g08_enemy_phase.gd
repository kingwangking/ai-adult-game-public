class_name G08EnemyPhase
extends StateEntity
## Thin StateMachine adapter. The enemy actor owns all targeting and combat rules.

@export var phase_id: StringName = &"idle"

func enter() -> void:
	super.enter()
	var enemy := entity as G08PracticeEnemy
	if enemy != null:
		enemy.on_phase_enter(phase_id)

func physics_update(delta: float) -> void:
	var enemy := entity as G08PracticeEnemy
	if enemy != null:
		enemy.tick_phase(phase_id, delta)
