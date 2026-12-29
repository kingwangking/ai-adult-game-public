extends Node2D
## Visual-only details for the existing herb, practice, formula, and bottle routes.

const VALLEY_MAP_ID := "frm_map_shenshou_valley"
const BOTTLE_NIGHT_COUNT := 8
const BOTTLE_MOTE_FLIGHT_SECONDS := 1.15
const OPTIONAL_PRACTICE_ID := "g08_optional_practice"
const HERB_BREEZE_SPEED := 0.8
const HERB_BREEZE_SWAY := 1.8
const SPRING_WATER_CENTER := Vector2(544.0, 520.0)
# This matches the existing spring_runoff discovery; the response below is visual only.
const SPRING_DISCOVERY_CENTER := Vector2(550.0, 500.0)
const SPRING_APPROACH_FULL_RADIUS := 88.0
const SPRING_APPROACH_FADE_RADIUS := 220.0
const SPRING_APPROACH_FADE_SECONDS := 0.34
const SPRING_RIPPLE_PERIOD := 1.9

var _bottle_night_count := 0
var _bottle_night_count_initialized := false
var _bottle_mote_elapsed := BOTTLE_MOTE_FLIGHT_SECONDS
var _sparring_motion_time := 0.0
var _sparring_encounter_was_active := false
var _was_valley_scene := false
var _herb_breeze_phase := 0.0
var _spring_approach_strength := 0.0
var _spring_ripple_elapsed := 0.0


func _ready() -> void:
	# The parent world registers its map targets after its children become ready.
	call_deferred("queue_redraw")


func _process(delta: float) -> void:
	var in_valley_scene := _is_valley_scene()
	if in_valley_scene != _was_valley_scene:
		_was_valley_scene = in_valley_scene
		queue_redraw()
	if not in_valley_scene:
		_bottle_night_count = 0
		_bottle_night_count_initialized = false
		_bottle_mote_elapsed = BOTTLE_MOTE_FLIGHT_SECONDS
		_sparring_motion_time = 0.0
		_sparring_encounter_was_active = false
		_spring_approach_strength = 0.0
		_spring_ripple_elapsed = 0.0
		return
	_herb_breeze_phase = fposmod(_herb_breeze_phase + maxf(delta, 0.0) * HERB_BREEZE_SPEED, TAU)
	_update_spring_approach_feedback(delta)
	queue_redraw()
	_update_sparring_motion(delta)
	var observed_nights := _active_bottle_night_count()
	if observed_nights < 0:
		if _bottle_night_count_initialized:
			_bottle_night_count = 0
			_bottle_night_count_initialized = false
			_bottle_mote_elapsed = BOTTLE_MOTE_FLIGHT_SECONDS
			queue_redraw()
		return
	if not _bottle_night_count_initialized:
		_bottle_night_count = observed_nights
		_bottle_night_count_initialized = true
		_bottle_mote_elapsed = BOTTLE_MOTE_FLIGHT_SECONDS
		if observed_nights > 0:
			queue_redraw()
		return
	if observed_nights != _bottle_night_count:
		_bottle_night_count = observed_nights
		_bottle_mote_elapsed = 0.0
		queue_redraw()
		return
	if _bottle_mote_elapsed < BOTTLE_MOTE_FLIGHT_SECONDS:
		_bottle_mote_elapsed = minf(BOTTLE_MOTE_FLIGHT_SECONDS, _bottle_mote_elapsed + maxf(delta, 0.0))
		queue_redraw()


func _draw() -> void:
	if not _is_valley_scene():
		return
	_draw_herb_plot_accents()
	_draw_spring_bank_grass()
	_draw_spring_approach_ripples()
	_draw_sparring_court()
	_draw_sparring_footfalls()
	_draw_herb_breeze_pass()
	_draw_dummy_practice_ring()
	_draw_formula_study_corner()
	_draw_bottle_night_progress()


func _is_valley_scene() -> bool:
	var layers := get_parent()
	var level := layers.get_parent() if layers != null else null
	return level != null and str(level.get("map_id")) == VALLEY_MAP_ID


