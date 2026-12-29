extends Node

const PLAYER_SCENE := preload("res://entities/player/player.tscn")
const COMBAT_ADAPTER_SCENE := preload("res://entities/enemies/g08/g08_cultivation_combat_adapter.tscn")
const ENEMY_SCENE := preload("res://entities/enemies/g08/g08_practice_rusher.tscn")

var _passed := 0
var _failed := 0

func _ready() -> void:
	await _run()
	print("G08_PRACTICE_LOADOUT_RESULT passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)

func _run() -> void:
	var player := PLAYER_SCENE.instantiate() as PlayerEntity
	add_child(player)
	await get_tree().process_frame
	await get_tree().physics_frame
	player.global_position = Vector2.ZERO
	player.facing = Vector2.RIGHT
	player.mana = 100.0
	player.max_mana = 100.0
	player.stamina = 100.0
	player.max_stamina = 100.0
	var combat := await _make_combat(player, 0, [])
	var base_tuning := combat.tuning
	var initial_inventory_count := player.inventory.items.size()
	var initial_weapon: DataWeapon = player.weapon
	var initial_experience: int = int(player.get_data().experience)
	var early_context := _context(&"CH0006", 6, 0, [])
	var loadouts := G08PracticeLoadoutAdapter.new()
	add_child(loadouts)
	_check("session binds a Host snapshot for an in-cap runtime timepoint",
		loadouts.bind_session(player, combat, early_context).ok)
	var impact := loadouts.apply_loadout(G08PracticeLoadoutAdapter.IMPACT_DRILL)
	_check("impact drill costs bounded stamina and changes the real practice strike tuning",
		impact.ok and impact.code == &"loadout_applied" and player.stamina == 94.0
		and combat.tuning.practice_strike_damage == base_tuning.practice_strike_damage + 2
		and combat.tuning != base_tuning
		and impact.loadout_id == G08PracticeLoadoutAdapter.IMPACT_DRILL)
	_check("temporary drill grants no weapon, inventory item, XP, or technique",
		player.weapon == initial_weapon and player.inventory.items.size() == initial_inventory_count
		and player.get_data().experience == initial_experience
		and combat.unlocked_techniques.is_empty())
	_check("loadout choices cannot stack",
		loadouts.apply_loadout(G08PracticeLoadoutAdapter.IMPACT_DRILL).code == &"loadout_already_active")
	var clear := loadouts.clear_loadout()
	_check("clearing restores the exact shared tuning resource without refunding spent practice stamina",
		clear.ok and combat.tuning == base_tuning and player.stamina == 94.0
		and loadouts.get_persistence_projection().is_empty())
	loadouts.end_session()

	player.stamina = 5.0
	var underflow_context := _context(&"CH0006", 6, 0, [])
	_check("underflow setup binds", loadouts.bind_session(player, combat, underflow_context).ok)
	var underflow := loadouts.apply_loadout(G08PracticeLoadoutAdapter.IMPACT_DRILL)
	_check("insufficient stamina rejects atomically without negative resources or stat changes",
		not underflow.ok and underflow.code == &"insufficient_stamina"
		and player.stamina == 5.0 and player.mana == 100.0 and combat.tuning == base_tuning)
	player.stamina = -1.0
	var invalid_resource := loadouts.can_apply(G08PracticeLoadoutAdapter.IMPACT_DRILL)
	_check("invalid negative player resource is rejected instead of clamped into a false success",
		not invalid_resource.ok and invalid_resource.code == &"invalid_player_resources"
		and player.stamina == -1.0 and combat.tuning == base_tuning)
	player.stamina = 100.0
	loadouts.end_session()

	var future_context := _context(&"future", 100, 8, [G08CultivationCombatAdapter.FIREBALL])
	_check("source/runtime context past CH0099 is rejected at session binding",
		not loadouts.bind_session(player, combat, future_context).ok
		and loadouts.active_loadout_id.is_empty())
	var premature_unlock_context := _context(&"CH0006", 6, 8,
		[G08CultivationCombatAdapter.FIREBALL])
	_check("contradictory early-chapter technique snapshots are rejected as source-timepoint invalid",
		not premature_unlock_context.is_valid())
	var unknown_technique_context := _context(&"CH0090", 90, 8, [&"future_spell"])
	_check("unregistered and future technique IDs are rejected by the context DTO",
		not unknown_technique_context.is_valid())
	var locked_combat := await _make_combat(player, 8, [])
	var locked_context := _context(&"CH0076", 76, 8, [])
	_check("valid layer-eight session without Host ability is accepted",
		loadouts.bind_session(player, locked_combat, locked_context).ok)
	var locked_fireball := loadouts.apply_loadout(G08PracticeLoadoutAdapter.FIREBALL_BREATH)
	_check("fireball efficiency rejects a timepoint-locked technique without granting it or charging mana",
		not locked_fireball.ok and locked_fireball.code == &"ability_locked"
		and player.mana == 100.0 and locked_combat.unlocked_techniques.is_empty()
		and is_equal_approx(locked_combat.tuning.fireball_mana_cost, 8.0))
	loadouts.end_session()

	var unlocked: Array[StringName] = [G08CultivationCombatAdapter.WIND_ART,
		G08CultivationCombatAdapter.RO_YAN_STEP, G08CultivationCombatAdapter.FIREBALL]
	var unlocked_combat := await _make_combat(player, 8, unlocked)
	var unlocked_context := _context(&"CH0076", 76, 8, unlocked)
	_check("post-training Host snapshot binds", loadouts.bind_session(player, unlocked_combat, unlocked_context).ok)
	player.mana = 3.0
	var mana_underflow := loadouts.can_apply(G08PracticeLoadoutAdapter.FIREBALL_BREATH)
	_check("fireball training cost underflow is rejected without consuming mana or changing tuning",
		not mana_underflow.ok and mana_underflow.code == &"insufficient_mana"
		and player.mana == 3.0 and is_equal_approx(unlocked_combat.tuning.fireball_mana_cost, 8.0))
	player.mana = 100.0
	var breath := loadouts.apply_loadout(G08PracticeLoadoutAdapter.FIREBALL_BREATH)
	_check("unlocked fireball breathing changes the actual combat cost and spends only its checked fee",
		breath.ok and breath.details.fireball_mana_cost_before == 8.0
		and breath.details.fireball_mana_cost_after == 6.0
		and is_equal_approx(unlocked_combat.tuning.fireball_mana_cost, 6.0)
		and player.mana == 96.0)
	var enemy := ENEMY_SCENE.instantiate() as G08PracticeEnemy
	add_child(enemy)
	await get_tree().process_frame
	await get_tree().physics_frame
	enemy.combat_brain.disabled = true
	enemy.global_position = Vector2(34.0, 0.0)
	var cast := unlocked_combat.handle_technique_action(G08CultivationCombatAdapter.FIREBALL)
	_check("unlocked trained fireball executes the existing W3 practice adapter at reduced mana cost",
		cast.ok and cast.code == "fireball_cast" and is_equal_approx(player.mana, 90.0))
	loadouts.end_session()
	_check("ending the practice session restores tuning but retains the stable non-Canon selection ID",
		unlocked_combat.tuning.fireball_mana_cost == 8.0 and loadouts.active_loadout_id.is_empty()
		and loadouts.get_persistence_projection() == G08PracticeLoadoutAdapter.FIREBALL_BREATH)
	var restored_combat := await _make_combat(player, 8, unlocked)
	var mana_before_profile_restore := player.mana
	var restored := loadouts.restore_profile(G08PracticeLoadoutAdapter.FIREBALL_BREATH,
		player, restored_combat, unlocked_context)
	_check("saved profile restores after an adapter rebuild without charging its selection cost",
		restored.ok and restored.code == &"profile_restored"
		and player.mana == mana_before_profile_restore
		and is_equal_approx(restored_combat.tuning.fireball_mana_cost, 6.0)
		and loadouts.get_persistence_projection() == G08PracticeLoadoutAdapter.FIREBALL_BREATH)
	loadouts.end_session()
	_check("profile restore session end restores source tuning and retains the ID projection",
		restored_combat.tuning.fireball_mana_cost == 8.0
		and loadouts.get_persistence_projection() == G08PracticeLoadoutAdapter.FIREBALL_BREATH)

	var step_combat := await _make_combat(player, 8, unlocked)
	var step_context := _context(&"CH0076", 76, 8, unlocked)
	_check("step-conditioning session binds", loadouts.bind_session(player, step_combat, step_context).ok)
	var step := loadouts.apply_loadout(G08PracticeLoadoutAdapter.STEP_CONDITIONING)
	_check("step conditioning changes real stamina cost and preserves a longer cooldown tradeoff",
		step.ok and step_combat.tuning.step_stamina_cost == 8.0
		and step_combat.tuning.step_cooldown_seconds > 0.8 and player.stamina == 95.0)
	loadouts.end_session()
	_check("session end restores the original step tuning", step_combat.tuning.step_stamina_cost == 10.0
		and is_equal_approx(step_combat.tuning.step_cooldown_seconds, 0.8))
	for child in get_children():
		child.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame

func _make_combat(player: PlayerEntity, host_layer: int, techniques: Array[StringName]) -> G08CultivationCombatAdapter:
	var combat := COMBAT_ADAPTER_SCENE.instantiate() as G08CultivationCombatAdapter
	add_child(combat)
	await get_tree().process_frame
	var setup := combat.configure(player, host_layer, techniques)
	if not setup.ok:
		push_error("combat setup failed: " + str(setup.code))
	return combat

func _context(source_id: StringName, chapter_index: int, layer: int,
		techniques: Array[StringName]) -> G08PracticeLoadoutContext:
	return G08PracticeLoadoutContext.new().configure(source_id, chapter_index, layer, techniques)

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("PASS: " + label)
	else:
		_failed += 1
		push_error("FAIL: " + label)
