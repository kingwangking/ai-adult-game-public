class_name G08PracticeLoadoutAdapter
extends Node
## Session-scoped GAMEPLAY_ADAPTATION practice choices. The Host snapshot gates
## timepoint and abilities. The stable selected ID is projected for Integrator
## persistence; only non-Canon IDs are saved, never the active tuning snapshot.

const IMPACT_DRILL: StringName = &"impact_drill"
const FIREBALL_BREATH: StringName = &"fireball_breath"
const STEP_CONDITIONING: StringName = &"step_conditioning"
const FIREBALL_CHAPTER_GATE := 74

var active_loadout_id: StringName = &""
var selected_profile_id: StringName = &""
var _player: PlayerEntity
var _combat: G08CultivationCombatAdapter
var _context: G08PracticeLoadoutContext
var _base_tuning: G08CultivationTuning
var _active := false

func bind_session(
		player: PlayerEntity,
		combat_adapter: G08CultivationCombatAdapter,
		host_context: G08PracticeLoadoutContext
	) -> G08PracticeLoadoutResult:
	if _player != null or _combat != null:
		return _result(false, &"already_bound")
	if player == null or not is_instance_valid(player) or not player.is_inside_tree():
		return _result(false, &"invalid_player")
	if combat_adapter == null or not is_instance_valid(combat_adapter):
		return _result(false, &"invalid_combat_adapter")
	if combat_adapter.player != player or combat_adapter.tuning == null:
		return _result(false, &"combat_player_mismatch")
	if host_context == null or not host_context.is_valid():
		return _result(false, &"invalid_host_context")
	if combat_adapter.cultivation_layer != host_context.cultivation_layer:
		return _result(false, &"host_snapshot_mismatch")
	for technique_id in host_context.unlocked_techniques:
		if not combat_adapter.unlocked_techniques.has(technique_id):
			return _result(false, &"host_snapshot_mismatch", {"technique": technique_id})
	for technique_id in combat_adapter.unlocked_techniques:
		if not host_context.unlocked_techniques.has(technique_id):
			return _result(false, &"host_snapshot_mismatch", {"technique": technique_id})
	_player = player
	_combat = combat_adapter
	_context = host_context
	_base_tuning = combat_adapter.tuning
	return _result(true, &"session_bound", {
		"source_timepoint_id": host_context.source_timepoint_id,
		"runtime_chapter_index": host_context.runtime_chapter_index,
		"adaptation_class": &"GAMEPLAY_ADAPTATION",
	})

func can_apply(loadout_id: StringName) -> G08PracticeLoadoutResult:
	return _evaluate(loadout_id, true)

## Validate a paid preference without charging or changing temporary tuning.
func can_restore(loadout_id: StringName) -> G08PracticeLoadoutResult:
	return _evaluate(loadout_id, false)

func apply_loadout(loadout_id: StringName) -> G08PracticeLoadoutResult:
	var validation := _evaluate(loadout_id, true)
	if not validation.ok:
		return validation
	return _commit_profile(loadout_id, validation.details, true, &"loadout_applied")

## Reapply a whitelisted, persisted preference after normal Host/save restore.
## This deliberately does not charge the selection cost a second time.
func restore_profile(
		profile_id: StringName,
		player: PlayerEntity,
		combat_adapter: G08CultivationCombatAdapter,
		host_context: G08PracticeLoadoutContext
	) -> G08PracticeLoadoutResult:
	if profile_id.is_empty():
		return _result(false, &"empty_profile")
	if _player == null:
		var bound := bind_session(player, combat_adapter, host_context)
		if not bound.ok:
			return bound
	elif _player != player or _combat != combat_adapter:
		return _result(false, &"session_target_mismatch")
	var validation := _evaluate(profile_id, false)
	if not validation.ok:
		return validation
	return _commit_profile(profile_id, validation.details, false, &"profile_restored")

## Integrator copies this stable ID into the approved non-Canon save projection.
func get_persistence_projection() -> StringName:
	return selected_profile_id

## Explicit user reset: clears the profile and removes its temporary combat tuning.
func clear_loadout() -> G08PracticeLoadoutResult:
	if not _active and selected_profile_id.is_empty():
		return _result(false, &"no_active_loadout")
	var cleared_id := selected_profile_id if not selected_profile_id.is_empty() else active_loadout_id
	_restore_tuning()
	active_loadout_id = &""
	selected_profile_id = &""
	_active = false
	return _result(true, &"loadout_cleared", {"cleared_loadout_id": cleared_id})

## End combat session and restore shared source tuning, retaining the stable
## preference value so Integrator can include it in a save projection.
func end_session() -> G08PracticeLoadoutResult:
	_restore_tuning()
	active_loadout_id = &""
	_active = false
	_player = null
	_combat = null
	_context = null
	_base_tuning = null
	return _result(true, &"session_ended", {"practice_loadout_id": selected_profile_id})