func _active_bottle_night_count() -> int:
	var level := _world_level()
	if level == null or str(level.get("map_id")) != VALLEY_MAP_ID:
		return -1
	var campaign := level.get("campaign") as Object
	if campaign == null or not campaign.has_method("has_flag"):
		return -1
	if not bool(campaign.call("has_flag", "frm_bottle_sealed_examined")) \
		or bool(campaign.call("has_flag", "frm_bottle_green_drop_seen")):
		return -1
	return clampi(int(campaign.get("bottle_nights_observed")), 0, BOTTLE_NIGHT_COUNT)


func _world_level() -> Node:
	var layers := get_parent()
	return layers.get_parent() as Node if layers != null else null


func _practice_target_position() -> Variant:
	var level := _world_level()
	if level == null:
		return null
	var targets: Variant = level.get("targets")
	if not targets is Array:
		return null
	for target_value: Variant in targets:
		if not target_value is Dictionary:
			continue
		var target: Dictionary = target_value
		if str(target.get("id", "")) != OPTIONAL_PRACTICE_ID:
			continue
		var position_value: Variant = target.get("position")
		return position_value if position_value is Vector2 else null
	return null


func _practice_encounter() -> Node:
	var level := _world_level()
	if level == null:
		return null
	var entities := level.get_node_or_null("Entities")
	return entities.get_node_or_null("G08OptionalPracticeEncounter") if entities != null else null


func _practice_encounter_is_active() -> bool:
	var encounter := _practice_encounter()
	return encounter != null and bool(encounter.get("active"))


func _update_sparring_motion(delta: float) -> void:
	if _practice_encounter_is_active():
		_sparring_encounter_was_active = true
		_sparring_motion_time += maxf(delta, 0.0)
		queue_redraw()
	elif _sparring_encounter_was_active:
		_sparring_encounter_was_active = false
		_sparring_motion_time = 0.0
		queue_redraw()


func _bottle_night_target_position() -> Variant:
	var level := _world_level()
	if level == null:
		return null
	var targets: Variant = level.get("targets")
	if not targets is Array:
		return null
	for target_value: Variant in targets:
		if not target_value is Dictionary:
			continue
		var target: Dictionary = target_value
		if str(target.get("id", "")) != "bottle_night":
			continue
		var position_value: Variant = target.get("position")
		return position_value if position_value is Vector2 else null
	return null


func _bottle_night_draw_state() -> Dictionary:
	if _bottle_night_count <= 0 or _bottle_night_count >= BOTTLE_NIGHT_COUNT:
		return {}
	var center_value: Variant = _bottle_night_target_position()
	if not center_value is Vector2:
		return {}
	return {
		"center": center_value,
		"nights": _bottle_night_count,
		"flight_progress": clampf(_bottle_mote_elapsed / BOTTLE_MOTE_FLIGHT_SECONDS, 0.0, 1.0),
	}


func _draw_bottle_night_progress() -> void:
	var state := _bottle_night_draw_state()
	if state.is_empty():
		return
	var center: Vector2 = state["center"]
	var nights: int = int(state["nights"])
	var flight_progress: float = float(state["flight_progress"])
	draw_circle(center, 15.0, Color(0.70, 0.84, 1.0, 0.045))
	for night_index in range(BOTTLE_NIGHT_COUNT):
		var angle := -PI * 0.5 + TAU * float(night_index) / float(BOTTLE_NIGHT_COUNT)
		var marker := center + Vector2(cos(angle), sin(angle)) * 20.0
		if night_index < nights:
			draw_circle(marker, 4.2, Color(0.72, 0.88, 1.0, 0.16))
			draw_circle(marker, 2.1, Color("e0f1ff", 0.94))
		else:
			draw_circle(marker, 1.2, Color("91a2af", 0.52))
	if flight_progress >= 1.0:
		return
	for mote_index in range(6):
		var stagger := float(mote_index) / 6.0
		var progress := clampf(flight_progress * 1.45 - stagger * 0.45, 0.0, 1.0)
		var angle := TAU * float(mote_index) / 6.0 + float(nights) * 0.21
		var outer := center + Vector2(cos(angle), sin(angle)) * 32.0
		var inner := center + Vector2(cos(angle + 0.55), sin(angle + 0.55)) * 7.0
		var point := outer.lerp(inner, smoothstep(0.0, 1.0, progress))
		var alpha := 0.78 * (1.0 - progress * 0.45)
		draw_line(point, point + Vector2(-2.5, -3.5), Color(0.80, 0.90, 1.0, alpha * 0.46), 1.0, true)
		draw_circle(point, 1.8, Color(0.91, 0.96, 1.0, alpha))


