extends Node2D
## Scene-local warning and result marks for the Red Water Peak scree drill.
## This reads the existing drill only; it never changes its state or outcomes.

const READY := 0
const WINDUP := 1
const INTERMISSION := 2
const ROUND_SUCCESS := 3
const ROUND_FAILURE := 4
const ROUND_BREAK := 5
const WARNING_RADIUS := 68.0
const RESULT_SECONDS := 1.6
const IMPACT_BURST_SECONDS := 0.38
const ROCK_FALL_DISTANCE := 96.0
const IMPACT_AUDIO_TRIAL_ENV := "FRM_PEAK_SCREE_IMPACT_AUDIO_TRIAL"
const IMPACT_AUDIO_PATH_ENV := "FRM_PEAK_SCREE_IMPACT_AUDIO_PATH"
const IMPACT_AUDIO_RELATIVE_PATH := "internal_art/audio-runtime-kit-v01/falling_rock_impact_038s.wav"
const IMPACT_AUDIO_EXPECTED_SHA256 := "d3978dbd03ba27b903ff649d7077c990c10996ed29dcb0eac371df8faa217362"

var _world: Node
var _drill: Node
var _player: PlayerEntity
var _observed_state := -1
var _feedback_state := READY
var _remaining_seconds := 0.0
var _warning_total_seconds := 0.9
var _feedback_remaining := 0.0
var _strike_number := 1
var _evasions := 0
var _stage_index := 1
var _stage_total := 4
var _stage_strike_total := 3
var _incoming_rocks: Array[Dictionary] = []
var _impact_world_centers: Array[Vector2] = []
var _impact_elapsed := IMPACT_BURST_SECONDS
var _impact_remaining := 0.0
var _impact_audio_player: AudioStreamPlayer

func _ready() -> void:
	if not _bind_drill():
		set_process(false)
		return
	_configure_impact_audio_trial()