func _commit_profile(
		profile_id: StringName,
		details: Dictionary,
		charge_selection_cost: bool,
		result_code: StringName
	) -> G08PracticeLoadoutResult:
	var candidate := _base_tuning.duplicate(true) as G08CultivationTuning
	if candidate == null:
		return _result(false, &"invalid_tuning", {"loadout_id": profile_id})
	match profile_id:
		IMPACT_DRILL:
			candidate.practice_strike_damage += 2
		FIREBALL_BREATH:
			candidate.fireball_mana_cost -= 2.0
		STEP_CONDITIONING:
			candidate.step_stamina_cost -= 2.0
			candidate.step_cooldown_seconds += 0.15
	if not candidate.is_valid():
		return _result(false, &"invalid_resulting_tuning", {"loadout_id": profile_id})
	var stamina_cost := float(details.get("stamina_cost", 0.0)) if charge_selection_cost else 0.0
	var mana_cost := float(details.get("mana_cost", 0.0)) if charge_selection_cost else 0.0
	# Charge only after every gate and stat bound succeeds; rejected choices are
	# atomic and never leave resources negative or partially changed.
	_player.stamina = clampf(_player.stamina - stamina_cost, 0.0, _player.max_stamina)
	_player.mana = clampf(_player.mana - mana_cost, 0.0, _player.max_mana)
	_combat.tuning = candidate
	active_loadout_id = profile_id
	selected_profile_id = profile_id
	_active = true
	var committed_details := details.duplicate(true)
	committed_details["practice_strike_damage_after"] = candidate.practice_strike_damage
	committed_details["fireball_mana_cost_after"] = candidate.fireball_mana_cost
	committed_details["step_stamina_cost_after"] = candidate.step_stamina_cost
	committed_details["resource_delta"] = {"mana": -mana_cost, "stamina": -stamina_cost}
	committed_details["practice_loadout_id"] = selected_profile_id
	return _result(true, result_code, committed_details)

func _evaluate(loadout_id: StringName, check_selection_cost: bool) -> G08PracticeLoadoutResult:
	if _player == null or not is_instance_valid(_player) or _combat == null or not is_instance_valid(_combat):
		return _result(false, &"not_bound")
	if _active:
		return _result(false, &"loadout_already_active", {"active_loadout_id": active_loadout_id})
	if _context == null or not _context.is_valid():
		return _result(false, &"invalid_host_context")
	if not _resources_are_valid():
		return _result(false, &"invalid_player_resources")
	var details: Dictionary = {"loadout_id": loadout_id, "adaptation_class": &"GAMEPLAY_ADAPTATION"}
	match loadout_id:
		IMPACT_DRILL:
			details["stamina_cost"] = 6.0
			details["practice_strike_damage_before"] = _base_tuning.practice_strike_damage
			details["practice_strike_damage_after"] = _base_tuning.practice_strike_damage + 2
			if _base_tuning.practice_strike_damage + 2 > 16:
				return _result(false, &"stat_limit", details)
			if check_selection_cost and _player.stamina < 6.0:
				return _result(false, &"insufficient_stamina", details)
		FIREBALL_BREATH:
			if _context.runtime_chapter_index < FIREBALL_CHAPTER_GATE or _context.cultivation_layer < 8:
				return _result(false, &"timepoint_locked", {"loadout_id": loadout_id})
			if not _context.host_allows(G08CultivationCombatAdapter.FIREBALL) \
					or not _combat.unlocked_techniques.has(G08CultivationCombatAdapter.FIREBALL):
				return _result(false, &"ability_locked", {"loadout_id": loadout_id,
					"required_technique": G08CultivationCombatAdapter.FIREBALL})
			details["mana_cost"] = 4.0
			details["fireball_mana_cost_before"] = _base_tuning.fireball_mana_cost
			details["fireball_mana_cost_after"] = _base_tuning.fireball_mana_cost - 2.0
			if _base_tuning.fireball_mana_cost - 2.0 < 0.1:
				return _result(false, &"stat_limit", details)
			if check_selection_cost and _player.mana < 4.0:
				return _result(false, &"insufficient_mana", details)
		STEP_CONDITIONING:
			if _context.runtime_chapter_index < FIREBALL_CHAPTER_GATE or _context.cultivation_layer < 8:
				return _result(false, &"timepoint_locked", {"loadout_id": loadout_id})
			if not _context.host_allows(G08CultivationCombatAdapter.WIND_ART) \
					or not _context.host_allows(G08CultivationCombatAdapter.RO_YAN_STEP) \
					or not _combat.unlocked_techniques.has(G08CultivationCombatAdapter.WIND_ART) \
					or not _combat.unlocked_techniques.has(G08CultivationCombatAdapter.RO_YAN_STEP):
				return _result(false, &"ability_locked", {"loadout_id": loadout_id,
					"required_techniques": [G08CultivationCombatAdapter.WIND_ART,
						G08CultivationCombatAdapter.RO_YAN_STEP]})
			details["stamina_cost"] = 5.0
			details["step_stamina_cost_before"] = _base_tuning.step_stamina_cost
			details["step_stamina_cost_after"] = _base_tuning.step_stamina_cost - 2.0
			if _base_tuning.step_stamina_cost - 2.0 < 0.1:
				return _result(false, &"stat_limit", details)
			if check_selection_cost and _player.stamina < 5.0:
				return _result(false, &"insufficient_stamina", details)
		_:
			return _result(false, &"unknown_loadout", {"loadout_id": loadout_id})
	return _result(true, &"available", details)

func _resources_are_valid() -> bool:
	return is_finite(_player.mana) and is_finite(_player.max_mana) \
		and is_finite(_player.stamina) and is_finite(_player.max_stamina) \
		and _player.max_mana > 0.0 and _player.max_stamina > 0.0 \
		and _player.mana >= 0.0 and _player.mana <= _player.max_mana \
		and _player.stamina >= 0.0 and _player.stamina <= _player.max_stamina

func _restore_tuning() -> void:
	if _combat != null and is_instance_valid(_combat) and _base_tuning != null:
		_combat.tuning = _base_tuning

func _result(is_ok: bool, result_code: StringName, details: Dictionary = {}) -> G08PracticeLoadoutResult:
	var result_loadout_id := StringName(details.get("loadout_id", details.get("practice_loadout_id", active_loadout_id)))
	return G08PracticeLoadoutResult.create(is_ok, result_code, result_loadout_id, details)

func _exit_tree() -> void:
	end_session()
