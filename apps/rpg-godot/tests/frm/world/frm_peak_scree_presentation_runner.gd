extends Node

const PRESENTATION_SCRIPT := preload("res://scripts/frm/frm_peak_scree_presentation.gd")
const WINDUP := 1
const INTERMISSION := 2
const ROUND_BREAK := 5

class DrillProbe extends Node2D:
	var state := WINDUP
	var current_round_evasions := 0
	var current_stage_index := 1
	var current_stage_total := 4
	var current_stage_strike_total := 6
	var current_stage_rule_id: StringName = &"single_ring"
	var current_safe_direction := Vector2.RIGHT
	var _strike_number := 1
	var _remaining_seconds := 2.6
	var _start_position := Vector2(200, 180)

var _passed := 0
var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var world := Node2D.new()
	var drill := DrillProbe.new()
	drill.name = "PeakScreeDrill"
	world.add_child(drill)
	var layers := Node2D.new()
	layers.name = "Layers"
	world.add_child(layers)
	var map_art := Node2D.new()
	map_art.name = "MapArtProbe"
	layers.add_child(map_art)
	var presentation := Node2D.new()
	presentation.name = "PeakScreePresentation"
	presentation.set_script(PRESENTATION_SCRIPT)
	map_art.add_child(presentation)
	add_child(world)
	await get_tree().process_frame
	presentation.set_process(false)

	var single: Array = presentation.call("_rock_landing_offsets", &"single_ring", Vector2.RIGHT)
	var cross: Array = presentation.call("_rock_landing_offsets", &"cross_sweep", Vector2.RIGHT)
	var echo: Array = presentation.call("_rock_landing_offsets", &"echo_impact", Vector2.RIGHT)
	var wings: Array = presentation.call("_rock_landing_offsets", &"paired_wings", Vector2.RIGHT)
	_check("single warning has one incoming rock at its marked center",
		single.size() == 1 and single[0] == Vector2.ZERO)
	_check("cross sweep fills its transverse danger line with three arrivals",
		cross.size() == 3 and cross[0] == Vector2(0, 54) and cross[1] == Vector2.ZERO
		and cross[2] == Vector2(0, -54))
	_check("echo stage places a second rock at the existing forward echo marker",
		echo.size() == 2 and echo[0] == Vector2.ZERO and echo[1].is_equal_approx(Vector2(110, 0)))
	_check("paired stage aligns its two rocks with the authored wing impact markers",
		wings.size() == 2 and wings[0] == Vector2(0, 48) and wings[1] == Vector2(0, -48))

	presentation.call("_process", 0.0)
	var first_pose: Array = presentation.get("_incoming_rocks")
	var start_position: Vector2 = first_pose[0].get("position") if not first_pose.is_empty() else Vector2.ZERO
	drill._remaining_seconds = 1.3
	presentation.call("_process", 0.0)
	var middle_pose: Array = presentation.get("_incoming_rocks")
	var middle_position: Vector2 = middle_pose[0].get("position") if not middle_pose.is_empty() else Vector2.ZERO
	drill._remaining_seconds = 0.0
	presentation.call("_process", 0.0)
	var landing_pose: Array = presentation.get("_incoming_rocks")
	var landing_position: Vector2 = landing_pose[0].get("position") if not landing_pose.is_empty() else Vector2.ONE
	_check("incoming rock travels from above through the countdown to its marked impact point",
		first_pose.size() == 1 and start_position.y < middle_position.y
		and middle_position.y < landing_position.y and landing_position == Vector2.ZERO)
	_check("the boulder grows and the landing shadow tightens as impact approaches",
		float(first_pose[0].get("scale", 0.0)) < float(landing_pose[0].get("scale", 0.0))
		and float(first_pose[0].get("shadow_radius", 100.0)) < float(landing_pose[0].get("shadow_radius", 0.0)))

	var saved_state := drill.state
	var saved_evasions := drill.current_round_evasions
	var saved_origin := drill._start_position
	drill.state = INTERMISSION
	drill.current_round_evasions = 1
	drill._remaining_seconds = 0.7
	presentation.call("_process", 0.1)
	var impact_centers: Array = presentation.get("_impact_world_centers")
	_check("the hit frame leaves a short dust burst at the actual windup origin",
		impact_centers.size() == 1 and impact_centers[0] == saved_origin
		and float(presentation.get("_impact_remaining")) > 0.0)
	_check("presentation reads the drill without changing its state or progress",
		drill.state == INTERMISSION and drill.current_round_evasions == 1
		and saved_state == WINDUP and saved_evasions == 0 and drill._start_position == saved_origin)

	drill.state = WINDUP
	drill.current_round_evasions = drill.current_stage_strike_total
	drill.current_stage_rule_id = &"cross_sweep"
	drill._remaining_seconds = 2.6
	presentation.call("_process", 0.0)
	drill._remaining_seconds = 0.0
	presentation.call("_process", 0.0)
	drill.state = ROUND_BREAK
	drill._remaining_seconds = 2.0
	presentation.call("_process", 0.1)
	var stage_break_centers: Array = presentation.get("_impact_world_centers")
	_check("the final strike of a cleared stage still shows its three-point impact burst",
		stage_break_centers.size() == 3 and float(presentation.get("_impact_remaining")) > 0.0
		and drill.state == ROUND_BREAK)

	print("FRM_PEAK_SCREE_PRESENTATION_RESULT passed=%d failed=%d" % [_passed, _failures.size()])
	get_tree().quit(0 if _failures.is_empty() else 2)


func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("FRM_PEAK_SCREE_PRESENTATION_PASS " + label)
	else:
		_failures.append(label)
		push_error("FRM_PEAK_SCREE_PRESENTATION_FAIL " + label)