func _configure_impact_audio_trial() -> void:
	if OS.get_environment(IMPACT_AUDIO_TRIAL_ENV) != "1":
		return
	var candidate_path := OS.get_environment(IMPACT_AUDIO_PATH_ENV).strip_edges()
	if candidate_path.is_empty():
		candidate_path = "res://" + IMPACT_AUDIO_RELATIVE_PATH
		if not FileAccess.file_exists(candidate_path):
			candidate_path = OS.get_executable_path().get_base_dir().path_join(IMPACT_AUDIO_RELATIVE_PATH)
	if not FileAccess.file_exists(candidate_path) \
		or FileAccess.get_sha256(candidate_path).to_lower() != IMPACT_AUDIO_EXPECTED_SHA256:
		print("FRM_PEAK_SCREE_IMPACT_AUDIO_TRIAL_REJECTED fallback=silent")
		return
	var stream := AudioStreamWAV.load_from_file(candidate_path)
	if stream == null:
		print("FRM_PEAK_SCREE_IMPACT_AUDIO_TRIAL_REJECTED reason=decode fallback=silent")
		return
	stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
	_impact_audio_player = AudioStreamPlayer.new()
	_impact_audio_player.name = "PeakScreeImpactSFX"
	_impact_audio_player.bus = "SFX"
	_impact_audio_player.volume_db = -8.0
	_impact_audio_player.max_polyphony = 1
	_impact_audio_player.stream = stream
	add_child(_impact_audio_player)
	print("FRM_PEAK_SCREE_IMPACT_AUDIO_TRIAL_ACTIVE sha256=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % IMPACT_AUDIO_EXPECTED_SHA256)

func _bind_drill() -> bool:
	var map_art := get_parent() as Node
	var layers := map_art.get_parent() if map_art != null else null
	_world = layers.get_parent() if layers != null else null
	if _world == null:
		return false
	_drill = _world.get_node_or_null("PeakScreeDrill")
	if _drill == null:
		return false
	set_process(true)
	return true

func _process(delta: float) -> void:
	if not is_instance_valid(_drill):
		visible = false
		set_process(false)
		return
	var drill_state := int(_drill.get("state"))
	if drill_state != _observed_state:
		var previous_state := _observed_state
		_observed_state = drill_state
		_on_drill_state_changed(drill_state, previous_state)
	_player = Globals.get_player(1) as PlayerEntity
	if drill_state == WINDUP:
		_feedback_state = WINDUP
		_remaining_seconds = clampf(float(_drill.get("_remaining_seconds")), 0.0, _warning_total_seconds)
		_strike_number = maxi(1, int(_drill.get("_strike_number")))
		_evasions = clampi(int(_drill.get("current_round_evasions")), 0, _stage_strike_total)
		if _drill is Node2D:
			global_position = (_drill as Node2D).global_position
		_incoming_rocks = _build_incoming_rock_draw_states(
			StringName(_drill.get("current_stage_rule_id")),
			_safe_direction(),
			_windup_progress(_remaining_seconds, _warning_total_seconds))
		visible = true
		queue_redraw()
	elif drill_state == INTERMISSION:
		_incoming_rocks.clear()
		_feedback_state = INTERMISSION
		_evasions = clampi(int(_drill.get("current_round_evasions")), 0, _stage_strike_total)
		_remaining_seconds = maxf(0.0, float(_drill.get("_remaining_seconds")))
		if _player != null and is_instance_valid(_player):
			global_position = _player.global_position
		_feedback_remaining = minf(_feedback_remaining, _remaining_seconds)
		visible = _feedback_remaining > 0.0
		_feedback_remaining = maxf(0.0, _feedback_remaining - delta)
		queue_redraw()
	elif drill_state == ROUND_BREAK:
		_incoming_rocks.clear()
		_feedback_state = ROUND_BREAK
		if _player != null and is_instance_valid(_player):
			global_position = _player.global_position
		_feedback_remaining = maxf(0.0, float(_drill.get("_remaining_seconds")))
		visible = _feedback_remaining > 0.0
		queue_redraw()
	elif drill_state in [ROUND_SUCCESS, ROUND_FAILURE]:
		_incoming_rocks.clear()
		_feedback_state = drill_state
		if _player != null and is_instance_valid(_player):
			global_position = _player.global_position
		visible = _feedback_remaining > 0.0
		_feedback_remaining = maxf(0.0, _feedback_remaining - delta)
		queue_redraw()
	else:
		_incoming_rocks.clear()
		_feedback_state = READY
		visible = false
	if _impact_remaining > 0.0:
		_impact_elapsed += maxf(delta, 0.0)
		_impact_remaining = maxf(0.0, IMPACT_BURST_SECONDS - _impact_elapsed)
		queue_redraw()


func _on_drill_state_changed(drill_state: int, previous_state: int) -> void:
	if previous_state == WINDUP and drill_state in [INTERMISSION, ROUND_BREAK, ROUND_SUCCESS, ROUND_FAILURE]:
		_capture_impact_feedback()
	match drill_state:
		WINDUP:
			_feedback_remaining = 0.0
			_warning_total_seconds = maxf(0.1, float(_drill.get("_remaining_seconds")))
			_stage_index = maxi(1, int(_drill.get("current_stage_index")))
			_stage_total = maxi(1, int(_drill.get("current_stage_total")))
			_stage_strike_total = maxi(1, int(_drill.get("current_stage_strike_total")))
			_strike_number = maxi(1, int(_drill.get("_strike_number")))
		INTERMISSION:
			_feedback_remaining = maxf(0.0, float(_drill.get("_remaining_seconds")))
			_evasions = clampi(int(_drill.get("current_round_evasions")), 0, _stage_strike_total)
		ROUND_BREAK:
			_feedback_remaining = maxf(0.0, float(_drill.get("_remaining_seconds")))
		ROUND_SUCCESS, ROUND_FAILURE:
			_feedback_remaining = RESULT_SECONDS
			_evasions = clampi(int(_drill.get("current_round_evasions")), 0, _stage_strike_total)
		READY:
			_feedback_remaining = 0.0


func _safe_direction() -> Vector2:
	var direction := Vector2(_drill.get("current_safe_direction"))
	if direction.length_squared() < 0.5:
		return Vector2.RIGHT
	return direction.normalized()


func _windup_progress(remaining_seconds: float, total_seconds: float) -> float:
	return 1.0 - clampf(remaining_seconds / maxf(total_seconds, 0.1), 0.0, 1.0)


func _rock_landing_offsets(rule_id: StringName, safe_direction: Vector2) -> Array[Vector2]:
	var forward := safe_direction.normalized()
	if forward.length_squared() < 0.5:
		forward = Vector2.RIGHT
	var lateral := forward.orthogonal()
	var offsets: Array[Vector2] = []
	match rule_id:
		&"cross_sweep":
			offsets.append(lateral * -54.0)
			offsets.append(Vector2.ZERO)
			offsets.append(lateral * 54.0)
		&"echo_impact":
			offsets.append(Vector2.ZERO)
			offsets.append(forward * 110.0)
		&"paired_wings":
			offsets.append(lateral * -48.0)
			offsets.append(lateral * 48.0)
		_:
			offsets.append(Vector2.ZERO)
	return offsets


func _build_incoming_rock_draw_states(
	rule_id: StringName,
	safe_direction: Vector2,
	progress: float
) -> Array[Dictionary]:
	var rocks: Array[Dictionary] = []
	var clamped_progress := clampf(progress, 0.0, 1.0)
	var offsets := _rock_landing_offsets(rule_id, safe_direction)
	for index in range(offsets.size()):
		var stagger := float(index) * 0.075
		var fall_progress := clampf((clamped_progress - stagger) / (1.0 - stagger), 0.0, 1.0)
		var eased_progress := fall_progress * fall_progress
		var landing: Vector2 = offsets[index]
		var sway := sin(clamped_progress * TAU * 1.5 + float(index) * 1.8) * 5.0 * (1.0 - eased_progress)
		rocks.append({
			"landing": landing,
			"position": landing + Vector2(sway, -ROCK_FALL_DISTANCE * (1.0 - eased_progress)),
			"scale": lerpf(0.58, 1.12, eased_progress),
			"rotation": float(index) * 0.43 + fall_progress * 1.3,
			"shadow_radius": lerpf(3.0, 13.0, eased_progress),
			"progress": fall_progress,
		})
	return rocks


func _impact_centers_for_rule(
	start_position: Vector2,
	rule_id: StringName,
	safe_direction: Vector2
) -> Array[Vector2]:
	var centers: Array[Vector2] = []
	for offset in _rock_landing_offsets(rule_id, safe_direction):
		centers.append(start_position + offset)
	return centers


func _capture_impact_feedback() -> void:
	var origin := Vector2(_drill.get("_start_position"))
	var rule_id := StringName(_drill.get("current_stage_rule_id"))
	_impact_world_centers = _impact_centers_for_rule(origin, rule_id, _safe_direction())
	_impact_elapsed = 0.0
	_impact_remaining = IMPACT_BURST_SECONDS if not _impact_world_centers.is_empty() else 0.0
	# This capture runs once for the WINDUP -> impact state edge, not once per rock or draw frame.
	if _impact_remaining > 0.0 and is_instance_valid(_impact_audio_player) and _impact_audio_player.stream != null:
		_impact_audio_player.play()


func _draw() -> void:
	match _feedback_state:
		WINDUP:
			_draw_warning()
		INTERMISSION:
			_draw_evasion_confirmed(0.82)
		ROUND_BREAK:
			_draw_checkmark(0.82)
			_draw_centered_label("第 %d/%d 段通过" % [_stage_index, _stage_total], 43.0, 13, Color("c9f5d0"))
		ROUND_SUCCESS:
			var alpha := clampf(_feedback_remaining / 0.35, 0.0, 1.0)
			_draw_checkmark(alpha)
			_draw_centered_label("四段全过", 43.0, 13, Color("c9f5d0", alpha))
		ROUND_FAILURE:
			var alpha := clampf(_feedback_remaining / 0.35, 0.0, 1.0)
			draw_arc(Vector2.ZERO, 21.0, 0.0, TAU, 32, Color("f17b67", alpha), 3.0, true)
			draw_line(Vector2(-6, -6), Vector2(6, 6), Color("fff0d4", alpha), 3.0, true)
			draw_line(Vector2(6, -6), Vector2(-6, 6), Color("fff0d4", alpha), 3.0, true)
			_draw_centered_label("再试一轮", 43.0, 12, Color("ffd0b6", alpha))
	_draw_impact_bursts()

func _draw_warning() -> void:
	_draw_incoming_rocks()
	var progress := 1.0 - clampf(_remaining_seconds / _warning_total_seconds, 0.0, 1.0)
	var warning_color := Color("ff8068") if _remaining_seconds <= 0.32 else Color("ffc27a")
	draw_arc(Vector2.ZERO, WARNING_RADIUS + 5.0, 0.0, TAU, 64, Color(0.035, 0.045, 0.04, 0.9), 7.0, true)
	draw_arc(Vector2.ZERO, WARNING_RADIUS + 5.0, 0.0, TAU, 64, warning_color, 3.0, true)
	if progress > 0.0:
		draw_arc(Vector2.ZERO, WARNING_RADIUS + 10.0, -PI * 0.5, -PI * 0.5 + TAU * progress, 64, Color("fff0c6"), 4.0, true)
	for index in range(8):
		var angle := TAU * float(index) / 8.0
		var direction := Vector2(cos(angle), sin(angle))
		var tangent := direction.orthogonal()
		var point := direction * (WARNING_RADIUS + 13.0)
		draw_colored_polygon(PackedVector2Array([
			point + direction * 4.0,
			point - direction * 3.0 + tangent * 3.0,
			point - direction * 3.0 - tangent * 3.0,
		]), Color("e7d3aa", 0.9))
	_draw_centered_label("第 %d/%d 段 · 落石 %d/%d · %.1f 秒" % [_stage_index, _stage_total, _strike_number, _stage_strike_total, _remaining_seconds], 91.0, 12, Color("fff1d5"))


func _draw_incoming_rocks() -> void:
	for rock in _incoming_rocks:
		var landing: Vector2 = rock["landing"]
		var shadow_radius: float = float(rock["shadow_radius"])
		draw_circle(landing + Vector2(0, 5), shadow_radius, Color(0.025, 0.035, 0.035, 0.32))
		var center: Vector2 = rock["position"]
		var rock_scale: float = float(rock["scale"])
		var fall_progress: float = float(rock["progress"])
		if fall_progress < 0.88:
			draw_line(
				center + Vector2(0, 11 * rock_scale),
				center + Vector2(-1, 23 * rock_scale),
				Color("d4c5a4", 0.52 * (1.0 - fall_progress)), 1.5, true)
		draw_set_transform(center, float(rock["rotation"]), Vector2.ONE * rock_scale)
		var silhouette := PackedVector2Array([
			Vector2(-12, -5), Vector2(-8, -13), Vector2(-1, -15), Vector2(8, -10),
			Vector2(13, -2), Vector2(10, 8), Vector2(3, 13), Vector2(-8, 9), Vector2(-13, 2),
		])
		draw_colored_polygon(silhouette, Color("746b58"))
		var outline := silhouette.duplicate()
		outline.append(silhouette[0])
		draw_polyline(outline, Color("c4b18f", 0.94), 1.5, true)
		draw_colored_polygon(PackedVector2Array([
			Vector2(-8, -6), Vector2(-1, -13), Vector2(5, -8), Vector2(1, -1), Vector2(-6, 1),
		]), Color("a59679"))
		draw_line(Vector2(-4, 5), Vector2(4, 2), Color("514d43", 0.9), 1.2, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_impact_bursts() -> void:
	if _impact_remaining <= 0.0:
		return
	var progress := clampf(_impact_elapsed / IMPACT_BURST_SECONDS, 0.0, 1.0)
	var alpha := 1.0 - progress
	for center_world: Vector2 in _impact_world_centers:
		var center := to_local(center_world)
		var radius := lerpf(7.0, 34.0, progress)
		draw_circle(center, radius * 0.44, Color(0.78, 0.47, 0.25, 0.15 * alpha))
		draw_arc(center, radius, 0.0, TAU, 36, Color("e1c29b", 0.78 * alpha), 2.0, true)
		for fragment_index in range(7):
			var angle := TAU * float(fragment_index) / 7.0 + float(center_world.x + center_world.y) * 0.01
			var direction := Vector2(cos(angle), sin(angle))
			var inner := center + direction * (6.0 + progress * 5.0)
			var outer := center + direction * (12.0 + progress * 25.0)
			draw_line(inner, outer, Color("c9a77c", 0.9 * alpha), 2.0, true)


func _draw_evasion_confirmed(alpha: float) -> void:
	_draw_checkmark(alpha)
	_draw_centered_label("本段躲开 %d/%d" % [_evasions, _stage_strike_total], 43.0, 12, Color("c9f5d0", alpha))

func _draw_checkmark(alpha: float) -> void:
	var safe_color := Color("9ce0b0", alpha)
	draw_circle(Vector2.ZERO, 24.0, Color(0.22, 0.67, 0.40, 0.18 * alpha))
	draw_arc(Vector2.ZERO, 24.0, 0.0, TAU, 40, safe_color, 3.0, true)
	draw_line(Vector2(-8, 0), Vector2(-2, 7), Color("f1ffe9", alpha), 3.0, true)
	draw_line(Vector2(-2, 7), Vector2(9, -7), Color("f1ffe9", alpha), 3.0, true)

func _draw_centered_label(copy: String, baseline_y: float, font_size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	var text_width := font.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size).x
	var position := Vector2(-text_width * 0.5, baseline_y)
	draw_string_outline(font, position, copy, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, 3, Color(0.035, 0.045, 0.04, 0.96))
	draw_string(font, position, copy, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, color)