func _draw_herb_plot_accents() -> void:
	# The existing unnamed herb rows stay in place; these low borders and tools
	# make the patch read as a tended garden without naming or inventing a species.
	draw_line(Vector2(532, 296), Vector2(543, 289), Color("9b9877", 0.76), 3.0, true)
	draw_line(Vector2(544, 289), Vector2(559, 290), Color("c0b48b", 0.62), 1.2, true)
	draw_line(Vector2(706, 355), Vector2(715, 360), Color("a39b79", 0.7), 3.0, true)
	draw_line(Vector2(707, 394), Vector2(717, 389), Color("a39b79", 0.62), 2.5, true)
	for stone: Vector2 in [Vector2(691, 408), Vector2(700, 414)]:
		_draw_filled_ellipse(stone, Vector2(4.5, 2.7), Color("b1a27e", 0.8))
		draw_line(stone + Vector2(-2, -0.5), stone + Vector2(1.5, -1.0), Color("d0c19b", 0.76), 0.9, true)
	_draw_herb_drying_rack(Vector2(815, 342))
	_draw_harvest_basket(Vector2(813, 389))


func _draw_spring_bank_grass() -> void:
	# Taller grass marks the banks of the existing runoff without covering its water or approach.
	for patch: Dictionary in [
		{"center": Vector2(451, 520), "phase": 0.1},
		{"center": Vector2(638, 520), "phase": 1.4},
		{"center": Vector2(520, 547), "phase": 2.5},
	]:
		var center: Vector2 = patch["center"]
		var phase := float(patch["phase"])
		_draw_filled_ellipse(center + Vector2(0, 2), Vector2(7, 2.5), Color(0.12, 0.18, 0.12, 0.3))
		for blade in range(4):
			var side := float(blade) - 1.5
			var height := 8.0 + float((blade + int(phase * 2.0)) % 3) * 2.0
			var lean := sin(_herb_breeze_phase + phase + float(blade) * 0.6) * 1.2
			var base := center + Vector2(side * 2.0, 0)
			var tip := base + Vector2(side * 1.3 + lean, -height)
			draw_line(base, tip, Color("a4ad78", 0.72), 1.5, true)
			draw_line(base + Vector2(1.0, 0.5), tip + Vector2(1.5, -1.5), Color("d0c795", 0.46), 0.8, true)


func _update_spring_approach_feedback(delta: float) -> void:
	var target_strength := 0.0
	var player := Globals.get_player(1) as PlayerEntity
	if player != null and is_instance_valid(player):
		var spring_position := to_global(SPRING_DISCOVERY_CENTER)
		var distance := player.global_position.distance_to(spring_position)
		target_strength = _approach_strength_for_distance(distance)
	_spring_approach_strength = move_toward(
		_spring_approach_strength, target_strength,
		maxf(delta, 0.0) / SPRING_APPROACH_FADE_SECONDS)
	if _spring_approach_strength > 0.01:
		_spring_ripple_elapsed = fposmod(
			_spring_ripple_elapsed + maxf(delta, 0.0), SPRING_RIPPLE_PERIOD)


func _approach_strength_for_distance(distance: float) -> float:
	if distance <= SPRING_APPROACH_FULL_RADIUS:
		return 1.0
	if distance >= SPRING_APPROACH_FADE_RADIUS:
		return 0.0
	var progress := 1.0 - inverse_lerp(
		SPRING_APPROACH_FULL_RADIUS, SPRING_APPROACH_FADE_RADIUS, distance)
	return smoothstep(0.0, 1.0, progress)


