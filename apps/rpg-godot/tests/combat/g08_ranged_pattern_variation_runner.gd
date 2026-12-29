extends Node
## Focused player-facing pattern check for the advanced optional sparring bout.

const PLAYER_SCENE := preload("res://entities/player/player.tscn")
const OPTIONAL_ENCOUNTER_SCENE := preload("res://entities/enemies/g08/g08_optional_practice_encounter.tscn")
const STARTER_ENCOUNTER_SCENE := preload("res://entities/enemies/g08/g08_starter_practice_encounter.tscn")
const FAN_VOLLEY: StringName = &"fan_volley"
const SINGLE_BOLT: StringName = &"single_bolt"
const LEADING_BOLT: StringName = &"leading_bolt"

var _passed := 0
var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run")


func _run() -> void:
	var player := PLAYER_SCENE.instantiate() as PlayerEntity
	add_child(player)
	await get_tree().process_frame
	player.global_position = Vector2(1000.0, 1000.0)

	var optional := OPTIONAL_ENCOUNTER_SCENE.instantiate() as G08PracticeEncounter
	add_child(optional)
	await get_tree().process_frame
	var ranged := optional.get_node("PracticeSkirmisher") as G08PracticeEnemy
	_check("the advanced optional bout opts into ranged pattern variety",
		ranged != null and ranged.varied_ranged_patterns)
	if ranged == null:
		_finish()
		return

	ranged.target = player
	ranged._committed_attack_direction = Vector2.RIGHT
	var expected_patterns: Array[StringName] = [FAN_VOLLEY, SINGLE_BOLT, LEADING_BOLT,
		FAN_VOLLEY, SINGLE_BOLT, LEADING_BOLT]
	var sequence_matches := true
	for attack_index in range(expected_patterns.size()):
		ranged.attack_sequence = attack_index
		if ranged.call("_next_attack_pattern_id") != expected_patterns[attack_index]:
			sequence_matches = false
	_check("the advanced opponent cycles fan, direct, and leading shots across six turns",
		sequence_matches)

	ranged.attack_sequence = 0
	ranged.on_phase_enter(&"telegraph")
	var fan_points := ranged.attack_indicator.points
	var fan_angle := _warning_angle_degrees(fan_points)
	_check("the first warning shows the wider fan footprint and its named instruction",
		ranged.current_attack_pattern == FAN_VOLLEY and is_equal_approx(fan_angle, 26.0)
		and ranged.attack_cue_label.text.contains("扇形飞弹")
		and ranged.attack_cue_label.text.contains("R 侧移避弹"))
	optional.active = true
	optional._priority_target_completed = true
	optional._refresh_priority_objective()
	_check("the advanced objective names the live fan warning and dodge direction",
		optional._objective_label.text.contains("扇形飞弹：侧移离开扇面"))

	ranged.attack_sequence = 1
	ranged.on_phase_enter(&"telegraph")
	var bolt_points := ranged.attack_indicator.points
	var bolt_angle := _warning_angle_degrees(bolt_points)
	_check("the second warning narrows to a single-shot lane with matching dodge guidance",
		ranged.current_attack_pattern == SINGLE_BOLT and is_equal_approx(bolt_angle, 6.0)
		and ranged.attack_cue_label.text.contains("狭线点射")
		and ranged.attack_cue_label.text.contains("R 横向闪开点射"))
	optional._refresh_priority_objective()
	_check("the advanced objective switches to horizontal dodge guidance for a live bolt lane",
		optional._objective_label.text.contains("狭线点射：横向移出预警线")
		and not optional._objective_label.text.contains("扇形飞弹：侧移离开扇面"))

	player.global_position = ranged.global_position + Vector2(100.0, 0.0)
	player.velocity = Vector2(0.0, 120.0)
	ranged.attack_sequence = 2
	ranged.on_phase_enter(&"telegraph")
	var committed_lead := ranged._committed_attack_direction
	var lead_angle := _warning_angle_degrees(ranged.attack_indicator.points)
	var aim_target := player.global_position + player.velocity.limit_length(120.0) * 0.42
	var direct_target_direction := ranged.global_position.direction_to(player.global_position)
	var predicted_target_direction := ranged.global_position.direction_to(aim_target)
	_check("the third warning leads a moving target and names the change-of-direction counterplay",
		ranged.current_attack_pattern == LEADING_BOLT and is_equal_approx(lead_angle, 4.0)
		and committed_lead.dot(predicted_target_direction) > committed_lead.dot(direct_target_direction)
		and ranged.attack_cue_label.text.contains("预判点射")
		and ranged.attack_cue_label.text.contains("R 及时变向躲预判弹"))
	optional._refresh_priority_objective()
	_check("the advanced objective identifies the committed leading-shot tactic",
		optional._objective_label.text.contains("预判点射：看预警线后变向"))
	var committed_before_direction_change := ranged._committed_attack_direction
	player.velocity = Vector2(-120.0, 0.0)
	ranged._update_telegraph()
	_check("changing movement after the warning cannot steer the committed leading shot",
		ranged._committed_attack_direction.is_equal_approx(committed_before_direction_change))
	var leading_lane := ranged.global_position + committed_lead * 120.0
	_check("the committed danger check includes the leading-shot lane",
		ranged.is_inside_committed_attack_area(leading_lane, 0.0))
	player.global_position = ranged.global_position + Vector2(40.0, 0.0)
	player.velocity = Vector2(-120.0, 0.0)
	ranged.attack_sequence = 2
	ranged.on_phase_enter(&"telegraph")
	_check("a close moving target cannot make the leading shot aim behind the shooter",
		ranged._committed_attack_direction.dot(Vector2.RIGHT) > 0.99
		and ranged._telegraph_aim_position().x > ranged.global_position.x)

	var ranged_lane := ranged.global_position + Vector2(120.0, 20.0)
	ranged._committed_attack_direction = Vector2.RIGHT
	ranged.current_attack_pattern = FAN_VOLLEY
	var inside_fan := ranged.is_inside_committed_attack_area(ranged_lane, 0.0)
	ranged.current_attack_pattern = SINGLE_BOLT
	var inside_bolt := ranged.is_inside_committed_attack_area(ranged_lane, 0.0)
	_check("committed danger checks distinguish the broad fan from the narrow bolt lane",
		inside_fan and not inside_bolt)

	var launched: Array[G08PracticeProjectile] = []
	ranged.practice_projectile_launched.connect(func(projectile: G08PracticeProjectile) -> void:
		launched.append(projectile))
	ranged.current_attack_pattern = FAN_VOLLEY
	ranged.call("_launch_practice_volley")
	var fan_shot_count := launched.size()
	ranged.current_attack_pattern = SINGLE_BOLT
	ranged.call("_launch_practice_volley")
	var bolt_shot_count := launched.size() - fan_shot_count
	ranged.current_attack_pattern = LEADING_BOLT
	ranged.call("_launch_practice_volley")
	var leading_shot_count := launched.size() - fan_shot_count - bolt_shot_count
	_check("the warnings match three fan projectiles and one shot for each narrow tactic",
		fan_shot_count == 3 and bolt_shot_count == 1 and leading_shot_count == 1)
	for projectile in launched:
		if projectile != null and is_instance_valid(projectile):
			projectile.queue_free()
	await get_tree().process_frame

	var starter := STARTER_ENCOUNTER_SCENE.instantiate() as G08PracticeEncounter
	add_child(starter)
	await get_tree().process_frame
	var starter_ranged := starter.get_node("PracticeSkirmisher") as G08PracticeEnemy
	_check("the CH0006 starter bout retains its fan-only ranged pattern",
		starter_ranged != null and not starter_ranged.varied_ranged_patterns
		and starter_ranged.call("_next_attack_pattern_id") == FAN_VOLLEY
		and starter._ranged_attack_guidance() == "扇形：方向键侧移")
	_finish()


func _warning_angle_degrees(points: PackedVector2Array) -> float:
	if points.size() < 4:
		return -1.0
	return absf(rad_to_deg(points[1].angle_to(points[3])))


func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("G08_RANGED_PATTERN_VARIATION_PASS " + label)
	else:
		_failures.append(label)
		push_error("G08_RANGED_PATTERN_VARIATION_FAIL " + label)


func _finish() -> void:
	print("G08_RANGED_PATTERN_VARIATION_RESULT passed=%d failed=%d" % [_passed, _failures.size()])
	get_tree().quit(0 if _failures.is_empty() else 2)
