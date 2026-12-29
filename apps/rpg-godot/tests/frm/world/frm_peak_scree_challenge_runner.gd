extends Node

const DRILL_SCRIPT := preload("res://scripts/frm/frm_peak_scree_drill.gd")
const EXPECTED_STAGE_STRIKES := [6, 8, 10, 12]

var _passed := 0
var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var drill := Node2D.new()
	drill.set_script(DRILL_SCRIPT)
	add_child(drill)
	await get_tree().process_frame

	var first_deck: Array[Vector2] = drill.call("_build_safe_direction_deck", 20261023)
	var repeated_deck: Array[Vector2] = drill.call("_build_safe_direction_deck", 20261023)
	var next_deck: Array[Vector2] = drill.call("_build_safe_direction_deck", 20261024)
	_check("a course attempt generates one cue for each of its 36 hazards",
		first_deck.size() == 36)
	_check("the same seed reproduces its cue deck for deterministic checks",
		first_deck == repeated_deck)
	_check("a different attempt seed changes the safe-lane order",
		first_deck != next_deck)

	var counts := {Vector2.RIGHT: 0, Vector2.DOWN: 0, Vector2.LEFT: 0, Vector2.UP: 0}
	var no_immediate_repeats := first_deck.size() == 36
	var every_four_cues_varies := first_deck.size() == 36
	for index in range(first_deck.size()):
		counts[first_deck[index]] = int(counts.get(first_deck[index], 0)) + 1
		if index > 0 and first_deck[index] == first_deck[index - 1]:
			no_immediate_repeats = false
		if index % 4 == 0 and index + 3 < first_deck.size():
			var group: Array[Vector2] = []
			for group_index in range(4):
				group.append(first_deck[index + group_index])
			if group.size() != 4:
				every_four_cues_varies = false
			else:
				for group_index in range(group.size()):
					for other_index in range(group_index + 1, group.size()):
						if group[group_index] == group[other_index]:
							every_four_cues_varies = false
	_check("each direction appears nine times to keep the whole course balanced",
		counts.get(Vector2.RIGHT, 0) == 9 and counts.get(Vector2.DOWN, 0) == 9
		and counts.get(Vector2.LEFT, 0) == 9 and counts.get(Vector2.UP, 0) == 9)
	_check("the same safe lane never repeats on consecutive hazards",
		no_immediate_repeats)
	_check("each four-hazard cue group covers all four safe lanes",
		every_four_cues_varies)

	drill.set("_attempt_safe_directions", first_deck)
	var stage_offset := 0
	var all_stage_cues_match := true
	for stage_index in range(EXPECTED_STAGE_STRIKES.size()):
		for strike_index in range(int(EXPECTED_STAGE_STRIKES[stage_index])):
			drill.set("_current_round_index", stage_index)
			drill.set("_strike_number", strike_index + 1)
			var actual_direction: Vector2 = drill.call("_safe_direction_for_current_strike")
			if actual_direction != first_deck[stage_offset + strike_index]:
				all_stage_cues_match = false
		stage_offset += int(EXPECTED_STAGE_STRIKES[stage_index])
	_check("all four course stages consume their assigned cue deck positions in order",
		stage_offset == first_deck.size() and all_stage_cues_match)

	drill.free()
	print("FRM_PEAK_SCREE_CHALLENGE_RESULT passed=%d failed=%d" % [_passed, _failures.size()])
	get_tree().quit(0 if _failures.is_empty() else 2)


func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("FRM_PEAK_SCREE_CHALLENGE_PASS " + label)
	else:
		_failures.append(label)
		push_error("FRM_PEAK_SCREE_CHALLENGE_FAIL " + label)
