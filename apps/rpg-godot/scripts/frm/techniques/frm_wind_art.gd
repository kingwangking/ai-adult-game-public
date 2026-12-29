class_name FRMWindArt
extends RefCounted
## Standalone runtime probe for 御风诀 and 罗烟步.
##
## The caller supplies resource snapshots and tuning values, then applies the
## returned resource_delta and movement proposal through the authoritative
## player / Host systems. This object owns only transient technique timers; it
## is not attached to PlayerEntity and is not part of SaveFileManager.
##
## Source bounds: 御风诀 is a self-only sustained movement aid paid for by
## ongoing mana, while 罗烟步 is a short step paid for with substantial stamina.
## All numeric balance values are caller supplied because the source gives no
## numeric costs, range, speed multiplier, or cooldown. This probe does not
## implement combat, 火弹术, talismans, or object control.
## Related CH0075 limits for later spell work: 火弹术 is used at close contact
## as a held flame, while ordinary paper/pigment and ordinary items are not
## valid substitutes for cultivation talismans and object-control targets.
## This API therefore has no generic item-casting entry point.

const EPSILON := 0.000001
const NORMAL_SPEED_MULTIPLIER := 1.0

var wind_art_active: bool = false
var wind_art_cooldown_remaining: float = 0.0
var step_cooldown_remaining: float = 0.0

var _wind_mana_per_second: float = 0.0
var _wind_speed_multiplier: float = NORMAL_SPEED_MULTIPLIER
var _wind_cooldown_on_end: float = 0.0


## Starts self-only 御风诀. No mana is charged up front; advance() charges
## mana continuously while the effect is active.
func start_wind_art(
	cultivation_layer: int,
	current_mana: float,
	mana_per_second: float,
	speed_multiplier: float,
	cooldown_seconds: float = 0.0
) -> Dictionary:
	if cultivation_layer < 8:
		return _response(false, "layer_locked", {"required_layer": 8})
	if not _is_nonnegative_finite(current_mana) \
		or not _is_nonnegative_finite(mana_per_second) \
		or not _is_nonnegative_finite(cooldown_seconds) \
		or not is_finite(speed_multiplier):
		return _response(false, "invalid_input")
	if wind_art_active:
		return _response(false, "already_active", {"active": true})
	if wind_art_cooldown_remaining > EPSILON:
		return _response(false, "cooldown", {"cooldown_remaining": wind_art_cooldown_remaining})
	if current_mana <= EPSILON:
		return _response(false, "insufficient_mana")
	if mana_per_second <= EPSILON or speed_multiplier <= NORMAL_SPEED_MULTIPLIER:
		return _response(false, "invalid_tuning")

	wind_art_active = true
	_wind_mana_per_second = mana_per_second
	_wind_speed_multiplier = speed_multiplier
	_wind_cooldown_on_end = cooldown_seconds
	return _response(true, "started", {
		"active": true,
		"speed_multiplier": _wind_speed_multiplier,
		"mana_per_second": _wind_mana_per_second,
	})


## Stops 御风诀 and starts its configured cooldown. Resource consumption is
## reported only by advance(), so the Host remains responsible for mana.
func stop_wind_art() -> Dictionary:
	if not wind_art_active:
		return _response(false, "not_active", {"active": false})
	wind_art_active = false
	wind_art_cooldown_remaining = _wind_cooldown_on_end
	_wind_mana_per_second = 0.0
	_wind_speed_multiplier = NORMAL_SPEED_MULTIPLIER
	return _response(true, "stopped", {
		"active": false,
		"cooldown_remaining": wind_art_cooldown_remaining,
	})