func _draw_spring_approach_ripples() -> void:
	if _spring_approach_strength <= 0.01:
		return
	for ripple_index in range(2):
		var cycle := fposmod(
			_spring_ripple_elapsed / SPRING_RIPPLE_PERIOD + float(ripple_index) * 0.5, 1.0)
		var horizontal_radius := lerpf(8.0, 42.0, cycle)
		var vertical_radius := lerpf(2.5, 10.0, cycle)
		var alpha := _spring_approach_strength * 0.26 * (1.0 - cycle)
		var points := _ellipse_points(
			SPRING_WATER_CENTER, Vector2(horizontal_radius, vertical_radius), 32)
		draw_polyline(points, Color("d6ead8", alpha), 1.2, true)


func _draw_sparring_court() -> void:
	var center_value: Variant = _practice_target_position()
	if not center_value is Vector2:
		return
	var center: Vector2 = center_value
	# A worn, shallow court marks the existing optional sparring space without
	# adding collision or changing the encounter's authored position.
	_draw_filled_ellipse(center + Vector2(0, 3), Vector2(68, 24), Color(0.11, 0.10, 0.08, 0.10))
	draw_polyline(_ellipse_points(center, Vector2(68, 23), 44), Color("c7b68c", 0.42), 1.6, true)
	draw_polyline(_ellipse_points(center, Vector2(56, 17), 40), Color("82745f", 0.28), 1.0, true)
	for scuff_index in range(5):
		var offset := float(scuff_index - 2) * 15.0
		var scuff := center + Vector2(offset, -2.0 + float(scuff_index % 2) * 4.0)
		draw_line(scuff, scuff + Vector2(5.0, -1.2), Color("d0bd8e", 0.20), 1.0, true)


func _draw_sparring_footfalls() -> void:
	for stroke: Dictionary in _practice_footfall_strokes():
		draw_line(stroke["from"], stroke["to"], stroke["color"], 1.4, true)


func _practice_footfall_strokes() -> Array[Dictionary]:
	var samples := _practice_actor_motion_samples()
	var strokes: Array[Dictionary] = []
	for actor_index in range(samples.size()):
		var sample: Dictionary = samples[actor_index]
		var velocity: Vector2 = sample["velocity"]
		var speed := velocity.length()
		if speed < 18.0:
			continue
		var direction := velocity.normalized()
		var position: Vector2 = sample["position"]
		var foot := position + Vector2(0.0, 14.0)
		var phase := fposmod(_sparring_motion_time * 2.8 + float(actor_index) * 0.37, 1.0)
		for mark_index in range(3):
			var fade := fposmod(phase + float(mark_index) * 0.34, 1.0)
			var lateral := float(mark_index - 1) * 3.0
			var start := foot - direction * (4.0 + fade * 12.0) + direction.orthogonal() * lateral
			var finish := start - direction * (2.0 + clampf(speed / 55.0, 0.0, 1.0) * 3.0) + Vector2(0.0, 1.0)
			var color := Color(0.80, 0.70, 0.54, (1.0 - fade) * 0.24)
			strokes.append({"from": start, "to": finish, "color": color})
	return strokes


func _practice_actor_motion_samples() -> Array[Dictionary]:
	var encounter := _practice_encounter()
	if encounter == null or not bool(encounter.get("active")):
		return []
	var samples: Array[Dictionary] = []
	var player_value: Variant = encounter.get("player")
	_append_actor_motion_sample(samples, player_value)
	var enemies_value: Variant = encounter.get("enemies")
	if enemies_value is Array:
		for actor_value: Variant in enemies_value:
			_append_actor_motion_sample(samples, actor_value)
	return samples


func _append_actor_motion_sample(samples: Array[Dictionary], actor_value: Variant) -> void:
	if not actor_value is Node2D or not is_instance_valid(actor_value):
		return
	var velocity_value: Variant = actor_value.get("velocity")
	if not velocity_value is Vector2:
		return
	samples.append({"position": to_local(actor_value.global_position), "velocity": velocity_value})
