extends Node

const WindArtScript = preload("res://scripts/frm/techniques/frm_wind_art.gd")

var _passed := 0
var _failed := 0


func _ready() -> void:
	_run()


func _run() -> void:
	var wind = WindArtScript.new()
	_check("starts in normal movement mode", wind.get_speed_multiplier() == 1.0)
	var early_wind := wind.start_wind_art(7, 5.0, 2.0, 1.6, 0.5)
	_check("御风诀 is gated before the source-backed eighth layer", not early_wind.ok
		and early_wind.code == "layer_locked" and not wind.wind_art_active)
	var early_step := wind.try_ro_yan_step(7, Vector2.ZERO, Vector2.RIGHT, 1.0, 3.0, 8.0, 6.0, 1.0)
	_check("罗烟步 is gated before the source-backed eighth layer", not early_step.ok
		and early_step.code == "layer_locked" and early_step.resource_delta.stamina == 0.0)

	var start := wind.start_wind_art(8, 5.0, 2.0, 1.6, 0.5)
	_check("御风诀 starts with mana available", start.ok and start.code == "started" and wind.wind_art_active)
	_check("御风诀 applies speed multiplier without upfront mana charge",
		wind.get_speed_multiplier() == 1.6 and start.resource_delta.mana == 0.0)
	var duplicate_start := wind.start_wind_art(8, 5.0, 2.0, 1.6, 0.5)
	_check("duplicate activation is rejected", not duplicate_start.ok and duplicate_start.code == "already_active")

	var out_of_range := wind.try_ro_yan_step(8, Vector2.ZERO, Vector2.RIGHT, 4.0, 3.0, 8.0, 6.0, 1.0)
	_check("step range rejects an overlong request", not out_of_range.ok and out_of_range.code == "out_of_range")
	var no_stamina := wind.try_ro_yan_step(8, Vector2.ZERO, Vector2.RIGHT, 2.0, 3.0, 5.99, 6.0, 1.0)
	_check("step resource exhaustion rejects without spending", not no_stamina.ok
		and no_stamina.code == "insufficient_stamina" and no_stamina.resource_delta.stamina == 0.0)
	var zero_direction := wind.try_ro_yan_step(8, Vector2.ZERO, Vector2.ZERO, 1.0, 3.0, 8.0, 6.0, 1.0)
	_check("zero direction is rejected", not zero_direction.ok and zero_direction.code == "invalid_step")

	var step := wind.try_ro_yan_step(8, Vector2(10.0, 10.0), Vector2(4.0, 0.0), 3.0, 3.0, 12.0, 6.0, 1.0)
	_check("short 罗烟步 combines with active 御风诀", step.ok and step.combined_with_wind_art)
	_check("step proposes normalized destination and consumes stamina only",
		step.destination.is_equal_approx(Vector2(13.0, 10.0))
		and step.resource_delta.stamina == -6.0 and step.resource_delta.mana == 0.0)
	var step_during_cooldown := wind.try_ro_yan_step(8, Vector2.ZERO, Vector2.RIGHT, 1.0, 3.0, 6.0, 6.0, 1.0)
	_check("step cooldown rejects immediate repeat", not step_during_cooldown.ok and step_during_cooldown.code == "cooldown")

	var half_second := wind.advance(0.5, 5.0)
	_check("continuous mana drain scales with elapsed time", half_second.ok
		and half_second.resource_delta.mana == -1.0 and half_second.active_seconds == 0.5)
	_check("step cooldown expires with elapsed time", wind.step_cooldown_remaining == 0.5)
	var second_half := wind.advance(0.5, 4.0)
	_check("mana remains the caller's input and cooldown reaches ready", second_half.resource_delta.mana == -1.0
		and wind.step_cooldown_remaining == 0.0)
	var step_after_wait := wind.try_ro_yan_step(8, Vector2.ZERO, Vector2.RIGHT, 2.0, 3.0, 6.0, 6.0, 1.0)
	_check("exact remaining stamina is sufficient after cooldown", step_after_wait.ok
		and step_after_wait.resource_delta.stamina == -6.0)

	wind.reset_runtime()
	var exhaust_start := wind.start_wind_art(8, 1.25, 1.0, 1.4, 1.0)
	var exhaust := wind.advance(0.5, 1.25)
	_check("partial time advance leaves 御风诀 active", exhaust_start.ok and exhaust.active
		and exhaust.resource_delta.mana == -0.5)
	var exhaust_last := wind.advance(1.0, 0.75)
	_check("mana exhaustion ends the effect at its exact active time", exhaust_last.effect_ended
		and exhaust_last.end_reason == "resource_exhausted"
		and is_equal_approx(exhaust_last.active_seconds, 0.75)
		and is_equal_approx(exhaust_last.resource_delta.mana, -0.75)
		and not wind.wind_art_active)
	_check("cooldown begins at exhaustion and does not consume mana", is_equal_approx(wind.wind_art_cooldown_remaining, 0.75)
		and exhaust_last.resource_delta.stamina == 0.0)
	var wind_during_cooldown := wind.start_wind_art(8, 4.0, 1.0, 1.4, 1.0)
	_check("wind cooldown rejects immediate recast", not wind_during_cooldown.ok and wind_during_cooldown.code == "cooldown")
	wind.advance(0.75, 4.0)
	var wind_after_cooldown := wind.start_wind_art(8, 4.0, 1.0, 1.4, 0.0)
	_check("wind cooldown expires on deterministic time advance", wind_after_cooldown.ok)

	wind.stop_wind_art()
	wind.reset_runtime()
	wind.start_wind_art(8, 4.0, 1.0, 1.4, 0.5)
	var stopped := wind.stop_wind_art()
	_check("manual stop ends 御风诀 and starts configured cooldown", stopped.ok
		and stopped.code == "stopped" and not wind.wind_art_active
		and is_equal_approx(wind.wind_art_cooldown_remaining, 0.5))
	var recast_early := wind.start_wind_art(8, 4.0, 1.0, 1.4, 0.5)
	_check("manual-stop cooldown rejects recast", not recast_early.ok and recast_early.code == "cooldown")

	wind = null
	print("FRM_WIND_ART_RESULT passed=%d failed=%d" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)


func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("PASS: " + label)
	else:
		_failed += 1
		push_error("FAIL: " + label)