## Advances technique time. The returned negative mana delta is the exact
## amount the caller should apply to its authoritative resource owner.
## Exhaustion ends 御风诀 at the exact point where the supplied mana reaches 0.
func advance(delta_seconds: float, current_mana: float) -> Dictionary:
	if not _is_nonnegative_finite(delta_seconds) or not _is_nonnegative_finite(current_mana):
		return _response(false, "invalid_input", {
			"active": wind_art_active,
			"speed_multiplier": get_speed_multiplier(),
		})

	var wind_cooldown_at_start := wind_art_cooldown_remaining
	var step_cooldown_at_start := step_cooldown_remaining
	var mana_spent := 0.0
	var active_seconds := 0.0
	var ended := false
	var end_reason := "inactive"
	var wind_was_active := wind_art_active
	var next_wind_cooldown := maxf(0.0, wind_cooldown_at_start - delta_seconds)
	step_cooldown_remaining = maxf(0.0, step_cooldown_at_start - delta_seconds)

	if wind_art_active:
		if current_mana <= EPSILON:
			ended = true
			end_reason = "resource_exhausted"
		else:
			var requested_drain := _wind_mana_per_second * delta_seconds
			mana_spent = minf(current_mana, requested_drain)
			active_seconds = mana_spent / _wind_mana_per_second
			if current_mana - mana_spent <= EPSILON:
				ended = true
				end_reason = "resource_exhausted"
			else:
				end_reason = "active"

		if ended:
			wind_art_active = false
			_wind_mana_per_second = 0.0
			_wind_speed_multiplier = NORMAL_SPEED_MULTIPLIER
			var time_after_exhaustion := maxf(0.0, delta_seconds - active_seconds)
			next_wind_cooldown = maxf(0.0, _wind_cooldown_on_end - time_after_exhaustion)
			wind_art_cooldown_remaining = next_wind_cooldown
		else:
			wind_art_cooldown_remaining = next_wind_cooldown
	else:
		wind_art_cooldown_remaining = next_wind_cooldown

	return _response(true, "advanced", {
		"active": wind_art_active,
		"was_active": wind_was_active,
		"effect_ended": ended,
		"end_reason": end_reason,
		"active_seconds": active_seconds,
		"speed_multiplier": get_speed_multiplier(),
		"wind_cooldown_remaining": wind_art_cooldown_remaining,
		"step_cooldown_remaining": step_cooldown_remaining,
	}, {"mana": -mana_spent})


## Proposes a short 罗烟步 destination after the caller has resolved available
## movement distance/collisions. It never moves a CharacterBody2D itself.
func try_ro_yan_step(
	cultivation_layer: int,
	origin: Vector2,
	direction: Vector2,
	requested_distance: float,
	maximum_distance: float,
	current_stamina: float,
	stamina_cost: float,
	cooldown_seconds: float
) -> Dictionary:
	if cultivation_layer < 8:
		return _response(false, "layer_locked", {"required_layer": 8})
	if not _is_finite_vector(origin) or not _is_finite_vector(direction) \
		or not _is_nonnegative_finite(requested_distance) \
		or not _is_nonnegative_finite(maximum_distance) \
		or not _is_nonnegative_finite(current_stamina) \
		or not _is_nonnegative_finite(stamina_cost) \
		or not _is_nonnegative_finite(cooldown_seconds):
		return _response(false, "invalid_input")
	if step_cooldown_remaining > EPSILON:
		return _response(false, "cooldown", {"cooldown_remaining": step_cooldown_remaining})
	if direction.length_squared() <= EPSILON or requested_distance <= EPSILON or maximum_distance <= EPSILON:
		return _response(false, "invalid_step")
	if stamina_cost <= EPSILON:
		return _response(false, "invalid_tuning")
	if requested_distance > maximum_distance + EPSILON:
		return _response(false, "out_of_range", {"maximum_distance": maximum_distance})
	if current_stamina + EPSILON < stamina_cost:
		return _response(false, "insufficient_stamina", {"stamina_required": stamina_cost})

	step_cooldown_remaining = cooldown_seconds
	var combined_with_wind := wind_art_active
	var facing_direction := direction.normalized()
	var destination := origin + facing_direction * requested_distance
	return _response(true, "step_started", {
		"destination": destination,
		"distance": requested_distance,
		"combined_with_wind_art": combined_with_wind,
		"speed_multiplier": get_speed_multiplier(),
		"cooldown_remaining": step_cooldown_remaining,
	}, {"stamina": -stamina_cost})


func get_speed_multiplier() -> float:
	return _wind_speed_multiplier if wind_art_active else NORMAL_SPEED_MULTIPLIER


## Clears only ephemeral technique timing (for scene teardown/test setup).
func reset_runtime() -> void:
	wind_art_active = false
	wind_art_cooldown_remaining = 0.0
	step_cooldown_remaining = 0.0
	_wind_mana_per_second = 0.0
	_wind_speed_multiplier = NORMAL_SPEED_MULTIPLIER
	_wind_cooldown_on_end = 0.0


func _response(
	ok: bool,
	code: String,
	details: Dictionary = {},
	resource_delta: Dictionary = {}
) -> Dictionary:
	var result := {
		"ok": ok,
		"code": code,
		"resource_delta": {
			"mana": float(resource_delta.get("mana", 0.0)),
			"stamina": float(resource_delta.get("stamina", 0.0)),
		},
	}
	result.merge(details, true)
	return result


func _is_nonnegative_finite(value: float) -> bool:
	return is_finite(value) and value >= 0.0


func _is_finite_vector(value: Vector2) -> bool:
	return is_finite(value.x) and is_finite(value.y)