func _draw_herb_breeze_pass() -> void:
	# The existing unnamed herb silhouettes remain authoritative; a faint moving
	# edge on their leaf tips makes the same valley-local breeze legible in play.
	var beds: Array[Rect2] = [
		Rect2(542, 300, 146, 54),
		Rect2(576, 352, 127, 39),
		Rect2(715, 374, 85, 30),
	]
	for bed_index in range(beds.size()):
		var bed: Rect2 = beds[bed_index]
		var plant_count := clampi(int(bed.size.x / 23.0), 3, 7)
		var plant_scale := clampf(bed.size.y / 48.0, 0.62, 1.0)
		for row in range(2):
			for index in range(plant_count):
				if index % 2 != row:
					continue
				var row_offset := 0.42 + float(row) * 0.21
				var base := Vector2(
					bed.position.x + 17.0 + float(index) * (bed.size.x - 34.0) / float(plant_count - 1),
					bed.position.y + bed.size.y * row_offset)
				var stem_height := (16.0 + float(index % 3) * 3.0) * plant_scale
				var lean := float((index % 3) - 1) * 1.2 * plant_scale
				var old_tip := base + Vector2(lean, -stem_height)
				var bend := sin(_herb_breeze_phase + float(index) * 0.72 + float(bed_index) * 0.61) * 3.0 * plant_scale
				var moving_tip := base + Vector2(lean + bend, -stem_height)
				var glint_alpha := 0.24 + 0.22 * (0.5 + 0.5 * sin(_herb_breeze_phase + float(index)))
				draw_line(old_tip, moving_tip, Color("d3ce96", glint_alpha), 1.4, true)
				draw_line(moving_tip, moving_tip + Vector2(signf(bend) * 3.5, -1.0), Color("c4c98d", glint_alpha + 0.12), 1.3, true)

	# A short, low-contrast glint crosses each bed with the same passing gust.
	for bed_index in range(beds.size()):
		var bed: Rect2 = beds[bed_index]
		var sweep := fposmod(_herb_breeze_phase / TAU + float(bed_index) * 0.29, 1.0)
		var sweep_x := lerpf(bed.position.x + 18.0, bed.end.x - 25.0, sweep)
		var sweep_y := bed.position.y + bed.size.y * 0.36
		var pulse := 0.22 + 0.17 * (0.5 + 0.5 * sin(_herb_breeze_phase + float(bed_index)))
		draw_line(Vector2(sweep_x, sweep_y), Vector2(sweep_x + 9.0, sweep_y - 2.0), Color("e1ddb0", pulse), 1.4, true)
		draw_circle(Vector2(sweep_x + 9.0, sweep_y - 2.0), 1.4, Color("ede7c1", pulse * 0.7))


func _draw_herb_drying_rack(center: Vector2) -> void:
	_draw_filled_ellipse(center + Vector2(1, 4), Vector2(15, 5), Color(0.08, 0.11, 0.08, 0.38))
	draw_line(center + Vector2(-11, 0), center + Vector2(-13, -35), Color("514436"), 4.0, true)
	draw_line(center + Vector2(11, 0), center + Vector2(13, -35), Color("514436"), 4.0, true)
	draw_line(center + Vector2(-12, -34), center + Vector2(12, -34), Color("c0a273"), 3.0, true)
	draw_line(center + Vector2(-10, -17), center + Vector2(10, -17), Color("8e704c"), 2.0, true)
	for index in range(3):
		var stem := center + Vector2(float(index - 1) * 7.0, -17)
		var sway := sin(_herb_breeze_phase + float(index) * 0.85) * HERB_BREEZE_SWAY
		var tip := stem + Vector2(sway, 10)
		draw_line(stem, tip, Color("8c8c59"), 1.6, true)
		draw_line(stem + Vector2(0, 1), stem + Vector2(-4 + sway * 0.45, 6), Color("a2a36a"), 1.5, true)
		draw_line(stem + Vector2(0, 4), stem + Vector2(4 + sway * 0.7, 9), Color("788953"), 1.5, true)


func _draw_harvest_basket(center: Vector2) -> void:
	_draw_filled_ellipse(center + Vector2(0, 7), Vector2(12, 4), Color(0.08, 0.10, 0.08, 0.36))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-9, -3), center + Vector2(9, -3),
		center + Vector2(7, 7), center + Vector2(-7, 7),
	]), Color("98784e"))
	draw_line(center + Vector2(-10, -3), center + Vector2(10, -3), Color("d0b17a"), 2.0, true)
	draw_arc(center + Vector2(0, -2), 8.0, PI, TAU, 16, Color("584832"), 1.5, true)
	for offset: float in [-4.0, 0.0, 4.0]:
		draw_line(center + Vector2(offset, -1), center + Vector2(offset * 0.72, 6), Color("c19b63", 0.8), 1.0, true)


func _draw_dummy_practice_ring() -> void:
	# Leave the interaction marker visible in the center; the open ring frames the
	# existing straw target and adds no blocking geometry to its approach.
	var center := Vector2(728, 360)
	draw_polyline(_ellipse_points(center, Vector2(39, 14), 36), Color("d0bd8e", 0.72), 2.0, true)
	draw_polyline(_ellipse_points(center, Vector2(32, 9), 36), Color("665940", 0.48), 1.2, true)
	draw_line(Vector2(697, 363), Vector2(710, 367), Color("8d7958", 0.64), 2.0, true)
	draw_line(Vector2(743, 368), Vector2(757, 364), Color("8d7958", 0.60), 2.0, true)
	draw_line(Vector2(718, 346), Vector2(724, 344), Color("d8c8a0", 0.72), 1.5, true)
	draw_line(Vector2(733, 344), Vector2(739, 346), Color("d8c8a0", 0.72), 1.5, true)


func _draw_formula_study_corner() -> void:
	# A quiet woven mat and a blank bamboo-slip desk distinguish the existing
	# lesson/practice space without adding formula text or canonical symbols.
	_draw_filled_ellipse(Vector2(608, 236), Vector2(47, 25), Color(0.16, 0.19, 0.17, 0.14))
	draw_polyline(_ellipse_points(Vector2(608, 236), Vector2(52, 28), 40), Color("b6b59b", 0.42), 1.4, true)
	var mat := PackedVector2Array([
		Vector2(582, 241), Vector2(594, 225), Vector2(630, 228),
		Vector2(638, 243), Vector2(625, 252), Vector2(590, 250),
	])
	draw_colored_polygon(mat, Color(0.12, 0.17, 0.15, 0.54))
	draw_polyline(PackedVector2Array([
		Vector2(582, 241), Vector2(594, 225), Vector2(630, 228),
		Vector2(638, 243), Vector2(625, 252), Vector2(590, 250), Vector2(582, 241),
	]), Color("c4b58b", 0.64), 1.4, true)
	for index in range(4):
		var x := 591.0 + float(index) * 9.0
		draw_line(Vector2(x, 235), Vector2(x + 2.0, 246), Color("9d9b7a", 0.5), 0.9, true)
	_draw_scroll_desk(Vector2(608, 195))


func _draw_scroll_desk(center: Vector2) -> void:
	_draw_filled_ellipse(center + Vector2(0, 7), Vector2(22, 5), Color(0.07, 0.09, 0.08, 0.36))
	draw_line(center + Vector2(-15, 1), center + Vector2(-14, 12), Color("5e4b36"), 2.0, true)
	draw_line(center + Vector2(15, 1), center + Vector2(14, 12), Color("5e4b36"), 2.0, true)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-19, -2), center + Vector2(18, -2),
		center + Vector2(14, 3), center + Vector2(-16, 3),
	]), Color("886b49"))
	draw_line(center + Vector2(-12, 0), center + Vector2(11, 0), Color("e1d3ab"), 2.0, true)
	draw_line(center + Vector2(-8, -1), center + Vector2(-8, 2), Color("657a5d"), 1.5, true)
	draw_line(center + Vector2(5, -1), center + Vector2(5, 2), Color("657a5d"), 1.5, true)


func _ellipse_points(center: Vector2, radii: Vector2, segments: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in range(segments + 1):
		var angle := TAU * float(index) / float(segments)
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	return points


func _draw_filled_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	draw_colored_polygon(_ellipse_points(center, radii, 24), color)
